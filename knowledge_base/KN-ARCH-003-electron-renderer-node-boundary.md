> **语言 / Language**: 简体中文 | [English](./en/KN-ARCH-003-electron-renderer-node-boundary.md)

# KN-ARCH-003：Electron / 双端构建的渲染层与 Node 内置模块硬隔离

- **状态：** `VERIFIED`
- **分类：** `ARCH`
- **适用范围：** Electron + Vite / Webpack 双包构建、前后端共享目录（`src/renderer` + `src/shared` + `src/core`）工程
- **提炼来源：** 跨端桌面应用双包编译与模块边界排障实战总结（已脱敏）

## 1. 真实痛点与反模式

- 在 TypeScript 统一配置（`tsconfig.json`）下，`src/renderer` 误引了 `src/core` 中的某个纯辅助函数；
- 由于该辅助文件顶层同时 `import` 了 `node:crypto`、`node:fs` 或 `electron-updater`，**`tsc --noEmit` 与运行在 Node 环境中的 `vitest` 单测全部绿灯通过**；
- 直到最终执行 `vite build` 打包浏览器渲染层时，才在打包阶段报 `Module "node:crypto" has been externalized` 或 `createHash is not exported` 直接炸毁构建，甚至在运行时才因 `nodeIntegration: false` 崩溃。

## 2. 确定性工程解法

1. **三层单向依赖拓扑**：严格锁定 `renderer -> shared <- core/main`；任何前后端共用的纯算法、版本号比较、时间轴计算或 Schema 校验必须沉入无副作用的 `src/shared/`，严禁 `renderer` 或 `shared` 反向引用 `@core/*`、`electron` 或 `node:*`。
2. **自动化单测防线**：在单元测试套件中增加一条毫秒级静态扫描测试，遍历 `src/renderer` 与 `src/shared`，一旦出现 `@core/*`、`electron` 或 `node:*` 运行时导入立即报错阻断。
3. **门禁与探针兜底**：在 `ai-cto inspect` 与 `ai-cto gate --stage delivery|handoff` 中对渲染层直接或传递引用 `node:*` / 主进程专属模块进行多跳追踪拦截。

## 3. 验收与防呆检查项

- [ ] `src/renderer` 与 `src/shared` 是否零 `@core/*`、`electron` 与 `node:*` 运行时导入（仅允许 `import type`）？
- [ ] 单测或 `ai-cto gate --stage delivery` 能否在构建前拦截多跳传递引入的 `node:*` 泄漏？
