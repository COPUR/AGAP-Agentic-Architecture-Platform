# AGAP – Enterprise Grade Agentic Architecture Platform

Vision and architecture, Draft v0.1 (EL-33, 6 Dec 2026, Engineering Lead for the owner). Status: draft for the AGAP chief; decisions recorded in `agap/adr/`.

## Index

0. North star: TOGAF-to-DORA lifecycle, ADM mapping, closed loop (§0) · 1. Context and goals (§1) · 2. Capability map (§2) · 3. C4 context (§3) · 4. C4 containers (§4) · 5. Choreography + Temporal, per-feature checkpoints, HITL rollback (§5) · 6. Input pipelines (§6) · 7. Outputs (§7) · 8. Environment promotion (§8) · 9. CoE telemetry, EA traceability, CDC, CMDB (§9) · 10. Developer portal registrar (§10) · 11. Reporting (§11) · 12. Configuration model (§12) · 13. Technology choices with versions (§13) · 14. Security and compliance architecture (§14) · 15. Reuse from Red Bank (§15) · 16. EA tool connector layer (§16) · 17. BPM repositories and CMDB T-1 ingestion (§17) · 18. Product lifecycle & user journey: PRE-SEAT, BDAT, product definition, discovery & reuse, environments, dashboard, exception catalogue, orchestrator hierarchy, CMMI L4 quantitative management and formal appraisal readiness (§18) · 19. Adapter Fabric and Adapter Boundary (§19)

## 0. North star (the owner, 6 Dec 2026 18:26)

**AGAP is a TOGAF-to-DORA, AI-driven, product-driven lifecycle platform with autonomy across implementation, production roll-out and maintenance.** It starts at the TOGAF ADM (architecture intent, capabilities, decisions), turns decisions into a product backlog (Kaneo in our operation; Jira/ADO for clients), builds and deploys through HITL-gated environments, runs and observes the product, maintains it with bounded autonomy (self-healing, dependency updates, drift remediation) governed by the exception-handling level 1–10, and feeds everything back into ADM Phase H. Success is measured by the **DORA four keys plus reliability** (delivery performance) and by evidence for **EU DORA, Regulation (EU) 2022/2554** obligations (ICT risk management, incident reporting, resilience testing, ICT third-party risk).

### 0.1 Closed lifecycle loop

```mermaid
flowchart LR
  P[Preliminary + A Vision<br/>Architecture principles, capability map] --> BCD[B Business / C Information Systems / D Technology<br/>baseline vs target, gaps]
  BCD --> EF[E Opportunities and Solutions / F Migration Planning<br/>work packages, roadmap, ADRs]
  EF -->|HITL: ARB approves roadmap| BL[Product backlog<br/>Kaneo epics and cards, Gherkin features]
  BL --> BUILD[Build<br/>Feature_Increment: design, scaffold, tests, checkpoint]
  BUILD -->|HITL by exception level| INT[Test]
  INT -->|HITL 1 approver| STG[Staging]
  STG -->|HITL quorum 2 + change record| PRD[Production<br/>canary, SLO probes]
  PRD --> RUN[Run and observe<br/>OTel, SLOs, DORA four keys + reliability, EU DORA incidents]
  RUN --> MAINT[Maintenance autonomy<br/>self-healing, dependency updates, drift remediation<br/>bounded by exception level 1-10]
  MAINT -->|new increments, rollbacks| BUILD
  RUN --> H[H Architecture Change Management<br/>change requests, ADR updates, capability heat map]
  MAINT --> H
  H -->|re-enter ADM| EF
  H -->|major change| P
  RM((Requirements Management<br/>traceability graph)) --- P & BCD & EF & BL & BUILD & PRD & H
  G[G Implementation Governance<br/>compliance reviews, OPA gates, evidence packs] -.governs.- BUILD & INT & STG & PRD
```

### 0.2 TOGAF ADM → AGAP agents, artefacts, HITL gates, Temporal workflows

| ADM phase | AGAP agents | Artefacts (in the traceability graph, exported to EA tools) | HITL gate | Temporal workflow | MVP |
|---|---|---|---|---|---|
| Preliminary | Governance agent (principles), Config agent | Architecture principles, tailored ADM, exception/fine-tune policy, skill-pack selection | Chief architect approves principles + autonomy policy | `ADM_Preliminary` | 2 |
| A Architecture Vision | Vision agent (from Red Bank Agent 1 intake) | Statement of architecture work, stakeholder map, capability map, value streams, KPIs incl. DORA targets | ARB approves vision | `ADM_Vision` | 2 |
| B Business Architecture | Business agent (Gherkin + BPM import, Set 1) | Business capabilities, processes (BPMN), Gherkin features, glossary | Business owner approves target business architecture | `ADM_Business` + `Ingest_BPM_Repository` | 2 |
| C Information Systems (data + application) | Data agent, Application agent (Red Bank Agent 2 topology, domain agents) | Application/data catalogue, bounded contexts, APIs, data entities, context maps, DDL | Domain architects approve | `ADM_Information_Systems` + `Ingest_Estate_Insight` | 1/2 |
| D Technology | Technology agent (IaC insights, stack profiles) | Technology standards, platform services, IaC modules, Tech Radar | Technology architect approves | `ADM_Technology` | 2 |
| E Opportunities and Solutions | Solution agent (Red Bank Agent 4 build-vs-buy) | Gap analysis, work packages, build/buy decisions, ADRs | ARB approves solution options | `ADM_Opportunities` | 2 |
| F Migration Planning | Planning agent | Transition architectures, roadmap, Kaneo epics/cards (AGAP-n), release plan, PoC/PoT list | PMO + ARB approve roadmap → backlog created | `ADM_Migration_Planning` → `Backlog_Sync` | 2 |
| G Implementation Governance | Compliance agent (Red Bank Agent 3), Policy (OPA), Approval service | Compliance assessments, evidence packs, architecture contracts, promotion decisions | Per environment (§8), quorum in Staging/Prod | `Feature_Increment`, `Promote_Environment`, `Rollback_To_Checkpoint` | 0–2 |
| H Architecture Change Management | Change agent, DORA agent (Red Bank Agent 5), Drift agent | Change requests, drift reports (CMDB T-1 vs EA vs runtime), incident learnings, ADR revisions | ARB triages change requests; minor = auto-backlog by exception level | `ADM_Change_Management`, `Maintenance_Loop` | 2/4 |
| Requirements Management (centre) | Traceability agent | Requirement ↔ capability ↔ feature ↔ code ↔ release ↔ CI ↔ control graph | Requirement baseline approvals | `Requirements_Sync` (event-driven) | 0–2 |

### 0.3 Delivery and operations measures

DORA four keys (deployment frequency, lead time for changes, change failure rate, failed deployment recovery time) **plus reliability** (SLO attainment) and rework rate are computed per product and environment (MVP analysis §7). EU DORA coverage: ICT risk management framework (Art. 5–16) via principles, controls and evidence packs; incident management and reporting (Art. 17–23) via incident classification and report templates generated from telemetry; digital operational resilience testing (Art. 24–27) via resilience-test workflows and DR drills; ICT third-party risk (Art. 28–30) via the register of information that includes every model vendor and SaaS connector (EA tools, CMDB, Figma).

### 0.4 Maintenance autonomy (governed by exception-handling level)

`Maintenance_Loop` (cron + event triggered) proposes and, within its band, executes: dependency updates (Dependabot/Renovate PRs triaged, tested, checkpointed), self-healing (restart/scale/rollback to last good checkpoint on SLO burn), drift remediation (IaC drift, CMDB vs runtime drift, EA model vs runtime drift), certificate/secret rotation reminders, and CVE remediation. Band 1–2: proposes only; 3–4: auto-applies known patterns in non-prod; 5–6: auto-applies LOW/MEDIUM in non-prod with post-hoc review; 7–8: up to HIGH in non-prod, prod via HITL; 9–10: all non-prod autonomous, prod always via HITL (hard floor). Every maintenance action is an increment with a checkpoint, so it can be rolled back.

## 1. Context and goals

**Problem.** Regulated enterprises (banks, payment institutions, energy/IoT operators) want AI agents to turn business intent into running, governed software, but cannot accept non-deterministic changes reaching production without evidence, traceability and a human sign-off, and must be able to *undo* a feature cleanly.

**AGAP** is a platform that takes four input sets (business Gherkin + domain knowledge + Figma; API/DB/IaC estate insights; SLA/DORA expectations; regulatory skill packs) and produces governed outputs (sandboxed PoC, PoC/PoT, promoted releases through Test → Staging → Pilot Prod → common Prod behind HITL, CoE telemetry and EA traceability, developer portal registration, reports). Every feature is an **increment with a checkpoint**; every increment can be **added or removed** and **rolled back after HITL approval**.

**Goals (measurable).**

