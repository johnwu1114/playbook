# 模板：需求規格

## 格式

- API 契約使用 OpenAPI 描述
- 若已安裝 OpenSpec（見 `guides/openspec-integration.md`），可用 `/opsx:propose` 展開為完整 proposal + spec + tasks

## 結構

### 使用者故事

- 角色：`<誰>`
- 目標：`<想做什麼>`
- 價值：`<為什麼重要>`

### 驗收條件

- Given：`<前提條件>`
- When：`<觸發動作>`
- Then：`<預期結果>`

### API 契約（如適用）

- Endpoint：`<method + path>`
- Request：`<參數與型別>`
- Response：`<回傳結構>`
- 錯誤碼：`<錯誤情境與對應 code>`
