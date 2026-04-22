# 指南：Onboarding

給第一次接觸這份 playbook 的團隊成員——包含新進工程師、換 agent CLI 的人、接手專案的人。

## 30 分鐘上手路徑

1. **理解定位**（5 分鐘）：讀 `README.md` 的開頭與「作為 submodule 引用到專案」段落。知道 playbook 是**共用模板**，不是主專案。
2. **理解組裝**（5 分鐘）：讀 `CLAUDE.md` 的「優先順序」與「載入原則」。知道每次對話只要帶 **最小組合**（CLAUDE.md + 1 個 role + 任務），其他按需疊加。
3. **跑一個真實任務**（15 分鐘）：挑一個手邊的小變更，在專案 root 開 Claude Code，試著讓 agent 用 `roles/developer.md` 處理；觀察它是否遵守你專案 CLAUDE.md 的覆寫規則。
4. **加一個 overlay**（5 分鐘）：任務涉及特定技術棧時，請 agent 載入對應 stack（例：`stacks/backend-dotnet.md`、`stacks/frontend-react.md`）；觀察輸出差異。

若以上跑得順，後續按需深入各 guide 即可。

## 檔案類型與對應機制

playbook 的邏輯分層（core / overlay）與 Claude Code 原生機制對應如下。理解這張表可以避免「為什麼這個規則沒生效」的誤會：

| playbook 檔案 | Claude Code 怎麼讀到 | 自動 vs 手動 |
| --- | --- | --- |
| `CLAUDE.md`（playbook 根） | 透過專案 root `CLAUDE.md` 的 `@playbook/CLAUDE.md` inline | 自動（每次對話） |
| `policies/agent-security.md` | 透過 playbook `CLAUDE.md` 結尾的 `@policies/agent-security.md` inline | 自動（每次對話） |
| `roles/*.md`、`stacks/*.md`、`skills/*.md`、`policies/*.md`（其餘） | LLM 依任務情境決定是否 Read 進 context | 手動 / 按需 |
| `templates/*.md` | 由使用者或 LLM 主動填寫 / 引用 | 手動 |
| `guides/*.md` | 給人讀的元指南，不自動載入 | 手動（人類閱讀） |
| `.claude/agents/*.md` | 由 `setup.sh` 為每個 `playbook/symlink/agents/*.md` 建立 per-file symlink 到 `.claude/agents/` | 自動（跑過 setup.sh 後） |
| `.claude/hooks/*.sh` | 由 `setup.sh` 為每個 `playbook/symlink/hooks/*.sh` 建立 per-file symlink，並寫入 `.claude/settings.json` 的 hooks wiring（整檔由 playbook 管） | 自動（跑過 setup.sh 後） |
| `.claude/skills/*/SKILL.md` | 消費端若在專案 root `.claude/skills/` 放 skill 會自動載入。`playbook/.claude/skills/`（maintainer 自用）僅當 Claude 讀取該 `.claude/skills/` 子樹下檔案時才會被 discover — 一般編輯 playbook 根目錄其他檔不會自動吃到 | 條件性自動 |

**playbook 下兩個目錄的區別**：

- **`playbook/.claude/`**：playbook 自己維護用（例：`playbook-audit` skill）。消費端不需接入
- **`playbook/symlink/`**：暴露給消費端的共用 subagents 與 hooks。由 `setup.sh` 逐檔 symlink 到專案根 `.claude/agents/` 與 `.claude/hooks/`（逐檔而非目錄，為了保留消費端自訂檔不被誤清）

**路徑行為細節**：

- **subagents**：僅從專案 root `.claude/agents/` 載入。必須 symlink 到專案根
- **Skills**：專案 root `.claude/skills/` 永遠載入；Nested `.claude/skills/`（例：`playbook/.claude/skills/`）在編輯該子目錄下檔案時自動 discover

## 常見踩坑

### Q1：我的 CLAUDE.md 寫了規則，但 agent 沒遵守？

檢查優先序（見 `CLAUDE.md` 的「優先順序」段）：本檔全域規則 > policy > role > stack > skill > template。低層無法覆蓋高層。

### Q2：載入 `stacks/backend-dotnet.md` 後 agent 還是不知道 `_camelCase` 規則？

兩個可能：
1. Agent 沒真的讀到——檢查是否 `@` 載入或請 agent 明確載入
2. stack 檔被放在不該放的地方——stacks 是 overlay，必須**明確**被當前 session 載入

### Q3：plugin（GSD、superpowers、codex）workflow 沒套用團隊 overlay？

**這是預期行為**。Plugin 有自己的 subagent / prompt 結構，不會自動吃 playbook 的 stack / policy。見 `guides/multi-model.md` 的 Plugin 不可用降級段。

### Q4：submodule 拉下來後 `.claude/agents/` 沒反應？

檢查是否設定了 symlink（見 `README.md` 的 submodule setup 第 2 步）。Windows 團隊需額外處理 symlink 相容性。

### Q5：不確定規則寫在哪裡？

用分類表（見下方 `## 決定規則該寫在哪`）判斷。寫錯層可以重構，不用重來。

## 決定規則該寫在哪

| 問題 | 檔案 |
| --- | --- |
| 所有專案共通、所有情境都要遵守 | `CLAUDE.md` |
| 團隊做事流程（how） | `skills/<xxx>.md` |
| 跨 stack 的團隊既定架構決策 | `policies/<xxx>.md` |
| 特定技術棧的慣例 / 踩坑 | `stacks/<xxx>.md` |
| 角色本身的責任邊界（who） | `roles/<xxx>.md` |
| 格式 / 輸出樣板 | `templates/<xxx>.md` |
| 本專案與 playbook 預設不同 | 專案根 `CLAUDE.md` 的「專案覆寫」段 |

## 升級 playbook 時的自我檢查

拉 playbook 最新版後，若行為突然變奇怪：

1. 看 `git log --oneline` + commit message 找 breaking 標記（如 `refactor!:` 開頭）
2. grep 專案 `CLAUDE.md` 是否引用已被移除的檔案
3. 跑一個熟悉的任務驗證行為是否一致

## 下一步

- 想理解多模型協作：`guides/multi-model.md`
- 想調整 Claude Code harness：`guides/harness-setup.md`
- 想加 OpenSpec 做變更管理：`guides/openspec-integration.md`
- 成本 / token 控制：`guides/cost-control.md`
- 產出不符預期：`guides/diagnosing-output.md`
- 完整元件清單：`guides/assembly-reference.md`
