> **Language / 语言**: [简体中文](../../adr/ADR-0002-TIERED-EVIDENCE-DRIVEN-CTO.md) | English

# ADR-0002: Tiered & Falsification-Driven Pragmatic Technical Governance

- **Status:** Accepted
- **Date:** 2026-12-14 (succeeding and refactoring v1–v2 ADR-0001..0017)

## Context
v1–v2 forced every project regardless of size through an eight-stage serial paperwork pipeline, 100-point subjective scoring, and nine-chapter architecture specs. Real-world adoption across production projects remained minimal, while genuinely fatal failures (false "done" claims, non-unique pagination, production migration drift, shared-server collisions) lacked explicit guardrails.

## Decision
1. Replace subjective 100-point scoring and one-size-fits-all paperwork with a **3-Option Trade-off Matrix + One-Way/Two-Way Door Classification + Pre-Mortem**;
2. Tier architecture design into **`Tier S / Tier M / Tier L`** by real source scale and risk so design depth matches complexity;
3. Establish the **4-Step Falsification Loop (Control-Group Failure Reproduction → Real DB Transaction / Browser Execution → Final-Artifact Re-verification → 4-Item Post-Deploy Readback)** as a non-negotiable delivery rule.

## Consequences
- Dramatically reduces startup friction for small and medium projects while materially strengthening production resilience for complex systems without relaxing any security or quality gate.