- G1 Time from approved Gherkin feature to running sandbox increment ≤ 1 working day (MVP-1), ≤ 2 h (MVP-4).
- G2 100% of production changes carry a verified HITL approval, an evidence pack and a traceability chain requirement → code → deployment → CI.
- G3 Rollback of any feature increment to its previous checkpoint in ≤ 15 min after approval in Staging/Production.
- G4 DORA metrics computed automatically for every governed service (see MVP analysis §6).
- G5 Runs fully local (local LLM, no cloud egress) or with a cloud vendor model, switchable per tenant/domain by policy.

**Non-goals (Draft MVP).** Multi-tenant SaaS billing; replacing the client's CI/CD; autonomous production changes without HITL (forbidden at every exception-handling level).

**Personas.** Business analyst / product owner (writes Gherkin, links Figma), enterprise architect (owns capability map, traceability, ADRs), platform engineer (environments, IaC), risk & compliance officer (skill packs, approvals), CAB/change approver, SRE (SLOs, incidents), developer (consumes scaffolds via the portal), CoE lead (telemetry, reporting), auditor (read-only evidence).

## 2. Capability map

| L1 capability | L2 capabilities | MVP |
|---|---|---|
| C1 Intent intake | Gherkin ingestion & lint, domain glossary binding, Figma frame/component extraction, Jira/ADO import (optional) | 0 / 3 |
| C2 Estate insight | OpenAPI/AsyncAPI repo scan, DB schema introspection, IaC plan analysis (OpenTofu/Terraform JSON plan), dependency graph | 1 |
| C3 Quality targets | SLA/SLO catalogue, performance budgets, DORA targets, error budgets | 1 |
| C4 Regulatory knowledge | Skill packs (laws, articles, controls), control-to-article mapping, OPA policy bundles, citation grounding | 2 |
| C5 Agentic design & build | Domain agents, design proposal (Deterministic Sandwich), stack profiles, scaffold generation, test generation, PR creation | 0 |
| C6 Orchestration & choreography | Temporal workflows, feature increments, checkpoints, sagas/compensation, Kafka event choreography, outbox/CDC | 0 |
| C7 Human oversight | Approval queue (console, Slack, Teams), quorum, TTL/escalation, evidence packs, rollback approvals, kill switch | 0 / 2 |
| C8 Environment governance | Sandbox, Test, Staging, Pilot Prod, common Prod promotion; GitOps; drift detection | 0 / 1 / 2 |
| C9 Telemetry & CoE | OpenTelemetry traces/metrics/logs, FinOps (token cost), agent quality, SLO burn | 1 / 3 |
| C10 EA traceability | Traceability graph, ArchiMate export, CMDB sync, CDC feeds | 2 |
| C11 Developer portal | Backstage catalog registrar, TechDocs, scaffolder templates, API docs | 1 |
| C12 Reporting | Executive, CAB, compliance, DORA, FinOps, model-risk reports | 1 / 3 |
| C13 Configuration | Model provider, fine-tune level, stack profile, exception-handling level, environment policy | 0 / 3 |
| C14 EA tool interoperability | ArchiMate 3.2 OEF + BPMN 2.0 canonical exchange, EaConnector plugin SPI, bidirectional sync with conflict policy (§16) | 2–5 |
| C15 BPM + CMDB T-1 ingestion | Daily snapshot + CDC delta, reconciliation vs EA and runtime, data quality, lineage, BPM → choreography (§17) | 2 |
| C16 TOGAF ADM lifecycle | ADM phase workflows, Requirements Management graph, Phase H feedback from run/maintenance (§0) | 2 / 4 |
| C17 Maintenance autonomy | Self-healing, dependency updates, drift remediation bounded by exception level (§0.4) | 3 / 4 |
| C18 Guided onboarding | PRE-SEAT questionnaire, dependency/impact-driven questions (rate, SLA, migration), BDAT questionnaire, Product Charter (§18.2) | 0 (PRE-SEAT v0) / 1 |
| C19 Product definition | Vision, use cases, in-house customers, provided endpoints with recommendations, consumed endpoints, API key strategy, 3P register (§18.3) | 1 |
| C20 Discovery & reuse | Code-host, API-registry, CMDB, BPM, EA discovery via installable adapters; reuse score; cost avoided (§18.4, §19) | 2 |
| C21 Product dashboard | Inputs, AI-SDLC monitor, environments/destinations, rollout, DORA targets, phase events, feature sets, releases and costs (§18.5) | 1 / 2 / 3 |
| C22 Exception catalogue | Per-product exception list, automatic checkpoint rollback with best-effort salvage (§18.7) | 1 |
| C23 Orchestrator hierarchy | Chief + sub-orchestrators per subproduct, tiered shared memory, per-orchestrator model policy (§18.8) | 2 |
| C24 Quantitative management (CMMI L4) | Process performance baselines, XmR control limits, special-cause → CAPA, EU DORA obligation measures (§18.9) | 3 / 4 |
| C25 Appraisal readiness | Evidence repository mapped to CMMI practice areas, objective evidence from telemetry/backlog/git, gap analysis, mock appraisal, appraiser access (§18.9) | 1 (capture) / 2 (repository) / 4 (gap) / 5 (readiness) |
| C26 Adapter Fabric and Adapter Boundary | Installable adapters (registry, manifest, SDK, conformance, sandbox, hot install) for code hosts, API registries, CMDB, BPM, EA, ITSM, LLM providers and deploy targets; anti-corruption layer with versioned canonical ports, isolation, contract tests, degraded mode (§19, ADR-AGAP-015) | 2 |

## 3. C4 – System context

```mermaid
C4Context
title AGAP – System Context
Person(ba, "Business analyst / PO", "Writes Gherkin, links Figma")
Person(arch, "Enterprise architect", "Capabilities, ADRs, traceability")
Person(approver, "Approver (CAB, risk, SRE)", "HITL decisions incl. rollback")
Person(dev, "Developer", "Consumes scaffolds, APIs")
System(agap, "AGAP", "Agentic platform: intake, design, build, govern, promote, trace")
System_Ext(figma, "Figma", "Design files (REST API / Dev Mode MCP)")
System_Ext(git, "Code hosts (any git, via Adapter Fabric)", "Repos, PRs, CI")
System_Ext(llm, "Model providers", "Local vLLM/Ollama or cloud vendor")
System_Ext(chat, "Slack / Teams", "Approval channel")
System_Ext(idp, "Corporate IdP", "OIDC / SAML, SCIM")
System_Ext(cmdb, "CMDB (e.g. ServiceNow)", "CIs, change records")
System_Ext(k8s, "Runtime platforms", "Kubernetes/OpenShift, cloud accounts")
System_Ext(itsm, "ITSM / Jira", "Change tickets, epics")
System_Ext(obs, "Observability stack", "Grafana, Prometheus, Tempo, Loki")
System_Ext(ea, "EA / BPM / CMDB / ITSM tools", "any vendor or custom adapter, via Adapter Fabric")
System_Ext(bpm, "BPM repositories", "ARIS, Signavio, Camunda, Bizagi")
Rel(ba, agap, "Submits features")
Rel(arch, agap, "Governs")
Rel(approver, agap, "Approves / rejects / rolls back")
Rel(dev, agap, "Developer portal")
Rel(agap, figma, "Reads frames, tokens")
Rel(agap, git, "Reads estate, opens PRs")
Rel(agap, llm, "Structured inference")
Rel(agap, chat, "Approval requests")
Rel(agap, idp, "AuthN/Z")
Rel(agap, cmdb, "CI sync, change records")
Rel(agap, k8s, "GitOps deploy")
Rel(agap, itsm, "Change tickets")
Rel(agap, obs, "OTel export")
Rel(agap, ea, "ArchiMate OEF / REST, bidirectional")
Rel(agap, bpm, "BPMN 2.0 import")
```

## 4. C4 – Containers

