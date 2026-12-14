> **Language / 语言**: [简体中文](../KN-AI-001-advisory-ai-boundary-and-monolith-modification.md) | English

# KN-AI-001: Advisory AI Boundary & Monolith Modification Rules

- **Status:** `VERIFIED`
- **Category:** `AI`
- **Applicability:** Systems with AI scoring/matching/extraction and legacy core modules exceeding 1,500–3,000 lines
- **Distilled From:** AI screening risk controls and large single-file backend maintenance (sanitized)

## 1. Real Pain Point & Anti-Pattern

- Allowing AI similarity/summary outputs to auto-merge records, auto-approve requests, or auto-send outbound messages, causing irreversible damage on hallucinations;
- "Cleaning up" a 3,000–5,000-line monolith for aesthetics, or patching one spot while missing sibling shared-state handlers in the same file.

## 2. Deterministic Engineering Solution

1. **Isolate Advisory AI from Human Authority**: Restrict AI outputs to structured suggestions (Evidence + Warning); require deterministic rules or human confirmation for permanent merges, deletes, or external sends;
2. **Freeze Monolith Bloat & Search Side Effects First**: Never refactor `> 3,000`-line `inspect` hotspots purely for neatness; before any state/core edit, globally search all callers and shared-state side effects, and run full regression afterward.

## 3. Verification Checklist

- [ ] Are AI outputs strictly bounded to Advisory suggestions/warnings without bypassing human approval for irreversible writes?
- [ ] Were same-file and cross-module side effects searched before editing `> 1,500`-line files?
