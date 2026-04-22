# 政策提示詞：交付預設

## 用途

當專案已明確採用以下交付政策時載入。此檔描述的是團隊既定交付規範，不是通用交付最佳實踐。

## 政策內容

### 分支流程

- 功能分支：`feat/{ticket-id}-short-description`
- 修復分支：`fix/{ticket-id}-short-description`
- 緊急修復：`hotfix/{ticket-id}-short-description`
- 主分支受保護，變更僅透過 MR 合併

### Commit 慣例

- 格式：`type(scope): description`
- 類型：`feat`、`fix`、`refactor`、`test`、`docs`、`chore`
- `scope` 為選填，多模組 repo 建議填寫

### 部署順序

1. DEV：彈性部署，但部署共用服務前需通知團隊
2. UAT：從 DEV 建置產物晉升；臨時發布需在測試後回滾
3. RC：UAT 驗收完成後重新建置，並將該產物晉升至 RC
4. PROD：從 RC 產物晉升，不重新建置

### 資料庫部署

- 資料庫變更需在應用變更之前部署
- Migration 檔案命名：`{version}_{description}.sql`
- 每次 migration 需考慮回滾策略

## 使用規則

- 若實際專案的 branch、release 或 migration 規則不同，不應載入本檔
- 若僅部分流程相同，應複製後改寫為專案自己的 policy 檔
- 此檔用來描述固定交付規範，不取代 `skills/delivery-workflow.md` 的流程分析方法

## 不適用情境

- 尚未確立 release flow 的新專案
- 採 trunk-based development 或與此不同的 promotion model
- 僅需一般性流程建議、不需套用既定團隊規範的情境
