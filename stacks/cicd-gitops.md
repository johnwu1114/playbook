# 技術棧提示詞：GitOps — ArgoCD + Helm

## 定位

團隊 K8s 部署一律經 ArgoCD 同步 git-ops repo。跨階段紅線見 `stacks/cicd.md`。

## 技術棧

- 同步：ArgoCD + Argo Rollouts
- 模板：團隊維護的 Helm chart：`dotnet`、`node`、`python`、`kafka`、`strapi`

## 與業界預設不同之處

### 運作方式

- ArgoCD 監控 `git-ops/` repo 的 Helm values，自動同步至 Kubernetes
- Jenkins CD 觸發部署後，由 ArgoCD 負責實際 K8s 資源同步
- **Canary 策略固定**：20% → 50% → 80%，每階段暫停 30s；失敗自動回滾至前一版本

## 必守紅線

- K8s 資源變更一律走 git-ops repo + ArgoCD，**禁用 `kubectl apply` 手動部署**
- Helm values 變更需經 code review

## 不適用情境

不主導 CI（見 `stacks/cicd-gitlab.md`）、CD 審批（見 `stacks/cicd-jenkins.md`）。
