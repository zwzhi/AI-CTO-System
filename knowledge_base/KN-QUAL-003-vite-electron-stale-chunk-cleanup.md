> **语言 / Language**: 简体中文 | [English](./en/KN-QUAL-003-vite-electron-stale-chunk-cleanup.md)

# KN-QUAL-003：Vite + Electron 多入口构建清空防堆积与安装包体量防呆

- **状态：** `CANDIDATE`
- **分类：** `QUAL`
- **适用范围：** 使用 `vite-plugin-electron` 多入口（main + preload + workers）构建 Electron 桌面应用的项目
- **提炼来源：** 桌面端多次迭代后 `dist-electron/` 堆积数十个过期哈希 chunk，同时拖慢打包并干扰静态代码巡检（已脱敏）

## 1. 真实痛点与反模式

- 使用 `vite-plugin-electron` 组合多个构建入口时，通常为了避免后置 worker 入口抹掉前置入口产物，会给 worker 统一设置 `emptyOutDir: false`；
- 若**首个主入口**也未显式设置 `emptyOutDir: true`，则 `dist-electron/` 目录在多次构建后**永远不会被清空**，历次构建产生的带哈希共享 chunk（如 `config-<hash>.js`）不断累积，造成三类隐性危害：
  1. 打包产物（`app.asar`）持续无意义膨胀；
  2. 静态扫描/热点分析工具被大量过期巨型构建产物淹没，掩盖真实源码热点；
  3. 动态加载或通配读取构建目录时存在误加载旧版本 chunk 的风险。

## 2. 确定性工程解法

1. **首个入口强制清空、其余入口保留**：在 `vite.config.ts` 中，仅对入口数组中的**第一个入口**显式配置 `build.emptyOutDir: true`，其余并发/后续 worker 与 preload 入口显式保持 `emptyOutDir: false`；
2. **输出目录数量基线校验**：构建后检查 `dist-electron/` 文件数是否与当前入口 + 共享 chunk 预期一致（例如十余个），若发现同前缀不同哈希文件重复出现立即阻断；
3. **发版目录防堆积治理**：临时验收生成的 `release/win-unpacked-*` 等多副本目录需建立清理约定，避免本地磁盘被历史解包副本静默吞噬数十 GB。

## 3. 验收与防呆检查项

- [ ] `vite.config.ts` 中 `electron([...])` 的首个入口是否已显式设置 `build.emptyOutDir: true`？
- [ ] 连续执行两次 `vite build` 后，`dist-electron/` 内是否存在同前缀多份旧哈希 chunk？
- [ ] `dist-electron` 与 `release` 是否已写入 `.gitignore` 且未残留过期临时解包副本？
