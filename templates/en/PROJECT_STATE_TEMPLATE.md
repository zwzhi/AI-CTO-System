# {{PROJECT_NAME}} Project State

- **Project ID**: `{{PROJECT_ID}}`
- **Tier**: `{{TIER}}`
- **Current Stage**: `{{STAGE}}` (`IDEA` / `DESIGN` / `DEVELOPMENT` / `PRODUCTION` / `MAINTENANCE`)
- **Updated At**: `{{DATE}}`

## 1. Current Runtime Baseline

- **Latest Stable Version / Commit**: `{{HEAD_OR_VERSION}}`
- **Service & Health Status**: {{HEALTH_STATUS}}
- **Test Baseline**: {{TEST_BASELINE}}
- **Backup & Recovery Drill**: {{BACKUP_STATUS}}

## 2. Pending / Awaiting Decision / Deferred Items

```text
examplePendingItem=WAITING_USER
exampleDeferredItem=WONT_FIX_FOR_NOW
```

## 3. Top Risk Register

| # | Risk | Impact | Mitigation & Trigger Threshold |
|---|---|---|---|
| R1 | {{RISK_TITLE}} | {{RISK_IMPACT}} | {{RISK_MITIGATION}} |

## 4. Session Handoff Block (Overwrite top entry at the end of every significant session; verify against disk on resume)

- **Session Date**: `{{DATE}}`
  - **Last Action**: {{LAST_ACTION}}
  - **Verification Evidence**: {{VERIFICATION_EVIDENCE}}
  - **Unverified / Limitations**: {{LIMITATIONS}}
  - **Unique Next Action**: {{UNIQUE_NEXT_ACTION}}
