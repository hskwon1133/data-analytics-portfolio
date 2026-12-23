#!/bin/bash
set -euo pipefail #중간에 에러나면 바로 멈추기

TMP=commerce_pipeline/loader/tmp
mkdir -p "$TMP"

for t in customers products orders order_items app_events experiments experiment_assignments; do 
    echo "== $t"
    psql -d shop -c "\copy $t to '$TMP/$t.csv' CSV HEADER"
    bq load --replace --source_format=CSV --skip_leading_rows=1 --autodetect raw.$t "$TMP/$t.csv"

done