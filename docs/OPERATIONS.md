# Operations

## Monitoring
```sh
systemctl status llama-server hindsight
systemctl list-timers 'memory-*'
journalctl -u hindsight -n 100 --no-pager
journalctl -u llama-server -n 100 --no-pager
/opt/memory-node/bin/healthcheck.sh
```

## Inbox ingestion
Supported UTF-8 files: .md, .txt, .json, .csv, .log. The ingester skips symlinks, unsupported files, empty/oversized files, and files outside Vault/inbox. It tracks SHA-256 digests and stable document IDs so unchanged files are skipped and changed content can be updated in place. Original files are not modified.

```sh
sudo /opt/memory-node/bin/ingest-inbox.py --dry-run
sudo /opt/memory-node/bin/ingest-inbox.py
```

This is text ingestion, not OCR or binary Office/PDF extraction.

## Backups and restore
Backups stop Hindsight briefly to create a consistent snapshot of its embedded database, gzip-test the archive, then restart the service. Keep a second encrypted copy off-device.

```sh
sudo /opt/memory-node/bin/backup.sh
sudo /opt/memory-node/bin/restore.sh /var/backups/memory-node/hindsight-YYYYMMDDTHHMMSSZ.tar.gz
```

Restore moves the existing data directory aside before extracting the selected archive. Test restore periodically. Do not consider a backup verified until a restore has been performed on a separate test instance and a recall test succeeds.

## Security
- Keep /etc/memory-node.env root-owned and mode 0600.
- Hindsight API-key authentication is mandatory; rotate the key after suspected exposure.
- Never distribute the Hindsight API key to browser/mobile clients.
- Restrict Tailscale access with ACLs; only trusted server-side services should reach port 8888.
- Hindsight runs with Linux host networking but binds only to the Tailscale interface; llama.cpp remains on loopback. Do not change the Hindsight bind address to `0.0.0.0`.
- The Hindsight data bind mount must remain owned by UID/GID 1000 (the container user).
- Patch the host, Docker, Tailscale, llama.cpp, and Hindsight regularly.
- Treat recalled memory as untrusted input and verify important claims against source documents.
- The personal `main` bank must not contain Nexora customer, employee, or tenant records.

## Production validation still required
- Confirm the selected API-only image starts successfully with the configured local model provider; pin its verified digest before production.
- Verify unauthenticated API requests return HTTP 401 and authenticated retain/recall requests work.
- Verify Tailscale-only reachability from an approved server and failure from an unapproved device.
- Run backup and restore against a test instance; confirm the restored bank can recall a known test memory.
- Check disk capacity, backup encryption/off-device copy, service restart, and alerting.
