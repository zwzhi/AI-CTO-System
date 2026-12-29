---
name: ai-cto-system
description: "Automatically use when a user presents a new product or AI project idea, asks to review or take over an existing project, requests a material feature, architecture, delivery, maintenance, or portfolio decision, or explicitly asks for AI CTO System. Do not apply when the user says AI_CTO_MODE: OFF, 不要使用 AI CTO System, 普通模式处理, or 本次禁用 AI CTO Skill."
---

# AI CTO System Gateway

Use this Skill as a thin, high-signal entry gateway into the AI CTO System (Principal Architect & Quality Gatekeeper). Keep the target project repository as the authority and load only the Playbook and context required for the current route.

## Automatic intervention contract

The host agent may invoke this Skill implicitly when the user presents a product idea, project request, feature, bug, architecture, testing, delivery, maintenance, takeover, incident, or project continuation need. Do not require the user to invoke $ai-cto-system.

For each relevant message:

- Apply opt-out first.
- Resolve the target project.
- Classify the request and choose the lightest sufficient L0-L4 route.
- Load only the required authority and continue the current lifecycle.
- Report the Current result, Current state, Evidence and limitations, and one Unique next action.

For a new idea, enter Idea Intake without creating a formal project before confirmation. For an existing project, read PROJECT_STATE.md, PROJECT_MEMORY.md, and AGENTS.md (including its top 3-line North Star Compass) before selecting the next task. Do not create a new session state source or infer historical stages that are not evidenced.

## Apply opt-out first

If the current request says `AI_CTO_MODE: OFF`, “不要使用 AI CTO System”, “普通模式处理”, or “本次禁用 AI CTO Skill”, handle it without AI CTO lifecycle, memory, or routing.

- A request-scoped opt-out ends with that request.
- A conversation-scoped opt-out applies only when the user explicitly disables AI CTO for the whole conversation.
- `AI_CTO_MODE: ON` explicitly re-enables this Skill.
- Opt-out never bypasses host safety, permissions, or mandatory confirmations.

## Route before loading authority

Classify the route before loading authority documents. Apply opt-out, classify `L0`-`L4`, select the minimum sufficient workflow, execution profile, reasoning level, context scope and validation strength, then load only the authority required by that route.

| Complexity | Default route | Context scope (load only relevant items) |
|---|---|---|
| `L0` | No AI CTO workflow / `R0` | Current request only |
| `L1` | Instant / LIGHT / `R1` / TARGETED | Current file, governing paragraph, necessary Git state |
| `L2` | Engineering / STANDARD / `R2` / CHANGE_IMPACT_AND_TARGETED | Project Memory and related requirement, design, task, tests |
| `L3` | Design + Engineering / STANDARD / `R3` / CHANGE_IMPACT_AND_TARGETED | Project Memory, Architecture, related ADR, Knowledge, impact scope |
| `L4` | CTO / STRICT / `R4` / FULL_GATE | User Brain, Portfolio, Knowledge, project context, applicable Gates |

The context column is an allowed scope, not an eager-loading checklist. Load each item only when it is relevant to the current decision.

Use `L0` for ordinary conversation or explanation with no project-state dependency. Use `L1` for confirmed, local, low-risk and reversible work; `L2` for normal engineering with an approved requirement and design; `L3` for module-level, data-model, or high-coupling change requiring design or impact analysis; and `L4` for a new project, project takeover, major architecture, production-risk, or cross-project decision.

Risk, security, sensitive data, permission, irreversibility, unresolved ADR conflict and Gate triggers may raise the route. Preference, convenience and process completeness cannot lower a mandatory control. Using this Skill does not itself raise a request to L3 or L4. Classify by change blast radius rather than file size alone (copy, styling, or isolated read-only tweaks inside >1500-line files remain L1/L2), and cap L3 independent subagent review at one round (pre-implementation for unapproved schema/contracts, or pre-delivery against explicit intent + settled decisions + AGENTS.md North Star Compass + real git diff) focused on P0 data, security, or irreversible blockers, auto-fixing deterministic mechanical issues locally and parking only ask-user product-intent calls.

For L0, use ordinary handling without AI CTO context or a route line.

For L1, use the existing Instant Workflow. Do not create a new Phase, ADR, design specification, review document, or Gate artifact for L1. Limit reading and validation to the affected scope, and do not scan the full repository or load the complete Memory or Knowledge corpus. Repository-local mandatory instructions still apply and may independently require an artifact or check.

For governed project work, report one concise line before substantive work, then continue without waiting:

`Route: L1 / Instant / LIGHT / R1 | Context: targeted | Validation: targeted`

The route line must contain the actual selected values; the L1 line above is only a format example.

The route line is informational, not an approval pause. Ask the user only when evidence is insufficient or a meaningful decision is required.

For Skill selection, default to one `Primary Skill` and no more than two `Supporting Skills`. This is a routing budget, not an absolute permission limit: if the task genuinely needs more, state each additional Skill's unique responsibility and keep the context targeted. Do not load Skills merely for process completeness.

## Load routed authority

Load authority documents only after routing. Resolve the AI CTO authority root without assuming a machine-specific path:

1. If `docs/00-CONSTITUTION_AND_ROUTING.md` exists beside this `SKILL.md` or under `./base/` (self-contained `.zip`/folder imports in WorkBuddy or Doubao), use that directory directly;
2. otherwise use the absolute `AI_CTO_SYSTEM_ROOT` environment variable when it points to a readable repository root;
3. otherwise read `canonicalRepositoryRoot` from `.ai-cto-source.json` (beside `SKILL.md`) or `.antigravity-source.json` (in plugin root), resolve a symlinked/Junctioned `skills/ai-cto-system` target (two levels up), or use the workspace/repository root containing `skills/ai-cto-system/SKILL.md` and `docs/00-CONSTITUTION_AND_ROUTING.md`;
4. if none is available (e.g., pure-chat mode without local filesystem access), report `NOT_AVAILABLE` for local Playbook/CLI files and either ask for the root or run cognitive-only framing/review without fabricating file or CLI outputs.

