# AGAP deck outline (18 slides, to be rendered later as an HTML deck)

Audience: CIO/CTO, chief architect, ARB/CAB, risk & compliance, engineering leads. Tone: executive first, one technical proof per slide. Visual system: dark navy background, one accent colour per lifecycle stage (TOGAF = violet, Build = blue, Deploy = teal, Run = green, Maintain = amber, Govern = red). Every number on a slide must be a target or a measured value, labelled as such (Red Bank "claims require evidence" rule, AGAP-RB-078).

Each slide: **Title** · Key message (one sentence, the headline on the slide) · Content blocks · Visual · Speaker notes · Source in repo.

---

## 1. Title

- **AGAP – Enterprise Grade Agentic Architecture Platform**
- Key message: From TOGAF to DORA: an AI-driven, product-driven lifecycle with governed autonomy.
- Content: subtitle "Architecture decision → backlog → build → HITL deploy → run → maintain → Phase H"; date; "Draft MVP".
- Visual: the closed-loop ring (6 coloured arcs) as a hero graphic.
- Notes: Positioning in one breath; mention it builds on the COPUR Red Bank framework.
- Source: `docs/AGAP-vision-and-architecture.md` §0.

## 2. The problem

- Key message: Regulated enterprises cannot let non-deterministic AI change production without evidence, traceability, a human decision and a clean undo.
- Content: 4 pain cards – architecture drifts from reality (EA vs CMDB vs runtime); AI pilots stop at PoC; change approvals are slow and evidence is manual; EU DORA (2022/2554) makes ICT risk, incidents, testing and third parties auditable obligations.
- Visual: 4 icon cards with one statistic slot each (fill only with sourced figures).
- Notes: Tie to EU DORA applicability since 17 Jan 2025 and UAE CBUAE/PDPL expectations.

## 3. North star

- Key message: AGAP is a TOGAF-to-DORA lifecycle platform with autonomy across implementation, roll-out and maintenance.
- Content: the closed-loop mermaid diagram from vision §0.1 (render as SVG), 3 promises: governed autonomy, every change reversible, every step traceable.
- Visual: lifecycle flowchart with HITL gate icons on each environment edge.
- Source: vision §0.1.

## 4. TOGAF ADM mapped to agents and workflows

- Key message: Every ADM phase has an agent, an artefact, a human gate and a durable workflow.
- Content: ADM wheel (Preliminary, A–H, Requirements Management centre) with per-phase callouts: agent, artefact, HITL gate, Temporal workflow (table in vision §0.2).
- Visual: TOGAF ADM wheel with AGAP overlays; Phase H arrow back from Run/Maintain.
- Notes: Emphasise Requirements Management = traceability graph.

## 5. Inputs → outputs

- Key message: Four input sets in, six governed outputs out.
- Content: left column Sets 1–4 (Gherkin + domain + Figma; API/DB/IaC insights; SLA/DORA; regulatory skill packs); right column Outputs 1–6 (sandbox PoC, PoC/PoT, Int/Stg/Prod with HITL, CoE telemetry + EA traceability + CDC + CMDB, developer portal registrar, reporting).
- Visual: funnel/pipeline diagram with the AGAP core in the middle.
- Source: vision §6–7.

## 6. Architecture (C4 container)

- Key message: Temporal orchestrates inside a change; Kafka choreographs between contexts; humans approve through one Update.
- Content: container diagram (vision §4): gateway, console/portal, Temporal workers, agent workers, cognitive core, model gateway, OPA, Kafka + Apicurio, Debezium, PostgreSQL + pgvector, OTel, Keycloak, EA/BPM/CMDB connectors.
- Visual: C4 container diagram, Draft-MVP containers highlighted.
- Notes: Versions table available in backup slide 18.

## 7. Feature add/remove with checkpoints and HITL rollback

- Key message: Every feature is an increment with a checkpoint; rollback is a workflow that runs only after approval.
- Content: checkpoint chain C1 → C2 → C3; saga stack; rollback steps in reverse (flag off → traffic back → GitOps revert → DB expand/contract → IaC revert → CMDB/portal update → evidence); SLA "rollback < 15 min after approval" (target).
- Visual: sequence diagram from vision §5.4 + timeline graphic.
- Source: vision §5, ADR-AGAP-001.

## 8. Human-in-the-loop model

- Key message: Risk- and environment-based approvals with quorum, TTL and verified evidence, across console, Slack and Teams.
- Content: environment gate table (Sandbox by level, Integration 1, Staging 2, Production 2 + change record); hard floors; expiry = reject.
- Visual: gate ladder with approver avatars.
- Source: ADR-AGAP-003.

## 9. Configuration: provider, fine-tune level, stack, exception level

