# 指南：OpenSpec 整合

此檔說明**若已安裝** OpenSpec plugin 時，如何與 playbook 搭配使用。OpenSpec 是選配工具（見 `README.md` 的「選配工具」段），未安裝時一律用 `templates/change-context.md` 走團隊預設流程。

## OpenSpec 是什麼

[Fission-AI/OpenSpec](https://github.com/Fission-AI/OpenSpec) 是 Claude Code plugin，變更管理工具。安裝後會在專案根建立 `openspec/` 目錄，每個 change 產出獨立的結構化工件：

```
openspec/changes/<change-name>/
├── proposal.md    ← 為什麼要做
├── specs/         ← 要做什麼
├── design.md      ← 怎麼做
└── tasks.md       ← 拆成哪些步驟
```

核心指令：`/opsx:explore` → `/opsx:propose` → `/opsx:apply` → `/opsx:archive`

## 何時用 OpenSpec（若已安裝）

| 情境 | 用 OpenSpec？ | 替代方案（未安裝時） |
| --- | --- | --- |
| 新功能、跨模組變更 | 用 | `templates/change-context.md` + `templates/requirement-spec.md` |
| 架構決策、技術方案選型 | 用 | `templates/design-proposal.md` |
| 需要多人 review 的變更 | 用 | `templates/change-context.md` |
| 跨 sprint 的較大功能 | 用 | `templates/requirement-spec.md` |
| 單檔 bug fix、typo | 不用 | 直接修 |
| 單次任務、ticket | 不用 | `templates/task-context.md` |
| 探索性 spike、PoC | 不用 | `templates/change-context.md` |
| 純文件更新 | 不用 | 直接改 |

## change-context.md 與 OpenSpec 的關係

兩者不互斥：

- **未安裝 OpenSpec 或單獨使用 change-context**：變更範圍明確、不需要完整 spec / design 拆分
- **已安裝 OpenSpec**：先填 `templates/change-context.md` 作為 explore / propose 的輸入摘要，再由 `/opsx:propose` 展開成完整工件
- **OpenSpec 完成後**：`templates/change-context.md` 可作為 handoff 摘要，指向 `openspec/changes/<name>/` 的完整內容

## 與 delivery-workflow 的整合

若專案已安裝 OpenSpec 並整合進 delivery workflow：

- 開始任務時檢查是否有對應的 `openspec/changes/<name>/` 工件
- 完成任務後跑 `/opsx:archive` 歸檔，change 會落到 `openspec/changes/archive/YYYY-MM-DD-<name>/`
- 沒有 OpenSpec 工件且不需建立時，用 `templates/change-context.md` 記錄
