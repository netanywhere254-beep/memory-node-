# Netlify integration gateway

## What this deploys

Netlify hosts a small static landing page and one authenticated server-side health endpoint at `GET /api/memory/health`. It does **not** host Hindsight, the local model, the Memory Node database, systemd services, vault files, or backups. The personal Hindsight `main` bank is never exposed through this gateway.

The gateway deliberately does not proxy retain/recall requests yet. Those operations must first be implemented in Nexora's trusted backend, where organization membership, product permissions, bank routing, retention policy and audit events can be enforced. A generic proxy would create a tenant-isolation/IDOR risk.

## Network boundary

The current Memory Node host binds Hindsight to its Tailscale address. Netlify Functions do not automatically join that tailnet, so a Tailscale-only address is not reachable from Netlify.

Use a dedicated HTTPS hostname routed through a Cloudflare Tunnel to a narrowly scoped reverse proxy on the Memory Node host. Put a Cloudflare Access self-hosted application in front of that hostname and create a service token for this Netlify function. The reverse proxy must expose only the Hindsight `/health` path to the tunnel; do not publish the raw Hindsight API, its bank endpoints, llama.cpp, SSH, or the Hindsight control plane. Keep the origin firewall closed to direct public ingress. Keep Tailscale for administration and private host-to-host access.

The Cloudflare Tunnel/reverse-proxy configuration is a host-side prerequisite and is intentionally not fabricated here: the host OS, tunnel account, DNS zone and reverse-proxy installation have not yet been verified.

## Netlify environment variables

Set these on the `memory-node` Netlify site with **Functions** scope (and secret visibility where available), then redeploy:

| Variable | Purpose |
|---|---|
| `MEMORY_GATEWAY_TOKEN` | Long random bearer token issued only to the trusted Nexora backend calling this health route. |
| `MEMORY_NODE_BASE_URL` | HTTPS origin for the Cloudflare Access-protected health-only hostname; no path, query or fragment. |
| `HINDSIGHT_API_KEY` | Existing Hindsight API key from the Linux host's protected env file. |
| `CF_ACCESS_CLIENT_ID` | Cloudflare Access service-token client ID. |
| `CF_ACCESS_CLIENT_SECRET` | Cloudflare Access service-token client secret. |

Never place these values in frontend code, Git, `netlify.toml`, build output, or client-visible environment variables. Do not reuse the Hindsight key as the gateway bearer token.

## Request

The caller must be a trusted server, not a browser/mobile client:

```http
GET /api/memory/health
Authorization: Bearer <MEMORY_GATEWAY_TOKEN>
```

Success returns only a sanitized status and timestamp. It does not reveal bank names, Hindsight response bodies, host addresses, or credentials. Requests are rate-limited. The function fails closed if any required secret is missing, the upstream URL is not HTTPS, or upstream health cannot be verified.

## Deploy

1. Connect this repository's `feat/netlify-memory-health-gateway` pull request branch to the Netlify project for preview validation, or merge the reviewed change into `main` for production continuous deployment.
2. In Netlify, set the five environment variables above with Functions scope. Keep deploy previews disabled or use separate non-production credentials.
3. Configure the Cloudflare Tunnel and Access policy on the Linux host as described above.
4. Test the endpoint from an authorized backend using the gateway bearer token. Verify requests without the token return 401, missing configuration returns 503, and a failed upstream returns 502.
5. Do not add retain/recall endpoints until the Nexora backend's tenant isolation, permissions, audit and deletion tests pass.

## Current limitation

This change prepares the Netlify integration code. It does not link the Git repository to Netlify, create Cloudflare infrastructure, populate secrets, deploy the site, or prove connectivity to the Linux host. Those steps require the user's GitHub/Netlify UI authorization and the host's tunnel setup.