```mermaid
C4Container
title AGAP – Containers (Draft MVP shaded by MVP tag in text)
Person(user, "Users", "BA, architect, approver, dev")
System_Boundary(agap, "AGAP") {
  Container(portal, "Developer portal + console", "Backstage 1.57 + AGAP plugins (React/TS)", "Catalog, approval queue, workflow/checkpoint explorer, reports [MVP-0 console, MVP-1 Backstage]")
  Container(gw, "Agent gateway", "Node 24 LTS / TS", "OpenAPI 3.1, OIDC + DPoP, prompt guard, intent API [MVP-0]")
  Container(orch, "Orchestration workers", "Temporal TS SDK 1.27", "Feature_Increment, Promote_Environment, Rollback_To_Checkpoint workflows [MVP-0]")
  ContainerDb(temporal, "Temporal server", "Temporal 1.32 on PostgreSQL", "Durable history, timers, signals, updates [MVP-0]")
  Container(agents, "Agent workers", "TS activity workers", "Intake, estate, design, build, test, compliance, DORA, registrar agents [MVP-0..3]")
  Container(cog, "Cognitive core", "@agap/cognitive-core (from Red Bank shared-core)", "Deterministic Sandwich, grounding, cache, cost ledger, provider routing [MVP-0]")
  Container(llmgw, "Model gateway", "OpenAI-compatible router", "vLLM 0.34 / Ollama 0.40 local; cloud vendors by policy [MVP-0 local, MVP-3 cloud]")
  Container(policy, "Policy engine", "OPA 1.23 (Rego bundles)", "Promotion gates, residency, regulatory controls [MVP-1]")
  Container(bus, "Event backbone", "Apache Kafka 4.x KRaft + Apicurio Registry 3.3", "CloudEvents choreography, audit, CDC [MVP-0 single node]")
  Container(cdc, "CDC", "Debezium 3.7 (Kafka Connect)", "Outbox relay, CMDB/DB change feeds [MVP-2]")
  ContainerDb(pg, "Platform DB", "PostgreSQL 18 + pgvector", "Increments, checkpoints, approvals, traceability graph, skill packs, outbox [MVP-0]")
  Container(otel, "OTel collector", "OpenTelemetry Collector 0.166", "Traces/metrics/logs → Prometheus/Tempo/Loki/Grafana 13 [MVP-1]")
  Container(eac, "Adapter Fabric + Adapter Boundary", "@agap/adapter-fabric", "installable adapters (vendor or custom), canonical ports, isolation, conformance [MVP-2a]; T-1 snapshot + CDC")
  Container(idp, "Identity", "Keycloak 26.8 (or corporate IdP)", "OIDC, groups → approval roles [MVP-0]")
}
Rel(user, portal, "HTTPS, OIDC")
Rel(portal, gw, "BFF, service identity")
Rel(gw, orch, "Start workflow / Update / Query (Temporal client)")
Rel(orch, temporal, "gRPC")
Rel(orch, agents, "Task queues")
Rel(agents, cog, "In-process library")
Rel(cog, llmgw, "OpenAI-compatible HTTP")
Rel(orch, policy, "Gate decisions")
Rel(agents, bus, "Publish/consume CloudEvents")
Rel(cdc, bus, "Outbox + CDC topics")
Rel(agents, pg, "SQL")
Rel(agents, otel, "OTLP")
Rel(eac, bus, "Snapshot/CDC events")
Rel(eac, pg, "Canonical graph, lineage")
```

## 5. Choreography + Temporal: per-feature add/remove with checkpoints and HITL-approved rollback

### 5.1 Principle: orchestrate inside, choreograph between

- **Inside one governed change** (one feature increment of one product) AGAP uses **Temporal orchestration**: the order of steps, approvals, timers and compensations must be explicit, durable and auditable.
- **Between bounded contexts** (intake ↔ estate insight ↔ CMDB ↔ portal ↔ reporting) AGAP uses **Kafka choreography** with CloudEvents: producers do not know consumers; each context reacts to facts (`agap.feature.accepted`, `agap.increment.checkpointed`, `agap.release.promoted`, `agap.increment.rolledback`, `agap.cmdb.ci.changed`).
- The bridge is the **transactional outbox**: every workflow activity that changes platform state writes the state row and the outbox row in one PostgreSQL transaction; Debezium (MVP-2; a polling relay in MVP-0/1) publishes it. Consumers are idempotent (inbox table keyed by CloudEvent `id`).

### 5.2 Domain model

- **Product** → has **Features** (one Gherkin `Feature:` each, id `AGAP-F-<n>`).
- **Feature Increment** = a change set that adds, modifies or removes one feature in one product, in one environment lineage. States: `PROPOSED → DESIGNED → BUILT → VERIFIED → CHECKPOINTED → PROMOTED(env) → (ROLLED_BACK | RETIRED)`.
- **Checkpoint** = immutable, content-addressed record after an increment is verified: `{checkpointId, productId, featureSet (feature ids + versions), git SHA per repo, artefact digests (OCI), IaC state version, DB migration version, config snapshot hash, feature-flag set, evidence pack digest, parent checkpointId}`. Checkpoints form a DAG per product (normally a chain).
- **Feature toggle surface**: each increment registers its flag (OpenFeature) so a feature can be *removed at runtime* (flag off) before its code is reverted.

### 5.3 Workflows (Temporal)

| Workflow | Purpose | Key mechanics |
|---|---|---|
| `Feature_Increment` (per feature, per product) | Add or remove one feature: design → policy pre-check → HITL design review (risk-based) → build/scaffold → tests (journey + regression) → checkpoint | Activities are idempotent with deterministic ids; each forward step registers its **compensation** on a saga stack held in workflow state; ends by writing a checkpoint |
| `Promote_Environment` (per release, per env) | Move a checkpoint Test → Staging → Pilot Prod → common Prod | OPA gate → HITL Update (quorum per env) → GitOps PR merge/ArgoCD sync → smoke + SLO probe → mark promoted; on probe failure auto-proposes rollback |
| `Rollback_To_Checkpoint` | Restore product to checkpoint *k* in env *e* | Computes the diff between current and target checkpoint (features to remove/restore), **requires HITL approval** (Update), then runs compensations in reverse order: flag off → traffic shift back → GitOps revert to target SHAs/digests → DB: forward-fix "down" migration or expand/contract switch (never destructive drops without a second approval) → IaC revert to state version → CMDB/portal update → evidence |
| `Product_Release` (parent) | Groups several Feature_Increment children into a release candidate | Child workflows; `ParentClosePolicy=ABANDON` not allowed; children signal completion |
| `Approval_Escalation` (timer) | SLA on approvals | Durable timers; escalate to deputy after TTL; auto-reject on expiry (never auto-approve) |

**Signals/Updates/Queries.**

- `approve`/`reject`/`requestChanges` are **Temporal Updates** with a validator (approver role, quorum not yet met, evidence verified, approver ≠ author for Staging/Prod = 4-eyes). The approver gets a synchronous result (accepted/refused) – fixes Red Bank's fire-and-forget signal.
- `addFeature`/`removeFeature` on `Product_Release` are Updates that start/cancel child increments before the release is checkpointed.
- `pause`/`killSwitch` are Signals (best-effort, immediate).
- `getState`, `getSagaStack`, `getCheckpoints` are Queries used by the console.

**Versioning.** Workflow code changes use **Worker Versioning (build-id based deployments)** for new instances plus `patched()` markers for in-flight branches; every workflow type carries a semantic version in its memo; the heldout suite replays recorded histories (Temporal `Replayer`) in CI so a change that breaks determinism fails before merge.

### 5.4 Sequence – add a feature, then roll it back

```mermaid
sequenceDiagram
autonumber
actor BA as Business analyst
actor AP as Approver
participant GW as Agent gateway
participant T as Temporal (Feature_Increment)
participant AG as Agents (design/build/test)
participant OPA as Policy (OPA)
participant K as Kafka (CloudEvents)
participant G as GitOps
BA->>GW: POST /v1/features (Gherkin AGAP-F-12)
GW->>T: start Feature_Increment(F-12, add)
T->>AG: designFeature (Deterministic Sandwich)
T->>OPA: pre-check (residency, controls)
T-->>AP: approval request (design, risk HIGH)
AP->>T: Update approve (verified evidence)
T->>AG: build + tests (journey, regression)
T->>T: write checkpoint C7 (parent C6) + outbox
T-->>K: agap.increment.checkpointed (via outbox)
Note over T,G: Promote_Environment C7 → Test → Staging (HITL each)
AP->>GW: request rollback Staging to C6
GW->>T: start Rollback_To_Checkpoint(Staging, C6)
T-->>AP: approval request (diff C7→C6, blast radius)
AP->>T: Update approve (2 of 2 quorum)
T->>G: flag off F-12 → revert to C6 SHAs/digests
T->>T: compensations in reverse, verify smoke + SLO
T-->>K: agap.increment.rolledback
```

### 5.5 Rules that make rollback safe

1. Every forward activity declares its compensation at registration time (no compensation → the step cannot be used in Staging/Prod).
2. DB changes follow **expand/contract**; a contract step is its own increment with its own checkpoint and approval.
3. Artefacts are immutable (OCI digests, signed with Cosign); rollback redeploys a digest, never rebuilds.
4. Rollback is itself a workflow with history, approvals and evidence, so it is auditable and resumable.
5. Rollback approvals in Production need quorum 2 (change manager + service owner) unless the kill switch is active (then 1 + post-hoc review within 24 h).

## 6. Input sets as ingestion pipelines

Each pipeline is a Temporal workflow + Kafka topics, writes normalised artefacts to the platform DB, and emits `agap.input.<set>.ingested`.

