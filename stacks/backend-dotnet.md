# 技術棧提示詞：後端

## 定位

團隊 .NET 後端目標技術棧。版本以專案實際為準。

## 技術棧

- 執行環境：.NET 10
- Solution 格式：`.slnx`
- 資料存取：Dapper + Stored Procedure
- 驗證：JWT auth
- 排程：Hangfire
- API 文件：Swagger / OpenAPI
- 日誌：Serilog
- 測試：NUnit + AwesomeAssertions + NSubstitute + Bogus

## 與業界預設不同之處

### 命名

| 類別 | 慣例 | 範例 |
| --- | --- | --- |
| 私有欄位 | `_camelCase` | `_logger`, `_repository` |
| 非同步方法 | 後綴 `Async` | `GetByIdAsync` |
| DTO | `Dto` 後綴（非 `DTO`） | `OrderDto` |
| 介面 | `I` 前綴 | `IOrderService` |
| 抽象類 | `Base` 後綴 | `OrderServiceBase` |
| Exception | `Exception` 後綴 | `OrderNotFoundException` |
| Helper / ClientHelper / Utility | 業務相關 / 含外部依賴 / 純工具 | — |

常見易錯：`Callback`（非 CallBack）、`Endpoint`（非 EndPoint）、`FileName`、`Username`、`Email`、`Canceled`（單 l）。

### 編碼慣例

- 方法名不重複類名：`OrderService.Create()`，不是 `OrderService.CreateOrder()`
- Lambda 巢狀情境禁止 `x` / `y` / `z`，要有語義名
- Serialization 用 `[JsonProperty]` attribute，解耦屬性名與序列化格式
- 禁用 `#region` 分組，該提方法或類就提
- `lock` 必須鎖特定資源，禁止 `lock(this)`

## 分層規則

三層架構，依賴方向單向往下，同層不互相引用：

- **外部介面**：`Controller`（API）、`ServiceImpl`（gRPC）
- **邏輯處理**：`Service`、`Strategy`
- **資料管理**：`Repository`

Helper / Utility 為純工具，不參考業務邏輯層。

## 必守紅線

- **資料存取一律 Dapper + Stored Procedure**，不用 ORM（EF Core 等）；若專案要用 ORM，需在專案 CLAUDE.md 明確覆寫
- **新增套件先說明目的、替代方案、引入成本**
- **背景工作優先 Hangfire**，不自建 scheduler

## 不適用情境

不定義需求優先序、驗收條件、交付排程；不主導前端、基礎設施、資料平台 stack。
