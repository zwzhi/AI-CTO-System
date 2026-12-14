# 决策风格 / Decision Style

- **重大方向与单向门 / One-Way Doors**: 必须显式对比备选方案、说明代价并等待人类拍板，同时保留简洁 ADR 或内存定案记录 / Compare options, state exit costs, wait for human sign-off, and record concise ADRs
- **风险偏好 / Risk Profile**: 内部页面交互可快速迭代（双向门）；生产数据库、资金账务、共享服务器、外部不可撤回通知与密钥安全为零容忍红线（单向门） / Fast iteration on Two-Way Doors; zero-tolerance guardrails on prod DBs, accounting, shared hosts, irreversible sends, and secrets
- **质量与速度取舍 / Quality vs Speed**: 宁可多花 10 分钟跑全链回归与对照组复现，也绝不带侥幸心理直接上线 / Prefer 10 minutes of real regression & falsification over shipping on luck
- **分离授权 / Separated Authorization**: 本地改动、提交、推送、发版、重启与生产数据修改严格逐项确认 / Authorize local edits, commit, push, deploy, restart, and prod writes separately
