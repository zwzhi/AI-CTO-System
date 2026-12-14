> **Language / 语言**: [简体中文](../KN-DATA-001-deterministic-pagination-and-silent-refresh.md) | English

# KN-DATA-001: Deterministic Unique-Key Pagination & Silent Refresh

- **Status:** `VERIFIED`
- **Category:** `DATA`
- **Applicability:** All paginated backend list APIs and frontend tables with SSE/polling live refresh
- **Distilled From:** Production list duplicate/missing rows & table flicker fixes (sanitized)

## 1. Real Pain Point & Anti-Pattern

- Sorting paginated queries solely by non-unique fields (`date`, `status`) yields unstable row ordering across pages, causing **duplicate rows on page N+1 and missing rows altogether**;
- On receiving SSE write events, the frontend clears the entire table to "Loading..." and re-renders, snapping the user's scroll position back to the top.

## 2. Deterministic Engineering Solution

1. **Deterministic Tie-Breaker**: Always append unique stable keys to the end of `orderBy` in every paginated query (e.g., `[sortField, { createdAt: 'desc' }, { id: 'desc' }]`);
2. **Silent Incremental Refresh**: Fetch updates in the background and compare data fingerprints; skip DOM mutations if unchanged, otherwise patch in place while preserving scroll position and debouncing burst events (e.g., `1.5s`).

## 3. Verification Checklist

- [ ] Does `orderBy` in every modified/new paginated endpoint end with a unique primary key?
- [ ] In a real browser scrolled mid-table, does a live refresh preserve exact scroll position?
