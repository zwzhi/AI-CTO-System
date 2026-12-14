> **Language / 语言**: [简体中文](../KN-ARCH-002-notification-and-workflow-blast-radius.md) | English

# KN-ARCH-002: Irreversible Notifications & Batch Blast-Radius Control

- **Status:** `VERIFIED`
- **Category:** `ARCH`
- **Applicability:** IM/bot card notifications, scheduled batch jobs, low-code integration flows with table writes
- **Distilled From:** Automated reporting batch & IM integration production postmortems (sanitized)

## 1. Real Pain Point & Anti-Pattern

- Expired external API keys (HTTP `401`) cause an entire batch to fail with zero output cards, yet the outer job logs "Completed" with zero alerts;
- Running dev tests without recipient overrides blasts test cards to all employees or real customers (sent cards cannot be recalled);
- Clicking "Debug" on a low-code workflow that writes back to live tables pollutes production records;
- Service restarts collide with top/half-hour cron push windows, dropping or duplicating messages.

## 2. Deterministic Engineering Solution

1. **Dev Recipient Sandbox**: Enforce `notify.override_open_id` (sending only to the active developer) in dev/test configs; never connect dev directly to all-staff rosters;
2. **Zero Silent Failure**: Batch jobs must assert `processed > 0` and error rates within threshold; full-batch failures or `401/5xx` must fail loudly and alert maintainers;
3. **Low-Code Write Isolation**: Never run "Debug" on write-back workflows without swapping in read-only branches;
4. **Avoid Schedule Windows**: Avoid restarting services within a few minutes of known cron triggers.

## 3. Verification Checklist

- [ ] Is recipient sandboxing enabled in all non-production configs?
- [ ] Do batch jobs alert loudly on upstream auth failure or zero output instead of marking success?
