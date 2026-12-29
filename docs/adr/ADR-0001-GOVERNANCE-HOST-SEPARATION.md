> **语言 / Language**: 简体中文 | [English](../en/adr/ADR-0001-GOVERNANCE-HOST-SEPARATION.md)

# ADR-0001：AI CTO 治理平面与宿主执行平面分离

- **状态：** Accepted
- **日期：** 2026-12-14（承袭 v2 ADR-0033）

## 背景
早期版本曾在仓库内试图自建 Workflow/Agent/Capability 运行时状态机（已封存于 `v2.1.2` Tag），与 Codex / ZCode / Antigravity 宿主自身强大的工具、子代理和工作区执行能力产生严重重复与上下文污染。

## 决策
1. `AI-CTO-System` 专注作为**治理、架构决策与确定性静态探针平面**；
2. Codex、ZCode、Claude Code、Cursor、Antigravity（AGY）、WorkBuddy 与豆包（Doubao）作为**执行平面**，承担模型调用、文件读写、Shell、子代理并发与浏览器测试（在无本地 Shell 的纯对话模式下如实降级为认知治理并标 `NOT_AVAILABLE`）；
3. 薄网关 `skills/ai-cto-system/SKILL.md`（及 `.zip` 自包含根目录 `SKILL.md`）负责七宿主自动介入、退出优先与按需路由，不复制宿主执行引擎。

## 后果
- 消除超过 1.2 万行无实际调用的内存 Mock 代码与 74 份重复 Runtime 设计文档；
- 同一套治理规则与 CLI 探针可在七宿主间无缝切换复用。
