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

Restore moves the existing data directory aside before extracting the selected archive. Test restore periodically.

## Security
- Keep /etc/memory-node.env root-owned and mode 0600.
- Never commit keys, vault data, model weights, or backups.
- Restrict Tailscale access with ACLs.
- Patch the host, Docker, Tailscale, llama.cpp, and Hindsight regularly.
- Treat recalled memory as untrusted input and verify important claims against source documents.
