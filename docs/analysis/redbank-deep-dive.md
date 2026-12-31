# Red Bank deep dive for AGAP (EL-33)

Source: `COPUR/redbank-agentive-framework` @ `884d1268` (v2.4.0, last commit 29 Sep 2026 13:48 +03:00 = 14:48). TypeScript 6 monorepo, Node >= 22, npm workspaces, Zod 3, Node built-in test runner (314 tests), 315 files, ~26.4k lines in `apps/`, `packages/`, `deploy/`.
Read-only shallow clone; nothing was pushed. Sibling repos read for reuse: `redbank-agentive-enterprise-architecture` (@84fd8b6, docs/PRD/pptx, 1,357 files incl. node_modules), `X_Bank-Agentive-Architecture-Framework` (@c8f641a, Java 21, Spring Boot 3.2.3), `AgentiveArchitectureFW_v3` (@434c38c, Java 21, Temporal Java SDK 1.22.3), `EA-Agentive-Platform-v3` (@7fc1cde, Java 26, Spring Boot 4.1.0, Temporal SDK 1.22.3), `OPF_Agentive_Platform_V4` (@fb93a56, layered Java + MCP server + sandbox + OTel).

## 0. Executive summary

Red Bank is the strongest reusable asset in the COPUR portfolio for AGAP's cognitive core and human console. Its weak spots are exactly the things the owner asked AGAP to add:

1. **Temporal is not real.** `apps/temporal-orchestrator` is an *interim, file-backed* runtime that mimics the Temporal model (`workflow.ts` header; `docs/IMPLEMENTATION_STATUS.md` row "Durable workflows with HITL suspension" = 🟡). The Java siblings use the real Temporal SDK but only as a toy (`CognitiveWorkflowImpl.java`: one `Workflow.await` on a boolean).
2. **No rollback or compensation.** `runtime.ts` `recover()` only re-runs the in-flight step of a workflow left RUNNING by a crash (line ~126). There is no saga, no checkpoint, no "undo feature N", no versioned migration of running instances.
3. **Kafka is a REST proxy client**, not a native client: `adapters/events/kafka_rest_bus.ts` (Confluent REST v2, polled consumers, dead-letter topic). No schema registry, no outbox, no exactly-once.
4. **Choreography is thin.** Six topics (`ports/events.ts`: `redbank.cmdb.cdc`, `.agents.audit`, `.compliance.incidents`, `.hitl.decisions`, `.workflows.events`, `.deadletter`), but every business flow is orchestrated; only Agent 5 reacts to an event (CDC).
5. **Slack HITL is solid** (HMAC v0 signature, Block Kit, mrkdwn escaping) and the approval contract (`ports/approval.ts`) with `evidence.verified` is a keeper.

Verdict: **adapt the cognitive core, approval contract, security lib and console; supersede the orchestrator implementation with real Temporal plus a checkpoint/compensation model; replace the Kafka REST bus with a native client plus CloudEvents, schema registry and transactional outbox.**

## 1. Component map (what is there)

