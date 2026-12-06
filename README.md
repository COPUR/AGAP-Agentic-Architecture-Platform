# AGAP – Enterprise Grade Agentic Architecture Platform

**AGAP is a TOGAF-to-DORA, AI-driven, product-driven lifecycle platform with autonomy across implementation, production roll-out and maintenance.**
Architecture decisions (TOGAF ADM) become a product backlog, features are built as reversible increments with checkpoints, promoted through Integration → Staging → Production behind human approvals, run and observed with OpenTelemetry, maintained with bounded autonomy (self-healing, dependency updates, drift remediation), and fed back into ADM Phase H. Delivery is measured by the DORA four keys plus reliability; the platform provides controls and evidence for EU DORA (Regulation (EU) 2022/2554) obligations.

> Status: **Draft MVP – architecture pack.** No runnable code yet; MVP-0 (sandboxed PoC) is next. Every number in these documents is a *target* unless marked measured.

## What is in this repository

| Path | Content |
|---|---|
| `docs/architecture/AGAP-vision-and-architecture.md` | North star, TOGAF ADM mapping, closed lifecycle loop, C4 diagrams, Temporal + Kafka design with per-feature checkpoints and HITL-approved rollback, input pipelines, outputs, environments, telemetry, EA traceability, CDC, CMDB, developer portal, reporting, configuration model, EA tool connectors, BPM/CMDB T-1 ingestion |
| `docs/architecture/redbank-parity-matrix.md` | Feature parity with the Red Bank Agentive Framework (79 capabilities → AGAP requirements and MVPs) |
| `docs/mvp/AGAP-MVP-analysis.md` | MVP ladder, feature sets (MoSCoW), PoC vs PoT, risks, SLAs/SLOs, DORA targets, NFRs, compliance mapping |
| `docs/mvp/repo-bootstrap-plan.md` | Monorepo layout and milestone plan |
| `docs/adr/` | ADR-AGAP-001..007 (Temporal, Kafka backbone, HITL model, model providers, repo/stack, EA interoperability, BPM/CMDB T-1) |
| `docs/analysis/redbank-deep-dive.md` | Analysis of the Red Bank framework (Kafka, Slack, Temporal, API-driven agents, HITL, recover) |
| `docs/deck/deck-outline.md` | Slide-by-slide outline for the presentation |
| `tests/journeys/features/` | User-level Gherkin journeys AGAP-J1..J14 (draft, not yet locked) |

## Key ideas

- **Orchestrate inside, choreograph between:** Temporal workflows for each governed change; Kafka CloudEvents with a transactional outbox between bounded contexts.
- **Every feature is reversible:** checkpoints + saga compensation; rollback is itself a workflow that runs only after human approval.
- **Autonomy is a dial:** exception-handling level 1–10 and fine-tune level 1–10 per domain/subdomain, with hard floors (production, critical risk, regulated data) that always need a human.
- **Local-first models:** local vLLM/Ollama or cloud vendors, chosen by policy (data class, residency).
- **Speaks the EA world's languages:** ArchiMate 3.2 Open Exchange and BPMN 2.0 as canonical interchange, plus connectors for the major EA tools.

## Licence

Apache License 2.0 – see `LICENSE`.

## Security

See `SECURITY.md`. Never open a public issue for a vulnerability.
