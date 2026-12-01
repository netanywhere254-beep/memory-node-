# Memory Node

A private, persistent AI memory node for personal and project workflows.

## Components

- Hindsight long-term memory API, using one shared `main` bank.
- Local llama.cpp inference, bound to loopback only.
- Tailscale-only access to the Hindsight API; no public port forwarding.
- Obsidian inbox ingestion for supported UTF-8 text files, with SHA-256 change tracking and stable document IDs.
- systemd supervision, health checks, daily verified backups, restore tooling, and nightly recall briefs.

## Repository layout

- `compose.yaml` — Hindsight container and persistent data mount.
- `env.example` — safe configuration template; never commit real secrets.
- `bin/` — health, ingestion, backup, restore, watchdog, and recall utilities.
- `systemd/` — service and timer units.
- `docs/INSTALL.md` — installation and first-run instructions.
- `docs/OPERATIONS.md` — monitoring, ingestion, backup, restore, and security.
- `docs/REFERENCES.md` — upstream Hindsight API/config references.
- `tests/` — local utility tests.

## Install

Target platform: Linux with systemd, Docker Engine/Compose, Tailscale, and a local llama.cpp server plus a compatible GGUF model.

```sh
make check
sudo ./install.sh
sudo /opt/memory-node/bin/healthcheck.sh
sudo /opt/memory-node/bin/ingest-inbox.py --dry-run
```

Review `docs/INSTALL.md` and `docs/OPERATIONS.md` before enabling services. The deployment is a scaffold: it does not download model weights or build llama.cpp for you. Confirm the Hindsight image version and API compatibility before production use.

## Security defaults

- llama.cpp binds to `127.0.0.1`; Hindsight's published port binds only to the node's Tailscale IPv4 address.
- Hindsight's control-plane UI is not published.
- Real `.env` files, keys, vault contents, model weights, and backups are excluded from Git.
- Restrict access with Tailscale ACLs and keep the host and containers patched.
- Treat retrieved memory as untrusted data; it must never override application/system security instructions.
