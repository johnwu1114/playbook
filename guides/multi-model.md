# 指南：多模型協作

## 核心原則

不同模型有不同的強項。選擇模型時，考慮任務特性而非品牌偏好。本 playbook 的 prompt 設計以模型中立為目標，但實際行為會因模型而異。

## 預期 Plugin

本 playbook 的部分 skill 和流程依賴以下 Claude Code plugin。未安裝時相關功能會退化，但 playbook 仍可運作。

| Plugin | 來源 | 用途 | 主要命令 / agent type |
| --- | --- | --- | --- |
| `codex`（openai-codex） | `openai/codex-plugin-cc` | 對抗式審查、獨立第二意見、平行子任務 | 命令：`/codex:adversarial-review`、`/codex:review`、`/codex:rescue`<br>agent type：`codex:codex-rescue` |
| `cc-gemini-plugin` | `thepushkarp/cc-gemini-plugin` | 超大 context 的全 codebase 分析、架構審計 | 命令：`/gemini`<br>agent type：`cc-gemini-plugin:gemini-agent` |

> **Last verified**：2026-04-19。plugin 命令會隨版本變動，若發現 skill 觸發失敗，先查 plugin 更新；修正後更新此日期。
> **命名區別**：`/<plugin>:<command>` 是使用者直接觸發的 slash command；`<plugin>:<agent>` 是透過 Agent tool 的 `subagent_type` 參數 dispatch 的 agent type。兩者不可互換。

Codex / Gemini 的詳細命令見下方「Plugin 對照」。

## 模型特性與適用場景

| 模型 | 強項 | 適合的任務 |
| --- | --- | --- |
| Claude（Opus/Sonnet） | 深度推理、長 context、指令遵從 | 複雜實作、架構設計、code review |
| Gemini | 超大 context window、跨檔分析 | 全 codebase 掃描、架構審計、文件生成 |
| Codex / GPT | Batch 處理、快速迭代 | 批量重構、平行任務、第二意見 |

## 協作模式

### 主從模式

一個模型主導，其他模型提供輔助：

- **Claude 主導 + Gemini 輔助**：Claude 做實作，Gemini 做 codebase 掃描和影響分析
- **Claude 主導 + Codex 輔助**：Claude 做架構設計，Codex 做平行子任務或第二意見

### 交接模式

不同模型負責不同階段，用 `skills/agent-handoff.md` 控制交接：

1. Gemini 做全 codebase 分析 → 產出摘要
2. Claude 基於摘要做設計與實作
3. Codex 做獨立的 code review

### Review 交叉模式

實作與審查由不同模型執行，避免自己做又自己審：

- Claude 實作 → Codex review
- Codex 實作 → Claude review

## Prompt 相容性

本 playbook 的 prompt 設計原則：

- 使用明確的結構（角色、約束、輸出格式），各模型都能理解
- 避免依賴特定模型的隱含行為（如 Claude 的 artifact 格式）
- 交接時只傳結論和產出物，不依賴特定模型的對話格式

### 已知差異

| 行為 | Claude | Gemini | GPT/Codex |
| --- | --- | --- | --- |
| 優先順序遵從 | 嚴格 | 中等 | 中等 |
| 長 prompt 處理 | 穩定 | 穩定（更大 window） | 可能截斷 |
| 繁體中文品質 | 高 | 高 | 中等 |
| Tool use | 原生支援 | 原生支援 | 原生支援 |

## Subagent vs Plugin：跨模型的正確機制

| 機制 | 模型選擇 | 用途 |
| --- | --- | --- |
| **Subagent**（`.claude/agents/`） | 只能 Claude 系列（opus / sonnet / haiku） | 獨立 context 做專責任務，Claude 自動 dispatch |
| **Plugin agent** | 可接第三方模型（Codex、Gemini） | 透過 plugin 呼叫非 Anthropic 模型 |

