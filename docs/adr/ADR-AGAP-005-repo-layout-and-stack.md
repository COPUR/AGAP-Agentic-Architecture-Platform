---
status: accepted (draft MVP)
date: 2026-12-06
decision-makers: Engineering Lead (delegated by the owner, EL-33)
consulted: Red Bank deep dive (agap/analysis/redbank-deep-dive.md)
---

# ADR-AGAP-005: Repository layout, language and runtime versions

## Context

Operation default is Java 21 unless an ADR says otherwise. The most valuable reusable code (Red Bank cognitive core, security lib, console, 314 tests) is TypeScript. Owner made the AGAP repo public (18:12, 6 Dec 2026).

## Decision

- Public repo `COPUR/AGAP-Agentic-Architecture-Platform`, Apache-2.0.
- pnpm workspaces monorepo; platform services in **TypeScript on Node 24 LTS** (TS 6), reusing Red Bank code; this is the recorded deviation from the Java 21 default.
- Generated services use stack profiles; banking default `java25-springboot42` (Temurin 25 LTS, Spring Boot 4.2.0), `java21-springboot34-lts` for estates pinned to 21.
- Layout: `apps/{gateway,console,workers-orchestration,workers-agents,portal}`, `packages/{cognitive-core,hitl,events,checkpoints,policy,security,config,telemetry}`, `skillpacks/`, `profiles/`, `deploy/{compose,k8s,tofu}`, `tests/{journeys,contract,replay}`, `docs/{adr,architecture,mvp,deck}`.
- CI: GitHub-hosted `ubuntu-latest` (free for public repos), gitleaks, CodeQL, Dependabot, coverage ≥ 85%, one PR per milestone.

## Consequences

- Fast Draft MVP via reuse; one language for platform code.
− Java estates need the Java stack profile generators (MVP-3 "Could").
