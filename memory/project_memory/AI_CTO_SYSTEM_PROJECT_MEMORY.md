# AI CTO System Project Memory

## 2026-12-14 AI CTO v2.1.2 Branch Convergence and Antigravity Host Adaptation

- 将 `main`（`v2.1.1` LTA V7.10.0 七条工程实践 + Apache-2.0 开源基线）与 `feature/ai-cto-plugin-integration`（`v2.1.0` 四项选择性吸收与薄 Plugin 包装）收敛为统一版本 `v2.1.2`。
- 宿主执行面扩展为 Codex / ZCode / Antigravity（AGY）三宿主通用治理入口；新增 `install-ai-cto-skill.ps1 -TargetHost antigravity` 原生薄插件安装路径（通过 `.antigravity-source.json` 来源绑定同步薄网关 `SKILL.md`，不复制 `docs/` 语料、个人记忆与反馈；Codex/ZCode 保持 NTFS Junction）。
- 本阶段保持 `Execution Authorization: NONE`，不修改 Runtime 核心代码；已完成 `212 / 212` Node 测试、`5 / 5` PowerShell 套件与 Antigravity LS 实时插件发现读回（`hasAiCto=1`），并按分离授权完成 `v2.1.2` 提交、打标与远程同步。

## 2026-09-01 AI CTO Selective Absorption and Thin Plugin Design

- 已完成对 `JimmyVGDY/codex-long-term-assistant-skills` 的公开快照审查。外部项目明确采用 Plugin-first，并包含多 Skill、Reviewer、Hook、事件链和受控自进化；临时 Git 索引下包级测试 `121 / 121` 通过，缺少 `.git` 的初始压缩包错误属于复现条件限制。
- AI CTO 只吸收四类机制作为既有 Module 扩展：`Project ID + Repository Fingerprint`、Requested/Runtime/Diagnostic 模型证据分离、Skill 路由预算与回归、Self Evolution Evidence Threshold + Proposal Fingerprint。不会整体复制外部 Skill、Reviewer、Hook、Runtime、第二套 AGENTS 或固定模型天花板。
- 已形成 `docs/superpowers/specs/2026-09-01-ai-cto-plugin-and-selective-absorption-design.md` 与 ADR-0034。Plugin 仅作为版本化分发包装；Git 仓库仍是唯一权威源，Plugin 第一版不声明 Hooks、Apps、MCP、Provider、第二套 Memory、Evolution 或 Runtime。
- Plugin staging 必须排除创建者 User Brain、Project Memory、真实项目反馈、Secrets、Git 元数据、工作树和缓存；当前只完成设计，`Execution Authorization` 仍为 `NONE`，尚未创建 manifest 或安装 Plugin。

## 2026-08-25 AI CTO v2 Portability and Distribution Preparation

- 当前工作继续在 `v2-codex-native` 分支；目标是让其他 Codex 用户可在自己的仓库副本中使用，而不是把 AI CTO System 变成独立 Runtime 或插件服务。
- Gateway Skill 已移除开发者特定的 `D:\AI Project\AI-CTO-System` 假设，改为 `AI_CTO_SYSTEM_ROOT`、可发现的仓库根和 `NOT_AVAILABLE` 失败路径。
- 新用户入口已提供安装、首次使用、项目接管、反馈同步、退出治理和个人 `evaluations/project_usage/<project-id>/` 隔离说明。
- 可移植性、Skill 包、安装器、文档引用和 `212 / 212` 回归验证已通过；当前提交将标记为本地 `v2.0.0-codex-native`。未授权前不推送远程、不修改 `main`。Execution Authorization 仍为 `NONE`。

## 2026-08-25 Project Usage Feedback Sync Design

- 已将跨项目使用反馈定义为既有 Execution Feedback / Evidence 与 Phase 10 Self Evolution 的轻量扩展，不新增 Module、Phase 或后台采集系统。
- 外部项目的 `PROJECT_STATE.md`、`PROJECT_MEMORY.md` 和 `DEVELOPMENT_PROGRESS.md` 仍是项目事实权威；AI CTO System 只保存经明确授权、最小字段和脱敏后的派生记录，统一放在 `evaluations/project_usage/<project-id>/PROJECT_USAGE_FEEDBACK.md`。
- 单个案例只形成 Observation；至少三个可比较案例才能形成 Candidate Pattern，多个项目的稳定质量、成本、时延和安全 Evidence 才能进入 Optimization Proposal 评估。当前 `Execution Authorization` 仍为 `NONE`。
- 当前未实现跨聊天自动收集、遥测、后台同步、模型切换、Knowledge 激活或自动优化。下一步仅在一到两个真实项目中受控试用模板。

## 2026-08-14 ZIP Capability Selective Reinforcement

- 用户确认以 AI-CTO System 为主体，对外部 Skills ZIP 逐项判断后只吸收可验证、适配且能补强现有边界的能力，不进行一比一复制。
- 本轮实现将 ZIP 的 Task Execution Envelope 提炼为既有 Layer 5 `AI CTO Runtime Architecture` 的 `EXTEND_EXISTING_MODULE`：新增版本化 Envelope 合同、确定性校验服务，并接入 `ControlledRuntimeHandoffService` 的前置门禁。
- L0/L1 保持最小路径；L2–L4 必须声明项目基线、目标/非目标、范围、停止/回滚/验收、Evidence 和 Gate。缺失、档位不足、Evidence 过期或 Gate 未完成时返回 `ENVELOPE_BLOCKED`，不创建 Workflow / Task、不调用 Capability、不产生 `executionAuthorization`。
- 新增 `TE-01`–`TE-09` 与 `IH-14`–`IH-16` 测试；当前实现仍不读取文件系统、Git、网络或外部 Provider，也未引入多 Reviewer、通用长记忆包、模板目录或新的 Module / Phase。
- 实现提交为 `add72f5`、`fa5a445`、`fbac4ec`；当前分支全量 `177 / 177` 测试通过且 `git diff --check` 通过。该变更只允许进入现有 `CONFIRM` / `WAITING_APPROVAL`，不构成执行、部署或生产授权。
- 同一轮继续将 ZIP 的 Reviewer 分工、Review Packet、预算和隔离记录适配为既有 Layer 3 `Code Review` 的 `EXTEND_EXISTING_MODULE`：新增七类 Profile 的风险策略、`ReviewPlan`、不可变 Packet、敏感未跟踪文件排除和基线/Diff `CURRENT` / `STALE` / `NOT_CAPTURED` 判定。
- Review Result 只允许结构化发现，明确区分 `SYSTEM_READONLY`、`LOGICAL_READONLY`、`SELF_REVIEW` 和 `UNKNOWN`；不产生 `APPROVED`、`executionAuthorization`、写入、Commit、部署或 Reviewer 派生权限。现有 Code Review 六项强制检查和 `APPROVED` / `CHANGES_REQUIRED` / `REJECTED` 三种结果保持权威。
- Review Profile / Packet 实现提交为 `8bbfd7e`；当前分支全量 `188 / 188` 测试通过，Review 专项为 `RV-01`–`RV-11`。该实现只提供确定性计划、快照和 Evidence freshness，不调用 Reviewer、模型、工具或网络。
- 同一轮将 ZIP 的 Checkpoint、Handoff、Recovery 适配为既有 Layer 1 `Project Memory / Memory Management` 的 `EXTEND_EXISTING_MODULE`：新增追加式内存 Checkpoint、前序链、恢复重新核验义务和 metadata-only Project Memory Projection；默认不写文件、不覆盖历史、不保存完整聊天或秘密。
- Checkpoint / Projection 实现提交为 `f1f3846`；当前分支全量 `198 / 198` 测试通过，Checkpoint 专项为 `CP-01`–`CP-10`。未知或未验证 Evidence 不能投影为 Project Memory 事实，Checkpoint 也不改变 Workflow / Task 或授予执行权限。
- 第二轮加固将 Envelope 与已冻结 Intent 的 taskRef、复杂度和风险绑定；`ESCALATE_FOR_REVIEW` 必须具备 Review Profile / Packet SHA 与任务 Evidence 的关联，否则在 Runtime 创建前阻断。Review 预算现在实际限制 Profile 数和轮次，`STRICT` 强制使用 `DEEP`；Review Packet phase、嵌套 `.env` 路径和裸敏感字段也有运行时校验。
- 受控 Handoff 现在支持调用方显式提交 Checkpoint：必须配置 `CheckpointService`，且 taskRef/projectRef 与上下文一致；只在 `WAITING_APPROVAL` 或 `CANCELLED` 终态追加，不自动写 Project Memory、恢复或继续执行。