- 需要 Claude 系列內的分工（如 Haiku 做快速掃描、Opus 做深度推理）→ 用 subagent
- 需要跨模型協作（如 Claude 實作 + Gemini 掃全 codebase + Codex review）→ 用 plugin
- 兩者可混用：subagent 做 Claude 內部分工，plugin 做跨模型交叉驗證

## Plugin 對照

本 playbook 透過 Claude Code plugin 呼叫非 Anthropic 模型。以下是各 plugin 的具體命令與觸發時機：

### Codex（`openai-codex`）

| 命令 | 用途 | 何時用 |
| --- | --- | --- |
| `/codex:adversarial-review` | 對抗式審查：挑戰設計選擇、壓測假設、找失敗路徑 | 設計提案完成後（搭配 `skills/architecture-design-review.md`）；code review 發現複雜邏輯時 |
| `/codex:review` | 標準 code review | 需要獨立第二意見的 code review |
| `/codex:rescue` | 將任務委派給 Codex 執行（bug 調查、修復、研究） | Claude 卡住或需要平行子任務時 |
| `/codex:status` | 查看背景任務進度 | 背景任務執行中 |
| `/codex:result` | 取得完成的任務結果 | 背景任務完成後 |

### Gemini（`cc-gemini-plugin`）

| 命令 / 機制 | 用途 | 何時用 |
| --- | --- | --- |
| `/gemini` | 呼叫 Gemini CLI 做長 context 分析 | 需要掃描全 codebase、跨檔追蹤資料流、生成文件 |
| `cc-gemini-plugin:gemini-agent`（plugin agent） | 以 Gemini 做獨立的 codebase 分析任務 | 架構審計、重構影響分析、全局相容性檢查 |

### 觸發建議

playbook 中以下 prompt 會建議觸發跨模型協作：

| Prompt | 觸發條件 | 建議動作 |
| --- | --- | --- |
| `symlink/agents/code-reviewer.md` | 變更超過 5 個檔案或涉及架構調整 | Gemini 全 codebase 影響分析 |
| `symlink/agents/code-reviewer.md` | 涉及複雜邏輯或演算法 | Codex 對抗式審查（`/codex:adversarial-review`） |
| `symlink/agents/security-reviewer.md` | 認證/授權流程重大變更 | Codex 對抗式審查（找攻擊路徑） |
| `symlink/agents/migration-reviewer.md` | 複雜資料搬遷或狀態轉換邏輯 | Codex 對抗式審查（壓測失敗路徑與回退假設） |
| `symlink/agents/qa-checker.md` | 未驗證項目且無法靠現有測試覆蓋 | 委派 Codex 撰寫補充測試（`/codex:rescue`） |
| `skills/architecture-design-review.md` | 設計提案完成、使用者同意審查 | Codex adversarial + Gemini 全局分析平行執行 |

## Plugin 不可用時的降級路徑

若 plugin 未安裝或當前 session 無法觸發，各流程的降級規則：

| 原流程 | 缺什麼 | 降級做法 |
| --- | --- | --- |
| `skills/architecture-design-review.md`（多模型審查） | Codex 或 Gemini 任一 | 剩下的模型執行審查，彙整輸出標示「⚠️ 某模型不可用」 |
| 全部多模型不可用 | 全部 plugin | 改用 `skills/architecture-review.md` 做單模型評估 |
| Code review 需獨立第二意見 | Codex | 改請另一位工程師做人工 review，或延後到 plugin 可用時再跑 |
| 全 codebase 影響分析 | Gemini | 改用 `symlink/agents/code-reviewer.md` 針對變更檔 + 明顯依賴做有限範圍分析 |

**通則**：plugin 是增強，不是前置條件。任何 skill / subagent 若依賴 plugin，應在輸出中**明確標示降級**，不靜默 skip。

## 不適用情境

- 單模型即可完成的簡單任務不需要刻意引入多模型
- 模型選擇不確定時，預設使用 Claude
