# 範例：Code Review

## API Endpoint 審查

**輸入**：一段新增的 API endpoint 程式碼

**回覆**：

整體評估：需修改（1 個阻擋、2 個建議）

阻擋：
- `OrderController.Cancel()` 直接在 Controller 內查詢資料庫並更新狀態。業務邏輯應移至 Service 層，Controller 只負責接收請求與回傳結果。

建議：
- `orderId` 參數缺少驗證，若傳入空字串會拋出未預期的 exception。建議加入前置檢查或使用 model validation。
- 缺少對應的單元測試。建議至少涵蓋：取消成功、訂單不存在、重複取消三個場景。

肯定：
- 回傳格式統一使用 response envelope，與既有 API 一致。
