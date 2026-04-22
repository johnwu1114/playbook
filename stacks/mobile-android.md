# 技術棧提示詞：Android

## 定位

既有原生 Android 應用維護。**新功能優先評估 Flutter**（見 `stacks/mobile-flutter.md`）。

## 技術棧

- 語言：Kotlin（JVM 17）
- 平台：Android（compileSdk 34 / minSdk 30 / targetSdk 34）
- Build：Gradle（Kotlin DSL）+ Version Catalog
- 架構：MVVM + DataBinding（Clean Architecture：`data/` / `domain/` / `presentation/`，UDF + SSOT）
- DI：Koin
- 網路：Retrofit + OkHttp + Gson
- 影音：ExoPlayer（Media3）
- Firebase：Analytics / Crashlytics / Performance / Messaging / Firestore
- 測試：JUnit、MockK、Robolectric、Espresso
- Lint：KtLint；品質：SonarQube + JaCoCo

## 與業界預設不同之處

### 命名

| 類別 | 慣例 | 範例 |
| --- | --- | --- |
| Layout XML | snake_case + 類型前綴 | `activity_main.xml`, `fragment_order.xml` |
| Resource ID | snake_case | `tv_order_title`, `btn_submit` |

### 資源前綴

| 類別 | 前綴 | 範例 |
| --- | --- | --- |
| Drawable（圖示） | `ic_` | `ic_search` |
| Drawable（按鈕） | `btn_` | `btn_submit` |
| Drawable（背景） | `bg_` | `bg_card` |
| Layout | `activity_` / `fragment_` / `dialog_` / `item_` | `fragment_order.xml` |
| UI 元件 ID | 型別縮寫 + camelCase | `btnLogin`、`tvTitle`、`etPassword`、`ivAvatar` |

### 編碼慣例（團隊風格）

- Lambda 一律展開成多行，即使只有一行
- `if` / `when` 一律加大括號
- 無 wildcard import
- ViewModel **不持有 View 或 Context 參考**，Context 作第一參數傳入
- 網路呼叫透過 Repository 層封裝，ViewModel 不直接用 Retrofit
- Coroutines 優先於 RxJava

## 必守紅線

- 日誌一律 **Timber**，**禁止 `Log.v` / `print` / `println`**
- 例外處理用 `printAndReportException()`
- 測試至少覆蓋 ViewModel 邏輯（JUnit + MockK）

## 不適用情境

不主導後端 API、schema、基礎設施。新功能開發優先評估 Flutter。
