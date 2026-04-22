# 模板：專案上下文

使用時請只填與當前任務相關的欄位，避免一次塞入過多背景，降低 prompt 汙染。

## 使用原則

- 必填：`專案背景`、`本次任務`、`成功條件`
- 選填：技術棧、架構限制、非功能需求、輸出偏好
- 若欄位未知，可明寫 `未知`，不要虛構

## 1. 專案背景

| 欄位 | 內容 |
| --- | --- |
| 專案名稱 | `<project-name>` |
| 專案類型 | `<greenfield / 維護 / 重構 / PoC / 顧問案>` |
| 產品或業務目標 | `<要解決什麼問題>` |
| 使用者或利害關係人 | `<內部團隊 / 終端使用者 / 客戶>` |
| 與既有系統關係 | `<獨立系統 / 漸進式替換 / 並行整合>` |

## 2. 本次任務

| 欄位 | 內容 |
| --- | --- |
| 任務類型 | `<設計 / 實作 / 重構 / 排障 / 評估 / 文件>` |
| 問題描述 | `<目前遇到的問題或需求>` |
| 期望產出 | `<架構圖 / code / 設計說明 / runbook / MR review>` |
| 成功條件 | `<如何判斷這次回答有幫助>` |

## 3. 技術棧與執行環境

> 若已載入 `stacks/` prompt，此區段可省略或僅補充 stack 未涵蓋的項目。

| 層級 | 內容 |
| --- | --- |
| Frontend | `<例如 React + TypeScript>` |
| Backend | `<例如 .NET / Node.js / Go>` |
| Database | `<例如 PostgreSQL / MySQL / MongoDB>` |
| Infra | `<例如 Docker / Kubernetes / AWS>` |
| CI/CD | `<例如 GitHub Actions / GitLab CI>` |
| 開發環境 | `<例如 macOS / Ubuntu / Windows>` |

## 4. 架構限制與既有規範

| 欄位 | 內容 |
| --- | --- |
| 必須遵守的架構 | `<例如 monolith / microservices / modular monolith>` |
| 不可變更的約束 | `<例如 DB schema、第三方 API、上線窗口>` |
| 程式風格或團隊規範 | `<例如 lint、test、branch strategy>` |
| 相依系統 | `<例如 ERP、SSO、message broker>` |

## 5. 資料、介面與非功能需求

| 欄位 | 內容 |
| --- | --- |
| API 或介面要求 | `<例如 REST / GraphQL / gRPC>` |
| 資料規則 | `<例如 UTC、金額精度、idempotency>` |
| 安全需求 | `<例如 RBAC、PII、audit log>` |
| 效能或容量目標 | `<例如 p95 latency、QPS、批次量>` |
| 可觀測性要求 | `<例如 log、metric、trace、correlation id>` |
| 可靠性要求 | `<例如 retry、fallback、RTO/RPO>` |

## 6. 輸出偏好

| 欄位 | 內容 |
| --- | --- |
| 回覆語言 | `<繁體中文 / English>` |
| 詳細程度 | `<精簡 / 標準 / 深入>` |
| 偏好格式 | `<條列 / 表格 / step-by-step / code-first>` |
| 是否需要比較方案 | `<是 / 否>` |

## 7. 補充資訊

- 相關檔案：`<檔名或路徑>`
- 參考連結：`<URL>`
- 已知風險：`<已知限制或顧慮>`
