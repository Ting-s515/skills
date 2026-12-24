<#
.SYNOPSIS
  把實作工作派給 GitHub Copilot CLI（非互動 -p + --yolo），只回傳一行 JSON 狀態，
  完整輸出寫入 log 檔，避免 Claude Code 讀進大量 token。

.EXAMPLE
  pwsh -File invoke-copilot.ps1 -PromptFile .scratch/copilot/task.md
#>
param(
    [Parameter(Mandatory)] [string] $PromptFile,
    [string] $Model = 'claude-opus-5.5',
    [string] $ReasoningEffort = 'medium',
    [string] $WorkDir = (Get-Location).Path,
    [string] $LogDir = '',
    [int] $MaxAiCredits = 0,
    # Claude Code 寫好的測試檔；派工前後比對 hash，偵測 Copilot 經 shell 繞過 deny 規則改測試
    [string[]] $TestFiles = @(),
    # 測試檔一律禁止 Copilot 改寫，避免它「改測試讓測試通過」
    # 涵蓋 JS／TS、Java、Python、Go、C# 的常見測試命名；專案慣例不同時以參數覆寫
    [string[]] $ProtectedPaths = @(
        '**/__tests__/**', '**/src/test/**', '**/specs/**', '**/tests/**',
        '**/*.test.ts', '**/*.test.tsx', '**/*.test.js', '**/*.test.jsx',
        '**/*.spec.ts', '**/*.spec.tsx', '**/*.spec.js', '**/*.spec.jsx',
        '**/*Test.java', '**/*Tests.java', '**/test_*.py', '**/*_test.py', '**/*_test.go',
        '**/*Tests.cs', '**/*Test.cs'
    )
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# `pwsh -File` 會把 -TestFiles "a","b" 綁成單一字串 "a,b"，hash 比對找不到檔案而靜默失效，
# 所以這裡把含逗號的字串拆回陣列；從 PowerShell 呼叫時各項前後還會殘留引號，一併去除。
# ProtectedPaths 的 {a,b} 大括號 glob 內的逗號不可拆
$TestFiles = @($TestFiles | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim().Trim('"', "'") } | Where-Object { $_ })
$ProtectedPaths = @($ProtectedPaths | ForEach-Object { $_ -split ',(?![^{]*\})' } | ForEach-Object { $_.Trim().Trim('"', "'") } | Where-Object { $_ })

if (-not (Test-Path -LiteralPath $PromptFile)) {
    throw "找不到 prompt 檔：$PromptFile"
}
if (-not $LogDir) {
    $LogDir = Join-Path (Split-Path -Parent (Resolve-Path -LiteralPath $PromptFile)) 'logs'
}
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$logFile = Join-Path $LogDir "copilot-$stamp.log"
$usageFile = Join-Path $LogDir "copilot-$stamp.usage.json"
$prompt = Get-Content -LiteralPath $PromptFile -Raw -Encoding utf8

$copilotArgs = @(
    '-C', $WorkDir,
    '-p', $prompt,
    '--model', $Model,
    '--yolo',
    '--no-ask-user',
    '-s',
    '--usage-output-file', $usageFile,
    # deny 規則優先於 --yolo：版控操作與丟棄變更的指令保留給 Claude Code / 使用者
    '--deny-tool', 'shell(git commit)',
    '--deny-tool', 'shell(git push)',
    '--deny-tool', 'shell(git reset)',
    '--deny-tool', 'shell(git checkout)',
    '--deny-tool', 'shell(git restore)',
    '--deny-tool', 'shell(git stash)',
    '--deny-tool', 'shell(git clean)'
)
foreach ($p in $ProtectedPaths) {
    $copilotArgs += @('--deny-tool', "write($p)")
}
if ($ReasoningEffort) {
    $copilotArgs += @('--reasoning-effort', $ReasoningEffort)
}
if ($MaxAiCredits -gt 0) {
    $copilotArgs += @('--max-ai-credits', "$MaxAiCredits")
}

function Get-TestFileHash([string[]] $files) {
    $map = @{}
    foreach ($f in $files) {
        $full = Join-Path $WorkDir $f
        $hash = ''
        if (Test-Path -LiteralPath $full) {
            $hash = (Get-FileHash -LiteralPath $full -Algorithm SHA256).Hash
        }
        $map[$f] = $hash
    }
    return $map
}
$before = Get-TestFileHash $TestFiles

