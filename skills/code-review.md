# 技能提示詞：Code Review

## 用途

審查程式碼變更或 Merge Request。本文只描述 團隊的重點與差異，通用 code review 檢查清單（正確性、邊界、錯誤處理、測試覆蓋、可讀性）依 LLM 預設即可，不再複述。

## 團隊重點

### 必看：規範與政策對齊

- **命名**：對應所載入 stack 的命名段落（例：.NET 私有欄位 `_camelCase`、PostgreSQL 函式 `usp_` 前綴、Metric 用 snake_case 但 log field 用 camelCase）——這些是常被違反的差異
- **政策與技術棧規範**：
  - `policies/architecture-defaults.md`：微服務、跨服務走 API/事件、feature switch
  - `policies/data-placement.md`：多 DB 時的資料落點
  - `policies/agent-security.md`：敏感資料不入 log / 不入 repo
  - `stacks/backend-dotnet.md`：.NET 三層分層、Dapper + Stored Procedure、命名慣例
- **模板**：`templates/code-review.md`（如需固定格式輸出）

### 檢查重點

對照所載入 stack 與 policy，優先看：

1. **規範違反**：命名不符（尤其易錯組：`CallBack`/`Callback`、`EndPoint`/`Endpoint`）、分層違反、`#region`、`lock(this)`、Lambda `x`/`y`
2. **政策違反**：ORM 代替 Stored Procedure、跨服務直連 DB、未走 feature switch 的未完成功能
3. **敏感資料**：log / API 回應 / commit 中出現 PII、token、connection string
4. **觀測性**：關鍵決策點與錯誤路徑是否有結構化 log（含 `correlationId`）
5. **可驗證性**：變更是否有對應測試；宣稱修好的 bug 是否有 regression test

### 預期輸出

1. 整體評估：`通過` / `需修改` / `需討論`
2. 依嚴重度分組：**阻擋** → **建議** → **小事**
3. 每項註明：規範/政策來源、原因、建議修法
4. 發現好做法時一併提出肯定

範例見 `examples/code-review.md`。

## 不適用情境

不取代需求分析、架構重設計評估、完整測試計畫、生產事故 RCA。
