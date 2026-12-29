> **Language / 语言**: [简体中文](../GETTING_STARTED.md) | English

# AI CTO System: Installation & Getting Started

This guide targets developers using **Antigravity (AGY)**, **Claude Code**, **Cursor**, **Codex App / CLI / IDE**, **ZCode**, **WorkBuddy**, or **Doubao Desktop (豆包)**. `v3.6.0` consists of a **Thin Gateway Skill + 5 CTO Playbooks + Zero-Dependency Architecture Probe CLI (`bin/ai-cto.mjs`, `--lang zh|en`)**, requiring no background daemon or third-party dependencies.

## 1. Requirements

- Node.js `>= 22` (Node 24+ recommended) and Git (`bin/ai-cto.mjs` is cross-platform);
- Windows PowerShell 5.1+ (`scripts/install-ai-cto-skill.ps1`) or macOS / Linux Bash (`scripts/install-ai-cto-skill.sh`);
- One of Antigravity, Claude Code, Cursor, Codex, ZCode, WorkBuddy, or Doubao Desktop;
- Clone this repository to your local workspace.

## 2. Host Installation

### Option A: Windows PowerShell (One-Liner `all` or Per-Host)

```powershell
# Install for all 7 hosts at once (Antigravity + Claude Code + Cursor + Codex + ZCode + WorkBuddy + Doubao)
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost all

# Or target a single host: antigravity | claude | cursor | codex | zcode | workbuddy | doubao
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost workbuddy
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost doubao
```

### Option B: macOS / Linux Bash

```bash
# Install for all 7 hosts, or pass --host antigravity|claude|cursor|codex|zcode|workbuddy|doubao
bash ./scripts/install-ai-cto-skill.sh --host all
```

### Option C: Set Environment Variable (Required Across Projects)

Point user-level `AI_CTO_SYSTEM_ROOT` to your cloned repository root:

```powershell
[Environment]::SetEnvironmentVariable('AI_CTO_SYSTEM_ROOT', (Get-Location).Path, 'User')
```

### Option D: Zero-Config `.zip` GUI Import for WorkBuddy & Doubao Desktop

Download `ai-cto-system-v3.6.0.zip` from GitHub Releases (self-contained with root `SKILL.md`, `docs/`, and `bin/ai-cto.mjs`):
- **WorkBuddy**: Open Skills → Import Skill and drag in the `.zip` (or install via `skill-manager`); resolves sibling/`base/` Playbooks and CLI automatically with zero env-var setup.
- **Doubao Desktop**: Switch to Work-Task mode → Skills → My Skills → New → Upload Skill and drag in the `.zip` or unzipped folder (in pure-chat mode without local shell access, runs cognitive architecture & review governance only and never fabricates CLI probe output).

## 3. CLI Probe Quick Reference

```bash
# 1. Read-only inspection of any project (--json / --top 10)
node bin/ai-cto.mjs inspect /path/to/target-repo

# 2. Scaffold governance docs (S/M/L, --lang zh|en, --with-claude-md, --dry-run; never overwrites existing files)
node bin/ai-cto.mjs init /path/to/target-repo --tier M --lang en --with-claude-md

# 3. Static gate check (design / delivery / handoff; exit 0=PASS, 1=BLOCKED)
node bin/ai-cto.mjs gate /path/to/target-repo --stage delivery

# 4. Extract sanitized lesson card drafts from project memory
node bin/ai-cto.mjs distill /path/to/target-repo --lang en
```

## 4. Common Chat Triggers

- **New Project**: `I want to build a new project: ... Please run AI CTO System trade-off framing and Pre-Mortem before writing code.`
- **Takeover Existing Repo**: `Take over the current project: run read-only inspection first and scaffold governance docs without editing business code.`
- **Opt-Out**: `AI_CTO_MODE: OFF` (for the current request) or disable for the whole conversation.
