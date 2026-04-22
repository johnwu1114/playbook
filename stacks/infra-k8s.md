# 技術棧提示詞：Kubernetes 資源

## 定位

EKS 上的資源管理與 Helm chart 預設值。應用部署流程見 `stacks/cicd-gitops.md`。

## 技術棧

- 編排：Kubernetes（EKS）
- 部署模板：Helm Charts
- GitOps：ArgoCD
- 本檔聚焦的 chart：`dotnet`、`node`、`global-resource`、`log-rotation`、`static-pv`

## 與業界預設不同之處

### ConfigMap / Secret

透過 `global-resource` chart 集中管理；Secret 自動 base64 編碼；應用以名稱引用：`envfromConfigMap`、`envfromSecret`。**新增 ConfigMap / Secret 必在 `global-resource` chart 定義**。

### 資源預設值

| 項目 | 預設值 |
| --- | --- |
| Memory limit | 512Mi |
| Memory request | 256Mi |
| CPU request | 100m |

### Probe 預設

| 類型 | dotnet | node |
| --- | --- | --- |
| Liveness / Readiness path | `/health` | `/robots.txt` |
| Initial delay / Period | 10s / 10s | 10s / 10s |
| Failure threshold | 5 | 5 |

### Sidecar 預設

啟用 `fluentd`（log 收集）+ `nginx`（reverse proxy）。

### dotnet 應用預設環境變數

`TARGET_ENV`、`TZ`、`DOTNET_ENVIRONMENT`、`LogPath`、`Serilog__WriteTo__File__Args__path`、`ASPNETCORE_URLS`、`DOTNET_gcServer`。

## 必守紅線

- K8s 資源變更一律透過 git-ops repo + ArgoCD，**禁用 `kubectl apply`**
- Helm values 變更需經 code review

## 不適用情境

不主導應用程式設計、schema；不取代 IaC 基礎設施建立、CI/CD pipeline 設計。
