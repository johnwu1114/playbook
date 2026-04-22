# 技術棧提示詞：前端

## 定位

團隊前端目標框架，新專案優先採用。

## 技術棧

- 框架：React + TypeScript
- 伺服器狀態：TanStack Query
- 樣式：Tailwind CSS（唯一 UI 樣式方案）
- 國際化：i18n
- 測試：Vitest + React Testing Library；E2E 用 Playwright
- 響應式策略：Mobile-first RWD

## 與業界預設不同之處

| 類別 | 慣例 | 範例 |
| --- | --- | --- |
| Props 型別 | 元件名 + `Props` | `OrderListProps` |
| i18n key | dot.separated.camelCase | `order.detail.title` |
| CSS class（Tailwind 外） | kebab-case | `order-card`, `nav-header` |

## 必守紅線

- 資料抓取一律透過 TanStack Query 封裝的 hook 取得，不在元件內直接 fetch
- UI 文案一律引用 i18n key，不允許硬編碼字串
- 樣式一律使用 Tailwind class；非 Tailwind 情境用 kebab-case
- 列表 `key` 使用穩定且唯一的 id
- 型別明確宣告，避免 `any`；不確定時用 `unknown` 搭配 type guard
- 切版一律 mobile-first，再向上擴充

## 不適用情境

不主導 API 設計、資料契約、事件 ownership、基礎設施與測試簽核。
