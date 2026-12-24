> **语言 / Language**: 简体中文 | [English](./en/README.md)

# 实战架构与避坑知识库（Knowledge Base）

> 本知识库采用扁平高信噪比结构，只收录经真实项目踩坑验证、且已严格脱敏的工程规则。

## 演进规则（两级轻量制）

- **`CANDIDATE`**：来自单次项目复盘或 `node bin/ai-cto.mjs distill` 提取的初步规则；
- **`VERIFIED`**：在 2 个及以上独立项目或真实生产发布周期中验证有效，可作为立项与评审默认防线。

## 卡片索引

| ID | 分类 | 状态 | 适用场景 | 卡片 |
|---|---|---|---|---|
| `KN-ARCH-001` | `ARCH` | `VERIFIED` | 多项目共享服务器 / 共享数据库容器 | [共享单机与数据库隔离红线](./KN-ARCH-001-shared-server-and-db-isolation.md) |
| `KN-ARCH-002` | `ARCH` | `VERIFIED` | 外部消息卡片 / 定时批处理 / 低代码集成流 | [不可撤回通知与批处理爆炸半径控制](./KN-ARCH-002-notification-and-workflow-blast-radius.md) |
| `KN-ARCH-003` | `ARCH` | `VERIFIED` | Electron / 双包构建渲染层与 Node 边界 | [渲染层与 Node 内置模块硬隔离](./KN-ARCH-003-electron-renderer-node-boundary.md) |
| `KN-DATA-001` | `DATA` | `VERIFIED` | 分页列表接口 / 实时 SSE 刷新前端 | [唯一键兜底分页与静默刷新](./KN-DATA-001-deterministic-pagination-and-silent-refresh.md) |
| `KN-DATA-002` | `DATA` | `VERIFIED` | 无预发环境 / 迁移历史漂移的生产库 | [生产库 Schema 变更与事务回滚测试](./KN-DATA-002-prod-only-schema-and-rollback-tx-testing.md) |
| `KN-QUAL-001` | `QUAL` | `VERIFIED` | Bug 修复回归 / 构建发版上线 | [旧构建对照组复现与发版四项硬读回](./KN-QUAL-001-falsifiable-control-group-and-deploy-readback.md) |
| `KN-QUAL-002` | `QUAL` | `CANDIDATE` | Python 内存归档发版 / 静态页强缓存 | [内存归档发版 mtime=0 启发式强缓存与静态资源防呆](./KN-QUAL-002-tarball-mtime-and-heuristic-cache.md) |
| `KN-QUAL-003` | `QUAL` | `CANDIDATE` | Vite + Electron 多入口构建 / 产物防堆积 | [Vite + Electron 多入口构建清空防堆积与安装包体量防呆](./KN-QUAL-003-vite-electron-stale-chunk-cleanup.md) |
| `KN-SEC-001` | `SEC` | `VERIFIED` | 凭据管理 / 员工与业务数据排障 | [凭据零入库与日志 PII 最小化](./KN-SEC-001-zero-secret-and-pii-minimization.md) |
| `KN-ENV-001` | `ENV` | `VERIFIED` | Windows 中文用户目录 / 双 Shell / Git 换行符 | [Windows 中文环境与双 Shell 兼容铁律](./KN-ENV-001-windows-unicode-dual-shell-and-line-endings.md) |
| `KN-AI-001` | `AI` | `VERIFIED` | AI 辅助决策边界 / >3000 行巨石模块修改 | [AI 建议权隔离与巨石模块改动守则](./KN-AI-001-advisory-ai-boundary-and-monolith-modification.md) |
| `KN-AI-002` | `AI` | `CANDIDATE` | 推理大模型同步接口 / 多模态图片输入 | [推理大模型网关超时预算与多模态最小像素护栏](./KN-AI-002-reasoning-effort-and-multimodal-dimension-guardrails.md) |
