# AGAP repository bootstrap plan

Decision (ADR-AGAP-005; the owner 18:12): public repo **`COPUR/AGAP-Agentic-Architecture-Platform`**, Apache-2.0, default branch `main`, one PR per milestone, never merged by the Lead without the normal gates.

## Public-repo hygiene (hard rules)

- Never commit secrets, tokens, internal hostnames/IPs, Kaneo URLs or ids, personal data, or internal operation files (agent state, orders, chat logs, screenshots) or personal data.
- CI: GitHub-hosted `ubuntu-latest` (free for public repos); no self-hosted runners on a public repo (untrusted fork PRs).
- gitleaks on every push/PR + GitHub secret scanning with push protection (enabled in repo settings), Dependabot (GitHub Actions + npm), CODEOWNERS, SECURITY.md, branch protection on `main` (PR review, required checks).
- Workflows use least-privilege `permissions:` and pinned major versions; `pull_request` (not `pull_request_target`).

## Monorepo layout (pnpm workspaces, Node 24 LTS, TypeScript 6)

```text
AGAP-Agentic-Architecture-Platform/
├─ apps/
│  ├─ gateway/               # intent API (OpenAPI 3.1), OIDC + DPoP, prompt guard (Red Bank AGAP-RB-055..056)
│  ├─ console/               # approval queue, workflow + checkpoint explorer (AGAP-RB-057..060)
│  ├─ workers-orchestration/ # Temporal workflows: Feature_Increment, Promote_Environment, Rollback_To_Checkpoint, ADM_* , Maintenance_Loop
│  ├─ workers-agents/        # intake, estate, design, build, compliance, DORA, registrar, EA/BPM/CMDB agents
│  └─ portal/                # Backstage app + AGAP plugins (MVP-1)
├─ packages/
│  ├─ cognitive-core/        # ported Red Bank shared-core cognitive + knowledge (AGAP-RB-001..018)
│  ├─ hitl/                  # approval aggregate, Update validators, Slack/Teams adapters
│  ├─ events/                # CloudEvents, Kafka client, outbox/inbox
│  ├─ checkpoints/           # checkpoint store, saga stack, compensation registry
│  ├─ policy/                # OPA client + Rego bundles
│  ├─ security/              # ported security-lib (DPoP, prompt guard, sanitizer, kill switch)
│  ├─ ea-connectors/         # EaConnector SPI + plugins (oef, bpmn, leanix, bizzdesign, ...)
│  ├─ ingest/                # T-1 snapshot + CDC, DQ checks, OpenLineage
│  ├─ config/                # agap.config.yaml schema
│  └─ telemetry/             # OTel setup, GenAI conventions, cost ledger export
├─ skillpacks/               # regulatory packs (eu-dora, iso27001, gdpr, uae-pdpl, cbuae, pci-dss)
├─ profiles/                 # tech-stack profiles (ts-node24-fastify, java25-springboot42, ...)
├─ deploy/{compose,k8s,tofu} # sandbox compose (≤ 8 GB), Kustomize/Helm, OpenTofu modules
├─ tests/
│  ├─ journeys/features/     # locked Gherkin (AGAP-J*), Playwright + Cucumber step defs
│  ├─ contract/  replay/     # adapter contract tests with fakes, Temporal history replay
├─ regression/               # MVP-n.manifest (cumulative)
├─ docs/{architecture,mvp,adr,analysis,deck}
├─ .github/{workflows,dependabot.yml,CODEOWNERS}
├─ LICENSE  SECURITY.md  README.md  CONTRIBUTING.md
```

## Milestone PRs

| PR | Content | Gate |
|---|---|---|
| #1 `docs/AGAP-1-draft-architecture` | README, LICENSE, SECURITY, CODEOWNERS, Dependabot, CI (gitleaks + Gherkin parse + markdown lint), docs/ADRs/features/deck outline, parity matrix | CI green, review |
| #2 MVP-0 skeleton | pnpm workspace, sandbox compose, Keycloak realm, ported cognitive-core + security with their Red Bank tests | unit/contract green, coverage ≥ 85% |
| #3 MVP-0 journeys | Feature_Increment + approval + checkpoint + rollback; AGAP-J1..J5 green via Playwright | journeys 5/5, replay tests, gitleaks |
| then one PR per MVP | cumulative regression manifest | per RULES-AGAP |

## CI templates (free)

`ci.yml`: gitleaks (container `ghcr.io/gitleaks/gitleaks`), Gherkin parse check, markdownlint; from MVP-0 code: pnpm install/build/test, coverage gate 85%, CodeQL (free for public), Syft SBOM, Playwright journeys against compose (`ubuntu-latest` has 4 vCPU/16 GB for public repos).

## Kaneo ↔ GitHub

Branch and PR titles carry the card key `AGAP-n`; the backlog-to-GitHub sync links PRs to cards by that key.