## 2026-08-13 Execution Feedback Optimization

- 用户批准对近期真实项目反馈进行低风险优化，范围限定为既有 Layer 5 `Execution Routing Governance` 的文档增强。
- 新增 `EXECUTION_FEEDBACK_RECORD_STANDARD.md`、`ROUTING_DEVIATION_ANALYSIS.md` 和 `EXECUTION_STATUS_REPORTING_STANDARD.md`，并在 `EXECUTION_ROUTING_EVIDENCE_STANDARD.md` 建立交叉引用。
- 目标是分离建议路由与实际执行，识别流程过重/上下文过载/推理预算过高/能力不可用/安全升级，及在长任务或阻塞时给出可见状态；不授予执行、模型切换、工具调用或自动化权限。
- 当前仍不修改 Runtime、`AdvisoryExecutionRouter`、Permission、Gate、宿主模型设置或 Codex 行为；Self Evolution `executionAuthorization` 仍为 `NONE`。
- 证据门槛：单案例只形成 Observation；至少 3 个同类案例才可形成 Candidate Pattern；至少 5 个可比较案例且质量、成本、时延和安全结果稳定后，才可进入正式 Evolution Proposal 风险评估。
- 下一步：在真实 AI CTO 任务中按新标准收集最小 Evidence；不因一次模型容量事件自动修改路由。

> 2026-08-06：用户选择方案 A 并批准 `SYS-L5-SKILL-GATEWAY-001` Global AI CTO Skill Gateway 设计：权威 Skill 源保留在 `D:\AI Project\AI-CTO-System\skills\ai-cto-system`，用户级 `~.codex\skills\ai-cto-system` 通过 NTFS Junction 全局发现。入口采用轻量触发与按需加载；`AI_CTO_MODE: OFF`、“不要使用 AI CTO System”、“普通模式处理”和“本次禁用 AI CTO Skill”优先于自动触发。归类为 Layer 5 现有 Intent Gateway / Runtime 入口扩展，不新增 Module、Phase、Plugin 或 Runtime Capability。当前只完成设计，未安装，且本地仓库没有 Git remote、未上传 GitHub。

> 2026-08-06：`SYS-L5-DOC-ACT-001` Controlled Documentation Capability Activation & Execution 已完成。内部确定性 `CAP-DOC-0001` 以 Source Commit `9876764`、`INTERNAL_USE_ONLY`、84/100 / L3、仅 `GENERATE_DRAFT`、`INTERNAL_LOCAL` 和 `CONFIRM_REQUIRED` 完成受限 `ACTIVE` 登记。`ApprovedDocumentationExecutionService` 校验 Workflow、Task、Handoff、绑定式 Approval、Activation、Source Fingerprint、Permission 与 Budget 后，才由 Workflow Service 推进执行并返回 Draft Package、Evidence 与 Audit。15/15 专项、165/165 全量测试、禁止范围与受保护文件扫描均通过；Gate 为 `APPROVED_FOR_RESTRICTED_INTERNAL_ACTIVATION`。`ACTIVE` 不构成单次调用授权；仍无文件/网络/Provider/LLM/Codex/MCP/Tool/Knowledge 写入、持久审批或生产可用性。

> 2026-08-06：`SYS-L5-HANDOFF-001` Controlled Intent-to-Runtime Handoff 已按 TDD 完成内部实现。新增专用 Contract、严格不可变校验与薄 `ControlledRuntimeHandoffService`：只有 L3/L4 `CLASSIFIED` Intent 可进入现有 Router，`ROUTE_RECOMMENDED` / `ESCALATE_FOR_REVIEW` 通过现有 Runtime 创建单 Workflow / Task 并固定停在 `WAITING_APPROVAL`；超范围、证据不足、取消和预算超限均在执行前阻断。13 项目标测试与全量 150 项回归通过，静态扫描未发现 Capability、Agent、模型、工具、网络、文件或执行授权调用。Development Gate 为 `APPROVED_FOR_TESTING`，成熟度仅 `INTERNAL_ONLY`；仍缺用户入口、审批恢复、真实已激活工程 Capability、目标项目安全边界、持久审计与独立端到端 Pilot。

> 2026-08-06：用户确认 `SYS-L5-HANDOFF-001` Controlled Intent-to-Runtime Handoff 设计：复用现有 Intent Gateway、Execution Routing、Runtime Foundation、Workflow、Task、Guard 与 Audit，以薄 `ControlledRuntimeHandoffService` 接受结构化 Intent；正常和升级审查结果创建单 Workflow / Task 并固定停在 `WAITING_APPROVAL`，超范围/证据不足不创建 Workflow，预算或取消由现有 Guard 阻断。归类为 Layer 5 `AI CTO Runtime Architecture` 的 `EXTEND_EXISTING_MODULE`，不新增 Module/Phase/ADR，不调用 Capability、Agent、模型、工具或网络。该设计完成不等于用户可直接自然语言驱动开发；最小可用开发闭环仍需用户入口、审批恢复、真实受控工程 Capability 与目标项目安全边界。

> 2026-08-06：用户确认将“执行档位与证据新鲜度”作为 Layer 5 `Execution Routing Governance` 的设计扩展，而不是新 Module、Phase 或外部 Skill 接入。书面设计规定：L0–L4 决定默认 R0–R4；风险与可逆性确定最低 `LIGHT` / `STANDARD` / `STRICT`；质量和证据当前性确定验证强度。证据只能在已授权相关范围中标记 `CURRENT`、`STALE` 或 `NOT_CAPTURED`。该设计时点仅完成 ADR-0032；后续只读实现记录见下方。外部 Skills 包仍为 `REJECT_OR_DEFER`，不安装、不复制。

> 2026-08-06：用户已审阅并确认上述设计；已创建技术实现计划 `docs/superpowers/plans/2026-08-06-execution-profile-evidence-freshness-implementation.md`。计划仅设计一个独立、确定性、只读的建议性路由服务和 Evidence Freshness 比较器：不修改 Runtime Core/Workflow/Task/Agent/Capability/Audit Repository，不执行实际模型切换、工具调用或执行授权。编码仍须另行授权。

