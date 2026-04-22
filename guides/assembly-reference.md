# 組裝參考手冊

此檔從 CLAUDE.md 抽出，提供完整的角色、技術棧、技能、模板列表。
組裝順序與載入原則見 `CLAUDE.md`。

## 角色選擇

選一個最接近的主要角色，同一輪只用一個：

| 問題類型 | 角色 |
| --- | --- |
| 要做什麼、怎麼定義完成 | `roles/ba.md` |
| 何時做、誰負責、風險在哪 | `roles/pm.md` |
| 頁面怎麼組、互動怎麼做 | `roles/frontend.md` |
| API、schema、流程怎麼設計 | `roles/backend.md` |
| 邊界怎麼切、方案怎麼取捨 | `roles/architect.md` |
| 權限、secret、PII、威脅怎麼管 | `roles/security.md` |
| 怎麼驗證、怎麼降低缺陷風險 | `roles/qa.md` |
| 怎麼穩定上線、怎麼觀測、怎麼避免再發 | `roles/sre.md` |
| 上述皆不明確，或同時橫跨多個面向 | `roles/developer.md`（fallback） |

所有角色路徑相對於 playbook 根目錄。

## Overlay：技術棧

當任務受特定技術棧限制時，補充對應 stack（overlay，不寫進 role）：

> **本清單為封閉集合。** 需選定某領域實作技術時，只能用下表內列出的 stack；catalog 外技術不得在任務現場自創。新增 stack 需提 PR 進 playbook；缺項遇急件時套用 `CLAUDE.md` 的「偏離例外」流程。

| 檔案 | 定位（語言/框架） | 何時載入 |
| --- | --- | --- |
| `stacks/backend-dotnet.md` | .NET 10 + Dapper + SP（團隊主力後端） | 產品後端 API、service、repository |
| `stacks/internal-tools-python.md` | Python + FastAPI（內部工具，不作為產品主後端） | DevOps API、自動化腳本、整合服務 |
| `stacks/frontend-react.md` | React + TS + TanStack Query + Tailwind（新專案優先） | 新前端專案、React 頁面與元件 |
| `stacks/frontend-vue.md` | Nuxt 3 / Vue 3（既有專案維護） | 既有 Vue/Nuxt 專案維護 |
| `stacks/db-postgresql.md` | PostgreSQL 16+（團隊目標資料庫，新專案優先） | 新專案 schema、關聯式資料存取 |
| `stacks/db-mssql.md` | SQL Server 2022（既有專案維護與遷移；新專案禁用） | 既有 MSSQL 服務、遷移作業 |
| `stacks/db-mongo.md` | MongoDB / DocumentDB（非交易型；報表、事件落地） | 報表、事件 log、非關聯式查詢 |
| `stacks/cache.md` | Redis（團隊唯一快取方案） | 快取設計、key 命名、TTL 規劃 |
| `stacks/eventing.md` | Kafka / AWS MSK（團隊唯一事件串流） | Producer/consumer、事件契約設計 |
| `stacks/infra.md` | AWS + Docker + EKS 基礎設施總覽 | 跨專項決策、基礎設施全貌 |
| `stacks/infra-k8s.md` | EKS 資源管理與 Helm chart 預設值 | K8s 資源、Helm values、ConfigMap/Secret |
| `stacks/iac.md` | Terraform（AWS + vSphere） | Terraform 模組、provider、state |
| `stacks/cicd.md` | CI/CD 索引 + 跨階段紅線 | 需要 CI/CD 概覽或跨階段政策 |
| `stacks/cicd-gitlab.md` | GitLab CI（建置、測試、產出 artifact） | `.gitlab-ci.yml`、build/test pipeline |
| `stacks/cicd-jenkins.md` | Jenkins + Groovy + Shared Library（CD） | Jenkins pipeline、部署腳本、環境晉升 |
| `stacks/cicd-gitops.md` | ArgoCD + Argo Rollouts + Helm（K8s GitOps） | GitOps 同步、Helm values、Canary 部署 |
| `stacks/monitoring.md` | EFK + Prometheus/Grafana/Loki | Log 欄位、Metric 命名、告警設定 |
| `stacks/e2e-testing.md` | Playwright + pytest（Python binding，非 Node 版） | E2E 測試撰寫、browser 自動化 |
| `stacks/mobile-flutter.md` | Dart + flutter_bloc（團隊目標行動端，新功能優先） | 新行動端功能、跨平台 app |
| `stacks/mobile-android.md` | Kotlin + MVVM（既有維護；新功能優先 Flutter） | 既有原生 Android 專案維護 |
| `stacks/mobile-ios.md` | Swift（既有維護；計畫遷 Flutter） | 既有原生 iOS 專案維護 |

