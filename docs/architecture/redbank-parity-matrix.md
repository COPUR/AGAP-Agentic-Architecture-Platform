# Red Bank → AGAP feature-parity traceability matrix

Owner (6 Dec 2026, 18:24): AGAP must include **all** requirements of `COPUR/redbank-agentive-framework` (@`884d1268`, v2.4.0). Every Red Bank capability, module, workflow, integration, delivery asset and test area below maps to an AGAP requirement id (`AGAP-RB-nnn`) and the MVP where it lands. **Nothing is dropped.** Where Red Bank's *implementation* is replaced (file-backed runtime, Kafka REST bus, shared service token), the *requirement* is kept and met by the replacement; that is marked **Superseded→**. Deferred items are listed in §9 with a reason.
Source of truth for Red Bank status: `docs/IMPLEMENTATION_STATUS.md` (✅ implemented, 🟡 limited, 🔲 target only). Parity rule for AGAP: a row is closed only when an AGAP test (unit, contract, replay or journey) covers it; the test id is added in the `Test` column by the chief.

Legend for Mode: **Port** = carry code over with tests; **Adapt** = keep requirement, reshape design; **Superseded→X** = requirement met by AGAP component X; **New test** = Red Bank had no user-level test, AGAP adds one.

## 1. Cognitive core (`packages/shared-core/src/cognitive`, `schema`, `knowledge`)

| # | Red Bank capability (path) | RB status | AGAP req | Mode | MVP |
|---|---|---|---|---|---|
| 1 | Deterministic Sandwich `askJson()` + JSON-Schema of Zod contract (`cognitive_client.ts`, `schema/json_schema.ts`) | ✅ | AGAP-RB-001 | Port | 0 |
| 2 | Self-healing loop, bounded retries, transport backoff (`cognitive_client.ts`, `prompting.ts`) | ✅ | AGAP-RB-002 | Port | 0 |
| 3 | Compute-aware routing guard/SLM/LLM/vision/cloud tiers (`ports/llm.ts`, `adapters/llm/openai_compatible.ts`) | ✅ | AGAP-RB-003 | Port + automatic tier selection (RB gap) | 0 (auto-select MVP-3) |
| 4 | Local-first cascade with optional cloud escalation, PII-redacted, images refused (`tiered_provider.ts`, RB ADR 0013) | ✅ | AGAP-RB-004 | Adapt (OPA residency/data-class policy) | 0 local / 3 cloud |
| 5 | vLLM/SGLang client, engine profiles, priorities, circuit breaker, `cached_tokens` (RB ADR 0012) | ✅ | AGAP-RB-005 | Port + Ollama adapter + streaming (RB gap) | 0 / streaming 3 |
| 6 | Multimodal intents (attachments, MIME allow-list, vision tier for diagrams) (`agent-gateway/server.ts`, `agent2/agent.ts`) | ✅ | AGAP-RB-006 | Port; extend to Figma frames | 1 (Figma 3) |
| 7 | Hallucination detection: vocabulary, citations, numeric bounds, cross-field (`grounding.ts`) | ✅ | AGAP-RB-007 | Port | 0 |
| 8 | Semantic vocabulary grounding near-miss correction (`grounding.ts`, `prompt_matching.ts`) | ✅ | AGAP-RB-008 | Port | 0 |
| 9 | Ubiquitous language per domain, learning skills, `domain_glossary` (`ubiquitous_language.ts`, `sql_language.ts`, mig 004) | ✅ | AGAP-RB-009 | Port | 0 |
| 10 | Vocabulary vector index, hybrid retrieval RRF, pgvector HNSW (`vocabulary_index.ts`, mig 005) | ✅ | AGAP-RB-010 | Port | 1 |
| 11 | Skills registry + stable timestamp-free prefill for prefix caching (`skills.ts`, `prefill.ts`) | ✅ | AGAP-RB-011 | Port (aligns with ADR-026 cache shaping) | 0 |
| 12 | Regulatory corpus retrieval (PCI-DSS/CBUAE seed) (`ports/regulatory.ts`, `adapters/regulatory/*`, `seed_regulations.sql`, mig 002) | ✅ | AGAP-RB-012 | Adapt → regulatory skill packs (Input Set 4) | 2 (seed in 0) |
| 13 | Semantic cache: exact SHA-256 then cosine in namespaces, TTL, re-validation; exact-only for control decisions (RB ADR 0010) | ✅ | AGAP-RB-013 | Port | 0 |
| 14 | pgvector cache store, kill-switch-aware writes (mig 001, 003) | 🟡 | AGAP-RB-014 | Port + real-PostgreSQL integration test (RB gap) | 1 |
| 15 | Embeddings: `/v1/embeddings` + hashing fallback | 🟡 | AGAP-RB-015 | Port; heldout runs with a real embedding model | 0 / 1 |
| 16 | FinOps `CostLedger` per agent/tier, cache savings, Prometheus counters | ✅ | AGAP-RB-016 | Port → OTel metrics | 0 / 1 |
| 17 | `HitlManager` risk threshold `HITL_HUMAN_REQUIRED_FROM`, evidence types | ✅ | AGAP-RB-017 | Adapt → exception-handling levels + ADR-AGAP-003 | 0 |
| 18 | Domain catalogue: 7 domains, BIAN service domains, PCI scope, forbidden fields (`schema/domains.ts`) | ✅ | AGAP-RB-018 | Port as default banking catalogue; generalise to any domain | 0 |

