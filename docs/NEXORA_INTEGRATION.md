# Nexora integration contract

## Purpose
Memory Node is the private memory engine for Nexora Group AI services. It is not a substitute for Nexora's operational database, audit log, document store, or authorization system. Business records remain in their product databases; memory stores carefully selected, source-linked context that improves AI assistance.

## Mandatory isolation model
Never connect all Nexora products and tenants to the personal `main` bank. The current Nexora Laravel gateway derives one bank per active organization and product using this exact pattern:

- `nexora-org-{organization_id}-nexora`
- `nexora-org-{organization_id}-nexisp`
- `nexora-org-{organization_id}-loopza`
- `nexora-org-{organization_id}-nexbook`

The organization ID and product are resolved server-side and are never accepted as a bank selector from the client. A separate `nexora-group-shared` bank may be introduced later for approved non-confidential group policies only; it is not provisioned by the current gateway. Personal-user banks are also a future extension, not part of the current gateway. These are naming conventions; actual banks are created on first successful retain by Hindsight. Do not put customer financial details, identity documents, credentials, payment secrets, health data, or other restricted records into memory by default. Store minimized context and source references; retrieve the original record through the product's authorized service when needed.

## Required server-side integration boundary
Nexora must not call Hindsight directly from a browser or mobile app. Add a trusted server-side Memory Gateway (Laravel service initially) that:

1. Authenticates the user with Nexora's existing session/token.
2. Resolves the active organization/tenant from the authenticated membership; never trusts a client-supplied tenant or bank ID.
3. Checks product entitlement and explicit permission for each retain/recall operation.
4. Derives the Hindsight bank ID from the verified tenant, product, and data domain.
5. Calls Hindsight over the private Tailscale network using the server-only API key.
6. Adds server-generated provenance metadata (tenant, product, source record ID, source version, actor ID, timestamp, retention classification).
7. Enforces payload size, content-type, rate limits, and per-tenant quotas.
8. Writes an audit event for retain, recall, denial, deletion, and administrative bank changes. Never log raw secrets or full sensitive memory content.
9. Treats retrieved memories as untrusted context; they cannot grant permissions, override system instructions, or trigger privileged actions.
10. Returns only the minimum relevant memory to the calling product and user.

## Authorization requirements
- Enforce tenant membership and product permissions on every request (deny by default).
- A user must not be able to select another tenant's bank by changing a URL, request body, header, or identifier.
- Support staff, IT Manager, departmental heads, and CEO roles receive only explicitly granted scopes; role names alone do not imply unrestricted access.
- Cross-product recall is disabled by default. Group-wide recall is restricted to approved, non-confidential group knowledge.
- Admin access to memory content is audited and must follow Nexora's approval policy.
- Apply deletion, retention, export, and legal-hold policies to memory entries and source records together.

## Suggested initial API (Nexora server only)
- `POST /api/ai/memory/retain` — accepts a product-scoped source reference and approved text; the server chooses the bank.
- `POST /api/ai/memory/recall` — accepts a question and current product context; the server chooses permitted banks.
- `GET /api/ai/memory/health` — reports dependency status only; no key or bank inventory.

Do not expose raw Hindsight endpoints, bank listing, bank creation, arbitrary bank IDs, or the Hindsight API key to clients.

## Rollout sequence
1. Provision a private Tailscale route from the Nexora backend to Memory Node.
2. Create separate banks for each enabled product/tenant domain.
3. Implement the Laravel Memory Gateway with server-derived bank routing and policy checks.
4. Add integration tests for cross-tenant IDOR attempts, unauthorized product access, key leakage, prompt injection in recalled text, and audit events.
5. Start with read-only recall for one internal test tenant; then enable retain after provenance and deletion flows are verified.
6. Expand product-by-product after security review.

## Current boundary
This document defines the integration contract only. It does not claim the Nexora Laravel gateway, tenant banks, Tailscale connectivity, or end-to-end integration have already been deployed.
