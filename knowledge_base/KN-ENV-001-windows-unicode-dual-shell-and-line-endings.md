> **语言 / Language**: 简体中文 | [English](./en/KN-ENV-001-windows-unicode-dual-shell-and-line-endings.md)

# KN-ENV-001：Windows 中文环境与双 Shell 兼容铁律

- **状态：** `VERIFIED`
- **分类：** `ENV`
- **适用范围：** Windows 开发机（含非 ASCII 中文用户名路径、PowerShell 5.1 + Git Bash 并存、混合项目环境）
- **提炼来源：** 跨宿主脚本构建与多语言项目日常踩坑总结（已脱敏）

## 1. 真实痛点与反模式

- PowerShell 5.1 的 `Set-Content -Encoding UTF8` 默认写入 **UTF-8 BOM**，导致 `SKILL.md` YAML frontmatter 正则匹配失败或 JSON 解析异常；
- 在 PowerShell 5.1 中使用 bash 的 `&&` / `||` 连接符直接报错；而在 Git Bash 中直接调用依赖特定密钥路径的 SSH 命令可能解析失败；
- Windows 下 Git 开启 `core.autocrlf=true` 时，Linux 服务器要执行的 `.sh` 部署脚本若被转成 CRLF 会在服务器上报 `$'\r': command not found`；
- Python 项目全局 `PATH` 上的 `python` 并非项目自身的 `.venv` 解释器。

## 2. 确定性工程解法

1. **无 BOM 写入**：脚本写文件统一使用 `[System.IO.File]::WriteAllText($path, $text, [System.Text.UTF8Encoding]::new($false))`；
2. **Shell 语法隔离**：PowerShell 5.1 使用 `;` 并检查 `$LASTEXITCODE`；执行 Linux `.sh` 脚本或 SSH 包装脚本明确走 Git Bash，并把 `*.sh` 固定为 LF；
3. **显式解释器与路径引用**：Python 固定调用 `.venv\Scripts\python.exe`；命令行路径含空格或中文字符时始终使用引号包裹与参数数组传参。

## 3. 验收与防呆检查项

- [ ] 脚本生成的 JSON / Markdown 文件是否确认无 UTF-8 BOM？
- [ ] 部署用 `.sh` 脚本是否保持 LF 换行且 Python 命令指向 `.venv`？
