# AI CTO System v2：安装与首次使用

本指南面向第一次使用 AI CTO System 的用户（支持 **Codex App / CLI / IDE**、**Antigravity (AGY)** 与 **ZCode** 三宿主）。当前版本（`v2.1.2`）是一个仓库 + Skill Gateway + 薄 Plugin 分发包的治理助手，不是独立桌面应用，也不会自动读取所有历史对话。

## 1. 使用条件

- 已安装 Codex App / CLI / IDE、Antigravity（AGY）或 ZCode 之一；
- 已安装 Git；
- 能访问 AI CTO System 仓库；私有仓库需要 GitHub 账户权限；
- 每个用户使用自己的 AI CTO System 副本和自己的项目反馈目录。

## 2. 获取指定版本

推荐使用最新 `main` 或对应的发布标签（例如 `v2.1.2`）：

```powershell
git clone https://github.com/zwzhi/AI-CTO-System.git
Set-Location AI-CTO-System
git checkout main
```

如果使用固定发布版本，按发布说明切换到对应标签。

## 3. 安装方式（按宿主选择）

### 方式 A：Antigravity (AGY) 原生薄插件（推荐 AGY 用户）

在仓库根目录执行：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost antigravity
```

脚本会在 `~/.gemini/config/plugins/ai-cto-system` 创建 Antigravity 原生薄插件清单，并通过 `.antigravity-source.json` 来源绑定与哈希校验同步薄网关入口（`skills/ai-cto-system/SKILL.md` 与 `agents/openai.yaml`；因 Antigravity 插件扫描器跳过 NTFS Junction 目录，此处仅同步薄网关入口而不复制 `docs/` 语料）。仓库更新网关后重新执行一次即可幂等同步；可使用 `-Remove` 参数安全回滚。

### 方式 B：Codex / ZCode 兼容安装器（Junction）

在仓库根目录执行：

```powershell
# Codex（默认）
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost codex

# ZCode
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost zcode
```

安装器只在用户级 Skill 目录（`~/.codex/skills` 或 `~/.zcode/skills`）创建指向当前仓库 `skills/ai-cto-system` 的 Junction；不会复制治理文档，也不会修改项目代码。非 Windows 环境可将 `skills/ai-cto-system` 以符号链接方式放入对应目录。

### 方式 C：Codex 薄 Plugin 分发包

如果拿到 `ai-cto-system-v2.1.2.zip`（或通过 `.\scripts\build-ai-cto-plugin.ps1` 构建）：

1. 解压到一个不含个人项目源码的目录；
2. 在 Codex 的 Plugin 导入/安装界面选择解压后的 Plugin 根目录或 ZIP；
3. 确认 Plugin 名称为 `AI CTO System`、版本为 `2.1.2`；
4. 重新打开 Codex 或新建任务，让 Skill 重新发现；
5. 在目标项目中直接提出需求，不需要每条消息重复写“使用 AI CTO”。

## 4. 配置权威仓库路径

如果你在其它项目目录中使用 AI CTO System 治理新/旧项目，推荐设置用户级环境变量 `AI_CTO_SYSTEM_ROOT` 指向本仓库根目录：

```powershell
$env:AI_CTO_SYSTEM_ROOT = (Get-Location).Path
```

持久化到当前 Windows 用户：

```powershell
[Environment]::SetEnvironmentVariable(
  'AI_CTO_SYSTEM_ROOT',
  (Get-Location).Path,
  'User'
)
```

安装或更新后，重新打开宿主对话（或开启新会话），让 Skill 与环境变量生效。

## 5. 第一次使用

### 新项目

```text
我想做一个新项目：……
请按 AI CTO System 先做 Idea 分析，不要直接编码。
```

### 已有项目

```text
请接管当前项目。
先完成项目扫描、文档恢复和健康评估，不要修改代码。
```

### 继续开发

```text
继续当前项目。
先读取 Project State、Project Memory 和最近进度，完成下一个已授权任务。
```

### 记录 AI CTO 使用反馈

在里程碑、阻塞、失败、回滚或项目完成后：

```text
请按 AI CTO System 的 Project Usage Feedback Sync Standard，
提取本次 AI CTO 使用反馈并同步到 AI CTO System。

只记录路由、Workflow、Skill、Tool、Model、Reasoning、Context、
耗时、人工交互、失败原因、质量结果和 Evidence。
不要记录源码、完整聊天、密钥或业务敏感信息。
```

反馈会写入当前 AI CTO System 副本的：

```text
evaluations/project_usage/<project-id>/PROJECT_USAGE_FEEDBACK.md
```

### 暂停 AI CTO 治理

```text
AI_CTO_MODE: OFF
```

## 6. 反馈目录和权限边界

- 每个用户默认使用自己的 AI CTO System 仓库副本；
- 每个项目使用独立的 `<project-id>` 目录；
- 不把原始项目源码、完整对话、API Key、Token、Cookie、密码或客户信息写入反馈目录；
- 共享反馈前先脱敏，只共享与 AI CTO 工作方式有关的摘要和 Evidence；
- 项目自身的 `PROJECT_STATE.md`、`PROJECT_MEMORY.md` 和 `DEVELOPMENT_PROGRESS.md` 仍是项目事实权威；
- Feedback 只是派生 Evidence，不会自动修改路由、模型、Skill、Tool、Permission、Gate 或 AI CTO Core。

## 7. 常见状态

| 状态 | 含义 |
|---|---|
| `NOT_AVAILABLE` | 当前会话无法定位 AI CTO System 权威根目录；请设置 `AI_CTO_SYSTEM_ROOT` 或打开正确工作区 |
| `CAPTURED` | 已生成一条脱敏使用反馈；不代表已经形成通用规则 |
| `Observation` | 单个案例的事实观察 |
| `Candidate Pattern` | 多个可比较案例形成的候选模式；仍不自动改变系统 |
| `Optimization Proposal` | 有足够 Evidence 后形成的正式优化提案；仍遵循风险与人类控制规则 |

## 8. 当前明确不包含

- 自动跨聊天收集历史记录；
- 自动切换模型；
- 自动激活真实外部 Capability；
- 无人监督地修改任意项目；
- 自动写入 `ACTIVE Knowledge`；
- 自动修改 Manifesto、ADR、Master Plan、Permission 或核心 Gate。
