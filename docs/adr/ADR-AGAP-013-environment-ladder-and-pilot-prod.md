---
status: accepted (draft MVP)
date: 2026-12-06
decision-makers: Engineering Lead (delegated by the owner; scope from the owner 19:45)
---

# ADR-AGAP-013: Environment ladder Test → Staging → Pilot Prod → common Prod with user-chosen destinations and rollout strategies

## Context

Owner named the rollout path Test, Staging, Pilot Prod and common Prod, with destinations and rollout strategies configured by the user. Earlier drafts used Integration → Staging → Production.

## Decision

- Environments: Sandbox (internal) → **Test** (renamed from Integration) → **Staging** → **Pilot Prod** → **common Prod**; gates in vision §8.
- **Pilot Prod** defaults to the production estate with cohort routing (feature flags + Argo Rollouts to a pilot cohort: customer list, region or 1–10% traffic); a separate pilot cluster/tenant is an option. Exit criteria (duration, SLOs, zero Sev-1/2, CFR in control limits) are set per product.
- **Destinations** per environment are chosen in the dashboard (GitOps repo + cluster/namespace, OpenTofu workspace, on-prem target) and validated by a dry-run before first use.
- **Rollout strategies**: all-at-once (non-prod), blue-green, canary steps, pilot cohort; auto-abort on SLO burn → rollback proposal (HITL in prod).

## Consequences

- Real-user validation before full exposure, aligned with EU DORA change management and testing.
− Cohort routing needs feature-flag discipline in generated services; provided by the stack profiles.
