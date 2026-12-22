# AGENTS.md — {{PROJECT_NAME}} Onboarding Entry

> Read this file first upon taking over, follow the documentation map for key facts, and run the Initial Read-Only Inspection before making any edits. This file loads into every session—keep only high-frequency redlines and navigation pointers here (log daily lessons in `PROJECT_MEMORY.md`), and prefer condensing/pruning stale lines over unbounded appending.

## 1. 3-Minute Project Overview & North Star Compass

- **Core North Star (Sole Core Value)**: {{ONE_LINE_PURPOSE}}
- **Persistent Non-Goals (Directions to Resist)**: {{PERSISTENT_NON_GOALS}}
- **Trade-off Priority (Tie-Breaker Order)**: {{TRADEOFF_PRIORITY}}
- **Scale Tier**: `Tier {{TIER}}` (`S` / `M` / `L`)
- **Environments & Topology**: {{ENVIRONMENTS_AND_TOPOLOGY}}
- **Tech Stack**: {{TECH_STACK}}
- **Decision Owner**: {{OWNER}}

## 2. Documentation Map

| What you need | Where to look |
|---|---|
| Onboarding entry & engineering redlines | `AGENTS.md` (this file) |
| Current business rules, architecture decisions & lessons | `PROJECT_MEMORY.md` |
| Current runtime baseline, pending decisions, risks & **Session Handoff Block** | `PROJECT_STATE.md` |
| Major One-Way Door technical decisions | `docs/adr/` |
| Local secrets & credentials (**NEVER commit**) | `SECRETS.local.md` (already in `.gitignore`) |

## 3. Non-Negotiable Engineering Redlines

1. **Credential Isolation**: Store passwords, tokens, cookies, and connection strings only in `SECRETS.local.md` or environment variables; never write them into the repo, logs, or chat replies.
2. **Shared Infrastructure Boundaries**: {{SHARED_INFRA_BOUNDARIES}}
3. **Modification & Verification Discipline**: Verify blast radius before editing; new fixes must fail on the old build/code first, never fake runtime tests via source-code regex matching; run targeted checks on routine commits and full regression on final build artifacts before release.
4. **Separated Authorization**: `commit`, `push`, deploy, restart, schema migration, and production data writes each require separate authorization and real post-action readback.

## 4. Standard Change & Release Workflow

1. Align with the North Star Compass and clarify task requirements & `Non-Goals` (prune over-engineering that hits Persistent Non-Goals upfront; confirm ambiguities before coding);
2. Implement targeted changes and run affected-module checks on the latest build (+ `ai-cto gate --stage delivery`);
3. Before production release, build final artifacts and run the full regression suite: `{{TEST_COMMAND}}`;
4. Perform atomic deployment and 4-item post-deploy readback (new PID, artifact hash, health endpoint, zero new error logs): `{{DEPLOY_COMMAND}}`.

## 5. Initial Read-Only Inspection

```bash
git status -sb
# Run read-only health check and status verification
```
