> **Language / 语言**: [简体中文](../KN-ARCH-003-electron-renderer-node-boundary.md) | English

# KN-ARCH-003: Hard Process-Boundary Isolation Between Renderer and Node Built-ins

- **Status:** `VERIFIED`
- **Category:** `ARCH`
- **Applicability:** Electron + Vite / Webpack dual-bundle apps with shared directories (`src/renderer` + `src/shared` + `src/core`)
- **Distilled From:** Cross-process desktop dual-bundle compilation & module-boundary postmortems (sanitized)

## 1. Real Pain Point & Anti-Pattern

- Under a shared `tsconfig.json`, a file in `src/renderer` imports a seemingly pure helper from `src/core`;
- Because that `src/core` module also imports `node:crypto`, `node:fs`, or `electron-updater` at top level, **both `tsc --noEmit` and Node-hosted `vitest` unit tests pass green**;
- The failure only surfaces late during `vite build` (`Module "node:crypto" has been externalized` / missing export) or crashes at runtime in a sandboxed renderer (`nodeIntegration: false`).

## 2. Deterministic Engineering Solution

1. **Unidirectional 3-Layer DAG**: Enforce `renderer -> shared <- core/main`. Any pure helper, version comparator, or schema shared by both processes must live in side-effect-free `src/shared/`, never importing `@core/*`, `electron`, or `node:*`.
2. **Automated Boundary Unit Test**: Add a millisecond static scan in the test suite over `src/renderer` and `src/shared` that fails immediately on any runtime `@core/*`, `electron`, or `node:*` import.
3. **Static Probe & Delivery Gate**: Detect both direct and multi-hop transitive runtime leaks of `node:*` / main-process modules inside `ai-cto inspect` and block them in `ai-cto gate --stage delivery|handoff`.

## 3. Verification Checklist

- [ ] Are `src/renderer` and `src/shared` completely free of runtime `@core/*`, `electron`, and `node:*` imports (allowing `import type` only)?
- [ ] Do unit tests or `ai-cto gate --stage delivery` block multi-hop transitive `node:*` leaks before production bundling?
