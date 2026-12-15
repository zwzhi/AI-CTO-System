> **Language / 语言**: [简体中文](../03-QUALITY_AND_DELIVERY.md) | English

# 03 · Falsification QA & Atomic Release Discipline

> Iron Rule: **Passing syntax checks or type-checking NEVER equals working software.** Every change must pass real-path falsification before delivery; every production release must support atomic rollback and complete 4-item post-deploy readback.

## 1. Four-Step Falsification Loop

### Step 1: Control-Group Falsification
- When fixing a bug or adding regression assertions, **run the new test/script against the unmodified old code or old build first** and observe it fail as expected.
- Only a "fails on old build, passes on new build" test proves it exercises the true root cause rather than an always-true vacuous assertion.

### Step 2: Real-Path Execution
- **Backend / Data Changes**: Execute API calls inside a real database transaction ending in `ROLLBACK` (zero leftover data); never rely solely on mocks or type checks to claim SQL/ORM correctness.
- **Frontend / UI Changes**: Drive complete user flows in a real headless browser (e.g., Playwright), verifying real network responses, scroll-position preservation on silent refresh, and zero mobile viewport overflow.
- **AI Feature Changes**: Run fixed evaluation sets checking output structure, explicit failure alerting (never mark batch `401`/timeout as success), token cost, and hallucination guardrails.

### Step 3: Final-Artifact Re-verification
- Compilers (e.g., `tsc`) preserve comments and any edit changes output artifacts and hashes. **After ANY source edit (even a 1-line comment), rebuild and re-run full regression on the final build artifacts**—never tweak a line post-test and ship directly.

### Step 4: Static Gate Check
- Run `node <AI_CTO_SYSTEM_ROOT>/bin/ai-cto.mjs gate <target-dir> --stage delivery` to block tracked `.env`, hardcoded secrets, and unresolved conflict markers (`STATIC_GATE_ONLY` complements but never replaces runtime tests).

## 1.5 Minimal Clean Subagent Review Packet & Isolation Honesty (L3/L4)
- **5-Item Clean Input Packet (No Parent Conversation History)**: When dispatching an `L3/L4` independent reviewer subagent, never copy full parent chat reasoning into its context (prevents anchoring bias and token waste). Pass only ① task goal & edit scope, ② concrete `git diff` or planned edits, ③ statically coupled files, ④ target `AGENTS.md` / relevant `ADR` redlines, and ⑤ unverified items.
- **Single-Round Batch Clustering (No Interleaved Review-and-Edit)**: Enforce the 1-round P0 cap (data corruption, security leaks, irreversible prod blockers only), deduplicate and cluster findings by root cause before editing; any subsequent code edit invalidates the prior review packet and test evidence, requiring re-verification on final artifacts.
- **Honest Read-Only Isolation Labeling**: Label as `system-readonly` only when the subagent sandbox physically blocks writes; when read-only relies solely on prompt instructions, label honestly as `logical-readonly`, and never present main-agent self-checks as an independent review.

## 2. Atomic Rollback Release & 4-Item Post-Deploy Readback

### 2.1 Pre-Release Checks
1. **Disk Circuit Breaker**: Run `df -h` on the target host; abort and report immediately if free space is `< 10%`.
2. **Schedule Window Avoidance**: Check cron/push schedules (e.g., top/half-hour batch windows) to avoid missing or duplicating scheduled jobs during restart.
3. **No In-Place Overwrite**: Upload locally tested build artifacts to a staging directory and perform an **atomic directory swap** preserving `dist.old` / `releases/previous` for `<10s` rollback.

### 2.2 Mandatory 4-Item Post-Deploy Readback (Never "Assume Success")
1. **Process PID**: Verify the service is `active` and its **PID/start time actually rotated** (prevents "deploy script finished while old process stayed alive").
2. **Artifact Hash Parity**: Verify MD5/SHA-256 hashes of live runtime artifacts match the locally tested build.
3. **Health & Read-Only Probe**: Call health endpoints and key read-only routes (cleaning up any temporary test session with zero residue).
4. **Logs & Side Effects**: Inspect post-restart logs for new errors and confirm external push counters/schedules were not unexpectedly triggered.

## 3. Minimal Delivery Summary Contract
Every delivery report must honestly state three items: ① **What changed** (files/build summary); ② **How it was verified** (real pass/fail counts & control-group evidence); ③ **What remains unverified & residual risks**.
