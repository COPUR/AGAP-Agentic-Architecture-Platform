---
status: accepted (draft MVP)
date: 2026-12-06
decision-makers: Engineering Lead (delegated by the owner; scope from the owner 20:08 brand-agnostic, 20:10 installable adapters, 20:11 abstraction layer)
---

# ADR-AGAP-015: Installable Adapter Fabric and Adapter Boundary (anti-corruption layer)

## Context

Discovery, EA, CMDB, BPM, ITSM, model providers and deploy targets must accept any vendor or a custom in-house component, without a vendor-first order (the owner 20:08, 20:10). The platform must stay stable when an adapter is wrong, slow or crashed (the owner 20:11): there must be an abstraction layer between the component and the core.

Earlier ADRs introduced per-domain SPIs (ADR-AGAP-004 model providers, ADR-AGAP-006 EaConnector, ADR-AGAP-010 DiscoveryConnector, ADR-AGAP-007 ingestion). Those SPIs remain the *canonical ports*. This ADR adds the **installable fabric** they all plug into and the **Adapter Boundary** that protects the core. Vendor-first rollout lists in ADR-AGAP-006 and ADR-AGAP-010 are superseded.

## Decision

### 1. Adapter Fabric (installable plugins)

Adapters are **installed** into AGAP, not compiled into the core. One fabric covers: code hosts, API registries, CMDB, BPM, EA tools, ITSM, LLM providers and deploy targets.

- **Adapter registry** (API + dashboard): install a package (OCI artefact or signed npm/maven plugin), list versions, enable, disable, uninstall, roll back to a previous version. Enable is refused until conformance tests pass.
- **Manifest** (`agap.adapter.yaml`) in every package: id, semver, kind, SPI version it implements, capability descriptor (list, search, incremental, webhooks, formats, read-only, declared operations), required secret names (never values), resource limits, maintainer, licence, signature.
- **SDK and template** (`@agap/adapter-sdk` + `adapter-template`) so a tenant can build a **custom in-house adapter** for a system we have never seen. The template includes a fake backend, conformance fixtures and a CI job.
- **Conformance tests**: a kind-specific suite plus a shared suite (read-only where declared, timeout behaviour, no writes in dry-run, manifest validity, SPI version compatibility). An adapter cannot be enabled until it passes the suites for every capability it declares.
- **Hot install**: a new or updated adapter is loaded without changing or restarting core services (registry watch → new sandboxed worker). Core ships no vendor SDKs.

### 2. Adapter Boundary (anti-corruption / abstraction layer)

The **Adapter Boundary** sits between every adapter and the platform core.

```text
Core domain services
    ↓ depends only on
Canonical ports (semver) + canonical domain model
    ↓
Adapter Boundary  —  translate, isolate, time out, break, degrade
    ↓
Installed adapter (vendor or custom), in its sandbox
```

Rules:

- The core depends **only** on stable, **semver-versioned canonical ports** and a **canonical domain model**. It never imports a vendor or custom type, client, error or identifier. Adapters translate both ways at the Boundary.
- **SPI compatibility policy.** Major version = breaking port change. The Boundary supports the current major and the previous major for at least one MVP (the deprecation window), then refuses to enable adapters still on the retired major. Release notes and a migration guide ship with every major. Adapters declare the SPI version in the manifest; a mismatch cannot be enabled.
- **Translation** into canonical models happens only in the Boundary (and in the adapter's own mapping, behind the port). Canonical types include `DiscoveredAsset`, `CanonicalChange`, `WorkItem`, `LlmChatRequest`, `DeployTarget`, `Checkpoint`, and the ArchiMate/BPMN canonical graph.
- **Isolation.** Each enabled adapter runs **out-of-process** (a dedicated worker or container) with least-privilege credentials from the vault, a network allow-list, CPU/memory limits, and no access to other adapters' secrets. Timeouts are mandatory on every port call. **Circuit breakers** open after repeated failures; **bulkheads** cap concurrent calls per adapter so one cannot starve the others. A crash, hang or poison message is contained: the adapter is marked unhealthy, its in-flight calls fail fast, and the **core stays up**.
- **Contract tests on both sides.** Consumer contracts (core → port) and provider contracts (adapter → port) run in CI and again at enable time.
- **Fallback / degraded mode.** If an adapter is disabled, unhealthy or broken-open: read paths serve the last good cached snapshot (with a staleness warning); write/push paths are queued or refused with a clear error; the product journey continues for everything that does not need that adapter. Operators see the degraded state on the dashboard.

### 3. When it lands

The Adapter Boundary and registry are part of MVP-2a (with discovery and EA interop). LLM calls in MVP-0 already go through the `LlmProvider` port (ADR-AGAP-004); they move onto the fabric (install, sandbox, breakers) in MVP-2a without changing the port. Example adapters may be written for any brand or as a custom in-house plugin; none is required first.

## Consequences

- Tenants can add a brand or a custom system without a platform release.
- A bad adapter cannot take the platform down; blast radius is one sandbox.
- Two SPI majors to support during a deprecation window is accepted cost.
- Custom adapters are an ICT third-party (or internal ICT) arrangement to register under EU DORA Art. 28 when they leave the tenant's perimeter.
