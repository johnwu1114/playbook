# 技術棧提示詞：PostgreSQL

## 定位

團隊目標資料庫，新專案優先採用。既有 MSSQL 服務逐步遷移至此。

## 技術棧

- 資料庫：PostgreSQL 16+
- 資料存取：Dapper + Stored Procedure（.NET）、Npgsql（直接）
- Migration：DbUp（embedded SQL）
- AWS 託管：RDS for PostgreSQL

## 與業界預設不同之處

### 命名（snake_case + **沿用 MSSQL 團隊的前綴慣例**，非 PostgreSQL 社群常見做法）

| 類別 | 慣例 | 範例 |
| --- | --- | --- |
| 資料表 | snake_case 複數 | `orders`, `user_roles` |
| 欄位 | snake_case | `created_at`, `order_id` |
| 預存程序 | `usp_{動作}_{對象}` | `usp_get_order_by_id` |
| 函式 | `fn_{動作}_{對象}` | `fn_calculate_balance` |
| 索引 | `ix_{table}_{columns}` | `ix_orders_created_at` |
| 唯一索引 | `ux_{table}_{columns}` | `ux_users_email` |
| 檢查約束 | `ck_{table}_{rule}` | `ck_orders_amount_positive` |

> `usp_` / `ux_` 這類前綴是團隊從 MSSQL 遷移過來的決策，非 PostgreSQL 社群預設。

### 精度與型別

- 時間欄位一律 `TIMESTAMPTZ`（**禁用 `TIMESTAMP`**，確保時區一致）
- 法幣金額：`NUMERIC(18,6)`
- 加密貨幣金額：`NUMERIC(28,18)`

## 必守紅線

- 跨服務資料存取一律走 API 或事件，各服務獨立資料庫
- 應用層一律參數化查詢，禁止拼接 raw SQL
- Migration 走 DbUp 管理

> 資料落點見 `policies/data-placement.md`；Migration 命名與部署順序見 `policies/delivery-defaults.md`。

## 不適用情境

不主導前端、API 表層、快取策略、事件驅動、基礎設施。
