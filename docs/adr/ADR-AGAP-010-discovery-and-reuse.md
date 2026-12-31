---
status: accepted (draft MVP; amended 6 Dec 2026 20:08–20:11)
date: 2026-12-06
decision-makers: Engineering Lead (delegated by the owner; scope from the owner 19:45, amended 20:08–20:11)
---

# ADR-AGAP-010: Brand-agnostic discovery ports on the Adapter Fabric, with reuse-before-build scoring

## Context

Owner: AGAP must discover the user's codebase over git repos, CMDB, process and API repositories to prevent unnecessary costs. Building what already exists is the most expensive failure mode.

On 6 Dec 2026 20:08–20:11 the owner required discovery to be **brand agnostic**, with **installable** vendor or custom adapters and an abstraction layer so the core stays stable. The installable fabric, registry, SDK, conformance gate, sandbox and Adapter Boundary are defined in ADR-AGAP-015. This ADR keeps the discovery-specific decisions (kinds, reuse score, read-only rule).

## Decision

- Discovery uses four kinds of the `DiscoveryConnector` **canonical port**: `code-host`, `api-registry`, `cmdb`, `bpm`. EA discovery reuses the `EaConnector` port (ADR-AGAP-006). Adapters are installed through the Adapter Fabric (ADR-AGAP-015); they are never compiled into the core and no vendor is required first.
- Each adapter ships a **capability descriptor** in its manifest and must pass **conformance tests** for every capability it declares before it can be enabled.
- **Read-only, least privilege**: tokens scoped read-only, stored in the vault; git repositories are shallow-cloned into an ephemeral sandbox, analysed, then deleted; only metadata is kept.
- **Reuse score** = functional fit × non-functional fit × health − integration cost; **cost avoided** uses rates configured in the dashboard. Candidates above threshold are proposed; the user accepts or rejects; "build anyway" records a reason. Red Bank's Build-vs-Buy agent (AGAP-RB-040) supplies the weighting model.
- Discovery runs on connect and then T-1 nightly with the §17 schedule. If an adapter is unhealthy, the Boundary serves the last good snapshot in degraded mode (ADR-AGAP-015).

## Consequences

- Duplicate services and APIs are caught before design; savings are measurable and reported.
- A tenant can install a brand or a custom in-house connector without a platform release.
- Scoring quality depends on metadata quality; uncertain matches are shown as "ask the owner".
