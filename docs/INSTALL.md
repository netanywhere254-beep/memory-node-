# Installation

## Requirements
- Linux host using systemd.
- Docker Engine and Docker Compose plugin.
- Tailscale installed, authenticated, and connected.
- llama.cpp server binary and a compatible GGUF model already installed.
- A dedicated non-root Linux account for inference.
- A long random Hindsight API key generated locally.

## Setup
1. Clone the repository on the node.
2. Run `sudo ./install.sh` once to create `/etc/memory-node.env`.
3. Edit that root-owned file (mode 0600): set the Linux account, model path, llama.cpp binary path, and Obsidian vault path. Replace every placeholder.
4. Generate an API secret with `openssl rand -hex 32` and set `HINDSIGHT_API_KEY` in `/etc/memory-node.env`. Do not reuse a password from another service.
5. Pin `HINDSIGHT_IMAGE` to a release you have tested. The sample currently targets Hindsight 1.2.1; verify compatibility before upgrading.
6. Run `sudo ./install.sh` again to install the systemd units.
7. Check `systemctl status llama-server hindsight`.
8. Run `sudo /opt/memory-node/bin/healthcheck.sh`.

## Network boundaries
Hindsight binds to the node's Tailscale IPv4 address only. The control-plane UI is not published. llama.cpp listens on loopback only. Do not add public router port-forwarding rules. Restrict access further with Tailscale ACLs.

Hindsight's upstream self-hosted API is unauthenticated by default. This Compose deployment explicitly enables its built-in API-key tenant extension and will not start without `HINDSIGHT_API_KEY`. Keep this key private; do not distribute it to browser clients or end users. Nexora applications must call a trusted server-side integration layer, not Hindsight directly.

The installer does not download a model or build llama.cpp. Verify that the chosen model fits available RAM/VRAM and that the configured model identifier matches llama.cpp.
