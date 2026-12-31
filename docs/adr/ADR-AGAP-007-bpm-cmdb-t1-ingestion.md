---
status: accepted (draft MVP; amended 6 Dec 2026 20:08)
date: 2026-12-06
decision-makers: Engineering Lead (delegated by the owner, EL-33; scope from the owner 18:24, amended 20:08–20:11 brand-agnostic)
---

# ADR-AGAP-007: BPM and CMDB ingestion as T-1 daily snapshot plus CDC delta, reconciled against EA and runtime

## Context

CMDB and BPM repositories (any vendor or a custom in-house store that offers a bulk export or change feed; well-known products are examples only) are large, rate-limited and often only exportable in bulk. Owner set T-1 freshness (daily snapshot) as the baseline. Ingestion uses the brand-agnostic DiscoveryConnector port on the Adapter Fabric (ADR-AGAP-010, ADR-AGAP-015).

## Decision

- Temporal cron `Ingest_Daily_Snapshot` per source at 02:00 tenant time → immutable raw landing (partitioned by `as_of_date`) → canonical graph → data-quality checks → `agap.ingest.snapshot.completed`.
- Intraday CDC delta from source events/webhooks or Debezium on self-hosted replicas, marked provisional until the next snapshot confirms it.
- `Reconcile_Estate` matches CMDB ↔ EA ↔ runtime telemetry (OTel, Kubernetes, Backstage) and publishes a drift report; critical DQ failure quarantines the batch; OpenLineage for lineage.
- T-1 SLA: D-1 snapshot reconciled by 06:00 tenant time on ≥ 99% of days; staleness alert at > 26 h age or not landed by 06:30; CDC lag p95 < 15 min where supported.

## Consequences

- Predictable load on source systems; reproducible daily baselines for audits (EU DORA Art. 8 identification of ICT assets).
- Drift becomes an input to Phase H and to maintenance autonomy.
− Up to 24 h staleness for sources without events (accepted by the owner's T-1 rule).
