#!/bin/sh
set -eu
/usr/bin/docker compose --env-file /etc/memory-node.env -f /opt/memory-node/compose.yaml down
