# 技術棧提示詞：CI/CD（索引）

三階段分離，依任務載入對應 stack：

| 階段 | 檔案 | 工具 |
| --- | --- | --- |
| CI | `stacks/cicd-gitlab.md` | GitLab CI |
| CD | `stacks/cicd-jenkins.md` | Jenkins + Groovy + Shared Library |
| GitOps | `stacks/cicd-gitops.md` | ArgoCD + Argo Rollouts + Helm |

## 跨階段紅線

- CI 產出的 artifact（Docker image + tag）是 CD 的**唯一**輸入，CD 不觸發 build
- Image tag 用 git commit SHA 或 semantic version，**禁用 `latest`**
- Pipeline 變更比照應用程式碼，需經 code review
- 失敗通知必含：pipeline URL、失敗 stage、commit、作者
- 通知管道：Microsoft Teams（webhook）+ Telegram

## 不適用情境

不主導基礎設施建立（見 `stacks/iac.md`）、監控告警（見 `stacks/monitoring.md`）、應用層程式與 schema。
