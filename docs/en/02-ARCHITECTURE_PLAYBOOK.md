> **Language / 语言**: [简体中文](../02-ARCHITECTURE_PLAYBOOK.md) | English

# 02 · Tiered Architecture Playbook (Tier S / M / L)

> Core Principle: Architecture complexity must match real system scale and risk. Run `node <AI_CTO_SYSTEM_ROOT>/bin/ai-cto.mjs inspect <target-dir>` first for objective scale, hotspot, and redline baselines, then apply the minimum sufficient design depth.

## 1. Three-Tier Architecture Standards

| Tier | Typical Scale & Context | Minimum Required Architecture Artifacts (Zero Over-Engineering) |
|---|---|---|
| **Tier S (Lean)** | `< 2,000` prod source LOC; internal read-only dashboards, single-purpose automation scripts, CLI tools, early prototypes | **1-Page Baseline** (in `AGENTS.md`): ① data sources & read/write boundaries; ② credential locations (`.env` / `SECRETS.local.md`); ③ run entrypoint & 1-command rollback. |
| **Tier M (Standard)** | `2,000–20,000` prod source LOC; full-stack business apps, desktop apps, multi-step AI workflow pipelines | **Module & Data Baseline**: ① domain logic decoupled from HTTP/ORM/IM adapters; ② core schema & replayable migrations; ③ external timeout/retry/idempotency/failure-alerting; ④ single-file bloat control; ⑤ E2E test & deploy topology. |
| **Tier L (Core / High-Risk)** | `> 20,000` prod source LOC, OR **financial accounting/inventory lots, strict multi-role RBAC, prod-only single environment without Staging, complex multi-agent orchestration** | **All Tier M items plus**: ① concurrency locks & period-close/financial re-entrancy invariants; ② isolated real-DB rollback transaction test strategy; ③ off-site backup & verified restore drill SOP; ④ AI evaluation baseline (accuracy, hallucination isolation, token budget, latency ceiling). |

## 2. Universal Engineering Architecture Redlines (All Tiers)

### 2.1 Data Model & Migration Safety
- **Deterministic Unique-Key Pagination**: Every paginated list query MUST append a unique stable tie-breaker key in `orderBy` (e.g., `createdAt DESC, id DESC`); never paginate solely on non-unique dates or status fields.
- **Replayable Migrations**: Every migration must replay cleanly from scratch on an empty DB (e.g., `DROP FOREIGN KEY` before dropping indexed columns). If production already has migration drift, never run blind auto `migrate deploy`—codify controlled manual migration steps in `AGENTS.md`.

### 2.2 Module Coupling & Monolith Thresholds
- Source files **`> 1,500` lines** (`WARN` in `inspect`): extract new features into separate modules instead of piling responsibilities into the same file.
- Source files **`> 3,000` lines** (`CRITICAL` in `inspect`): freeze structural growth; before any state/core edit, globally search all callers and shared-state side effects, and run full-chain regression afterward.

### 2.3 External Integrations & AI Capability Boundaries
- **Irreversible Action Isolation**: Outbound message cards, low-code table-write workflows, and financial/inventory writes MUST use recipient sandboxes or read-only isolation in dev—never click "Debug/Run" on live write-back workflows.
- **Advisory AI vs Human Authority**: AI extraction, matching, scoring, or summarization outputs default to Advisory suggestions/warnings only—never let AI bypass deterministic checks or human confirmation to permanently merge records or mutate production.
- **Swappable Adapters**: Wrap LLM providers and IM/table clients in isolated Adapter layers rather than coupling domain logic to a single vendor SDK.

### 2.4 Shared Infrastructure Isolation
- When multiple projects share a cloud VM or DB container, `AGENTS.md` must explicitly declare this project's dedicated directory, service name, port, DB name, and untouchable boundaries—never recreate shared containers or alter sibling project configs.