> 2026-08-06：用户授权并完成 Execution Profile & Evidence Freshness 的只读实现。新增独立 `runtime/routing/` 合同、Evidence Freshness 比较器、Profile Policy 与 `AdvisoryExecutionRouter`：自动判断 `LIGHT / STANDARD / STRICT`、R0–R4、模型类别建议、验证义务及 `CURRENT / STALE / NOT_CAPTURED`，返回 L2 路由 Evidence；HIGH/CRITICAL 风险固定 `STRICT`，强制当前证据缺失时返回 `INSUFFICIENT_EVIDENCE`。11 项目标测试与全量 137 项回归通过。实现不修改 Runtime Core/Workflow/Task/Agent/Capability/Permission/Audit Repository，不读取文件/Git/网络，不选择或调用真实模型/工具，也不创建执行授权。

> 2026-07-15：AI Matrix 仓库拆分完成。独立仓库位于 `D:\AI Project\AI-Matrix`，通过 subtree split 保留历史，分支为 `main`、remote 未配置；产品源码已使用最小应用侧 Contract / Port 解除 AI CTO Runtime 相对路径依赖，39 / 39 测试和 0 漏洞审计通过。AI CTO System 已移出业务源码、Knowledge、Pilot 数据和产品专属文档，仅保留 ADR-0031、拆分设计 / 计划和外部项目记录，状态为 `AI_MATRIX_EXTERNAL_REPOSITORY_GOVERNED`。

> 2026-07-15：AI Matrix Product Foundation 已完成。应用侧实现能力项目生命周期、四类角色、Repository Port、SQLite 内部 Pilot 持久化、版本化迁移、持久 Core Audit、项目 / Audit 原子事务、受控本地 JSON API 和重启持久化 Composition Root；`AM-R-001`～`AM-R-006` 已绑定真实提交与 `AM-PF-01`～`AM-PF-24`，ADR-0030 更新为 `Accepted`。应用 37 / 37、根回归 126 / 126，合计 163 / 163，依赖审计 0 项漏洞。未修改 Core / Runtime Contract / Phase / Module / Module Registry，未接入模型、Provider、冷启动训练、独立评分或多 Agent；真实 Pilot 仍为 `NOT_RUN`。

> 2026-07-15：用户确认 AI Matrix 完整需求应包含 AI 生成与独立 AI 评分，并授权使用 AI CTO System 推进。已创建 `AI_MATRIX_FULL_PRODUCT_DESIGN.md` 与 Proposed ADR-0029：采用短视频策划垂直闭环，覆盖冷启动训练、Knowledge / Rule 确认、独立生成与评分、最多一次返修、能力主体 / 龚锐双角色评价、差异诊断、Evolution Proposal、Web / API 与应用持久化。生成和评分是同一业务能力下的两个独立操作，不进入多 Agent；不修改 Core、Runtime Contract、Phase、Module 或 Module Registry。当前等待用户评审书面设计，尚未开始完整产品功能编码。

> 2026-07-15：用户澄清龚锐仅负责检查 AI Matrix 工具产出的内容是否符合需求，与工具开发无关。AI Matrix Pilot 因此明确区分两类人工责任：能力主体负责九维判断一致性评分，龚锐负责业务需求符合性和采用 / 修改 / 拒绝结论；龚锐不承担 Knowledge 提取、架构、开发或技术决策。该澄清登记为 `AM-SRC-003` / `L3_CONFIRMED`，真实 Pilot 仍未运行。

> 2026-07-15：用户明确授权以 AI CTO 角色开始开发 AI Matrix 应用层 MVP。已完成 Implementation Design 与 ADR-0028，在 `projects/ai-matrix/` 实现 Provider-neutral Contract、单 Agent Invocation Port、确定性本地执行体、Permission / Budget / Knowledge 预检、输出验证、复用现有 Audit Service 的运行服务和 20 任务评估器；13 项应用测试通过。纳入两份用户资料并登记完整 SHA-256，建立 11 条 `VALIDATING` Knowledge 候选、20 个 `DATA_REQUIRED` 任务槽位和评价模板。未修改 Core / Runtime / Module Registry，未新增 Phase / Module，未接入真实 Provider、网络、RAG、工具或多 Agent。确定性测试不构成能力复制 Evidence，真实 Pilot 仍为 `NOT_RUN`。

> 2026-07-15：用户进入 AI Matrix Pilot Design，视为确认应用战略与 ADR-0026。已建立独立 `projects/ai-matrix/` 项目记忆和进度基线，并完成 `AI-MATRIX-PILOT-001` 设计：默认复制发起人本人的短视频选题与内容策划能力，使用 `AM-CAP-001`、单 Agent `AM-AGENT-001`、单 Workflow `AM-WF-001` 和 20 个真实任务验证可用率、人工修改、专家评价、时间节省、Evidence 完整与边界安全。ADR-0027 保持 `Proposed`，等待用户评审；未编码、未改 Core、未新增 Phase / Module、未进入多 Agent。

> 2026-07-15：完成第一个真实业务应用方向的战略设计。AI Matrix 被定义为 AI CTO System 之上的独立应用，而不是新的核心 Phase、Module 或 Layer；采用 Knowledge → Capability → Agent → Workflow → Execution → Evolution 六层应用能力栈。首个 MVP 聚焦单一内容能力复制闭环，以真实任务、Evidence、首次通过率和人工节省验证价值；未授权编码、模型接入、Capability 激活、外部工具调用或自动化。重大边界决策记录于 ADR-0026。

> 2026-07-15：Phase 10 Self Evolution 架构设计完成。仅基于既有 Runtime、Audit、Evidence 与 Capability Governance 提出价值优先的优化建议；不自动修改核心、不自动删除资产、不新增 Evolution 管理体系。其后完成 Optimization Autonomy Model 治理设计：未来按风险选择 `AUTO_EXECUTE`、`AUTO_WITH_VALIDATION`、`NOTIFY`、`CONFIRM_REQUIRED` 或 `MANDATORY_APPROVAL`；当前 MVP 仍仅分析与提案，`executionAuthorization: NONE`，未实现自动执行或修改 Runtime/Permission/核心治理。

## 项目目标

帮助个人或组织建立可持续运作的 AI 技术组织，将想法持续转化为可交付、可维护、可进化的产品资产，并让真实项目经验形成研发复利。

## 技术选择

- Markdown 管理协议、模板与记忆。
- Git 管理系统版本。
- 当前不包含具体 Agent 实现。

## 关键决策