## 2. HITL, approvals, notifications (`ports/approval.ts`, `adapters/approval/*`, `adapters/notifications/*`)

| # | Red Bank capability | RB | AGAP req | Mode | MVP |
|---|---|---|---|---|---|
| 19 | Approval contract + `evidence.verified`; `requireVerifiedApprovals` | ✅ | AGAP-RB-019 | Port into Update validator | 0 |
| 20 | Approval notifier (ask without waiting) Log/Slack | ✅ | AGAP-RB-020 | Port | 0 log / 1 Slack |
| 21 | Slack signed approvals (HMAC v0, Block Kit, mrkdwn escaping) | ✅ | AGAP-RB-021 | Port + identity mapping | 1 |
| 22 | Safe default in live mode: DPoP callback, timeout, never auto-approve (`registry_gateway.ts`) | ✅ | AGAP-RB-022 | Adapt → Temporal timer escalation, expiry = reject | 0 |
| 23 | Auto-approve mock gateway, pending approvals registry | ✅ | AGAP-RB-023 | Port (sandbox/CI only, forbidden above sandbox by OPA) | 0 |
| 24 | `onDenied: continue` (a "no" that is an answer) | ✅ | AGAP-RB-024 | Port into step DSL | 0 |

## 3. Orchestration (`apps/temporal-orchestrator`)

| # | Red Bank capability | RB | AGAP req | Mode | MVP |
|---|---|---|---|---|---|
| 25 | Durable workflows, persist per transition, optimistic concurrency (`runtime.ts`, `state_store.ts`) | 🟡 | AGAP-RB-025 | Superseded→Temporal server (ADR-AGAP-001) | 0 |
| 26 | Suspend on approval, resume from another process | ✅ | AGAP-RB-026 | Superseded→Temporal Update | 0 |
| 27 | `recover()` of crashed RUNNING workflows + console recover button | ✅ | AGAP-RB-027 | Superseded→Temporal automatic retry/replay; console "reset to step" (Temporal reset) kept as an explicit operator action | 0 |
| 28 | Child workflows + `child-completed` signals | ✅ | AGAP-RB-028 | Superseded→Temporal child workflows | 0 |
| 29 | Retry policy, `ActivityExecutionError` 4xx final | ✅ | AGAP-RB-029 | Port semantics to Temporal RetryPolicy (non-retryable error types) | 0 |
| 30 | Workflow definition versioning field | 🟡 | AGAP-RB-030 | Superseded→Worker Versioning + `patched()` + replay tests | 0 |
| 31 | Orchestrator API (`/v1/workflows`, signals, recover, approvals) | ✅ | AGAP-RB-031 | Adapt: same REST façade at the gateway over the Temporal client | 0 |
| 32 | Workflow `Provision_Sovereign_Ledger` v2 (tech debt → build-vs-buy → CAB → topology → scan → GitOps) | ✅ | AGAP-RB-032 | Port as an AGAP workflow template (banking pack) | 2 |
| 33 | Workflow `Develop_Domain_Microservice` (design → grounding review → scan → approval → generate → publish PR) | ✅ | AGAP-RB-033 | Port; becomes the build stage of `Feature_Increment` | 0 |
| 34 | Workflow `Develop_Estate` (topology → domain assignment with HITL fallback → child per context → summary) | ✅ | AGAP-RB-034 | Port as `Develop_Estate` template using Estate insight (Set 2) | 1 |
| 35 | Activity transport over HTTP (`ActivityExecutor`, `activity_server.ts`) | 🟡 | AGAP-RB-035 | Superseded→Temporal task queues; HTTP activity server kept for MCP/edge agents | 0 |

