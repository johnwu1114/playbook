# 技能提示詞：專案 Scaffold

## 用途

空 repo 或新建專案、任何需要建目錄 / 建 solution / 初始化工具鏈的任務。目的是在正式開工前把「目錄骨架 + 技術選型 + 交付流程位置」就位，避免邊做邊改結構。

## 必載前置

- `policies/repo-layout.md`：決定 root 子目錄與入口檔位置
- `policies/architecture-defaults.md`：確認服務邊界、分層、gRPC/REST 選型
- `policies/delivery-defaults.md`：確認分支命名、migration、release 流程位置

> POC、單檔 script、純文件型 repo 不適用——見各 policy 的「不適用情境」段。

## Checklist

1. **確認技術棧**：backend + db + frontend（mobile / infra 依需要）。先查 `guides/assembly-reference.md` 的 stack catalog；若定位模糊再向使用者確認，不從檔名猜。**catalog 為封閉集合，缺項則停下回報使用者，不得自創技術棧**（補項流程見 `CLAUDE.md`）
2. **依 `policies/repo-layout.md` 建目錄骨架**：`src/` / `ci/` / `docs/` / `playbook/`（submodule）；root 只留工具鏈入口檔（`.sln`、`package.json`、`pyproject.toml` 等）
3. **依 `policies/architecture-defaults.md` 確認分層**：微服務邊界、資料庫服務專屬、內部 gRPC / 外部 REST；未決定的項目標記「待確認」而非預設決定
4. **依 `policies/delivery-defaults.md` 預留 migration / release 位置**：`ci/` 放建置腳本、migration 目錄依對應 DB stack 規則、feature switch 機制選型
5. **建最小可 build 骨架**：空 solution / 空 project / 空 CI config 即可，別一次把 auth、logging、監控全接完——先給使用者 review，再決定後續層級

## 紅線

- **不自己決定目錄結構**，一律以 `policies/repo-layout.md` 為準；有歧義先回報
- **不在 root 散放原始碼**（`.cs` / `.ts` / `.py` 等實作檔一律進 `src/`；建置腳本進 `ci/`）
- **不一次做完**：每建完一層給使用者 review，避免最後要大改

## 不適用情境

- 既有 repo 的常規功能開發（走對應 delivery skill）
- 單檔 script / POC / 文件型 repo（不套用 repo-layout）
- 純 infra-only 專案（用 `stacks/iac.md` + `stacks/infra.md`）
