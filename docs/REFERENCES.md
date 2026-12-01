# Upstream references

Configuration prepared against official Hindsight documentation (review again before upgrades):

- Quick start: https://hindsight.vectorize.io/developer/api/quickstart
- Configuration: https://hindsight.vectorize.io/developer/configuration
- Retain API: https://github.com/vectorize-io/hindsight/blob/main/skills/hindsight-docs/references/developer/api/retain.md

Key integration details:
- Hindsight API default port 8888.
- Persistent embedded database mount: /home/hindsight/.pg0.
- Stable HINDSIGHT_API_WORKER_ID to avoid orphaned in-flight work after container restarts.
- LLM configuration uses HINDSIGHT_API_LLM_* variables and an OpenAI-compatible local /v1 endpoint.
- Retain endpoint: POST /v1/default/banks/{bank_id}/memories. Items support content, context, document_id, and metadata.

The container uses bridge networking and host-gateway access to local llama.cpp. Only the Tailscale IP is published; the control-plane port is not.
