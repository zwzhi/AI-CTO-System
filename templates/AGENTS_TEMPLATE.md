# AGENTS.md — {{PROJECT_NAME}} 接手入口

> 接手后先通读本文件，再按文档地图阅读关键事实，最后执行「首次只读巡检」。本文件每次会话全量加载，仅保留高频红线与导航指针（日常踩坑流水一律记入 `PROJECT_MEMORY.md`）；修订时优先浓缩删旧，严禁无限追加。

## 1. 三分钟了解项目与北极星罗盘

- **核心北极星（只打穿哪一件事）**：{{ONE_LINE_PURPOSE}}
- **长期抗拒的歪路（Persistent Non-Goals）**：{{PERSISTENT_NON_GOALS}}
- **两难取舍优先级（Trade-off Priority）**：{{TRADEOFF_PRIORITY}}
- **规模档位**：`Tier {{TIER}}`（`S` / `M` / `L`）
- **运行环境与拓扑**：{{ENVIRONMENTS_AND_TOPOLOGY}}
- **技术栈**：{{TECH_STACK}}
- **决策拍板人**：{{OWNER}}

## 2. 文档地图

| 想了解什么 | 看哪里 |
|---|---|
| 接手入口与工程红线 | `AGENTS.md`（本文件） |
| 现行业务规则、架构定案与历史教训 | `PROJECT_MEMORY.md` |
| 当前运行基线、待拍板事项、风险与**会话交接块** | `PROJECT_STATE.md` |
| 重大单向门技术决策 | `docs/adr/` |
| 本机密钥与连接凭据（**严禁入库**） | `SECRETS.local.md`（已写入 `.gitignore`） |

## 3. 不可协商的工程红线

1. **凭据隔离**：密码、Token、Cookie、连接串只放 `SECRETS.local.md` 或环境变量，严禁写入仓库、日志或回复。
2. **共享资源边界**：{{SHARED_INFRA_BOUNDARIES}}
3. **修改与测试铁律**：改前核对影响面；新修复须先在旧代码/旧构建复现失败，运行时功能严禁用读源码正则匹配冒充测试；日常提交跑关联模块靶向实测，上线发版前须在最终构建产物上跑完完整回归。
4. **分离授权**：`commit`、`push`、发版、重启、Schema 迁移与生产数据写入逐项确认并读回真实结果。

## 4. 标准改动与发布流程

1. 对齐项目北极星罗盘，明确本次需求与 Non-Goals（撞上长期抗拒歪路的过度设计当场裁剪，拿不准先复述确认）；
2. 局部修改与最新构建上的关联模块靶向自测（+ `ai-cto gate --stage delivery`）；
3. 正式发版前构建最终产物并运行完整回归：`{{TEST_COMMAND}}`；
4. 原子发布并完成四项硬读回（新进程 PID、产物哈希、健康端点、零新增错误日志）：`{{DEPLOY_COMMAND}}`。

## 5. 首次只读巡检命令

```bash
git status -sb
# 运行项目健康检查与只读状态核对
```
