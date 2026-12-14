# AI CTO System Selective Absorption and Thin Plugin Implementation Plan

> **For agentic workers:** Implement this plan task-by-task in the isolated worktree. Keep the existing repository as the only authority and verify every contract or packaging change.

**Goal:** Absorb four low-complexity mechanisms from the reviewed external assistant and publish AI CTO System as a thin, privacy-safe Codex Plugin without adding a second Runtime.

**Architecture:** Extend existing feedback, routing and Self Evolution documentation contracts; add one root `.codex-plugin/plugin.json`; build a whitelist Plugin staging package containing the generic AI CTO Skill and governance references. Do not add Hooks, Apps, MCP, external Providers, a second Runtime, or personal memory to the Plugin.

**Tech Stack:** Markdown contracts, JSON manifest, PowerShell package builder, existing PowerShell Skill tests, existing TypeScript/Node.js 24 regression suite and the Codex Plugin validator.

---

### Task 1: Add failing tests for the four absorbed contract mechanisms

**Files:** Create `tests/ai-cto-selective-absorption.test.ps1`.

- [ ] Write a PowerShell test with local `Assert-Contains` and `Assert-True` helpers. Read the current feedback template, execution feedback standard, sync standard, Self Evolution architecture and Gateway Skill.
- [ ] Assert the presence of `Repository Fingerprint`, `Requested Model Policy`, `Runtime Model Evidence`, `Diagnostic Model Observation`, `Independent Task Count`, `Proposal Fingerprint`, `Primary Skill` and `Supporting Skill`.
- [ ] Run `powershell -NoProfile -ExecutionPolicy Bypass -File .\\tests\\ai-cto-selective-absorption.test.ps1`; expected result is FAIL because the fields are absent.
- [ ] Commit the RED test with `git add tests/ai-cto-selective-absorption.test.ps1` and `git commit -m "test: define selective absorption contracts"`.

### Task 2: Implement the four mechanism extensions in existing documents

**Files:** Modify `templates/PROJECT_USAGE_FEEDBACK_TEMPLATE.md`, `docs/governance/EXECUTION_FEEDBACK_RECORD_STANDARD.md`, `docs/governance/PROJECT_USAGE_FEEDBACK_SYNC_STANDARD.md`, `docs/evolution/SELF_EVOLUTION_ARCHITECTURE.md` and `skills/ai-cto-system/SKILL.md`; test `tests/ai-cto-selective-absorption.test.ps1`.

- [ ] Add repository identity fields and hashed/redacted task/session references to the existing Feedback contract.
- [ ] Add the three model evidence fields and require unavailable runtime facts to remain `NOT_CAPTURED` or `UNAVAILABLE`.
- [ ] Add independent task count, observation window and proposal fingerprint metadata; state that one case is an Observation and that proposal metadata does not change `executionAuthorization: NONE`.
- [ ] Add the soft routing rule: default one Primary Skill plus at most two Supporting Skills; extra skills require a unique-role explanation and are not blocked when necessary.
- [ ] Run `powershell -NoProfile -ExecutionPolicy Bypass -File .\\tests\\ai-cto-selective-absorption.test.ps1`; expected result is PASS.
- [ ] Commit with `git add templates/PROJECT_USAGE_FEEDBACK_TEMPLATE.md docs/governance/EXECUTION_FEEDBACK_RECORD_STANDARD.md docs/governance/PROJECT_USAGE_FEEDBACK_SYNC_STANDARD.md docs/evolution/SELF_EVOLUTION_ARCHITECTURE.md skills/ai-cto-system/SKILL.md tests/ai-cto-selective-absorption.test.ps1` and `git commit -m "docs: absorb evidence and routing safeguards"`.

### Task 3: Add failing tests for the thin Plugin boundary

**Files:** Create `tests/ai-cto-plugin-package.test.ps1`.

- [ ] Assert `.codex-plugin/plugin.json` and `scripts/build-ai-cto-plugin.ps1` exist.
- [ ] Assert the manifest has `name`, strict semantic `version`, `description`, `author.name`, `skills` and required interface fields, while omitting `hooks`, `apps` and `mcpServers`.
- [ ] Invoke the builder with a temporary output path and assert that the package includes the AI CTO Skill, Master Plan, V2 Document Index and Getting Started guide.
- [ ] Assert that personal memory, project records, feedback bodies, Runtime implementations, tests, Git metadata, worktrees, Superpowers history, Hooks, Apps, MCP and custom agents are absent.
- [ ] Run `powershell -NoProfile -ExecutionPolicy Bypass -File .\\tests\\ai-cto-plugin-package.test.ps1`; expected result is FAIL because the manifest and builder do not exist.
- [ ] Commit the RED test with `git add tests/ai-cto-plugin-package.test.ps1` and `git commit -m "test: define thin plugin package boundary"`.

