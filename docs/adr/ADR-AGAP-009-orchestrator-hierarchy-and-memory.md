---
status: accepted (draft MVP)
date: 2026-12-06
decision-makers: Engineering Lead (delegated by the owner; scope from the owner 19:45)
---

# ADR-AGAP-009: Chief orchestrator per product, sub-orchestrators per subproduct, tiered shared memory

## Context

A product needs one accountable orchestrator; large products need more (subprojects/subproducts) that share the chief's knowledge without corrupting it. Orchestrators may run on internal or cloud models.

## Decision

- **Chief orchestrator** = Temporal parent workflow `Product_Lifecycle` + agent identity (Keycloak client). It owns the Product Charter, backlog, ratchet, gates and budget.
- **Sub-orchestrator** = child workflow on its own task queue with its own squad, budget slice and exception level ≤ the chief's; parent-close policy = request cancel; spawned by the user from the dashboard or proposed by the chief (HITL).
- **Memory tiers** in PostgreSQL 18 + pgvector with row-level security per product: (1) product memory (charter, ADRs, glossary, approved patterns) — read by all, written by the chief; (2) working memory per sub-orchestrator — private; (3) episodic log — every prompt/decision with pillar metadata, append-only. Children write to product memory only through a promotion request approved by the chief (or a human, by level).
- **Model policy per orchestrator** via ADR-AGAP-004: restricted/confidential data local only; cloud for allowed classes and residencies; prompts cache-shaped (stable prefix first, task last).

## Consequences

- Clear accountability; subproducts scale out without forking knowledge; audit of who learned what.
− Promotion step adds latency to knowledge sharing; accepted for integrity.
