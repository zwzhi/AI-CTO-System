# AGENTS.md — AI-CTO-System v3.0 维护规则

本文件适用于 `AI-CTO-System` 仓库自身。进入本仓库进行维护或演进时必须遵守：

1. **聚焦核心使命**：本仓库定位是“AI 技术总监决策内核 + 零依赖架构探针 CLI”，禁止回退到堆砌形式化公文或内存 Mock 状态机。
2. **CLI 零第三方依赖**：`bin/ai-cto.mjs` 与 `lib/*.mjs` 只能使用 Node.js 24+ 原生内置模块（`node:fs`、`node:path`、`node:child_process`、`node:crypto`），不得引入外部 npm 运行时依赖。
3. **隐私与可移植红线**：仓库内任何文件（除本地私有 `memory/` 不随插件分发外，全仓均需洁净）严禁出现真实域名、服务器 IP、真实人名、密钥明文或开发者本机路径（如 `<user-home>`、`<workspace-root>`）。
4. **验证先行**：修改任何文档、脚本、Playbook 或 CLI 后，必须全部通过 `npm.cmd test` 与 `tests/*.test.ps1` 全套校验，才能宣称完成。
5. **分离授权**：本地修改、Antigravity 本地同步、`git commit`、`git tag`、`git push` 逐项授权执行并读回真实输出。
