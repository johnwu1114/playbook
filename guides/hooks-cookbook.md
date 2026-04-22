# 指南：Hooks Cookbook

Playbook 附帶一組通用 hooks，位於 `symlink/hooks/`。`setup.sh` 會把它們 symlink 到消費端專案的 `.claude/hooks/`，並把內建的 hooks wiring 寫成消費端的 `.claude/settings.json`（整檔由 playbook 管）。跑完 setup 就能用。

此檔是索引與取捨說明；hook 腳本本身有註解說明觸發時機與行為。

## 設計原則

- **偵測、不規定**：`auto-format` 依副檔名與專案檔案選 formatter；`pre-commit-test` auto-detect 測試命令（不接受任意 command）
- **Fail open for tooling gaps**：工具沒裝就跳過（exit 0），避免誤擋 Claude
- **Fail closed for security**：`secret-guard`、`dangerous-bash` 命中就擋
- **Override 為純資料**：config 只接受 pattern 陣列與布林 flag；任何會被 `bash -c` 執行的值都不接受——放 repo 內也 RCE-safe
- **Bash only，無額外依賴**：不要求裝 jq / node / python

## Trust boundary：override 為什麼可以放 repo

Hook 在 Claude 每個 tool call 前執行，若 config 被 `source` 或值直接 `bash -c`，repo 裡的 branch 就能注入任意 shell——這等於每個 checkout 都是 RCE 機會。

本 playbook 的設計邊界：

- **Config 在 repo 內**：`.claude/playbook-hooks.conf`，團隊共用、commit 進 repo
- **純資料格式**：每行 regex 解析為 `KEY=VAL` 或 `KEY[]=VAL`；**永不 `source`**
- **白名單 key**：只有這幾個 key 會被讀（其他一律丟棄）：
  - `SECRET_PATH_EXTRA[]`、`SECRET_CONTENT_EXTRA[]` — 純 ERE pattern
  - `DANGEROUS_EXTRA[]` — 純 ERE pattern
  - `MIGRATION_EXTRA[]` — 純 ERE pattern
  - `AUTO_FORMAT_DISABLED` — 布林 (`1` 關掉)
  - `PRECOMMIT_TEST_ENABLED` — 布林 (`1` 打開；命令由 hook 自己 auto-detect)
- **無 shell 執行路徑**：值本身永遠被當字串塞進 regex 比對或布林判斷，不進 `eval` / `bash -c` / `source`
- **後果**：branch 頂多能改 pattern（tighten/loosen）或 flip flag，不能注入 shell。`PRECOMMIT_TEST_COMMAND` 這種會執行任意命令的 key **已刪除**，就是為了保住這條邊界

## 啟用步驟

1. `./playbook/setup.sh` — symlink `.claude/hooks/` + 寫入 `.claude/settings.json`（純 bash，無 python/jq 依賴）
2. （可選）`cp playbook/templates/playbook-hooks.conf.example .claude/playbook-hooks.conf` 並編輯、commit
3. 重開 Claude Code session

### `.claude/settings.json` 與專案自訂的分工

- **`.claude/settings.json` 由 playbook 管（整檔接管）**：setup.sh 每次都會校驗內容；若與 playbook 版本不同會 overwrite（升級 playbook 時自動跟上）。**請勿手動編輯此檔**，改動會被下次 setup 覆蓋
- **`.claude/settings.local.json` 放專案自訂**：Claude Code 原生會把 local 疊在 project settings 之上，優先序更高。放這裡：
  - 專案特有的 `permissions.allow` / `permissions.deny`
  - 專案 `env`
  - 額外的 hook wiring（例如指向 `./scripts/my-audit.sh` 的自訂 hook）

#### 既有 consumer 接入 playbook 的遷移

消費端專案在接 playbook 前已有自訂 `.claude/settings.json` 時，`setup.sh` 會 overwrite，舊設定會丟失。接入流程：

