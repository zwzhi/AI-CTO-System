> **Language / 语言**: [简体中文](../KN-DATA-002-prod-only-schema-and-rollback-tx-testing.md) | English

# KN-DATA-002: Prod-Only Schema Changes & Rollback Transaction Testing

- **Status:** `VERIFIED`
- **Category:** `DATA`
- **Applicability:** Business databases with prod-only environments (no Staging) or historical migration drift
- **Distilled From:** Single-environment ORM migration drift & API regression practices (sanitized)

## 1. Real Pain Point & Anti-Pattern

- Running blind `migrate deploy` when production migration history has drifted triggers full replay failures or FK index errors;
- Migrations pass on populated DBs but fail when replayed from scratch on an empty DB (e.g., dropping an indexed column before `DROP FOREIGN KEY`);
- Marking backend endpoints done after TypeScript checks or mocked unit tests pass, only to hit real SQL/constraint errors in production.

## 2. Deterministic Engineering Solution

1. **Replayable Migrations**: Every migration must replay cleanly on a fresh empty database;
2. **Controlled Drifted-DB Changes**: When drift exists, prohibit blind auto-migrations and follow explicit authorized DDL + client regeneration in `AGENTS.md`;
3. **Real-DB Rollback Transaction Tests**: Execute endpoint tests inside a real DB transaction ending with `ROLLBACK`, verifying real SQL & constraints with zero data residue.

## 3. Verification Checklist

- [ ] Was migration state verified before schema changes rather than running blind auto-migrate?
- [ ] Did new DB queries pass inside a real rolled-back transaction with zero residue?
