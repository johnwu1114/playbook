# 技能提示詞：架構評估

## 用途

評估系統邊界、服務職責、整合設計或架構取捨時使用。通用架構評估要點（模組耦合、API 邊界、可觀測性）依 LLM 預設即可。

## 團隊重點

### 先對照既有政策

- `policies/architecture-defaults.md`：微服務、資料邊界、內部 gRPC / 外部 REST、**無維護窗口**、feature switch、DB 先於應用
- `policies/data-placement.md`：資料落點（多 DB 環境）
- `stacks/backend-dotnet.md`（若為 .NET 專案）：三層分層規則

### 本專案特殊約束（如適用）

- 是否有既定 API 邊界與資料庫所有權規則？
- 是否有零停機或高可用硬性要求？
- 是否有既定部署順序或 feature switch 規則？

### 預期輸出

1. 建議方案
2. 為何符合既有架構（或偏離政策的原因）
3. 技術與維運成本
4. 引入的風險
5. 仍需驗證的假設

比較方案時列：技術影響、導入成本、維護成本、上線與故障風險。

> 固定輸出格式搭配 `templates/design-proposal.md`。

## 不適用情境

不取代 feature implementation 細節、交付排程、完整測試計畫、RCA。