| Set | Pipeline | Steps | Output artefact |
|---|---|---|---|
| **1 Business** | `Ingest_Business_Intent` | parse Gherkin (`@cucumber/gherkin`), lint (gherkin-lint rules), bind steps to domain glossary (ubiquitous language), detect ambiguity (grounding issues → HITL by exception level), fetch Figma frames/components/variables via Figma REST API (`GET /v1/files/:key/nodes`, variables API) or Figma Dev Mode MCP server, map frames ↔ scenarios | `FeatureSpec` (scenarios, actors, data, UI frames, acceptance criteria), glossary deltas |
| **2 Estate** | `Ingest_Estate_Insight` | clone/scan API repos (OpenAPI 3.x/AsyncAPI 3.0, Spectral lint), introspect DB schemas (read-only role, `information_schema`/`pg_catalog`, SchemaSpy-like graph), parse `tofu show -json` / `terraform show -json` plans and state metadata (no secrets), build dependency graph | `EstateModel` (APIs, entities, IaC resources, owners, drift) |
| **3 Quality** | `Ingest_Quality_Targets` | import SLA documents/YAML (OpenSLO 1.0 format), performance budgets, DORA targets; validate against measured baselines from OTel | `SloCatalog`, error budgets, DORA target sheet |
| **4 Regulatory** | `Ingest_Regulatory_Pack` | load skill packs (law → article → obligation → control → test), chunk + embed into pgvector corpus with citations, compile machine-checkable controls to Rego, version and sign the pack | `SkillPack` (versioned), OPA bundle, citation index |

Skill pack format (`skillpack.yaml`): `id, jurisdiction, instrument (e.g. EU 2022/2554 DORA), articles[{ref, title, obligation, controls[{id, rego?, evidence, test}]}], effectiveFrom, owner, reviewCadence`.

## 7. Outputs

| # | Output | How AGAP produces it | Gate |
|---|---|---|---|
| 1 | Sandboxed PoC | `Feature_Increment` in the **sandbox** lineage: ephemeral namespace or docker compose, synthetic data only, network egress denied, local model | Exception level decides HITL; no prod data ever |
| 2 | PoC and PoT | PoC = business journey proven in sandbox (journey test green). PoT = technical spike workflow with a falsifiable hypothesis, locked grader and keep-or-revert rounds (e.g. "Temporal compensation reverts a Helm release in < 5 min") | PoT result recorded as ADR |
| 3 | Test / Staging / Pilot Prod / common Prod | `Promote_Environment` per env, each behind OPA + HITL Update; Prod needs quorum 2 and change record in ITSM | §8 |
| 4 | CoE telemetry, EA traceability, CDC, CMDB | OTel everywhere; traceability graph; Debezium CDC; CMDB adapter | §9 |
| 5 | Developer portal registrar | Backstage entity provider registers Components/APIs/Resources/Systems/Domains + TechDocs | §10 |
| 6 | Reporting | Scheduled + on-demand reports from the graph and metrics | §11 |

## 8. Environment promotion (Test → Staging → Pilot Prod → common Prod)

| Env | Purpose | Data | Gate (OPA) | HITL | Deploy |
|---|---|---|---|---|---|
| Sandbox | PoC, agent experiments | synthetic | none beyond guardrails | by exception level | compose / ephemeral ns |
| Test | contract + journey tests with real dependencies (stubs where needed) | synthetic + masked | CI green, coverage ≥ 85%, gitleaks clean, SBOM, journey green | 1 approver (tech lead) | GitOps PR auto-merge after approval |
| Staging | prod-like, performance + resilience, DR rehearsal | masked prod-like | + SLO probes pass, perf budget, OPA regulatory controls, pen-test findings ≤ medium | quorum 2 (architect + risk) | ArgoCD sync window |
| Pilot Prod | live, limited cohort (pilot customers, one region or a traffic slice 1–10%) | real | + change record approved, freeze calendar, error budget not exhausted, pilot cohort defined | quorum 2 (change manager + service owner), approver ≠ author | Argo Rollouts canary/blue-green to the pilot cohort; SLO burn auto-abort → rollback proposal |
| Common Prod | live, all customers | real | + pilot exit criteria met (pilot duration, SLOs, zero Sev-1/2, DORA CFR within control limits) | quorum 2 (change manager + product owner) | progressive (10/50/100) with auto-abort; rollout strategy chosen per product in the dashboard |

Each promotion writes `agap.release.promoted` and links checkpoint, approvals, evidence pack, change record and CMDB CI.

## 9. CoE telemetry, EA traceability, CDC, CMDB

- **Telemetry (OpenTelemetry).** All services emit OTLP traces/metrics/logs; GenAI semantic conventions for model calls (`gen_ai.request.model`, token usage, cost from the ledger); workflow spans carry `agap.feature_id`, `agap.checkpoint_id`, `agap.env`. Collector → Prometheus (metrics), Tempo (traces), Loki (logs) → Grafana 13 dashboards: CoE overview, agent quality (grounding pass rate, self-heal retries, HITL rate), FinOps (cost per feature, cache hit rate), DORA Four Keys, SLO burn.
- **EA traceability graph** (PostgreSQL tables, exportable to ArchiMate 3.2 Open Exchange): `BusinessCapability ← realises – Feature(Gherkin) – specified-by → Scenario – implemented-by → Component/API – deployed-as → Release(checkpoint) – runs-in → Environment – recorded-as → CMDB CI – changed-by → ChangeRecord`; plus `Control(skill pack) – evidenced-by → Test/Approval`. Every edge has provenance (who/what agent, when, evidence digest).
- **CDC.** Debezium 3.7 PostgreSQL connector on the platform DB (outbox table → `agap.*` topics via the Outbox Event Router SMT) and optionally on client DBs (read-only replication slot) for estate drift; CMDB change feed (`agap.cmdb.cdc`), reused contract from Red Bank Agent 5.
- **CMDB integration.** `CmdbPort` with adapters: ServiceNow (Table API + Identification and Reconciliation Engine for CI upserts, Change API for change records), and a Backstage-catalog-as-CMDB adapter for sandbox/SMEs. Sync is bidirectional for relationships, AGAP is source of truth for agent-generated components, CMDB is source of truth for infrastructure CIs.

## 10. Developer portal registrar

- Backstage 1.57 with an **AGAP entity provider** that writes `catalog-info.yaml`-equivalent entities from the traceability graph (kinds: Domain, System, Component, API, Resource, Group, plus a custom `kind: FeatureIncrement` and `kind: Checkpoint` via a catalog processor).
- Scaffolder templates per tech-stack profile (generated services start life registered, with TechDocs, OpenAPI/AsyncAPI definitions, owners and SLOs annotated).
- Plugins: approval queue, workflow/checkpoint explorer with rollback request button, DORA card, SLO card, skill-pack compliance card. Portal is optional in Draft MVP (console first), mandatory from MVP-1.

## 11. Reporting

Report catalogue (rendered to HTML/PDF, stored with digest, linked in the graph): Executive weekly (features shipped, lead time, CFR, cost), CAB pack (per promotion: diff, risk, evidence, approvals), Compliance (control coverage per skill pack, open exceptions), DORA Four Keys trend per service, FinOps (token cost per feature/agent/model, cache savings), Model-risk (grounding failures, escalations to cloud, HITL overrides), Rollback register. Reports are generated by a `Generate_Report` workflow from read models (no LLM-invented numbers; LLM only writes narrative over validated figures with citation grounding).

## 12. Configuration model

`agap.config.yaml` (validated by JSON Schema; tenant → domain → subdomain inheritance, most specific wins; every change is itself an increment with HITL when it widens autonomy or egress).

```yaml
tenant: example-bank
modelProvider:
  mode: local            # local | cloud | hybrid
  local: { engine: vllm, baseUrl: ${LOCAL_LLM_URL}, models: { slm: ${MODEL_SLM}, llm: ${MODEL_LLM}, guard: ${MODEL_GUARD}, embed: ${MODEL_EMBED} } }   # model ids pinned per tenant, never hardcoded
  cloud: { vendor: none, allowedDataClasses: [public, internal], residency: [ae, eu], escalateOnlyAfterLocalRetries: true }
techStack: java25-springboot42   # profile id; see table below
environments: [sandbox, test, staging, pilot-prod, prod]   # destinations configurable from the dashboard (§18.6)
domains:
  payments:
    fineTuneLevel: 6
    exceptionHandlingLevel: 4
    subdomains:
      instant-payments: { fineTuneLevel: 7, exceptionHandlingLevel: 3 }
```

**Model provider.** One `LlmProvider` port (OpenAI-compatible chat + embeddings) with adapters: vLLM, SGLang, Ollama (dev on laptops), cloud vendors (Gemini, OpenAI/Azure OpenAI, Anthropic via Bedrock/Vertex) behind the model gateway. Hard rules: `restricted`/`confidential` data never leaves local; cloud calls PII-redacted, residency-checked by OPA, metered, logged, and registered as an ICT third-party arrangement.

**Fine-tune level 1–10 (per domain/subdomain).**

| Level | Behaviour |
|---|---|
| 1 | Generic prompts, JSON-schema output only; no domain grounding |
| 2 | + domain glossary (ubiquitous language) in the stable prompt prefix |
| 3 | + vocabulary grounding with semantic near-miss correction |
| 4 | + retrieval of skill packs, approved patterns and ADRs (RAG with citations) |
| 5 | + curated few-shot examples from approved increments; domain policy repairs (Red Bank `policy.ts` style) |
| 6 | + domain eval set (locked) gating prompt changes; cache-shaped domain prefix |
| 7 | + domain-specific tools (MCP) and stack-profile generators tuned per subdomain |
| 8 | + LoRA adapter trained on approved artefacts (local models only), offline eval ≥ baseline required |
| 9 | + preference tuning (DPO) from HITL accept/reject decisions, drift monitoring |
| 10 | Dedicated domain adapter/model with continuous eval, shadow traffic, model-risk sign-off (EU AI Act/SR 11-7 style) before activation |

