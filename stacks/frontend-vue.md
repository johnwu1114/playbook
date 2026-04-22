# 技術棧提示詞：前端（Vue）

## 定位

既有 Vue/Nuxt 專案維護用。新專案優先採用 React（見 `stacks/frontend-react.md`）。

## 技術棧

- 框架：Nuxt 3（Vue 3 Composition API + `<script setup>`）
- 語言：TypeScript
- 客戶端狀態：Pinia（`@pinia/nuxt`）
- 伺服器狀態：Nuxt 內建 `useFetch` / `useAsyncData`（**不引入 TanStack Query**）
- 樣式：Tailwind CSS
- UI 元件庫：Vant（行動端專用）
- 國際化：vue-i18n / `@nuxtjs/i18n`
- 測試：Vitest + `@vue/test-utils` + `@nuxt/test-utils`；E2E 用 Playwright
- 響應式：Mobile-first RWD

## 與業界預設不同之處

| 類別 | 慣例 | 範例 |
| --- | --- | --- |
| Pinia Store | `use` + 名詞 + `Store` | `useOrderStore` |
| Props 型別 | 元件名 + `Props` | `OrderListProps` |
| Emit 事件 | kebab-case | `update:modelValue`, `item-selected` |
| i18n key | dot.separated.camelCase | `order.detail.title` |

**選擇差異**：伺服器狀態不引入 TanStack Query，一律走 Nuxt 內建 composable；React stack 則相反。

## 必守紅線

- 資料抓取一律透過 `useFetch` / `useAsyncData` 封裝
- Props 與 Emit 用 `defineProps<T>()` / `defineEmits<T>()` 搭配型別
- UI 文案一律走 vue-i18n
- 樣式一律 Tailwind class；非 Tailwind 情境用 kebab-case
- `v-for` 的 `:key` 使用穩定且唯一的 id
- Server-side 邏輯放 `server/`，設定集中在 `nuxt.config.ts`

## 不適用情境

不主導 API 設計、資料契約、基礎設施、測試簽核。