### 互斥組合（不可同時載入）

- `stacks/frontend-react.md` 與 `stacks/frontend-vue.md`
- `stacks/backend-dotnet.md` 與 `stacks/internal-tools-python.md`（除非任務明確需要跨語言）
- `stacks/db-mssql.md`、`stacks/db-postgresql.md`、`stacks/db-mongo.md`（資料庫只選一個；多 DB 需搭配 `policies/data-placement.md`）
- `stacks/mobile-flutter.md` 與 `stacks/mobile-android.md` / `stacks/mobile-ios.md`（除非正在遷移）
- `stacks/cicd-gitlab.md`、`stacks/cicd-jenkins.md`、`stacks/cicd-gitops.md`：三個 platform 各對應一個階段（CI / CD / GitOps）。預設只載與當前任務階段最相關的一個避免 context 膨脹；跨階段任務（例：端到端 pipeline 追蹤）可同載多個

### 互補組合（可同時載入）

- `stacks/infra.md`（總覽）+ `stacks/infra-k8s.md`（K8s 細項）：K8s 任務通常兩者都需要
- `stacks/cicd.md`（索引 + 跨階段紅線）+ 任一 `cicd-*` platform stack：需要跨階段規則或入口時同載
- `stacks/iac.md` + `stacks/infra.md`（+ 必要時 `stacks/infra-k8s.md`）：平台 / 雲資源變更
- `stacks/monitoring.md` + 服務所在的 backend / infra stack：觀測性任務（log 欄位、metric 命名、告警）
- `stacks/e2e-testing.md` + 對應 frontend stack：E2E 測試撰寫、瀏覽器自動化

未出現在互斥或互補清單中的 stack（如 `monitoring`、`iac`、`e2e-testing` 與大多數 backend/frontend 組合）為正交關係，依任務需求自由組合。

## Overlay：政策

當專案已有既定政策時，補充對應 policy（overlay，不取代 role 或 skill）：

| 檔案 | 定位 | 觸發條件 | 核心限制一句話 |
| --- | --- | --- | --- |
| `policies/agent-security.md` | agent 本身的安全邊界（與 `roles/security.md` 互補但不重疊） | 每次必載（透過 playbook `CLAUDE.md` 的 `@` inline） | 不輸出 secret、不執行破壞性指令、不繞過 safety hook；subagent 也會觸發 hooks，但 `tools:` 宣告仍是額外限制 |
| `policies/repo-layout.md` | 規範專案 repo 的根目錄佈局，root 盡量乾淨 | 新建 repo / scaffold 專案時預設載入；單檔 script、POC、文件型 repo 不載入 | `src/` / `ci/` / `docs/` / `playbook/` 子目錄分家；root 只留工具鏈入口檔（`.sln`、`package.json`、`pyproject.toml` 等） |
| `policies/architecture-defaults.md` | 團隊既定架構政策，不是通用最佳實踐 | 專案已明確採用微服務、gRPC/REST 分流等政策時載入；尚未決定架構方向時不載入 | 微服務 + 資料庫服務專屬；內部 gRPC / 外部 REST；無維護窗口、DB 先於應用；未完成功能走 feature switch |
| `policies/delivery-defaults.md` | 團隊既定交付規範，不是通用交付最佳實踐 | 專案採用此 branch / release / migration 規範時載入；規則不同時不應載入 | `feat/fix/hotfix/{ticket-id}` 分支；conventional commit；DEV→UAT→RC→PROD 晉升不重 build；migration 需 rollback 策略 |
| `policies/data-placement.md` | 多 DB 場景下的資料落點強制規範，不允許例外 | 專案同時使用 RDBMS 與 MongoDB 時載入；單一類型 DB 時不載入 | Transaction 流程一律 RDBMS；彈性欄位 / 事件 / 報表一律 MongoDB；判斷不明先回報確認 |
| `policies/internal-libraries.md` | 內部共用 library 中「從呼叫端看不出來」的 convention 覆蓋 | 使用團隊內部共用 library 時載入；外部 / 開源專案不載入 | 序列化 convention 覆寫、entity / 資料表名稱自動映射、封裝層與底層 client 的 DI 生命週期差異 |

