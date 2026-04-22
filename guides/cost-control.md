# 指南：成本與 Token 控制

## 核心原則

每一份載入的 prompt 都佔用上下文空間（token），影響成本與推理品質。載入越多不代表越好——不相關的 context 會稀釋模型的注意力。

## Token 預算意識

| 元件類型 | 典型大小 | 說明 |
| --- | --- | --- |
| CLAUDE.md | ≤ 200 行（本 playbook 當下約 150） | 每次必載，含 `@policies/agent-security.md` inline |
| role | ~25 行 | 每次 1 個 |
| stack | ~60–90 行 | 只載相關的 |
| policy | ~30–50 行 | 只載適用的 |
| skill | ~40–60 行 | 1–3 個 |
| template | ~30–50 行 | 最多 1–2 個 |

行數只是粗估；token 實際大小依內容中英比例、表格密度浮動。若要精確量測，用 `wc -w` 或把檔丟進 tokenizer。

**典型最小組合**（system + 1 role）：~200 行
**典型完整組合**（system + role + stack + skill + template）：~350–400 行

## 控制策略

### 載入時

- 只載入與當前任務直接相關的元件
- 不確定是否需要時，先不載——需要時再補
- 同一技術領域的 stack 只載 1 份（如 `frontend-react` 和 `frontend-vue` 不同載）

### 對話中

- 對話過長時開新對話，帶入關鍵檔案而非整段紀錄
- 避免反覆貼入大段程式碼——引用檔案路徑讓 agent 自行讀取
- 迭代超過 3 輪仍未收斂時，退一步檢查是 Prompt、Context 還是 Harness 的問題

### 交接時

- 只傳遞決策結論與產出物，不搬整段對話歷史
- 使用 `skills/agent-handoff.md` 的交接格式

## 跨模型成本

使用 Codex 或 Gemini plugin 會產生額外成本，應在效益明確時才啟用：

| 動作 | 成本等級 | 何時值得 |
| --- | --- | --- |
| Gemini 全 codebase 掃描 | 高 | 架構審計、重構影響分析（涉及 10+ 檔案） |
| Codex adversarial review | 中 | 設計提案或架構決策的挑戰審查 |
| Codex rescue（平行子任務） | 中 | Claude 卡住或需要獨立第二意見 |
| Codex review（標準 code review） | 低-中 | 需要跨模型交叉驗證的變更 |

簡單任務（單檔修改、小範圍 bug fix）不需要啟動跨模型協作。

## 常見浪費

| 行為 | 影響 | 替代方案 |
| --- | --- | --- |
| 載入所有 stack 和 policy | token 爆量，判斷品質下降 | 只載當前任務需要的 |
| CLAUDE.md 寫太多介紹和常識 | 每次對話都付出固定成本 | 只寫規則和約束 |
| 對話中反覆修正同一問題 | 累積大量低價值 context | 開新對話重新組裝 |
| 小任務啟動 Gemini 全掃描 | 高成本低收益 | 只在涉及 10+ 檔案或跨模組時使用 |
