# 範例：Jenkins Shared Library 結構

```
jenkins-shared-library/
├── vars/                    # 全域 pipeline step
│   ├── deployToEks.groovy
│   ├── buildDocker.groovy
│   └── notifySlack.groovy
├── src/                     # Groovy class（較複雜邏輯）
│   └── DeployHelper.groovy
└── resources/               # 設定檔模板
    └── k8s/
        └── deployment.yaml
```
