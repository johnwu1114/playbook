# 技術棧提示詞：CI — GitLab CI

## 定位

團隊 CI（建置、測試、靜態分析、產出 artifact）。跨階段紅線見 `stacks/cicd.md`。

## 與業界預設不同之處

| 類別 | 慣例 | 範例 |
| --- | --- | --- |
| Job name | kebab-case | `build-api`, `test-unit` |
| Variable | UPPER_SNAKE_CASE | `DOCKER_REGISTRY`, `DOTNET_VERSION` |

## 必守紅線

- Pipeline 定義在 `.gitlab-ci.yml`，不用 Web UI 手動設定
- Secret 走 GitLab CI/CD Variables（masked + protected）
- Docker image 用 multi-stage build，最終 image 不含 build tool
- 測試失敗必須中斷 pipeline，**禁用 `allow_failure: true` 跳過**

## 不適用情境

不主導 CD（見 `stacks/cicd-jenkins.md`）、GitOps 同步（見 `stacks/cicd-gitops.md`）。
