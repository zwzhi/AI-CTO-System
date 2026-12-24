> **Language / 语言**: [简体中文](../KN-QUAL-003-vite-electron-stale-chunk-cleanup.md) | English

# KN-QUAL-003: Vite + Electron Multi-Entry `emptyOutDir` Cleanup & Artifact Bloat Prevention

- **Status:** `CANDIDATE`
- **Category:** `QUAL`
- **Applicability:** Electron desktop apps built with `vite-plugin-electron` using multiple entries (main + preload + worker bundles)
- **Distilled From:** Repeated Electron builds accumulating dozens of stale hashed chunks in `dist-electron/`, bloating packaging and polluting static analysis (sanitized)

## 1. Real Pain Point & Anti-Pattern

- Multi-entry `vite-plugin-electron` setups commonly set `emptyOutDir: false` on secondary worker/preload entries so later entries do not erase earlier outputs;
- If the **first (main) entry** omits `emptyOutDir: true`, `dist-electron/` is **never cleaned** across builds. Stale hashed shared chunks (e.g. `config-<hash>.js`) accumulate indefinitely, causing:
  1. Silent `app.asar` package bloat;
  2. Static analyzers and monolith detectors flooded by generated build artifacts instead of real source hotspots;
  3. Risk of stale modules being picked up by dynamic or glob-based loaders.

## 2. Deterministic Engineering Solution

1. **Clean on First Entry Only**: In `vite.config.ts`, explicitly set `build.emptyOutDir: true` on the **first** entry passed to `electron([...])`, while keeping `emptyOutDir: false` on all subsequent worker/preload entries;
2. **Assert Output File Count**: After `vite build`, verify `dist-electron/` contains only the expected current entries + shared chunks (no duplicate `<name>-<oldhash>.js` remnants);
3. **Prune Stale Release Snapshots**: Establish a cleanup check for temporary `release/win-unpacked-*` directories so discarded unpacked builds do not silently consume tens of gigabytes of local disk space.

## 3. Verification Checklist

- [ ] Does the first entry in `electron([...])` explicitly set `build.emptyOutDir: true`?
- [ ] After two consecutive `vite build` runs, are there zero duplicate stale-hash chunks in `dist-electron/`?
- [ ] Are `dist-electron` and `release` in `.gitignore`, with obsolete temporary unpacked directories pruned?