Levels ≥ 8 require a model card, training-data lineage and a PoT; raising a level is an approval.

**Technology stack profile.** Profiles drive generators and templates: `ts-node24-fastify`, `java25-springboot42` (default for generated services in banking tenants), `java21-springboot34-lts` (for estates pinned to 21), `kotlin-ktor`, `python313-fastapi`. Each profile pins versions, test frameworks (JUnit 5/Playwright/Cucumber), build (Maven/Gradle/pnpm), container base image, OTel agent and security baseline.

**Exception-handling level 1–10 (unknown-case autonomy).**

| Band | Unknown/novel case behaviour | HITL |
|---|---|---|
| 1–2 | Stop at every unknown (grounding issue, unmapped term, schema retry exhausted, policy ambiguity); no auto-fix | Ask HITL for each unknown, workflow suspends |
| 3–4 | Auto-fix only known patterns (schema retries, lint, glossary near-miss); unknowns suspended with 1–3 suggested resolutions | HITL picks a suggestion |
| 5–6 | Autonomous for LOW/MEDIUM risk unknowns in sandbox/integration (bounded self-healing ≤ 3 rounds, grounding must pass); HIGH → HITL | Post-hoc review queue for autonomous fixes within 24 h |
| 7–8 | Autonomous up to HIGH risk in sandbox/integration incl. generating new tests/code and opening PRs; staging requires HITL; rejected post-hoc fix auto-rolls back to the previous checkpoint | Review-to-keep |
| 9–10 | Autonomous in all non-production envs incl. escalation to cloud tier if policy allows; learns resolutions into the pack (pending approval) | Production unchanged: always HITL |

**Hard floors at every level:** CRITICAL risk, production promotion, rollback in staging/production, regulated/restricted data, kill switch, autonomy or egress widening → always HITL. Level changes are logged and reported.

## 13. Technology choices (latest stable as of 6 Dec 2026, pin exact versions in the repo)

| Concern | Choice | Version | Why |
|---|---|---|---|
| Orchestration | Temporal server + TypeScript SDK (Java SDK for Java stack profile) | 1.32.2 / TS 1.27.0 / Java 1.41.1 | Durable history, signals/updates/queries, timers, versioning, replay testing; Red Bank already modelled on it (ADR-AGAP-001) |
| Event backbone | Apache Kafka (KRaft) + Apicurio Registry | 4.x (4.3.2 pinned until 4.4 is verified) / 3.3.6 | Industry standard, CDC ecosystem; Apicurio Apache-2.0 (ADR-AGAP-002) |
| CDC | Debezium | 3.7.1.Final | Outbox Event Router, PostgreSQL connector |
| Platform runtime | Node.js LTS + TypeScript | Node 24 LTS (26 LTS evaluated at MVP-2), TS 6 | Reuse Red Bank TS code and tests (ADR-AGAP-005) |
| Generated services | Java 25 LTS + Spring Boot | Temurin 25.0.x / Boot 4.2.0 | Latest LTS + current Boot for banking estates |
| DB | PostgreSQL + pgvector | 18.x (19.0 adopt at 19.1) | Temporal persistence, outbox, vectors in one engine |
| Identity | Keycloak (or corporate IdP) | 26.8.2 | OIDC, groups→roles, SCIM, DPoP support |
| Policy | Open Policy Agent | 1.23.0 | Rego bundles from skill packs |
| IaC | OpenTofu (Terraform-compatible) | 1.13.11 | Open-source; JSON plan for insights |
| Telemetry | OpenTelemetry Collector + Grafana | 0.166.0 / 13.3.2 | Vendor-neutral |
| Portal | Backstage | 1.57.4 | De-facto developer portal |
| Local inference | vLLM / Ollama | 0.34.0 / 0.40.21 | Server-grade GPU / laptop |
| Journey tests | Playwright + Cucumber | 1.65.2 / cucumber-jvm 8.1.0, cucumber-js | Real UI/auth path |
| Java AI libs (stack profile) | Spring AI / LangChain4j | 2.1.0 / 1.24.1 | Structured output in Java services |

## 14. Security and compliance architecture

Zero-trust ingress (OIDC + DPoP, prompt guard, PII sanitiser – reused from Red Bank `security-lib`), mTLS between services, least-privilege service accounts, secrets via External Secrets/Vault (never in Git), signed artefacts (Cosign) + SBOM (Syft) + provenance (SLSA level 3 target), kill switch (terminate workflows, scale workers to zero, revoke Kafka ACLs, freeze vector memory), tamper-evident audit (hash-chained `agap.audit` topic + WORM bucket), data classification tags enforced by OPA on every model call. Compliance mapping is in `AGAP-MVP-analysis.md` §8.

## 15. Reuse from Red Bank

See `agap/analysis/redbank-deep-dive.md` §3 for the reuse/adapt/drop table. In short: cognitive core, grounding, tiered provider, cache, cost ledger, approval contract, Slack verifier, DPoP/prompt guard/sanitizer, kill switch ideas, domain policy/generator and console concepts are carried over; the file-backed runtime and the Kafka REST bus are replaced.

## 16. EA tool connector layer (the owner, 18:24)

**Goal.** AGAP's architecture model (capabilities, applications, data objects, technology, processes, requirements, decisions) must interoperate bidirectionally with the client's EA repository, whatever tool it is. AGAP does not replace the EA tool; it keeps it current from delivery and runtime facts and consumes its target-state decisions (ADM phases A–F).

**Canonical interchange.**

- **ArchiMate 3.2 Model Exchange File Format (The Open Group "Open Exchange", XSD-validated)** for architecture content (elements, relationships, properties, views, organisations).
- **BPMN 2.0 XML (OMG, incl. DI)** for processes.
- AGAP's internal canonical model is a typed property graph whose node/edge types are a superset of ArchiMate 3.2 core + AGAP extensions (`FeatureIncrement`, `Checkpoint`, `Control`, `SLO`, `Release`) carried as ArchiMate properties with an `agap:` namespace, so round-trips through the exchange format are lossless for ArchiMate content and lossless-with-properties for extensions.

