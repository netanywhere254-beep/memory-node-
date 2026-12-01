#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
[ "$(id -u)" -eq 0 ] || { echo 'Run with sudo: sudo sh ./install.sh' >&2; exit 1; }
command -v systemctl >/dev/null; command -v docker >/dev/null; docker compose version >/dev/null; command -v tailscale >/dev/null
install -d -m 0750 /opt/memory-node /var/lib/memory-node /var/backups/memory-node
cp -R "$ROOT"/. /opt/memory-node/
chmod 0750 /opt/memory-node/bin /opt/memory-node/install.sh
find /opt/memory-node/bin -type f -name '*.sh' -exec chmod 0750 {} \;
find /opt/memory-node/bin -type f -name '*.py' -exec chmod 0750 {} \;
if [ ! -f /etc/memory-node.env ]; then install -m 0600 /opt/memory-node/env.example /etc/memory-node.env; echo 'Created /etc/memory-node.env. Edit placeholders and rerun installer.'; exit 0; fi
getval() { sed -n "s/^$1=//p" /etc/memory-node.env | tail -n 1; }
for key in MN_USER MODEL_PATH LLAMA_BIN HINDSIGHT_DATA BACKUP_DIR VAULT HINDSIGHT_API_KEY; do value=$(getval "$key"); [ -n "$value" ] || { echo "Missing $key" >&2; exit 1; }; case "$value" in *yourlinuxuser*|*your-model.gguf*|REPLACE_WITH_A_LONG_RANDOM_SECRET) echo "Replace placeholder for $key" >&2; exit 1;; esac; done
MN_USER=$(getval MN_USER); id "$MN_USER" >/dev/null 2>&1 || { echo "Linux user does not exist: $MN_USER" >&2; exit 1; }
install -d -m 0750 "$(getval HINDSIGHT_DATA)" "$(getval BACKUP_DIR)" "$(dirname "$(getval INGEST_STATE)")"
# The published Hindsight container runs as UID 1000; its bind-mounted pg0
# directory must be writable by that account.
chown -R 1000:1000 "$(getval HINDSIGHT_DATA)"
sed "s/^User=__MN_USER__$/User=$MN_USER/" /opt/memory-node/systemd/llama-server.service > /etc/systemd/system/llama-server.service
for unit in /opt/memory-node/systemd/*.service /opt/memory-node/systemd/*.timer; do [ "$(basename "$unit")" = 'llama-server.service' ] || cp "$unit" /etc/systemd/system/; done
chmod 0600 /etc/memory-node.env
systemctl daemon-reload
systemctl enable --now llama-server.service hindsight.service
systemctl enable --now memory-watchdog.timer memory-backup.timer memory-recall-brief.timer memory-ingest.timer
echo 'Installed. Run /opt/memory-node/bin/healthcheck.sh'