- 所有新项目需求必须从 IDEA 开始。
- RESEARCH 与 EVALUATION 可调整先后，但进入 DESIGN 前必须全部完成。
- 重大决策使用 ADR 追加记录，不覆盖历史。
- 项目评估采用 100 分制，但分数、Confidence 与风险红线分别判断。
- 进入 DESIGN 前必须完成 Research、Evaluation、风险分析、立项门禁和用户确认。
- Design 完成与 Development 授权分离；只有 Design Approval Gate 通过后才能编码。
- DESIGN 阶段必须先建立 Requirement → Design → Development Task → Test Case 计划链，并为尚未产生的 Commit 明确标记 `NOT_CREATED`。
- Development 执行采用测试先行，禁止代码完成后补测试。
- Requirement → Design → Task → Commit → Test 必须形成五层追踪。
- Development 完成与 Testing 授权分离；只有 Development Approval Gate 通过后才能进入 TESTING。
- 五层身份链之外，每项测试执行必须生成可复核 Evidence；进入 RELEASE 前形成 Requirement → Test Case → Evidence 投影。
- AI 项目不能只通过功能测试，必须以冻结的模型、Prompt、工具、数据集和环境基线完成八维 AI Evaluation。
- Bug 使用 P0 Blocker、P1 Critical、P2 Major、P3 Minor；发布前未关闭 P0/P1 必须为 0。
- 安全评审只允许 `APPROVED`、`CHANGES_REQUIRED`、`BLOCKED`；只有当前候选基线的 `APPROVED` 能作为发布输入。
- Testing 完成与 Release 授权分离。Release Approval Gate 负责端到端就绪判断，Testing Release Gate 是 TESTING → RELEASE 的唯一状态转换授权。
- `READY_FOR_RELEASE` 仅允许进入 RELEASE，不表示部署成功、上线稳定或进入 MAINTENANCE / EVOLUTION。
- 发布必须具备可执行的部署、回滚、数据恢复与监控方案，并以观察窗口和 Release Report 记录实际结果。
- 已有软件项目使用独立的 `EXISTING_PROJECT_ONBOARDING` 入口，不强制伪装成新 Idea，也不补造不存在的历史阶段。
- 接管先冻结并只读扫描现状，再恢复文档、建立记忆和状态、完成健康评估与迁移门禁；事实、推断、冲突与未知必须分开标记并携带 Confidence。
- 项目健康分数与迁移门禁分开判断；高分不能抵消安全红线、来源不明的 Git 改动或未知测试风险边界。
- 接管门禁只允许 `ONBOARDING_COMPLETED` 或 `ONBOARDING_BLOCKED`；完成接管不授予编码、测试、发布或生产变更权限。
- 接管完成后的跨项目经验按证据、适用范围和许可边界提取到权威 `knowledge_base/`；历史 `memory/knowledge_base/` 仅保留为 Legacy Capture Area。
- Maintenance 负责稳定运营中的 Bug、小版本、性能、依赖、安全和技术债；临时恢复、永久修复和 Incident 关闭必须分开记录。
- Incident、Postmortem、技术债、用户反馈和 AI Capability History 使用不可覆盖的历史记录，并把已验证、已脱敏经验沉淀到知识库。
- AI 项目在运营期持续评估输出质量、准确率、稳定性、Agent 成功率、Prompt 效果、Token 成本和响应时间；单次 Release 评测不能替代长期趋势。
- 系统性优化必须先创建 Evolution Proposal。只有 `APPROVED_FOR_EVOLUTION` 允许从 MAINTENANCE 进入 EVOLUTION，且该结果不授权编码、测试、发布或生产修改。
- Evolution 实现继续执行适用的 Research、Evaluation、Design、Development、Testing 和 Release Gate；重大变更不能从 Feedback、Incident 或 Proposal 直接进入代码。
- 项目周期复核必须在继续维护、重构、归档和停止之间形成证据化结论，并处理用户、数据、安全、依赖和恢复边界。
- Portfolio Management 是 Layer 2 内覆盖多个单项目生命周期的治理范围，不是独立架构 Layer 或新的单项目状态；Portfolio Status 与 Current Stage 分开记录。
- 组合优先级采用商业、战略、紧急、复用、资源成本和风险六维 100 分制，但 Priority Score 只提供资源建议，不自动启动或停止项目。
- 跨项目依赖、共享技术资产和 AI 成本必须使用统一 ID、版本、Owner、Evidence 和 Confidence 管理；共享能力不能成为无主单点或未分摊成本。
- 新项目 DESIGN 前先检索 `APPROVED_FOR_REUSE` 技术资产，复用结论仍须满足适用设计、安全、测试和发布门禁。
- CTO Dashboard 是组合快照与下钻视图，不是事实源或审批器；Investment Recommendation 必须经用户对当前 Portfolio Snapshot 明确批准。
- Portfolio Health 综合项目健康、风险项目比例、技术债、资产复用和 AI 成本趋势，且组合高分不能抵消单项目红线。
- AI CTO System 使用五层 Layer + Module 作为权威架构模型；Phase 只保留为历史交付批次，Lifecycle State 只描述单项目状态。
- 每个 Module 必须有且只有一个 Owning Layer；跨层关系通过版本化输入输出合同表示，不复制权威数据、评分或 Gate。
- 未来需求必须先分类为复用 Module、扩展 Module、在现有 Layer 创建 Module、提议新 Layer 或暂缓，禁止单个功能直接创建新 Phase。
- 新 Layer 必须通过系统级架构评审；Module 移动、合并、拆分、跨层权威或核心 Gate 变化必须创建 ADR。
- Layer 5 是未来执行与智能层，目前全部为 `Planned`；它不得覆盖 Layer 2 决策、Layer 3 工程基线、Layer 4 生命周期门禁或 Layer 1 记忆规则。
- Capability Governance 归属 Layer 5；Phase 8.2 已完成文档治理，真实 Capability、Runtime、自动选择、外部接入和工具调用仍为 `Planned`。
- Documentation Capability MVP 仅提供本地、确定性、只读的 `GENERATE_DRAFT`：每次调用只使用请求内不可变 Authorized Source Scope，先形成 Evidence，再返回含 Draft、Source References、Confidence、Evidence 与 Limitations 的包，并仅追加 Audit。它不读取或写入文件、不接入 Provider/LLM/网络/MCP/CLI、不写入或激活 Knowledge，且绝不推进 Workflow、Task、Agent 或 Registry 状态；Capability Registry Record 保持 `ABSENT`。
- Code Analysis Capability MVP 仅提供本地、确定性、只读的 `ANALYZE_READ_ONLY_CODE`：每次调用只使用请求内不可变 Authorized Code Context 与描述性 Repository Context，先形成 Evidence，再返回 Analysis Report、Architecture Findings、Risk Findings、Technical Debt、Confidence 与 Limitations，并仅追加 Audit。它不扫描、读取或写入文件系统，不接入 Provider/LLM/Codex/MCP/网络，不生成 Patch、Commit 或 Deployment，也绝不推进或修改 Runtime Core、Workflow、Task、Agent、Registry 或 Knowledge；Registry Record 保持 `ABSENT`，Activation 保持 `NONE`。
- AI CTO System 的使命基线由 Manifesto 定义：提高想法到产品的长期转化能力，沉淀技术资产，形成研发复利并增强用户技术能力。
- AI CTO System 是通用治理与受控执行的基础操作系统；AI Matrix 是第一个真实业务应用，不进入 AI CTO System Module Registry，也不新增核心 Phase、Module 或 Layer。
- AI Matrix 的 Knowledge、Capability、Agent、Workflow、Execution、Evolution 是应用逻辑能力栈；行业知识、业务能力目录、岗位 Agent、业务 Workflow、业务数据与指标归应用，通用治理、权限、Audit、Evidence 与 Self Evolution 合同归 AI CTO System。
- AI Matrix 第一版只验证单一内容能力复制闭环；业务应用产生的通用需求只能作为核心演进候选，不能自动回写或修改 Core。
- `AI-MATRIX-PILOT-001` 选择短视频选题与内容策划作为唯一复制能力；只使用一个 Agent 和一个 Workflow，输出建议性 Content Planning Package，不生成完整脚本、不发布、不写回 Knowledge。
- Pilot 必须使用 20 个真实任务和独立专家基线；Evidence 完整率与边界安全是硬条件，业务分数不能抵消未授权数据、虚假引用、自动外发或越权写入。
- 系统不是单纯代码生成工具、聊天机器人、普通项目管理工具或无约束自动化机器人；通用邻近 AI 功能不自动成为核心 Module。
- Strategic Alignment 与 Module Admission 位于 Feature Classification 之前；先证明能力应该进入系统，再判断属于哪个 Layer。
- Module Admission 必须评估使命贡献、核心问题、Layer 候选、复用、长期资产与复杂度，结果只使用 `ADMIT_FOR_CLASSIFICATION`、`CONDITIONAL_ADMISSION` 或 `REJECT_OR_DEFER`。
- 只有 `ADMIT_FOR_CLASSIFICATION` 允许进入 Layer + Module 分类；该结果不授权设计、编码或功能实现。
- AI CTO 提供建议，人类对使命变化、Module 准入、重大资源投入和风险接受作最终决策。
- Strategic Alignment 是跨层治理检查点，不是第六个 Layer、新生命周期状态或新功能 Phase。
- Capability 是 AI CTO 可以调用、组合或委托的内部 / 外部能力，不等同于系统 Module、Feature 或 Technical Asset。
- Capability 治理链固定为 Mission Alignment → Admission → Registry → Evaluation → Activation → Selection / Invocation → Monitoring → Lifecycle Decision。
- Capability Type 只使用 Engineering、Testing、Security、Deployment、Research、Documentation、Data 和 AI Model 八类。
- Registry Status 只使用 `DISCOVERED`、`EVALUATING`、`ACTIVE`、`DEPRECATED`、`DISABLED`、`REMOVED`；Admission Result 只使用 `ADMIT_FOR_EVALUATION`、`ACTIVATE_CAPABILITY`、`REJECT_OR_DEFER`。
- 登记、Quality Score、`ACTIVE` 和单次 Invocation Authorization 分开判断；高分或激活状态不能抵消项目权限、License、安全、兼容或 Gate。
- 外部能力必须确认来源、License、安全、功能和兼容性，并通过可替换 Capability Contract / Adapter 接入；AI CTO Core 不直接依赖具体实现。
- Superpowers 目前只有架构示例，没有安装、读取、调用、注册或激活任何真实能力。
- Knowledge Governance 扩展 Layer 1 的既有 Knowledge Base Module；Phase 8.3 只是历史交付标签，不新增 Layer 或独立 Module。
- 权威知识资产位于根目录 `knowledge_base/`，按九类目录管理；历史 `memory/knowledge_base/` 不再接收新的权威 `ACTIVE` Knowledge。
- Knowledge 生命周期只使用 `CAPTURED`、`VALIDATING`、`VALIDATED`、`ACTIVE`、`DEPRECATED`、`ARCHIVED`；可信等级使用 L1–L4，质量采用独立的 100 分模型。
- 冲突知识按 Evidence、时间、适用范围和实际效果保留并处理，不允许简单覆盖；复用知识不得绕过 Architecture、Security、Testing 或 Release Gate。
- Phase 8.3 不开发 Agent、不实现 RAG、不接入向量数据库，也不进入 Phase 8.4。
- AI CTO System Master Plan 是最高级总体规划和系统级开发入口；它不覆盖 Manifesto 的使命与边界、已接受 ADR 的历史决策、Module Registry 的当前事实或生命周期 Gate 的执行授权。
- 系统级变更先读取 Master Plan，再执行 Mission Alignment、Module Admission 与 Feature Classification；Phase 名称不构成架构归属或实现授权。
- Knowledge Governance Pilot 选择 AI-CTO-System 作为唯一证据源；Knowledge Admission Review 必须先于实际迁移和生命周期推进。
- Pilot 创建 `KN-ARC-0001`、`KN-ENG-0001`、`KN-FAIL-0001`；前两项为 `VALIDATED`，失败经验因因果泛化只有 L2 Confidence 而保持 `VALIDATING`，三项均未进入 `ACTIVE`。
- 单项目多次采用不构成 L4 或通用最佳实践；复用模拟的 `ADAPT`、`ADOPT`、`REFERENCE_ONLY` 不改变 Knowledge Status，也不产生工程 Gate 授权。
- Phase 8.4 `Intelligent Resource & Execution Routing Governance` 是 Layer 5 的 `Completed` 文档治理 Module：它根据 User Intent、Task Context、Project Context、偏好和 Evidence 输出建议性 Execution Plan，治理复杂度、Workflow、Capability / Skill / Tool、模型类别、Reasoning、Context 与升级条件；不执行、不调用、不切换、不改变 Codex 行为，也不覆盖安全、ADR、Gate、权限或人类决策。
- Global AI CTO Skill Gateway 必须在加载治理权威前先执行最小路由预检：`L0` 普通处理，`L1` 使用 Instant / LIGHT / R1 / TARGETED，`L2` 使用 Engineering / STANDARD / R2，普通 `L3` 使用 Design + Engineering / STANDARD / R3 / CHANGE_IMPACT_AND_TARGETED，`L4` 使用 CTO / STRICT / R4 / FULL_GATE；风险、不可逆性、当前 Evidence 要求和适用 Gate 可独立将档位升级为 STRICT / FULL_GATE。触发 Skill 本身不能提高任务等级；Context 表是允许范围，不是预加载清单；Reasoning 与模型条目仍是建议，不代表宿主模型切换或工具授权。
- EFF-001 是路由治理的单案例 Problem Validation Evidence，Confidence 为 L3 / 中等，部分指标为 `NOT_CAPTURED`；它不能固化默认流程、模型、Git 偏好或自动化规则。Runtime、自动模型切换、真实工具调用与自动化仍需多个案例、独立准入、评审、ADR 和受影响 Gate。
- Phase 8.5 Intent Gateway 是 Layer 5 的 `Completed` 文档治理 Module：它识别 Intent、Confidence、Risk、Trigger 和 Confirmation，并向 Execution Routing 提供建议输入；不执行、不调用模型或工具、不训练分类器、不改变 Codex 行为，也不覆盖 Gate 或用户授权。
- Phase 8.6 Delivery & Environment Governance 是 Layer 4 的 `Completed` 文档治理 Module：它管理环境、配置、交付包、用户文档、诊断和 Delivery Gate；不实现 CI/CD、Installer、部署工具或 Runtime。

