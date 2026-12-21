> **语言 / Language**: 简体中文 | [English](./en/KN-QUAL-002-tarball-mtime-and-heuristic-cache.md)

# KN-QUAL-002：内存归档发版 mtime=0 启发式强缓存与静态资源防呆

- **状态：** `CANDIDATE`
- **分类：** `QUAL`
- **适用范围：** 使用 Python `tarfile` / 内存归档脚本部署静态网页或 FastAPI / Nginx 托管 HTML/JS/CSS 的项目
- **提炼来源：** 线上升级静态页面后，部分 Chromium 内核浏览器仍连续数小时加载旧版 HTML/CSS（已脱敏）

## 1. 真实痛点与反模式

- 使用 Python `tarfile.TarInfo(name)` 从内存或流式打包上传代码时，若不显式设置 `info.mtime`，默认写入 `0`（`1970-01-01`）；
- 解压到 Linux 服务器后，静态文件 `Last-Modified` 变成 1970 年，且响应未显式携带 `Cache-Control: no-store` 时，现代浏览器按 RFC 9111 启发式缓存公式 `0.1 × (Date - Last-Modified)` 会自动赋予 **约 5.7 年** 的强磁盘缓存，用户普通刷新根本看不到新版本。

## 2. 确定性工程解法

1. **打包脚本强赋时间戳**：凡自建 `tarfile.TarInfo` 打包上传，必须显式写入 `info.mtime = int(time.time())`（或保留真实源文件的 `st_mtime`），严禁出现 `mtime=0`；
2. **入口页与静态资源显式控缓存**：对高频迭代的 SPA/H5 入口 HTML（`/`、`/admin`）发送 `Cache-Control: no-store, no-cache, must-revalidate, max-age=0`，静态 JS/CSS 配合 `?v=YYYYMMDDx` 版本查询串；
3. **提供缓存急救逃生口**：在 OAuth 回调重定向或专用刷新路由上附带 `Clear-Site-Data: "cache"`，可在不要求用户手动清浏览器缓存的情况下一键洗掉历史强缓存。

## 3. 验收与防呆检查项

- [ ] 上传解压后的服务器静态文件 `ls -l` 时间戳是否为当前发布时间（非 `1970`）？
- [ ] `curl -I` 核对入口页响应头是否含 `Cache-Control: no-store` 且前端脚本已更新 `?v=` 版本串？
