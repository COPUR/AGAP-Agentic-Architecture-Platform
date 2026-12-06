---
status: accepted (draft MVP)
date: 2026-12-06
decision-makers: Engineering Lead (delegated by Ali Çopur; scope from Ali 19:45)
---

# ADR-AGAP-011: CMMI Level 4 quantitative management of EU DORA obligations with XmR control limits

## Context

Ali wants solutions kept at EU DORA maturity CMMI Level 4. EU DORA (Regulation (EU) 2022/2554) sets obligations but no maturity scale; CMMI Level 4 ("Quantitatively Managed") requires quantitative objectives, process performance baselines and statistical management.

## Decision

- Each EU DORA obligation area (Art. 5–13 ICT risk management, 17–19 incidents, 24–26 testing, 28–30 third parties) and the DORA delivery metrics get measures and quantitative objectives (vision §18.9), editable in the dashboard.
- **Baselines** after ≥ 20 data points per product per metric; **XmR charts** (UCL/LCL = mean ± 2.66 × average moving range, floored at 0); **Western Electric rules** for special causes.
- A special cause emits `agap.process.special-cause`, opens a CAPA card and feeds ADM Phase H. Baselines are recomputed only after a recorded process change (ADR), never automatically after a bad run.
- Process performance models (predict lead time / change failure from increment size, HITL wait, test coverage) in MVP-4.
- "At CMMI L4" in AGAP = 3 consecutive months with every measure baselined, ≥ 90% points in control, CAPAs on time, baseline changes only via ADR. This is internal evidence, not a formal appraisal.

## Consequences

- Maturity becomes measurable and continuous instead of a yearly assessment.
− Needs ≥ 20 points before limits are meaningful; new products show "baseline forming".
