> **Language / 语言**: [简体中文](../KN-QUAL-002-tarball-mtime-and-heuristic-cache.md) | English

# KN-QUAL-002: In-Memory Tarball `mtime=0` Heuristic Caching & Static Revalidation

- **Status:** `CANDIDATE`
- **Category:** `QUAL`
- **Applicability:** Projects deploying static assets via custom Python `tarfile` scripts or serving HTML/JS/CSS behind FastAPI / Nginx
- **Distilled From:** Postmortem where Chromium clients kept serving hours-old HTML/CSS after a verified server deploy (sanitized)

## 1. Real Pain Point & Anti-Pattern

- Constructing `tarfile.TarInfo(name)` in Python without setting `info.mtime` leaves it at `0` (`1970-01-01`);
- Once extracted on Linux, static files emit a 1970 `Last-Modified` header. Without explicit `Cache-Control: no-store`, browsers apply RFC 9111 heuristic freshness `0.1 * (Date - Last-Modified)` — caching stale HTML/CSS on disk for **~5.7 years**.

## 2. Deterministic Engineering Solution

1. **Always Set Real `mtime` in Tarballs**: Explicitly assign `info.mtime = int(time.time())` (or source `st_mtime`) on every `TarInfo` entry; never emit `mtime=0`;
2. **Explicit Cache Headers + Versioned Assets**: Serve frequently updated SPA/H5 HTML entrypoints (e.g., `/`, `/admin`) with `Cache-Control: no-store, no-cache, must-revalidate, max-age=0`, and version JS/CSS URLs with `?v=YYYYMMDDx`;
3. **Cache Escape Hatch**: Emit `Clear-Site-Data: "cache"` on OAuth callback redirects or a dedicated cache-refresh route to evict legacy heuristic caches without requiring manual browser resets.

## 3. Verification Checklist

- [ ] Does `ls -l` on deployed static files show current release timestamps (never `1970`)?
- [ ] Does `curl -I` confirm `Cache-Control: no-store` on entry HTML and updated `?v=` query strings?
