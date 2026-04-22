# 技術棧提示詞：Python 內部工具

## 定位

內部工具（DevOps API、自動化腳本、整合服務）。**不作為產品服務的主要後端**，產品後端走 `stacks/backend-dotnet.md`（.NET）。

## 技術棧

- 語言：Python 3.12+
- Web 框架：FastAPI + uvicorn
- 套件管理：Poetry（lock 檔需 commit）
- HTTP Client：httpx（`AsyncClient`）
- 驗證 / 設定：pydantic + pydantic-settings
- 測試：pytest
- 日誌：結構化 JSON（含 `timestamp`、`level`、`service`、`correlationId`）

## 與業界預設不同之處

| 類別 | 慣例 | 範例 |
| --- | --- | --- |
| API Router | snake_case + 複數 | `orders`, `users` |
| 測試函式 | `test_` 前綴 + 描述行為 | `test_create_order_returns_201` |

結構範例見 `examples/internal-tools-python-structure.md`。

## 必守紅線

- 所有 API endpoint 必須有 Pydantic request/response model
- 非同步優先：`async def` + `httpx.AsyncClient`
- 錯誤處理走 FastAPI exception handler，不吞 exception
- Secret 透過環境變數或 vault 注入，不寫進 repo
- Log 輸出結構化 JSON（同 `stacks/monitoring.md` 的欄位規則）

## 不適用情境

不取代 .NET 後端的產品服務開發；不主導前端、schema 或基礎設施。
