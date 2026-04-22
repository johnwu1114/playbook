# 技能提示詞：架構設計審查

## 用途

設計提案（design doc）完成後、進入 implementation plan 前，透過多模型平行審查驗證設計假設與全局相容性。

**載入時機**：brainstorming 後進入規劃前、architect 產出 design proposal 後、重大技術選型需多角度驗證時。

## 適用條件

- 已有完整或接近完整的 design doc
- 設計涉及新模組、服務邊界調整、資料流變更、或重大技術選型
- 使用者同意進行審查（非強制關卡）

## 審查維度（對 design doc 的提問）

通用審查面向（失敗模式、邊界職責、演進性 vs YAGNI）依 LLM 預設即可。團隊聚焦：

- **假設驗證**：設計依賴的假設是否成立？隱含前提？假設失效時影響？
- **全局相容性**：與 `policies/architecture-defaults.md`、對應 stack 命名規範、既有模組慣例是否一致？部署順序與向下相容？
- **並行與一致性**：資料一致性、部分失敗、回滾安全性、重試冪等性、依賴降級行為

## 多模型協作流程

### 前置

1. 完整 design doc（建議用 `templates/design-proposal.md`）
2. 相關 policy（至少 `policies/architecture-defaults.md`）
3. 涉及的 stack 限制

### 執行步驟

**1. 建議觸發（呈現給使用者）**

> 設計文件已完成。建議進行多模型架構設計審查 — Codex 從對抗角度挑戰設計假設與失敗路徑，Gemini 從全局角度分析與現有架構的相容性。這不是必要步驟，但對涉及新模組或服務邊界調整的設計建議執行。要進行嗎？

**2. 準備 review context**：design doc 全文 + 關鍵決策與取捨理由 + 已知約束與假設。

**3. 平行 dispatch**

- **Codex adversarial**（`/codex:adversarial-review`）：挑戰設計選擇、壓測假設、分析失敗路徑、質疑是否有更簡單的替代方案
- **Gemini 全局**（`cc-gemini-plugin:gemini-agent`）：盤點現有相關模組與介面、分析影響範圍、檢查慣例一致性、識別未提及但會被影響的元件

兩者平行，互不依賴。

**4. Claude 彙整（固定格式）**

```
## 架構設計審查結果

### 整體評估
[可進入規劃 / 建議調整後再進 / 需要重新設計]

### 共識問題
> Codex 和 Gemini 都指出的問題，可信度最高
- [問題描述 + 對應 design doc 段落 + 建議]

### 設計挑戰（Codex adversarial）
> 假設風險、失敗路徑、替代方案
- [問題描述 + 對應假設或決策點 + 嚴重度 + 建議]

### 全局影響（Gemini）
> 相容性、影響範圍、慣例一致性
- [問題描述 + 受影響模組 + 影響範圍 + 建議]

### 衝突意見
> 兩者看法不同的地方，需使用者判斷
- [Codex 觀點 vs Gemini 觀點 + 判斷建議]

### 建議調整
- [具體設計修改項目，依優先順序排列]
```

每個 finding **必須回指 design doc 的具體段落、假設或模組**。無法對應來源的推測不列入共識問題。

**5. 使用者決定**：調整設計（可再次審查）或接受現狀（進入 implementation plan）。

### 退化處理

- 單模型不可用：用可用模型執行，彙整中省略該區塊並標示 `⚠️ [模型名稱] 不可用`
- 兩者都不可用：改用 `skills/architecture-review.md` 做單模型評估

## 不適用情境

- 單一模組內部實作細節
- 設計文件尚在探索階段
- 純 UI/UX 變更
- 已有 code diff 的架構審查 → 用 `skills/architecture-review.md`
- 不取代需求分析、交付排程、RCA
