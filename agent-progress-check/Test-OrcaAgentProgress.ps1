#Requires -Version 7
<#
.SYNOPSIS
  檢查 Orca 的 bot 或 worker 是否還在推進進度，還是已靜默卡住。

.DESCRIPTION
  讀取 `orca worktree ps --json` 的 agent 狀態，不會叫醒或打斷任何 agent，也不花 token。
  判斷方式：
    - state 不是 working：這一輪已結束（done、idle 等），不算卡住。
    - state 是 working：以 updatedAt（工具呼叫、訊息更新時會前進）與終端機最後輸出時間
      取較新者當「最後活動」，距今超過 -StallMinutes 就判定為疑似卡住。
    - 指定 -SampleSeconds 時，會間隔該秒數再取一次快照；期間活動指紋有變就直接判定有進度。
  注意：單一工具本來就要跑很久（例如長時間建置）時，最後活動也不會前進，
  輸出會附上目前工具與輸入，請自行判斷。

.PARAMETER Name
  要檢查的對象，可填 bot 名稱、對話名稱、工作區名稱、任務標題或 address／session id（部分符合、不分大小寫，字元一律照字面比對，不支援萬用字元）。
  省略時列出所有 state 為 working 的 agent。

.PARAMETER StallMinutes
  最後活動距今超過幾分鐘視為疑似卡住，預設 5。

.PARAMETER SampleSeconds
  大於 0 時，間隔指定秒數取第二次快照比對是否有變化，預設 0（只看一次）。

.PARAMETER Json
  以 JSON 輸出結果，方便給其他腳本使用。

.EXAMPLE
  ./Test-OrcaAgentProgress.ps1 -Name 'Nexight-bot總管'

.EXAMPLE
  ./Test-OrcaAgentProgress.ps1 -Name 'Nexight-bot總管' -SampleSeconds 60

.NOTES
  結束碼：0 全部正常或未在執行；1 有疑似卡住；2 找不到對象或讀取失敗。
#>
[CmdletBinding()]
param(
    [string]$Name,
    [ValidateRange(1, 1440)][int]$StallMinutes = 5,
    [ValidateRange(0, 3600)][int]$SampleSeconds = 0,
    [switch]$Json
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

function Get-AgentSnapshot {
    $raw = orca worktree ps --json 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) {
        throw "orca worktree ps 執行失敗：$raw"
    }
    $doc = $raw | ConvertFrom-Json
    if (-not $doc.ok) {
        throw "orca worktree ps 回傳失敗：$raw"
    }

    foreach ($wt in $doc.result.worktrees) {
        foreach ($agent in @($wt.agents)) {
            if ($null -eq $agent) { continue }

            # 子代理在工作時，主代理的 updatedAt 未必前進，所以把子代理的更新時間也算進最後活動
            $childTimes = @($agent.children | Where-Object { $_.updatedAt } | ForEach-Object { [long]$_.updatedAt })
            # 終端機型 worker 的輸出時間記在工作區層級，只有終端機 agent 才採用
            $outputTime = if ($agent.address -like 'term_*' -and $wt.lastOutputAt) { [long]$wt.lastOutputAt } else { 0 }
            $times = @([long]($agent.updatedAt ?? 0), $outputTime) + $childTimes
            $lastActivity = ($times | Measure-Object -Maximum).Maximum

            $label = @($agent.displayName, $agent.taskTitle, $agent.conversationName, $wt.bot, $wt.displayName) |
                Where-Object { $_ } | Select-Object -First 1

            [pscustomobject]@{
                Key            = $agent.paneKey
                Label          = $label
                Bot            = $wt.bot
                Workspace      = $wt.displayName
                Repo           = $wt.repo
                Address        = $agent.address
                SessionId      = $agent.orcaSessionId
                State          = $agent.state
                StateStartedAt = [long]($agent.stateStartedAt ?? 0)
                LastActivityAt = [long]$lastActivity
                ToolName       = $agent.toolName
                ToolInput      = $agent.toolInput
                LastMessage    = $agent.lastAssistantMessage
                MatchText      = (@($agent.displayName, $agent.taskTitle, $agent.conversationName, $wt.bot,
                                    $wt.displayName, $agent.address, $agent.orcaSessionId) | Where-Object { $_ }) -join "`n"
                # 指紋任一欄變動即代表 agent 有在動作
                Fingerprint    = @($lastActivity, $agent.state, $agent.toolName, $agent.toolInput,
                                   $agent.lastAssistantMessage) -join '|'
            }
        }
    }
}

