#!/bin/sh
set -eu
. /etc/memory-node.env
: "${HINDSIGHT_API_KEY:?Missing HINDSIGHT_API_KEY in /etc/memory-node.env}"
TS_IP=$(tailscale ip -4 | head -n 1)
[ -n "$TS_IP" ] || { echo "FAIL: Tailscale is not connected"; exit 1; }
if curl -fsS --max-time 5 http://127.0.0.1:8080/health >/dev/null; then
  echo "OK: llama.cpp health endpoint"
else
  curl -fsS --max-time 5 http://127.0.0.1:8080/v1/models >/dev/null || { echo "FAIL: llama.cpp"; exit 1; }
  echo "OK: llama.cpp models endpoint"
fi
curl -fsS --max-time 8 -H "Authorization: Bearer $HINDSIGHT_API_KEY" "http://$TS_IP:8888/health" >/dev/null || { echo "FAIL: Hindsight API or API-key authentication"; exit 1; }
docker inspect --format '{{.State.Status}}' hindsight 2>/dev/null | grep -qx running || { echo "FAIL: container"; exit 1; }
echo "Memory Node health checks passed."
