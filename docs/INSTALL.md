# Installation

## Requirements
- Linux host using systemd and Docker Engine/Compose.
- Tailscale installed, authenticated, and connected.
- llama.cpp server binary and a compatible GGUF model already installed.
- A dedicated non-root Linux account for inference.
- A long random Hindsight API key generated locally.

## Setup
1. Clone the repository on the node.
2. Run `sudo sh ./install.sh` once to create `/etc/memory-node.env`.
3. Edit that root-owned file (mode 0600): set the Linux account, model path, llama.cpp binary path, and Obsidian vault path. Replace every placeholder.
4. Generate an API secret with `openssl rand -hex 32` and set `HINDSIGHT_API_KEY` in `/etc/memory-node.env`. Do not reuse a password from another service.
5. Select a verified `hindsight-api` image tag or digest for `HINDSIGHT_IMAGE`. The sample uses the moving `:latest` tag only as a setup convenience; pin a tested digest before production.
6. Run `sudo sh ./install.sh` again to install the systemd units.
7. Check `systemctl status llama-server hindsight`.
8. Run `sudo /opt/memory-node/bin/healthcheck.sh`.

## Network boundaries
The Compose service uses Linux host networking so Hindsight can reach the host's llama.cpp server on `127.0.0.1:8080`. Hindsight binds its API directly to the node's Tailscale IPv4 address, not `0.0.0.0`. The API-only image is used, so the separate Hindsight control-plane UI is not started. Do not add public router port-forwarding rules. Restrict access further with Tailscale ACLs.

Hindsight's upstream self-hosted API is unauthenticated by default. This Compose deployment explicitly enables its built-in API-key tenant extension and will not start without `HINDSIGHT_API_KEY`. Keep this key private; do not distribute it to browser clients or end users. Nexora applications must call a trusted server-side integration layer, not Hindsight directly.

The published Hindsight container runs as UID 1000. The installer assigns the persistent Hindsight data directory to UID/GID 1000 so the embedded database can write to its bind mount.

The installer does not download a model or build llama.cpp. Verify that the chosen model fits available RAM/VRAM and that the configured model identifier matches llama.cpp.
