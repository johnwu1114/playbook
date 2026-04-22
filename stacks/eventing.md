# 技術棧提示詞：事件驅動

## 定位

Kafka（AWS MSK 託管）為團隊唯一事件串流方案。

## 技術棧

- 事件串流：Kafka（AWS MSK 託管，SCRAM-SHA-512）

## 與業界預設不同之處

### 事件欄位契約

每個事件必含：`eventId`、`eventType`、`source`、`timestamp`、`correlationId`、`data`。事件命名用**過去式**（`OrderCreated`、`PaymentCompleted`）。

## 必守紅線

- 寫入操作必須冪等
- Consumer 必須處理亂序與重複投遞
- 設計時需說明 topic 劃分、partition key 選擇、consumer group 策略

## 不適用情境

不取代交易型 schema、快取 TTL、UI 狀態、交付排程。
