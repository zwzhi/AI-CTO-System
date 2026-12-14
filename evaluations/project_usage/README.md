# Project Usage Feedback / 项目使用反馈

此目录保存各外部项目使用 AI CTO System 时产生的、经过授权和脱敏的工作方式反馈与经验复盘。

This directory stores authorized, sanitized workflow feedback and lessons learned from external projects using AI CTO System.

## 提取与沉淀方式 / Extraction

可通过确定性命令 `node bin/ai-cto.mjs distill <target-repo>`（支持 `--lang zh|en`）从项目记忆中自动脱敏提取规则草稿，参考 [04 · 存量接管与运维复盘](../../docs/04-ONBOARDING_AND_OPS.md)（[English](../../docs/en/04-ONBOARDING_AND_OPS.md)）与 [经验卡模板](../../templates/KNOWLEDGE_CARD_TEMPLATE.md)（[English](../../templates/en/KNOWLEDGE_CARD_TEMPLATE.md)）。

## 边界 / Boundaries

- 不保存源码、完整聊天、Secrets 或未授权业务数据 / Never store source code, full chats, secrets, or unauthorized business data;
- 不把单个反馈直接升级为通用规则 / Do not promote a single piece of feedback directly into a universal rule;
- 不自动修改路由、模型、Skill、Tool、Context、Gate 或 AI CTO Core / Never auto-modify routing, models, skills, tools, context, gates, or AI CTO Core;
- 没有明确授权和可验证 Evidence 时，不创建项目记录 / Do not create project records without explicit authorization and verifiable evidence.