## 4. Agents (`apps/agent1..5`, `apps/domain-agent`)

| # | Red Bank capability | RB | AGAP req | Mode | MVP |
|---|---|---|---|---|---|
| 36 | Agent 1 Jira PRD webhook (signed) → PII mask → domain inference → RTM row; Jama `POST /rest/v1/items` | ✅ | AGAP-RB-036 | Adapt into Intake (Set 1): Gherkin first, Jira/Jama/ADO connectors | 1 (Jira), 2 (Jama) |
| 37 | Agent 2 topology: diagrams on vision tier, SLM extraction, LLM bounded-context split, DDL per service, Mermaid context map | ✅ | AGAP-RB-037 | Port into Estate insight + design agent | 1 |
| 38 | Agent 3 compliance: deterministic CDE-bypass rule, corpus retrieval, exact-only cached verdict, TRA, hard stop | ✅ | AGAP-RB-038 | Adapt → OPA + skill packs + model verdict | 0 (seed rules) / 2 |
| 39 | Agent 3 kill switch on CRITICAL | 🟡 | AGAP-RB-039 | Port + rehearsal | 2 (trigger) / 4 (rehearsal) |
| 40 | Agent 4 Build-vs-Buy, ARB weights 30/20/25/25, HIGH risk → HITL | ✅ | AGAP-RB-040 | Port (configurable weights) | 2 |
| 41 | Agent 5 DORA/tech debt: CMDB CDC events, TDI, Tech Radar ring, Jira epics | 🟡 | AGAP-RB-041 | Adapt → DORA Four Keys service + T-1 CMDB reconcile + Tech Radar | 1 (Four Keys) / 2 (CMDB, TDI) |
| 42 | Domain developer agents ×7 (learning, analysis, vocabulary match, policy repair, deterministic generator → PR) | ✅ | AGAP-RB-042 | Port; generator becomes stack-profile `ts-node24-fastify`; Java profile added | 0 (1 domain) / 1 (7 domains) / 3 (Java) |
| 43 | Domain policy: PAN tokenised, SAD never stored, exposure/residency (`policy.ts`) | ✅ | AGAP-RB-043 | Port as policy repairs + OPA rules | 0 |
| 44 | Generator outputs: OpenAPI, AsyncAPI, SQL migration, TS skeleton, tests, Dockerfile, CI, Kustomize + Istio STRICT | ✅ | AGAP-RB-044 | Port | 0 (subset) / 1 (all) |

## 5. Security (`packages/security-lib`)

| # | Red Bank capability | RB | AGAP req | Mode | MVP |
|---|---|---|---|---|---|
| 45 | PII sanitiser (Luhn PAN, mod-97 IBAN, Emirates ID, e-mail), deep masking, findings | ✅ | AGAP-RB-045 | Port (+ TCKN for TR profile) | 0 |
| 46 | Prompt firewall: heuristics + Llama Guard tier | ✅ | AGAP-RB-046 | Port | 0 |
| 47 | DPoP RFC 9449 verification, jti replay cache, RFC 7638 thumbprints | ✅ | AGAP-RB-047 | Port (combined with OIDC) | 0 |
| 48 | Kill switch: Istio identity revoke, K8s scale-to-zero, Kafka ACL sever, vector memory freeze, incident report | 🟡/✅ | AGAP-RB-048 | Adapt (native Kafka Admin; + Temporal terminate/pause) | 2 / 4 |
| 49 | Service-to-service auth: shared token | 🟡 | AGAP-RB-049 | Superseded→mTLS/SPIFFE or OAuth2 client credentials | 1 |
| 50 | Structured logging with PII redaction | ✅ | AGAP-RB-050 | Port → OTel logs | 0 |

## 6. Events and data

| # | Red Bank capability | RB | AGAP req | Mode | MVP |
|---|---|---|---|---|---|
| 51 | Event backbone (Kafka REST), in-memory bus, dead-letter topic | 🟡 | AGAP-RB-051 | Superseded→native Kafka + CloudEvents + outbox (ADR-AGAP-002); in-memory bus kept for unit tests | 0 |
| 52 | Topics: cmdb.cdc, agents.audit, compliance.incidents, hitl.decisions, workflows.events, deadletter | ✅ | AGAP-RB-052 | Port as `agap.*` topics | 0 |
| 53 | SQL migrations with checksum drift detection (`adapters/sql/migrations.ts`, `cli/migrate.ts`) | ✅ | AGAP-RB-053 | Port | 0 |
| 54 | Git provider: GitHub + simulated (`adapters/git/*`) | ✅ | AGAP-RB-054 | Port + GitLab adapter | 0 / 3 |