| Area | Path | What it does | Lines |
|---|---|---|---|
| Ingress | `apps/agent-gateway/src/server.ts` | `POST /v1/intents` (DPoP RFC 9449 → key allow-list → attachment checks → prompt guard → dispatch), `GET /v1/workflows/:id`, `POST /v1/approvals/:requestId`, `/openapi.json` (OpenAPI 3.1, `openapi.ts`) | 384 |
| Ingress → orchestrator | `apps/agent-gateway/src/orchestrator_client.ts` | Intent id → workflow id `wf-<intentId>` (idempotent start), 409 NOT_ACCEPTED on client errors | 109 |
| Orchestrator API | `apps/temporal-orchestrator/src/server.ts` | `POST/GET /v1/workflows`, `POST /v1/workflows/:id/signals`, `POST /v1/workflows/:id/recover`, `POST /v1/approvals/:requestId`; service token on all `/v1` | 144 |
| Durable runtime | `apps/temporal-orchestrator/src/runtime.ts`, `workflow.ts`, `state_store.ts` | `DurableWorkflowRuntime`: named+versioned step list, dynamic activity routing, suspend on approval/children, persist after each transition, optimistic concurrency (revision CAS), retry policy, child workflows with `child-completed` signals, `recover()` | 427 / 136 / 106 |
| Workflows | `apps/temporal-orchestrator/src/workflows/*.ts` | `Provision_Sovereign_Ledger` (agent4.assess → hitl.requestCabApproval → agent2.proposeTopology → agent3.scanDesign → gitops.deploy), `Develop_Domain_Microservice` (`${domain}.designService` → hitl.reviewGrounding → agent3.scanDesign → hitl.requestApproval → `${domain}.generateService` → gitops.publishScaffold), `Develop_Estate` (topology → assign → child per bounded context → summarise) | 243 / 167 / 81 |
| Governance agents | `apps/agent1-ingestion` … `apps/agent5-dora` | Jira PRD ingest + PII mask + Jama RTM; topology/DDL/Mermaid; regulatory scan → TRA + kill switch; build-vs-buy matrix; DORA/tech-debt from CMDB CDC + Jira epics | 72–170 each |
| Domain agents | `apps/domain-agent/src/{agent,policy,generator}.ts` | 7 BIAN-ish domains; model proposes design grounded in ubiquitous language; `policy.ts` repairs (PAN tokenised, SAD never stored, residency); `generator.ts` deterministic scaffold (OpenAPI, AsyncAPI, SQL, TS, tests, Dockerfile, CI, Kustomize+Istio STRICT) → PR | 432 / 135 / 1,116 |
| Cognitive core | `packages/shared-core/src/cognitive/*` | `CognitiveClient` (cache → tier routing → prefill + JSON-schema prompt → Zod validate → grounding → self-healing retry → local-first cascade → cloud escalation), `SemanticCache`, `CostLedger`, `HitlManager`, `grounding.ts` | 431 / 132 / 116 / 113 / 268 |
| Knowledge | `packages/shared-core/src/knowledge/*` | ubiquitous language, skills, vocabulary vector index (pgvector), prefill, prompt matching | ~1,300 |
| Ports/adapters | `packages/shared-core/src/{ports,adapters}` | LLM (OpenAI-compatible, tiered, scripted), events (in-memory, Kafka REST), approval (auto, registry, Slack, pending), cache (memory, pgvector), git (GitHub, simulated), regulatory corpus, SQL migrations | — |
| Security | `packages/security-lib/src/*` | `dpop.ts` (315), `prompt_guard.ts` (192, heuristics + Llama Guard tier), `sanitizer.ts` (Luhn/mod-97 PII), `kill_switch.ts` + `kill_switch_adapters.ts` (Istio deny policy, scale-to-zero, Kafka ACL sever, pgvector memory freeze) | — |
| Console | `apps/console-ui/src/{approvals,metrics,server,orchestrator}.ts` | BFF: `/api/approvals`, `/api/approvals/:id/decision` (console-sso evidence), `/api/workflows[/:id]`, `/api/workflows/:id/recover`, `/api/observation` (scrape every `/healthz` + `/metrics`) | 269 / 264 / 253 |
| Deploy | `deploy/k8s/{base,overlays}`, `deploy/argocd` | Kustomize mock/live, orchestrator as 1-replica StatefulSet (file store), PDBs, Istio mesh, External Secrets (AWS SM) | — |

## 2. Focus areas

### 2.1 Temporal (orchestration, HITL suspend, recover)

- **Model** (`workflow.ts`): `WorkflowDefinition{name, version, inputSchema, steps[]}`; `StepDefinition{activity (string|fn), input fn, onDenied 'halt'|'continue', retry}`; signals `approval` and `child-completed`; history events `started … step-retried … suspended/resumed … completed/halted/failed`. Mirrors Temporal closely: workflow = deterministic orchestration, activity = side effect, signal = external input.
- **Persistence** (`state_store.ts`): file store with revision compare-and-set; that is why `deploy/k8s/base/orchestrator.yaml` pins one replica. Not horizontally scalable, no event-sourced history, no timers, no queries, no updates.
- **HITL**: a step returns `awaiting: {type:'approval', requestId}`; the workflow suspends; a decision arrives via gateway/console/Slack and is applied with `signal()`; `requireVerifiedApprovals` rejects unverified approvals (good: production-grade rule). Concurrent signals are serialised by the CAS.
- **Recover**: `recover()` re-runs the in-flight step of a RUNNING workflow after a crash; the console exposes it (`POST /api/workflows/:id/recover`). It is crash recovery, **not** business rollback.
- **Versioning**: `version` is recorded per instance but there is no migration/patching of in-flight instances.
- **AGAP decision**: move to the real Temporal server (v1.32.2) and SDK (TypeScript v1.27.0) as Red Bank's own doc says (`IMPLEMENTATION_STATUS.md` step 9). Keep the step DSL as a thin authoring layer that compiles to a Temporal workflow, keep `onDenied`, keep verified-evidence rule. Add: Temporal **Updates** for approvals (validated, synchronous answer to the approver), **Queries** for console state, **Worker Versioning / `patched()`** for in-flight changes, **timers** for approval SLAs/escalation, and a **checkpoint + compensation** layer (see vision doc §5).

### 2.2 Kafka (event backbone and choreography)

