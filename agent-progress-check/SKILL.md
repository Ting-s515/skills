---
name: agent-progress-check
description: 判斷 Orca 的 bot 或 worker 是還在推進進度，還是靜默卡住。使用者說某個 worker 或 bot「卡住」「很久沒動」「是不是還在跑」「幫我看一下它有沒有在動」時使用；只讀取狀態，不叫醒也不打斷 agent。
---

# 檢查 agent 是否卡住

用同資料夾的 `Test-OrcaAgentProgress.ps1`（PowerShell 7）。它只讀 `orca worktree ps --json`，不花 token。

## 步驟

1. 從使用者的話認出對象（bot 名稱、對話名稱、工作區名稱或 address）；不確定時先不帶 `-Name` 跑一次，列出所有正在執行的 agent 再挑。
2. 跑 `./Test-OrcaAgentProgress.ps1 -Name '<對象>'`；結果是疑似卡住時，再加 `-SampleSeconds 60` 跑一次確認。
3. 回報判定、原因、本輪已執行多久、目前工具與輸入，並依下方「誤判」給出你的解讀。

## 參數與結束碼

- `-Name`：部分符合、不分大小寫，照字面比對（不支援 `*`、`?` 萬用字元）；省略時列出所有 state 為 working 的 agent。
- `-StallMinutes`：最後活動距今超過幾分鐘算疑似卡住，預設 5。
- `-SampleSeconds`：間隔秒數取第二次快照比對，期間有變化就判為有進度。
- `-Json`：輸出 JSON。
- 結束碼：0 有進度或未在執行、1 疑似卡住、2 找不到對象或讀取失敗。

## 判定

- 未在執行：state 不是 working，這一輪已結束。
- 有進度：最後活動（agent 的 updatedAt、子代理 updatedAt、終端機 worker 的最後輸出取最新）距今未達門檻，或取樣期間有變化。
- 疑似卡住：working 且最後活動超過門檻。

## 誤判

- 單一工具長時間執行（build、test、等待）時 updatedAt 不前進，會判成疑似卡住（2026-12-16 實測）。目前工具是這類指令時，多半還在跑。
- 模型長時間思考、未呼叫工具時推測也會如此，尚未驗證。

## 已驗證

- Claude 的 bot 對話與已結束的終端機 worker（2026-12-16）
- Copilot worker（structured 模式）：會列出 agentType=copilot、state=working，updatedAt 隨工具呼叫前進；`-SampleSeconds 30` 期間有變化判為有進度（2026-12-16）

## 尚未驗證

下列分支還沒實測過，實際用到時確認結果，並更新本節：

- working 狀態的終端機 worker（依工作區 lastOutputAt 判斷）
- Codex 等其他 agent 類型
- 子代理 children 是否帶 updatedAt
