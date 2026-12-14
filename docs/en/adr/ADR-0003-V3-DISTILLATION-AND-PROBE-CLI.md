> **Language / 语言**: [简体中文](../../adr/ADR-0003-V3-DISTILLATION-AND-PROBE-CLI.md) | English

# ADR-0003: v3.0 Cognitive Core Distillation and Zero-Dependency Probe CLI

- **Status:** Accepted
- **Date:** 2026-12-14

## Context
At `v2.1.2`, the repository held 477 files (~2.63 MB), of which 73.5% were fragmented governance/bootstrap drafts and 18.8% were zero-call in-memory mock code, while onboarding health checks, secret leak prevention, and gate checks still relied on ad-hoc manual commands.

## Decision
1. Permanently preserve full historical evolution via the `v2.1.2` Git tag and physically distill `main` into 5 high-density Playbooks + 5 battle-tested templates;
2. Replace mock TypeScript with a **zero-dependency Node.js 24 native CLI (`bin/ai-cto.mjs`: `inspect` / `init` / `gate` / `distill`)**;
3. Prohibit third-party npm runtime dependencies or persistent background daemons so cross-project invocations stay millisecond-fast, zero-failure-surface, and 100% portable.

## Consequences
- Dramatically shrinks active repository footprint and focuses attention on real architectural decisions;
- Requires real-filesystem `node:test` suites for the CLI probe and strict read-only safety on sibling repositories.