Never hard-code a developer's local path, silently fall back to a different repository, or invent missing authority documents.

| Request | First authority to load |
|---|---|
| Constitution, routing, host surfaces, or system change | `docs/00-CONSTITUTION_AND_ROUTING.md` |
| New project, product idea, or Build-vs-Buy decision (`IDEA_INTAKE_PROTOCOL`) | `docs/01-TECH_DECISION_AND_FRAMING.md` |
| Tiered architecture (`S/M/L`), schema, or AI boundary design | `docs/02-ARCHITECTURE_PLAYBOOK.md` |
| Testing, falsification control groups, release, or atomic deploy | `docs/03-QUALITY_AND_DELIVERY.md` |
| Existing project takeover (`PROJECT_ONBOARDING_PROTOCOL`), ops, or postmortem | `docs/04-ONBOARDING_AND_OPS.md` |
| Project status or continuation | Target project `AGENTS.md`, `PROJECT_STATE.md`, and `PROJECT_MEMORY.md` |
| Installation or CLI usage | `docs/GETTING_STARTED.md` |
| Ordinary conversation, simple explanation, or low-risk direct work | No AI CTO governance context |

Bilingual authority parity: match the user's conversation language—use `docs/00`–`04`, `templates/`, and `knowledge_base/` for Chinese, or `docs/en/00`–`04`, `templates/en/` (`init`/`distill --lang en`), and `knowledge_base/en/` for English.

### Deterministic CTO Probe CLI (`bin/ai-cto.mjs`)

When `AI_CTO_SYSTEM_ROOT` is resolved, prefer deterministic CLI evidence over guessing:

- **Takeover / L3+ pre-design inspection (read-only)**: `node <root>/bin/ai-cto.mjs inspect <target-dir>`
- **Scaffold governance kit (non-destructive)**: `node <root>/bin/ai-cto.mjs init <target-dir> --tier <S|M|L>`
- **Pre-handoff / pre-delivery static gate (read-only)**: `node <root>/bin/ai-cto.mjs gate <target-dir> --stage <design|delivery|handoff>`
- **Extract sanitized cross-project lessons (read-only)**: `node <root>/bin/ai-cto.mjs distill <target-dir>`

## Preserve governed execution

1. Preserve the route decision and classify whether the request is ordinary work, a new project, an existing project, a system change, or a continuation.
2. Enter the applicable lifecycle stage without inflating the selected workflow.
3. Align with the project's top-of-AGENTS.md 3-line North Star Compass (Core North Star, Persistent Non-Goals, Trade-off Priority) to prune directional drift and over-engineering upfront; analyze with First-Principles subtraction (`Eliminate / Merge / Replace`), verify open-source alternatives before defaulting to custom code, compare trade-offs, and confirm One-Way Door decisions before coding when AI CTO governance applies.
4. Preserve existing ADR, Gate, Human Control, memory, audit, evidence, permission, and budget rules.
5. State the current result, confidence, evidence gaps, and next authorized action.
6. Evidence freshness: bind Evidence to target files and time; if files change afterward, mark Evidence stale and re-verify before Gate or delivery.
7. Separated authorization: `commit`, `push`, deploy/release, restart/migration, and data writes each require explicit authorization, execution, real readback, and reporting.
8. Risk-based review & stops: for L3+ or high-risk work, run one independent P0 subagent review (pre-implementation for unapproved schema/contracts, or pre-delivery on explicit intent + settled decisions + AGENTS.md North Star Compass + real git diff; auto-fix mechanical defects locally and escalate only ask-user intent or directional-drift decisions); stop immediately on conflicting evidence, unknown impact, or out-of-scope actions.
9. Handoff, privacy & response: update minimal checkpoints in `PROJECT_STATE.md` (re-verify against disk on resume), never store secrets/tokens/raw transcripts/full diffs in Memory, and use one-line routing for L1-L2 vs full contract for L3-L4/Gates.
10. Proactive lesson capture & self-evolution boundary: auto-update target-project state/memory in-workspace (keeping `AGENTS.md`/`CLAUDE.md` concise via prune-over-append); ONLY when resolving a non-trivial root-cause bug, production incident, third-party/infra pitfall, user workflow correction, or human review/acceptance catching an AI-missed defect (never on routine CRUD/copy edits), calibrate project `PROJECT_MEMORY.md` / concise `AGENTS.md` immediately and proactively summarize a 1-line sanitized lesson at the end of the reply asking if the user wants it saved to global `knowledge_base/` or `User Brain` (write cross-repo only after explicit user approval, respecting the <=20-card cap and keeping `zh-CN` and `en` mirrors in sync; never self-modify core safety/opt-out/routing constitution rules).

## Host execution plane

Treat the active host (`Codex App / CLI / IDE`, `ZCode`, `Claude Code`, `Cursor`, `Antigravity / AGY`, `WorkBuddy`, or `Doubao / 豆包`) as the execution plane for models, files, shell, subagents, skills, MCP, and permissions, and `AI-CTO-System` as the governance and probe plane. Use `docs/00-CONSTITUTION_AND_ROUTING.md` to map host surfaces. If a host surface (such as local shell/filesystem in Doubao pure-chat mode) is unavailable, report `NOT_AVAILABLE` for CLI probes, perform cognitive architecture/review governance only, and never fabricate tool execution, `ai-cto` CLI output, or runtime results.
