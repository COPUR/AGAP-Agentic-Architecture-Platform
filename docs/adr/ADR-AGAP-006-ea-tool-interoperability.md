---
status: accepted (draft MVP)
date: 2026-12-06
decision-makers: Engineering Lead (delegated by Ali Çopur, EL-33; scope from Ali 18:24)
---

# ADR-AGAP-006: EA tool interoperability via ArchiMate OEF + BPMN 2.0 and an EaConnector plugin SPI

## Context

AGAP must interoperate with Software AG Alfabet, ARIS, Bizzdesign and the other EA tools evaluated in Gartner's Magic Quadrant (SAP LeanIX, Ardoq, MEGA HOPEX, Orbus iServer365, BOC ADOIT, Avolution ABACUS, Capsifi, QualiWare, Planview). Every tool has its own metamodel and API; point-to-point mappings would explode.

## Decision

- Canonical interchange: ArchiMate 3.2 Model Exchange File Format for architecture, BPMN 2.0 XML for processes; AGAP's internal graph is a superset of ArchiMate core with `agap:` properties for extensions.
- `EaConnector` SPI (`pull`, `push(dry-run|apply)`, `metamodelMap`, `capabilities`, `health`), one plugin per tool; native APIs used where they add delta/webhooks; OEF file exchange as the universal fallback.
- Bidirectional sync with attribute ownership (EA tool = target state and roadmap; AGAP = delivery/runtime facts; CMDB = infrastructure CIs), three-way merge, HITL `ea-conflict` review for unowned conflicts, deletions as `retired`, dry-run before apply.
- Rollout: MVP-2 generic OEF/BPMN + LeanIX + Bizzdesign; MVP-3 Ardoq, Alfabet, ARIS; MVP-4 HOPEX, iServer365, ADOIT, ABACUS; MVP-5 Capsifi, QualiWare, Planview via SPI.

## Consequences

- One mapping per tool to a standard model; round-trip testable (PoT-8).
- Vendor-neutral; clients keep their EA tool.
− Tool-specific attributes not representable in ArchiMate travel only as properties; tenant metamodel customisations must be validated at connect time.
− Each SaaS EA tool is an ICT third-party arrangement to register (EU DORA Art. 28).
