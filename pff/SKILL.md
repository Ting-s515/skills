---
name: pff
description: Use only when the user's message explicitly contains the "pff" keyword. Scan the current project's Git history for commits whose author name is "theon" (case-insensitive) and collect their messages, diffs and changed files as writing material. Consolidate those contribution materials into a standalone Markdown file under {UserProfile}/.claude/pff. Convert the collected evidence into performance review materials and draft narratives aligned with PFF evaluation criteria. Write for the project PM: lead with quantified, concrete outcomes rather than activity descriptions or implementation details, and never fabricate numbers.
---

# PFF 評分表

## 專業可信度 Profession

能夠展現相當深度與廣度的專業知識及技能
能夠信守對團隊成員所允諾的資源、時間、或處理事項等
能夠達到專案所要求的產出品質

## 組織能力 Organization

有多項被指派的工作時，能夠按照事情的輕重緩急排定其優先次序
能夠準確估計完成被指派的工作所需的時間與資源
能夠清楚定義工作中的瓶頸或關鍵步驟

## 發現、分析及解決問題的能力 Problem Solving

能夠快速地吸收與消化新資訊
能夠提出適當的問題以釐清複雜或不明確的狀況
能夠分析並明確指出各項問題背後的根本原因且提出適合的解決方案

## 溝通協調能力 Communication

在處理和專案相關的工作項目時，能夠主動清楚的說明在工作上造成的影響並整合意見
能夠傾聽及詢問不同立場的觀點，並且圓融地表達具爭議性的己見

## 對專案的投入程度及承諾 Commitment

被要求就所屬之工作項目提供協助時，能夠樂意配合
能夠視自己為專案工作項目的負責人並主動積極把專案工作完成

## 清楚的邏輯表達能力 Presentation

能夠表達意見言之有物，不前後矛盾
能夠簡潔、有系統、一致性的說明己見
能夠以讓人容易了解的方式，清楚解釋複雜的觀念和想法

## 領導能力 Leadership (目前跳過 不理會)

能夠將手上的工作予以適度的切分並分派授權給合適的人選
能夠聆聽團隊成員的看法與難處並以適當的方式給予團隊成員意見或協助
能夠掌握並確保團隊成員之工作進度

## 對專案工作氣氛的影響 Morale Influence

能夠以積極的態度面對工作難題與挑戰
能夠正面影響專案士氣

## 自評能力之強項以及需加強之部份

### 自我描述能力之強項以及如何在特定的績效評估要點進行加強以提高個人的能力

強項：
需加強之部份：

## 使用流程

1. 只在使用者訊息明確包含 `pff` 時使用此技能。
2. 從目前工作區判斷專案根目錄，搜尋該專案 Git 歷史中 commit author 為 `theon` 的所有 commit，不限制目錄。
3. 搜尋的目的，是統整 `Theon` 對此專案做過哪些事情，作為撰寫 PFF 的材料；不要把文件或 commit 摘要本身當成最終目的。
4. 資料來源為該專案內 Git commit author 為 `theon`（不區分大小寫）的 commit 及其變更檔案，範圍不限於 `docs`。commit message、diff 與變更檔案（包含程式碼與文件）都是同等的撰寫材料，不區分主次。
5. author 判斷以 Git commit author name（`%an`）為準，不是文件內容、Markdown frontmatter 或 metadata 內的 `author` 欄位；比對時不區分大小寫，`Theon`、`theon`、`THEON` 視為相同。可用 `git log -i --author="theon" --name-only --format="%an|%h|%s"` 列出 commit 與檔案，再逐檔以 `git log --follow --format="%an|%h|%s" -- <file>` 確認。
6. 只納入 author 為 `theon` 的 commit 所涉及的內容；其他 author 的 commit、尚未提交或未追蹤的檔案，因無法由 Git 歷史確認歸屬，一律不納入。
7. 從納入 commit 的內容與 Git 歷史回推並擷取可支撐 PFF 敘述的貢獻素材：完成事項、技術決策、問題分析、協作紀錄、風險處理、品質改善、測試或驗證結果、可量化影響。擷取時優先挖出可量化的數字，例如 commit 與功能數、修正的 bug 數、新增的測試案例數、涵蓋的模組或頁面數、移除或重構的程式碼量、流程步驟減少數、交付時間跨度、文件中記載的前後對比數據（效能、錯誤率、處理時間、人工作業次數）。
8. 將資訊統整到 `{UserProfile}/.claude/pff`（目前執行者的 home 目錄下 `.claude/pff`），輸出為獨立 Markdown 檔案；路徑必須動態解析目前使用者，不可硬編碼特定帳號名稱。輸出檔名使用專案根目錄名稱 `<專案根目錄>.md`，例如 Windows 使用 `$env:USERPROFILE\.claude\pff\<專案根目錄>.md`，macOS/Linux 使用 `$HOME/.claude/pff/<專案根目錄>.md`。
9. 若專案根目錄名稱包含檔名不合法字元，先轉成安全檔名再輸出；若目標目錄不存在，先建立目錄；永遠只維護同一個檔案，不產生重複檔案。若同專案檔案已存在，必須先讀取既有內容，只找出尚未被涵蓋的新增素材（例如較新的 commit 或新增文件），並將其補寫到對應評分區塊的段落之後；既有內容保持不變，也不重複撰寫已涵蓋的素材。若沒有新增素材，不修改檔案並告知使用者。
10. 此技能的目的是先產出 PFF 初稿，減少使用者整理文件與打字的時間；依該專案 commit author 材料產出內容即可，不需負責內容的可推論性，也不需標示待確認或留下任何待補充的佔位符，使用者會在正式提交前自行修改。唯一例外是「需加強之部份」：無法從材料推敲出時可留白，由使用者本人手動撰寫。
11. Git author、可追溯來源與專案貢獻素材是撰寫 PFF 的內部整理依據；除非使用者另外要求，最終輸出不要改成素材清單。
12. 撰寫前必須先讀取此技能目錄下的 `references/績效文件匯報法.md`，報告對象固定為專案 PM，並依該文件的寫作原則（成果量化包裝、英雄之旅、收斂成方法論、鐵律與自我檢查清單）撰寫各評分區塊。