**Canonical port.** `EaConnector` is a versioned port on the Adapter Fabric (ADR-AGAP-015). Adapters are installable packages (`@agap/adapter-…` or a tenant's own package), never compiled into the core. Example sketch:

```ts
interface EaConnector {
  id: string;                       // 'leanix', 'ardoq', 'bizzdesign', 'alfabet', 'aris', ...
  capabilities(): { import: boolean; export: boolean; delta: boolean; webhooks: boolean; formats: ('archimate-oef'|'bpmn2'|'native')[] };
  pull(since?: Watermark): AsyncIterable<CanonicalChange>;   // full or delta
  push(changes: CanonicalChange[], mode: 'dry-run'|'apply'): Promise<PushReport>;
  metamodelMap(): MetamodelMapping;                          // declarative YAML, versioned
  health(): Promise<ConnectorHealth>;
}
```

Every adapter ships contract tests against a recorded fake of its API plus an ArchiMate OEF round-trip test, and must pass fabric conformance tests before it can be enabled. Credentials come from the vault (least privilege). Each installed adapter that talks to a third party is a registered ICT third-party arrangement (EU DORA Art. 28). The Adapter Boundary translates to the canonical model and isolates failures (§19).

**Sync and conflict policy.**

- Ownership per attribute class (configurable): EA tool is master for target state, capability hierarchy, lifecycle/roadmap and ownership; AGAP is master for delivery and runtime facts (releases, checkpoints, deployed versions, SLO attainment, DORA metrics, interfaces discovered from code/runtime); CMDB is master for infrastructure CIs.
- Changes carry `(source, sourceVersion, lastModified, actor)`; three-way merge against the last synced base. Non-overlapping changes merge automatically; same-attribute conflicts follow the ownership rule; ownership-less conflicts open a **HITL conflict review** (kind `ea-conflict`) – never silent overwrite. Deletions propagate as `retired` lifecycle status, never hard deletes.
- Push is always dry-run first; apply needs approval at exception level ≤ 6 or for any change touching target state.
- Cadence: event-driven push on `agap.release.promoted` and `agap.increment.rolledback`; pull nightly (T-1) plus webhooks where the tool supports them.

**Metamodel mapping (AGAP canonical → tool).**

| AGAP object | ArchiMate 3.2 | SAP LeanIX | Ardoq | Bizzdesign Horizzon | Alfabet | ARIS | MEGA HOPEX | Orbus iServer365 | BOC ADOIT | Avolution ABACUS |
|---|---|---|---|---|---|---|---|---|---|---|
| Domain / capability | Capability | Business Capability | Capability component | Capability | Business Capability | Function / Capability | Business Capability | Capability | Capability | Capability |
| Application / component | Application Component | Application | Application component | Application Component | Application | Application system type | Application | Application Component | Application Component | Application Component |
| Interface / API | Application Interface | Interface | Integration / API component | Application Interface | Information Flow / Interface | Screen / Interface | Application Interface / Exchange | Application Interface | Application Interface | Application Interface |
| Data object | Data Object / Business Object | Data Object | Data entity | Data Object | Business Object / Information | Information carrier / Entity type | Business Object / Data | Data Object | Data Object | Data Object |
| Technology / platform | Node / System Software / Technology Service | IT Component | Technology component | Node / System Software | ICT Object / Component | Hardware/Software component type | Technology / Software Technology | Node / System Software | Node / System Software | Node / Technology |
| Process | Business Process (+ BPMN 2.0) | Business Context / Process | Process | Business Process (+ BPMN) | Business Process | EPC / BPMN process | Process (BPMN) | Business Process | Business Process | Business Process |
| Requirement / feature | Requirement | (custom fact sheet) | Requirement | Requirement | Demand | Requirement | Requirement | Requirement | Requirement | Requirement |
| Decision (ADR) | Assessment / Principle | (custom fact sheet) | Decision | Principle / Assessment | Architecture Decision | — (attribute) | Decision | Principle | Principle | Decision |
| Release / checkpoint | Work Package / Plateau | Project / Lifecycle | Change / Initiative | Work Package / Plateau | Project | Project | Project / Plateau | Work Package | Work Package | Work Package |

Exact type names differ per tenant configuration; each plugin's `metamodelMap()` YAML is validated against the tenant's live metamodel at connect time (PoT step).

**Example adapters (not a delivery order).** MVP-2 delivers the port, the Adapter Fabric, generic ArchiMate OEF and BPMN 2.0 file exchange, conformance tests, and at least one example adapter (vendor or custom) to prove the path. Any other adapter — including the kinds of products often compared in analyst EA-tool reports, or a custom in-house repository — is installed when a tenant needs it, in any later increment. The table below is a catalogue of *example* interfaces a community or tenant adapter might use; it is not a priority list and no vendor is required first.

| Example kind | Typical interface an adapter might use | Formats | Notes |
|---|---|---|---|
| Generic ArchiMate OEF file exchange (any compliant tool) | file / git | ArchiMate OEF | Ships in MVP-2 as the universal fallback |
| Generic BPMN 2.0 XML | file / git | BPMN 2.0 | Ships in MVP-2 as the universal fallback |
| Commercial EA suites (examples: the major cloud and on-prem EA repositories) | vendor REST/GraphQL/OData, plus OEF where offered | native and/or OEF, BPMN | Example adapters only; install via the fabric |
| Commercial BPM or CMDB suites | vendor REST, bulk export, change feed or CDC | native, BPMN, or a documented export | Same rule; T-1 cadence in §17 |
| Custom in-house repository | whatever the tenant implements against the port and SDK | as declared in the manifest | First-class; must pass conformance |

## 17. BPM repositories and CMDB with T-1 freshness (the owner, 18:24)

**Sources.**

- BPM repositories: ARIS process repository (BPMN 2.0/AML export, REST), SAP Signavio Process Manager (BPMN 2.0 XML export via API), Camunda (BPMN 2.0 XML from Web Modeler/Zeebe resources), Bizagi Modeler/Studio (BPMN 2.0 XML export).
- CMDB: ServiceNow CMDB (Table API / scheduled export; IRE for writes), BMC Helix CMDB (REST API), Combodo iTop (REST/JSON API); generic CSV/Parquet drop.

**Ingestion pattern (T-1 snapshot + CDC delta).**

1. `Ingest_Daily_Snapshot` Temporal cron workflow per source at 02:00 tenant time: extract full snapshot (paged API or export file) → land immutable raw files (object storage, partitioned by `as_of_date`) → normalise to the canonical graph → data-quality checks → publish `agap.ingest.snapshot.completed`.
2. Intraday **CDC delta**: webhooks/events where the source supports them (ServiceNow business rules/outbound REST, Helix events, iTop triggers) or Debezium on a replica of a self-hosted CMDB DB → `agap.cmdb.cdc` / `agap.bpm.cdc`; deltas are applied on top of the last snapshot and marked provisional until the next snapshot confirms them.
3. **Reconciliation** (`Reconcile_Estate`): CMDB CIs ↔ EA application/technology components (§16) ↔ runtime telemetry (OTel `service.name`, `k8s.*`, deployed image digests, Backstage catalog). Matching by stable keys (CI sys_id ↔ EA external id ↔ catalog annotation), then fuzzy (name + owner + endpoints) with confidence; output: **drift report** (in CMDB not running, running not in CMDB, EA says retired but running, version mismatch, owner mismatch, missing SLO).
4. **Data quality** (each run, results as metrics + report): completeness (mandatory attributes), uniqueness (no duplicate CI identity), referential integrity (relationships resolve), validity (enumerations/lifecycle states), consistency (EA vs CMDB owner), freshness (as-of date). Failed critical checks quarantine the batch (previous good snapshot stays current) and raise a HITL ticket.
5. **Lineage**: OpenLineage events for every job (source → raw → canonical → reconciled → EA push), stored and shown per attribute ("where did this owner value come from").

**BPM → choreography.** `Ingest_BPM_Repository` maps a BPMN process to an AGAP choreography proposal: pools/lanes → bounded contexts/actors, message flows → Kafka CloudEvents (AsyncAPI 3.0 spec generated), service/user tasks → agent activities or HITL tasks, exclusive/parallel gateways → Temporal decision/fan-out, timer/boundary events → Temporal timers/compensation handlers, compensation events → saga steps. The proposal (AsyncAPI + Temporal workflow skeleton + Gherkin scenarios per path) goes to HITL review before any code is generated; once approved it feeds `Feature_Increment`.

**T-1 SLA** (also in MVP analysis §6): snapshot for business date D-1 available and reconciled by **06:00 tenant local time** (e.g. 06:00) on day D on ≥ 99% of days per month; staleness alert when the current snapshot is older than **26 h** or not landed by **06:30**; CDC delta lag p95 < 15 min where supported; drift report published by 07:00.

## 18. Product lifecycle & user journey (the owner, 6 Dec 2026 19:45)

**What AGAP is, in one sentence.** AGAP = the Red Bank agentive architecture platform **plus** the delivery operating model that runs it: chief orchestrator agents per product, squads of specialist agents (Business, Data, Application, Technology, CI/CD-DevSecOps), a traceable backlog, file-based orders and ratchet gates (journey test first, keep-or-revert). It takes one product from an empty page to running software in **Test → Staging → Pilot Prod → common Prod**, then maintains it and keeps it at **EU DORA compliance with CMMI Level 4 (Quantitatively Managed)** process maturity.

### 18.1 The journey a user sees

```mermaid
flowchart LR
  P[1 PRE-SEAT questionnaire] --> B[2 BDAT questionnaire]
  B --> V[3 Product definition: vision, use cases, customers, endpoints, API keys, 3P]
  V --> D[4 Discovery & reuse: git, CMDB, BPM, API registry]
  D --> DS[5 Design: ADM B-D, ADRs, choreography]
  DS --> BL[6 Build: increments + checkpoints]
  BL --> T[7 Test]
  T --> S[8 Staging]
  S --> PP[9 Pilot Prod]
  PP --> CP[10 common Prod]
  CP --> M[11 Maintain: SLOs, CMMI L4 control, exceptions]
  M -->|change request, Phase H| V
  subgraph Dashboard
    direction TB
    IN[Input sets 1-4] --- MON[AI-SDLC monitor] --- CFG[Environments, rollout, releases, costs]
  end
  Dashboard -.-> P
  Dashboard -.-> M
```

| Step | What the user does | What AGAP does | Output (artefact) | Gate | TOGAF ADM |
|---|---|---|---|---|---|
| 1 PRE-SEAT | Answers a short questionnaire: project type (new build or migration), domain, data (new / migrate from X, volume, classification), dependencies, deadlines, budget | Generates follow-up questions from the answers and the dependency/impact graph (e.g. a consumed core-banking API → "expected peak TPS? latency SLO? batch window?") | **Product Charter v1** (versioned answers + derived SLA/throughput targets + risk class) | Mandatory questions answered; charter approved by product owner | Preliminary, A |
| 2 BDAT | Answers the Business, Data, Application, Technology questionnaire (capabilities, entities and retention, components and integrations, hosting and stack profile) | Pre-fills from discovery and the charter; flags gaps and conflicts | **BDAT baseline + target draft** (ArchiMate model) | Architect review | B, C, D |
| 3 Product definition | States vision, use cases, in-house customers, provided endpoints, consumed endpoints, API key management strategy, third-party (3P) integrations | Recommends endpoints learned from use cases, discovered APIs and approved patterns; checks key strategy against policy | **Product Definition** (OpenAPI/AsyncAPI drafts, key-management policy, 3P register entries for EU DORA Art. 28) | Product owner + security approval | A, B, Requirements Mgmt |
| 4 Discovery & reuse | Connects git hosts, CMDB, BPM and API registries (read-only) | Finds existing services, APIs, processes and components that already meet a requirement; scores reuse vs build with cost | **Reuse report** (candidates, fit score, cost avoided, decision) | User accepts/rejects each candidate; reason recorded | E (opportunities) |
| 5 Design | Reviews proposals | Produces ADRs, choreography (AsyncAPI + Temporal skeleton), BDAT target, migration plan | ADRs, migration/transition plan, Kaneo-style backlog of feature increments | HITL per exception level | E, F |
| 6 Build | Watches the SDLC monitor; approves increments | Squads build each feature as an increment: test first, then code, then checkpoint | Code, tests, checkpoints, evidence | Journey green + guardrails 100% | G |
| 7–10 Rollout | Picks destinations and rollout strategy; approves promotions | `Promote_Environment` through Test, Staging, Pilot Prod, common Prod (§8) | Releases, change records, DORA events | OPA + HITL per environment | G |
| 11 Maintain | Sets SLOs, budgets, exception levels; reviews monthly control charts | Observes, self-heals within the exception band, updates dependencies, keeps DORA metrics in control (§18.9) | Incident records, CAPA cards, Phase H change requests | Exception catalogue rules (§18.7) | H |

### 18.2 PRE-SEAT and BDAT questionnaire engine (ADR-AGAP-008)

- Questions are **declarative**: a versioned question graph (`questionnaires/*.yaml`, validated by JSON Schema). Each question has an id, type (choice, number with unit, text, file, endpoint picker), `when` conditions on earlier answers, the artefact field it fills, and whether it is mandatory for a gate.
- **Dependency and impact generation.** Each answer can add nodes to the product's dependency graph (consumed system, data source, 3P). Rules attach follow-up templates to node types: a consumed synchronous API asks for peak and average rate (TPS), latency p95, availability and error budget; a migration asks for source volume, cut-over window, reconciliation tolerance and rollback plan; a regulated data class asks for residency and retention. The impact analysis walks the graph (who calls whom, shared data) and asks the questions whose answers change an SLA, a capacity number or a risk class. An LLM may **suggest** extra questions (grounded on skill packs, cited) but never removes a rule-driven one.
- Answers become the **Product Charter** (semantic-versioned, every change an increment with history). Derived numbers (target TPS with headroom, SLOs, RPO/RTO, CMMI L4 quantitative objectives) are shown back to the user in plain language for confirmation.
- Save-and-resume, progress indicator, "I don't know yet" allowed for non-gating questions (creates an open item on the backlog), every question has a "why we ask" line.

### 18.3 Product definition: vision, endpoints, API keys, 3P

- **Provided endpoints**: the user lists them or accepts recommendations. Recommender sources: use-case verbs and entities (BDAT data model), discovered APIs in the estate (avoid duplicates), approved API patterns (pagination, idempotency keys, problem+json errors). Output: OpenAPI 3.1 / AsyncAPI 3.0 drafts linted by Spectral.
- **Consumed endpoints**: picked from the discovered API registry or entered; each one gets a dependency node, a contract test stub and SLA questions (§18.2).
- **API key management strategy** (choice, enforced by OPA): OAuth 2.1 client credentials via Keycloak (default), mTLS + workload identity, or managed API keys in a gateway; secrets only in a vault (OpenBao/HashiCorp Vault/cloud KMS), rotation period (default 90 days), per-environment separation, no key ever in git (gitleaks gate). Plaintext keys in config are rejected by policy.
- **3P integrations**: each becomes an ICT third-party entry (provider, service, criticality, data shared, exit plan) feeding the EU DORA register of information (Art. 28).

### 18.4 Discovery and reuse before build (ADR-AGAP-010)

| Source kind | Canonical port (read-only) | What it finds | MVP |
|---|---|---|---|
| Code hosts (git) | `DiscoveryConnector` kind `code-host` (shallow clone into an ephemeral sandbox) | services, languages, build files, OpenAPI/AsyncAPI files, Dockerfiles, IaC, test coverage, licences | 2 |
| API registries | `DiscoveryConnector` kind `api-registry` | published APIs, versions, owners, consumers | 2 |
| CMDB | `DiscoveryConnector` kind `cmdb` (§17, T-1) | CIs, relationships, environments, owners | 2 |
| BPM / process repositories | `DiscoveryConnector` kind `bpm` (§17) | processes, tasks, events that already exist | 2 |
| EA tools | `EaConnector` port (§16) | capabilities, applications, interfaces | 2 |

Adapters for these kinds are **installed** through the Adapter Fabric (§19, ADR-AGAP-015): any vendor product or a custom in-house component can be added, versioned, enabled after conformance tests, disabled or uninstalled, without a core change. The core never depends on a vendor type; the Adapter Boundary translates to the canonical model and isolates failures. Named products, if mentioned elsewhere, are examples only, not a delivery order.

**Reuse score** per requirement = functional fit (embedding + rule match on capability, entity and operation) × non-functional fit (SLA, data class, residency) × health (owner exists, recent commits, coverage, CVEs) − integration cost. Cost avoided = estimated build points × team rate − integration points × rate (rates from the dashboard). Candidates above threshold are shown first; the user decides; "build anyway" needs a reason (recorded as an ADR line). Discovery never writes to the source systems and stores only metadata, not source code, outside the ephemeral sandbox.

### 18.5 The dashboard (one console for the user)

| Area | What the user can do |
|---|---|
| **Inputs** | Upload or connect the four input sets (Set 1 business Gherkin + domain knowledge + Figma; Set 2 API/DB/IaC estate; Set 3 SLA/DORA expectations; Set 4 regulatory skill packs), see validation status per file (parsed, linted, gaps) |
| **AI-SDLC monitor** | Live view per product: lifecycle step, ADM phase, active orchestrators and agents, current increment, journeys green/red, checkpoints timeline, approvals waiting, model cost so far, exceptions raised and what was rolled back |
| **Environments & destinations** | Choose destinations for Test, Staging, Pilot Prod, common Prod (Kubernetes cluster/namespace via GitOps repo, cloud account via OpenTofu workspace, on-prem target); one destination per environment |
| **Rollout strategy** | Per environment: all-at-once (non-prod), blue-green, canary steps (e.g. 5/25/50/100), pilot cohort definition (customer list, region or traffic %), auto-abort rules |
| **EU DORA metrics** | Targets for the DORA four keys + reliability, quantitative objectives and control limits (§18.9), incident classification thresholds |
| **Phase events** | Subscribe to lifecycle events (phase started/finished, gate waiting, exception, rollback, release) via console, email, Slack or Teams |
| **Feature sets** | Add or remove expected feature sets; removal of a delivered feature becomes a HITL rollback/removal increment (§5) |
| **Releases & costs** | Release calendar (dates, freeze windows), budget per release and per month (model tokens, compute, people-time estimate), forecast vs actual; a release that would exceed its budget asks for approval |

Built API-first (every action is a public API call; the console is one client), WCAG 2.2 AA, plain-language labels, every screen answers "what is happening, what do you need from me, what happens next".

### 18.6 Environments and destinations

Sandbox (internal) → **Test** → **Staging** → **Pilot Prod** → **common Prod** (gates in §8). Pilot Prod is a production deployment exposed to a limited cohort; by default it is the same production estate with cohort routing (feature flags + rollout), optionally a separate pilot cluster/tenant. Exit criteria for Pilot → common Prod are set in the dashboard (minimum duration, SLOs met, zero Sev-1/2, CFR within control limits).

### 18.7 Exception catalogue and checkpoint rollback (ADR-AGAP-012)

Each product gets an **exception catalogue** (shown in the dashboard, extendable): id, description, detection (signal), severity, the exception-handling level at or above which AGAP may act alone, action, and compensation.

| Id | Exception | Detected by | Default action |
|---|---|---|---|
| EX-01 | Journey or contract test fails after an increment | CI / workflow activity | Auto-rollback to last green checkpoint in Sandbox/Test; keep the failing diff as a draft branch (best effort kept) |
| EX-02 | Policy gate denies (coverage, secrets, SBOM, licence) | OPA | Stop promotion; open fix increment |
| EX-03 | Model output invalid after bounded retries | cognitive core | Fall back tier → HITL |
| EX-04 | Dependency unavailable / rate-limited | circuit breaker | Retry with backoff, then pause workflow |
| EX-05 | Approval timeout | Temporal timer | Treat as reject, escalate |
| EX-06 | SLO burn in Pilot/common Prod | Prometheus burn-rate alert | Auto-abort rollout; propose rollback (HITL in prod) |
| EX-07 | Data migration reconciliation mismatch above tolerance | reconcile activity | Halt cut-over; roll back to pre-migration checkpoint |
| EX-08 | Budget overrun forecast | cost ledger | Pause non-essential work; ask approval |
| EX-09 | Drift between CMDB/EA and runtime | §17 reconcile | Open drift card; remediate in non-prod by level |
| EX-10 | Security finding ≥ high | scanners | Block promotion; hotfix increment |

**Rollback semantics.** Every pipeline step runs inside a Temporal workflow with a saga stack and checkpoint (§5). On an exception the workflow compensates in reverse order to the **last good checkpoint**, keeps completed, still-valid work (artefacts, test results, drafts) as "best-effort salvage" linked to the exception record, and resumes from that checkpoint after the fix. In Sandbox/Test it acts automatically when the product's exception level allows; Staging and above need HITL (hard floor for production).

### 18.8 Orchestrator hierarchy and shared memory (ADR-AGAP-009)

- One **chief orchestrator** per product (a Temporal parent workflow + an agent identity). It owns the Product Charter, backlog, ratchet and gates.
- **Sub-orchestrators** can be added for subprojects or subproducts (e.g. "payments-notifications"); each is a child workflow on its own task queue with its own squad, budget and exception level ≤ the chief's.
- **Memory tiers:** (1) product memory — charter, decisions/ADRs, glossary, approved patterns: written by the chief, read by all children; (2) sub-orchestrator working memory — private; (3) episodic log — every prompt/decision with pillar metadata for audit. Children propose additions to product memory; the chief (or a human by level) promotes them. Stored in PostgreSQL + pgvector with row-level security per product.
- **Models per orchestrator:** each orchestrator selects internal (local vLLM/Ollama) or cloud providers through the same policy (ADR-AGAP-004): restricted data stays local; cloud only for allowed data classes and residencies.
- Prompts are cache-shaped: stable prefix (rules + product memory digest) first, task-specific part last, so vendor prompt caching and chunking work.

### 18.9 EU DORA at CMMI Level 4: quantitative management (ADR-AGAP-011)

CMMI Level 4 ("Quantitatively Managed") means the process is managed with **quantitative objectives, process performance baselines (PPBs) and statistical control**, not just defined. EU DORA (Regulation (EU) 2022/2554) does not prescribe CMMI; AGAP uses CMMI L4 as the maturity yardstick for how well the DORA obligations are run. Mapping:

| EU DORA obligation | Process AGAP runs | Measures (baseline + control) | Quantitative objective (default, editable) |
|---|---|---|---|
| ICT risk management framework (Art. 5–6) | Risk-classified Product Charter, OPA controls, change governance | % changes with complete evidence; control-gate pass rate | 100% evidence; gate pass rate within control limits |
| Identification (Art. 8) | Discovery + CMDB T-1 reconcile | asset inventory completeness; drift count per week | ≥ 99% CIs reconciled; drift within limits |
| Protection & prevention (Art. 9) | Secret/key policy, scanning, least privilege | vulnerable dependency age (days); secrets findings | critical CVE fix ≤ 7 days |
| Detection (Art. 10) | OTel + SLO burn alerts | mean time to detect | MTTD ≤ 5 min (p90) |
| Response & recovery, backup (Art. 11–12) | Checkpoint rollback, DR drills | failed-deployment recovery time; rollback time; RPO/RTO drill results | recovery < 1 h; rollback < 15 min |
| Learning & evolving (Art. 13) | Post-incident review → Phase H → CAPA card | % incidents with CAPA closed in 30 days | ≥ 90% |
| Incident management, classification, reporting (Art. 17–19) | `agap.incident.*`, classification rules, report templates | classification latency; report on time | 100% on time |
| Resilience testing (Art. 24–26) | Scheduled resilience/DR/chaos workflows | tests run vs plan; findings closed | 100% of plan |
| ICT third-party risk, register of information (Art. 28–30) | 3P register from product definition | register completeness; exit-plan coverage | 100% critical 3P with exit plan |
| Delivery performance (DORA four keys + reliability) | `Promote_Environment` events | deployment frequency, lead time, CFR, recovery time, SLO attainment | GA targets in MVP analysis §7 |

**SPC method.** For each metric AGAP computes a PPB after ≥ 20 data points (releases, weeks or incidents) and plots an **XmR (individuals and moving range) chart**: centre line = mean, UCL/LCL = mean ± 2.66 × average moving range (bounded at 0 where negative). Special-cause signals use the Western Electric rules (one point beyond 3σ; 2 of 3 beyond 2σ on one side; 8 in a row on one side). A signal raises `agap.process.special-cause`, opens a CAPA card, and is shown on the dashboard; baselines are recomputed only after a deliberate process change (recorded as an ADR), so a degraded process cannot quietly reset its own limits. Process performance models (e.g. predicted lead time from increment size and HITL wait) are added in MVP-4.

#### 18.9.1 Formal external CMMI appraisal (the owner, 20:08; ADR-AGAP-011 amended)

AGAP will be taken through a **formal external CMMI appraisal at maturity level 4**, using the CMMI model and official appraisal method current at the time of the appraisal (ISACA / CMMI Institute; as of this writing CMMI V3.x and the Benchmark Appraisal, or their successors). AGAP does not itself issue a CMMI rating.

**Appraisal-readiness workstream.** An evidence repository maps each item to the practice areas in scope. Objective evidence is collected automatically from telemetry, the traceable backlog and git (rules classify; an LLM may only suggest a mapping). A gap analysis reports coverage and missing artefact types. A mock appraisal walks the pack and turns findings into CAPA cards. A time-boxed, read-only `appraiser` role can view and export only the evidence pack and process metrics (no secrets, source or personal data); access is audited; an immutable snapshot can be exported.

**Timing.** Capture starts in earlier MVPs (events from MVP-0/1 are retained and tagged) so a history exists by appraisal time. Repository in MVP-2; measurement evidence linked in MVP-3; gap analysis in MVP-4; **readiness, mock appraisal and appraiser access in MVP-5**. Internal "in quantitative control" is an input to readiness, not a substitute for the formal rating. Booking an appraiser and paying fees need the owner's approval when a date is set.

### 18.10 Operating model carried from the Engineering Lead structure

| Element | In AGAP |
|---|---|
| Chief orchestrator + squads (BDAT + CI/CD-DevSecOps) | Orchestrator hierarchy §18.8; squad roles = agent types |
| Traceable backlog (Kaneo-style cards, START/PROGRESS/DONE) | Built-in backlog with the same card lifecycle; export to Jira/Kaneo via connector |
| Orders files with stable prefixes | Prompt assembly: stable prefix + task file index + ask last (cache-shaped) |
| Ratchet gates (locked journey metric, guardrails 100%, heldout, keep-or-revert) | Every increment's gate; graders hashed and immutable during a round |
| Cumulative regression | Each MVP/release keeps earlier journeys green; regression manifest per release |
| Budget and economics (pillar metadata, model routing) | Cost ledger + routing policy per orchestrator; dashboard costs |

## 19. Adapter Fabric and Adapter Boundary (the owner, 20:08–20:11)

**Brand-agnostic, installable, isolated.** Adapters for code hosts, API registries, CMDB, BPM, EA tools, ITSM, LLM providers and deploy targets are **installed** into AGAP (ADR-AGAP-015). A tenant can add a commercial brand or a custom in-house component without changing the core. Named products anywhere in these docs are examples, not a delivery order.

```mermaid
flowchart TB
  CORE[AGAP core domain services]
  PORTS[Canonical ports + canonical domain model<br/>semver, compatibility + deprecation window]
  ACL[Adapter Boundary<br/>translate · timeout · circuit breaker · bulkhead · degrade]
  REG[Adapter registry<br/>install · version · enable · disable · uninstall]
  subgraph Sandboxes
    A1[Vendor adapter A]
    A2[Vendor adapter B]
    A3[Custom in-house adapter]
  end
  CORE --> PORTS --> ACL
  REG --> ACL
  ACL --> A1
  ACL --> A2
  ACL --> A3
```

**Registry and lifecycle.** Install a signed package, list versions, enable (only after conformance tests pass), disable, uninstall, roll back. A manifest (`agap.adapter.yaml`) declares id, semver, kind, SPI version, capability descriptor, required secret names, resource limits and signature. An **SDK and template** ship so a tenant can build a custom adapter, with a fake backend and a CI conformance job. **Hot install** loads a new adapter without restarting core services.

**Adapter Boundary (anti-corruption / abstraction layer).** The core depends only on the versioned canonical ports and the canonical domain model — never on a vendor or custom type, client or error. The Boundary translates both ways, runs each adapter **out-of-process** with least-privilege vault credentials, a network allow-list and CPU/memory limits, applies **timeouts, circuit breakers and bulkheads**, and on failure marks the adapter unhealthy while the **core stays up**. Contract tests run on both sides (core as consumer, adapter as provider). **Degraded mode:** reads serve the last good cached snapshot with a staleness warning; writes are queued or refused clearly; the rest of the product journey continues. See journeys AGAP-J24 (install a custom adapter and pass conformance) and AGAP-J25 (a faulty adapter is isolated and the platform stays healthy).
