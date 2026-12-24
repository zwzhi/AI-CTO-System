> **Language / 语言**: [简体中文](../README.md) | English

# Engineering & Pitfall Knowledge Base

> This knowledge base uses a flat, high-signal layout containing only strictly sanitized engineering rules validated through real production lessons.

## Evolution Rules (Two-Stage Lightweight)

- **`CANDIDATE`**: Initial rules extracted from a single project postmortem or `node bin/ai-cto.mjs distill --lang en`;
- **`VERIFIED`**: Validated across 2+ independent projects or real production release cycles; enforced as default design & review safeguards.

## Card Index

| ID | Category | Status | Applicability | Card |
|---|---|---|---|---|
| `KN-ARCH-001` | `ARCH` | `VERIFIED` | Multi-project shared VM / DB container | [Shared Host & DB Isolation](./KN-ARCH-001-shared-server-and-db-isolation.md) |
| `KN-ARCH-002` | `ARCH` | `VERIFIED` | Outbound IM cards / batch jobs / low-code write flows | [Irreversible Notifications & Batch Blast Radius](./KN-ARCH-002-notification-and-workflow-blast-radius.md) |
| `KN-ARCH-003` | `ARCH` | `VERIFIED` | Electron / dual-bundle renderer & Node boundary | [Renderer & Node Built-in Isolation](./KN-ARCH-003-electron-renderer-node-boundary.md) |
| `KN-DATA-001` | `DATA` | `VERIFIED` | Paginated APIs / SSE live-refresh tables | [Deterministic Key Pagination & Silent Refresh](./KN-DATA-001-deterministic-pagination-and-silent-refresh.md) |
| `KN-DATA-002` | `DATA` | `VERIFIED` | Prod-only DB / drifted migration history | [Prod-Only Schema Changes & Rollback Tx Testing](./KN-DATA-002-prod-only-schema-and-rollback-tx-testing.md) |
| `KN-QUAL-001` | `QUAL` | `VERIFIED` | Bugfix regression / build & release | [Control-Group Falsification & 4-Item Deploy Readback](./KN-QUAL-001-falsifiable-control-group-and-deploy-readback.md) |
| `KN-QUAL-002` | `QUAL` | `CANDIDATE` | Python in-memory tarballs / stale static cache | [In-Memory Tarball mtime=0 Heuristic Caching & Static Revalidation](./KN-QUAL-002-tarball-mtime-and-heuristic-cache.md) |
| `KN-QUAL-003` | `QUAL` | `CANDIDATE` | Vite + Electron multi-entry builds / artifact bloat | [Vite + Electron Multi-Entry emptyOutDir Cleanup & Artifact Bloat Prevention](./KN-QUAL-003-vite-electron-stale-chunk-cleanup.md) |
| `KN-SEC-001` | `SEC` | `VERIFIED` | Credential isolation / PII troubleshooting | [Zero-Secret Repo & PII-Minimized Logs](./KN-SEC-001-zero-secret-and-pii-minimization.md) |
| `KN-ENV-001` | `ENV` | `VERIFIED` | Windows Unicode paths / dual shells / Git CRLF | [Windows Unicode, Dual-Shell & Line-Ending Rules](./KN-ENV-001-windows-unicode-dual-shell-and-line-endings.md) |
| `KN-AI-001` | `AI` | `VERIFIED` | Advisory AI boundary / >3000-LOC monolith edits | [Advisory AI Boundary & Monolith Modification Rules](./KN-AI-001-advisory-ai-boundary-and-monolith-modification.md) |
| `KN-AI-002` | `AI` | `CANDIDATE` | Reasoning LLMs behind proxies / multimodal inputs | [Reasoning-Model Latency Budgets & Multimodal Minimum-Dimension Guardrails](./KN-AI-002-reasoning-effort-and-multimodal-dimension-guardrails.md) |
