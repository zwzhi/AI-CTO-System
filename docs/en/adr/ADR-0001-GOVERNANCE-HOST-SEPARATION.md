> **Language / 语言**: [简体中文](../../adr/ADR-0001-GOVERNANCE-HOST-SEPARATION.md) | English

# ADR-0001: Separation of AI CTO Governance Plane and Host Execution Plane

- **Status:** Accepted
- **Date:** 2026-12-14 (succeeding v2 ADR-0033)

## Context
Earlier versions attempted to build a self-contained Workflow/Agent/Capability runtime state machine inside this repository (preserved under the `v2.1.2` Git tag), duplicating and polluting the native tools, subagents, and workspace execution capabilities already provided by Codex, ZCode, and Antigravity.

## Decision
1. `AI-CTO-System` focuses exclusively on being the **governance, architecture decision, and deterministic static probe plane**;
2. Codex, ZCode, Claude Code, Cursor, Antigravity (AGY), WorkBuddy, and Doubao (豆包) act as the **execution plane**, handling model inference, file I/O, shell execution, subagent concurrency, and browser testing (honestly degrading to cognitive-only governance with `NOT_AVAILABLE` for CLI probes in chat-only modes lacking local shell access);
3. The thin gateway `skills/ai-cto-system/SKILL.md` (and self-contained zip root `SKILL.md`) handles 7-host automatic intervention, opt-out first, and on-demand routing without duplicating the host execution engine.

## Consequences
- Eliminated over 12,000 lines of zero-call in-memory mock TypeScript and 74 redundant runtime design documents;
- The same governance rules and CLI probe work seamlessly across all seven host environments.
