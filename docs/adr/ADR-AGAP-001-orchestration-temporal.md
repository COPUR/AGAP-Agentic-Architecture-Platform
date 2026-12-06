---
status: accepted (draft MVP)
date: 2026-12-06
decision-makers: Engineering Lead (delegated by Ali Çopur, EL-33)
consulted: Red Bank deep dive (agap/analysis/redbank-deep-dive.md)
---

# ADR-AGAP-001: Temporal as the orchestration engine, with a checkpoint/saga layer

## Context

AGAP must run long-lived, auditable change workflows with human approvals, timers, per-feature add/remove and HITL-approved rollback. Red Bank's runtime (`apps/temporal-orchestrator/src/runtime.ts`) is an interim file-backed imitation of Temporal: single replica, no timers, no queries, no in-flight versioning, `recover()` only re-runs a crashed step, no compensation.

## Options

1. Keep and extend the Red Bank interim runtime.
2. Temporal (self-hosted server 1.32.2, TypeScript SDK 1.27.0; Java SDK 1.41.1 for Java stack profiles).
3. Camunda 8 (BPMN/Zeebe).
4. Argo Workflows / Kubernetes-native.

## Decision

Option 2. Workflows: `Feature_Increment`, `Promote_Environment`, `Rollback_To_Checkpoint`, `Product_Release`, `Approval_Escalation`. Approvals are Temporal **Updates** with validators; kill switch and pause are Signals; console reads Queries. Every forward activity registers a compensation on a saga stack; a verified increment writes an immutable **checkpoint**. Code changes use Worker Versioning + `patched()`; CI replays recorded histories. Red Bank's step DSL is kept as a thin authoring layer compiled to Temporal.

## Consequences

+ Durable history, horizontal scale, timers for approval SLAs, replay testing, first-class signals/updates.
+ Same model as Red Bank, so migration is runtime-only for reused steps.
− Temporal server is another stateful system (PostgreSQL persistence); MVP-0 uses the Temporal dev server to respect the 8 GB Docker memory cap of a developer laptop.
− Determinism discipline needed (no I/O in workflow code) – enforced by replay tests and lint.
Camunda was rejected for the Draft because BPMN modelling adds a second authoring surface and its licence for production use needs review; Argo lacks signals/updates semantics.
