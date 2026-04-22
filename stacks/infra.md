# 技術棧提示詞：基礎設施

## 定位

團隊基礎設施總覽。細項走專項 stack。

## 技術棧

- 雲端：AWS
- 容器：Docker
- 編排：Kubernetes（EKS）
- 作業系統：Ubuntu（伺服器）、macOS（開發）

## 專項 stack

- IaC（Terraform + AWS）：`stacks/iac.md`
- K8s 資源與 Helm：`stacks/infra-k8s.md`
- CI/CD：`stacks/cicd.md`
- 監控：`stacks/monitoring.md`

## 必守紅線

- 基礎設施變更一律走 IaC，禁止手動操作已管理資源
- 配置優先宣告式（YAML / HCL），避免命令式腳本堆疊
- 跨帳號 / 多雲需先說明網路邊界與權限模型

## 不適用情境

不主導產品需求、驗收、應用層實作、schema、前端元件、獨立測試案例。
