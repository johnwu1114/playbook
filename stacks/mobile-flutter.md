# 技術棧提示詞：Flutter

## 定位

**團隊目標行動端框架**，新功能優先 Flutter。原生 iOS/Android 走維護 + 逐步遷移。

## 技術棧

- 語言：Dart（SDK ^3.9）
- 狀態管理：flutter_bloc
- 路由：go_router（不用 Navigator 1.0）
- DI：get_it + injectable
- 網路：dio
- Code Gen：freezed + json_serializable + build_runner
- 儲存：flutter_secure_storage、shared_preferences
- 國際化：slang
- 推播：Firebase Messaging + flutter_local_notifications
- 分析：Firebase Analytics / Crashlytics / Performance
- Lint：very_good_analysis
- 測試：flutter_test、bloc_test、mocktail

## 與業界預設不同之處

### 命名

| 類別 | 慣例 | 範例 |
| --- | --- | --- |
| BLoC Event | PascalCase + 過去式或動詞 | `OrderFetched`, `LoginRequested` |
| BLoC State | PascalCase + 狀態描述 | `OrderLoading`, `OrderLoaded`, `OrderError` |
| Freezed Union | PascalCase + factory | `OrderState.loading()`, `OrderState.loaded(data)` |
| i18n key | dot.separated.camelCase | `order.detail.title` |

### 分層

`lib/` 採 Clean Architecture：`app/`（entry、router、theme）、`core/`、`data/`、`domain/`、`presentation/{module}/{bloc,pages,widgets}/`、`l10n/`。

## 必守紅線

- 狀態管理一律 BLoC pattern，BLoC 不直接依賴 UI
- 資料模型用 freezed + json_serializable 生成
- DI 用 get_it + injectable，**不手動 register**
- UI 文案一律走 slang
- 網路錯誤統一處理，不在各頁面分別 catch
- Code generation 後的 `.g.dart` / `.freezed.dart` **需 commit**
- 測試至少覆蓋 BLoC 邏輯（bloc_test）+ 關鍵 widget（flutter_test）

## 不適用情境

不主導後端 API、schema、基礎設施、交付流程。原生平台特定問題見 `stacks/mobile-android.md` / `stacks/mobile-ios.md`。
