---
status: accepted (draft MVP; amended 6 Dec 2026 20:08)
date: 2026-12-06
decision-makers: Engineering Lead (delegated by the owner; scope from the owner 19:45, amended 20:08)
---

# ADR-AGAP-011: CMMI Level 4 quantitative management and formal external appraisal readiness

## Context

Owner wants solutions kept at EU DORA maturity CMMI Level 4. EU DORA (Regulation (EU) 2022/2554) sets obligations but no maturity scale; CMMI Level 4 ("Quantitatively Managed") requires quantitative objectives, process performance baselines and statistical management.

On 6 Dec 2026 20:08 the owner answered that AGAP must plan for a **formal external CMMI appraisal** at level 4, aligned to the current CMMI model and its official appraisal method. The earlier consequence in this ADR ("internal evidence only; a formal appraisal is outside AGAP") is **superseded** by the amendment below. The quantitative method (baselines, XmR, Western Electric rules, CAPA) is unchanged.

## Decision

### Quantitative management (unchanged)

- Each EU DORA obligation area (Art. 5–13 ICT risk management, 17–19 incidents, 24–26 testing, 28–30 third parties) and the DORA delivery metrics get measures and quantitative objectives (vision §18.9), editable in the dashboard.
- **Baselines** after ≥ 20 data points per product per metric; **XmR charts** (UCL/LCL = mean ± 2.66 × average moving range, floored at 0); **Western Electric rules** for special causes.
- A special cause emits `agap.process.special-cause`, opens a CAPA card and feeds ADM Phase H. Baselines are recomputed only after a recorded process change (ADR), never automatically after a bad run.
- Process performance models (predict lead time / change failure from increment size, HITL wait, test coverage) in MVP-4.

### Formal external appraisal (amendment, the owner 20:08)

- AGAP will be taken through a **formal external CMMI appraisal at maturity level 4**, using the **CMMI model and official appraisal method current at the time of the appraisal** (ISACA / CMMI Institute; as of this ADR that is CMMI V3.x and the Benchmark Appraisal, or their successors). This ADR does not freeze a model version. Practice-area mapping is versioned and updated when the model changes.
- The organizational unit and scope (AGAP's own delivery process, and optionally products AGAP governs) are agreed in an appraisal plan before the mock appraisal. AGAP does not itself issue a CMMI rating; only an authorized Appraisal Team Lead can.
- **Appraisal-readiness workstream:**
  - An **evidence repository** whose items are mapped to the practice areas in scope for a level 4 appraisal.
  - **Objective evidence** collected automatically from telemetry (OTel, DORA events, control charts, CAPA), the traceable backlog (card lifecycle, approvals, START/PROGRESS/DONE), and git (commits, reviews, journey results, ADRs). Classification uses versioned rules; an LLM may suggest a mapping but never invents or deletes evidence.
  - A **gap analysis** against the in-scope practice areas (coverage, missing artefact types, baselines not yet formed).
  - **Mock appraisal** support: a checklist walkthrough, findings become CAPA cards, a readiness dashboard.
  - **Appraiser access**: a time-boxed, read-only `appraiser` role that can view and export only the evidence pack and process metrics (no secrets, no source code, no personal data). Every access is audited. An immutable snapshot can be exported for offline review.
- **When it lands.** Evidence *capture* starts in earlier MVPs (events already emitted from MVP-0/1 are retained and tagged) so a history exists by appraisal time. The evidence repository is assembled in MVP-2; measurement evidence is linked in MVP-3; gap analysis in MVP-4; **readiness, mock appraisal and appraiser access in MVP-5**.
- Internal "in quantitative control" (3 consecutive months, ≥ 90% points in control, CAPAs on time, baseline changes only via ADR) remains a necessary input to readiness. It is **not** a substitute for the formal rating.

## Consequences

- Maturity is both continuously measured and prepared for an official appraisal, with evidence accumulated rather than assembled at the end.
- Needs ≥ 20 points before limits are meaningful; new products show "baseline forming".
- A formal appraisal has a cost and a lead time (authorized appraiser, organizational unit, confidentiality). Booking the appraiser and paying fees are outside the engineering budget and need the owner's approval when the date is set; this ADR only commits AGAP to be *ready*.
