---
status: accepted (draft MVP; amended 6 Dec 2026 20:08–20:11)
date: 2026-12-06
decision-makers: Engineering Lead (delegated by the owner, EL-33; scope from the owner 18:24, amended 20:08–20:11 brand-agnostic installable adapters)
---

# ADR-AGAP-006: EA tool interoperability via ArchiMate OEF + BPMN 2.0 and an EaConnector plugin SPI

## Context

AGAP must interoperate with whatever EA repository the client already uses, including a custom in-house repository. Every tool has its own metamodel and API; point-to-point mappings would explode. Named products are examples only, not a delivery order (the owner 20:08–20:11). Install, isolation and the Adapter Boundary are in ADR-AGAP-015.

## Decision

- Canonical interchange: ArchiMate 3.2 Model Exchange File Format for architecture, BPMN 2.0 XML for processes; AGAP's internal graph is a superset of ArchiMate core with `agap:` properties for extensions.
- `EaConnector` SPI (`pull`, `push(dry-run|apply)`, `metamodelMap`, `capabilities`, `health`), one plugin per tool; native APIs used where they add delta/webhooks; OEF file exchange as the universal fallback.
- Bidirectional sync with attribute ownership (EA tool = target state and roadmap; AGAP = delivery/runtime facts; CMDB = infrastructure CIs), three-way merge, HITL `ea-conflict` review for unowned conflicts, deletions as `retired`, dry-run before apply.
- Rollout: MVP-2 delivers the EaConnector port on the Adapter Fabric (ADR-AGAP-015): capability descriptors, conformance tests, generic ArchiMate OEF and BPMN 2.0, and at least one example adapter (vendor or custom) to prove the SPI. Further adapters are installed when a tenant needs them; no vendor is first.

## Consequences

- One mapping per tool to a standard model; round-trip testable (PoT-8).
- Vendor-neutral; clients keep their EA tool.
− Tool-specific attributes not representable in ArchiMate travel only as properties; tenant metamodel customisations must be validated at connect time.
− Each SaaS EA tool is an ICT third-party arrangement to register (EU DORA Art. 28).
