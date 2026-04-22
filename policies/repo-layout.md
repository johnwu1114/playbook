# 政策提示詞：Repo 目錄佈局

## 用途

規範專案 repo 的根目錄佈局，讓所有專案維持一致的結構，Root 盡量乾淨，降低認知成本。

## 目錄結構

```
/
├── ci/             # 專案自訂的建置腳本（msbuild、Dockerfile、部署腳本等）
├── ci-common/      # submodule：跨專案共用的 CI 腳本
├── docs/           # 文件（markdown、說明、圖表）
├── src/            # 原始碼；每個專案一個子目錄
├── playbook/       # submodule：跨專案共用的 prompts（本 repo）
├── .gitignore
├── README.md
└── {solution}.sln  # .NET 專案才會有
```

## 政策內容

### 子目錄規則

- `ci/`：放專案自訂的建置/部署資產（msbuild、Dockerfile、deploy script）
- `ci-common/`：以 submodule 形式引入的跨專案共用 CI 腳本，不在此 repo 內修改
- `docs/`：所有 markdown 文件、設計稿、說明檔（README.md 除外）
- `src/`：原始碼根目錄；多 project repo 時每個 project 一個子目錄（如 `src/WebApi/`、`src/Worker/`）
- `playbook/`：以 submodule 形式引入的共用 prompts，不在此 repo 內修改

### Root 允許項目

Root 原則上只放「各語言/工具鏈慣例上必須留在 root 的入口與設定檔」，其餘一律歸到子目錄。常見可保留項目：

- 通用：`.gitignore`、`.gitattributes`、`.editorconfig`、`.dockerignore`、`README.md`、`LICENSE`
- .NET：`{solution}.sln` / `.slnx`、`Directory.Build.props`、`Directory.Packages.props`、`global.json`、`nuget.config`
- Node/前端：`package.json`、lock 檔（`package-lock.json` / `pnpm-lock.yaml` / `yarn.lock`）、`tsconfig.json`、`.nvmrc`、框架設定檔（`vite.config.ts`、`next.config.js` 等）
- Python：`pyproject.toml`、lock 檔（`uv.lock` / `poetry.lock`）、`.python-version`
- 其他工具鏈的等效入口檔比照辦理

### 禁止放在 Root

- 原始碼檔（`.cs`、`.ts`、`.py` 等實作檔）→ `src/`
- 非 README 的文件（設計、流程、ADR）→ `docs/`
- 建置/部署腳本（`.ps1`、`.sh`、`Dockerfile`）→ `ci/`
- 建置產物（`bin/`、`obj/`、`dist/`、`node_modules/`）→ `.gitignore` 排除，不進版控
- 散落的暫存資料、個人 scratch 檔

## 使用規則

- 新建 repo 預設載入此政策
- 既有 repo 不符時，不必一次改完；遷移時以新增目錄 + 漸進搬遷為主，避免大規模 rename 污染歷史
- 若專案性質特殊（單檔 script、POC、文件型 repo）不適用，於專案 `CLAUDE.md` 明確標示不載入

## 不適用情境

- 單檔 script 或極小型工具 repo
- 純文件型 repo（如 wiki、handbook）
- POC 或 spike，尚未決定長期結構
- 第三方框架強制要求不同佈局的 repo（如某些 monorepo 工具）
