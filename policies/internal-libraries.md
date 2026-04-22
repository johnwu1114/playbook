# 政策提示詞：內部共用 Library

## 用途

記錄內部共用 library 中**從呼叫端看不出來**的 convention 覆蓋與行為差異。使用方式以 library README 與既有呼叫為準，本檔不重複。

## 記錄範圍

以下類型的行為在呼叫端不可見，但會影響資料儲存、查詢或執行期行為，應在本檔登記：

- **序列化 convention 覆寫**：例如 enum 改以字串而非整數儲存、日期強制 ISO 8601、null 欄位是否寫入
- **命名自動映射**：例如 entity 類別名自動轉成資料表 / collection 名（後綴去除 + 命名風格轉換），需明確指定時透過 attribute 覆蓋
- **DI 生命週期差異**：例如封裝後注入的 context 與底層 client 生命週期不同，直接注入底層 client 會跳過封裝層的 convention
- **呼叫側預設值**：例如預設 timeout、retry、pagination size 與原廠 SDK 不同

## 條目格式

每個 library 一個段落，包含：

- library 名稱與用途一句話
- 逐條列出「從呼叫端看不出來」的行為：呼叫端預期 vs 實際行為 vs 影響範圍
- 需要明確覆蓋時的寫法（attribute、option、DI 註冊方式）

## 新增條目原則

- 只收錄「從呼叫端看不出來、且會造成資料或行為不一致」的規則
- 通用使用方式（CRUD、分頁、註冊）走 library README 與既有程式碼，不放本檔
- 新增條目時附上能觸發該行為的最小範例或指向實際程式碼位置

## 不適用情境

不使用團隊內部共用 library 的外部 / 開源專案。