function Select-Target($snapshot) {
    if ($Name) {
        # 名稱可能含 [ ] * ?，用字面比對；-like 會把它們當成萬用字元而找不到或誤中
        return @($snapshot | Where-Object {
            $_.MatchText.Contains($Name, [System.StringComparison]::OrdinalIgnoreCase)
        })
    }
    return @($snapshot | Where-Object { $_.State -eq 'working' })
}

function Format-Minutes([long]$fromMs, [long]$nowMs) {
    if ($fromMs -le 0) { return $null }
    return [math]::Round(($nowMs - $fromMs) / 60000, 1)
}

function Limit-Text([string]$text, [int]$max = 120) {
    if (-not $text) { return '' }
    $oneLine = ($text -replace '\s+', ' ').Trim()
    if ($oneLine.Length -le $max) { return $oneLine }
    return $oneLine.Substring(0, $max) + '…'
}

try {
    $first = @(Get-AgentSnapshot)
    $targets = Select-Target $first

    if ($SampleSeconds -gt 0 -and $targets.Count -gt 0) {
        Start-Sleep -Seconds $SampleSeconds
        $second = @(Get-AgentSnapshot)
        $before = @{}
        foreach ($t in $targets) { $before[$t.Key] = $t.Fingerprint }
        # 以第二次快照為準，並記下期間是否有變化
        $targets = @(Select-Target $second | ForEach-Object {
            $_ | Add-Member -NotePropertyName ChangedDuringSample -NotePropertyValue (
                $before.ContainsKey($_.Key) -and $before[$_.Key] -ne $_.Fingerprint) -PassThru
        })
    }
}
catch {
    Write-Error $_
    exit 2
}

if ($targets.Count -eq 0) {
    $what = if ($Name) { "找不到符合「$Name」的 agent" } else { '目前沒有 state 為 working 的 agent' }
    if ($Json) { @{ found = $false; message = $what } | ConvertTo-Json } else { Write-Host $what }
    exit ($Name ? 2 : 0)
}

$nowMs = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
$results = foreach ($t in $targets) {
    $runMin = Format-Minutes $t.StateStartedAt $nowMs
    $idleMin = Format-Minutes $t.LastActivityAt $nowMs
    $changed = [bool]($t.PSObject.Properties['ChangedDuringSample'] -and $t.ChangedDuringSample)

    $verdict = 'progressing'
    $reason = "最後活動 $idleMin 分鐘前"
    if ($t.State -ne 'working') {
        $verdict = 'not-working'
        $reason = "這一輪已結束（state=$($t.State)）"
    }
    elseif ($changed) {
        $reason = "取樣 $SampleSeconds 秒內有變化"
    }
    elseif ($null -eq $idleMin -or $idleMin -ge $StallMinutes) {
        $verdict = 'stalled'
        $reason = "已 $idleMin 分鐘無活動（門檻 $StallMinutes 分鐘）"
    }

    [pscustomobject]@{
        label         = $t.Label
        bot           = $t.Bot
        workspace     = $t.Workspace
        repo          = $t.Repo
        address       = $t.Address
        state         = $t.State
        verdict       = $verdict
        reason        = $reason
        runningMin    = $runMin
        idleMin       = $idleMin
        tool          = $t.ToolName
        toolInput     = Limit-Text $t.ToolInput
        lastMessage   = Limit-Text $t.LastMessage
    }
}

if ($Json) {
    @($results) | ConvertTo-Json -Depth 3
}
else {
    $verdictText = @{ 'progressing' = '✅ 有進度'; 'stalled' = '⚠️ 疑似卡住'; 'not-working' = '⏸ 未在執行' }
    foreach ($r in $results) {
        Write-Host "$($verdictText[$r.verdict])  $($r.label)  [$($r.workspace)]"
        Write-Host "  原因：$($r.reason)"
        if ($r.state -eq 'working') {
            Write-Host "  本輪已執行：$($r.runningMin) 分鐘"
        }
        if ($r.tool) { Write-Host "  目前工具：$($r.tool)  $($r.toolInput)" }
        if ($r.lastMessage) { Write-Host "  最後訊息：$($r.lastMessage)" }
        if ($r.address) { Write-Host "  address：$($r.address)" }
        Write-Host ''
    }
}

exit (@($results | Where-Object verdict -eq 'stalled').Count -gt 0 ? 1 : 0)