1. 先 `cat .claude/settings.json` 備份內容
2. 跑 `bash playbook/setup.sh`（playbook hooks wiring 寫入 `.claude/settings.json`）
3. 把備份裡**非 hooks 的部分**（`permissions`、`env`、自訂 hook 等）搬到 `.claude/settings.local.json`
4. 若備份裡本來就有不同的 hooks wiring，評估要保留（搬 local）還是由 playbook 預設取代

若團隊共用的 hook / permission 想進 playbook 預設，比自行搬 local 更乾淨的做法：提 PR 進 playbook，讓所有 consumer 都受惠。


## 內建 Hooks

### `secret-guard.sh`

- **時機**：`PreToolUse`，wired 到 `Write|Edit|MultiEdit` **及** `Bash`
- **Write/Edit**：檢查 `file_path` 是否為敏感路徑；掃描整個 tool input 是否含 secret-like 內容
- **Bash**：額外抽出 `>`/`>>`/`tee`/`cp`/`mv`/`install`/`rsync`/`dd of=` 的目標路徑檢查，避免用 shell 繞過
- **變數目標**：若抽到的 target 含 `$VAR` / 命令展開 / `~` tilde，直接擋（靜態檢查無法驗證實際路徑，避免 `target=$HOME/.ssh/id_rsa; tee "$target"` 這類繞過）
- **Override**：`SECRET_PATH_EXTRA[]`、`SECRET_CONTENT_EXTRA[]`
- **限制**：shell target 抽取仍是啟發式——複雜 quoting、`eval`、`base64 -d | sh` 這類間接執行仍可能繞過。主要防線仍是 approval mode

### `dangerous-bash.sh`

- **時機**：`PreToolUse`、matcher `Bash`
- **行為**：
  - **結構化檢查**：tokenize 命令後判定 `rm -r...-f...`（旗標順序不拘）、`git push --force`/`-f`/`--force-with-lease`
  - **Wrapper 處理**：strip `command`/`exec`/`builtin` 前綴；basename 絕對路徑（`/usr/bin/git` → `git`）；遞迴拆 `bash -c '<payload>'` / `sh -c '...'` / `zsh -c '...'` 的 payload 再檢查
  - **Compound 拆分**：依 `&&` / `||` / `|` / `;` / `&` 切 segment 個別檢查（segment delimiter 用 `\001` 八進位以相容 BSD tr）
  - **Regex 層**：`--no-verify`、`DROP TABLE`、`TRUNCATE TABLE`、`chmod -R 777`、`mkfs.*`、fork bomb 等模式
- **Override**：`DANGEROUS_EXTRA[]`（追加 regex pattern）
- **限制**：不做完整 shell parsing；`eval "$var"`、`base64 -d | sh`、heredoc 注入等間接執行仍可繞過。結構化檢查只看單層遞迴，`bash -c "bash -c 'rm -rf /'"` 這類多層巢套會漏

### `auto-format.sh`

- **時機**：`PostToolUse`、matcher `Write|Edit|MultiEdit`
- **行為**：依副檔名跑對應 formatter — JS/TS/JSON/MD/CSS 走 `biome` → `prettier`；Python 走 `ruff` → `black`；Go 走 `gofmt`；Rust 走 `rustfmt`；Shell 走 `shfmt`
- **偵測順序**：專案設定檔優先（例 `biome.json`）；否則依 PATH 找可用工具
- **Override**：`AUTO_FORMAT_DISABLED=1` 關掉
- **風險**：formatter 改動不在 Claude 對話裡顯示 diff — 團隊要接受「format 是可信自動化」

### `pre-commit-test.sh`

- **時機**：`PreToolUse`、matcher `Bash`，僅在命令包含 `git commit`（非 `--amend`）時觸發
- **預設**：**不執行**。需在 `.claude/playbook-hooks.conf` 設 `PRECOMMIT_TEST_ENABLED=1` 才啟用
- **命令**：啟用後由 hook **自己 auto-detect**，不接受任意 config：
  - `package.json` 有 `"test"` script → `npm test --silent`
  - `pyproject.toml` 含 pytest 設定 或 `pytest.ini` → `pytest -x --no-header -q`
  - `go.mod` → `go test -count=1 ./...`
  - `*.csproj` → `dotnet test --nologo -v quiet`
  - 否則靜默跳過
