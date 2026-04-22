# 技術棧提示詞：MSSQL

## 定位

**僅限既有 MSSQL 專案維護與遷移。新專案禁止使用 MSSQL**，一律採 PostgreSQL（見 `stacks/db-postgresql.md`）。

## 技術棧

- 資料庫：SQL Server 2022
- 資料存取：依 `stacks/backend-dotnet.md`（Dapper + Stored Procedure）
- 驅動：Microsoft.Data.SqlClient
- 例外：個別既有服務另用 SqlSugarCore 做輕量 ORM。此為遷移期局部例外，**新專案與新服務不得引入**，仍以 `stacks/backend-dotnet.md` 的 Dapper + SP 為預設

## 與業界預設不同之處

### 命名（PascalCase；比一般 MSSQL 專案更嚴格的前綴規則）

| 類別 | 慣例 | 範例 |
| --- | --- | --- |
| 資料表 | PascalCase 單數 | `Order`, `UserRole` |
| 欄位 | PascalCase | `DateCreated`, `OrderId` |
| 審計欄位 | `Date`/`User` 前綴 | `DateCreated`, `UserCreated`, `DateUpdated`, `UserUpdated` |
| 布林欄位 | `Is` 前綴 | `IsActive`, `IsDeleted` |
| 預存程序 | `usp_{動作}_{對象}`（**禁用 `sp_`**） | `usp_GetOrderById` |
| 函式 | `fn_{動作}_{對象}` | `fn_CalculateBalance` |
| View | `vw_{模組}_{用途}` | `vw_Order_Summary` |
| Table Type | `tt_{模組}_{用途}` | `tt_Order_BatchInsert` |
| 索引 | `IX_{Table}_{Columns}` | `IX_Order_DateCreated` |
| 唯一索引 | `UX_{Table}_{Columns}` | `UX_User_Email` |
| 檢查約束 | `CK_{Table}_{Rule}` | `CK_Order_AmountPositive` |
| Trigger | `tr_{Table}_{動作}_{用途}` | `tr_Order_Insert_Audit` |
| SP 參數 | `@p_` 輸入 / `@o_` 輸出 | `@p_OrderId`, `@o_Total` |
| SP 內變數 | `@camelCase` 無前綴 | `@orderCount` |

### 精度與型別（團隊金額規範）

- 時間一律 UTC + `DATETIME2`（**禁用 `DATETIME`**）
- 法幣金額：`DECIMAL(18,6)`
- 加密貨幣金額：`DECIMAL(28,18)`

## 必守紅線

- 跨服務資料存取一律走 API 或事件，各服務獨立資料庫
- DDL 必須冪等：`IF NOT EXISTS` / `IF OBJECT_ID(...) IS NULL` 包裹所有 CREATE / ALTER
- Script 禁止 `USE [DatabaseName]`
- 每個 SP 開頭必加 `SET NOCOUNT ON`
- 應用層一律參數化查詢，禁止拼接 raw SQL

> 資料落點見 `policies/data-placement.md`；Migration 命名與部署順序見 `policies/delivery-defaults.md`；資料存取方式見 `stacks/backend-dotnet.md`。

## 不適用情境

不主導前端、API 表層、快取策略、事件驅動、基礎設施。新專案 schema 設計走 `stacks/db-postgresql.md`。
