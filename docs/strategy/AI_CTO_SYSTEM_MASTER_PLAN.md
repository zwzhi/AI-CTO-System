# AI CTO System Master Plan

## 2026-09-01 Selective Absorption and Thin Plugin

外部 Codex 长期助手机制审查后，AI CTO 只将项目/仓库指纹隔离、Requested/Runtime/Diagnostic 模型证据分离、Skill 路由预算、Self Evolution 证据门槛与 Proposal Fingerprint 作为既有 Module 的扩展。Plugin 只承担现有 Skill 的版本化分发，不引入第二套 Runtime、Hook、MCP、App、Provider、Memory 或 Evolution。

`v2.1.2` 统一收敛了 `v2.1.0` 薄 Plugin 包装与 `v2.1.1` LTA V7.10.0 七条工程实践，并将宿主执行面扩展为 Codex / ZCode / Antigravity 三宿主通用支持；完整白名单和个人数据排除规则见 [薄 Plugin 设计规格](../superpowers/specs/2026-09-01-ai-cto-plugin-and-selective-absorption-design.md)。

## Execution Feedback Optimization (2026-08-13)

基于近期真实项目反馈，现有 Layer 5 `Execution Routing Governance` 增加了三份文档级辅助标准：

- [Execution Feedback Record Standard](../governance/EXECUTION_FEEDBACK_RECORD_STANDARD.md)：分离建议路由与实际执行，记录可比较的耗时、Token、Context、人工交互和质量字段；
- [Routing Deviation Analysis](../governance/ROUTING_DEVIATION_ANALYSIS.md)：识别流程过重、上下文过载、推理预算过高、能力不可用和安全升级等偏差；
- [Execution Status Reporting Standard](../governance/EXECUTION_STATUS_REPORTING_STANDARD.md)：规定长任务、等待外部服务、阻塞、取消和完成时的可见状态报告。

本次调整属于既有 Execution Routing Governance 的文档扩展，不新增 Phase、Layer、Module 或 Capability，不修改 `AdvisoryExecutionRouter`、Runtime、Permission、Gate、宿主模型设置或 Codex 行为。所有反馈仅作为 Evidence；未知的 Duration、Token、Cost、宿主模型和根因继续标记为 `NOT_CAPTURED` / `UNKNOWN`。当前不自动切换模型、不自动重试、不创建后台监控。

> `SYS-L5-DOC-ACT-001` 已完成第一个受限内部 Capability 激活：`CAP-DOC-0001` 只在任务级显式确认和完整 Preflight 通过后，将 `WAITING_APPROVAL` Workflow 连接至确定性 Documentation Runtime，并返回 Draft Package、Evidence 与 Audit。15/15 专项和 165/165 全量测试通过；成熟度仍为 `INTERNAL_ONLY`，不包含文件、网络、Provider、LLM、Codex、MCP、工具或 Knowledge 写入。

> Phase 10 Self Evolution & Intelligent Optimization Architecture Design 已完成：只复用既有 Runtime、Audit、Evidence、Capability Governance 与 Human Control，定义观察、价值评估、Optimization Proposal 与验证；不新增 Module、Agent、Gate 或自动修改权。详见 [Self Evolution Architecture](../evolution/SELF_EVOLUTION_ARCHITECTURE.md)。

> Phase 10 治理设计现已包含风险驱动的 Optimization Autonomy Model：`AUTO_EXECUTE`、`AUTO_WITH_VALIDATION`、`NOTIFY`、`CONFIRM_REQUIRED` 与 `MANDATORY_APPROVAL` 定义未来执行策略。当前 MVP 仍仅分析与提案，`executionAuthorization: NONE`；这不构成 Runtime、自动执行或既有 Gate 变化的授权。

## Codex Execution Plane Alignment (2026-08-25)