- Key message: Autonomy is a dial per domain, not a leap of faith.
- Content: two dials – fine-tune level 1–10 and exception-handling level 1–10 with band descriptions; provider modes local/cloud/hybrid; stack profiles.
- Visual: two radial dials + band legend; small YAML snippet.
- Source: vision §12, ADR-AGAP-004.

## 10. Maintenance autonomy

- Key message: Self-healing, dependency updates and drift remediation run continuously, inside the bounds the exception level sets.
- Content: Maintenance_Loop triggers (SLO burn, CVE, Dependabot, IaC drift, CMDB/EA drift); band behaviour 1–10; every action is a checkpointed increment.
- Visual: loop diagram Run → Detect → Propose → (Approve) → Apply → Verify → Phase H.
- Source: vision §0.4.

## 11. EA tool interoperability

- Key message: AGAP speaks ArchiMate 3.2 and BPMN 2.0 and plugs into the client's EA tool, bidirectionally.
- Content: connector SPI; tool rollout (MVP-2 OEF/BPMN, LeanIX, Bizzdesign; MVP-3 Ardoq, Alfabet, ARIS; MVP-4 HOPEX, iServer365, ADOIT, ABACUS; MVP-5 Capsifi, QualiWare, Planview); conflict policy (ownership, three-way merge, HITL review, retire not delete).
- Visual: hub-and-spoke with tool logos placeholders (text labels if logos not licensed).
- Source: vision §16, ADR-AGAP-006.

## 12. BPM + CMDB with T-1 freshness

- Key message: Yesterday's estate, reconciled with EA and live telemetry by 06:00, with lineage.
- Content: snapshot 02:00 → DQ → reconcile → drift report 07:00; CDC delta < 15 min; drift types; BPMN → choreography proposal.
- Visual: daily timeline 00:00–08:00 with milestones; drift report mock.
- Source: vision §17, ADR-AGAP-007.

## 13. Telemetry, traceability, developer portal, reporting

- Key message: One graph from requirement to production CI, visible in Grafana, Backstage and reports.
- Content: OTel (GenAI conventions, cost), traceability chain, Backstage registrar entities, report catalogue.
- Visual: traceability chain graphic + dashboard thumbnail placeholders.
- Source: vision §9–11.

## 14. SLAs, SLOs and DORA targets

- Key message: Targets are explicit per environment and measured automatically.
- Content: production SLOs (99.9% control plane, approval round-trip p95 < 1 s, rollback < 15 min, RPO 15 min/RTO 1 h, T-1 by 06:00); DORA four keys + reliability (GA: on-demand deploys, lead time < 1 day, CFR < 10%, recovery < 1 h, ≥ 99.5% SLO windows met). All labelled "target".
- Visual: two tables, traffic-light columns.
- Source: MVP analysis §6–7.

## 15. Compliance by design

- Key message: Controls and evidence for EU DORA, EU AI Act, ISO 27001, GDPR, UAE PDPL, CBUAE, PCI DSS – AGAP provides mechanisms, compliance decides.
- Content: mapping table condensed (instrument → articles → AGAP mechanism); regulatory skill packs.
- Visual: matrix heat map.
- Source: MVP analysis §8.

## 16. MVP ladder

- Key message: Six rungs from a sandboxed PoC to an enterprise GA, each closing more of the loop.
- Content: MVP-0 Sandboxed PoC → MVP-1 Governed Integration → MVP-2 Staging/Prod + ADM loop + EA/CMDB → MVP-3 Design-to-code & CoE → MVP-4 Autonomy & resilience → MVP-5 GA; journeys per rung; PoC vs PoT markers.
- Visual: staircase with journey counts and effort.
- Source: MVP analysis §1–3.

## 17. Built on Red Bank – full parity

- Key message: Every Red Bank capability is carried into AGAP; 79 of 79 traced, 0 dropped.
- Content: reuse highlights (Deterministic Sandwich, grounding, cost ledger, DPoP/prompt guard, Slack HITL, kill switch); superseded implementations (file runtime → Temporal, Kafka REST → native + outbox, shared token → mTLS); deferred items with reasons.
- Visual: two-column "kept / strengthened" with counts.
- Source: `docs/redbank-parity-matrix.md`, `analysis/redbank-deep-dive.md`.

## 18. Next steps and the ask

- Key message: Approve the Draft MVP scope; first PR is the architecture pack; MVP-0 journeys are next.
- Content: decisions needed (none blocking for MVP-0); risks top 3 (rollback of DB changes, local model quality, laptop resources); timeline; backup: technology versions table (Temporal 1.32.2 / TS SDK 1.27.0, Kafka 4.x, Debezium 3.7.1, Backstage 1.57.4, OTel Collector 0.166.0, OPA 1.23.0, Keycloak 26.8.2, OpenTofu 1.13.11, vLLM 0.34.0, Ollama 0.40.21, Spring Boot 4.2.0, Java 25 LTS).
- Visual: 3-column next steps; appendix table.
