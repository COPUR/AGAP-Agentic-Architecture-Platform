# AGAP – Enterprise Grade Agentic Architecture Platform

**AGAP is a TOGAF-to-DORA, AI-driven, product-driven lifecycle platform with autonomy across implementation, production roll-out and maintenance.**
Architecture decisions (TOGAF ADM) become a product backlog, features are built as reversible increments with checkpoints, promoted through Test → Staging → Pilot Prod → common Prod behind human approvals, run and observed with OpenTelemetry, maintained with bounded autonomy (self-healing, dependency updates, drift remediation), and fed back into ADM Phase H. Delivery is measured by the DORA four keys plus reliability; the platform provides controls and evidence for EU DORA (Regulation (EU) 2022/2554) obligations.

> Status: **Draft MVP – architecture pack.** No runnable code yet; MVP-0 (sandboxed PoC) is next. Every number in these documents is a *target* unless marked measured.

## What is in this repository

| Path | Content |
|---|---|
| `docs/architecture/AGAP-vision-and-architecture.md` | North star, TOGAF ADM mapping, closed lifecycle loop, C4 diagrams, Temporal + Kafka design with per-feature checkpoints and HITL-approved rollback, input pipelines, outputs, environments, telemetry, EA traceability, CDC, CMDB, developer portal, reporting, configuration model, EA tool connectors, BPM/CMDB T-1 ingestion |
| `docs/architecture/redbank-parity-matrix.md` | Feature parity with the Red Bank Agentive Framework (79 capabilities → AGAP requirements and MVPs) |
| `docs/mvp/AGAP-MVP-analysis.md` | MVP ladder, feature sets (MoSCoW), PoC vs PoT, risks, SLAs/SLOs, DORA targets, NFRs, compliance mapping |
| `docs/mvp/repo-bootstrap-plan.md` | Monorepo layout and milestone plan |
| `docs/adr/` | ADR-AGAP-001..014 (Temporal, Kafka backbone, HITL model, model providers, repo/stack, EA interoperability, BPM/CMDB T-1, questionnaire engine, orchestrator hierarchy and memory, discovery and reuse, CMMI L4 measurement, exception catalogue, environment ladder and Pilot Prod, product dashboard) |
| `docs/analysis/redbank-deep-dive.md` | Analysis of the Red Bank framework (Kafka, Slack, Temporal, API-driven agents, HITL, recover) |
| `docs/deck/deck-outline.md` | User-journey deck outline for executives and product owners (18 slides + technical appendix) |
| `tests/journeys/features/` | User-level Gherkin journeys AGAP-J1..J22, 47 scenarios (draft, not yet locked) |

## The user journey

1. **PRE-SEAT questionnaire**: project, implementation, data (new or migration); follow-up questions on rates and SLAs generated from dependencies and impact.
2. **BDAT questionnaire**: business, data, application and technology design from scratch.
3. **Product definition**: vision, use cases, in-house customers, provided endpoints (AGAP recommends), consumed endpoints, API key strategy, third parties.
4. **Discovery & reuse**: read-only scan of git repositories, CMDB, process and API repositories, so nothing is built twice.
5. **Design → build** with AI agent squads under a chief orchestrator per product (sub-orchestrators for subproducts share its memory).
6. **Rollout**: Test → Staging → Pilot Prod → common Prod, with destinations and rollout strategies chosen in the dashboard.
7. **Maintain** with an exception catalogue, checkpoint rollback and EU DORA obligations managed quantitatively at CMMI Level 4.

One dashboard holds the inputs, the live AI-driven SDLC monitor and all delivery settings (environments, rollout, DORA metrics, phase events, feature sets, release dates and costs).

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
