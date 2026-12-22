> **Language / 语言**: [简体中文](../04-ONBOARDING_AND_OPS.md) | English

# 04 · Existing Project Onboarding, Ops & Portfolio Governance

> Goal: Understand any existing codebase's true architecture, runtime baseline, and hidden landmines within 10 minutes without disturbing uncommitted user state, and turn production lessons into cross-project compounding assets.

## 1. Read-Only Onboarding SOP

When asked to "take over / audit / optimize an existing project", execute these 3 steps before touching code (**`Code Change Authorization: NO` until onboarding finishes**):

### Step 1: Read-Only Scan & Dirty-Site Protection
1. **Never clean user state**: Never `reset`, `stash`, or delete uncommitted changes, untracked files, or temp test dirs.
2. **Run Deterministic Probe**:
   ```bash
   node <AI_CTO_SYSTEM_ROOT>/bin/ai-cto.mjs inspect <target-dir> --top 10
   ```
   Capture real tech stack, monolith hotspots, sensitive files/secret patterns, test/deploy entrypoints, and governance doc staleness.

### Step 2: 4-Category Fact Grading
Read entry docs, core routes, schema, and deploy scripts; classify findings strictly into:
- **Verified Facts**: Confirmed directly from disk files, Git history, or read-only command output;
- **Code Inferences**: Reasonable inferences from source code (marked pending runtime verification);
- **Unknown (`UNKNOWN`)**: Areas lacking docs or runtime evidence (never fabricate history);
- **Deferred (`WONT_FIX_FOR_NOW`)**: Legacy items the maintainer explicitly chose not to fix now.

### Step 3: Non-Destructive Governance Scaffolding (After Approval)
Run `init` (never overwrites existing files):
```bash
node <AI_CTO_SYSTEM_ROOT>/bin/ai-cto.mjs init <target-dir> --tier <S|M|L> --lang en
```
Populate with user confirmation: `AGENTS.md` (with the top **3-line North Star Compass**—Core North Star, Persistent Non-Goals, and Trade-off Priority—so every new session loads directional alignment automatically without adding a separate `VISION.md` file), `PROJECT_STATE.md` (with top **Session Handoff Block**; `Tier M/L`), `PROJECT_MEMORY.md` (`Tier M/L`), and local `.gitignore`d `SECRETS.local.md`.
- **Entry-Doc Anti-Bloat Rule**: `AGENTS.md` / `CLAUDE.md` load into every session, so keep only high-frequency redlines and navigation pointers there (log daily domain decisions and postmortems in on-demand `PROJECT_MEMORY.md`); edit entry docs only when existing facts become inaccurate, preferring rewriting/pruning stale entries over unbounded appending.

## 2. Session Handoff & Production Incident Postmortem

- **Session Handoff Checkpoint**: Before ending a long session or switching hosts (Codex ↔ Antigravity), overwrite the top Session Handoff Block in `PROJECT_STATE.md` (`AGENTS.md` for `Tier S`) and run `node <AI_CTO_SYSTEM_ROOT>/bin/ai-cto.mjs gate <target-dir> --stage handoff`. Re-verify against disk on resume.
- **Incident Response Order**: Assess blast radius & stop bleeding (restore or atomic rollback first) → preserve logs → root-cause analysis → add regression test **that fails on the pre-fix build** → permanent fix → log lesson in `PROJECT_MEMORY.md`.

## 3. Cross-Project Lesson Extraction & Portfolio Governance

- **Proactive Lesson Capture & Human-Review Miss Calibration**: Keep routine CRUD/copy work noise-free. Whenever resolving a multi-turn counter-intuitive root-cause bug, infra/3rd-party pitfall, production rollback, user workflow correction, or **whenever human review/acceptance catches a real defect missed by AI self-review/gates**, immediately calibrate that rule back into project `PROJECT_MEMORY.md` (or concise `AGENTS.md` redlines if repo-wide), and proactively summarize a 1-line sanitized lesson at the end of the delivery reply asking: `💡 Cross-project lesson spotted: [1-line root cause & safeguard]. Save to global knowledge_base/? (Reply "save" to store, or ignore to skip)`—letting human reviewers step back to high-risk calls once calibrated.
- **Batch Sanitized Extraction (`distill` Fallback)**: At milestones, postmortems, or periodic reviews, run `node <AI_CTO_SYSTEM_ROOT>/bin/ai-cto.mjs distill <target-dir> --lang en` to extract sanitized draft rules, then promote approved cards into **both** [knowledge_base/](../../knowledge_base/README.md) (`zh-CN`) and [knowledge_base/en/](../../knowledge_base/en/README.md) (`en`) (`CANDIDATE` → `VERIFIED` after 2+ independent projects).
- **4-Tier Self-Evolution Boundary**: ① Target-project `PROJECT_STATE / MEMORY` auto-updates in-workspace; ② Global `knowledge_base/` (`<=20` logical cards) and `User Brain` are proactively drafted by AI and written only on explicit human approval; ③ `bin/ai-cto.mjs` probe code changes only on real miss/false-positive cases with control-group falsification (capped at 4 subcommands); ④ Core safety redlines, separated authorization, and `AI_CTO_MODE: OFF` are frozen constitution—**strictly off-limits to AI self-modification**.
- **Portfolio Priority Baselines**: Prioritize ① shared server/DB contention & disk `<10%` risks; ② live production blockers & expired credentials; ③ high-leverage shared base extraction.

## 4. First-Principles Anti-Entropy Refactoring SOP (`L4` System Optimization Only)

Triggered ONLY when a legacy system is heavily bloated and the user explicitly requests a holistic audit/refactor (never during routine `L1/L2` work):
1. **Read-Only Empirical Inventory** (no fabricated metrics);
2. **Lock Invariants** (core functionality, quality gates, and stability must not degrade);
3. **Subtraction List** (`Eliminate / Merge / Replace`);
4. **Multi-Option Proposal (Do Not Execute Yet)** with rationale, expected gains, risks, and verification methods;
5. **Git Tag Rollback Anchor + Phased Authorization**.
