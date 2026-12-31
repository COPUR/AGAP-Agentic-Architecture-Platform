# AGAP deck outline: "From an idea to a product that runs itself, safely"

Version 2 (6 Dec 2026, after the owner's 19:45 product-lifecycle requirements). Rendered later as an HTML deck from this file.

**Audience, in order:** executives (CIO, COO, CRO), product owners, then architects and engineering leads (appendix). **Story:** one product owner, *Leyla*, takes a new payments product from a questionnaire to a dashboard to a monitored rollout and into maintenance. Every slide answers "what does the user see, what does AGAP do for her, why it is safe". **Language:** plain words, no acronyms on main slides without a one-line explanation; technical terms live in the appendix.

**Visual system:** light background, one accent colour per journey stage (Ask = violet, Discover = indigo, Build = blue, Roll out = teal, Run = green, Maintain = amber, Govern = red). A thin journey bar across the top of every main slide shows where we are. Screens are mock-ups of the AGAP dashboard. Every number is labelled **target** or **measured** (Red Bank "claims require evidence" rule, AGAP-RB-078).

Each slide: **Key message** (the headline) · **Content** · **Visual** · **Speaker notes** · **Source** in the repo.

---

## 1. AGAP: from an idea to a product that runs itself, safely

- Key message: AGAP builds a product from scratch, rolls it out step by step to production, and keeps it healthy and compliant, with people in charge of every important decision.
- Content: subtitle "Ask → Discover → Design → Build → Test → Staging → Pilot → Production → Maintain"; "Draft MVP, December 2026".
- Visual: the journey bar as a hero ribbon with Leyla's avatar at the start.
- Notes: One sentence of positioning: an agentic, whole-product platform; built on the Red Bank agentive framework plus a proven agent delivery model (chief orchestrators, squads, traceable backlog, gates).
- Source: `README.md`, `docs/architecture/AGAP-vision-and-architecture.md` §0, §18.

## 2. Why this matters now

- Key message: Companies want AI to deliver software faster, but in regulated industries every change must be explainable, approved, reversible and measured.
- Content: three pains in plain words: projects re-build what already exists; AI pilots never reach production; EU DORA (in force since 17 Jan 2025) makes ICT risk, incidents, testing and suppliers auditable.
- Visual: three icon cards.
- Notes: Keep figures out unless sourced.
- Source: vision §1.

## 3. Meet Leyla and her product

- Key message: Leyla owns a new "instant transfers" product; she is not an engineer and should not need to be one.
- Content: her goal (launch in Q1), her constraints (budget, EU DORA, legacy core banking), what she wants (see progress, decide, not chase people).
- Visual: persona card + the product idea on a sticky note.
- Notes: The rest of the deck follows her week by week.
- Source: journeys AGAP-J15, J21.

## 4. Step 1 – AGAP starts with questions, not code (PRE-SEAT)

- Key message: A short, friendly questionnaire captures what the product is, whether data is new or migrated, and what it depends on.
- Content: example questions; "why we ask" under each; save and resume; result = a Product Charter Leyla approves.
- Visual: mock-up of the PRE-SEAT screen with a progress bar "4 of 4 answered".
- Notes: Questions come from a reviewed question library, so they are the same every time (reproducible, auditable).
- Source: vision §18.2, ADR-AGAP-008, journey AGAP-J15-S1.

## 5. Smart follow-up questions about load and service levels

- Key message: When Leyla names a dependency, AGAP asks only the questions that matter for it, such as expected peak rate, response time and cut-over window.
- Content: "You use the core-banking customer API → how many calls per second at peak? how fast must it answer?"; impact analysis shows who else is affected.
- Visual: small dependency map with a question bubble on one node.
- Notes: Answers turn into targets (throughput, SLOs, recovery times) shown back in plain language.
- Source: vision §18.2, journey AGAP-J15-S2.

## 6. Step 2 – Designing the whole product (BDAT)

- Key message: A second questionnaire covers Business, Data, Application and Technology, so the design starts complete.
- Content: four quadrants with one example each; "I don't know yet" becomes a backlog item instead of a blocker.
- Visual: four-quadrant BDAT card with a highlighted open item.
- Notes: An architect reviews before design starts.
- Source: vision §18.1, journey AGAP-J15-S3.

## 7. Step 3 – Leyla describes her product in her own words

- Key message: Vision, use cases, internal customers, the services the product offers and uses, how API keys are managed, and which third parties are involved.
- Content: AGAP suggests the endpoints (e.g. "POST /transfers"); picks the safest key strategy by default; every third party goes into the supplier register EU DORA requires.
- Visual: product definition screen with a "suggested for you" card.
- Notes: Suggestions come from the use cases and from what already exists in the company.
- Source: vision §18.3, journey AGAP-J21.

## 8. Step 4 – Before building anything, AGAP looks for what already exists

- Key message: AGAP scans the company's code repositories, service catalogue (CMDB), process models and API catalogues, and recommends reuse with the money saved.
- Content: reuse card "customer-profile service already does this: fit 92%, owner known, estimated saving X"; Leyla accepts or says why not.
- Visual: reuse report mock-up with a savings badge (target values).
- Notes: Read-only access; only metadata kept. Connectors are installable: any brand or a custom in-house component can be added after it passes checks; a failing connector is isolated so the rest of AGAP stays up.
- Source: vision §18.4, §19, ADR-AGAP-010, ADR-AGAP-015, journeys AGAP-J16, J24, J25.

## 9. One dashboard for everything Leyla needs

- Key message: Inputs, live progress and all delivery settings sit in one place.
- Content: three tabs: Inputs (the four input sets), Monitor (the AI-driven delivery), Settings (environments, rollout, metrics, events, features, releases and costs).
- Visual: full dashboard mock-up with the three tabs.
- Notes: Everything on the dashboard is also an API, so the same actions work from Slack, Teams or automation.
- Source: vision §18.5, ADR-AGAP-014, journey AGAP-J17.

## 10. Watching AI agents build the product

- Key message: Leyla sees which agents are working, what they built, which tests pass, what is waiting for her, and what it costs so far.
- Content: one chief orchestrator per product; specialist squads; each feature is built test-first and saved as a checkpoint.
- Visual: SDLC monitor mock-up: stage, agents, checkpoints timeline, "2 approvals waiting", cost meter.
- Notes: This is the Engineering Lead operating model built into the product.
- Source: vision §18.5, §18.10, journey AGAP-J17-S2.

## 11. Leyla decides: approvals and features in or out

- Key message: Nothing important happens without a named person approving it, and any feature can be added or removed safely.
- Content: approval queue with evidence; removing a feature is an approved, undoable change; release dates and budgets with a warning when a release would go over budget.
- Visual: approval card + release calendar with budget bar.
- Notes: Higher environments need two approvers; the approver can never be the author.
- Source: ADR-AGAP-003, journey AGAP-J4, AGAP-J17-S3.

## 12. Rolling out step by step: Test, Staging, Pilot, Production

- Key message: Each release climbs four steps; real users see it first in a small pilot, then everyone.
- Content: Test (automatic checks) → Staging (production-like) → Pilot Prod (e.g. 5% of traffic in one region) → common Prod (all customers, in steps); Leyla chooses where each one runs and how it rolls out.
- Visual: staircase graphic with gates and approver icons.
- Notes: A problem in the pilot stops the rollout before most customers are touched.
- Source: vision §8, §18.6, ADR-AGAP-013, journey AGAP-J18.

## 13. When something goes wrong, AGAP undoes it and keeps the good work

- Key message: Every product has a list of known exceptions; if one happens, AGAP returns to the last good checkpoint and saves the useful parts.
- Content: example "a test failed after a change → back to the last green version in minutes, the change kept as a draft"; automatic in test environments, human-approved in production.
- Visual: timeline with a red dot and a curved arrow back to the green checkpoint.
- Notes: Exceptions also count in the delivery metrics, so failure is visible, not hidden.
- Source: vision §18.7, ADR-AGAP-012, journey AGAP-J19.

## 14. Growing the product: more orchestrators that share one memory

- Key message: Big products can add orchestrators for sub-products; they learn from the chief's memory, and new knowledge is approved before it is shared.
- Content: tree: chief → "notifications" sub-orchestrator; each can use internal or cloud AI models; sensitive data always stays on internal models.
- Visual: org-chart style tree with a shared memory "library" icon.
- Source: vision §18.8, ADR-AGAP-009, journey AGAP-J20.

## 15. Maintaining the product and staying compliant, with numbers

- Key message: After launch AGAP keeps the product healthy and proves EU DORA compliance with measured, controlled processes (CMMI Level 4).
- Content: the delivery metrics (how often we release, how fast, how often a change fails, how fast we recover, reliability) on control charts; an unusual point opens a corrective action automatically.
- Visual: one control chart with upper/lower limits and a flagged point.
- Notes: CMMI Level 4 = "quantitatively managed": decisions based on statistics, not opinions. EU DORA does not prescribe CMMI; AGAP uses it as the maturity yardstick and plans for a formal external Level 4 appraisal (evidence collected along the way, readiness in the last milestone).
- Source: vision §18.9, ADR-AGAP-011, journey AGAP-J22.

## 16. Why it is safe to trust

- Key message: People decide, every change is reversible, every claim has evidence, and sensitive data stays inside.
- Content: four promises: human approval on every important step; undo for every feature; full audit trail; local AI models by default.
- Visual: four shields.
- Source: vision §14, ADR-AGAP-003, ADR-AGAP-004.

## 17. The plan: what arrives when

- Key message: Value in small steps; each step keeps everything earlier working.
- Content: MVP-0 Draft: questionnaire v0, build a feature, undo it after approval (~1 week) · MVP-1 Guided onboarding & Test · MVP-2a Discover, reuse and installable adapters · MVP-2b Staging, Pilot & Production · MVP-3 Dashboard settings, CoE & control charts · MVP-4 Maintain at scale · MVP-5 Enterprise GA and appraisal readiness.
- Visual: horizontal ladder with Leyla's journey stages coloured under each rung.
- Notes: Each rung is "done" only when its user journeys pass end to end.
- Source: `docs/mvp/AGAP-MVP-analysis.md` §1.

## 18. What we ask from you

- Key message: A pilot product, a product owner, and read-only access to the repositories and catalogues we should reuse from.
- Content: three asks + the next milestone date (Draft MVP demo).
- Visual: three numbered cards and a calendar marker.

---

## Appendix (technical depth for architects and engineering leads)

### A1. Architecture at a glance

- C4 container view: console + API gateway, Temporal workers, agent workers, Kafka with CloudEvents, PostgreSQL + pgvector, Keycloak, OPA, Backstage, model gateway (local vLLM/Ollama, optional cloud).
- Source: vision §3, §4.

### A2. Orchestrate inside, choreograph between

- Temporal workflows per governed change (checkpoints, saga compensation, approvals as Updates, Worker Versioning + replay tests); Kafka + transactional outbox + Debezium between bounded contexts.
- Source: vision §5, ADR-AGAP-001, ADR-AGAP-002.

### A3. TOGAF ADM mapped to agents, artefacts, gates and workflows

- ADM phases Preliminary–H and Requirements Management → agents, artefacts, HITL gates, Temporal workflows; closed loop through Phase H.
- Source: vision §0.2, journey AGAP-J14.

### A4. EA, BPM and CMDB interoperability

- ArchiMate 3.2 Open Exchange + BPMN 2.0 canonical; installable adapters (any vendor or custom) on the Adapter Fabric, behind the Adapter Boundary; BPM/CMDB T-1 ingestion (daily snapshot + CDC, reconciliation, data quality, lineage, drift report).
- Source: vision §16–§17, ADR-AGAP-006, ADR-AGAP-007, journeys AGAP-J11..J13.

### A5. Questionnaire engine and discovery connectors

- Declarative question graph + dependency-driven follow-ups; read-only discovery ports (code hosts, API registry, CMDB, BPM, EA) on the installable Adapter Fabric, with conformance tests, and the reuse score formula.
- Source: ADR-AGAP-008, ADR-AGAP-010.

### A6. SLAs, DORA targets and CMMI L4 method

- Prod control plane 99.9%; rollback < 15 min; RPO 15 min / RTO 1 h; T-1 data by 06:00; DORA GA targets (on demand, lead time < 1 day, CFR < 10%, recovery < 1 h, reliability ≥ 99.5% of SLO windows); XmR limits = mean ± 2.66 × average moving range, Western Electric rules; formal external CMMI L4 appraisal readiness and mock appraisal in MVP-5.
- Source: MVP analysis §6, §7, §7.1, ADR-AGAP-011.

### A7. Configuration dials and security

- Model provider (local/cloud/hybrid), fine-tune level 1–10, exception-handling level 1–10 with hard floors, stack profiles; Keycloak OIDC, OPA policies, vault-only secrets, gitleaks, SBOM, SLSA.
- Source: vision §12, §14.

### A8. Red Bank parity and delivery model

- 79 Red Bank capabilities → AGAP requirements: 0 dropped, 6 deferred with reason, 10 superseded; new lifecycle requirements AGAP-NR-001..016; ratchet gates, cumulative regression, public CI.
- Source: `docs/architecture/redbank-parity-matrix.md`, MVP analysis §9–§10.
