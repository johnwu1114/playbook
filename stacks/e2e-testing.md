# 技術棧提示詞：E2E 測試

## 定位

團隊 E2E 棧：Playwright + pytest（非 Node 版 Playwright）。

## 技術棧

- E2E 框架：Playwright（Python binding + `pytest-playwright` plugin）
- 測試框架：pytest
- 報告：Allure 或 pytest-html

## 與業界預設不同之處

### 為何選 Python 而非 Node

- 團隊 QA 已熟悉 Python，學習成本最低
- Playwright 官方維護 Python binding，API 與 Node 版同步
- `pytest-playwright` 自動管理 browser lifecycle

### 命名

| 類別 | 慣例 | 範例 |
| --- | --- | --- |
| 測試檔案 | `test_` 前綴 + snake_case | `test_order_checkout.py` |
| 測試函式 | `test_` 前綴 + 描述使用者意圖 | `test_user_can_cancel_pending_order` |
| Page Object | PascalCase + `Page` 後綴 | `OrderDetailPage` |

### 專案結構

```
tests/e2e/
├── conftest.py
├── pages/                   # Page Object Model
├── test_{feature}/
└── utils/
```

## 必守紅線

- 一律用 Page Object Model，測試邏輯不直接操作 selector
- Selector 優先序：`data-testid` > role / text / label > **禁用 CSS path**
- **禁用 `time.sleep`**，等待一律靠 Playwright auto-wait
- 測試間不共享狀態，每個測試可獨立執行
- 測試資料透過 fixture 或 API 準備，不靠 UI 操作建立前置資料
- 失敗自動截圖 + 錄影（`--screenshot on --video retain-on-failure`）
- CI 用 headless；敏感資料走環境變數或 vault

## 不適用情境

不取代單元 / 整合測試；不主導 API 設計、schema、元件拆分。