# 工作區內容指紋；用來分辨「額度用盡、什麼都沒做」與「成功實作了名稱含 quota 的功能」。
# 非 git 目錄或讀取失敗時回傳 $null，代表無法判斷
function Get-WorkTreeFingerprint {
    $diff = & git -C $WorkDir diff HEAD --no-ext-diff 2>$null | Out-String
    if ($LASTEXITCODE -ne 0) { return $null }
    # core.quotepath=false：避免中文檔名被跳脫後找不到檔案
    $untracked = & git -C $WorkDir -c core.quotepath=false ls-files --others --exclude-standard --full-name ':/' 2>$null
    if ($LASTEXITCODE -ne 0) { return $null }
    $root = (& git -C $WorkDir rev-parse --show-toplevel 2>$null | Out-String).Trim()
    $logRoot = (Resolve-Path -LiteralPath $LogDir).Path
    $hashes = foreach ($f in $untracked) {
        $full = [System.IO.Path]::GetFullPath((Join-Path $root $f))
        # 本腳本自己的 log 不算實作變更
        if ($full.StartsWith($logRoot, [System.StringComparison]::OrdinalIgnoreCase)) { continue }
        $item = Get-Item -LiteralPath $full -Force -ErrorAction SilentlyContinue
        if ($null -eq $item) { continue }
        # 被其他程式占用的檔案（例如 dev server 的 log）讀不到內容，改用大小與修改時間，不中斷派工
        try { "$f=$((Get-FileHash -LiteralPath $full -ErrorAction Stop).Hash)" }
        catch { "$f=$($item.Length):$($item.LastWriteTimeUtc.Ticks)" }
    }
    return $diff + "`n" + ($hashes -join "`n")
}
$treeBefore = Get-WorkTreeFingerprint

& copilot @copilotArgs *> $logFile
$exitCode = $LASTEXITCODE
$log = Get-Content -LiteralPath $logFile -Raw -Encoding utf8
if ($null -eq $log) { $log = '' }

$logLines = @($log -split "`r?`n" | Where-Object { $_.Trim() })
$treeAfter = Get-WorkTreeFingerprint
$noChange = $null -ne $treeBefore -and $treeBefore -ceq $treeAfter

# CLI 自己輸出的完整句子，取自 `copilot help limits` / `copilot help billing`。
# 限定在行首，避免把 Copilot 描述實作內容的文字（例如引用錯誤訊息）當成額度用盡
$rateSentence = "^\s*(?:Error:\s*)?(?:You['’]ve hit (?:the|your)(?: \w+)? rate limit|You['’]ve reached your weekly rate limit|Copilot received too many requests)"
$quotaSentence = '^\s*(?:Error:\s*)?(?:Session limit reached|Plan: 100% used)'
# 寬鬆字樣單獨出現不足以判斷，需搭配「非零結束碼」或「工作區完全沒變」
$rateWord = 'rate[ -]?limit|too many requests'
$quotaWord = 'quota|100% used|Session limit|AI credit limit|out of (?:AI )?credits'
$lastLines = @($logLines | Select-Object -Last 15)

# 額度用盡時的結束碼與實際輸出尚未實測，因此不依賴單一條件：
# 完整句子直接採信；寬鬆字樣要有佐證；其餘以 limitHint 提醒呼叫端人工確認，不靜默漏掉
$corroborated = $exitCode -ne 0 -or $noChange
$status = 'ok'
if ($logLines -match $rateSentence) {
    $status = 'rate_limit'
}
elseif ($logLines -match $quotaSentence) {
    $status = 'quota'
}
elseif ($corroborated -and ($lastLines -match $rateWord)) {
    $status = 'rate_limit'
}
elseif ($corroborated -and ($lastLines -match $quotaWord)) {
    $status = 'quota'
}
elseif ($exitCode -ne 0) {
    $status = 'failed'
}
$limitHint = $status -in 'ok', 'failed' -and [bool]($logLines -match "$rateWord|$quotaWord")

$after = Get-TestFileHash $TestFiles
$modifiedTests = @($TestFiles | Where-Object { $before[$_] -ne $after[$_] })
if ($modifiedTests.Count -gt 0 -and $status -eq 'ok') {
    $status = 'tests_modified'
}

$tail = ($log -split "`r?`n" | Where-Object { $_ -and $_ -notmatch '^Warning: Skipped workspace MCP' } | Select-Object -Last 15) -join "`n"

[ordered]@{
    status   = $status
    exitCode = $exitCode
    modifiedTests = $modifiedTests
    limitHint = $limitHint
    log      = $logFile
    usage    = $usageFile
    tail     = $tail
} | ConvertTo-Json -Compress
