# 技能提示詞：交付流程

## 用途

涉及分支策略、Merge Request、發布流程、部署與維運交接時使用。

## 團隊重點

### 先確認是否已有 policy

若專案有固定交付規範，以該 policy 為準（`policies/delivery-defaults.md` 或專案自訂）。沒有 policy 再套通用最小流程。

### 分析面向

- 分支策略與合併管制
- Commit / MR 慣例
- Build → artifact → promotion（環境晉升用同一 artifact，不重建）
- 資料庫部署順序與回滾（見 `policies/architecture-defaults.md`：DB 先於應用）
- 上線準備：**監控與告警檢查是必選，不是選項**
- 估時需包含：實作、部署、驗證、MR 處理、review 時間

### 預期輸出

- 建議流程路徑 + 關鍵檢查點 + 負責人 + 失敗風險
- 無規則涵蓋的邊界情境，需明說並給出最小合理建議

## 不適用情境

不取代需求訪談、驗收條件定義、應用架構細節、完整測試案例設計、RCA。
