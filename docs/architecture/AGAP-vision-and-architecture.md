# AGAP – Enterprise Grade Agentic Architecture Platform

Vision and architecture, Draft v0.1 (EL-33, 6 Dec 2026, Engineering Lead for Ali Çopur). Status: draft for the AGAP chief; decisions recorded in `agap/adr/`.

## Index

0. North star: TOGAF-to-DORA lifecycle, ADM mapping, closed loop (§0) · 1. Context and goals (§1) · 2. Capability map (§2) · 3. C4 context (§3) · 4. C4 containers (§4) · 5. Choreography + Temporal, per-feature checkpoints, HITL rollback (§5) · 6. Input pipelines (§6) · 7. Outputs (§7) · 8. Environment promotion (§8) · 9. CoE telemetry, EA traceability, CDC, CMDB (§9) · 10. Developer portal registrar (§10) · 11. Reporting (§11) · 12. Configuration model (§12) · 13. Technology choices with versions (§13) · 14. Security and compliance architecture (§14) · 15. Reuse from Red Bank (§15) · 16. EA tool connector layer (§16) · 17. BPM repositories and CMDB T-1 ingestion (§17)

## 0. North star (Ali, 6 Dec 2026 18:26)

**AGAP is a TOGAF-to-DORA, AI-driven, product-driven lifecycle platform with autonomy across implementation, production roll-out and maintenance.** It starts at the TOGAF ADM (architecture intent, capabilities, decisions), turns decisions into a product backlog (Kaneo in our operation; Jira/ADO for clients), builds and deploys through HITL-gated environments, runs and observes the product, maintains it with bounded autonomy (self-healing, dependency updates, drift remediation) governed by the exception-handling level 1–10, and feeds everything back into ADM Phase H. Success is measured by the **DORA four keys plus reliability** (delivery performance) and by evidence for **EU DORA, Regulation (EU) 2022/2554** obligations (ICT risk management, incident reporting, resilience testing, ICT third-party risk).

### 0.1 Closed lifecycle loop

