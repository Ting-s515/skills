---
name: bdd-unit-test
description: >
  指定一或多個檔案並要求撰寫單元測試時，必須載入此技能。
  根據 BDD（行為驅動開發）原則，分析指定檔案的公開方法與邏輯分支，產出涵蓋 Happy Path、Edge Cases、Error Cases 的測試。
  觸發情境包含但不限於：「幫這個檔案寫單測」、「write unit test」、「add unit test」。
  即使只說「寫測試」或「補測試」，只要有指定目標檔案或貼上程式碼片段，也應載入此技能。
---

# 單元測試撰寫指南（BDD 原則）

## 執行流程

1. **判別語言與框架**：依副檔名對照下方「語言規範」，並查看專案設定與既有測試，確認實際使用的框架
2. **讀取範例**：讀取對應語言的 reference，沿用其結構與註解風格；框架不同時只換 API
3. **分析原始碼**：讀取所有指定檔案，找出公開方法、條件分支與邊界
4. **列出測試場景並等待確認**：輸出「場景分析」後停下，使用者確認後才寫測試。呼叫方（例如 `apply`）已註明場景經過確認時，不必再等
5. **撰寫測試並執行**：依確認的場景輸出測試檔，執行專案的測試指令確認結果

## 測試範圍

測試純邏輯、服務層、工具函式、資料處理與非 UI 綁定的狀態管理。

不測試：
- UI 渲染結果、DOM 結構、CSS class、樣式與截圖比對
- 跨模組整合與 E2E 流程
- **純展示元件**：沒有業務邏輯、條件分支、狀態轉換或互動時，在場景分析標示「不需要單元測試」，不產生測試檔

元件確實有互動或條件行為時，只驗證使用者可感知的結果，以角色、標籤、文字等語意查詢取得元素（如 `getByRole`、`getByLabelText`）。禁止用 `querySelector`、`querySelectorAll`、`container.querySelector` 或任何 CSS selector 取得元素或驗證。

## 命名與結構

- 測試名稱：`Given條件_When動作_Should預期行為`，例如 `GivenNoItems_WhenGetList_ShouldReturnEmptyList`
- 每個測試以 `Given`／`When`／`Then` 註解分段
- 場景必須涵蓋：✅ Happy Path、⚠️ Edge Cases、❌ Error Cases；有狀態時加上 🔄 State Changes

## 語言規範

**框架、Mock 工具與斷言風格沿用專案現有設定**，專案沒有測試設定時才採用下表預設值。檔案命名與位置依下表，專案已有明確且不同的慣例時沿用專案。

| 副檔名 | 預設框架 | 檔案命名 | 輸出位置 | Mock | 斷言 | Reference |
|--------|----------|----------|----------|------|------|-----------|
| `.ts` `.tsx` `.js` `.jsx` | Jest | `[ComponentName].test.ts(x)` | 同目錄的 `__tests__/` | `jest.mock()` | `expect(x).toBe(y)` | `references/typescript-example.test.ts` |
| `.cs` | xUnit | `[ClassName]Test.cs` | 對應的 `.Tests` 專案 | Moq | `Assert.Equal(expected, actual)` | `references/csharp-example-test.cs` |
| `.java` | JUnit 5 | `[ClassName]Test.java` | `src/test/java/` 對應套件路徑 | Mockito | AssertJ `assertThat(x).isEqualTo(y)`，加中文 `@DisplayName` | `references/java-example-test.java` |
| `.py` | pytest | `test_[module_name].py` | `tests/`，與 src 結構相同 | `unittest.mock` | `assert x == y`，方法名加 `test_` 前綴與中文 docstring | `references/python-example-test.py` |
| `.dart` | flutter_test | `[class_name]_test.dart` | `test/`，與 lib 結構相同 | mocktail | `expect(x, equals(y))` | `references/flutter-example.dart` |

其他語言沒有 reference：採用該語言主流框架與檔案慣例，套用相同的命名與場景分類，不需告知使用者。

## Mock 原則

只替身直接依賴的外部邊界：第三方套件、HTTP、資料庫、檔案系統、時間、亂數。不要替身被測單元的內部實作；每個測試後重置狀態。

## 場景分析輸出格式

```markdown
## 📋 測試場景分析

**目標檔案：** `path/to/file.ts`, `path/to/other.ts`（單檔時僅列一個）
**識別的公開方法：** methodA, methodB, methodC

### 測試場景列表

| # | 方法 | 場景類型 | 描述 |
|---|------|----------|------|
| 1 | methodA | ✅ Happy | 當輸入有效時應返回正確結果 |
| 2 | methodA | ⚠️ Edge | 當輸入為空時應返回空陣列 |
| 3 | methodA | ❌ Error | 當輸入為 null 時應拋出例外 |

確認以上場景後，我將開始撰寫測試。
```
