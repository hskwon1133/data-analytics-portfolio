#!/bin/bash
set -euo pipefail
LAST=$(bq query --use_legacy_sql=false --format=csv "SELECT max(updated_at) from raw.orders" | tail -1)
echo "== orders changed since $LAST"
psql -d shop -c "\copy (SELECT * FROM orders WHERE updated_at > '$LAST') TO 'commerce_pipeline/loader/tmp/orders_changed.csv' CSV HEADER"
bq load --source_format=CSV --skip_leading_rows=1 raw.orders commerce_pipeline/loader/tmp/orders_changed.csv
bq query --use_legacy_sql=false 'SELECT * FROM raw.orders WHERE order_id = 1000'
