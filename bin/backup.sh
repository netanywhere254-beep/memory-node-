#!/bin/sh
set -eu
. /etc/memory-node.env
: "${HINDSIGHT_DATA:?HINDSIGHT_DATA is required}"
: "${BACKUP_DIR:?BACKUP_DIR is required}"
KEEP_DAYS=${BACKUP_KEEP_DAYS:-14}
STAMP=$(date -u +%Y%m%dT%H%M%SZ)
DEST="$BACKUP_DIR/hindsight-$STAMP.tar.gz"
WAS_ACTIVE=0
systemctl is-active --quiet hindsight.service && WAS_ACTIVE=1 || true
restart_service() { [ "$WAS_ACTIVE" -eq 1 ] && systemctl start hindsight.service || true; }
trap restart_service EXIT INT TERM
[ "$WAS_ACTIVE" -eq 0 ] || systemctl stop hindsight.service
mkdir -p "$BACKUP_DIR"
tar -czf "$DEST" -C "$(dirname "$HINDSIGHT_DATA")" "$(basename "$HINDSIGHT_DATA")"
gzip -t "$DEST"
tar -tzf "$DEST" >/dev/null
chmod 0600 "$DEST"
find "$BACKUP_DIR" -maxdepth 1 -type f -name 'hindsight-*.tar.gz' -mtime "+$KEEP_DAYS" -delete
echo "Verified backup: $DEST"
