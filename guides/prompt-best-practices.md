# 指南：Prompt Best Practices

此檔說明如何維護這套 AI agent prompt library，避免 prompt 漂移、互相衝突或過度膨脹。

## 核心原則

- 每份 prompt 僅承擔單一責任
- 跨檔共用規則只寫一次
- 規則應可獨立理解，不依賴隱含前文
- 優先使用正面指令，避免模糊否定句
- 預設載入最小必要組合，避免 prompt 過重

## 分層原則

- `core`
  - `CLAUDE.md`（根目錄）、`roles/`、`skills/`、`templates/`
- `overlay`
  - `policies/`、`stacks/`

各層職責：

| 層 | 回答的問題 | 不該包含 |
| --- | --- | --- |
| `CLAUDE.md` | 全域穩定規則 | 特定角色或技術棧 |
| `roles/` | 誰來思考、負責哪些輸出 | 技術棧限制、工作方法 |
| `stacks/` | 用什麼技術、有哪些限制 | 角色職責、工作流程 |
| `skills/` | 怎麼做某件事 | 技術選型、專案政策 |
| `policies/` | 專案或團隊既定規範 | 通用最佳實踐 |
| `templates/` | 輸出格式、上下文輸入 | 角色職責、工作方法 |

為了保持正交性，stack 不進 role、policy 不進 skill、方法不進 stack。
`database`、`cache`、`eventing`、`infra` 等 stack 會跨多個角色共用，併進 role 只會增加重複與耦合。

## 撰寫規則

- **元件檔**（`roles/`、`stacks/`、`skills/`、`policies/`、`templates/`）應盡量控制在 100 行以內
- **`CLAUDE.md`**：官方建議**上限 200 行**（超過會稀釋指令遵從率）；本 playbook 追求更嚴格的精簡
- **`SKILL.md`** (`.claude/skills/<skill>/SKILL.md`)：官方建議 **500 行內**；長內容拆到同目錄的 reference.md、examples.md 等 supporting files，靠引用載入
- **`README.md`** 與**元指南** (`guides/*.md`)：不受嚴格限制，但仍須避免冗餘，能拆附錄就拆
- 元件檔超過 100 行時，優先拆分：
  - 將範例移到 `examples/` 或 `templates/`
  - 將專案既定規範移到 `policies/`
  - 將跨檔共用規則上移到 `CLAUDE.md`
- 規則描述使用中文，技術名詞保留英文
- 範例應服務於理解，不應成為主體

## 避免事項

- 不要把 overlay 假裝成通用規則；不適用就應拆掉或改寫
- 不要把技術棧限制寫進 `role`
- 不要把專案政策寫進 `skill`
- 不要把工作方法寫進 `stack`
- 不要在多個檔案重複同一條規則
- 不要同時載入互斥的 prompt

## Claude Code 原生機制

本 playbook 的 prompt library 與 Claude Code 的原生機制互補：

| 機制 | 用途 | 與 playbook 的關係 |
| --- | --- | --- |
| `@path` import | CLAUDE.md 可用 `@path/to/file` 引入其他檔案（相對引入者位置；最多 5 層遞迴） | 消費端 `CLAUDE.md` 僅以 `@playbook/CLAUDE.md` 引入本 playbook 基底；role / stack / skill / policy **不要** 用 `@` 預載，改由 LLM 按任務情境決定是否 Read 入 context（避免每次對話都付固定 token 成本） |
| `.claude/rules/` | 路徑條件式規則（frontmatter `paths` 欄位） | 適合單一專案的 file-specific 規則，與 playbook 的通用 prompt 互補 |
| `.claude/skills/` | 可被 Claude 自動偵測或 `/skill-name` 呼叫的技能 | playbook 的 `skills/` 是 prompt library，`.claude/skills/` 是 harness 層技能 |
| `.claude/agents/` | 獨立 context 的 subagent | playbook 的 subagent 定義在 `symlink/agents/`，供消費端 symlink 到自己的 `.claude/agents/` |

## 維護檢查

調整 prompt 後，至少確認：

- `CLAUDE.md` 的入口說明是否仍正確
- 新增或改名的檔案是否有同步更新引用
- 新規則是否與既有 prompt 重複或衝突
- 該規則是否放在正確層級
