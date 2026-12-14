import fs from 'node:fs';
import path from 'node:path';

export function sanitizeText(input) {
  return input
    .replace(/\b(?:\d{1,3}\.){3}\d{1,3}\b/g, '<REDACTED_IP>')
    .replace(/\bhttps?:\/\/[^\s)>'"]+/gi, '<REDACTED_URL>')
    .replace(/\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b/g, '<REDACTED_EMAIL>')
    .replace(/[A-Za-z]:[\\/]Users[\\/][^\\/\s`"']+/gi, '<REDACTED_USER_PATH>')
    .replace(/\b(?:password|passwd|api_key|app_secret|secret_key|token)\s*[:=]\s*['"`]?[^\s'"`,;]+/gi, '<REDACTED_CREDENTIAL>');
}

export function distillProject(targetDir, options = {}) {
  const resolved = path.resolve(targetDir);
  if (!fs.existsSync(resolved) || !fs.statSync(resolved).isDirectory()) {
    throw new Error(`Target directory does not exist: ${resolved}`);
  }
  const lang = (options.lang || 'zh').toLowerCase() === 'en' ? 'en' : 'zh';

  const candidateFiles = ['PROJECT_MEMORY.md', 'PROJECT_STATE.md', 'AGENTS.md'];
  const extracted = [];

  for (const name of candidateFiles) {
    const filePath = path.join(resolved, name);
    if (!fs.existsSync(filePath)) continue;
    const text = fs.readFileSync(filePath, 'utf8');
    const lines = text.split(/\r?\n/);
    for (const rawLine of lines) {
      const trimmed = rawLine.trim();
      if (!/^(?:[-*]|\d+\.)\s+/.test(trimmed)) continue;
      if (/(教训|红线|禁|必须|不要|铁律|坑|never|must|avoid|forbid|prohibit|do not|redline|guardrail|rule|risk|lesson)/i.test(trimmed)) {
        const clean = sanitizeText(trimmed.replace(/^(?:[-*]|\d+\.)\s+/, ''));
        if (clean.length >= 12 && !extracted.some((e) => e.text === clean)) {
          extracted.push({ source: name, text: clean });
        }
      }
    }
  }

  return {
    targetDir: resolved,
    projectName: path.basename(resolved),
    lang,
    candidateCount: extracted.length,
    candidates: extracted.slice(0, 20)
  };
}

export function formatDistillReport(result) {
  const today = new Date().toISOString().slice(0, 10);
  const isEn = result.lang === 'en';
  const lines = isEn
    ? [
        `# KN-CANDIDATE: Sanitized Lessons Distilled from ${result.projectName}`,
        '',
        `- **Status:** \`CANDIDATE\``,
        `- **Extracted Date:** \`${today}\``,
        `- **Candidate Count:** ${result.candidateCount}`,
        '',
        '## Extracted Sanitized Rules & Lessons (Review Before Promoting)'
      ]
    : [
        `# KN-CANDIDATE：来自 ${result.projectName} 的脱敏经验提取`,
        '',
        `- **状态：** \`CANDIDATE\``,
        `- **提取日期：** \`${today}\``,
        `- **候选取样数：** ${result.candidateCount}`,
        '',
        '## 提取的脱敏规则与教训（请人工审阅后归类入库）'
      ];
  if (result.candidates.length === 0) {
    lines.push(
      isEn
        ? '- No rule or lesson items detected in AGENTS.md / PROJECT_MEMORY.md / PROJECT_STATE.md.'
        : '- 未在 AGENTS.md / PROJECT_MEMORY.md / PROJECT_STATE.md 中检测到规则或教训条目。'
    );
  }
  else {
    for (const c of result.candidates) {
      lines.push(`- [${c.source}] ${c.text}`);
    }
  }
  return lines.join('\n');
}
