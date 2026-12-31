---
status: accepted (draft MVP)
date: 2026-12-06
decision-makers: Engineering Lead (delegated by the owner; scope from the owner 19:45)
---

# ADR-AGAP-014: One user-friendly product dashboard, API-first, on the AGAP console

## Context

Users provide input sets, monitor the AI-driven SDLC and configure environments, rollout, DORA metrics, phase events, feature sets, release dates and costs. Owner asked for it to be user friendly. Backstage is the developer portal (ADR-AGAP-005) but not a product-owner surface.

## Decision

- The dashboard is part of the AGAP console (`apps/console`), not Backstage; Backstage keeps the developer catalog and links to the dashboard.
- **API-first**: every dashboard action is a versioned public API (`/v1/...`, OpenAPI 3.1); the console is one client; the same APIs serve Slack/Teams and automation.
- Live SDLC monitor via server-sent events from the event backbone (no polling of Temporal from the browser).
- UX rules: plain-language labels, "what is happening / what we need from you / what happens next" on every screen, save-and-resume, WCAG 2.2 AA (axe serious = 0 is a guardrail), role-based views (product owner, architect, approver, auditor).

## Consequences

- One place for non-technical users; automation parity through the API.
− Two UIs (console + Backstage) to keep consistent; shared design tokens.