- **風險**：每次 commit 都跑 → 專案的 `test` script / pytest suite 要夠快；完整 CI 留給 pipeline
- **客製**：若 auto-detect 不符合（例：要跑 `pnpm test:unit` 而非 `npm test`），fork playbook 改 hook script 或提 PR——不走 config，避免 RCE route

### `migration-warn.sh`

- **時機**：`PreToolUse`、matcher `Write|Edit|MultiEdit`
- **行為**：碰到 `migrations/`、`alembic/versions/`、`prisma/migrations/` 等路徑時**列印提醒**（rollback、兩階段部署、非阻塞 DDL、相容性）
- **不擋**，只警告
- **Override**：`MIGRATION_EXTRA[]`

## 對應政策

| Hook | 對應 `policies/` |
| :-- | :-- |
| `secret-guard` | `agent-security.md` — 禁止把 secret 寫入檔案（涵蓋 Write 與 Bash） |
| `dangerous-bash` | `agent-security.md` — 禁破壞性指令、禁 `--no-verify` |
| `migration-warn` | `architecture-defaults.md` — DB 先部署、零停機、rollback |
| `auto-format` | `stacks/*.md` — 團隊 formatter 規範 |
| `pre-commit-test` | 各 stack 的驗證規範 |

## Regression tests

`symlink/hooks/tests.sh` 是手動回歸測試集，涵蓋：

- 所有 `rm -r/-f` 旗標順序變體 + 目標比對
- `git push --force` / `-f` / `--force-with-lease` 變體
- 正規命中的 `--no-verify` / `DROP TABLE` / `TRUNCATE` 等
- secret-guard 對 Write/Edit 路徑與 Bash 重導向路徑的雙重覆蓋
- Override 機制的 RCE 防護：`.claude/hooks-config.sh` 絕不被 `source`、unknown key 不做 command substitution、已退役的 `PRECOMMIT_TEST_COMMAND` key 即使被寫入也不會被執行
- pre-commit-test 的 auto-detect + enabled flag：npm/pytest/go/dotnet 四種 layout 各自的 pass/fail/no-op 行為、`--amend` 略過、非 `git commit` 不觸發

維護規則：**新增 hook 或修改 pattern，必須補對應測試**。

執行：

```bash
cd playbook && bash symlink/hooks/tests.sh
```

## 維護

- Playbook 更新但 hook 檔名未變 → 消費端既有 symlink 自動指向新版，不需重跑 setup
- 新增 / 重命名 / 移除 hook 或改動 `.claude/settings.json` 的 wiring → 消費端必須重跑 `bash playbook/setup.sh`（見 `README.md` 的「更新 playbook」段）
- 新增 pattern：改 `symlink/hooks/*.sh` + 補 regression test，下次 session 自動生效
- 新增 hook：在 `symlink/hooks/` 加檔 + 在 `setup.sh` 的 `wire_hooks_settings` 內把它 wire 到對應 matcher + 補 cookbook 條目 + 補 regression tests

## 已知限制

- **啟發式、非沙盒**：所有 hook 都可以被 `eval`/`bash -c` 注入、變數展開、quoted 字串等手法繞過。主要安全邊界仍是 approval mode + review
- **subagent 同樣觸發 hooks**：subagent 的 tool call 也會觸發主 session 的 PreToolUse/PostToolUse，hook 輸入含 `agent_id`/`agent_type` 可區分來源。但 `tools:` 宣告仍是額外限制，建議 reviewer 類 subagent 維持唯讀工具集
- **file_path 解析**：`get_json_string` 是簡化的 sed 解析，極端 JSON 轉義可能抓不到；真的依賴結構化欄位的 hook（secret-guard 的 Write 路徑檢查）在這情況會退化為僅內容掃描
