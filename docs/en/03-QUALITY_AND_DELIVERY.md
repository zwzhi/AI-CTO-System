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
- **No Source-Grep Fake Tests**: When testing runtime business logic (APIs, DB queries, state machines, UI), never write fake tests that merely open/read/grep/regex-match business implementation source code, function names, or AST shapes (dead code can match too), and never copy the implementation's own formula as the expected value. Invoke real executable interfaces and assert observable behavior against an independent oracle (reading file text is valid ONLY when the file itself is an owned public output, declarative config, or prompt/protocol contract).

### Step 3: Two-Tier Final-Artifact Re-verification
- Compilers (e.g., `tsc`) preserve comments and any edit invalidates prior test evidence, requiring a fresh rebuild. Decouple verification into two tiers to prevent test-pipeline gridlock:
  1. **Routine Coding & Local Commits / PRs**: Rebuild and run **targeted verification on affected modules + `ai-cto gate --stage delivery`**;
  2. **Pre-Deploy & Production Releases**: Rebuild and run the **full repository regression suite** on the final build artifacts—never tweak a line post-test and ship directly.

### Step 4: Static Gate Check
- Run `node <AI_CTO_SYSTEM_ROOT>/bin/ai-cto.mjs gate <target-dir> --stage delivery` to block tracked `.env`, hardcoded secrets, and unresolved conflict markers (`STATIC_GATE_ONLY` complements but never replaces runtime tests).

## 1.5 Independent Adversarial Review, Worktree Isolation & 3-Way Triage (L3/L4)
- **Disposable Git Worktree Isolation**: When the main working tree has unrelated uncommitted edits, a local dev server is active, or executing `L3/L4` high-risk validation/parallel work, prefer running edits, review, and tests inside a disposable `git worktree` so the active workspace stays untouched; clean up the temporary worktree immediately upon merge or termination.
- **Intent + Settled-Decisions Clean Packet & Adversarial Separation**: Trigger the single `L3/L4` independent review round where risk actually lands (pre-implementation for unapproved schema/contracts; pre-delivery against real `git diff` for settled designs). Never copy parent chat reasoning into the reviewer's context—pass only ① **original user intent + settled tradeoffs and explicit exclusions (prevents flagging deliberate choices as bugs)**, ② concrete `git diff` or planned edits, ③ statically coupled files, ④ target `AGENTS.md` (including its top 3-line North Star Compass: Core North Star, Persistent Non-Goals, and Trade-off Priority—catching working code that drifts into over-engineering or persistent Non-Goals) & relevant `ADR` redlines, and ⑤ unverified items. Prefer a **cross-model or adversarial reviewer stance** when the host supports it, and keep reviewer and fixer roles separate (a fix turn never certifies its own patch).
- **3-Way Triage (`no-op` / `auto-fix` / `ask-user`) & No Nitpick Dumps**: After single-round clustering, route findings into three buckets and **never dump verbose fragmented review comments onto the user**—① `no-op` (informational only, do not block); ② `auto-fix` (deterministic mechanical defects that preserve intent, such as missing null guards, type errors, or unsynced state docs: resolve and re-verify locally in the latest build without interrupting the user); ③ `ask-user` (challenges intent, alters product behavior, ambiguous scope, or out-of-bounds expansion: **never auto-resolve silently**—park for human judgment; once decided by the human, that ruling becomes top-priority fact for all later steps and may not be reversed).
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

## 3. Absent-Reviewer Delivery & PR Summary Contract
Whether delivering in chat or opening a team PR, write a concise summary an absent decision-maker can judge in 1 minute (never dump fragmented review comments): ① **Original intent, deliberate tradeoffs & change summary** (files/build); ② **Verified evidence** (real pass/fail counts, control-group outcome, and summary of mechanical issues auto-fixed locally); ③ **Unverified items, authorized overrides & sole human-decision risks**—environment/hardware-blocked checks (with explicit reason) or human-approved overrides over failing checks must be listed honestly and **never whitewashed as a clean full pass**.