## 7. Ingress, console, portal

| # | Red Bank capability | RB | AGAP req | Mode | MVP |
|---|---|---|---|---|---|
| 55 | Agent gateway: `/v1/intents`, `/v1/workflows/:id`, `/v1/approvals/:id`, `/openapi.json` OpenAPI 3.1, rate limiting | ✅ | AGAP-RB-055 | Port | 0 |
| 56 | Intent → workflow id `wf-<intentId>` idempotent start, 409 NOT_ACCEPTED | ✅ | AGAP-RB-056 | Port (Temporal workflow id reuse policy) | 0 |
| 57 | Console HITL queue derived from suspended workflows (no second store), evidence views | ✅ | AGAP-RB-057 | Adapt (Temporal visibility + Queries) | 0 |
| 58 | Console observation dashboard (scrape `/healthz` + `/metrics`) | 🟡 | AGAP-RB-058 | Superseded→OTel + Grafana CoE dashboards; console keeps a summary card | 1 / 3 |
| 59 | Workflow explorer: timelines, history, outputs, recovery | ✅ | AGAP-RB-059 | Adapt + checkpoint timeline + rollback request | 0 |
| 60 | Console identity via identity-aware proxy (`console-sso`, RB ADR 0014) | ✅ | AGAP-RB-060 | Adapt → OIDC (Keycloak) + optional proxy mode | 0 |
| 61 | Executive storyboard portal (`apps/storyboard-ui`) | ✅ | AGAP-RB-061 | Adapt → HTML deck + Backstage TechDocs landing | 0 (deck) / 1 |
| 62 | HTTP toolkit (JsonRouter, bounded bodies, request ids, JsonHttpClient) | ✅ | AGAP-RB-062 | Port (or Fastify equivalent) | 0 |
| 63 | Zod-validated configuration with cross-field checks (`config.ts`) | ✅ | AGAP-RB-063 | Port → `agap.config.yaml` schema | 0 |
| 64 | Error handling: circuit breaker, process failure handlers | ✅ | AGAP-RB-064 | Port | 0 |
| 65 | Prometheus metrics registry on every service | ✅ | AGAP-RB-065 | Superseded→OTel metrics (Prometheus exporter kept) | 1 |

## 8. Delivery, docs, tests

| # | Red Bank asset | RB | AGAP req | Mode | MVP |
|---|---|---|---|---|---|
| 66 | Mock mode vs live mode across every boundary (RB ADR 0005) | ✅ | AGAP-RB-066 | Port (`AGAP_MODE` = mock or live) | 0 |
| 67 | Monorepo build (tsc -b project references) | ✅ | AGAP-RB-067 | Adapt (pnpm workspaces + tsc -b) | 0 |
| 68 | 314 tests: unit, adapter contracts with fake servers (inference, GitHub, Jama, Jira, K8s, Istio, Kafka REST, SQL), grounding, cascade, HTTP, gateway, orchestrator, workflows, child workflows, domain policy, generator determinism, console, end-to-end fleet (`tools/e2e`) | ✅ | AGAP-RB-068 | Port every test area; each ported module keeps its tests; + Playwright journeys (New test) + Temporal replay tests | 0–2 |
| 69 | CI: build, test, smoke every app, build images | ✅ | AGAP-RB-069 | Port (GitHub-hosted ubuntu-latest) + gitleaks, CodeQL, SBOM, Cosign | 0 |
| 70 | Containers: multi-stage non-root images, Compose fleet (15 services) | ✅ | AGAP-RB-070 | Adapt (Compose sandbox within 8 GB) | 0 |
| 71 | Kubernetes Kustomize base + mock/live overlays, PDBs, spread, Istio mesh, NetworkPolicies | 🟡 | AGAP-RB-071 | Port + Helm option | 2 |
| 72 | ArgoCD project + applications (mock/live) | ✅ | AGAP-RB-072 | Port (GitOps for promotions) | 2 |
| 73 | External Secrets (AWS Secrets Manager) | ✅ | AGAP-RB-073 | Adapt (ESO with Vault/AWS/Azure backends) | 2 |
| 74 | Data residency infrastructure (UAE VPC, air-gapped GPU subnet) | 🔲 | AGAP-RB-074 | New: OpenTofu modules + residency policy | 4 |
| 75 | Observability traces (OpenTelemetry) | 🔲 gap | AGAP-RB-075 | New (OTel everywhere) | 1 |
| 76 | Docs: HLD, LLD, CONFIGURATION, GLOSSARY, architecture codex, C4 + sequence diagrams as code (RB ADR 0007), 14 ADRs | ✅ | AGAP-RB-076 | Adapt (AGAP docs, Mermaid C4, ADR-AGAP-*) | 0 |
| 77 | Presales PoC / RFP docs, ARB and CAB presentations | ✅ | AGAP-RB-077 | Adapt (deck outline → HTML deck; CAB pack report) | 0 / 1 |
| 78 | "Claims that require evidence" discipline | ✅ | AGAP-RB-078 | Port as a reporting rule: no unmeasured claims in decks/reports | 0 |
| 79 | Red Bank ADRs 0001–0014 (sandwich, residency, routing+cache, durable HITL, ports/adapters, zero-trust ingress, diagrams-as-code, interim transport, domain agents, exact-only cache, DB+git, engines+prefix cache, vector index+cascade, console identity) | ✅ | AGAP-RB-079 | Inherited as AGAP decisions unless superseded: 0004 → ADR-AGAP-001, 0008 → ADR-AGAP-002/ADR-AGAP-005 | 0 |

