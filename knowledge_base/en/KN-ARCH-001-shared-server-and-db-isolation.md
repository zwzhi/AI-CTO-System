> **Language / 语言**: [简体中文](../KN-ARCH-001-shared-server-and-db-isolation.md) | English

# KN-ARCH-001: Shared Host & Database Isolation

- **Status:** `VERIFIED`
- **Category:** `ARCH`
- **Applicability:** Multiple business services co-located on one cloud VM, reverse proxy, or DB container instance
- **Distilled From:** Production multi-project shared cloud VM operations (sanitized)

## 1. Real Pain Point & Anti-Pattern

- One project's logs fill the root disk (`100%`), freezing all co-located services on the same host;
- Debugging Project A accidentally restarts/recreates the shared DB container, edits global Nginx rules, or exposes other projects' crontabs;
- Deploy scripts overwrite the live directory in place, leaving no `<10s` rollback path when an update fails.

## 2. Deterministic Engineering Solution

1. **Explicit Boundaries**: Declare this project's dedicated directory, systemd service name, port, DB name, and untouchable sibling directories/containers in `AGENTS.md`;
2. **Disk Circuit Breaker**: Run `df -h` before any deploy or large file operation; abort immediately if free space is `< 10%` and investigate disk growth first;
3. **Atomic Directory Swap**: Upload build artifacts to a staging path and atomically swap `dist` while preserving `dist.old` / previous release.

## 3. Verification Checklist

- [ ] Does `AGENTS.md` specify dedicated directories, ports, and untouchable shared boundaries?
- [ ] Does the deploy script check free disk space and retain a previous-version rollback path?
