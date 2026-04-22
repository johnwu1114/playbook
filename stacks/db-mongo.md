# 技術棧提示詞：MongoDB

## 定位

報表、事件落地、資料收集與非關聯式查詢。**不作為交易型主力資料庫**。

## 技術棧

- 資料庫：MongoDB（Replica Set）
- 驅動：MongoDB.Driver（C#）
- AWS 託管：DocumentDB（相容模式）

## 與業界預設不同之處

| 類別 | 慣例 | 範例 |
| --- | --- | --- |
| Database | camelCase | `foundation`, `promotion` |
| Collection | camelCase | `orderLogs`, `settlementReports` |
| 欄位 | camelCase | `createdAt`, `orderId` |
| C# Entity | PascalCase + `Entity` 後綴 | `OrderLogEntity` |

時間欄位一律 UTC。

## 必守紅線

- 跨服務資料存取一律走 API 或事件，各服務獨立資料庫
- 用 DocumentDB 時注意與 MongoDB 的相容性限制（例：transaction 支援有限）
- Document 設計優先照查詢模式，避免深層巢狀

> 資料落點見 `policies/data-placement.md`。

## 不適用情境

不用於需要強一致性的交易流程；不主導前端、API 表層、快取策略。
