# 指南：Harness 設定

AI 協作的三個控制層：Prompt（怎麼說）、Context（知道什麼）、Harness（能做什麼）。
此檔說明 Harness 層的設定方式，讓團隊控制 agent 的行為邊界。

## Permission Mode

依任務風險選擇 agent 的自主程度。Claude Code 當前 `defaultMode` 支援：

| 模式 | 行為 | 適用情境 |
| --- | --- | --- |
| `default` | 寫入/Bash/MCP 需逐次確認 | 高風險操作：DB migration、正式環境部署、刪除資料 |
| `plan` | 只讀分析與規劃，不得修改檔案 | 探索階段、設計審查前 |
| `acceptEdits` | 檔案編輯自動通過，Bash/MCP 仍需確認 | 日常開發：寫 code、修 bug、重構 |
| `auto` | 由 classifier 決定；routine 放行、升權/未知工具會擋 | 有 CI 把關、大量批次 lint/修復；無互動 CLI 時會在連續被擋後中止 |
| `bypassPermissions` | 全部自動 | 僅在可棄的 sandbox / VM 使用，有完整 rollback |

選擇原則：

- 操作越危險，mode 越嚴格
- 有 CI / hook 把關時，可適度放寬
- 新導入團隊建議從 `default` 或 `plan` 開始，確認信任後逐步放寬至 `acceptEdits` / `auto`

## Hooks

Hooks 是在特定時機自動執行的檢查，確保 agent 的產出符合團隊標準。

常見用法：

- 檔案修改後自動跑 linter / formatter
- Commit 前自動跑測試
- 產出程式碼後自動跑型別檢查

範例（專案自訂放 `.claude/settings.local.json`；`.claude/settings.json` 由 playbook 整檔管理，見 `guides/hooks-cookbook.md`）：

```jsonc
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit",
        "hooks": [
          { "type": "command", "command": "pnpm lint --fix" }
        ]
      }
    ]
  }
}
```

設計原則：

- Hook 應快速執行，避免阻塞工作流
- Hook 失敗時 agent 應修正問題，而非跳過檢查
- 優先自動化團隊已有的品質關卡，不要為 hook 新增額外規則

## 風險等級與控制對照

| 風險等級 | 操作範例 | Permission Mode | Hook 建議 |
| --- | --- | --- | --- |
| 高 | DB migration、刪除資料、正式部署 | `default`（或 `plan` 僅審查） | 必須有測試 + review |
| 中 | API 設計、架構變更、新增依賴 | `acceptEdits` | lint + type check |
| 低 | 文件更新、格式調整、補充測試 | `auto` | lint |

## 何時該收緊

- agent 連續產出不符合預期的結果
- 操作涉及不可逆的變更
- 團隊對該領域的 AI 產出尚未建立信心

## 已知限制

- 寫入/Bash 有 PreToolUse hooks（`dangerous-bash.sh`、`secret-guard.sh`，見 `guides/hooks-cookbook.md`）做啟發式攔截；hooks 是啟發式非完整沙盒（作者自述可被變數展開、crafted quoting 繞過），approval mode + code review 仍是真正邊界。
- subagent（`.claude/agents/`）的 tool call 同樣會觸發主 session 的 PreToolUse hooks；hook 輸入含 `agent_id`/`agent_type` 可區分來源。reviewer 類 subagent 的 Bash 約束仍以 `tools:` 欄位 + prompt 文字為主。

## 何時可放寬

- CI 已涵蓋該類變更的驗證
- 團隊已驗證 agent 在該領域的產出穩定
- 有完整的 rollback 機制
