---
status: accepted (draft MVP; amended 6 Dec 2026 20:10–20:11)
date: 2026-12-06
decision-makers: Engineering Lead (delegated by the owner, EL-33)
consulted: Red Bank deep dive (agap/analysis/redbank-deep-dive.md)
---

# ADR-AGAP-004: Model provider abstraction – local-first, cloud by policy

## Context

Owner requires "local LLM or cloud vendor models" as a configuration. Red Bank already has an OpenAI-compatible adapter with tiers, engine profiles (vLLM/SGLang), circuit breaker and an off-by-default cloud escalation tier.

## Decision

- Port `LlmProvider` + `TieredLlmProvider` + `CognitiveClient` (Deterministic Sandwich) into `@agap/cognitive-core`.
- Adapters: `scripted` (deterministic journeys/CI), `ollama` 0.40 (laptops), `vllm` 0.34 / `sglang` (GPU hosts), `cloud` (Gemini, OpenAI/Azure OpenAI, Anthropic via Bedrock/Vertex) behind a model gateway.
- Config `modelProvider.mode = local | cloud | hybrid`; tiers `guard`, `slm`, `llm`, `vision`, `embed`; model ids from env, never hardcoded.
- OPA decides per call: data class × residency × tenant policy; restricted/confidential never leave local; cloud calls PII-redacted, metered in CostLedger, logged with OTel GenAI conventions, and the vendor is in the DORA third-party register.
- Fine-tune levels 8–10 are only available with local models (LoRA adapters).

From MVP-2a, LLM provider adapters are installed through the Adapter Fabric and called only through the Adapter Boundary (ADR-AGAP-015): the core keeps depending on this `LlmProvider` port, never on a vendor client. Custom or vendor adapters can be hot-installed; a failing provider is isolated with timeouts, a circuit breaker and a fallback to the next allowed tier or a degraded "models unavailable" state.

## Consequences

- Same code path in sandbox, CI and production; switching provider is configuration plus an approval.
− Quality varies across providers; mitigated by locked domain eval sets and the self-healing loop.
