> **语言 / Language**: 简体中文 | [English](./AGENTS_EN.md)

# AGENTS.md — AI-CTO-System 维护与封箱规则

本文件适用于 `AI-CTO-System` 仓库自身。进入本仓库进行维护或演进时必须遵守：

1. **聚焦核心使命**：本仓库定位是“AI 技术总监决策内核 + 零依赖架构探针 CLI”，禁止回退到堆砌形式化公文或内存 Mock 状态机。
2. **CLI 零第三方依赖**：`bin/ai-cto.mjs` 与 `lib/*.mjs` 只能使用 Node.js 22+ 原生内置模块（`node:fs`、`node:path`、`node:child_process`、`node:crypto`），不得引入外部 npm 运行时依赖。
3. **隐私与可移植红线**：仓库内任何文件（除本地私有 `memory/` 不随插件分发外，全仓均需洁净）严禁出现真实域名、服务器 IP、真实人名、密钥明文或开发者本机路径（如 `<user-home>`、`<workspace-root>`）。
4. **验证先行**：修改任何文档、脚本、Playbook 或 CLI 后，必须全部通过 `npm.cmd test` 与 `tests/*.test.ps1` 全套校验，才能宣称完成。
5. **分离授权**：本地修改、Antigravity 本地同步、`git commit`、`git tag`、`git push` 逐项授权执行并读回真实输出。
6. **中英双语同步维护**：凡新增、修改、合并或删除 `README.md`、`AGENTS.md`、`docs/`、`templates/` 或 `knowledge_base/` 下的任何文档与经验卡，必须在同一次变更中同步更新对应的英文镜像（`README_EN.md`、`AGENTS_EN.md`、`docs/en/`、`templates/en/`、`knowledge_base/en/`），严禁单语漂移。

## 反无用自进化熔断铁律（封箱纪律）

1. **真实血案触发制（Pain-Triggered Only）**：严禁脱离真实业务项目对本仓库发起周期性重构或“为优化而优化”；仅当真实业务项目撞上现有手册或探针未拦住的故障/痛点时，才允许带着真实案例打最小补丁。无业务痛点，母体冻结不动。
2. **体积与复杂度硬封顶（Zero-Bloat Cap）**：核心手册永久封顶 **5 份逻辑手册**（`docs/00`–`docs/04`；`docs/en/`、`templates/en/`、`knowledge_base/en/` 为 1:1 双语镜像），CLI 子命令永久封顶 **4 个**（`inspect / init / gate / distill`），禁止新增子命令或自定义状态文件；`knowledge_base/` 总数封顶 `<= 20` 张逻辑卡（加新优先合并旧卡；经人工确认的脱敏真坑可先以 `CANDIDATE` 入库，须跨 2+ 真实项目验证有效方可升为默认强制防线 `VERIFIED`）。
3. **10:1 实战配比红线**：母体的变更频次必须远低于其服务的业务项目任务频次，严禁连续空转折腾治理系统自身。
