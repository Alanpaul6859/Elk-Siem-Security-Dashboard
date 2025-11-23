#!/usr/bin/env bash
set -euo pipefail

ELASTIC_HOST="${ELASTIC_HOST:-http://localhost:9200}"
ELASTIC_USERNAME="${ELASTIC_USERNAME:-elastic}"
ELASTIC_PASSWORD="${ELASTIC_PASSWORD:-changeme}"

echo "[*] Loading sample Windows events..."
curl -s -u "$ELASTIC_USERNAME:$ELASTIC_PASSWORD" -H "Content-Type: application/x-ndjson"   -XPOST "$ELASTIC_HOST/_bulk" --data-binary "@sample-data/windows-sample.ndjson" >/dev/null
echo "    OK"

echo "[*] Loading sample Linux events..."
curl -s -u "$ELASTIC_USERNAME:$ELASTIC_PASSWORD" -H "Content-Type: application/x-ndjson"   -XPOST "$ELASTIC_HOST/_bulk" --data-binary "@sample-data/linux-sample.ndjson" >/dev/null
echo "    OK"

echo "[*] Loading sample network events..."
curl -s -u "$ELASTIC_USERNAME:$ELASTIC_PASSWORD" -H "Content-Type: application/x-ndjson"   -XPOST "$ELASTIC_HOST/_bulk" --data-binary "@sample-data/network-sample.ndjson" >/dev/null
echo "    OK"

echo "[*] Done. You can now create data views in Kibana for:"
echo "    - logs-windows-sample-*"
echo "    - logs-linux-sample-*"
echo "    - logs-network-sample-*"
