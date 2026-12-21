> **Language / 语言**: [简体中文](./AGENTS.md) | English

# AGENTS.md — AI-CTO-System Maintenance & Seal Rules

This file governs maintenance and evolution of the `AI-CTO-System` repository itself:

1. **Stay Focused on Core Mission**: This repository is an "AI Principal Architect decision core + zero-dependency architecture probe CLI". Never regress into piling up ceremonial paperwork or in-memory mock state machines.
2. **Zero Third-Party CLI Dependencies**: `bin/ai-cto.mjs` and `lib/*.mjs` may use only Node.js 22+ built-in modules (`node:fs`, `node:path`, `node:child_process`, `node:crypto`); external npm runtime dependencies are forbidden.
3. **Privacy & Portability Redline**: Every file in the repo (aside from local private `memory/` excluded from plugin distribution, the entire repo must stay clean) must NEVER contain real domains, server IPs, real personal names, raw secrets, or developer-local paths (use placeholders like `<user-home>`, `<workspace-root>`).
4. **Verify Before Claiming Done**: Any edit to docs, scripts, Playbooks, or CLI must pass `npm.cmd test` and all `tests/*.test.ps1` suites before claiming completion.
5. **Separated Authorization**: Local edits, Antigravity local sync, `git commit`, `git tag`, and `git push` must each be authorized separately and verified via real readback.
6. **Bilingual Parity Maintenance**: Any addition, edit, merge, or removal in `README.md`, `AGENTS.md`, `docs/`, `templates/`, or `knowledge_base/` MUST update its corresponding mirror (`README_EN.md`, `AGENTS_EN.md`, `docs/en/`, `templates/en/`, `knowledge_base/en/`) in the same change—single-language drift is forbidden.

## Anti-Useless-Self-Evolution Circuit Breakers (Seal Discipline)

1. **Pain-Triggered Only**: Never initiate periodic refactoring or "polish for polish's sake" on this repo detached from real business projects; patches are allowed only when a real business project hits a concrete failure or gap not caught by current Playbooks or probes. Without a real business pain point, keep the core frozen.
2. **Zero-Bloat Cap**: Core Playbooks are permanently capped at **5 logical Playbooks** (`docs/00`–`docs/04`; `docs/en/`, `templates/en/`, `knowledge_base/en/` are 1:1 localization mirrors), CLI subcommands are permanently capped at **4** (`inspect / init / gate / distill`), no extra subcommands or custom state files may be added, and `knowledge_base/` is capped at `<= 20` logical cards (merge/replace older cards when adding new ones; human-approved sanitized pitfalls may enter as `CANDIDATE` and require validation across 2+ real projects to become `VERIFIED` default guardrails).
3. **10:1 Field Ratio**: Maintenance frequency on `AI-CTO-System` must stay far below the task frequency of the business projects it serves; never spin in circles optimizing the governance system itself.