AI CTO System 采用 Governance Plane / Codex Execution Plane 分工。AI CTO 负责使命、记忆、决策、设计、生命周期、Evidence、Audit、Gate 和人类控制；Codex App / CLI / IDE 负责模型、Subagents、Skills、MCP、Plugins、文件 / Shell、Worktree、Goal 和宿主执行。既有 Runtime / Agent / Codex 文档保留为 Internal MVP Evidence、Governance Contract 或 Optional External Runtime Reference，不继续在 AI CTO Core 中复制 Codex 的执行基础设施。详见 [Codex Execution Plane Alignment](../architecture/CODEX_EXECUTION_PLANE_ALIGNMENT.md) 与 [ADR-0033](../adr/ADR-0033-AI-CTO-CODEX-EXECUTION-PLANE-ALIGNMENT.md)。

日常使用入口和 Host Surface 选择统一遵循 [AI CTO–Codex Operating Model](../architecture/AI_CTO_CODEX_OPERATING_MODEL.md)：新项目、已有项目接管、项目续接、普通功能、Subagent、MCP / Plugin、Goal 和 Scheduled Task 均先经过 L0–L4 路由与最小上下文判断，不要求用户反复输入唤醒命令；Host Surface 不可用时必须报告 `NOT_AVAILABLE`，不冒充内部 Runtime 已执行。

系统日常 Context Pack 和主动入口以 [AI CTO Active Operating Core](../architecture/AI_CTO_ACTIVE_OPERATING_CORE.md) 为最小地图；完整能力与剩余风险见 [AI CTO Comprehensive Product Review](AI_CTO_SYSTEM_COMPREHENSIVE_REVIEW.md)。历史 Runtime / Phase 文档按任务读取，不作为全量默认上下文。

当前工作版本为 `v2.1.2`（宿主中立版：Codex / ZCode / Antigravity），v2 基线标签为 `v2.0.0-codex-native`；v1 治理基线由 Git tag `v1.0.0-governance-baseline` 保留。v2 和 Plugin 只优化入口、上下文、分发和宿主对接，不删除历史文档，不改变 Runtime / Provider / Permission / Gate 行为。

## 1. 系统使命

AI CTO System 的使命是帮助个人或组织建立可持续运作的 AI 技术组织，将想法持续转化为可交付、可维护、可进化的产品资产，并通过真实使用、经验沉淀和技术资产复用形成研发复利。

系统不是单纯代码生成工具、聊天机器人、普通项目管理工具或无约束自动化机器人。AI 负责分析、建议和在授权范围内执行；人类保留使命变化、重大资源投入、风险接受、生产发布和架构边界变化的最终决定权。

使命、核心价值与系统边界的权威来源是 [AI CTO System Manifesto](./AI_CTO_SYSTEM_MANIFESTO.md)。

### Master Plan 权威关系

本文件是 AI CTO System 的最高级**总体规划与开发入口**：后续系统级需求首先在这里核对使命、架构、当前能力、路线、扩展规则和 ADR 索引。

它不覆盖下列专门权威来源：