## 9. Deferred (not dropped) with reason

| Req | Item | Lands | Reason |
|---|---|---|---|
| AGAP-RB-039/048 | Kill switch live rehearsal against a real mesh | MVP-4 | Needs a Kubernetes + Istio cluster; sandbox has none (laptop Docker cap) |
| AGAP-RB-032 | `Provision_Sovereign_Ledger` template | MVP-2 | Depends on CAB quorum and GitOps promotion (MVP-2) |
| AGAP-RB-040 | Build-vs-Buy agent | MVP-2 | Its HITL gate needs the Staging/CAB approval model |
| AGAP-RB-036 (Jama) | Jama RTM connector | MVP-2 | Traceability graph lands in MVP-2; Jama is one sink of it |
| AGAP-RB-071/072/073 | K8s/ArgoCD/ESO | MVP-2 | First non-sandbox environments arrive in MVP-1/2 |
| AGAP-RB-074 | Residency infra | MVP-4 | Requires cloud/on-prem target; not free |

Parity count: 79 Red Bank rows → 79 AGAP requirements; 0 dropped; 6 deferred with reason; 10 superseded by a stronger implementation (requirement kept).

## 10. Re-slot of 6 Dec 2026 19:45 (product lifecycle) – parity impact

- The new product-lifecycle scope (PRE-SEAT/BDAT questionnaires, product definition, discovery & reuse, dashboard, exception catalogue, orchestrator hierarchy, Pilot Prod, CMMI L4 measurement) is **additive**: it is tracked as AGAP-NR-001..016 in `docs/mvp/AGAP-MVP-analysis.md` §10, not as Red Bank rows.
- MVP-2 is split into **MVP-2a** (discovery, EA, CMDB, BPM) and **MVP-2b** (Staging, Pilot Prod, common Prod, ADM loop, ITSM, regulatory packs, Debezium). Rows marked "2" above land in 2a or 2b by that rule; no row moved to a later MVP. Rows for old MVP-3/4/5 keep their numbers.
- Red Bank environment "Integration" is now called **Test**; rows mentioning promotion keep their requirement, only the environment name changes.
- Red Bank rows that the new scope strengthens: AGAP-RB-040 Build-vs-Buy agent → its scoring feeds discovery & reuse in MVP-2a; its HIGH-risk HITL gate lands in MVP-2b (deferral reason unchanged); Red Bank recover() and kill switch → generalised by the exception catalogue (ADR-AGAP-012); Red Bank domain agents → orchestrated by chief and sub-orchestrators (ADR-AGAP-009).

Parity count after re-slot: 79 Red Bank rows → 79 AGAP requirements; **0 dropped**; 6 deferred with reason (unchanged); 10 superseded (unchanged).

## 11. Re-slot of 6 Dec 2026 20:08–20:11 (appraisal and Adapter Fabric) – parity impact

- Formal external CMMI L4 appraisal readiness and the Adapter Fabric / Adapter Boundary are **additive** (AGAP-NR-017..019). No Red Bank row is dropped or deferred further.
- Discovery, EA, CMDB and BPM rows keep their landing MVP. Vendor-first phrasing is removed: those rows are met by canonical ports and installable adapters (example adapters only). AGAP-RB-040 still feeds reuse scoring in MVP-2a.
