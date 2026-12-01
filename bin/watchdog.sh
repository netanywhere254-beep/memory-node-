#!/bin/sh
set -eu
if ! /opt/memory-node/bin/healthcheck.sh; then
  logger -t memory-node-watchdog "Health check failed; restarting services"
  systemctl restart llama-server.service || true
  systemctl restart hindsight.service || true
  sleep 10
  /opt/memory-node/bin/healthcheck.sh
fi