- `kafka_rest_bus.ts`: publish `POST /topics/{topic}` (key for partitioning), consumer instances via REST, polling loop, handler failure → `redbank.deadletter` + `events_dead_lettered_total` metric. `DomainEvent<T>` envelope in `ports/events.ts`.
- Gaps: no schema registry/compatibility rules, no CloudEvents, no transactional outbox (DB write and publish are not atomic), no idempotent consumer store, no exactly-once, no replay tooling, REST proxy adds latency and a SPOF.
- Kill switch already severs a principal's Kafka ACLs and consumer groups (`KafkaRestAdminSeverer`) – keep the idea, re-implement with the native Admin API.
- **AGAP decision**: Apache Kafka 4.x KRaft (no ZooKeeper), native client (KafkaJS is unmaintained; use `@confluentinc/kafka-javascript` (librdkafka) in Node, `kafka-clients` in Java generated services), CloudEvents 1.0 envelope, Apicurio Registry 3.3 (Apache-2.0) with BACKWARD compatibility, transactional outbox + Debezium 3.7 for every service that writes state and emits events.

### 2.3 Slack (HITL channel and notifications)

- `adapters/approval/slack.ts`: Block Kit message via incoming webhook; interactive callback verified with `v0=HMAC_SHA256(signingSecret, "v0:"+ts+":"+rawBody)`, timing-safe compare, 5-minute replay window; mrkdwn escaping against mention injection; decision forwarded through the gateway to the waiting workflow.
- `adapters/notifications/slack_notifier.ts`: ask-without-waiting for durable workflows (Slack's 3-second ack window respected by running long steps in background).
- Gap: one approver, no 4-eyes, no role check against an IdP group, Slack user id not mapped to corporate identity, no expiry/escalation chain.
- **AGAP decision**: keep the verifier and payload parser verbatim (port as `@agap/hitl-slack`), add identity mapping (Slack user → OIDC subject via SCIM/Keycloak), N-of-M quorum per environment, approval TTL with Temporal timer escalation, and make **Slack and the console two channels of one approval Update**; Microsoft Teams adapter as the second chat channel (enterprise reality in UAE/TR banks).

### 2.4 API-driven agents

- Agents expose activities as HTTP (`shared-core/src/http/activity_server.ts`, `POST /v1/activities/:name`), invoked by `HttpActivityInvoker`; contracts in `ports/activities.ts` (Zod). Gateway is API-first with an OpenAPI 3.1 document; every agent has `/healthz` and Prometheus `/metrics`.
- Service-to-service auth is a shared internal token (`http/service_auth.ts`) – interim; Istio mTLS adds identity in-mesh.
- **AGAP decision**: agents become **Temporal activity workers** (task queues per agent/domain), and also publish an **MCP server** façade for IDE agents (OPF V4 already has `opf-nebras-mcp-server` to copy the pattern). External API stays OpenAPI 3.1 at the gateway; internal auth = SPIFFE/mTLS or OAuth2 client-credentials (Keycloak 26.8) – drop the shared token.

### 2.5 HITL and recover in the console

- `apps/console-ui/src/approvals.ts`: derives the queue from pending requests with evidence (design, scan, build-vs-buy); `identity.ts` trusts an identity-aware proxy header (`console-sso`) only when `trustProxyAuth`.
- `metrics.ts`: one on-demand scrape → dashboard (tiers, cost, cache, escalations, grounding, workflows, gateway, safety).
- Workflow explorer: step timelines, history, outputs, recover.
- **AGAP decision**: rebuild as a Backstage plugin set (approval queue, workflow explorer with *checkpoint timeline and rollback button*, CoE dashboard via Grafana embeds), keep the BFF rule "browser never holds the service token".

## 3. Reuse / adapt / drop

| Item | Path | AGAP verdict | Why |
|---|---|---|---|
| Deterministic Sandwich (`askJson`, JSON-schema prompt, Zod validation, self-healing retry) | `shared-core/src/cognitive/cognitive_client.ts`, `schema/json_schema.ts`, `cognitive/prompting.ts` | **Reuse** (port to `@agap/cognitive-core`) | Core safety idea; tested |
| Grounding (vocabulary, citations, numeric bounds, semantic correction) | `cognitive/grounding.ts`, `knowledge/prompt_matching.ts` | **Reuse** | Drives fine-tune levels 2–7 |
| Tiered LLM provider, OpenAI-compatible adapter, engine profiles, circuit breaker, `cached_tokens` | `adapters/llm/*` | **Reuse + extend** with cloud vendor adapters behind a residency policy | Model provider abstraction (ADR-AGAP-004) |
| Semantic cache, CostLedger | `cognitive/semantic_cache.ts`, `cost_ledger.ts` | **Reuse**, export ledger as OTel metrics | FinOps per call |
| HitlManager, approval port + evidence types | `cognitive/hitl_manager.ts`, `ports/approval.ts` | **Adapt**: add quorum, TTL, environment, checkpoint id, rollback target | HITL model (ADR-AGAP-003) |
| Slack signature verifier + Block Kit | `adapters/approval/slack.ts` | **Reuse** | Correct and tested |
| DPoP, prompt guard, sanitizer | `security-lib/src/{dpop,prompt_guard,sanitizer}.ts` | **Reuse** | Zero-trust ingress |
| Kill switch (Istio, K8s scale, Kafka ACL, memory freeze) | `security-lib/src/kill_switch*.ts` | **Adapt** to native Kafka Admin + Temporal (terminate/pause workers) | Regulatory hard stop |
| Step DSL + `onDenied` + verified approvals | `temporal-orchestrator/src/workflow.ts` | **Adapt** as authoring DSL compiled to Temporal | Keeps workflow authoring declarative |
| File-backed runtime, state store, recover | `runtime.ts`, `state_store.ts` | **Superseded** by Temporal (requirement kept, parity AGAP-RB-025..030) | Single replica, no history/timers |
| Kafka REST bus | `adapters/events/kafka_rest_bus.ts` | **Superseded** by native Kafka + outbox (parity AGAP-RB-051) | Latency, no EOS |
| Domain policy + generator | `domain-agent/src/{policy,generator}.ts` | **Adapt** into "tech-stack profiles" (TS today; add Java 25 / Spring Boot 4.2 profile) | Output 1–3 scaffolds |
| Agent 5 DORA/TDI + CMDB CDC contract | `apps/agent5-dora/*` | **Adapt** into the DORA Four Keys service + CMDB sync | Input Set 3, Output 4 |
| Agent 1 Jira/Jama ingest + RTM | `apps/agent1-ingestion/*` | **Adapt** into Input Set 1 pipeline (Gherkin first, Jira optional) | Traceability |
| Agent 3 regulatory scan + corpus | `apps/agent3-scoper`, `adapters/regulatory/*` | **Adapt** into regulatory skill packs (Set 4) + OPA | Compliance gates |
| Console approvals/metrics/explorer | `apps/console-ui/*` | **Adapt** into Backstage plugins | Output 5, 6 |
| Storyboard UI, presales docs, ARB/CAB decks | `apps/storyboard-ui`, `docs/presales_*`, `docs/presentation_*` | **Reuse as template** for AGAP deck | Same audience |
| Kustomize + ArgoCD + External Secrets | `deploy/*` | **Adapt** (Helm/Kustomize + OpenTofu modules) | Env promotion |
| Java Temporal skeletons | `EA-Agentive-Platform-v3/src/main/java/.../CognitiveWorkflowImpl.java`, `AgentiveArchitectureFW_v3/.../TemporalOrchestrator.java` | **Reference only** (SDK 1.22.3 is ~19 minor versions old) | Toy level |
| OPF V4 sandbox, OTel collector, Grafana dashboard, Terraform, MCP server | `OPF_Agentive_Platform_V4/infrastructure/sandbox`, `observability/otel-collector-config.yaml`, `observability/grafana-api-gateway-dashboard.json`, `infrastructure/terraform/main.tf`, `opf-nebras-mcp-server` | **Reuse as templates** | Sandbox PoC + telemetry |
| Red Bank EA docs (TOGAF/radar, traceability) | `redbank-agentive-enterprise-architecture/7_requirements_and_traceability_integration.md`, `8_togaf_agile_radar_and_enterprise_governance.md` | **Reuse content** for EA traceability model | Output 4 |

## 4. Risks found in the code

1. Single-replica orchestrator (file store) – availability ceiling ~99.5% and no RPO guarantee.
2. Shared internal service token – lateral-movement risk; must not carry over.
3. Cloud escalation sends PII-redacted text to an external endpoint when `CLOUD_LLM_ALLOWED=true` – needs DORA Art. 28 third-party register entry and residency policy in AGAP.
4. Hashing embeddings in mock mode capture lexical overlap only – grounding results in sandbox will be optimistic; AGAP heldout set must run with a real embedding model.
5. Tests are unit/contract heavy; no user-level browser journey (Playwright) exists – AGAP's definition of done requires one.
6. No supply-chain controls in repo (SBOM, signing) – add Syft/Cosign in AGAP CI.

## 5. What AGAP adds beyond Red Bank

Per-feature checkpoints with HITL-approved rollback (saga), real Temporal, choreography via Kafka with outbox/CDC, four input pipelines (Gherkin+Figma, API/DB/IaC insights, SLA/DORA, regulatory skill packs), three governed environments, CoE telemetry (OpenTelemetry), EA traceability graph, CMDB sync, Backstage registrar, reporting, and a configuration model (provider, fine-tune level, stack profile, exception-handling level).

## 6. Parity

Owner (18:24) made Red Bank feature parity mandatory: every capability above is traced in `agap/docs/redbank-parity-matrix.md` (79 rows → AGAP-RB-001..079, 0 dropped, 6 deferred with reason). "Superseded" means the requirement stays and a stronger implementation meets it.
