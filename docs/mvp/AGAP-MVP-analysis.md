# AGAP – MVP analysis, feature sets, SLAs/SLOs, DORA, NFRs

Draft v0.1 (EL-33, 6 Dec 2026). Companion to `AGAP-vision-and-architecture.md`. Effort in story points (pts; 1 pt ≈ 45 chief model steps per the operation's budget rule) and calendar estimate for one chief + up to 4 sub-agents.

## Index

1. MVP ladder overview (§1) · 2. Feature sets per MVP with MoSCoW (§2) · 3. PoC vs PoT register (§3) · 4. Risks (§4) · 5. Assumptions and dependencies (§5) · 6. SLAs/SLOs per environment (§6) · 7. DORA targets and measurement (§7) · 8. NFRs and compliance mapping (§8) · 9. Ratchet metric, guardrails, heldout (§9)

## 1. MVP ladder

North star: AGAP is a **TOGAF-to-DORA, AI-driven, product-driven lifecycle platform** with autonomy across implementation, production roll-out and maintenance. Each rung closes more of the loop ADM decision → backlog → build → HITL deploy per environment → run/observe → maintenance autonomy → Phase H.

| MVP | Name | Outcome (user-visible) | Journeys (metric) | Effort | Kind |
|---|---|---|---|---|---|
| **Draft MVP = MVP-0** | Sandboxed PoC | A BA signs in, submits a Gherkin feature + OpenAPI file, AGAP designs and scaffolds it in the sandbox, an approver approves in the console, a checkpoint is written; a second feature is added and then rolled back to the first checkpoint after HITL approval | AGAP-J1..J5 | 34 pts (~1 week) | PoC + 2 PoTs |
| **MVP-1** | Governed Integration | Estate insight (API repo + DB schema + OpenTofu plan), SLA/DORA ingestion, promotion Sandbox → Integration behind OPA + HITL, Slack signed approvals, Backstage registrar, first reports, OTel | AGAP-J6..J10 (+ J1..J5 inherited) | 40 pts (~1.5 weeks) | PoC |
| **MVP-2** | Staging & Production governance + ADM-to-production loop | Promotion to Staging/Production with quorum 2, ITSM change record, regulatory skill packs → OPA, Debezium outbox/CDC, EA traceability graph, **ArchiMate 3.2 OEF + BPMN 2.0 round-trip, LeanIX + Bizzdesign connectors, BPM import → choreography, CMDB T-1 snapshot + CDC + reconcile + drift report (ServiceNow, iTop), TOGAF ADM workflows A–H with Phase H feedback**, rollback in Staging | AGAP-J11..J15 | 89 pts (~4 weeks; split into MVP-2a governance and MVP-2b EA/ADM loop if the budget gate trips) | PoC + PoT (Debezium, CMDB, OEF round-trip) |
| **MVP-3** | Design-to-code & CoE | Full Figma integration, CoE Grafana dashboards, cloud vendor tier with residency policy, fine-tune levels 1–7, exception bands 1–6, Teams adapter, **EA connectors Ardoq, Alfabet, ARIS (architecture + process), Signavio/Camunda/Bizagi BPM, BMC Helix CMDB, maintenance autonomy v1 (dependency updates, drift remediation in non-prod)** | AGAP-J16..J20 | 40 pts | PoC + PoT (Figma variables, cloud residency) |
| **MVP-4** | Autonomy & resilience | Fine-tune 8–10 (LoRA/DPO pipeline), exception bands 7–10, kill switch rehearsal, HA (Temporal multi-node, Kafka 3 brokers), DR (RPO 15 min/RTO 1 h), progressive delivery, **self-healing on SLO burn, EU DORA resilience-testing workflows, EA connectors MEGA HOPEX, Orbus iServer365, BOC ADOIT, Avolution ABACUS** | AGAP-J21..J25 | 50 pts | PoT heavy |
| **MVP-5 (GA)** | Enterprise hardening | Multi-tenant, SSO/SCIM, evidence packs for ISO 27001/DORA audits, performance at target scale, 99.9% prod SLO, SLSA L3, **EU DORA incident-report templates and register of information export, EA plugins Capsifi, QualiWare, Planview via SPI** | AGAP-J26..J30 | 45 pts | Hardening |

Red Bank feature parity (Ali 18:24): every Red Bank capability maps to AGAP-RB-001..079 with its landing MVP in `redbank-parity-matrix.md`; an MVP is not done while a row assigned to it lacks a covering test.
Cumulative regression applies from MVP-1: every MVP keeps all earlier journeys, unit, contract, smoke and P0 suites green with a `regression/MVP-n.manifest`.

## 2. Feature sets per MVP (MoSCoW)

### MVP-0 Draft (Sandboxed PoC)

| Id | Feature set | MoSCoW | PoC/PoT | Pts | Journey |
|---|---|---|---|---|---|
| FS-0.1 | Repo bootstrap: pnpm monorepo, CI (ubuntu-latest), gitleaks, Dependabot, docker compose sandbox (Temporal dev server, Kafka KRaft single node, PostgreSQL 18, Keycloak, Ollama optional) | Must | – | 3 | all |
| FS-0.2 | Identity: Keycloak realm `agap`, roles `ba`, `approver`, `architect`, `auditor`; console OIDC login (PKCE) | Must | PoC | 3 | J1 |
| FS-0.3 | Intake: Gherkin upload + parse + lint + glossary binding; OpenAPI upload + Spectral lint | Must | PoC | 5 | J1 |
| FS-0.4 | Cognitive core port from Red Bank (`askJson`, grounding, cache, cost ledger, tiered provider) with scripted + Ollama adapters | Must | PoC | 5 | J2 |
| FS-0.5 | `Feature_Increment` workflow on real Temporal: design → HITL review → scaffold (TS profile) → tests → checkpoint; saga stack | Must | **PoT-1** | 6 | J2, J3 |
| FS-0.6 | Approval queue in console: Temporal Update approve/reject with validator (role, verified evidence), evidence view | Must | PoC | 4 | J3 |
| FS-0.7 | Checkpoint store + timeline view; add second feature; `Rollback_To_Checkpoint` with HITL approval and compensations (flag off, git revert of sandbox repo, compose redeploy) | Must | **PoT-2** | 6 | J4 |
| FS-0.8 | Outbox (polling relay) → Kafka CloudEvents `agap.increment.*`; idempotent consumer writes audit | Should | PoC | 2 | J5 |
| FS-0.9 | Config file v0: provider mode (local/scripted), exception level 1–4 behaviour, stack profile `ts-node24-fastify` | Should | PoC | 2 | J2 |
| FS-0.10 | Deck v0 (HTML) + README/HLD | Could | – | 1 | – |
| — | Figma, Backstage, CMDB, cloud vendors, staging/prod | Won't (MVP-0) | | | |

### MVP-1 Governed Integration

| Id | Feature set | MoSCoW | PoC/PoT | Pts |
|---|---|---|---|---|
| FS-1.1 | Estate insight: API repo scan (OpenAPI/AsyncAPI), DB schema introspection (read-only), OpenTofu plan JSON analysis, dependency graph | Must | PoC | 8 |
| FS-1.2 | Quality targets: OpenSLO import, DORA target sheet, baseline from OTel | Must | PoC | 5 |
| FS-1.3 | `Promote_Environment` Sandbox → Integration with OPA gate (CI green, coverage ≥ 85%, gitleaks, SBOM, journey) + HITL | Must | PoC | 8 |
| FS-1.4 | Slack signed approvals (port of Red Bank verifier) + identity mapping to Keycloak subject | Must | PoC | 4 |
| FS-1.5 | Backstage 1.57 app + AGAP entity provider (Component/API/System) + approval plugin | Should | PoC | 6 |
| FS-1.6 | OTel instrumentation + collector + Grafana CoE v0 (workflow, model cost, HITL latency) | Should | PoC | 4 |
| FS-1.7 | Reports v0: CAB pack and DORA Four Keys (Integration) | Should | PoC | 3 |
| FS-1.8 | Cumulative regression manifest + CI cumulative tags | Must | – | 2 |

### MVP-2 Staging & Production governance + ADM loop

Must (added 18:24/18:26): ArchiMate 3.2 OEF import/export with lossless round-trip (PoT-8) (8), BPMN 2.0 import → choreography proposal (AsyncAPI + Temporal skeleton) with HITL review (8), EaConnector SPI + LeanIX and Bizzdesign plugins with three-way merge and conflict review (10), CMDB T-1 daily snapshot + CDC delta + reconciliation vs EA and runtime + DQ checks + OpenLineage + drift report, ServiceNow and iTop (PoT-9) (10), TOGAF ADM phase workflows Preliminary–H + Requirements Management with Phase H feedback into the backlog (8). Also Must: Staging/Prod promotion with quorum 2 and 4-eyes validator (8), ITSM change record adapter (Jira/ServiceNow) (5), regulatory skill packs v1 (EU DORA, ISO 27001 Annex A, GDPR, UAE PDPL, CBUAE) → OPA bundles + citation corpus (10), Debezium outbox relay replacing polling (PoT-3) (5), EA traceability graph + ArchiMate export (8). Should: CMDB adapter (ServiceNow + Backstage-as-CMDB) (PoT-4) (6), rollback in Staging rehearsal (3).

### MVP-3 Design-to-code & CoE

Must: Figma REST/variables ingestion and frame↔scenario mapping (PoT-5) (8), CoE dashboards (FinOps, agent quality, SLO burn, DORA) (6), fine-tune levels 1–7 per domain/subdomain (8), exception bands 1–6 (5). Should: cloud vendor tier with residency/data-class policy (PoT-6) (8), Teams approval adapter (3). Could: Java 25/Spring Boot 4.2 stack profile generator (5).

### MVP-4 Autonomy & resilience

Must: kill switch end-to-end rehearsal (5), HA Temporal (3 history shards nodes) + Kafka 3 brokers + PG HA (10), DR drill RPO 15 min/RTO 1 h (8), Argo Rollouts canary with auto-abort → rollback proposal (8). Should: LoRA/DPO pipeline for levels 8–10 (PoT-7) (13), exception bands 7–10 with post-hoc review-to-keep (6).

### MVP-5 GA

Must: multi-tenancy (namespaces, Temporal namespaces, Kafka ACL per tenant) (13), SSO/SCIM (5), audit evidence packs (ISO 27001/DORA/GDPR) (8), load test at target scale (500 concurrent workflows, 50 approvals/min) (8), SLSA L3 provenance (5). Should: marketplace of skill packs (6).

## 3. PoC vs PoT register

| Id | Type | Hypothesis (falsifiable) | Pass criterion | MVP |
|---|---|---|---|---|
| PoC-0 | PoC | A BA can go from Gherkin to an approved, checkpointed sandbox increment without engineer help | AGAP-J1..J4 green via real login | 0 |
| PoT-1 | PoT | Temporal TS SDK 1.27 + Updates can host the Red Bank step DSL with verified-approval validation | Replay test of recorded histories passes; Update refused for unverified evidence | 0 |
| PoT-2 | PoT | Saga compensation restores a sandbox product to the previous checkpoint (flags, git SHA, containers) in ≤ 5 min | J4 timing assertion + state diff = 0 | 0 |
| PoT-3 | PoT | Debezium Outbox Event Router gives at-least-once with idempotent consumers and no lost events across connector restart | Chaos test: kill connector mid-stream, 0 lost, 0 duplicate side effects | 2 |
| PoT-4 | PoT | ServiceNow IRE upsert keeps CI identity stable across re-registration | 3 re-runs → 1 CI | 2 |
| PoT-5 | PoT | Figma variables + frames can be mapped to Gherkin scenarios with ≥ 90% precision on the heldout set | Precision/recall on 30 frames | 3 |
| PoT-6 | PoT | OPA residency + data-class policy blocks every restricted payload to cloud tier | 100% block on red-team set | 3 |
| PoT-8 | PoT | ArchiMate 3.2 OEF import → AGAP graph → export is lossless for core ArchiMate content (XSD-valid, element/relationship/property counts equal) | Round-trip diff = 0 on 3 sample models (Archi, Bizzdesign, LeanIX-generated) | 2 |
| PoT-9 | PoT | T-1 snapshot + CDC delta reconciliation yields a correct drift report on a seeded estate | All 6 seeded drift types detected, 0 false positives on clean CIs, ready by 06:00 | 2 |
| PoT-7 | PoT | LoRA adapter on approved artefacts beats level-7 prompting on the domain eval set without grounding regressions | +5 pts eval, 0 guardrail loss | 4 |

## 4. Risks

| # | Risk | P | I | Mitigation |
|---|---|---|---|---|
| R1 | Temporal determinism errors when workflow code changes | M | H | Replay suite in CI, Worker Versioning, `patched()` |
| R2 | Rollback of DB changes is not always reversible | H | H | Expand/contract only; contract steps separately approved; backups + PITR |
| R3 | Local LLM quality too low on a developer laptop (no GPU) for design steps | H | M | Scripted adapter for deterministic journeys; Ollama small model for smoke; vLLM on GPU host later; cloud tier by policy (MVP-3) |
| R4 | Laptop resource pressure (Docker cap 8 GB) with Temporal + Kafka + PG + Keycloak + Ollama | H | M | Temporal dev server (SQLite) in MVP-0, single-node KRaft with 512 MB heap, Ollama off by default; mac_guard before runs |
| R5 | Approval fatigue → rubber-stamping | M | H | Risk-based routing, exception levels, evidence diff view, approval SLA metrics |
| R6 | Regulatory interpretation errors in skill packs | M | H | Packs owned and signed by compliance; citations mandatory; legal review cadence |
| R7 | Public repo leaks internal data | L | H | gitleaks, secret scanning + push protection, no internal hostnames/Kaneo URLs, CODEOWNERS review |
| R8 | Scope creep (six outputs, four inputs) | H | M | Strict MVP ladder, MoSCoW, journey-only metric |
| R9 | Vendor/API changes (Figma, ServiceNow) | M | M | Ports/adapters, contract tests with fakes |
| R10 | Kafka/Debezium operational complexity for clients | M | M | Polling outbox relay fallback; managed Kafka allowed |

## 5. Assumptions and dependencies

Assumptions: A1 public GitHub repo with GitHub-hosted ubuntu-latest CI (free for public repos); A2 synthetic data only until MVP-2; A3 Keycloak stands in for corporate IdP; A4 one AGAP chief (Gemini in Antigravity) with architect/coder/reviewer sub-agents; A5 no paid APIs (Figma free tier personal token for PoT-5 only with Ali's consent; ServiceNow PDI developer instance is free).
Dependencies: D1 Red Bank shared-core/security-lib code (Apache-2.0 compatible licensing to confirm – same owner); D2 Kaneo AGAP project + agap-agent account; D3 Docker on the developer laptop within the 8 GB cap; D4 PLT family for shared CI templates; D5 GPU host for vLLM (MVP-4, optional).

## 6. SLAs / SLOs per environment

Platform control plane = gateway, console/portal, Temporal workers, approval API. Measurement window 28 days rolling; SLIs from OTel metrics (Prometheus) and synthetic probes (Playwright journey every 5 min in Staging/Prod).

| SLI | Sandbox | Integration | Staging | Production |
|---|---|---|---|---|
| Availability (control plane) | best effort | 99.0% (business hours) | 99.5% | **99.9%** (≤ 43 min/month) |
| Intent API latency p95 (accept, excl. LLM) | – | < 800 ms | < 500 ms | **< 300 ms** |
| Approval Update round-trip p95 | – | < 2 s | < 1.5 s | **< 1 s** |
| Workflow step dispatch overhead p95 | – | < 500 ms | < 300 ms | **< 200 ms** |
| Model call p95 (local SLM / LLM) | – | < 4 s / 20 s | < 3 s / 15 s | **< 2 s / 10 s** (GPU) |
| Rollback execution after approval | < 10 min | < 10 min | < 15 min | **< 15 min** |
| Event end-to-end lag p99 (outbox → consumer) | – | < 30 s | < 10 s | **< 5 s** |
| Audit completeness (approvals with verified evidence) | 100% | 100% | 100% | **100%** |
| RPO / RTO | n/a | 24 h / 8 h | 1 h / 4 h | **15 min / 1 h** |
| Approval SLA (human, business hours) | – | 8 h | 4 h | 2 h (P1 1 h), escalation via timer |
| **T-1 data freshness** (CMDB + BPM + EA snapshot for D-1 reconciled) | – | by 09:00 | by 07:00 | **by 06:00 tenant local time on ≥ 99% of days/month**; staleness alert if snapshot age > 26 h or not landed by 06:30; drift report by 07:00 |
| CDC delta lag p95 (where source supports events) | – | < 60 min | < 30 min | **< 15 min** |
| Ingestion data-quality pass rate (critical checks) | – | 95% | 98% | **99.5%** (failed batch quarantined, previous snapshot stays current) |

Error-budget policy: when Production burns > 50% of the monthly budget in 7 days, non-emergency promotions require an extra SRE approval; at 100%, freeze except fixes and rollbacks.

## 7. DORA targets and measurement

Targets for services governed by AGAP (and for AGAP itself):

| Metric | Integration | Staging | Production (MVP-2) | Production (GA) |
|---|---|---|---|---|
| Deployment frequency | on demand (multiple/day) | daily | weekly | **on demand, ≥ daily** |
| Lead time for changes (commit → running in env; HITL wait reported separately) | < 1 h | < 1 day | < 1 week | **< 1 day** |
| Change failure rate | < 30% | < 20% | < 15% | **< 10%** |
| Failed deployment recovery time (MTTR) | < 1 h | < 1 h | < 4 h | **< 1 h** (< 15 min via checkpoint rollback) |
| Rework rate (DORA 2024+) | tracked | tracked | < 15% | < 10% |
| Reliability (SLO attainment, the fifth DORA metric) | tracked | ≥ 99% of SLOs met | ≥ 99% | **≥ 99.5% of SLO windows met** |

**How measured.** Events: Git (PR merged, commit SHA, via webhook or polling), Temporal (`agap.release.promoted`, `agap.increment.rolledback`), incidents (ITSM or `agap.incident.*`), CMDB change records. The DORA service (adapted from Red Bank Agent 5) joins them by checkpoint id/SHA: deployment = successful `Promote_Environment`; failure = rollback, hotfix increment or incident linked within 7 days; recovery = incident open → resolving promotion/rollback. Exposed as OTel metrics → Grafana; weekly report. HITL wait time is a separate SLI so governance cost is visible and not hidden in lead time.

## 8. NFRs and compliance mapping

| NFR | Requirement |
|---|---|
| Security | OIDC + DPoP at ingress; mTLS internal; RBAC + 4-eyes; secrets in vault only; SBOM + Cosign signatures; OWASP ASVS L2; OWASP LLM Top 10 controls (prompt injection guard, output validation, excessive agency limits) |
| Privacy | PII sanitiser before inference; data classification on every artefact; residency enforcement; retention policies; DPIA template |
| Auditability | Hash-chained audit topic, WORM archive 7 years (configurable), evidence pack per promotion |
| Scalability | MVP-5: 500 concurrent workflows, 50 approvals/min, 10k events/s backbone |
| Portability | Kubernetes/OpenShift, cloud-agnostic; local-only mode supported |
| Maintainability | Coverage ≥ 85%, ADRs, Twelve-Factor, latest stable pinned, Dependabot |
| Accessibility | Console/portal WCAG 2.2 AA (axe checks in journeys) |
| Cost | Token cost per feature reported; cache hit ≥ 40% target by MVP-3 |

Compliance mapping (to be validated by the client's compliance function; AGAP provides controls and evidence, not legal advice):

| Instrument | Relevant articles/controls | AGAP mechanism |
|---|---|---|
| EU DORA – Regulation (EU) 2022/2554 | Art. 5–16 ICT risk management (incl. Art. 9 protection, Art. 12 backup/recovery), Art. 17–23 incident management/reporting, Art. 24–27 resilience testing, Art. 28–30 ICT third-party risk (register of information) | Checkpoint rollback + DR drills, incident linkage, resilience test reports, cloud LLM vendors in third-party register, evidence packs |
| EU AI Act – Regulation (EU) 2024/1689 | Art. 9 risk management, Art. 12 record-keeping, Art. 13 transparency, Art. 14 human oversight (where a use case is high-risk) | HITL model, logs of every model call, model cards (level ≥ 8) |
| ISO/IEC 27001:2022 Annex A | A.5.23 cloud services, A.8.25 secure development life cycle, A.8.28 secure coding, A.8.29 security testing, A.8.32 change management, A.8.9 configuration management | Promotion gates, CMDB sync, signed artefacts, change records |
| GDPR | Art. 5 principles, Art. 25 data protection by design/default, Art. 30 records, Art. 32 security, Art. 35 DPIA, Ch. V transfers | PII sanitiser, residency policy, records of processing in graph |
| UAE PDPL – Federal Decree-Law No. 45 of 2021 | Processing principles, security of data, cross-border transfer conditions | Residency policy (`ae`), local-only model mode |
| CBUAE regulations (e.g. Outsourcing, Consumer Protection, Information Security expectations) | Outsourcing/cloud approvals, data residency, operational resilience | Third-party register, residency, HITL for material changes |
| PCI DSS v4.0.1 | Req. 3 (protect stored account data), 6 (secure systems and software), 10 (logging) | Red Bank domain policy (PAN tokenised, SAD never stored), audit |
| KVKK (Türkiye, Law No. 6698) and BDDK IS regulations (optional pack) | Data processing, localisation for banks | Residency `tr` profile |

## 9. Ratchet metric, guardrails, heldout (engineering-lead-ratchet)

- **GOAL (Draft MVP):** a signed-in BA and approver can add a feature to a sandbox product and roll it back to the previous checkpoint after approval, end to end through the console.
- **METRIC:** number of Draft-MVP journey scenarios green through the real Keycloak login and console UI (Playwright + Cucumber), target 5/5 journeys (AGAP-J1..J5, 12 scenarios). Direction: higher.
- **GUARDRAILS (100%):** unit + contract tests, CI required checks, gitleaks, coverage ≥ 85%, Twelve-Factor (no hardcoded host/port/secret), Temporal replay tests, axe (serious = 0) on console pages.
- **HELDOUT (never shown to the coder while iterating):** see `agap/features/heldout-ideas.md` (8 items).
- **ROUNDS:** cap 20, stop after 8 straight discards; budget 34 pts ≈ 1,530 steps (cap 2,000).
- **Lock step (proposed, not done yet):** after Ali's chief reviews the features, the Lead freezes `tests/journeys/features/*.feature`, `chmod 444`, writes `shasum -a 256` lines to `.eval.sha256`; BDAT writes step defs red on baseline; then steps and fixtures are hashed too.
