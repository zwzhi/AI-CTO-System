> **Language / 语言**: [简体中文](./README.md) | English

<p align="left">
  <img src="./assets/logo.png" width="88" height="88" alt="AI CTO System Logo" />
</p>

# AI CTO System

[![CI](https://github.com/zwzhi/AI-CTO-System/actions/workflows/ci.yml/badge.svg)](https://github.com/zwzhi/AI-CTO-System/actions/workflows/ci.yml)
[![npm](https://img.shields.io/npm/v/ai-cto-system?color=cb3837&logo=npm)](https://www.npmjs.com/package/ai-cto-system)
[![Release](https://img.shields.io/github/v/release/zwzhi/AI-CTO-System?color=blue)](https://github.com/zwzhi/AI-CTO-System/releases)
[![License](https://img.shields.io/badge/License-Apache_2.0-green.svg)](./LICENSE)
[![Node.js](https://img.shields.io/badge/Node.js-%3E%3D22-339933)](./package.json)

> **Give your AI coding agent an on-site Principal Architect & Quality Gatekeeper** — covering **first-principles tech framing, North Star anti-drift alignment, tiered architecture control, codebase health probing, 3-layer project memory, falsification QA, atomic deployment, and legacy onboarding**, natively built for **Antigravity (AGY) / Claude Code / Cursor / Codex / ZCode / WorkBuddy / Doubao (豆包)** with zero third-party runtime dependencies (`v3.6.0`).

**Dual-Plane Architecture ([ADR-0001](./docs/en/adr/ADR-0001-GOVERNANCE-HOST-SEPARATION.md))**: `AI-CTO-System` is the **Governance, Architecture Decision & Deterministic Probe Plane**; your host agent (Antigravity / Claude Code / Cursor / Codex / ZCode / WorkBuddy / Doubao) is the **Execution Plane** handling model inference, file I/O, shell execution, subagents, and browser testing. No background daemon, no second runtime state machine.

---

## Architecture at a Glance

```mermaid
flowchart TD
    U["User Request"] --> G["Thin Gateway SKILL.md: Opt-out First (AI_CTO_MODE: OFF) + L0-L4 Blast-Radius Router"]
    G --> L0["L0 Ordinary Q&A: Zero Governance Overhead"]
    G --> L12["L1-L2 Local Tweaks / Routine Dev: Fast-Lane Delivery with Project State/Memory"]
    G --> L34["L3-L4 Framing / High-Coupling Edits / Takeover / Prod Release"]

    L34 --> P["5 Cognitive Playbooks (docs/en/00-04): Subtraction / 3-Option Matrix / Pre-Mortem / Tiered Design"]
    L34 --> C["4 Deterministic CLI Probes (bin/ai-cto.mjs): inspect / init / gate / distill"]
    L34 --> M["3-Layer Memory & Docs: Project 4-Kit + ADR / Knowledge Base / User Brain"]

    P --> D["Governed Delivery: 1-Round Adversarial Review & 3-Way Triage -> Control-Group & Real-Path QA -> Two-Tier Artifact Checks -> Separated-Auth Release & 4-Item Readback"]
    C --> D
    M --> D
    D --> K["Compounding Loop: Proactive Capture + distill -> knowledge_base Cross-Project Reuse"]
```

---

## Why AI CTO System? (Fixing the 4 Pain Points of AI Coding)

AI coding feels effortless for the first three days—and breaks down in week three once your app hits real databases, production hosts, and tens of thousands of lines of code:

1. **Too Obedient, Never Pushes Back**: AI gladly scaffolds a full-stack app when a spreadsheet/Bitable or proven open-source tool would solve it in half a day, leaving long-term maintenance debt.
2. **Fixes A, Breaks B & Leaks Secrets**: Core files bloat into 5,000-line monoliths where tunnel-vision edits cause regressions—or `.env` files, weak passwords, and `.sql` backups slip into Git.
3. **"Fixed" on Paper Only**: AI declares victory after a type check or mocked unit test passes, even when assertions are vacuous or the old server process never restarted.
4. **Amnesia Across Windows & Tools**: Open a new chat or switch agents, and every server boundary, domain invariant, and hard-won lesson vanishes.

---

## Seven Core Functional Pillars

### 1. Implicit Intervention & `L0–L4` Velocity Guardrails (ABS Braking)
See [Thin Gateway](./skills/ai-cto-system/SKILL.md) and [00 · Constitution & Routing](./docs/en/00-CONSTITUTION_AND_ROUTING.md):
- **Auto-Intervention & Instant Opt-Out**: Automatically activates on framing, takeover, architecture, or release tasks; say `AI_CTO_MODE: OFF`, `普通模式处理`, `不要使用 AI CTO System`, or `本次禁用 AI CTO Skill` anytime to opt out (`AI_CTO_MODE: ON` re-enables).
- **Route by Blast Radius, Not File Size Alone**: Practical litmus test—*"Would you have asked a teammate to review this?"* Copy, styling, and isolated read-only tweaks inside `>3,000`-line files stay on the `L1/L2` fast lane; **One-Pass Cap** limits `L3` independent subagent review to **1 round** (pre-implementation for unapproved schema/contracts, or pre-delivery against explicit intent + real `git diff`, triaged into `no-op / auto-fix / ask-user`); verification decouples local targeted checks from pre-release full regression; local edit-test-fix loops run uninterrupted.

### 2. First-Principles Framing, Verified OSS Comparison & Pre-Mortem
See [01 · Tech Decision Framing](./docs/en/01-TECH_DECISION_AND_FRAMING.md):
- **Subtraction Funnel (`Eliminate → Merge → Replace`) & North Star Alignment**: Cut unnecessary flows/pages, merge into existing workspace foundations, or replace custom code with off-the-shelf/OSS tools before coding, and lock the project's **3-line North Star Compass** (Core North Star / Persistent Non-Goals / Trade-off Priority) into the top of `AGENTS.md` upon kickoff.
- **3-Option Trade-off Matrix**: Always compare **Option A (10x Lean Breakthrough) / Option B (Verified Open-Source Adaptation via live search) / Option C (Minimal Custom Build)** with exit costs and minimum falsification checks—zero fabricated ROI percentages.
- **One-Way Doors & Pre-Mortem**: Require an [ADR](./templates/en/ADR_TEMPLATE.md) + human approval for irreversible choices, and derive Top 3 failure modes 3 months post-launch upfront.

### 3. `Tier S / M / L` Architecture Control & Engineering Redlines
See [02 · Tiered Architecture Playbook](./docs/en/02-ARCHITECTURE_PLAYBOOK.md) and [ADR-0002](./docs/en/adr/ADR-0002-TIERED-EVIDENCE-DRIVEN-CTO.md):
- Right-sized rigor for `Tier S (<2k prod LOC)`, `Tier M (2k–20k)`, and `Tier L (>20k or accounting/RBAC/prod-only/multi-agent)`;
- Enforces deterministic unique-key pagination, replayable migrations, `>1,500/3,000`-line monolith guards, irreversible action sandboxing, advisory AI isolation, and shared-host isolation.

### 4. Zero-Dependency Probe & Gate CLI (`bin/ai-cto.mjs`)
See [bin/ai-cto.mjs](./bin/ai-cto.mjs) and [ADR-0003](./docs/en/adr/ADR-0003-V3-DISTILLATION-AND-PROBE-CLI.md). Built purely on Node.js built-in modules (`--lang zh|en` supported):

| Command | Capability |
|---|---|
| `inspect <dir> [--json] [--top N]` | **1-Second Read-Only Audit**: Detects polyglot tech stacks, counts `prodSourceLines` to suggest `Tier S/M/L`, flags `>1500/3000`-line hotspots, catches Gitleaks-class API tokens (`sk-`/`ghp_`/`AKIA`), DB URI passwords, tracked `.env`/`.sql` backups (`[REDACTED]`), and checks governance freshness. |
| `init <dir> --tier <S\|M\|L> [--lang zh\|en] [--dry-run]` | **Non-Destructive Scaffolding**: `Tier S` creates `AGENTS.md`; `Tier M/L` add `PROJECT_STATE.md`, `PROJECT_MEMORY.md`, and `docs/adr/`; appends `.env`, `.env.local`, `SECRETS.local.md` to `.gitignore`. Never overwrites existing files. |
| `gate <dir> --stage <design\|delivery\|handoff>` | **Deterministic Gate (`0=PASS, 1=BLOCKED`)**: Blocks tracked secrets, merge conflict markers, `GATE_BLOCKER` tags, and missing, `>7d`, or `>=10`-commit stale handoff docs (`AGENTS.md` for `Tier S`, `PROJECT_STATE.md` for `Tier M/L`). |
| `distill <dir> [--lang zh\|en] [--json]` | **Sanitized Lesson Extractor**: Extracts bulleted & numbered rules from project memory and scrubs IPs, URLs, emails, user paths, and credentials into candidate cards. |

### 5. 3-Layer Documentation & Anti-Amnesia Memory System
- **Layer 1 · Single-Project Living Docs ([templates/en/](./templates/en/))**: `AGENTS.md` (with top **3-line North Star Compass**—Core North Star, Persistent Non-Goals, Trade-off Priority—auto-loaded on turn 1 without a separate `VISION.md`, plus 3-min map & redlines), `PROJECT_STATE.md` (runtime baseline, `WONT_FIX_FOR_NOW` list, and top **Session Handoff Block**), `PROJECT_MEMORY.md` (append-only rules & postmortems), `docs/adr/`, and `.gitignore`d `SECRETS.local.md`.
- **Layer 2 · Cross-Project Sanitized Knowledge Base ([knowledge_base/en/](./knowledge_base/en/README.md))**: 12 sanitized production cards (`9 VERIFIED` + `3 CANDIDATE`: [KN-QUAL-002](./knowledge_base/en/KN-QUAL-002-tarball-mtime-and-heuristic-cache.md), [KN-QUAL-003](./knowledge_base/en/KN-QUAL-003-vite-electron-stale-chunk-cleanup.md) & [KN-AI-002](./knowledge_base/en/KN-AI-002-reasoning-effort-and-multimodal-dimension-guardrails.md)) covering shared-host isolation, irreversible IM cards, Electron renderer/Node boundary isolation, unique-key pagination, prod-only DB rollback tx tests, control-group falsification & 4-item deploy readback, in-memory tarball `mtime=0` heuristic caching, Vite + Electron multi-entry `emptyOutDir` cleanup, zero-secret PII logs, Windows dual-shell compatibility, advisory AI / monolith edits, and reasoning-model proxy latency & multimodal pixel guardrails.
- **Layer 3 · Personal Engineering Brain (`memory/user_brain/` & [evaluations/project_usage/](./evaluations/project_usage/README.md))**: 5 user-profile files kept private during plugin packaging. Includes **Proactive Lesson Capture** (on non-trivial bug/incident fixes, AI summarizes a 1-line sanitized lesson and asks to save) under the **4-Tier Self-Evolution Boundary** (`<=20` logical cards; frozen safety constitution).

### 6. Falsification QA & Atomic Rollback Deployment
See [03 · Falsification QA & Release](./docs/en/03-QUALITY_AND_DELIVERY.md):
- **4-Step Falsification & Isolated Adversarial Review**: Fail on old build first → Real DB `ROLLBACK` tx / Playwright browser flows (no source-grep fake tests for runtime logic) → Two-tier artifact verification (targeted checks on local commits, full regression before release) → `ai-cto gate --stage delivery` + disposable `git worktree` isolation, intent + settled-decisions review packet, `no-op / auto-fix / ask-user` triage, and concise absent-reviewer summaries (honestly listing unverified checks & approved overrides).
- **Separated Authorization & 4-Item Post-Deploy Readback**: Separate confirmation for `commit / push / deploy / restart / migration / prod writes`; `<10%` disk circuit breaker; atomic dir swap; mandatory post-deploy verification of **new PID, artifact hash, health endpoint, and zero new error logs**.

### 7. Legacy Onboarding, Anti-Entropy Refactoring & Zero-Bloat Cap
See [04 · Onboarding & Ops](./docs/en/04-ONBOARDING_AND_OPS.md) and [AGENTS_EN.md](./AGENTS_EN.md):
- 10-minute read-only takeover with dirty-site protection, entry-doc anti-bloat discipline (`AGENTS.md` / `CLAUDE.md` prune-over-append), human-review miss calibration, `L4`-only First-Principles Anti-Entropy Refactoring SOP, and strict Pain-Triggered-Only repo freeze (`5` logical Playbooks, `4` CLI commands, `<=20` logical cards).

---

## 3-Minute Quick Start

> **Cross-Platform Installers**: Supports **Windows PowerShell** (`install-ai-cto-skill.ps1`) and **macOS / Linux Bash** (`install-ai-cto-skill.sh`), using zero-duplication symlinks/Junctions or provenance-bound thin plugins.

```powershell
# Windows PowerShell: install for all 7 hosts at once, or pick a specific host
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost all
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost workbuddy
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost doubao
```

```bash
# macOS / Linux Bash: install for all 7 hosts or a specific host
bash ./scripts/install-ai-cto-skill.sh --host all
```

> **Zero-Config GUI `.zip` Import (WorkBuddy & Doubao Desktop)**: Download the release `.zip` and drag it directly into WorkBuddy (Skills → Import Skill) or Doubao Desktop (Work-Task → My Skills → Upload Skill)—self-contained root `SKILL.md` resolves Playbooks and CLI automatically with zero env-var setup.

```bash
# Zero-install via npx (or after npm i -g ai-cto-system)
npx ai-cto-system inspect /path/to/project

node bin/ai-cto.mjs inspect /path/to/project
node bin/ai-cto.mjs init /path/to/project --tier M --lang en --with-claude-md
node bin/ai-cto.mjs gate /path/to/project --stage delivery
node bin/ai-cto.mjs distill /path/to/project --lang en
```

See [Getting Started (EN)](./docs/en/GETTING_STARTED.md) for full setup and chat trigger examples.

---

## Versioning & License

- **Current Sealed Version**: **`v3.6.0`** (expanded to **7-host native support**—adding **WorkBuddy** and **Doubao Desktop** provenance-verified real-directory installers, CI coverage, zero-config `.zip` self-contained path resolution, and Doubao pure-chat no-shell anti-fabrication guardrail; continuing the zero-bloat **3-line North Star Compass** embedded at the top of `AGENTS.md`, risk-placed 1-round adversarial review + `no-op / auto-fix / ask-user` triage, disposable `git worktree` isolation, intent + settled-decisions review packet, anti-source-grep fake test rule, two-tier targeted vs pre-release regression, absent-reviewer summaries with unverified/override honesty, entry-doc anti-bloat & human-review miss calibration, 12 sanitized production pitfall cards, `PROJECT_STATE.md` drift probes, OIDC provenance publishing, 8-hop Electron boundary probe, and full 7-host `zh-CN` / `en` parity).
- **Historical Archive**: `v2.1.2` full legacy governance docs & mock runtime preserved permanently via Git tag `v2.1.2`.
- **License**: [Apache License 2.0](./LICENSE).
