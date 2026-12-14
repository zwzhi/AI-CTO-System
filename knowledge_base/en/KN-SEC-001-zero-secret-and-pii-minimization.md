> **Language / 语言**: [简体中文](../KN-SEC-001-zero-secret-and-pii-minimization.md) | English

# KN-SEC-001: Zero-Secret Repository & PII-Minimized Diagnostics

- **Status:** `VERIFIED`
- **Category:** `SEC`
- **Applicability:** All repositories and diagnostic sessions handling credentials, SQL dumps, or employee/customer PII
- **Distilled From:** Security hygiene audits and production diagnostic practices (sanitized)

## 1. Real Pain Point & Anti-Pattern

- Committing hardcoded DB passwords in deploy scripts or legacy `.sql` backups into Git;
- Printing full API payloads containing salaries, ID numbers, phone numbers, or cookies/tokens into console logs or chat context during debugging.

## 2. Deterministic Engineering Solution

1. **Local Credential Isolation**: Store credentials in `.gitignore`d `SECRETS.local.md` or env vars; pass tokens via `--config -` (stdin) or env vars to keep shell history clean;
2. **Pre-Commit Hard Scan**: Run `node bin/ai-cto.mjs inspect` or `gate --stage delivery` to block tracked `.env`, `.sql` backups, and hardcoded secret patterns;
3. **PII-Minimized Logging**: Print only schemas, field names, counts, and dates—never print names, phone numbers, IDs, salaries, or visitor IPs.

## 3. Verification Checklist

- [ ] Does `.gitignore` cover `SECRETS.local.md`, `.env`, and `.env.local`?
- [ ] Are commits and diagnostic replies completely free of raw secrets and sensitive PII?