```mermaid
flowchart LR
  P[Preliminary + A Vision<br/>Architecture principles, capability map] --> BCD[B Business / C Information Systems / D Technology<br/>baseline vs target, gaps]
  BCD --> EF[E Opportunities and Solutions / F Migration Planning<br/>work packages, roadmap, ADRs]
  EF -->|HITL: ARB approves roadmap| BL[Product backlog<br/>Kaneo epics and cards, Gherkin features]
  BL --> BUILD[Build<br/>Feature_Increment: design, scaffold, tests, checkpoint]
  BUILD -->|HITL by exception level| INT[Integration]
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

**AGAP** is a platform that takes four input sets (business Gherkin + domain knowledge + Figma; API/DB/IaC estate insights; SLA/DORA expectations; regulatory skill packs) and produces governed outputs (sandboxed PoC, PoC/PoT, promoted releases through Integration → Staging → Production behind HITL, CoE telemetry and EA traceability, developer portal registration, reports). Every feature is an **increment with a checkpoint**; every increment can be **added or removed** and **rolled back after HITL approval**.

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
| C8 Environment governance | Sandbox, Integration, Staging, Production promotion; GitOps; drift detection | 0 / 1 / 2 |
| C9 Telemetry & CoE | OpenTelemetry traces/metrics/logs, FinOps (token cost), agent quality, SLO burn | 1 / 3 |
| C10 EA traceability | Traceability graph, ArchiMate export, CMDB sync, CDC feeds | 2 |
| C11 Developer portal | Backstage catalog registrar, TechDocs, scaffolder templates, API docs | 1 |
| C12 Reporting | Executive, CAB, compliance, DORA, FinOps, model-risk reports | 1 / 3 |
| C13 Configuration | Model provider, fine-tune level, stack profile, exception-handling level, environment policy | 0 / 3 |
| C14 EA tool interoperability | ArchiMate 3.2 OEF + BPMN 2.0 canonical exchange, EaConnector plugin SPI, bidirectional sync with conflict policy (§16) | 2–5 |
| C15 BPM + CMDB T-1 ingestion | Daily snapshot + CDC delta, reconciliation vs EA and runtime, data quality, lineage, BPM → choreography (§17) | 2 |
| C16 TOGAF ADM lifecycle | ADM phase workflows, Requirements Management graph, Phase H feedback from run/maintenance (§0) | 2 / 4 |
| C17 Maintenance autonomy | Self-healing, dependency updates, drift remediation bounded by exception level (§0.4) | 3 / 4 |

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
System_Ext(git, "Git hosting (GitHub/GitLab)", "Repos, PRs, CI")
System_Ext(llm, "Model providers", "Local vLLM/Ollama or cloud vendor")
System_Ext(chat, "Slack / Teams", "Approval channel")
System_Ext(idp, "Corporate IdP", "OIDC / SAML, SCIM")
System_Ext(cmdb, "CMDB (e.g. ServiceNow)", "CIs, change records")
System_Ext(k8s, "Runtime platforms", "Kubernetes/OpenShift, cloud accounts")
System_Ext(itsm, "ITSM / Jira", "Change tickets, epics")
System_Ext(obs, "Observability stack", "Grafana, Prometheus, Tempo, Loki")
System_Ext(ea, "EA tools", "LeanIX, Bizzdesign, Alfabet, ARIS, Ardoq, HOPEX, iServer, ADOIT, ABACUS ...")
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
  Container(eac, "EA / BPM / CMDB connectors", "@agap/ea-* plugins (SPI)", "ArchiMate OEF, BPMN 2.0, LeanIX, Bizzdesign, Alfabet, ARIS, ... ; T-1 snapshot + CDC [MVP-2+]")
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
| `Promote_Environment` (per release, per env) | Move a checkpoint Integration → Staging → Production | OPA gate → HITL Update (quorum per env) → GitOps PR merge/ArgoCD sync → smoke + SLO probe → mark promoted; on probe failure auto-proposes rollback |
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
Note over T,G: Promote_Environment C7 → Integration → Staging (HITL each)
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
| 3 | Integration / Staging / Production | `Promote_Environment` per env, each behind OPA + HITL Update; Prod needs quorum 2 and change record in ITSM | §8 |
| 4 | CoE telemetry, EA traceability, CDC, CMDB | OTel everywhere; traceability graph; Debezium CDC; CMDB adapter | §9 |
| 5 | Developer portal registrar | Backstage entity provider registers Components/APIs/Resources/Systems/Domains + TechDocs | §10 |
| 6 | Reporting | Scheduled + on-demand reports from the graph and metrics | §11 |

## 8. Environment promotion (Integration → Staging → Production)

| Env | Purpose | Data | Gate (OPA) | HITL | Deploy |
|---|---|---|---|---|---|
| Sandbox | PoC, agent experiments | synthetic | none beyond guardrails | by exception level | compose / ephemeral ns |
| Integration | contract + journey tests with real dependencies (stubs where needed) | synthetic + masked | CI green, coverage ≥ 85%, gitleaks clean, SBOM, journey green | 1 approver (tech lead) | GitOps PR auto-merge after approval |
| Staging | prod-like, performance + resilience, DR rehearsal | masked prod-like | + SLO probes pass, perf budget, OPA regulatory controls, pen-test findings ≤ medium | quorum 2 (architect + risk) | ArgoCD sync window |
| Production | live | real | + change record approved, freeze calendar, error budget not exhausted | quorum 2 (change manager + service owner), approver ≠ author | progressive delivery (Argo Rollouts canary 10/50/100) with auto-abort |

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
environments: [sandbox, integration, staging, production]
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

## 16. EA tool connector layer (Ali, 18:24)

**Goal.** AGAP's architecture model (capabilities, applications, data objects, technology, processes, requirements, decisions) must interoperate bidirectionally with the client's EA repository, whatever tool it is. AGAP does not replace the EA tool; it keeps it current from delivery and runtime facts and consumes its target-state decisions (ADM phases A–F).

**Canonical interchange.**

- **ArchiMate 3.2 Model Exchange File Format (The Open Group "Open Exchange", XSD-validated)** for architecture content (elements, relationships, properties, views, organisations).
- **BPMN 2.0 XML (OMG, incl. DI)** for processes.
- AGAP's internal canonical model is a typed property graph whose node/edge types are a superset of ArchiMate 3.2 core + AGAP extensions (`FeatureIncrement`, `Checkpoint`, `Control`, `SLO`, `Release`) carried as ArchiMate properties with an `agap:` namespace, so round-trips through the exchange format are lossless for ArchiMate content and lossless-with-properties for extensions.

**Plugin SPI.** `EaConnector` (TypeScript interface, packaged as `@agap/ea-<tool>` plugins, discovered via the config):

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

Every connector ships contract tests against a recorded fake of the tool's API plus an ArchiMate OEF round-trip test; credentials come from the vault; each tool is a registered ICT third-party arrangement (EU DORA Art. 28).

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

**Tools and APIs (verify each in its PoT; vendor names and Gartner Magic Quadrant placement change between editions).**

| Tool | Interface to use | Formats | MVP |
|---|---|---|---|
| Generic ArchiMate OEF file exchange (Archi, any compliant tool) | file / Git | ArchiMate OEF | **MVP-2** |
| Generic BPMN 2.0 XML | file / Git | BPMN 2.0 | **MVP-2** |
| SAP LeanIX | GraphQL + REST (Integration API) | native, ArchiMate via mapping | **MVP-2** |
| Bizzdesign (Horizzon / Enterprise Studio) | Horizzon REST API; OEF import/export | ArchiMate OEF, BPMN | **MVP-2** |
| Ardoq | REST API | native | **MVP-3** |
| Software AG Alfabet | Alfabet RESTful services | native, OEF via mapping | **MVP-3** |
| ARIS (architecture + process repository) | ARIS REST APIs; AML/BPMN export | BPMN 2.0, AML, ArchiMate method | **MVP-3** |
| MEGA HOPEX | HOPEX GraphQL/REST API | native, OEF | **MVP-4** |
| Orbus iServer365 | REST/OData API | native, OEF | **MVP-4** |
| BOC ADOIT | REST API; OEF import/export | ArchiMate OEF | **MVP-4** |
| Avolution ABACUS | REST API; OEF import/export | ArchiMate OEF | **MVP-4** |
| Capsifi, QualiWare, Planview (EA) | REST APIs | native / OEF | **MVP-5** (plugin via SPI, community or on demand) |

## 17. BPM repositories and CMDB with T-1 freshness (Ali, 18:24)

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

**T-1 SLA** (also in MVP analysis §6): snapshot for business date D-1 available and reconciled by **06:00 tenant local time** (e.g. 06:00 Dubai) on day D on ≥ 99% of days per month; staleness alert when the current snapshot is older than **26 h** or not landed by **06:30**; CDC delta lag p95 < 15 min where supported; drift report published by 07:00.
