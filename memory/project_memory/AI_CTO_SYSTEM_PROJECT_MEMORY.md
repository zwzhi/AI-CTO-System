# AI CTO System Project Memory

> 仅记录稳定事实、关键架构决策与验证基线；历史 v1/v2 全量演化记录永久保存在 Git Tag `v2.1.2`（`01406b0`）与 `v1.0.0-governance-baseline`。

## 1. 当前架构基线（v3.0.0）

- **定位**：辅助复杂 AI 项目开发的“首席架构师与质量守门员（认知内核 + 零依赖确定性探针 CLI）”。
- **双平面分离**：AI CTO 负责决策框架、分级架构、证伪验收与确定性静态探针（`bin/ai-cto.mjs`）；Codex / ZCode / Antigravity 宿主负责模型、文件、Shell 与子代理执行。
- **核心目录**：唯一薄网关 `skills/ai-cto-system/SKILL.md` + 五份行动手册 `docs/00`–`docs/04` + 五个实战模板 `templates/` + 扁平实战知识库 `knowledge_base/` + 零依赖 CLI `bin/ai-cto.mjs`（`inspect` / `init` / `gate` / `distill`）。

## 2. 关键历史决策

- `2026-12-14`（`v3.0.0`）：按选项 A 清理 102 个零调用内存 Mock `.ts` 文件与 300+ 份碎片历史文档（保留在 `v2.1.2` Tag），重构为 5 份 Playbooks + 零依赖探针 CLI，并基于本机实战项目脱敏初始化 `User Brain` 与 8 张实战避坑卡。
- `2026-12-14`（`v2.1.2`）：收敛薄 Plugin 分支与 `v2.1.1`（LTA V7.10.0 七条工程实践 + Apache-2.0），完成 Codex / ZCode / Antigravity 三宿主适配与来源绑定薄网关同步。
