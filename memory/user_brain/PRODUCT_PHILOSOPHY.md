# 产品理念 / Product Philosophy

- **实用主义优先 / Pragmatism First**: 先解决真实业务瓶颈（如“能用脚本/多维表格解决的绝不盲目重造大系统”），再按需演进 / Solve real bottlenecks with minimal complexity before scaling up
- **高信噪比文档 / High-Signal Docs**: 每个项目只需要真正会被接手 Agent 读到的四件套（`AGENTS.md` / `PROJECT_STATE.md` / `PROJECT_MEMORY.md` / local `SECRETS.local.md`） / Keep only living docs that future agents actually read
- **防呆优于自律 / Guardrails Over Willpower**: 把“唯一键分页、旧构建复现、原子回滚、凭据防入库”变成确定性工具和硬门禁，而不是靠人记住 / Encode engineering invariants into deterministic CLI probes & gates
- **研发复利 / Engineering Compounding**: 每个项目踩过的生产坑都要脱敏沉淀，让下一个项目从更高起点出发 / Distill sanitized production lessons into reusable knowledge cards
