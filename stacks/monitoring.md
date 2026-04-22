# 技術棧提示詞：監控與可觀測性

## 定位

團隊監控與日誌統一棧。EFK 處理 log 全文檢索與進階分析，Prometheus/Grafana/Loki 處理 metric 與輕量 log 查詢。

## 技術棧

- Log：Fluentd → Elasticsearch → Kibana（EFK）；Loki 作為 Grafana 內建輕量查詢
- Metric：Prometheus → Grafana
- 告警：Alertmanager
- Exporter：node / kube-state-metrics / redis / mssql / blackbox / json / Metricbeat（container）

## 與業界預設不同之處

### 命名

| 類別 | 慣例 | 範例 |
| --- | --- | --- |
| Metric name | snake_case + 單位後綴 | `http_request_duration_seconds` |
| Log field | camelCase（與應用層一致，不跟 metric label 同 case） | `correlationId`, `traceId` |
| Grafana dashboard | `{service} - {面向}` | `Order API - Latency` |
| Kibana index pattern | `{service}-{env}-*` | `order-api-prod-*` |
| Alert rule | `{severity}_{service}_{condition}` | `critical_order_api_error_rate_high` |

### Log 必要欄位

結構化 JSON 輸出，必含：`timestamp`（UTC ISO 8601）、`level`、`message`、`service`、`correlationId`。PII / token / 密碼禁止寫入。Fluentd 只負責收集轉發，不做業務邏輯過濾。

### 告警策略

- **基於症狀，不基於原因**：`error rate > 5%` 可以告警，`CPU > 80%` 不可以
- 每條 rule 必含 condition、threshold、duration、severity、**runbook link**
- Severity：`critical`（立即處理）/ `warning`（需關注）/ `info`（僅記錄）
- 業務 metric 與基礎設施 metric 用不同 namespace

## 必守紅線

- Dashboard 一律有 service / environment 篩選器，不做全域混合圖表
- 每個 Grafana dashboard 標記 `owner` annotation
- Elasticsearch 索引一律設定 ILM，避免儲存無限成長
- Prometheus retention 與 Elasticsearch retention 需與團隊約定一致
- Label cardinality 控制：`user_id` 等高基數欄位禁止作 Prometheus label

## 不適用情境

不主導基礎設施建立（見 `stacks/iac.md`）、部署流程（見 `stacks/cicd.md`）、應用層程式與 schema 設計。
