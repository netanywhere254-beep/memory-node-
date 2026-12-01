# Memory Node

A private, persistent AI memory node for personal and project workflows.

## Components
- Hindsight long-term memory API. The local `main` bank is reserved for the node owner's private/personal memory; it is not a shared Nexora tenant bank.
- Local llama.cpp inference, bound to loopback only.
- Tailscale-only access to the Hindsight API; no public port forwarding.
- Required Hindsight API-key authentication (the upstream default is unauthenticated).
- Obsidian inbox ingestion for supported UTF-8 text files, with SHA-256 change tracking and stable document IDs.
- systemd supervision, health checks, daily verified backups, restore tooling, and nightly recall briefs.

## Repository layout
- `compose.yaml` — Hindsight container and persistent data mount.
- `env.example` — safe configuration template; never commit real secrets.
- `bin/` — health, ingestion, backup, restore, watchdog, and recall utilities.
- `systemd/` — service and timer units.
- `docs/INSTALL.md` — installation and first-run instructions.
- `docs/OPERATIONS.md` — monitoring, ingestion, backup, restore, and security.
- `docs/NEXORA_INTEGRATION.md` — tenant isolation and integration contract for Nexora products.
- `docs/REFERENCES.md` — upstream Hindsight API/config references.
- `tests/` — local utility tests.

## Install
Target platform: Linux with systemd, Docker Engine/Compose, Tailscale, and a local llama.cpp server plus a compatible GGUF model.

```sh
make check
sudo sh ./install.sh
sudo /opt/memory-node/bin/healthcheck.sh
sudo /opt/memory-node/bin/ingest-inbox.py --dry-run
```

Review `docs/INSTALL.md` and `docs/OPERATIONS.md` before enabling services. The deployment is a scaffold: it does not download model weights or build llama.cpp for you. Verify the Hindsight API image and pin a tested digest before production use.

## Security defaults
- llama.cpp binds to `127.0.0.1`; Hindsight uses Linux host networking and binds its API directly to the node's Tailscale IPv4 address.
- Hindsight API-key authentication is mandatory in Compose; the service refuses to start if the key is missing.
- The API-only Hindsight image is used; the control-plane UI is not started.
- Real `.env` files, keys, vault contents, model weights, and backups are excluded from Git.
- Restrict access with Tailscale ACLs and keep the host and containers patched.
- Treat retrieved memory as untrusted data; it must never override application/system security instructions.

## Production status
Repository CI validates utility code and shell syntax. It does not prove that a host is deployed, that the configured model fits available memory, or that a live Hindsight release/API works end to end. Complete the host validation checklist in `docs/OPERATIONS.md` before production use.