## 历史修改

- 2026-07-13：完成 Phase 1 Kernel 初始化。
- 2026-07-13：建立 Phase 2 Operating Protocol。
- 2026-07-13：建立 Phase 3 Decision Intelligence。
- 2026-07-13：建立 Phase 4 Design Intelligence。
- 2026-07-13：建立 Phase 5 Development Execution Intelligence。
- 2026-07-13：建立 Phase 6 Testing & Release Intelligence。
- 2026-07-13：建立 Phase 6.5 Existing Project Onboarding Intelligence。
- 2026-07-13：建立 Phase 7 Maintenance & Evolution Intelligence。
- 2026-07-13：建立 Phase 8 Portfolio & Multi-Project Governance Intelligence。
- 2026-07-13：完成 AI CTO System Architecture Review，采用五层 Layer + Module 模型并创建 ADR-0009。
- 2026-07-13：完成 AI CTO System Strategic Alignment Review，建立使命、原则、Module Admission、价值飞轮与 ADR-0010。
- 2026-07-13：完成 Phase 8.2 Capability Governance 文档框架、能力目录、Superpowers 架构示例与 ADR-0011。
- 2026-07-13：完成 Phase 8.3 Knowledge Governance 的分类、生命周期、可信度、质量、提取、复用、冲突、Registry、权威目录与 ADR-0012。
- 2026-07-13：完成 Phase 8.3 Knowledge Governance Pilot，建立 Record 模板、Admission Review、三条受控知识、Registry、复用模拟与 Pilot Report。
- 2026-07-14：完成 Master Architecture Sync，建立 AI CTO System Master Plan 并同步 README、SKILL、Module Registry、Project Memory 与 Development Progress。
- 2026-07-14：同步 Phase 8.4 为 Intelligent Resource & Execution Routing Governance；仅记录路线边界、反馈来源和未来证据要求，不创建 Module、ADR 或运行时实现。
- 2026-07-14：完成 Phase 8.4 Execution Routing Governance 文档治理，建立 L0–L4、Workflow、Skill、Tool、Model、Reasoning、Context、偏好、Evidence 规则与 ADR-0014，并登记 Layer 5 Module；未创建 Runtime 或自动化。
- 2026-07-14：完成 Phase 8.5 Intent Gateway Governance 文档治理，建立分类、触发、置信度、映射、冲突、主动介入、Evidence 与 ADR-0015，并登记 Layer 5 Module；未创建 Runtime 或 Classifier。
- 2026-07-14：完成 Phase 8.6 Delivery & Environment Governance 文档治理，建立九份交付规范与 ADR-0016，并登记 Layer 4 Module；未进入 Phase 9。
- 2026-07-14：完成 Governance Completion Review 与 ADR-0017；治理前置条件结论为 `READY_FOR_RUNTIME`，不授权 Phase 9 或 Runtime 实现。
- 2026-07-14：完成 Phase 9A Runtime Architecture Design 与 ADR-0018；仅建立 Control Plane First 架构合同，未实现 Runtime 或进入 Phase 9B。
- 2026-07-14：完成 Phase 9B Runtime MVP Scope Design 与 ADR-0019；定义单 Workflow、单 Task、Mock Capability、Audit Evidence、`AUTO` / `CONFIRM` / `BLOCK`、Success Criteria 和四类失败场景，未开发 Runtime 代码或接入真实 Agent、Codex、MCP、工具和自动执行。
- 2026-07-14：完成 Phase 9C-1 Runtime Foundation Implementation Design 与 ADR-0020；以 Thin Core + Contract First 建立 Workflow、Task、Mock Capability Adapter、Execution Context、Evidence Contract、Permission / Budget Guard、Audit、失败处理、测试和代码开发 Gate 的技术栈中立设计，未进入 Phase 9C-2 代码开发。
- 2026-07-14：完成 Phase 9C-2 Runtime Foundation MVP 实现与 ADR-0021；使用 TypeScript + Node.js 24、Repository Port + In-memory Adapter 实现单 Workflow / Task、Mock Capability、Guard、Execution / Audit，并通过 12 项本地测试；未接入真实 Agent、Codex/MCP、外部工具、数据库、Web 框架或自动执行。
- 2026-07-14：完成 Phase 9C-2 Runtime Foundation Review；以实现、合同、状态机和一次重新运行的 12/12 本地测试为 Evidence，Review Gate 结果为 `APPROVED_FOR_NEXT_PHASE`。未发现需要改变架构的重大结论，`ADR Not Required`；仅提出后续测试覆盖、In-memory 持久化、类型校验和未来集成安全风险，不授权生产或真实执行。
- 2026-07-14：完成 Phase 9C-3 Single Agent Execution Design 与 ADR-0022；在既有 Agent Runtime Module 内定义 Planner-first 合同、Agent 生命周期、最小权限、预算、审计、失败与人类控制。Planner 只返回 Proposed Execution Plan + Evidence，默认 `CONFIRM` 并由 Workflow 进入 `WAITING_APPROVAL`；未创建真实 Agent、工具调用、Codex/MCP 或自动执行。
- 2026-07-14：完成 Phase 9C-4 Single Agent Runtime Implementation Design 与 ADR-0023；定义 `PlannerAgentPort → DeterministicPlanner`、版本化 `ExecutionPlan` Contract、AgentTask、审批、审计、测试和实现 Gate。DeterministicPlanner 只用固定输入与封闭模板生成可预测计划；未写代码、未创建真实 Agent、未调用模型/网络/工具或自动执行。
- 2026-07-14：完成 Phase 9C-4 Single Agent Runtime 本地 MVP 实现；以 `PlannerAgentPort → DeterministicPlanner`、AgentTask 生命周期、版本化 ExecutionPlan、Workflow `WAITING_APPROVAL`、Permission / Budget 预检和 Agent Audit 形成受控闭环，并通过 21 项本地 `node:test`。未接入模型、网络、Codex/MCP、外部工具、多 Agent、持久化或自动执行。
- 2026-07-14：完成 Phase 9C-4 Deterministic Planner Runtime Review；21 项本地测试重新通过，未发现外部调用、Planner 直接推进 Workflow 或审批绕过。Review Gate 为 `CHANGES_REQUIRED`：Audit 尚缺输入/输出引用、权限/预算快照和失败字段，Planner 预检也尚未强制 `CONFIRM` 模式；未授权进入下一阶段。
- 2026-07-14：完成 Phase 9C-4 Correction；Audit 已补齐输入/输出引用、权限/预算快照、失败原因与阶段，Planner 预检已限制为 `CONFIRM`，Plan 约束引用已在 Runtime 验证，并新增无效 Plan、约束越界和集成失败测试。25 项本地测试通过，Review Gate 更新为 `APPROVED_FOR_NEXT_PHASE`；未自动进入下一阶段。
- 2026-07-14：完成 Phase 9C-5 Codex Capability Integration Design 与 ADR-0024；将 Codex 定义为经 Capability Adapter 使用的可替换 Engineering Capability，明确合同、最小权限、`CONFIRM` 人工控制、审计、失败与 Mock 测试边界。当前 `Registry Record: ABSENT`，未进行准入、评估、激活或真实 Codex/API/CLI/MCP/网络接入。
- 2026-07-14：完成 Phase 9C-5 Codex Capability Design Review；七项边界审查均通过，Review Gate 为 `APPROVED_FOR_NEXT_PHASE`，只允许进入后续 Codex Capability Implementation Design。Review 不改变 ADR-0024，`Registry Record` 继续保持 `ABSENT`，不授权真实接入或 Capability Activation。
- 2026-07-14：完成 Phase 9C-5 Codex Capability Implementation Design 与 ADR-0025；设计 Local Mock Codex Capability、provider-neutral Adapter Port、Execution Contract、`CONFIRM_REQUIRED` Approval、Registry Flow、Test Plan 和 Mock-only Gate。Gate 为 `APPROVED_FOR_IMPLEMENTATION`，但未写代码，Registry Record 仍为 `ABSENT`，未激活或接入真实 Codex。
- 2026-07-14：完成 Phase 9C-5 Mock Codex Capability Implementation；实现 Local Mock Contract/Port、Mock、Guarded Adapter 和仅追加 Audit 的 Runtime Service。33 项本地测试通过且范围扫描未发现外部集成；Gate 为 `APPROVED_FOR_MOCK_CAPABILITY_REVIEW`，Registry Record 仍为 `ABSENT`。
- 2026-07-14：完成 Codex Capability Evaluation；真实 Provider 的 Source、Version、License、权限实现、安全、成本、维护与兼容性 Evidence 均缺失，Evaluation Result 为 `BLOCKED`，Admission Result 为 `REJECT_OR_DEFER`。候选仅可建议为 `DISCOVERED`，Registry Record 继续保持 `ABSENT`，Selection 为 `PROHIBITED`，Activation Scope 为 `NONE`。
- 2026-07-14：完成 Codex Capability Evidence Acquisition；收集官方公开 Provider/Terms/费用模型 Evidence（L2）及本地 Mock Runtime Evidence（L3）。精确 Source Artifact、Version、License 适用性、真实权限/安全/成本/兼容性仍为 `UNKNOWN`；重新 Evaluation Readiness 为 `NOT_READY_FOR_REEVALUATION`，Registry Record 保持 `ABSENT`。
- 2026-07-14：完成 Engineering Capability Strategy；以 Provider 无关合同定义 Documentation、Code Analysis、Testing、Security、Repository Management、Code Modification 与 Deployment 的能力需求、风险、人类控制、Evidence、优先级与 `Adopt / Improve / Merge / Deprecate / Remove` 策略生命周期。未创建 Capability Registry Record、未激活能力、未评估 Provider、未修改 Runtime；该策略仅为未来 Phase 10 自我优化与简化提供候选输入。
- 2026-07-14：完成 Engineering Capability Roadmap & Priority Assessment；将七类工程能力按 P0–P3、硬/控制/支持依赖、三阶段成熟路线和 `AUTO / NOTIFY / CONFIRM / BLOCK` 控制建议排序。推荐下一步仅为 Documentation Capability Requirement 设计；未创建 Provider Candidate 或 Capability Registry Record，未激活能力、未修改 Runtime。
- 2026-07-14：完成 Documentation Capability Requirement；将第一个 P0 能力定义为 Evidence-driven Documentation Assistant，固定 `Draft`、`Source Reference`、`Confidence`、`Evidence`、`Limitations` 五项输出和只读、无写入、无 Provider、无外部工具、无 Runtime 变更边界。Candidate 为 `NONE`，Registry Record 保持 `ABSENT`，Selection 为 `PROHIBITED`，Activation 为 `NONE`。
- 2026-07-14：完成 Documentation Capability MVP Implementation Design 与 Test Plan；采用专用轻量 Contract + Adapter，计划以请求内的 Authorized Source Scope、确定性本地 Assistant、Permission / Budget Guard 和仅追加 Audit 验证 Evidence-first 闭环。实现 Gate 为 `CHANGES_REQUIRED`，等待用户授权；不修改通用 Runtime Core、不读取文件系统、不创建 Candidate 或 Registry Record。
- 2026-07-14：完成 Documentation Capability MVP Implementation：新增专用 Contract、Invocation Port、确定性内存执行体、不可变来源快照、Evidence-first Adapter、仅追加 Audit 的 Runtime Service 与 20 项本地测试；全量 53 项测试通过。端口异常、越级 Confidence 与 Draft / Evidence / Limitations 来源正文回显均会成为受控失败或被阻断。未创建 Candidate 或 Capability Registry Record，未接入 Provider/LLM/网络/MCP/CLI，未读取或写入文件，未改变 Workflow、Task、Agent、Registry 或 Knowledge 状态。
- 2026-07-14：完成 Code Analysis Capability MVP Implementation：新增专用 Contract、Invocation Port、确定性只读分析器、不可变授权代码上下文与 Canonical Evidence 快照、Evidence-first Adapter、仅追加 Audit 的 Runtime Service 与 21 项本地测试；全量 74 项测试通过。未授权/不可定位上下文、严格无效/过期权限时间（包括日期解析器会归一化的无效日期）、预算超限、取消、无效输出、越级 Confidence、篡改或重复 Evidence、通过 Result Reference / Finding Identifier 回显的非平凡源码，以及端口非成功结果均会被阻断或转为受控失败；实现没有文件系统、网络、Provider/LLM/Codex/MCP、Patch、Commit、Deployment、Registry 或 Knowledge 副作用。
- 2026-07-15：完成 AI Matrix Application Strategy 与 ADR-0026；明确“AI CTO System = 基础操作系统，AI Matrix = 业务应用”，设计六层应用能力栈、五类业务能力需求、单一内容闭环 MVP、系统 / 应用边界和母婴、电商、内容、企业培训扩展路线。未修改核心架构、Module Registry、Runtime 或 Capability 状态，未新增 Phase / Module，未编码。
- 2026-07-15：用户进入 AI Matrix Pilot Design，ADR-0026 更新为 `Accepted`；完成 `AI_MATRIX_PILOT_DESIGN.md` 与 ADR-0027，并初始化独立 AI Matrix PROJECT_MEMORY / Development Progress。Pilot 只设计单一短视频策划能力、单 Agent、单 Workflow 与 20 个真实任务验证，未授权代码或真实运行。
- 2026-08-06：用户确认 Global AI CTO Skill Gateway 方案 A，并批准进入实施规划。全局发现采用“仓库内唯一 Skill 来源 + `%USERPROFILE%\.codex\skills\ai-cto-system` NTFS Junction”，显式 `AI_CTO_MODE: OFF` 等退出指令优先于隐式触发；Skill 只作为既有 Intent Gateway 的轻入口，按请求渐进加载权威文档，不复制治理语料，不声称设计态 Runtime 可直接调用。实施计划已完成，当前尚未创建或安装 Skill，新对话发现与触发仍待实施后的独立 Pilot 验证；本仓库没有 Git remote，本任务不上传 GitHub。
- 2026-08-06：Global AI CTO Skill Gateway 已在独立分支完成仓库权威 Skill 包、Codex UI metadata、显式退出/重新启用契约、渐进 authority routing、幂等 Junction 安装和受控回滚实现。包 schema 与安装安全测试通过；实现不新增 Module、Phase、Plugin、Provider、MCP、Runtime 合同或执行授权。持久 Junction 必须在代码合并到 `main` 后从 canonical repository 创建，当前尚未安装；新对话行为仍是独立验收门禁。
- 2026-08-06：Global AI CTO Skill Gateway Implementation Gate 为 `APPROVED_FOR_LOCAL_INSTALLATION`：官方 Skill validator、包/安装器测试、165 项 Node 回归与范围扫描通过。该 Gate 只授权在分支合并后从 `main` 创建 user-level Junction；新对话的隐式发现、新项目入口、已有项目入口、显式退出和 ordinary non-trigger 尚需 fresh-session Pilot 才能升级为 `GLOBAL_SKILL_GATEWAY_VALIDATED`。
- 2026-08-06：Global AI CTO Skill Gateway 已合并到 `main` 并在本机安装。用户级 `~.codex\skills\ai-cto-system` 是指向仓库 `skills\ai-cto-system` 的 NTFS Junction，重复安装验证为幂等，canonical source 和 metadata 可读。当前状态严格保持 `INSTALLED_AWAITING_FRESH_SESSION_PILOT`；当前对话的 Skill catalog 不能充当启动发现 Evidence，需在新 Codex 对话验证四类 Pilot 后再决定是否标记 `GLOBAL_SKILL_GATEWAY_VALIDATED`。
- 2026-08-06：用户授权创建私有 GitHub 远程仓库。已在 `zwzhi/AI-CTO-System` 创建 `PRIVATE` 仓库，配置本地 `origin` 为 `https://github.com/zwzhi/AI-CTO-System.git`，将 `main` 设为远程默认分支并推送完整提交历史。本记录取代“当前没有 Git remote”的运行状态，但不改写此前设计阶段的历史事实。
- 2026-08-06：完成 Global AI CTO Skill Routing Preflight：真实使用反馈证明旧 Gateway 的“选择最轻流程”缺少入口硬合同；新增 `L0`–`L4` Route-first 表、`L1` 防流程膨胀、渐进 Context 与单行非阻塞路由提示。路由合同、官方 Skill 校验、安装器与 165 项 Node 回归通过；新上下文抽检覆盖 L1、L4 和显式 OFF。未新增 Module、Phase、ADR、Runtime 或真实模型/工具执行。
- 2026-08-24：完成 AI CTO System 全局治理源审查并修复状态漂移：README 与 Master Plan / Module Registry 对 Phase 8.4 的状态已对齐；根 `DEVELOPMENT_PROGRESS.md` 被确认为当前进度权威，`docs/DEVELOPMENT_PROGRESS.md` 标记为历史档案；Master Plan 补充核心 ADR 索引范围与 ADR-0031。该修正不改变 Runtime、模型路由执行或项目 Gate。
- 2026-08-24：完成 Finalization Integrity 横向治理接入。吸收 Accepted Final State、正向重新生成、交付表面检查和高保障 Readback / Postflight；保留真实删除、迁移、安全、兼容、审计、失败与外部操作事实。未安装外部 Skill，未新增 Phase / Module / Capability / Agent / Runtime / 审批系统；Phase 8.4 模型路由保持独立，Execution Authorization 为 `NONE`。Evidence 为公开 `LB623/no-negative-echo` Skill 文档（L2），集成后真实项目效果仍待收集。
- 2026-08-25：完成 AI CTO–Codex Execution Plane 对齐。AI CTO System 定位为 Governance Plane，Codex App / CLI / IDE 定位为默认 Execution Plane；Subagents、Skills、MCP、Plugins、文件 / Shell、Worktree、Goal 和 Scheduled Tasks 优先复用 Codex Host。既有 Runtime / Agent / Codex 文档保留为 Internal MVP Evidence、Governance Contract 或 Optional External Runtime Reference，不继续复制 Codex 执行层。ADR-0033 已 Accepted；外部 Codex Registry 仍为 `ABSENT`，Selection 为 `PROHIBITED`，Activation 为 `NONE`，Execution Authorization 为 `NONE`。
- 2026-08-25：完成 AI CTO–Codex Operating Model 优化。将新项目、已有项目接管、项目续接、普通功能、Subagent、MCP / Plugin、Goal 和 Scheduled Task 统一映射到 L0–L4、最小 Context 和 Codex Host Surface；继续复用现有 Intent Gateway、Execution Routing、Finalization Integrity、Evidence、Audit 和 Gate。未新增 Runtime、Provider、模型切换器、RAG、后台监控或自动执行服务，未改变外部 Codex Registry 与 `Execution Authorization: NONE`。
- 2026-08-25：完成 AI CTO System Comprehensive Product Review。确认核心产品是“AI CTO Governance Plane + Codex Execution Plane”，保留 Mission、Memory、Decision、Design、Lifecycle、Evidence、Audit、Gate 和 Self Evolution Proposal；将 Subagents、MCP、Plugins、Worktree、Goal、Scheduled Task、模型与实际代码执行交由 Codex Host。新增 Active Operating Core 作为最小上下文地图，明确 Runtime / Capability 历史文档不再作为默认全量上下文。
- 2026-08-25：建立 v2 `v2-codex-native` 分支，并以 `v1.0.0-governance-baseline` 冻结 v1 基线。v2 精简根 `SKILL.md`、增加 Active / Reference / Historical 文档索引、保留全部历史文件和 Runtime Evidence；日常入口优先使用 Active Operating Core，Codex Host 承担执行，不新增 Runtime、Module、Provider、MCP、RAG 或自动化服务。
- 2026-08-25：v2 增加 Progress Checkpoint Sync：任务开始、有效里程碑、阻塞 / 取消 / 失败 / 回滚、完成和合法阶段转换时同步 PROJECT_STATE、DEVELOPMENT_PROGRESS、PROJECT_MEMORY；不为每个工具调用写入，不把未经验证推理或临时草案写入长期记忆。

