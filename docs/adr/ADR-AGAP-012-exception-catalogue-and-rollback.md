---
status: accepted (draft MVP)
date: 2026-12-06
decision-makers: Engineering Lead (delegated by the owner; scope from the owner 19:45)
---

# ADR-AGAP-012: Per-product exception catalogue with automatic checkpoint rollback and best-effort salvage

## Context

Owner: AGAP should offer an exception list per product; if any exception occurs in the pipeline, checkpoints roll back to save best effort. Red Bank's recover() only re-runs a crashed step and has no compensation.

## Decision

- Each product has an **exception catalogue** (default EX-01..EX-10 in vision §18.7, extendable): detection signal, severity, minimum exception-handling level for autonomous action, action, compensation.
- Every pipeline step runs in a Temporal workflow with a saga stack (ADR-AGAP-001). On an exception: compensate in reverse order to the **last good checkpoint**, keep still-valid work (artefacts, test reports, a draft branch with the failing diff) as **salvage** linked to the exception record, then wait for a fix increment and resume from that checkpoint.
- Autonomous rollback only in Sandbox/Test and only when the product's level allows it; Staging, Pilot Prod and common Prod always need HITL approval (hard floor).
- Every exception and rollback is an event (`agap.exception.raised`, `agap.increment.rolledback`) counted in DORA change-failure and recovery metrics.

## Consequences

- Failures are cheap and visible; partial work is not lost.
− Each activity must declare its compensation; enforced by a lint on workflow definitions.
