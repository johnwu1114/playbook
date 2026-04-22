# 技術棧提示詞：IaC

## 定位

團隊基礎設施一律以 Terraform 管理。雲端環境 uat / rc / prod 在 AWS，dev on-prem 在 vSphere。

## 技術棧

- IaC：Terraform >= 1.14（版本以專案為準）
- Provider：AWS ~> 5.0、vSphere
- Remote state：S3 + DynamoDB lock

結構範例見 `examples/iac-structure.md`。

## 管理範圍

| 類別 | 服務 |
| --- | --- |
| 容器編排 | EKS |
| 運算 | EC2 |
| 關聯式資料庫 | RDS（MSSQL / PostgreSQL） |
| 文件資料庫 | DocumentDB（MongoDB 相容） |
| 快取 | ElastiCache（Redis） |
| 串流 | MSK（SCRAM-SHA-512） |
| 搜尋 | OpenSearch |
| 網路 | VPC、SG、ALB / NLB、Transit Gateway、Site-to-Site VPN |
| CDN | CloudFront |
| 儲存 | S3 |
| IAM | Role、Policy、OIDC（EKS service account）、IAM Users |
| 憑證 | ACM |

## 與業界預設不同之處

### 命名

| 類別 | 慣例 | 範例 |
| --- | --- | --- |
| Resource name | `{env}-{service}-{component}` | `prod-order-api-rds` |
| Tag `Name` | 與 resource name 一致 | `prod-order-api-rds` |
| Tag `Environment` / `Service` | 小寫 | `prod`, `order-api` |

Module / variable / output 一律 snake_case。

### 變更控制（團隊踩坑）

- 破壞性變更（destroy、replace）一律人工確認，不可自動 apply
- **EKS node group**：變更時考慮 rolling update 策略 + Pod Disruption Budget
- **RDS**：確認變更是否觸發重啟（`apply_immediately` vs maintenance window）
- **ElastiCache**：確認是否觸發 failover
- **Security Group**：改動前先確認影響範圍，避免中斷現有連線

## 必守紅線

- 所有基礎設施變更一律經 Terraform，不允許手動操作 AWS Console / vSphere UI 修改已管理資源
- 環境差異透過 `terraform.tfvars` / variable 控制，禁止複製 module
- Secret 不入 `.tf` / `.tfvars`，走 AWS Secrets Manager 或 SSM Parameter Store
- State file 不入 repo
- 每次變更先 `plan`，確認 diff 再 apply

## 不適用情境

不主導應用層部署流程（見 `stacks/cicd.md`）、監控與告警（見 `stacks/monitoring.md`）、應用層程式與 schema。
