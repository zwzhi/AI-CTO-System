# AI CTO System v3.1

> **务实、证据驱动的 AI 技术总监系统**：辅助你在使用 AI 编程工具（Antigravity / Codex / ZCode）开发复杂项目时把控技术选型、架构边界、工程质量与跨项目经验复利。

当前版本：**`v3.1.0`**。旧版 `v2.1.2` 全量治理文档与内存原型已通过 Git Tag `v2.1.2` 永久保留追溯。

## 为什么是 v3.0？

`v3.0` 从第一性原理完成了两项核心升级：

1. **认知内核蒸馏（317 份碎片文档 → 5 份高密度 Playbooks + 5 个实战模板）**：砍掉形式化打分与重复公文，聚焦**三方案权衡矩阵、单向门/双向门识别、事前验尸（Pre-Mortem）、S/M/L 分级架构基线、旧构建对照组证伪测试与发版四项硬读回**。
2. **零依赖确定性架构探针 CLI（`bin/ai-cto.mjs`）**：用纯 Node.js 原生内置模块实现的只读体检与门禁工具取代悬空 Mock 代码，秒级看穿任意项目的巨石热点、密钥泄露隐患与文档滞后。

## 核心结构

- `skills/ai-cto-system/SKILL.md`：唯一权威薄网关（自动介入、`AI_CTO_MODE: OFF`、`L0–L4` 路由、三宿主适配）。
- `bin/ai-cto.mjs` & `lib/`：确定性架构探针与门禁 CLI（`inspect` / `init` / `gate` / `distill`）。
- `docs/00`–`docs/04`：五份高密度 CTO 行动手册（宪法路由、立项权衡、分级架构、证伪交付、接管运维）。
- `templates/`：经实战检验的项目治理四件套模板（`AGENTS.md` / `PROJECT_STATE.md` / `PROJECT_MEMORY.md` / `ADR.md`）与经验卡模板。
- `knowledge_base/`：扁平化跨项目实战避坑卡（覆盖共享服务器隔离、非唯一键分页、生产事务回滚测试、Windows 双 Shell 编码等）。

## 快速开始

### 1. 安装到宿主

> **平台边界**：`bin/ai-cto.mjs` 为跨平台零依赖 Node.js CLI（macOS / Linux / Windows 通用）；以下 `.ps1` 自动化安装与打包脚本面向 **Windows PowerShell**（macOS / Linux 用户可直接运行 Node CLI 并通过 `ln -s` 软链 `skills/ai-cto-system`）。

```powershell
# Antigravity (AGY) 原生薄插件（推荐 AGY 用户）
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost antigravity

# Codex / ZCode（NTFS Junction）
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost codex
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost zcode
```

同时建议设置用户级环境变量 `AI_CTO_SYSTEM_ROOT` 指向本仓库根目录，详见 [安装与首次使用](./docs/GETTING_STARTED.md)。

### 2. 日常使用 CLI 探针

```bash
# 只读体检任意项目（技术栈、>1500/3000 行巨石文件、密钥/SQL 泄露红线、治理新鲜度）
node bin/ai-cto.mjs inspect /path/to/project

# 按规模生成治理四件套骨架（绝不覆盖已有文件）
node bin/ai-cto.mjs init /path/to/project --tier M

# 发版或交接前硬门禁检查（PASS 返回 0，BLOCKED 返回 1）
node bin/ai-cto.mjs gate /path/to/project --stage delivery

# 从项目记忆提取脱敏经验卡草稿
node bin/ai-cto.mjs distill /path/to/project
```

## 许可证

本项目基于 [Apache License 2.0](./LICENSE) 开源。
