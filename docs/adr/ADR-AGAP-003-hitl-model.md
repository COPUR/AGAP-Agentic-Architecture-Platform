---
status: accepted (draft MVP)
date: 2026-12-06
decision-makers: Engineering Lead (delegated by Ali Çopur, EL-33)
consulted: Red Bank deep dive (agap/analysis/redbank-deep-dive.md)
---

# ADR-AGAP-003: HITL model – risk- and environment-based approvals as Temporal Updates

## Context

Every environment step and every rollback must be approved by a human; unknown cases are handled per the exception-handling level 1–10. Red Bank has a good approval contract (`ports/approval.ts`, evidence `verified`) and Slack verifier, but single approver, no quorum, no TTL, signals without synchronous feedback.

## Decision

- One approval aggregate: `{requestId, workflowId, kind (design|glossary|promotion|rollback|autonomy-change|post-hoc), env, risk, checkpointId, diff, evidencePackDigest, quorum, ttl}`.
- Channels: console (OIDC via Keycloak, `console-sso`), Slack (HMAC v0 signature, ported from Red Bank), Teams (MVP-3). All channels call the same Temporal **Update**; the validator checks role, approver ≠ author (Staging/Prod), verified evidence, quorum, expiry.
- Quorum: sandbox 0–1 (by exception level), integration 1, staging 2 (architect + risk), production 2 (change manager + service owner) + ITSM change record.
- TTL with `Approval_Escalation` timers; expiry = reject, never auto-approve.
- Hard floors (always HITL, any level): CRITICAL risk, prod promotion, staging/prod rollback, restricted data, kill switch, autonomy/egress widening.
- Every decision is an `agap.hitl.decided` CloudEvent and part of the evidence pack.

## Consequences

- One approval semantics across channels, auditable and testable.
− Identity mapping (Slack/Teams user → IdP subject) is required before Slack can approve anything above sandbox.
