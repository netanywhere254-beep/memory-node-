# Installation

## Requirements
- Linux host using systemd.
- Docker Engine and Docker Compose plugin.
- Tailscale installed, authenticated, and connected.
- llama.cpp server binary and a compatible GGUF model already installed.
- A dedicated non-root Linux account for inference.

## Setup
1. Clone the repository on the node.
2. Run `sudo ./install.sh` once to create `/etc/memory-node.env`.
3. Edit that root-owned file (mode 0600): set the Linux account, model path, llama.cpp binary path, and Obsidian vault path. Replace every placeholder.
4. Run `sudo ./install.sh` again to install the systemd units.
5. Check `systemctl status llama-server hindsight`.
6. Run `sudo /opt/memory-node/bin/healthcheck.sh`.

## Network boundaries
Hindsight binds to the node's Tailscale IPv4 address only. The control-plane UI is not published. llama.cpp listens on loopback only. Do not add public router port-forwarding rules. Restrict access further with Tailscale ACLs.

The installer does not download a model or build llama.cpp. Verify that the chosen model fits available RAM/VRAM and that the configured model identifier matches llama.cpp.
