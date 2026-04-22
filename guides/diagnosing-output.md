# 指南：產出不符預期時的診斷

AI 協作的三個控制層：Prompt（怎麼說）、Context（知道什麼）、Harness（能做什麼）。
產出有問題時，先判斷卡在哪一層，再決定修哪裡。

## 判斷流程

依序檢查：

1. **Prompt 層**：AI 是否理解你要做什麼？
   - 症狀：方向錯、角色混亂、回答的問題不對
   - 修正：換角色、補 skill、改任務描述

2. **Context 層**：AI 是否知道足夠且正確的背景？
   - 症狀：方向對但細節錯、無視既有程式碼、重複已做過的事
   - 修正：補 template、補 stack、開新對話帶入關鍵檔案

3. **Harness 層**：AI 的執行行為是否受控？
   - 症狀：改了不該改的東西、跳過測試、沒驗證就宣稱完成
   - 修正：調整 approval mode、加 hook、收緊權限

不確定時，先補 context（成本最低、效果最穩定）。

## Context 衛生

- 優先用最小 scope 的 template（task > change > project）
- 每份 prompt 控制在 100 行內（見 `guides/prompt-best-practices.md`）
- 交接時只帶決策結論與產出物，不搬整段歷史（見 `skills/agent-handoff.md`）
- 對話過長時開新對話，帶入關鍵檔案而非整段紀錄
- 不同時載入互斥或重複的 prompt

## 常見失敗模式與對策

| 症狀 | 可能原因 | 對策 |
| --- | --- | --- |
| AI 編造不存在的 API 或函式 | Context 不足，模型在猜測 | 補充相關檔案或 stack，讓 agent 先讀再寫 |
| AI 改了不該改的檔案 | Harness 未限制範圍 | 收緊 approval mode，明確指定修改範圍 |
| AI 宣稱完成但實際未通過測試 | 沒有驗證步驟 | 加 hook 或在 skill 中加驗證 checkpoint |
| 多輪修正後越改越差 | 對話 context 過載 | 開新對話，只帶入最新狀態和關鍵決策 |
| 角色混亂，回答風格不一致 | 同時載入多個 role 或 role 不明確 | 一次只用 1 個 role，明確指定 |
| Stack 建議與實際技術棧不符 | 載入了錯誤或過期的 stack | 檢查 stack 檔案版本，移除不適用的 overlay |

## 回復步驟

當 AI 改錯檔案或產出嚴重偏差時：

1. 停止當前任務，不要繼續追加修正
2. 用 `git diff` 或 `git stash` 確認變更範圍
3. 判斷問題在 Prompt / Context / Harness 哪一層
4. 開新對話，帶入正確的 context 重新開始
5. 若問題反覆出現，更新 CLAUDE.md 或相關 policy

## 執行失敗處理

除了產出品質問題，以下是執行層面的失敗模式：

| 症狀 | 原因 | 對策 |
| --- | --- | --- |
| Plugin 命令無回應 | Plugin 未安裝或版本不符 | 確認 plugin 可用（見 `guides/multi-model.md`），不可用時退化為單模型流程 |
| Agent 超時或中途中斷 | 任務過大或 context 過長 | 拆分任務、開新對話；subagent 可改用較快的 model |
| Token 上限被打爆 | 載入過多 prompt 或對話過長 | 開新對話，只帶入最新狀態；減少載入元件（見 `guides/cost-control.md`） |
| Codex / Gemini 結果品質差 | 提供的 context 不足或問題描述不精確 | 補充關鍵檔案和背景，收窄 focus 範圍 |

## 不適用情境

- 不取代 prompt 撰寫規範（見 prompt-best-practices.md）
- 不取代 harness 設定細節（見 harness-setup.md）
