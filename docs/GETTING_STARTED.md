> **语言 / Language**: 简体中文 | [English](./en/GETTING_STARTED.md)

# AI CTO System v3.2：安装与首次使用

本指南面向使用 **Antigravity (AGY)**、**Codex App / CLI / IDE** 或 **ZCode** 的开发者。`v3.2.0` 由 **薄网关 Skill + 五份 CTO Playbooks + 零依赖架构探针 CLI（`bin/ai-cto.mjs`，支持 `--lang zh|en`）** 组成，无需后台服务或第三方依赖。

## 1. 环境要求

- Node.js `>= 22`（推荐 Node 24+）与 Git（`bin/ai-cto.mjs` 跨平台通用）；
- Windows PowerShell 5.1+（若使用 `scripts/*.ps1` 一键安装/打包脚本；macOS / Linux 用户可直接运行 Node CLI 并用 `ln -s` 软链 `skills/ai-cto-system`）；
- Antigravity、Codex 或 ZCode 宿主之一；
- 克隆本仓库到你的本地工作目录。

## 2. 安装入口（按宿主选择）

### 方式 A：Antigravity (AGY) 原生薄插件

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost antigravity
```

脚本会在 `~/.gemini/config/plugins/ai-cto-system` 创建插件清单、`.antigravity-source.json` 来源绑定与薄网关 `SKILL.md` 同步（不复制 `docs/` 语料与私有 `memory/`）。

### 方式 B：Codex / ZCode（NTFS Junction）

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost codex
# 或
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost zcode
```

### 方式 C：配置环境变量（跨项目必需）

建议设置用户级环境变量 `AI_CTO_SYSTEM_ROOT` 指向本仓库根目录：

```powershell
[Environment]::SetEnvironmentVariable('AI_CTO_SYSTEM_ROOT', (Get-Location).Path, 'User')
```

## 3. CLI 探针速查

```bash
# 1. 只读体检任意项目（支持 --json / --top 10）
node bin/ai-cto.mjs inspect /path/to/target-repo

# 2. 生成项目治理四件套骨架（S/M/L，支持 --dry-run，永不覆盖已有文件）
node bin/ai-cto.mjs init /path/to/target-repo --tier M

# 3. 门禁校验（design / delivery / handoff，退出码 0=PASS / 1=BLOCKED）
node bin/ai-cto.mjs gate /path/to/target-repo --stage delivery

# 4. 从项目记忆提取脱敏经验卡草稿
node bin/ai-cto.mjs distill /path/to/target-repo
```

## 4. 日常对话触发示例

- **新想法**：`我想做一个新项目：……请先按 AI CTO System 做技术选型与事前验尸，不要直接编码。`
- **接管老项目**：`请接管当前项目，先运行只读体检并恢复项目四件套基线，不要修改业务代码。`
- **退出治理**：`AI_CTO_MODE: OFF`（当前请求退出）或要求整段对话禁用。
