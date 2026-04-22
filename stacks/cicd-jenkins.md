# 技術棧提示詞：CD — Jenkins + Groovy

## 定位

團隊 CD（部署、環境晉升、審批）。跨階段紅線見 `stacks/cicd.md`。

## 技術棧

- `Jenkinsfile`（Declarative Pipeline 為主）+ Jenkins Shared Library（Groovy）
- Shared Library 結構範例見 `examples/cicd-shared-library.md`

## 與業界預設不同之處

### 命名

| 類別 | 慣例 | 範例 |
| --- | --- | --- |
| Shared Library function / var | camelCase | `deployToEks()`, `dockerRegistry` |
| Stage name | 描述部署階段 | `Deploy to UAT`, `Promote to Prod` |
| Parameter | UPPER_SNAKE_CASE | `TARGET_ENV`, `IMAGE_TAG` |
| Jenkins 介面上的參數 | PascalCase | `Branch`, `TargetEnv` |

### Groovy 慣例（團隊踩坑）

- 環境變數一律加 `env.` 前綴（`env.BRANCH_NAME`，不裸用 `BRANCH_NAME`）
- Shell 變數轉義：`\$` shell 變數、`${env.X}` Groovy 變數
- 錯誤檢查：`sh(script: "cmd", returnStatus: true)` 取狀態碼
- Declarative 為預設，複雜邏輯才用 `script {}` 區塊

## 必守紅線

- 共用邏輯抽進 Shared Library，`Jenkinsfile` 只描述 stage 順序與參數
- 部署到 Prod 必有人工審批 stage（`input` step）
- **環境晉升用同一 artifact，不重新建置**（DEV → UAT → RC → PROD）
- Secret 走 Jenkins Credentials，不進 `Jenkinsfile` / Shared Library

## 不適用情境

不主導 CI（見 `stacks/cicd-gitlab.md`）、GitOps 同步（見 `stacks/cicd-gitops.md`）。
