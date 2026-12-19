# 課金 API

- `POST /v1/charges` で即時課金する。body は `{ customerId, amountYen, description }`
- `Idempotency-Key` ヘッダを受け付ける。同じキーで 24 時間以内に再送すると、新しく課金せず最初の結果を返す
- 応答の `status` は `succeeded` か `pending`。`pending` は数分後に webhook で確定する
- p99 は 800ms 程度。まれに 30 秒以上応答しないことがある
