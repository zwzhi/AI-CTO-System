> **Language / 语言**: [简体中文](../KN-ENV-001-windows-unicode-dual-shell-and-line-endings.md) | English

# KN-ENV-001: Windows Unicode Paths, Dual-Shell & Line-Ending Rules

- **Status:** `VERIFIED`
- **Category:** `ENV`
- **Applicability:** Windows dev machines (non-ASCII user directories, PowerShell 5.1 + Git Bash dual shells, mixed polyglot repos)
- **Distilled From:** Cross-host script packaging and polyglot project maintenance (sanitized)

## 1. Real Pain Point & Anti-Pattern

- PowerShell 5.1 `Set-Content -Encoding UTF8` writes a **UTF-8 BOM**, breaking `SKILL.md` YAML frontmatter regexes and JSON parsers;
- Using bash `&&` / `||` chaining fails in Windows PowerShell 5.1;
- Git `core.autocrlf=true` converts Linux `.sh` deploy scripts to CRLF, causing `$'\r': command not found` on servers;
- Global `python` on `PATH` points outside the project's `.venv`.

## 2. Deterministic Engineering Solution

1. **BOM-Free UTF-8 Writes**: Always write files via `[System.IO.File]::WriteAllText($path, $text, [System.Text.UTF8Encoding]::new($false))`;
2. **Shell Syntax Separation**: Use `;` + `$LASTEXITCODE` in PowerShell 5.1; run `.sh` scripts via Git Bash and enforce LF for `*.sh`;
3. **Explicit Interpreters & Quoted Paths**: Invoke `.venv\Scripts\python.exe` explicitly and quote paths containing spaces or Unicode characters.

## 3. Verification Checklist

- [ ] Are generated JSON/Markdown files verified free of UTF-8 BOM?
- [ ] Do deploy `.sh` scripts keep LF line endings and Python calls target `.venv`?
