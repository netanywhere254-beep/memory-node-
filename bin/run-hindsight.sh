#!/bin/sh
set -eu
[ -r /etc/memory-node.env ] || { echo "Missing /etc/memory-node.env" >&2; exit 1; }
TS_IP=$(tailscale ip -4 | head -n 1)
[ -n "$TS_IP" ] || { echo "Tailscale is not connected" >&2; exit 1; }
export TAILSCALE_IP="$TS_IP"
exec /usr/bin/docker compose --env-file /etc/memory-node.env -f /opt/memory-node/compose.yaml up --remove-orphans
