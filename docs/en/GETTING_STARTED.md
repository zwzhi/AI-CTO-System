> **Language / 语言**: [简体中文](../GETTING_STARTED.md) | English

# AI CTO System v3.2: Installation & Getting Started

This guide targets developers using **Antigravity (AGY)**, **Codex App / CLI / IDE**, or **ZCode**. `v3.2.0` consists of a **Thin Gateway Skill + 5 CTO Playbooks + Zero-Dependency Architecture Probe CLI (`bin/ai-cto.mjs`)**, requiring no background daemon or third-party dependencies.

## 1. Requirements

- Node.js `>= 22` (Node 24+ recommended) and Git (`bin/ai-cto.mjs` is cross-platform);
- Windows PowerShell 5.1+ for the `.ps1` installer/packager scripts (macOS/Linux users can run the Node CLI directly and symlink `skills/ai-cto-system` via `ln -s`);
- One of Antigravity, Codex, or ZCode;
- Clone this repository to your local workspace.

## 2. Host Installation

### Option A: Antigravity (AGY) Thin Plugin

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost antigravity
```

Creates the plugin manifest, `.antigravity-source.json` provenance binding, and synced `SKILL.md` under `~/.gemini/config/plugins/ai-cto-system` (excluding `docs/` and private `memory/`).

### Option B: Codex / ZCode (NTFS Junction)

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost codex
# or
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost zcode
```

### Option C: Set Environment Variable (Required Across Projects)

Point user-level `AI_CTO_SYSTEM_ROOT` to your cloned repository root:

```powershell
[Environment]::SetEnvironmentVariable('AI_CTO_SYSTEM_ROOT', (Get-Location).Path, 'User')
```

## 3. CLI Probe Quick Reference

```bash
# 1. Read-only inspection of any project (--json / --top 10)
node bin/ai-cto.mjs inspect /path/to/target-repo

# 2. Scaffold governance docs (S/M/L, --lang zh|en, --dry-run; never overwrites existing files)
node bin/ai-cto.mjs init /path/to/target-repo --tier M --lang en

# 3. Static gate check (design / delivery / handoff; exit 0=PASS, 1=BLOCKED)
node bin/ai-cto.mjs gate /path/to/target-repo --stage delivery

# 4. Extract sanitized lesson card drafts from project memory
node bin/ai-cto.mjs distill /path/to/target-repo --lang en
```

## 4. Common Chat Triggers

- **New Project**: `I want to build a new project: ... Please run AI CTO System trade-off framing and Pre-Mortem before writing code.`
- **Takeover Existing Repo**: `Take over the current project: run read-only inspection first and scaffold governance docs without editing business code.`
- **Opt-Out**: `AI_CTO_MODE: OFF` (for the current request) or disable for the whole conversation.