## 技能選擇

當任務涉及特定工作流程時，補充 skill（與 role 和 stack 正交，可自由組合）：

| 階段 | Skill |
| --- | --- |
| 需求探索 | `skills/requirement-discovery.md` |
| 實作規劃 | `skills/implementation-planning.md` |
| 新專案 scaffold | `skills/project-bootstrap.md` |
| 除錯 | `skills/debugging.md` |
| 驗證 | `skills/verification.md` |
| Frontend SOP | `skills/frontend-delivery.md` |
| Backend SOP | `skills/backend-delivery.md` |
| QA 審查 | `skills/qa-review.md` |
| Agent 交接 | `skills/agent-handoff.md` |
| 架構評估 | `skills/architecture-review.md` |
| 架構設計審查 | `skills/architecture-design-review.md` |
| Code review | `skills/code-review.md` |
| 交付流程 | `skills/delivery-workflow.md` |

## 模板

所有模板統一放在 `templates/`，不區分 input/output — 誰產出、誰消費由流程決定：

| 模板 | 用途 |
| --- | --- |
| `templates/task-context.md` | 單次任務背景（最輕量） |
| `templates/change-context.md` | 單一變更（含範圍、影響） |
| `templates/project-context.md` | 專案全貌（最完整） |
| `templates/code-review.md` | Code Review 報告 |
| `templates/incident-rca.md` | RCA 報告 |
| `templates/design-proposal.md` | 設計提案 |
| `templates/requirement-spec.md` | 需求規格 |
| `templates/execution-plan.md` | 執行計畫 |
| `templates/handoff.md` | 交接文件 |

填寫時只保留和當前任務有關的欄位。

## 範例

單角色任務：

1. `CLAUDE.md`（自動載入） + `roles/backend.md`
2. `stacks/backend-dotnet.md` + `stacks/db-mssql.md`
3. `skills/backend-delivery.md`
4. 已填寫的 `templates/change-context.md` + 實際需求

多角色協作：

1. `CLAUDE.md`（自動載入） + `roles/architect.md`
2. `skills/implementation-planning.md` + `skills/agent-handoff.md`
3. `templates/execution-plan.md`
4. 已填寫的 `templates/change-context.md` + 實際需求

## Subagents

`symlink/agents/` 暴露給消費端、經 symlink 接到專案根 `.claude/agents/` 使用的專責 subagent，跑在獨立 context，不汙染主對話：

| Subagent | Model | 用途 |
| --- | --- | --- |
| `security-reviewer` | Sonnet | 安全風險審查（authn/authz/secret/PII） |
| `code-reviewer` | Sonnet | 獨立 context 的 code review，確保 writer/reviewer 分離 |
| `qa-checker` | Haiku | 驗收檢查、需求覆蓋、殘餘風險 |
| `migration-reviewer` | Sonnet | 資料庫 migration 的部署安全、可回退性、相容性與效能審查 |

使用方式：告訴 Claude「用 security-reviewer 審查這段程式碼」即可自動 dispatch。

## Hooks

`symlink/hooks/` 暴露給消費端、經 symlink 接到專案根 `.claude/hooks/` 使用的 PreToolUse / PostToolUse 腳本。不進 prompt 組裝，由 harness 在 tool event 觸發：

| Hook | 事件 | 作用 |
| --- | --- | --- |
| `secret-guard` | PreToolUse (Write/Edit/Bash) | 擋敏感路徑與 secret-like 內容 |
| `dangerous-bash` | PreToolUse (Bash) | 擋 `rm -rf`、force push、`DROP TABLE` 等破壞性指令 |
| `migration-warn` | PreToolUse (Write/Edit) | 碰 migration 檔時提醒 rollback / 兩階段部署 |
| `auto-format` | PostToolUse (Write/Edit) | 依副檔名跑 formatter |
| `pre-commit-test` | PreToolUse (Bash) | `git commit` 前跑 opt-in 測試指令 |

啟用：`setup.sh` 自動建立 symlink 並把內建的 hooks wiring 寫入 `.claude/settings.json`（整檔由 playbook 管；純 bash）。專案自訂放 `.claude/settings.local.json`。詳見 `guides/hooks-cookbook.md`。
