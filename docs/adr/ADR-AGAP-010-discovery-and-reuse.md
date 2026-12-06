---
status: accepted (draft MVP)
date: 2026-12-06
decision-makers: Engineering Lead (delegated by Ali Çopur; scope from Ali 19:45)
---

# ADR-AGAP-010: Read-only discovery over git, API registries, CMDB, BPM and EA with a reuse-before-build score

## Context

Ali: AGAP must discover the user's codebase over git repos, CMDB, process and API repositories to prevent unnecessary costs. Building what already exists is the most expensive failure mode.

## Decision

- `DiscoveryConnector` SPI (same plugin model as ADR-AGAP-006): git hosts (GitHub, GitLab first; Bitbucket, Azure DevOps next), API registries (Backstage, Apicurio, gateway catalogs, SwaggerHub/Postman), CMDB and BPM via ADR-AGAP-007, EA via ADR-AGAP-006.
- **Read-only, least privilege**: tokens scoped read-only, stored in the vault; repositories are shallow-cloned into an ephemeral sandbox, analysed, then deleted; only metadata (services, APIs, languages, owners, health) is kept.
- **Reuse score** = functional fit × non-functional fit × health − integration cost; **cost avoided** uses build/integration point estimates and rates configured in the dashboard. Candidates above threshold are proposed; the user accepts or rejects; "build anyway" records a reason. Red Bank's Build-vs-Buy agent (AGAP-RB-040) supplies the weighting model.
- Discovery runs on connect and then T-1 nightly with the §17 schedule.

## Consequences

- Duplicate services and APIs are caught before design; savings are measurable and reported.
− Scoring quality depends on metadata quality; uncertain matches are shown as "ask the owner".
