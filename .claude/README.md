# playbook maintainer 內用目錄

此目錄 `playbook/.claude/` 是 **playbook 自身開發 / maintainer 自用**，不暴露給消費端專案：

- `skills/playbook-audit/` — maintainer 用的 audit workflow skill
- `settings.local.json` — maintainer 個人 harness 設定（本機）

## 消費端勿誤接

消費端專案接 playbook 時：

- `setup.sh` 只 symlink `playbook/symlink/agents/*` 和 `playbook/symlink/hooks/*` 到消費端專案根的 `.claude/`
- 此 `playbook/.claude/` 目錄**不會**被 setup.sh 讀取或 symlink 過去
- 消費端也不應 symlink 整個 `playbook/.claude/` 目錄（會把 maintainer 自用的 skill 掃進消費端 session）

若要讓消費端也能用某個 skill / subagent / hook，正確做法是把檔案搬到 `playbook/symlink/` 下對應目錄，並更新 `setup.sh` 的 wiring。