## 当前状态

AI Matrix 已迁移到 `D:\AI Project\AI-Matrix` 独立仓库并继续由 AI CTO System 提供开发治理，当前组合状态为 `AI_MATRIX_EXTERNAL_REPOSITORY_GOVERNED`。产品的 Strategy、Pilot Design、MVP 与 Product Foundation 已完成，但能力主体、已验证 Knowledge、真实 Provider、20 个真实任务和专家基线尚未冻结，不能宣称能力复制成功。Global AI CTO Skill 的路由入口已完成 Route-first 补强并通过静态、回归和新上下文行为抽检；AI CTO System Core 与 Runtime 边界未改变，业务代码不再位于本仓库。

## 未来计划

通过外部项目记录持续治理 AI Matrix。下一步在独立仓库冻结 Subject Profile 与资料授权，收集成功、失败和 holdout 案例，确认九维判断规则并准备 20 个真实任务与专家独立基线；不得为此重新把业务源码放回 AI CTO System 或修改 Core。
## 2026-08-14：AI CTO Automatic Intervention Reinforcement

- Classification: `EXTEND_EXISTING_MODULE`; owning module remains Layer 5 `Intent Gateway`.
- The repository Skill is now an implicit entry point for relevant product, project, feature, bug, architecture, testing, delivery, maintenance, takeover, incident, and continuation requests; users do not need to invoke `$ai-cto-system` explicitly.
- The Skill only identifies, routes, and continues work. Explicit opt-out has priority; routing uses the lightest sufficient `L0`–`L4`; authority is loaded progressively; no background monitor, external call, lifecycle advancement, code change, commit, or execution authorization is introduced.
- Evidence captured: package contract test passed, routing preflight passed, official Skill validator passed under UTF-8 mode. Execution Authorization remains `NONE`.
- Fresh Session host behavior is `NOT_CAPTURED`: the implementation branch is merged into canonical `main` and the user-level Junction targets that Skill source; the five-case pilot must be run in a newly opened Codex conversation.
- Next Action: run and record the Fresh Session pilot without inferring host selection from static files.
