---
name: ac-to-test
description: >
  當使用者提供 AC.md（Acceptance Criteria 驗收準則文件），並要求產出測試骨架時，必須載入此技能。
  從 AC 文件的每一條 Given/When/Then 直接對應產出測試案例，測試名稱帶 AC 編號（AC001_Given..._When..._Should...），
  作為實作前的行為邊界確認，所有測試預設失敗（紅燈），等實作完成後補上真實斷言。
  支援多種語言（TypeScript、C#、Java、Python、Flutter/Dart 等），依照使用者指定語言或詢問後產出對應語言的測試骨架；無對應 reference 的語言則以 LLM 通用知識產出。
  觸發情境包含但不限於：「依照 AC 產出測試」、「ac-to-test」、「根據 AC.md 寫測試」。
  即使使用者只說「先把 AC 轉成測試」，只要有提供 AC.md 路徑或貼上 AC 內容，也應載入此技能。
  注意：此技能用於實作前（無實作檔）；若實作已完成需補測試，請使用 bdd-unit-test 技能。
---

# AC to Test（從 AC 產出測試骨架）

將 AC.md 的每一條驗收條件（AC-001, AC-002...）1:1 轉換為預設失敗的測試骨架，不依賴實作檔案，實作前即可執行。

## 執行步驟

1. **判別目標語言**：TypeScript、C#、Java、Python、Flutter/Dart 或其他語言。使用者未指定，也無法從指定的副檔名得知時，**詢問後再產出**
2. **讀取語言差異**：語言在下表時，讀取 `references/skeleton.md` 中該語言的段落；不在下表時依該語言主流框架與慣例處理，不需告知使用者
3. **讀取 AC.md**，取得功能名稱與每條 AC 的編號、分類、Given / When / Then / And
4. **寫入測試檔案**：每條 AC 對應一個測試

## 檔案命名與位置

去掉 `AC-` 前綴，依語言慣例轉換；以 `AC-coupon-apply.md` 為例：

| 語言 | 檔名 | 輸出位置 |
|------|------|---------|
| TypeScript | `coupon-apply.test.ts` | 同目錄的 `__tests__/` |
| C# | `CouponApplyTest.cs` | 對應的 `.Tests` 專案資料夾 |
| Java | `CouponApplyTest.java` | `src/test/java/` 對應套件路徑 |
| Python | `test_coupon_apply.py` | `tests/`，與 src 結構相同 |
| Flutter/Dart | `coupon_apply_test.dart` | `test/`，與 lib 結構相同 |

## 測試命名

格式：`AC{編號}_Given{前置條件}_When{動作}_Should{預期行為}`

- 編號沿用三位數：AC-001 → `AC001`，AC-010 → `AC010`
- 從 Given/When/Then 萃取關鍵詞，每段 3-5 個英文單字以內，使用業務語言，不用技術術語

## 每個測試的內容

依序包含：

1. 測試上方的註解：`AC-001 {分類} — {描述}`
2. `Given:`、`When:`、`Then:`、`And:` 註解，保留 AC 原文
3. `TODO:` 與註解掉的預期呼叫、斷言草稿，數值與錯誤碼取自該條 AC
4. **紅燈佔位**：結尾必須有一行讓測試一定失敗的敘述，並註明「紅燈佔位，實作完成後移除此行」

檔案開頭註明由哪份 AC 檔產出，以及實作完成後要將 TODO 換成實際呼叫與斷言。

## 完成後告知使用者

- 測試檔案路徑
- 共產出幾條測試
- 下一步：「實作完成後，將各測試的 TODO 替換為實際呼叫，並移除紅燈佔位行」
