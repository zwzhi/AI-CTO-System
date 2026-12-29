**语言 / Language**: 简体中文 | [English](./README_EN.md)

<p align="left">
  <img src="./assets/logo.png" width="88" height="88" alt="AI CTO System Logo" />
</p>

# AI CTO System

[![CI](https://github.com/zwzhi/AI-CTO-System/actions/workflows/ci.yml/badge.svg)](https://github.com/zwzhi/AI-CTO-System/actions/workflows/ci.yml)
[![npm](https://img.shields.io/npm/v/ai-cto-system?color=cb3837&logo=npm)](https://www.npmjs.com/package/ai-cto-system)
[![Release](https://img.shields.io/github/v/release/zwzhi/AI-CTO-System?color=blue)](https://github.com/zwzhi/AI-CTO-System/releases)
[![License](https://img.shields.io/badge/License-Apache_2.0-green.svg)](./LICENSE)
[![Node.js](https://img.shields.io/badge/Node.js-%3E%3D22-339933)](./package.json)

> **给 AI 编程工具装上一位“驻场技术总监 + 工程监理”** —— 覆盖 **立项选型、北极星防跑偏、架构管控、代码体检、三层文档记忆、证伪验收、原子发布与老项目接管** 的全流程治理系统，原生适配 **Antigravity (AGY) / Claude Code / Cursor / Codex / ZCode / WorkBuddy / 豆包 (Doubao)**，零第三方运行时依赖（`v3.6.0`）。
>
> *Principal Architect & Deterministic Quality Gatekeeper for AI coding agents — cognitive Playbooks, 3-layer project memory, and a zero-dependency Node.js probe/gate CLI (`--lang zh|en`).*

**定位与双平面分离（[ADR-0001](./docs/adr/ADR-0001-GOVERNANCE-HOST-SEPARATION.md)）**：`AI-CTO-System` 是**治理、架构决策与确定性探针平面**；宿主 Agent（Antigravity / Claude Code / Cursor / Codex / ZCode / WorkBuddy / 豆包）是**执行平面**，负责模型推理、文件读写、Shell、子代理并发与浏览器实测。不另起后台守护进程，也不造第二套运行时状态机。

---

## 一图看懂系统全景架构

```mermaid
flowchart TD
    U["用户请求"] --> G["薄网关 SKILL.md：先判退出 (AI_CTO_MODE: OFF) + L0-L4 爆炸半径路由"]
    G --> L0["L0 普通问答：零治理打扰直出"]
    G --> L12["L1-L2 局部小修 / 常规迭代：读项目状态/记忆后快跑交付"]
    G --> L34["L3-L4 架构立项 / 高耦合大改 / 存量接管 / 生产发版"]

    L34 --> P["5 份认知手册 (docs/00-04)：减法三刀 / 三方案对比 / 事前验尸 / 分级架构"]
    L34 --> C["4 把确定性 CLI 探针 (bin/ai-cto.mjs)：inspect / init / gate / distill"]
    L34 --> M["三层文档记忆体系：单项目四件套 + ADR / 跨项目避坑卡 / User Brain"]

    P --> D["受控交付：1 轮对抗复审与三级分流 -> 对照组证伪与真路径实测 -> 两段式产物验证 -> 分离授权发布与四项硬读回"]
    C --> D
    M --> D
    D --> K["经验复利：主动经验捕手 + distill 脱敏提炼 -> knowledge_base 跨项目复用"]
```

---

## 为什么需要它？（专治 AI 写代码的四大顽疾）

用 AI 写代码，**前三天快如闪电，第三周容易进火葬场**。一旦项目连上真实数据库、跑上生产服务器、代码涨到几万行，四个问题几乎必出：

1. **太听话，不懂拦着你瞎造轮子**：哪怕一个需求用多维表格或成熟开源半天就能搞定，AI 也会埋头从零搭一套前后端，留下一堆长期维护债。
2. **越改越乱，改好 A 改坏 B**：核心文件膨胀到五八千行巨石，AI 的局部视野引发连锁回归；甚至把 `.env`、硬编码弱口令、几百份 `.sql` 备份悄悄带进 Git。
3. **“嘴上修好了”**：语法编译一过、Mock 假测试一绿就报喜“已修复上线”，实际写的是永远为真的空断言，或发版脚本跑完了、线上跑的还是旧进程。
4. **换个窗口就失忆**：新开聊天或切换编程工具，之前立下的服务器隔离红线、业务口径、故障教训全忘光，上个月踩过的坑下个月原样重踩。

---

## 七大核心功能全景

### 功能一：无感自动介入与 `L0–L4` 防拖慢智能路由（ABS 刹车机制）

详见 [薄网关入口](./skills/ai-cto-system/SKILL.md) 与 [00 · 宪法、路由与七宿主映射](./docs/00-CONSTITUTION_AND_ROUTING.md)：

- **自动介入与随时退出**：无需每次手动输入前缀命令，系统自动识别立项、接管、开发与排障意图；只要输入 `AI_CTO_MODE: OFF`、`普通模式处理`、`不要使用 AI CTO System` 或 `本次禁用 AI CTO Skill`，立刻退出治理（仍受宿主安全边界约束），输入 `AI_CTO_MODE: ON` 可重新启用。
- **五级路由（先路由，后按需读档）**：

| 级别 | 触发场景 | 执行档位 | 最小上下文 | 核心治理动作 |
|---|---|---|---|---|
| `L0` | 普通问答、概念解释 | 无治理 / `R0` | 当前请求 | 直接回答，零流程打扰 |
| `L1` | 单文件、低风险、可逆局部改动 | `Instant / LIGHT / R1` | 当前文件、相关规则、Git 状态 | 输出一行路由后直接交付 |
| `L2` | 已有架构下的常规功能 / Bug | `Engineering / STANDARD / R2` | `PROJECT_STATE.md`、`PROJECT_MEMORY.md`、相关源码测试 | 遵守项目既有红线与测试基线 |
| `L3` | 跨模块、改 Schema、外部写集成或巨石核心逻辑改动 | `Design + Engineering / STANDARD / R3` | `L2` + 相关 `ADR`、`02/03` 手册、影响面 | 先跑 `ai-cto inspect`；独立子代理限 1 轮 P0 复审（未定契约审方案 / 既定方案审 `git diff`，按 `no-op / auto-fix / ask-user` 分流） |
| `L4` | 新项目立项、老项目接管、大重构、共享生产变更 | `CTO / STRICT / R4` | `L3` + `User Brain`、`knowledge_base/`、全套适用手册 | 减法三刀 + 三方案对比 + 事前验尸 + 人工拍板 |

- **4 条防拖慢限速阀（Velocity Guardrails）**：
  1. **按爆炸半径定级，拒搞大文件连坐**：实用标尺——*“这改动搁以前需不需要找另一位工程师帮忙看一眼？”* 哪怕在 `>3,000` 行的巨石文件里改文案、调样式或做无共享副作用只读小修，一律保持 `L1/L2` 快跑，不虚高升 `L3`；
  2. **思考与挑刺一轮封顶制（One-Pass Cap）**：第一性原理三方案仅在立项或大重构起点跑 1 次；`L3` 独立子代理复审严格限 **1 轮**（按风险落点选在动工前审方案或交付前审真实 `git diff`），只拦截 **P0 数据损坏 / 安全泄密 / 线上不可逆风险**；
  3. **验证强度按阶段解耦**：日常编码与分支小提交只跑最新构建的关联模块靶向实测 + `gate`；里程碑收口与生产上线前集中执行完整回归与硬读回；
  4. **本地闭环免打扰**：需求明确后，本地“写代码 → 跑测试 → 修报错与确定性 `auto-fix` 机械小错至全绿”一气呵成再汇报，只在 `ask-user` 业务意图歧义或触碰远端/生产单向门时刹车请示。

---

### 功能二：第一性原理立项、实证开源对比与事前验尸

详见 [01 · 技术立项、三方案权衡与事前验尸](./docs/01-TECH_DECISION_AND_FRAMING.md)：

1. **真实痛点回溯、长期边界与北极星定星**：拆穿“伪需求”，区分首版 `Non-Goals` 与**长期抗拒歪路（Persistent Non-Goals）**及**两难取舍优先级**，立项拍板后直接将 **3 行北极星罗盘** 写入项目 `AGENTS.md` 顶部，并检索同工作区已有资产。
2. **第一性原理减法三刀（`Eliminate → Merge → Replace`）**：写代码前先过漏斗——哪些流程/页面可以直接**取消**？哪些状态能**合并**复用现有底座？哪些能用现成多维表格、开源组件或几十行脚本**替代**？
3. **强制三方案权衡矩阵**：严禁只给自研方案，必须并列对比 **方案 A（10x 极简破局解）/ 方案 B（实证成熟开源解——强制先执行真实联网或生态检索并具名评估）/ 方案 C（最小可控自研）**，写出不选某方案的代价与最小验证实验，**严禁虚构预测百分比数据**。
4. **单向门 vs 双向门分级 + 事前验尸（Pre-Mortem）**：数据库核心 Schema、鉴权体系、共享服务器选址与不可撤回通知等单向门决策强制签发 [ADR](./templates/ADR_TEMPLATE.md) 并等待人工拍板；上线前强制推演 3 个月后最可能的 **Top 3 死因** 并前置焊死防线。

---

### 功能三：`Tier S / M / L` 分级架构管控与工程铁律

详见 [02 · 分级架构设计手册](./docs/02-ARCHITECTURE_PLAYBOOK.md) 与 [ADR-0002](./docs/adr/ADR-0002-TIERED-EVIDENCE-DRIVEN-CTO.md)：

- **按规模与风险分级设计**（拒绝小脚本套用重型九章规范）：
  - **`Tier S`（`< 2,000` 行生产源码）**：1 页 `AGENTS.md` 定清数据源边界、凭据位置与一键回滚方式；
  - **`Tier M`（`2,000–20,000` 行）**：补齐领域与适配器解耦边界、可重放迁移、外部超时/幂等/失败告警与单文件膨胀控制；
  - **`Tier L`（`> 20,000` 行，或资金账务 / 强权限 / 无独立 Staging / 多 Agent 编排）**：强制补齐并发锁与防重入不变量、真实库事务回滚测试隔离、异地备份恢复演练与 AI 评测基线。
- **六条通用架构防呆红线**：唯一稳定键兜底分页（禁非唯一字段分页）、空库可重放迁移、`>1,500 / 3,000` 行巨石警戒与改前全搜副作用、不可撤回外部消息/写表沙箱隔离、AI 建议权与人类决断权分离、多项目共享单机/数据库边界隔离。

---

### 功能四：零依赖确定性架构探针与门禁 CLI（`bin/ai-cto.mjs`）

详见 [bin/ai-cto.mjs](./bin/ai-cto.mjs) 与 [ADR-0003](./docs/adr/ADR-0003-V3-DISTILLATION-AND-PROBE-CLI.md)。全部使用 Node.js 原生内置模块（`node:fs` / `node:path` / `node:child_process`），**零第三方 npm 依赖、零后台进程**，用客观扫描替代大模型口头猜测：

| 子命令 | 核心能力与输出 |
|---|---|
| `inspect <dir> [--json] [--top N]` | **1 秒只读体检**：识别多目录混合技术栈（Node/TS/Vue/React/Electron/Fastify/Prisma/Python/FastAPI/Docker 等）；排除测试与备份目录统计真实生产代码行数并自动定级 `Tier S/M/L`；标出 `>1500/3000` 行巨石热点；扫描硬编码密码、Gitleaks 级 API Token（`sk-`/`ghp_`/`AKIA` 等）、数据库连接串内嵌密码、入库 `.env`/密钥文件/`.sql` 备份并自动 `[REDACTED]` 打码（同类 `>5` 条自动折叠）；核对治理文档存在性与 Git 陈旧度。 |
| `init <dir> --tier <S\|M\|L> [--dry-run]` | **非破坏性治理脚手架**：`Tier S` 生成 `AGENTS.md`；`Tier M/L` 补齐 `PROJECT_STATE.md`、`PROJECT_MEMORY.md` 与 `docs/adr/`；自动向 `.gitignore` 补入 `.env`、`.env.local`、`SECRETS.local.md`。**永不覆盖已有文件**。 |
| `gate <dir> --stage <design\|delivery\|handoff>` | **确定性静态硬门禁**（`GATE_PASSED` 返回 `0`，`GATE_BLOCKED` 返回 `1`）：拦截已入库敏感文件/硬编码密钥、未解决的 Git 冲突标记（`<<<<<<<`）、`GATE_BLOCKER` 标记，以及 `handoff` 阶段缺失、滞后代码提交超过 `7` 天或同日落后 `>=10` 个提交的状态文档（`Tier S` 校验 `AGENTS.md`，`Tier M/L` 校验 `PROJECT_STATE.md`）。 |
| `distill <dir> [--json]` | **跨项目经验脱敏提取**：自动从 `PROJECT_MEMORY.md` / `PROJECT_STATE.md` / `AGENTS.md` 提取无序与有序编号的红线教训，并自动抹除 IP、URL、邮箱、用户本机路径与凭据片段，生成标准经验卡草稿。 |

**`ai-cto inspect` 实测输出样例**（1 秒只读体检，不改目标仓库任何文件）：

```text
# AI CTO Inspect Report
- Target: /workspace/order-platform
- Tech Stack: Node.js, TypeScript, Vue, Element Plus, Fastify, Prisma
- Source Files: 300 | Total Source LOC: 36657 | Suggested Tier: Tier L
- Git: main @ a1b2c3d (dirty: 0)
- Governance Docs: AGENTS.md=true, PROJECT_STATE.md=true, PROJECT_MEMORY.md=true | Freshness: CURRENT

## Top Source Hotspots
- [CRITICAL] backend/src/order-service.ts (5873 lines)
- [WARN] backend/src/webhook-sync.ts (2237 lines)

## Security & Hygiene Redlines
- [HIGH] tracked_sql_backup: 12 files (samples: backups/prod-2026-10-01.sql, ... +9 more)
- [HIGH] connection_string_password: deploy/reset-staging.ps1:13 (value: [REDACTED])

> STATIC_INSPECTION_ONLY: Static inspection does not constitute runtime verification or deployment authorization.
```

---

### 功能五：三层文档记录与防失忆记忆体系

把旧版没人愿意填的 14 份重型公文模板，浓缩为真正每天能随代码同步运转的三层记录体系：

#### 第一层：单项目活档案（放在目标业务仓库内，[模板目录](./templates/)）
- **[AGENTS.md 模板](./templates/AGENTS_TEMPLATE.md)**：置顶 **3 行北极星罗盘**（核心北极星 / 长期抗拒歪路 / 两难取舍优先级，不另造独立 `VISION.md` 即可让 AI 每次新会话首轮自动对星防跑偏），辅以 3 分钟项目速览、文档地图、不可协商红线、共享服务器禁区与标准测试发版命令。
- **[PROJECT_STATE.md 模板](./templates/PROJECT_STATE_TEMPLATE.md)**：当前稳定版本与健康基线、待拍板与已定案暂缓项（`WONT_FIX_FOR_NOW` 避免反复唠叨）、风险登记表，以及**置顶「会话交接块」**（每次会话结束或跨工具切换前覆写“上一动作 / 验证数字 / 未验证限制 / 唯一下一步”，配合 `gate --stage handoff` 物理防止交接断层）。
- **[PROJECT_MEMORY.md 模板](./templates/PROJECT_MEMORY_TEMPLATE.md)**：只追加、不覆盖的现行业务口径总表、架构定案与事故复盘流水（严禁写入密钥或大段 diff）。
- **[ADR 模板](./templates/ADR_TEMPLATE.md)**：重大单向门决策的背景、选择理由与退出代价记录。
- **`SECRETS.local.md`**：仅存本机且自动写入 `.gitignore` 的凭据索引，仓库与对话中只提键名。

#### 第二层：跨项目脱敏实战避坑库（[knowledge_base/](./knowledge_base/README.md) & [经验卡模板](./templates/KNOWLEDGE_CARD_TEMPLATE.md)）
沉淀自真实生产项目踩坑（经严格脱敏，可随插件安全分发），当前内置 **12 张脱敏避坑卡**（9 张 `VERIFIED` + 3 张 `CANDIDATE`）：
- [KN-ARCH-001](./knowledge_base/KN-ARCH-001-shared-server-and-db-isolation.md)：多项目共享单机与数据库隔离红线、磁盘 `<10%` 熔断与原子切换回滚
- [KN-ARCH-002](./knowledge_base/KN-ARCH-002-notification-and-workflow-blast-radius.md)：不可撤回消息沙箱覆写、批处理全量失败告警与低代码写表防坑
- [KN-ARCH-003](./knowledge_base/KN-ARCH-003-electron-renderer-node-boundary.md)：Electron / 双端构建的渲染层与 Node 内置模块硬隔离（支持 8 跳传递引入追踪拦截）
- [KN-DATA-001](./knowledge_base/KN-DATA-001-deterministic-pagination-and-silent-refresh.md)：唯一键兜底分页排序与列表静默增量刷新保滚动位置
- [KN-DATA-002](./knowledge_base/KN-DATA-002-prod-only-schema-and-rollback-tx-testing.md)：无独立预发与迁移漂移下的 Schema 变更纪律及真库事务回滚测试
- [KN-QUAL-001](./knowledge_base/KN-QUAL-001-falsifiable-control-group-and-deploy-readback.md)：旧构建对照组失败复现与发版后四项硬读回
- [KN-QUAL-002](./knowledge_base/KN-QUAL-002-tarball-mtime-and-heuristic-cache.md)：Python 内存归档 `mtime=0` 启发式强缓存与静态资源防呆（`CANDIDATE`）
- [KN-QUAL-003](./knowledge_base/KN-QUAL-003-vite-electron-stale-chunk-cleanup.md)：Vite + Electron 多入口构建清空防堆积与安装包体量防呆（`CANDIDATE`）
- [KN-SEC-001](./knowledge_base/KN-SEC-001-zero-secret-and-pii-minimization.md)：凭据本机隔离（`stdin` 传参）与排查日志 PII 最小化
- [KN-ENV-001](./knowledge_base/KN-ENV-001-windows-unicode-dual-shell-and-line-endings.md)：Windows 中文路径、PowerShell 无 BOM UTF-8、双 Shell 与 LF 脚本保护
- [KN-AI-001](./knowledge_base/KN-AI-001-advisory-ai-boundary-and-monolith-modification.md)：AI 建议权与人类决断权隔离、`>3,000` 行巨石模块改前全搜副作用
- [KN-AI-002](./knowledge_base/KN-AI-002-reasoning-effort-and-multimodal-dimension-guardrails.md)：推理大模型网关超时预算与多模态最小像素护栏（`CANDIDATE`）

#### 第三层：个人研发大脑与使用反馈（`memory/user_brain/` & [evaluations/project_usage/](./evaluations/project_usage/README.md)）
由 [用户档案](./memory/user_brain/USER_PROFILE.md)、[技术偏好](./memory/user_brain/TECH_PREFERENCE.md)、[工作方式](./memory/user_brain/WORK_STYLE.md)、[决策风格](./memory/user_brain/DECISION_STYLE.md) 与 [产品理念](./memory/user_brain/PRODUCT_PHILOSOPHY.md) 组成，跨项目保持技术栈与协作契约一致；打包对外分发插件 zip 时自动物理排除 `memory/` 目录，保护个人隐私。

> **主动经验捕手与四层进化边界**：排掉反直觉真 Bug 或线上故障后（日常小修零打扰），AI 会主动总结一行脱敏教训顺嘴询问，回一个“记”字即可入库；单项目台账自动记，全局避坑卡 `<=20` 张优胜劣汰且需人点头，核心安全宪法与路由总纲永不自改。

---

### 功能六：证伪式质量验证与原子可回滚发布

详见 [03 · 证伪式质量验证与原子发布铁律](./docs/03-QUALITY_AND_DELIVERY.md)：

1. **四步证伪验收与独立对抗复审闭环**：
   - **Step 1 旧版对照组复现**：新增测试必须先在未修改的旧代码/旧构建上复现失败红灯，证明测中了真根因；
   - **Step 2 真实路径执行与反假测试铁律**：后端走真实数据库事务 `ROLLBACK`（零残留）、前端走 Playwright 真浏览器点击完整链路；运行时业务代码严禁用“读取/正则匹配源码文本”冒充功能测试通过；
   - **Step 3 两段式最终产物验证**：源码微调后旧证据立即失效并重新构建；日常提交跑关联模块靶向实测 + `gate`，上线发版前跑最终产物全仓回归；
   - **Step 4 门禁硬检查、隔离复审与不在场拍板单**：执行 `ai-cto gate --stage delivery`；高风险验证优先在临时 `git worktree` 隔离执行；`L3/L4` 传入“原始意图 + 已拍板取舍”做独立对抗复审，机械小错（`auto-fix`）本地闭环自修，只把 `ask-user` 业务取舍递给人拍板，并按“不在场厨师长 1 分钟可读”格式输出摘要（未测项与特批跳过项必须如实单列，禁美化为全绿）。
2. **分离授权与发布前熔断**：`commit`、`push`、发版、重启、Schema 迁移、生产数据写入逐项单独授权；发布前检查服务器磁盘余量（`<10%` 熔断）、避开定时推送窗口、采用临时目录上传 + 原子切换保留上一版 `dist.old`。
3. **发版后四项硬读回（禁“假定成功”）**：强制核对 ① 服务 `active` 且 **PID 已切换为新进程**；② 线上构建产物 **MD5/SHA-256** 与本地一致；③ 健康与只读接口返回正常（临时测试数据零残留）；④ 启动日志无新增报错且未误触发外部推送。

---

### 功能七：存量老项目接管、反熵增重构与反自进化熔断

详见 [04 · 存量接管、运维复盘与组合治理](./docs/04-ONBOARDING_AND_OPS.md) 与 [AGENTS.md](./AGENTS.md)：

- **10 分钟无损接管、入口防肥胖与人工审稿校准**：绝不清理用户未提交现场，先跑 `inspect` 只读摸底并按四类事实梳理；`AGENTS.md / CLAUDE.md` 只保留高频红线与导航（优先浓缩删旧、禁无限追加）；每当人工审稿抓出 AI 漏检项时即时回填校准规则。
- **生产故障止血顺序**：先影响评估与原子回滚止血 → 保现场日志 → 根因定位 → 补旧版必败回归测试 → 永久修复 → 写入 `PROJECT_MEMORY.md`。
- **存量系统第一性原理反熵增重构 SOP（仅限 `L4` 系统级优化触发）**：只读实测盘点 → 锁定功能/质量/稳定性不变量 → `取消/合并/替代` 清单 → 多方案对比拍板 → Git Tag 回滚锚点后分阶段落地。
- **多项目组合三底线与母体反自进化熔断**：跨项目优先守住共享单机/磁盘水位、线上阻断故障与共性底座复用；母体自身严守 [AGENTS.md](./AGENTS.md) 三条封箱纪律（真实血案触发制、5 手册 4 命令 `<=20` 卡硬封顶、10:1 实战配比红线）。

---

## 仓库目录全景

```text
AI-CTO-System/
├── AGENTS.md                        # 本仓库维护纪律与反无用自进化熔断铁律
├── SKILL.md                         # 根入口总览
├── bin/ai-cto.mjs                   # 零依赖 Node.js CLI 入口（inspect/init/gate/distill）
├── lib/                             # inspect.mjs / init.mjs / gate.mjs / distill.mjs
├── skills/ai-cto-system/            # 唯一权威薄网关 SKILL.md 与 agents/openai.yaml
├── docs/
│   ├── 00-CONSTITUTION_AND_ROUTING.md
│   ├── 01-TECH_DECISION_AND_FRAMING.md
│   ├── 02-ARCHITECTURE_PLAYBOOK.md
│   ├── 03-QUALITY_AND_DELIVERY.md
│   ├── 04-ONBOARDING_AND_OPS.md
│   ├── GETTING_STARTED.md
│   └── adr/                         # ADR-0001..0003 核心架构决策记录
├── templates/                       # AGENTS / PROJECT_STATE / PROJECT_MEMORY / ADR / KNOWLEDGE_CARD
├── knowledge_base/                  # 12 张脱敏生产实战避坑卡（KN-*）
├── memory/user_brain/               # 5 份个人研发画像（分发插件时自动隔离）
├── evaluations/project_usage/       # 经授权的项目使用反馈归档边界说明
├── scripts/                         # install-ai-cto-skill.ps1/.sh / build-ai-cto-plugin.ps1
└── tests/                           # node:test CLI 单测 + 5 套 PowerShell 契约与打包边界测试
```

---

## 3 分钟快速开始

### 1. 安装到宿主

> **跨平台支持**：支持 **Windows PowerShell**（`install-ai-cto-skill.ps1`）与 **macOS / Linux Bash**（`install-ai-cto-skill.sh`），均采用软链/Junction 或来源绑定薄插件，零重复副本。

```powershell
# Windows PowerShell：一键安装全部 7 个宿主（Antigravity / Claude Code / Cursor / Codex / ZCode / WorkBuddy / 豆包）
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost all

# 或按需单装指定宿主（支持 antigravity / claude / cursor / codex / zcode / workbuddy / doubao）
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost workbuddy
powershell -ExecutionPolicy Bypass -File .\scripts\install-ai-cto-skill.ps1 -TargetHost doubao
```

```bash
# macOS / Linux Bash：一键安装全部 7 个宿主或指定宿主
bash ./scripts/install-ai-cto-skill.sh --host all
```

> **WorkBuddy / 豆包电脑版零配置导入**：也可直接下载 Release 压缩包，在 WorkBuddy「技能 → 导入技能」或豆包电脑版「工作任务 → 我的技能 → 上传技能」中直接拖入 `.zip` 使用，无需配置环境变量。

同时建议设置用户级环境变量 `AI_CTO_SYSTEM_ROOT` 指向本仓库根目录，详见 [安装与首次使用指南](./docs/GETTING_STARTED.md)。

### 2. 日常使用 CLI 探针

```bash
# 免克隆一键体检（通过 npm / npx 直接运行）
npx ai-cto-system inspect /path/to/project

# 只读体检任意项目（技术栈、>1500/3000 行巨石文件、密钥/SQL 泄露红线、治理新鲜度）
node bin/ai-cto.mjs inspect /path/to/project

# 按规模生成治理骨架（S 仅生成 AGENTS.md + .gitignore；M/L 补齐 STATE/MEMORY；--lang zh|en；加 --with-claude-md 可生成 Claude Code 桥接入口）
node bin/ai-cto.mjs init /path/to/project --tier M --lang zh

# 设计 / 发版 / 交接前硬门禁检查（GATE_PASSED 返回 0，GATE_BLOCKED 返回 1）
node bin/ai-cto.mjs gate /path/to/project --stage delivery

# 从项目记忆提取脱敏经验卡草稿（支持无序列表、编号规则与 --lang zh|en）
node bin/ai-cto.mjs distill /path/to/project --lang zh
```

### 3. 对话中常见唤醒与退出

- **新项目立项**：`我想做一个……先按 AI CTO System 做减法分析、三方案权衡与事前验尸，先不要写代码。`
- **接管老项目**：`请接管当前项目，先运行只读体检并补齐治理文档，不要改业务代码。`
- **继续推进**：`读取 PROJECT_STATE.md 与 PROJECT_MEMORY.md，汇报当前基线并推进下一个已授权任务。`
- **临时退出治理**：`普通模式处理` 或 `AI_CTO_MODE: OFF`

---

## 版本演进与许可证

- **当前版本**：**`v3.6.0`**（全面拓展至 **七宿主原生适配**——新增 **WorkBuddy** 与 **豆包电脑版** 来源校验实目录安装器、CI 校验、`.zip` 拖拽免配环境变量自包含寻址以及豆包纯对话无终端防脑补护栏；延续 `AGENTS.md` 顶部零膨胀 **3 行北极星罗盘**「定星 → 对星 → 验星」防弯路闭环、风险落点式 1 轮独立对抗复审、临时 `git worktree` 隔离、意图+已拍板取舍干净包、`no-op / auto-fix / ask-user` 三级分流停靠、反源码匹配假测试铁律、两段式最终产物验证、不在场拍板单、入口防肥胖与人工审稿校准、12 张脱敏实战避坑卡、`PROJECT_STATE.md` 漂移探针、OIDC 免密钥发布、Electron 8 跳边界探针与七宿主全双语对齐）。
- **历史归档基线**：`v2.1.2` 全量历史治理文档与 Mock 原型已通过 Git Tag `v2.1.2` 永久保留追溯。
- **开源协议**：基于 [Apache License 2.0](./LICENSE) 开源。
