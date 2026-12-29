> **语言 / Language**: 简体中文 | [English](./en/GETTING_STARTED.md)

# AI CTO System：安装与首次使用

本指南面向使用 **Antigravity (AGY)**、**Claude Code**、**Cursor**、**Codex App / CLI / IDE**、**ZCode**、**WorkBuddy** 或 **豆包电脑版 (Doubao)** 的开发者。`v3.6.0` 由 **薄网关 Skill + 五份 CTO Playbooks + 零依赖架构探针 CLI（`bin/ai-cto.mjs`，支持 `--lang zh|en`）** 组成，无需后台服务或第三方依赖。

## 1. 环境要求

- Node.js `>= 22`（推荐 Node 24+）与 Git（`bin/ai-cto.mjs` 跨平台通用）；
- Windows PowerShell 5.1+（`scripts/install-ai-cto-skill.ps1`）或 macOS / Linux Bash（`scripts/install-ai-cto-skill.sh`）；
- Antigravity、Claude Code、Cursor、Codex、ZCode、WorkBuddy 或豆包电脑版宿主之一；
- 克隆本仓库到你的本地工作目录。

## 2. 安装入口（按宿主选择）

### 方式 A：Windows PowerShell 一键安装（推荐 `all`）

```powershell
# 一键安装全部 7 个宿主（Antigravity + Claude Code + Cursor + Codex + ZCode + WorkBuddy + 豆包）
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost all

# 或单独安装某个宿主：antigravity | claude | cursor | codex | zcode | workbuddy | doubao
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost workbuddy
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost doubao
```

### 方式 B：macOS / Linux Bash 一键安装

```bash
# 一键安装全部 7 个宿主，或指定 --host antigravity|claude|cursor|codex|zcode|workbuddy|doubao
bash ./scripts/install-ai-cto-skill.sh --host all
```

### 方式 C：配置环境变量（跨项目必需）

建议设置用户级环境变量 `AI_CTO_SYSTEM_ROOT` 指向本仓库根目录：

```powershell
[Environment]::SetEnvironmentVariable('AI_CTO_SYSTEM_ROOT', (Get-Location).Path, 'User')
```

### 方式 D：WorkBuddy / 豆包电脑版界面 `.zip` 免配置导入

不想折腾命令行或环境变量时，直接下载 Release 中的 `ai-cto-system-v3.6.0.zip`（自带根目录 `SKILL.md`、`docs/` 与 `bin/ai-cto.mjs`）：
- **WorkBuddy**：左侧「技能 → 导入技能」，直接拖入 `.zip` 压缩包（或通过内置 `skill-manager` 安装），开箱自动定位同目录/`base/` 手册与探针；
- **豆包电脑版**：切换【工作任务】模式 → 左侧「技能·连接器·伙伴 → 我的技能 → 新建 → 上传技能」，拖入 `.zip` 或解压文件夹即可使用（纯聊天无终端模式仅提供立项与方案/代码审查，严禁伪造 CLI 体检输出）。

## 3. CLI 探针速查

```bash
# 1. 只读体检任意项目（支持 --json / --top 10）
node bin/ai-cto.mjs inspect /path/to/target-repo

# 2. 生成项目治理四件套骨架（S/M/L，支持 --lang zh|en / --with-claude-md / --dry-run，永不覆盖已有文件）
node bin/ai-cto.mjs init /path/to/target-repo --tier M --with-claude-md

# 3. 门禁校验（design / delivery / handoff，退出码 0=PASS / 1=BLOCKED）
node bin/ai-cto.mjs gate /path/to/target-repo --stage delivery

# 4. 从项目记忆提取脱敏经验卡草稿
node bin/ai-cto.mjs distill /path/to/target-repo
```

## 4. 日常对话触发示例

- **新想法**：`我想做一个新项目：……请先按 AI CTO System 做技术选型与事前验尸，不要直接编码。`
- **接管老项目**：`请接管当前项目，先运行只读体检并恢复项目四件套基线，不要修改业务代码。`
- **退出治理**：`AI_CTO_MODE: OFF`（当前请求退出）或要求整段对话禁用。
