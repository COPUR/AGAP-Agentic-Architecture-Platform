---
status: accepted (draft MVP)
date: 2026-12-06
decision-makers: Engineering Lead (delegated by the owner, EL-33)
consulted: Red Bank deep dive (agap/analysis/redbank-deep-dive.md)
---

# ADR-AGAP-002: Kafka (KRaft) + CloudEvents + Apicurio + transactional outbox as the event backbone

## Context

Owner asked for choreography between features and contexts. Red Bank publishes through a Kafka REST proxy (`packages/shared-core/src/adapters/events/kafka_rest_bus.ts`) with polled consumers, no schema registry, no outbox.

## Decision

Apache Kafka 4.x in KRaft mode (single node in sandbox, 3 brokers from MVP-4), native clients (`@confluentinc/kafka-javascript` in Node, `kafka-clients` in Java), CloudEvents 1.0 JSON envelope (`id`, `source`, `type`, `subject`=checkpoint/feature id, `traceparent`), Apicurio Registry 3.3 (BACKWARD compatibility per topic), topic naming `agap.<context>.<event>` (e.g. `agap.increment.checkpointed`), transactional outbox in PostgreSQL (polling relay in MVP-0/1, Debezium 3.7 Outbox Event Router from MVP-2), idempotent consumers with an inbox table, dead-letter topic `agap.deadletter`. Rule: orchestrate inside one governed change (Temporal), choreograph between bounded contexts (Kafka).

## Consequences

+ No dual-write bugs; replayable facts for CMDB, portal, reporting and DORA.
+ Kill switch can revoke ACLs natively.
− Operational load; mitigated by single-node KRaft locally and allowing managed Kafka for clients.
