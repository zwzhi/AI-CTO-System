> **Language / 语言**: [简体中文](../01-TECH_DECISION_AND_FRAMING.md) | English

# 01 · Tech Decision Framing, 3-Option Trade-offs & Pre-Mortem

> Goal: Before writing a single line of business code, replace months of rework with 15 minutes of high-leverage architectural judgment. Consolidates Idea Intake, OSS Research, Build vs Buy, and Approval Gates.

## 1. Step 1: Problem Backtracking & First-Principles Subtraction

When receiving a new project or major feature idea, explicitly answer:

1. **Real Business Bottleneck**: Users often propose a "solution" (e.g., "build a multi-agent orchestration platform"); trace back to the real bottleneck (e.g., "manual weekly aggregation takes 2 hours and misses items").
2. **Explicit Non-Goals & Long-Term North Star Boundaries**: Distinguish **v1 Non-Goals** (e.g., no multi-tenancy, no complex admin UI, no automated production DB writes) from **Persistent Non-Goals** (over-engineering directions the project must permanently resist), and define the project's **Trade-off Priority (Tie-Breaker Order)** to form its 3-line North Star Compass.
3. **Workspace Reuse Check**: Inspect existing scripts, foundations, or pitfalls in the workspace (see [knowledge_base/en/README.md](../../knowledge_base/en/README.md)).
4. **First-Principles Subtraction (`Eliminate → Merge → Replace`)**:
   - **Eliminate**: Which steps, tables, or UI pages can be dropped altogether?
   - **Merge**: Which flows or states can reuse existing foundations and a single source of truth?
   - **Replace**: Where can off-the-shelf SaaS, spreadsheets/Bitable, proven open-source components, or 30 lines of deterministic scripts replace custom code or LLM guesswork?

## 2. Step 2: 3-Option Trade-off Matrix (10x Lean vs Verified OSS vs Minimal Custom)

Never present only a custom-build option, and never invent three custom variants without checking open source. Compare all three paths side by side, stating the **cost of not choosing an option** and the **minimum verification experiment**:

| Evaluation Dimension | Option A: 10x Lean Breakthrough | Option B: Verified Open-Source Adaptation | Option C: Minimal Custom Architecture |
|---|---|---|---|
| **Core Approach** | If LOC & timeline had to be cut by 80–90% with equal quality & stability: how to achieve it via no-code/Bitable/lean scripts | **Mandatory live ecosystem search first**; name concrete OSS repos, license/maturity, and customization boundary | Minimal, tightly bounded custom build for core domain rules |
| **v1 Delivery Lead Time** | Days | Weeks | Several weeks+ |
| **Long-Term Ops & Coupling** | Bound by platform quotas & API changes | Upstream upgrades & black-box debugging cost | Full code control, self-owned QA/deploy/security |
| **Data Sovereignty & Exit Cost** | Low–Medium (vendor lock-in risk) | Medium | High sovereignty, low lock-in |
| **Key Assumptions & Fit** | Simple logic, no strict transactions or complex ACL | High overlap with OSS core data model | Complex accounting/domain rules or private security redlines |
| **Minimum Falsification Check** | Build minimal sandbox prototype to test limits | Pull/inspect OSS repo compatibility & gaps | Minimal vertical slice + control-group falsification test |

> **Zero Fabricated Metrics**: All baseline numbers must come from real disk/log inspection; expected benefits must state qualitative mechanisms or measurable metrics—never invent unsubstantiated percentage forecasts.

## 3. Step 3: One-Way vs Two-Way Doors

| Decision Type | Definition & Examples | Governance Action |
|---|---|---|
| **One-Way Door** | Hard or costly to reverse once shipped: core DB schema & primary keys, auth/RBAC model, shared server/DB placement, paid or irreversible external notification APIs, public contracts | **Must create an [ADR](../../templates/en/ADR_TEMPLATE.md)** listing exit strategy & rollback cost, and obtain **explicit human sign-off** before implementing |
| **Two-Way Door** | Locally reversible and easy to swap: UI layout details, internal helper naming, local component splits, non-critical read-only query tuning | Document brief rationale and move fast without heavy ADR paperwork |

## 4. Step 4: Pre-Mortem & Ready-for-Architecture Gate

Assume the system **suffered a severe production incident or was abandoned 3 months after launch**; list the **Top 3 most likely failure modes** and upfront safeguards:

1. **e.g. "Batch job hits upstream 401/timeout yet logs success"** → Safeguard: Fail loudly on zero output or full-batch error; prohibit silent success.
2. **e.g. "Shared host disk fills up with logs and freezes co-located services"** → Safeguard: Configure log rotation and enforce `<10%` free-disk deployment circuit breaker.
3. **e.g. "AI extraction/matching hallucinates and mutates or broadcasts prod data"** → Safeguard: Restrict AI outputs to Advisory suggestions/warnings; require deterministic validation or human confirmation for irreversible writes/sends.

### Ready-for-Architecture Criteria

- Problem & `Non-Goals` are clear; 3 options compared with a chosen primary path; all One-Way Doors identified; Top 3 Pre-Mortem risks have concrete safeguards; user explicitly confirms kickoff, locking the **3-line North Star Compass (Core North Star / Persistent Non-Goals / Trade-off Priority)** into the top of the project's `AGENTS.md`.