| 对象 | 权威来源 | Master Plan 的职责 |
|---|---|---|
| 为什么存在、价值与边界 | [Manifesto](./AI_CTO_SYSTEM_MANIFESTO.md) | 引用并保持一致，不改写使命 |
| 重大历史决策 | [ADR Index](#10-核心-adr-索引) | 汇总影响，不覆盖历史事实和后果 |
| 当前 Module、Owning Layer 与状态 | [Module Registry](../architecture/MODULE_REGISTRY.md) | 汇总规划视图，发现差异时优先同步 Registry |
| 单项目生命周期状态 | [Project Lifecycle](../protocol/PROJECT_LIFECYCLE.md) | 说明架构关系，不创建或重写状态 |
| 具体执行授权 | 各阶段 Gate、Security Review、Release Gate | 不授予或绕过 Gate |
| 项目连续性与交付进度 | Project Memory、Development Progress | 汇总当前方向，不替代原始记录 |

冲突处理顺序：Manifesto 的使命与边界 → 安全、数据与可逆性 → 已接受 ADR 的历史决策 → Master Plan 的当前总体规划 → Module Registry 的当前事实 → 当前项目的生命周期 Gate。发现不一致时，停止推进、记录差异并更新对应权威来源；禁止选择性引用以绕过约束。

## 2. 五层架构模型

```mermaid
flowchart TB
    L1["Layer 1 · Identity & Memory<br/>身份、用户理解、项目记忆、知识资产"]
    L2["Layer 2 · Decision & Governance<br/>想法、研究、评估、组合、优先级、投资"]
    L3["Layer 3 · Product & Engineering<br/>需求、架构、数据、任务、Git、测试先行、Review"]
    L4["Layer 4 · Operation Lifecycle<br/>测试、发布、接管、维护、Incident、Evolution"]
    L5["Layer 5 · Execution & Intelligence<br/>未来意图入口、运行时、工具、Codex、自动化"]

    L1 <--> |"上下文、Evidence、经验"| L2
    L1 <--> |"决策与工程经验"| L3
    L1 <--> |"状态、事件、复盘"| L4
    L2 --> |"批准目标、优先级、约束"| L3
    L3 --> |"设计、任务、候选基线、证据"| L4
    L4 --> |"结果、风险、反馈、指标"| L2
    L5 -.-> |"受控编排；不拥有业务授权"| L2
    L5 -.-> |"经授权执行；不绕过 Gate"| L3
    L5 -.-> |"经授权执行；不绕过 Gate"| L4
```

Layer 定义稳定职责边界，Module 定义层内可独立治理的能力，Phase 只表示历史交付批次，Lifecycle State 只描述单项目当前状态。四者不得混用。

## 3. Layer 职责

| Layer | 核心职责 | 权威对象 | 主要输出 | 不得做什么 |
|---|---|---|---|---|
| Layer 1：Identity & Memory | 定义身份、理解用户、保存项目事实与可复用知识 | User Brain、Project Memory、Knowledge Base | 可追溯上下文、Evidence、经验 | 用历史记忆替代当前证据、Gate 或用户授权 |
| Layer 2：Decision & Governance | 判断做什么、为什么做、何时做、投入什么资源 | Idea、Evaluation、Portfolio、Priority、Investment | 建议、评分、风险、决策边界 | 直接设计、编码、部署或调用外部工具 |
| Layer 3：Product & Engineering | 把批准目标变成可追溯的产品和工程基线 | PRD、Architecture、Database、Task、Commit、Test 链 | 设计、计划、任务、Review 与开发证据 | 把 Design 或开发完成当作下一阶段自动授权 |
| Layer 4：Operation Lifecycle | 管理测试、发布、接管、维护、故障、演进与退出 | Lifecycle State、Gate、Release、Incident、Evolution | 授权结果、运行证据、运营记录 | 被评分、Dashboard 或自动化绕过 Gate |
| Layer 5：Execution & Intelligence | 管理未来意图接入、运行时、工具和自动化的受控执行 | Capability Contract、运行时审计与权限 | 结构化请求、受控执行和审计 | 决定业务价值、改变 Layer 2 决策或覆盖 Layer 4 Gate |

完整的数据流、边界与理由见 [五层架构](../architecture/AI_CTO_SYSTEM_ARCHITECTURE.md)。

## 4. 当前已完成能力

`Completed` 表示治理规范、模板、目录或登记机制已经建立；不表示已有 Agent Runtime、自动化、真实外部 Capability 或生产执行实现。当前 Module 的精确状态以 [Module Registry](../architecture/MODULE_REGISTRY.md) 为准。

| Layer | 已完成能力摘要 | 当前限制 |
|---|---|---|
| Layer 1 | AI CTO 身份与工作规则、User Brain、Project Memory、Knowledge Governance、Knowledge Registry、知识试点 | 知识试点仅有 2 条 `VALIDATED`、1 条 `VALIDATING`、0 条 `ACTIVE`；没有 RAG 或向量数据库 |
| Layer 2 | Idea Intake、Research、Evaluation、Build vs Buy、Confidence、Approval Gate、Portfolio、Priority、Dependency、Asset、Cost、Dashboard、Investment、Health | 评分与建议不自动启动项目或抵消安全、数据、合规和 Gate 红线 |
| Layer 3 | PRD、需求优先级、Architecture、Database、Agent Design、Traceability、Task、Plan、Git、TDD、Review、Change Impact、Development Gate | 没有任何规则允许跳过 Design、Testing 或人工批准直接编码 |
| Layer 4 | Lifecycle、Initialization、Testing、Security、Release、Deployment、Monitoring、Onboarding、Health、Maintenance、Incident、Debt、Feedback、Evolution、Retirement | 文档治理不等于真实项目已经通过相应门禁或部署 |
| Layer 5 | Capability、Execution Routing、Intent Gateway 治理、Phase 9A / 9B / 9C-1、Phase 9C-2 Runtime Foundation MVP、Phase 9C-3 Agent Contract、Phase 9C-4 确定性 Planner 本地 MVP / Review、Phase 9C-5 Codex Capability Contract 设计、`SYS-L5-HANDOFF-001` 内部控制平面连接，以及仓库权威的 Global AI CTO Skill Gateway | Global Skill 只提供 Codex 发现、意图入口和渐进上下文路由，不使内部 Runtime 自动可调用；Handoff 仍为 `INTERNAL_ONLY`，审批恢复、目标工作区安全与生产执行均未实现 |

已完成的历史基线：Phase 1 Kernel、Phase 2 Operating Protocol、Phase 3 Decision Intelligence、Phase 4 Design Intelligence、Phase 5 Development Execution Intelligence、Phase 6 Testing & Release Intelligence、Phase 6.5 Existing Project Onboarding、Phase 7 Maintenance & Evolution、Phase 8 Portfolio Governance、Architecture Review、Strategic Alignment、Phase 8.2 Capability Governance、Phase 8.3 Knowledge Governance 与 Knowledge Governance Pilot。

## 5. 当前开发路线

| 路线状态 | 内容 | 授权含义 |
|---|---|---|
| 已完成治理基线 | Phase 1–8.5、Architecture Review、Strategic Alignment、Knowledge Governance Pilot | 仅证明相应治理文档或试点已完成 |
| 当前工作 | Controlled Documentation Capability Activation & Execution（`INTERNAL_ONLY`） | 已实现结构化 Intent / Handoff → `WAITING_APPROVAL` → 绑定式确认 → 受限 `CAP-DOC-0001` → Draft Package / Evidence / Audit，并通过 165 项回归；不构成自然语言入口、持久审批、文件写入、外部工具或生产执行 |
| 未启动 | 真实 Capability 激活、真实 Codex/MCP/Tool Calling、持久化、生产交付与自动执行 | 没有相应开发或执行授权 |

Phase 只是历史交付标签和路线元数据，不是 Module、Layer、Lifecycle State 或自动授权。未来候选路线可以标记为 `PROPOSED`、`UNDER_REVIEW`、`APPROVED_FOR_DESIGN` 或 `DEFERRED`，但这些仅为规划结果，不能写入 Module Registry 状态或项目生命周期。

## 6. 未来 Phase 规划

### Phase 8.4：Intelligent Resource & Execution Routing Governance

状态：文档治理和确定性只读 `AdvisoryExecutionRouter` 已完成；自动化、实际模型切换、真实模型/工具调用与执行授权均未启动。

2026-08-06 的[执行档位与证据新鲜度标准](../governance/EXECUTION_PROFILE_EVIDENCE_FRESHNESS_STANDARD.md)落实了既有 Module 的只读扩展：以复杂度确定默认 Reasoning、以风险/可逆性确定最低执行档位、以质量/证据当前性确定验证强度。它不创建新 Module，不自动切换模型、调用工具或改变执行授权；长期语义由 [ADR-0032](../adr/ADR-0032-EXECUTION-PROFILE-AND-EVIDENCE-FRESHNESS.md) 记录。

来源：用户确认的真实使用反馈包括模型耗时、Token 效率与流程过载风险；[EFF-001](../governance/execution_cases/EFF-001-phase-8-4-route-sync-review.md) 提供单案例验证。这些反馈是路线研究输入，不构成量化性能结论或实现授权。

治理边界：在任务类型、风险、质量、预算和时延约束下，输出建议性的 Execution Plan；定义复杂度、Workflow、Capability / Skill / Tool、模型类别、Reasoning、Context、偏好和 Evidence 的选择规则。该方向只消费 Layer 1 的经验与成本证据、Layer 2 的优先级和投资约束、Layer 3 的任务基线及 Layer 4 的运行证据，且不得绕过任何 Gate。

明确排除：当前只读 Router 不接入真实模型路由、直接模型调用、任务队列、限流、Agent 执行、工具调用、自动化、监控服务或外部集成，也不修改 Codex 行为。

### Phase 9C-5：Codex Capability Integration Design

状态：合同与控制边界设计已完成；真实 Codex 接入尚未开始。

目标：将 Codex 限定为 Layer 5 的可替换 `Engineering Capability`，只能经 Capability Adapter 接收一个已经过 Workflow、Permission、Budget 与 Human Control 审核的任务。Runtime 保留控制平面权威；Codex 不得成为 Core、Agent Manager 或 Workflow Controller。

已定义：Capability Contract、Adapter、最小权限、`CONFIRM` 人工控制、Audit、失败处理和只使用 Mock Adapter 的测试计划。[ADR-0024](../adr/ADR-0024-CODEX-CAPABILITY-INTEGRATION.md) 记录该架构决策。

明确排除：未完成 Capability Admission、Evaluation、Registry 或 Activation；未调用 Codex API/CLI、MCP、网络或外部工具；未执行代码分析、修改文件、创建 Commit、接入生产环境或实现自动执行。

后续实现设计：已定义 Local Mock Capability、Adapter Port、Execution Contract、`CONFIRM_REQUIRED` Approval、Registry Flow、Test Plan 和 Mock-only Implementation Gate，并由 [ADR-0025](../adr/ADR-0025-CODEX-CAPABILITY-IMPLEMENTATION.md) 记录。Gate 为 `APPROVED_FOR_IMPLEMENTATION`，但仅限本地 Mock；不构成真实 Codex、Capability Activation、网络、文件修改、Commit 或自动执行授权。

未来如需实现 Runtime 或自动化，必须先提供多个可比较的任务类型、模型、Token、时延、成功/失败、成本、队列/重试/阻塞/人工介入，以及质量、成本、时延和安全权衡证据；同时完成 Mission Alignment、Evidence Review、Feature Classification、Architecture Review、必要 Admission / ADR 与受影响 Gate 分析。

任何后续路线必须先回答“为什么值得进入 AI CTO System”，再回答“属于哪里、如何安全实施”。当前可预见的长期方向仅用于规划检索，不构成承诺或实现计划：

1. 在 Evidence、Mission Alignment 与 Architecture Review 支持下，逐步评估 Layer 5 的运行时和自动化能力。
2. 在独立真实项目中继续验证 Knowledge Governance 的跨项目适用性；不把单项目试点直接提升为通用规则。
3. 通过真实项目使用反馈完善 Portfolio、Capability 和 Knowledge 的治理证据。

任何方向若未取得 `ADMIT_FOR_CLASSIFICATION`，必须保持 `PROPOSED` 或 `DEFERRED`，不得因路线图命名直接成为新 Phase、Module 或开发任务。

## 7. Module 扩展规则

未来扩展必须按以下顺序进行：

1. 先阅读本 Master Plan、Manifesto、[Architecture Principles](./AI_CTO_ARCHITECTURE_PRINCIPLES.md) 和 [Module Admission Criteria](./MODULE_ADMISSION_CRITERIA.md)。
2. 证明使命贡献、核心问题、长期资产、复用价值、复杂度、风险和人类决策点。
3. 取得 `ADMIT_FOR_CLASSIFICATION` 后，在 [Module Registry](../architecture/MODULE_REGISTRY.md) 检索相同职责。
4. 依次选择 `USE_EXISTING_MODULE`、`EXTEND_EXISTING_MODULE`、`CREATE_MODULE_IN_EXISTING_LAYER`、`PROPOSE_NEW_LAYER` 或 `REJECT_OR_DEFER`。
5. 新 Module、Module 移动 / 合并 / 拆分、跨层权威或核心 Gate 变化必须按 [Architecture Evolution Standard](../architecture/ARCHITECTURE_EVOLUTION_STANDARD.md)评审，并在适用时创建 ADR。
6. 更新 Module Registry、Master Plan、SKILL、Project Memory 和 Development Progress；保持单一权威，不复制 Module 事实。

Master Plan 本身是战略 Artifact，不是 Module，不进入 Module Registry。

## 8. 新需求分类流程

```mermaid
flowchart TD
    A["收到系统级新需求"] --> B["读取 Master Plan 与 Manifesto"]
    B --> C["Mission Alignment + Module Admission"]
    C --> D{"ADMIT_FOR_CLASSIFICATION?"}
    D -->|"否"| E["REJECT_OR_DEFER；记录证据和下一动作"]
    D -->|"是"| F["检索 Module Registry、Knowledge、Technical Asset"]
    F --> G{"现有 Module 是否覆盖？"}
    G -->|"完全覆盖"| H["USE_EXISTING_MODULE"]
    G -->|"职责相同但合同不足"| I["EXTEND_EXISTING_MODULE"]
    G -->|"现有 Layer 可承载的新长期职责"| J["CREATE_MODULE_IN_EXISTING_LAYER"]
    G -->|"五层均不适用"| K["PROPOSE_NEW_LAYER + Architecture Review + ADR"]
    H --> L["更新权威文档；执行适用项目 Gate"]
    I --> L
    J --> L
    K --> L
```

每次分类必须使用 [Feature Classification Rules](../architecture/FEATURE_CLASSIFICATION_RULES.md) 的固定字段：Feature / Request、Strategic Admission、Evidence / Confidence、Owning Layer、Existing Module、Classification Result、Cross-Layer Inputs / Outputs、Risks / Redlines、Architecture Review Required、ADR Required、Registry Update 和 Next Action。

## 9. 架构禁止事项

以下行为被禁止：

1. 以路线图、Phase 名称、截止时间、负责人意见、预算或沉没投入代替 Mission Alignment、Evidence 或分类。
2. 为单一功能、模板、一次性 Artifact 或临时项目状态直接创建 Module、Layer 或 Phase。
3. 让一个 Module 拥有多个 Owning Layer，或以跨层需求为理由复制权威数据、评分、状态或 Gate。
4. 用 Master Plan、Portfolio Score、Quality Score、历史 Knowledge、Capability 状态或 Dashboard 取代当前项目 Gate。
5. 把 `Completed` 治理文档解释为 Runtime、Agent、自动化、外部 Capability 或生产授权已经实现。
6. 把单项目经验、一次事件、公开资料或高质量分直接升级为通用最佳实践、`ACTIVE` Knowledge 或强制决策依据。
7. 让 Layer 5 自动化决定业务价值、绕过人类批准、改变 Layer 2 决策或跳过 Layer 3 / Layer 4 证据与门禁。
8. 通过删除、覆盖或静默改写 ADR、Knowledge、Project Memory 或 Registry 来解决冲突。
9. 在未完成 Architecture Review、必要 ADR、Registry 同步和受影响 Gate 的情况下改变系统边界。
10. 将 Phase 8.4 的文档治理完成解释为 Router Runtime、自动化、模型切换、真实工具调用或新的执行授权。

## 10. 核心 ADR 索引

本表索引 AI CTO System 核心仓库中的持续生效 ADR。AI Matrix 等外部项目的产品 ADR 由其独立仓库维护；本仓库只索引影响 AI CTO System 与外部项目边界的 ADR。

| ADR | 主题 | 持续影响 |
|---|---|---|
| [ADR-0001](../adr/ADR-0001-PROJECT-LIFECYCLE-ORDER.md) | Research 与 Evaluation 顺序 | 两阶段均完成后才能进入 Design |
| [ADR-0002](../adr/ADR-0002-PROJECT-EVALUATION-AND-APPROVAL.md) | 评分与立项门禁分离 | 分数不自动批准项目 |
| [ADR-0003](../adr/ADR-0003-DESIGN-AND-DEVELOPMENT-AUTHORIZATION.md) | Design 与 Development 授权分离 | Design 完成不授权编码 |
| [ADR-0004](../adr/ADR-0004-DEVELOPMENT-EVIDENCE-AND-TESTING-AUTHORIZATION.md) | 开发证据与 Testing 授权分离 | 开发完成不自动进入 Testing |
| [ADR-0005](../adr/ADR-0005-TESTING-AND-RELEASE-AUTHORIZATION.md) | Testing 与 Release 授权分离 | 发布门禁不等于部署成功 |
| [ADR-0006](../adr/ADR-0006-EXISTING-PROJECT-ONBOARDING.md) | 已有项目接管 | 旧项目使用独立 Onboarding 入口 |
| [ADR-0007](../adr/ADR-0007-MAINTENANCE-AND-EVOLUTION-GOVERNANCE.md) | Maintenance 与 Evolution 治理 | 长期变化先经 Proposal 与 Gate |
| [ADR-0008](../adr/ADR-0008-PORTFOLIO-GOVERNANCE.md) | Portfolio Governance | 组合治理不改变单项目生命周期 |
| [ADR-0009](../adr/ADR-0009-AI-CTO-SYSTEM-ARCHITECTURE-MODEL.md) | Layer + Module 架构 | Phase、Layer、Module、Lifecycle State 分离 |
| [ADR-0010](../adr/ADR-0010-AI-CTO-SYSTEM-MISSION-ALIGNMENT.md) | 战略使命对齐 | Mission Alignment 先于架构分类 |
| [ADR-0011](../adr/ADR-0011-CAPABILITY-GOVERNANCE.md) | Capability Governance | 能力必须准入、注册、评估和激活后才可调用 |
| [ADR-0012](../adr/ADR-0012-KNOWLEDGE-GOVERNANCE.md) | Knowledge Governance | 知识必须有 Evidence、状态、质量、范围与冲突治理 |
| [ADR-0014](../adr/ADR-0014-EXECUTION-ROUTING-GOVERNANCE.md) | Execution Routing Governance | 路由只输出建议性 Execution Plan；不执行、不绕过 Gate |
| [ADR-0032](../adr/ADR-0032-EXECUTION-PROFILE-AND-EVIDENCE-FRESHNESS.md) | Execution Profile 与 Evidence Freshness | 档位与证据当前性扩展既有路由治理；不授予自动执行或模型切换 |
| [ADR-0015](../adr/ADR-0015-INTENT-GATEWAY-GOVERNANCE.md) | Intent Gateway Governance | 意图分类先于执行路由；低置信度先询问 |
| [ADR-0016](../adr/ADR-0016-DELIVERY-AND-ENVIRONMENT-GOVERNANCE.md) | Delivery & Environment Governance | 交付须覆盖用户环境、配置、文档与支持；不等于部署成功 |
| [ADR-0017](../adr/ADR-0017-AI-CTO-GOVERNANCE-COMPLETION-REVIEW.md) | Governance Completion Review | Runtime 前先验证治理前置条件；不授权实现 |
| [ADR-0018](../adr/ADR-0018-AI-CTO-RUNTIME-ARCHITECTURE.md) | Runtime Architecture | Control Plane First；仅架构合同 |
| [ADR-0019](../adr/ADR-0019-RUNTIME-MVP-SCOPE.md) | Runtime MVP Scope | 以单 Workflow、单 Task、Mock Capability 和 Audit 验证受控闭环；不授权实现 |
| [ADR-0020](../adr/ADR-0020-RUNTIME-FOUNDATION-IMPLEMENTATION.md) | Runtime Foundation Implementation | 先以技术栈中立合同验证薄核心，再在独立授权下进入代码开发 |
| [ADR-0021](../adr/ADR-0021-RUNTIME-FOUNDATION-TECH-STACK.md) | Runtime Foundation Tech Stack | TypeScript + Node.js 24 + node:test + In-memory Port；仅限本地 MVP |
| [ADR-0022](../adr/ADR-0022-SINGLE-AGENT-EXECUTION-DESIGN.md) | Single Agent Execution Design | Planner-first、默认确认；Agent 不拥有执行授权或 Workflow 状态权威 |
| [ADR-0023](../adr/ADR-0023-SINGLE-AGENT-RUNTIME-IMPLEMENTATION.md) | Single Agent Runtime Implementation | 先以确定性 Planner 验证 Agent Runtime 闭环；Plan 版本化且默认等待确认 |
| [ADR-0024](../adr/ADR-0024-CODEX-CAPABILITY-INTEGRATION.md) | Codex Capability Integration | Codex 经可替换 Adapter 作为受控 Capability 接入；真实接入仍需独立准入、实现与授权 |
| [ADR-0025](../adr/ADR-0025-CODEX-CAPABILITY-IMPLEMENTATION.md) | Codex Capability Implementation Design | 先以无副作用 Local Mock 验证 Adapter、Guard 与 Audit 合同；不激活或连接真实 Provider |
| [ADR-0031](../adr/ADR-0031-AI-MATRIX-INDEPENDENT-REPOSITORY.md) | AI Matrix 独立仓库 | AI CTO System 负责开发治理，不拥有外部项目业务源码；两者通过边界合同与外部项目记录连接 |
| [ADR-0033](../adr/ADR-0033-AI-CTO-CODEX-EXECUTION-PLANE-ALIGNMENT.md) | AI CTO / Codex Execution Plane 对齐 | AI CTO 治理 Codex，不在 Core 中复制 Codex 执行层 |
| [ADR-0034](../adr/ADR-0034-AI-CTO-THIN-PLUGIN-PACKAGING.md) | 薄 Plugin 分发与选择性吸收 | Plugin 只包装现有 Skill；外部机制只能作为既有 Module 扩展，不引入第二套 Runtime |

### 使用与维护

后续修改 AI CTO System 自身能力、协议、Module、Capability、Knowledge Governance、工具接入或自动化前，首先阅读本文件，然后按对应专门规则推进。

每次涉及系统边界、Module 状态、完成能力、路线或核心 ADR 的变化，都必须复核本 Master Plan。若无需更新，记录检查结论；若需要更新，必须与 Manifesto、ADR、Module Registry、SKILL、Project Memory 和 Development Progress 保持一致。

本 Master Plan 当前版本已建立同步基线。Phase 9A、9B 与 9C-1 分别完成 Runtime 架构、MVP 范围和实施设计；Phase 9C-2 已实现并测试 Runtime Foundation MVP：TypeScript + Node.js 24、Repository Port + In-memory Adapter、单 Workflow / Task、Mock Capability、Guard、Execution / Audit 与 12 项本地测试。随后的 [Runtime Foundation Review](../runtime/RUNTIME_FOUNDATION_REVIEW_REPORT.md) 结论为 `APPROVED_FOR_NEXT_PHASE`，并登记了 In-memory 持久化、类型校验、状态路径覆盖和未来集成边界等风险。Phase 9C-3 定义 Planner-first Agent Contract；Phase 9C-4 已实现本地 `PlannerAgentPort → DeterministicPlanner` MVP，并完成针对 Audit 合同、`CONFIRM`-only 预检、约束验证和失败路径的受控修正。更新后的 [Deterministic Planner Runtime Review](../runtime/DETERMINISTIC_PLANNER_RUNTIME_REVIEW_REPORT.md) 以 25 项本地测试将 Gate 更新为 `APPROVED_FOR_NEXT_PHASE`。Phase 9C-5 随后完成 Codex Capability 合同设计与 Review，并完成 Mock-only Implementation Design：Codex 只能经 Adapter 作为受控 Capability 使用，Registry Record 仍为 `ABSENT`。Mock-only Gate 为 `APPROVED_FOR_IMPLEMENTATION`，但不表示生产可用，也不授权真实 Codex、LLM、MCP、外部工具、数据库、Web 框架、生产环境、自动执行、文件修改、Commit 或 Capability Activation；这些能力仍须单独准入、设计与授权。
