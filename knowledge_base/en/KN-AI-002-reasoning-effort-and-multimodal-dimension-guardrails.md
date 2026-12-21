> **Language / 语言**: [简体中文](../KN-AI-002-reasoning-effort-and-multimodal-dimension-guardrails.md) | English

# KN-AI-002: Reasoning-Model Latency Budgets & Multimodal Minimum-Dimension Guardrails

- **Status:** `CANDIDATE`
- **Category:** `AI`
- **Applicability:** Synchronous web/agent apps calling reasoning LLMs (e.g., Volcengine Ark `doubao-seed-2.1-pro`) and multimodal `image_url` endpoints
- **Distilled From:** Postmortems on 60s reverse-proxy timeouts during structured extraction and `HTTP 400 InvalidParameter` errors on tiny pasted images (sanitized)

## 1. Real Pain Point & Anti-Pattern

- Reasoning models default to deep thinking budgets (`low/medium/high`) that easily exceed a 60s Nginx `proxy_read_timeout` when generating structured JSON, returning `HTTP 504`;
- Vision APIs enforce minimum pixel dimensions (e.g., Doubao requires `>= 14x14 px`), returning `HTTP 400` on tiny clipboard spacer pixels or malformed files and breaking the entire chat turn;
- Upstream LLMs occasionally emit a top-level JSON array `[...]` instead of an object `{...}`, triggering uncaught `AttributeError` (HTTP 500) on `data.get(...)`.

## 2. Deterministic Engineering Solution

1. **Explicit Reasoning Budget for Sync Requests**: Pass `reasoning_effort="minimal"` (stripping and retrying once on HTTP 400 for providers that reject the parameter) plus concise field budgets and explicit `max_tokens` to keep latency within `5–25s`;
2. **Client+Server Image Guardrails & Text-Only Fallback**: Reject `< 24x24 px` images client-side, downscale via `<canvas>` to `<= 1440px` JPEG (matching Nginx `client_max_body_size >= 8m;`), validate magic bytes and `>= 16x16 px` dimensions via zero-dependency server-side `PNG/JPG/WebP` header parsing, and retry text-only automatically if a multimodal request returns HTTP 400;
3. **Strict Dict Schema Guard**: Assert `isinstance(parsed, dict)` inside JSON extraction so malformed shapes degrade cleanly as upstream errors rather than HTTP 500.

## 3. Verification Checklist

- [ ] Are live synchronous chat and extraction latencies measured well below `proxy_read_timeout`?
- [ ] Do tiny `<16x16` images, oversized bodies, and bare JSON-array LLM outputs all fail/degrade cleanly without HTTP 500?
