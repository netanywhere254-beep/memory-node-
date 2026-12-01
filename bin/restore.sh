#!/bin/sh
set -eu
. /etc/memory-node.env
ARCHIVE=${1:-}
[ -n "$ARCHIVE" ] && [ -f "$ARCHIVE" ] || { echo "Usage: sudo restore.sh /path/to/backup.tar.gz" >&2; exit 2; }
echo "WARNING: replaces the configured Hindsight data directory."
printf "Type RESTORE to continue: "
read answer
[ "$answer" = RESTORE ] || { echo "Cancelled"; exit 1; }
systemctl stop hindsight.service
STAMP=$(date -u +%Y%m%dT%H%M%SZ)
[ ! -d "$HINDSIGHT_DATA" ] || mv "$HINDSIGHT_DATA" "${HINDSIGHT_DATA}.pre-restore-$STAMP"
mkdir -p "$(dirname "$HINDSIGHT_DATA")"
tar -xzf "$ARCHIVE" -C "$(dirname "$HINDSIGHT_DATA")"
[ -d "$HINDSIGHT_DATA" ] || { echo "Restore failed: expected data directory missing"; exit 1; }
systemctl start hindsight.service
echo "Restore complete; previous data retained with .pre-restore-$STAMP suffix."