## 輸出格式

最終輸出的 Markdown 必須符合 `# PFF 評分表` 格式，並依以下順序使用評分區塊作為主體；「領導能力 Leadership」目前職位不需填寫，保留標題與註記但不撰寫內容、不納入素材，其餘七個區塊每個撰寫約 400 到 500 個中文字，使用完整段落，不要條列素材、來源狀態或 Git 指令輸出；專業可信度、組織能力、發現分析及解決問題的能力、對專案的投入程度及承諾這四個區塊，每個至少包含 2 個量化成果；溝通協調能力、清楚的邏輯表達能力、對專案工作氣氛的影響屬軟性能力，不強制具體量化，可直接說明具體做法與影響，或使用次數、範圍等較弱的量化；所有區塊都遵守 `references/績效文件匯報法.md` 的寫作原則，輸出前依其自我檢查清單逐段檢查。字數偏多是為了方便使用者人工檢查與刪修，補足字數時以增加具體成果與其脈絡為主，不堆疊實作細節或形容詞。敘述視角為使用者本人自己撰寫 PFF，以第一人稱視角描述所做的事，不要用第三人稱或旁觀者口吻；通常直接省略主詞，必要時可用「我」，不要使用「本人」或「Theon」。

```markdown
# PFF 評分表

## 專業可信度 Profession

## 組織能力 Organization

## 發現、分析及解決問題的能力 Problem Solving

## 溝通協調能力 Communication

## 對專案的投入程度及承諾 Commitment

## 清楚的邏輯表達能力 Presentation

## 領導能力 Leadership (目前跳過 不理會)

## 對專案工作氣氛的影響 Morale Influence

## 自評能力之強項以及需加強之部份

### 自我描述能力之強項以及如何在特定的績效評估要點進行加強以提高個人的能力

強項：

- ...

需加強之部份：

- ...
```

若某一區塊缺少足夠材料，仍保留該區塊標題，依現有材料撰寫。

### 自評能力之強項以及需加強之部份

此區塊放在所有評分區塊之後，不套用上述 400 到 500 字與完整段落的要求，改用條列式：

- **強項**：100 字內，條列式，從既有材料（commit、diff、變更檔案與上方評分區塊已寫出的成果）歸納最突出的能力，每條直接寫能力與可支撐的具體成果，不加 PFF 評估要點前綴、不需與評估要點一一對應，也不憑空新增材料沒有的能力。範例：
  - 熟悉 React 架構設計，主導 12 個頁面重構，交付品質穩定
  - 能找出 bug 根因，一年修正 30 個問題並補上測試防止再犯
  - 擅長把複雜需求整理成結構化文件與流程圖
- **需加強之部份**：100 字內，條列式，不需對應 PFF 評估要點；方向是描述自身在技術上還可以再精進、補足的地方，而不是陳述缺點，寫法如「持續加強 xxx 技能」「深入學習 xxx 技術」。內容以技術成長為主，須能從既有材料推敲（例如材料集中於某類技術而少見另一類、少見測試或部署相關變更）；不撰寫團隊溝通、跨團隊協作、工作時程或估算相關內容。範例：
  - 持續加強後端與 API 設計能力，從前端延伸到完整功能的掌握
  - 深入學習自動化測試與 CI/CD，提升交付流程的穩定度
- 需加強之部份無法從材料推敲時，保留「需加強之部份：」標題並留白，由使用者本人手動撰寫，不硬湊內容。
- 增量更新時，若新增素材讓強項或需加強之部份有明顯變化，可補充條目，但總字數仍維持各 100 字內；使用者已手動撰寫的內容保持不變。