### Task 4: Create the Plugin manifest and whitelist builder

**Files:** Create `.codex-plugin/plugin.json`, `scripts/build-ai-cto-plugin.ps1` and test `tests/ai-cto-plugin-package.test.ps1`.

- [ ] Create the manifest with plugin name `ai-cto-system`, release-candidate version `2.1.0`, the AI CTO description, author name `AI CTO System`, `skills: "./skills/"`, and the Productivity interface metadata. Do not declare Hooks, Apps or MCP.
- [ ] Implement the builder to resolve the repository root from its own location, stage only approved generic files, default the archive to the parent `dist` directory, refuse overwrite unless `-Force` is passed, print file count and SHA-256, and remove only its verified temporary staging directory.
- [ ] The whitelist includes `.codex-plugin`, `skills/ai-cto-system`, root README/SKILL, `docs/GETTING_STARTED.md`, generic governance/strategy/architecture/protocol/evaluation/research/design/development/testing/release/delivery/capability/knowledge/onboarding/maintenance/evolution docs, generic templates, `capabilities/README.md` and `evaluations/project_usage/README.md`.
- [ ] The exclusion list includes `memory`, `projects`, feedback bodies, `runtime`, `self-evolution`, `optimization-execution`, `tests`, `docs/superpowers`, `docs/DEVELOPMENT_PROGRESS.md`, personal external-project records, `.git`, `.worktrees`, `.superpowers`, caches, Hooks, Apps, MCP and custom agents.
- [ ] Run `powershell -NoProfile -ExecutionPolicy Bypass -File .\\tests\\ai-cto-plugin-package.test.ps1`; expected result is PASS.
- [ ] Commit with `git add .codex-plugin/plugin.json scripts/build-ai-cto-plugin.ps1 tests/ai-cto-plugin-package.test.ps1` and `git commit -m "feat: add thin ai cto plugin package"`.

### Task 5: Synchronize governance and user documentation

**Files:** Modify `README.md`, `docs/GETTING_STARTED.md`, `docs/architecture/AI_CTO_V2_DOCUMENT_INDEX.md`, `docs/strategy/AI_CTO_SYSTEM_MASTER_PLAN.md`, `docs/architecture/MODULE_REGISTRY.md`, `DEVELOPMENT_PROGRESS.md`, `memory/project_memory/AI_CTO_SYSTEM_PROJECT_MEMORY.md` and `docs/adr/ADR-0034-AI-CTO-THIN-PLUGIN-PACKAGING.md`.

- [ ] Record the four safeguards as extensions of existing modules; state that no new Phase or Module was added and Execution Authorization remains `NONE`.
- [ ] Add Plugin local import/install guidance, retain the Portable Skill Gateway fallback, and state that Codex surface and Workspace availability may require one-time enablement.
- [ ] Document that shared Plugin artifacts exclude User Brain, creator Project Memory, project feedback bodies, Secrets, Git metadata, worktrees and caches.
- [ ] Run `git diff --check` and targeted `rg` checks for the four safeguards, Plugin metadata, `AI_CTO_MODE: OFF` and `Execution Authorization: NONE`.
- [ ] Commit with `git add README.md docs/GETTING_STARTED.md docs/architecture/AI_CTO_V2_DOCUMENT_INDEX.md docs/strategy/AI_CTO_SYSTEM_MASTER_PLAN.md docs/architecture/MODULE_REGISTRY.md DEVELOPMENT_PROGRESS.md memory/project_memory/AI_CTO_SYSTEM_PROJECT_MEMORY.md docs/adr/ADR-0034-AI-CTO-THIN-PLUGIN-PACKAGING.md` and `git commit -m "docs: synchronize plugin governance entry points"`.

### Task 6: Final validation and release readiness

**Files:** Validate all changed files and the generated archive outside the repository.

- [ ] Run the three existing Skill tests plus the two new tests.
- [ ] Run `npm.cmd test`; expected result is at least 212 passing tests and zero failures.
- [ ] Run `powershell -NoProfile -ExecutionPolicy Bypass -File .\\scripts\\build-ai-cto-plugin.ps1`, extract the sibling ZIP, run the Plugin validator, inspect links and confirm private and forbidden paths are absent.
- [ ] Run `git diff --check`, confirm `git status --porcelain` is empty, confirm Runtime/Agent/Capability code is unchanged and confirm external Codex status remains `ABSENT / PROHIBITED / NONE`.
- [ ] Create local tag `v2.1.0-ai-cto-plugin` only after all checks pass. Do not push or merge until Plugin installation and Fresh Session discovery are reviewed.

## Completion Gate

Complete only when the four safeguards, manifest, whitelist builder, archive validation, privacy scan, existing regression, installation checks and Fresh Session evidence are aligned. Any failed or unavailable check remains `NOT_READY` or `NOT_CAPTURED`; never promote it to a successful release claim.
