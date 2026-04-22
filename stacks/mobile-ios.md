# 技術棧提示詞：iOS

## 定位

**既有原生 iOS 應用，計畫逐步遷移至 Flutter**（見 `stacks/mobile-flutter.md`）。新功能優先評估 Flutter，既有功能維護仍以 Swift 為準。

## 技術棧

- 語言：Swift
- 套件管理：CocoaPods（`Podfile` 版本需鎖定）+ Bundler
- 部署：Fastlane
- CI：GitLab CI

## 與業界預設不同之處

| 類別 | 慣例 | 範例 |
| --- | --- | --- |
| Protocol | PascalCase + 動詞或名詞 | `OrderFetching`, `AuthDelegate` |
| File | PascalCase（與主要型別一致） | `OrderViewController.swift` |

專案結構：`Models/` / `ViewModels/` / `Views/` / `Services/` / `Managers/`（Singleton）/ `Extensions/` / `Protocols/`。

## 必守紅線

- Pod 版本需鎖定
- 部署流程透過 Fastlane 自動化
- Class 超過 300 行應透過 extension 拆分
- 新功能優先評估 Flutter

## 不適用情境

不主導後端 API、schema、基礎設施。
