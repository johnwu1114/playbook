# 範例：Terraform 專案結構

```
terraform/
├── modules/               # 可重用模組
│   ├── vpc/
│   ├── ec2/
│   ├── eks/
│   ├── rds/
│   ├── documentdb/
│   ├── elasticache/
│   ├── msk/
│   ├── opensearch/
│   ├── alb/
│   ├── cloudfront/
│   ├── s3/
│   ├── iam/
│   ├── tgw/
│   └── site-to-site-vpn/
├── environments/
│   ├── dev/               # vSphere（on-prem）
│   ├── uat/               # AWS
│   │   ├── network/
│   │   ├── core/
│   │   └── db/
│   ├── rc/                # AWS
│   └── prod/              # AWS
├── global/                # 跨環境共用
│   ├── iam/
│   ├── tgw/
│   └── certs/
└── versions.tf
```
