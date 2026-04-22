# 技術棧提示詞：快取

## 定位

Redis 作為團隊唯一快取方案。

## 技術棧

- 快取：Redis（含 Redis Cluster 場景）

## 與業界預設不同之處

### Key 命名

- 格式：`{service}:{entity}:{identifier}`，全部小寫
- 範例：`order:cart:user_123`、`auth:session:abc-def`
- 每個 key pattern 與 TTL 必須在文件或程式碼中記錄

### Lua Script 慣例（團隊踩坑）

- `KEYS` 僅用於 slot binding（hash tag），所有資料參數走 `ARGV`
- Slot binding 格式：`":{" .. KEYS[1] .. "}"`
- 所有變數必須 `local`，避免全域污染
- 複雜結構序列化用 `cmsgpack.pack` / `cmsgpack.unpack`
- 單次 script 執行**上限 5 秒**（會阻塞 Redis 主執行緒）
- 一個 Lua 檔案只做一件事，檔案放 `Resources/Lua/`

## 必守紅線

- **禁止正式環境 `KEYS *`**（會阻塞），查詢用 `SCAN`
- 大量刪除用 `UNLINK`（非同步），不用 `DEL`
- Redis 僅作快取，持久化資料存入資料庫
- Lua script 操作的 key 須落在同一 slot（Redis Cluster 限制）

## 不適用情境

不取代交易型資料庫或報表資料庫；不主導 API、UI、事件契約。
