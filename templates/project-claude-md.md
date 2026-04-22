# 模板：專案 CLAUDE.md

## 用途

當專案以 submodule 引用共用 playbook（位於 `playbook/`）時，作為專案根目錄 `CLAUDE.md` 的起點。

## 最小範本（建議起點）

直接跑 setup script（可重複執行）：

```sh
bash playbook/setup.sh
```

會建立：
- `CLAUDE.md`（一行指到 `@playbook/CLAUDE.md`）
- `AGENTS.md` / `GEMINI.md` symlink 到 `CLAUDE.md`（跨 CLI 一致）
- `.claude/agents/<name>.md` — 為 `playbook/symlink/agents/` 下每個 subagent 建立逐檔 symlink（Claude Code 只從專案根 `.claude/` 讀）
- `.claude/hooks/<name>.sh` — 為 `playbook/symlink/hooks/` 下每個 hook 建立逐檔 symlink

`setup.sh` 會把 hooks wiring 寫入 `.claude/settings.json`（整檔由 playbook 管，請勿手動編輯），跑完即可用 secret-guard / dangerous-bash / auto-format 等 hook。專案自訂 permissions / env / 額外 hook 放 `.claude/settings.local.json`（Claude Code 會疊加）；hooks 行為 override（擴充擋的 pattern、啟用 pre-commit-test 等）放 repo 內 `.claude/playbook-hooks.conf`，純資料格式、團隊共用。詳見 `playbook/guides/hooks-cookbook.md`。

playbook 的全域規則、語氣、組裝規則自動生效。role / stack / skill / policy 由 LLM 依任務按需載入，專案不預先宣告。

> `playbook/symlink/` 是消費端專用目錄；`playbook/.claude/` 是 playbook 自己維護用，消費端不需接。
> symlink 目前僅支援 macOS / Linux。Windows 團隊另外處理。

## 當專案需要覆寫時

若專案有與 playbook 預設不同的規則，在 `@` 之後加一段「專案覆寫」：

```markdown
@playbook/CLAUDE.md

## 專案覆寫

- 資料存取用 EF Core 而非 Dapper，覆寫 `playbook/stacks/backend-dotnet.md` 的資料存取紅線
- 前端仍維護 Vue，見 `playbook/stacks/frontend-vue.md`
- 所有對外 API 需經 internal gateway，詳見內部 wiki
```

## 填寫原則

- **只寫與 playbook 預設不同的地方**；相同的全部省略
- **不預先宣告技術棧 / policy 清單**；LLM 會從專案程式碼與任務情境自行判斷
- **規則優先序**：專案 `CLAUDE.md` 的「專案覆寫」段為專案級 delta，同層以「後出現者覆蓋前者」語意疊在 `@playbook/CLAUDE.md` 之上。完整層級關係見 `playbook/CLAUDE.md` 的「優先順序」段
- 若不確定要不要寫，先不寫；發現 LLM 誤判再補

## 不適用情境

- 外部 / 開源專案，不引用本團隊 playbook
- 臨時腳本或 PoC 專案（用 `templates/task-context.md` 即可）
