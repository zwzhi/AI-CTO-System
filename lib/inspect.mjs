import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';

const IGNORE_DIRS = new Set([
  'node_modules',
  'venv',
  '__pycache__',
  'dist',
  'build',
  'output',
  'coverage',
  'artifacts',
  'backups',
  'backup',
  'dumps',
  'libs',
  'vendor',
  'public',
  'temp-imgs',
  'design-demos',
  'demo_e2e_footage',
  'release',
  'out'
]);

const SOURCE_EXTS = new Set([
  '.ts', '.tsx', '.js', '.jsx', '.mjs', '.cjs',
  '.vue', '.py', '.go', '.rs', '.java', '.cs', '.ps1', '.sh', '.sql'
]);

const SECRET_PATTERNS = [
  { name: 'hardcoded_password', regex: /\b(?:password|passwd|db_pass|mysql_pwd)\s*[:=]\s*['"`]([^'"`\r\n]{6,})['"`]/i },
  { name: 'hardcoded_secret_or_token', regex: /\b(?:api_key|apikey|app_secret|secret_key|access_token|private_key)\s*[:=]\s*['"`]([^'"`\r\n]{8,})['"`]/i },
  { name: 'ai_or_platform_api_token', regex: /\b(sk-(?:proj-|ant-)?[A-Za-z0-9_-]{20,}|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|xox[baprs]-[A-Za-z0-9-]{16,})\b/ },
  { name: 'cloud_access_key_id', regex: /\b((?:AKIA|ASIA|LTAI)[A-Z0-9]{12,24})\b/ },
  { name: 'connection_string_password', regex: /\b(?:postgres(?:ql)?|mysql|mongodb(?:\+srv)?|redis):\/\/[^:\s'"`]+:([^@\s'"`]{4,})@[^/\s'"`]+/i },
  { name: 'private_key_block', regex: /-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----/ }
];

const PLACEHOLDER_TOKENS = new Set([
  'changeme', 'example', 'placeholder', 'your_password', 'your_api_key',
  'dummy', 'test_only', 'redacted', 'xxxxxxxx', 'password'
]);

function runGit(targetDir, args) {
  try {
    return execFileSync('git', ['-C', targetDir, ...args], {
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'pipe']
    }).trimEnd();
  }
  catch {
    return null;
  }
}

function walkFiles(dirPath, rootDir, collected = []) {
  let entries;
  try {
    entries = fs.readdirSync(dirPath, { withFileTypes: true });
  }
  catch {
    return collected;
  }
  for (const entry of entries) {
    if (entry.isSymbolicLink()) continue;
    const fullPath = path.join(dirPath, entry.name);
    if (entry.isDirectory()) {
      if (entry.name.startsWith('.') || IGNORE_DIRS.has(entry.name)) continue;
      walkFiles(fullPath, rootDir, collected);
    }
    else if (entry.isFile()) {
      collected.push({
        fullPath,
        relPath: path.relative(rootDir, fullPath).replace(/\\/g, '/')
      });
    }
  }
  return collected;
}

function countLinesFast(filePath) {
  try {
    const buf = fs.readFileSync(filePath);
    if (buf.length === 0) return 0;
    let lines = 1;
    for (let i = 0; i < buf.length; i++) {
      if (buf[i] === 10) lines++;
    }
    return lines;
  }
  catch {
    return 0;
  }
}

function detectTechStack(targetDir, topFiles) {
  const stack = new Set();
  const pkgPaths = [];
  for (const rel of ['package.json', 'frontend/package.json', 'backend/package.json', 'desktop/package.json', 'admin/package.json', 'server/package.json']) {
    const p = path.join(targetDir, rel);
    if (fs.existsSync(p)) pkgPaths.push(p);
  }
  for (const parentRel of ['apps', 'packages']) {
    const parentDir = path.join(targetDir, parentRel);
    if (fs.existsSync(parentDir) && fs.statSync(parentDir).isDirectory()) {
      for (const entry of fs.readdirSync(parentDir, { withFileTypes: true })) {
        if (entry.isDirectory()) {
          const p = path.join(parentDir, entry.name, 'package.json');
          if (fs.existsSync(p)) pkgPaths.push(p);
        }
      }
    }
  }

  const mergedDeps = {};
  for (const pkgPath of pkgPaths) {
    stack.add('Node.js');
    try {
      const pkg = JSON.parse(fs.readFileSync(pkgPath, 'utf8'));
      Object.assign(mergedDeps, pkg.dependencies || {}, pkg.devDependencies || {});
    }
    catch {
      // ignore malformed package.json
    }
  }

  if (mergedDeps.typescript || fs.existsSync(path.join(targetDir, 'tsconfig.json')) || fs.existsSync(path.join(targetDir, 'backend', 'tsconfig.json')) || fs.existsSync(path.join(targetDir, 'frontend', 'tsconfig.json'))) {
    stack.add('TypeScript');
  }
  if (mergedDeps.vue) stack.add('Vue');
  if (mergedDeps['element-plus']) stack.add('Element Plus');
  if (mergedDeps.pinia) stack.add('Pinia');
  if (mergedDeps.react) stack.add('React');
  if (mergedDeps.next || mergedDeps.vinext) stack.add(mergedDeps.vinext ? 'Vinext' : 'Next.js');
  if (mergedDeps.vite) stack.add('Vite');
  if (mergedDeps.tailwindcss || mergedDeps['@tailwindcss/vite']) stack.add('Tailwind');
  if (mergedDeps.echarts) stack.add('ECharts');
  if (mergedDeps.electron) stack.add('Electron');
  if (mergedDeps.fastify) stack.add('Fastify');
  if (mergedDeps.express) stack.add('Express');
  if (mergedDeps['@nestjs/core']) stack.add('NestJS');
  if (mergedDeps.prisma || mergedDeps['@prisma/client'] || fs.existsSync(path.join(targetDir, 'backend', 'prisma', 'schema.prisma')) || fs.existsSync(path.join(targetDir, 'prisma', 'schema.prisma'))) {
    stack.add('Prisma');
  }
  if (mergedDeps['better-sqlite3'] || mergedDeps.sqlite3) stack.add('SQLite');

  const pyTexts = [];
  for (const rel of ['pyproject.toml', 'requirements.txt', 'backend/pyproject.toml', 'backend/requirements.txt', 'server/pyproject.toml', 'server/requirements.txt']) {
    const p = path.join(targetDir, rel);
    if (fs.existsSync(p)) {
      stack.add('Python');
      try {
        pyTexts.push(fs.readFileSync(p, 'utf8').toLowerCase());
      }
      catch {
        // ignore unreadable
      }
    }
  }
  const pyCombined = pyTexts.join('\n');
  if (/\bfastapi\b/.test(pyCombined)) stack.add('FastAPI');
  if (/\bsqlalchemy\b/.test(pyCombined)) stack.add('SQLAlchemy');
  if (/\balembic\b/.test(pyCombined)) stack.add('Alembic');
  if (/\bpytest\b/.test(pyCombined)) stack.add('Pytest');
  if (/\bplaywright\b/.test(pyCombined)) stack.add('Playwright');

  if (topFiles.some((f) => /^docker-compose.*\.ya?ml$/i.test(f))) stack.add('Docker Compose');

  return Array.from(stack);
}

function scanSecretsInFile(fullPath, relPath, findings) {
  let stat;
  try {
    stat = fs.statSync(fullPath);
  }
  catch {
    return;
  }
  if (stat.size > 512 * 1024) return;
  let text;
  try {
    text = fs.readFileSync(fullPath, 'utf8');
  }
  catch {
    return;
  }
  if (text.includes('\u0000')) return;
  const lines = text.split(/\r?\n/);
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    if (line.length > 500) continue;
    for (const pat of SECRET_PATTERNS) {
      const m = pat.regex.exec(line);
      if (m) {
        const captured = (m[1] || '').toLowerCase();
        if (
          captured &&
          (PLACEHOLDER_TOKENS.has(captured) ||
            captured.includes('<') ||
            captured.includes('>') ||
            captured.includes('*') ||
            captured.startsWith('${') ||
            captured.startsWith('process.env'))
        ) {
          continue;
        }
        findings.push({
          rule: pat.name,
          severity: 'HIGH',
          file: relPath,
          line: i + 1,
          value: '[REDACTED]'
        });
      }
    }
  }
}

export function inspectProject(targetDir, options = {}) {
  const resolved = path.resolve(targetDir);
  if (!fs.existsSync(resolved) || !fs.statSync(resolved).isDirectory()) {
    throw new Error(`Target directory does not exist: ${resolved}`);
  }
  const topN = Number.isInteger(options.top) && options.top > 0 ? options.top : 10;
  const topEntries = fs.readdirSync(resolved);
  const allFiles = walkFiles(resolved, resolved);

  let totalSourceFiles = 0;
  let totalSourceLines = 0;
  let prodSourceLines = 0;
  const sourceStats = [];
  const testScripts = [];
  const deployScripts = [];
  const secretFindings = [];

  const isTestFile = (relPath) =>
    /(^|\/)(tests?|__tests__|e2e)\//i.test(relPath) || /(\.test\.|\.spec\.|-test\.)/i.test(relPath);

  for (const f of allFiles) {
    const ext = path.extname(f.relPath).toLowerCase();
    if (SOURCE_EXTS.has(ext) && !/\.(min|bundle)\.(js|mjs|cjs|css)$/i.test(f.relPath)) {
      const lines = countLinesFast(f.fullPath);
      totalSourceFiles++;
      totalSourceLines += lines;
      if (!isTestFile(f.relPath)) {
        prodSourceLines += lines;
      }
      sourceStats.push({ file: f.relPath, lines });
      if (lines > 1500) {
        // monolith candidate tracked via sourceStats
      }
      if (!isTestFile(f.relPath)) {
        scanSecretsInFile(f.fullPath, f.relPath, secretFindings);
      }
    }
    if (/(^|\/)(test|tests|e2e|.*-test\.|.*\.test\.)/i.test(f.relPath) && /\.(mjs|ts|js|py|sh|ps1)$/i.test(f.relPath)) {
      testScripts.push(f.relPath);
    }
    if (/^(deploy|scripts\/deploy|.*deploy.*\.(ps1|sh)|docker-compose.*\.ya?ml)$/i.test(f.relPath)) {
      deployScripts.push(f.relPath);
    }
  }

  sourceStats.sort((a, b) => b.lines - a.lines);
  const topHotspots = sourceStats.slice(0, topN).map((s) => ({
    ...s,
    level: s.lines > 3000 ? 'CRITICAL' : s.lines > 1500 ? 'WARN' : 'OK'
  }));

  const isGitRepo = runGit(resolved, ['rev-parse', '--is-inside-work-tree']) === 'true';
  const branch = isGitRepo ? runGit(resolved, ['rev-parse', '--abbrev-ref', 'HEAD']) : null;
  const head = isGitRepo ? runGit(resolved, ['rev-parse', '--short', 'HEAD']) : null;
  const statusPorcelain = isGitRepo ? runGit(resolved, ['status', '--porcelain']) : '';
  const dirtyCount = statusPorcelain ? statusPorcelain.split(/\r?\n/).filter(Boolean).length : 0;

  const trackedSensitive = [];
  const trackedLargeFiles = [];
  if (isGitRepo) {
    const trackedRaw = runGit(resolved, ['ls-files']) || '';
    for (const rel of trackedRaw.split(/\r?\n/).filter(Boolean)) {
      if (/(^|\/)\.env($|\.)/i.test(rel) && !/\.example$/i.test(rel)) {
        trackedSensitive.push({ type: 'tracked_env', file: rel });
      }
      else if (/\.(pem|key|p12|pfx)$/i.test(rel)) {
        trackedSensitive.push({ type: 'tracked_key_file', file: rel });
      }
      else if (/\.sql$/i.test(rel) && !/(^|\/)migrations?\//i.test(rel) && /(^|\/)(backups?|dumps?)\/|(backup|dump)/i.test(rel)) {
        trackedSensitive.push({ type: 'tracked_sql_backup', file: rel });
      }
      const abs = path.join(resolved, rel);
      try {
        const st = fs.statSync(abs);
        if (st.size > 10 * 1024 * 1024) {
          trackedLargeFiles.push({ file: rel, sizeMB: Number((st.size / (1024 * 1024)).toFixed(2)) });
        }
      }
      catch {
        // ignore missing tracked file
      }
    }
  }

  const governanceDocs = {
    agentsMd: fs.existsSync(path.join(resolved, 'AGENTS.md')),
    projectStateMd: fs.existsSync(path.join(resolved, 'PROJECT_STATE.md')),
    projectMemoryMd: fs.existsSync(path.join(resolved, 'PROJECT_MEMORY.md')),
    handoverMd: fs.existsSync(path.join(resolved, 'HANDOVER.md'))
  };

  let governanceStaleness = 'UNKNOWN';
  if (isGitRepo) {
    const lastCodeTs = Number(runGit(resolved, ['log', '-n', '1', '--format=%ct']) || '0');
    const stateFile = governanceDocs.projectStateMd ? 'PROJECT_STATE.md' : (governanceDocs.agentsMd ? 'AGENTS.md' : null);
    if (stateFile && lastCodeTs > 0) {
      const docTs = Number(runGit(resolved, ['log', '-n', '1', '--format=%ct', '--', stateFile]) || '0');
      if (docTs === 0) {
        governanceStaleness = 'UNTRACKED_OR_NEW';
      }
      else {
        const diffDays = Math.floor((lastCodeTs - docTs) / 86400);
        governanceStaleness = diffDays > 7 ? `STALE_${diffDays}D` : 'CURRENT';
      }
    }
    else if (!stateFile) {
      governanceStaleness = 'MISSING';
    }
  }

  const nonTestHotspotCritical = sourceStats.some((s) => s.lines > 3000 && !isTestFile(s.file));
  const suggestedTier = prodSourceLines > 20000 || nonTestHotspotCritical
    ? 'L'
    : prodSourceLines >= 2000
      ? 'M'
      : 'S';

  return {
    targetDir: resolved,
    techStack: detectTechStack(resolved, topEntries),
    sourceSummary: {
      totalSourceFiles,
      totalSourceLines,
      prodSourceLines,
      suggestedTier
    },
    topHotspots,
    git: {
      isGitRepo,
      branch,
      head,
      dirtyCount
    },
    securityAndHygiene: {
      trackedSensitive,
      trackedLargeFiles,
      secretFindings
    },
    governance: {
      docs: governanceDocs,
      staleness: governanceStaleness
    },
    entrypoints: {
      testScripts: testScripts.slice(0, 15),
      deployScripts: deployScripts.slice(0, 10)
    },
    disclaimer: 'STATIC_INSPECTION_ONLY: Static inspection does not constitute runtime verification or deployment authorization.'
  };
}

export function formatInspectReport(result) {
  const lines = [
    `# AI CTO Inspect Report`,
    `- Target: ${result.targetDir}`,
    `- Tech Stack: ${result.techStack.length ? result.techStack.join(', ') : 'Unknown'}`,
    `- Source Files: ${result.sourceSummary.totalSourceFiles} | Total Source LOC: ${result.sourceSummary.totalSourceLines} | Suggested Tier: Tier ${result.sourceSummary.suggestedTier}`,
    `- Git: ${result.git.isGitRepo ? `${result.git.branch} @ ${result.git.head} (dirty: ${result.git.dirtyCount})` : 'Not a Git repo'}`,
    `- Governance Docs: AGENTS.md=${result.governance.docs.agentsMd}, PROJECT_STATE.md=${result.governance.docs.projectStateMd}, PROJECT_MEMORY.md=${result.governance.docs.projectMemoryMd} | Freshness: ${result.governance.staleness}`,
    '',
    '## Top Source Hotspots'
  ];
  if (result.topHotspots.length === 0) {
    lines.push('- (none)');
  }
  else {
    for (const h of result.topHotspots) {
      lines.push(`- [${h.level}] ${h.file} (${h.lines} lines)`);
    }
  }
  lines.push('', '## Security & Hygiene Redlines');
  const secCount = result.securityAndHygiene.trackedSensitive.length + result.securityAndHygiene.secretFindings.length;
  if (secCount === 0 && result.securityAndHygiene.trackedLargeFiles.length === 0) {
    lines.push('- PASS: No tracked sensitive files or hardcoded secret patterns detected.');
  }
  else {
    const grouped = new Map();
    for (const ts of result.securityAndHygiene.trackedSensitive) {
      if (!grouped.has(ts.type)) grouped.set(ts.type, []);
      grouped.get(ts.type).push(ts.file);
    }
    for (const [type, files] of grouped.entries()) {
      if (files.length <= 5) {
        for (const f of files) lines.push(`- [HIGH] ${type}: ${f}`);
      }
      else {
        const samples = files.slice(0, 3).join(', ');
        lines.push(`- [HIGH] ${type}: ${files.length} files (samples: ${samples}, ... +${files.length - 3} more)`);
      }
    }

    const secretFindings = result.securityAndHygiene.secretFindings;
    for (const sf of secretFindings.slice(0, 5)) {
      lines.push(`- [${sf.severity}] ${sf.rule}: ${sf.file}:${sf.line} (value: ${sf.value})`);
    }
    if (secretFindings.length > 5) {
      lines.push(`- [HIGH] ... +${secretFindings.length - 5} more secret findings (use --json for full list)`);
    }

    const largeFiles = result.securityAndHygiene.trackedLargeFiles;
    for (const lf of largeFiles.slice(0, 5)) {
      lines.push(`- [WARN] tracked_large_file: ${lf.file} (${lf.sizeMB} MB)`);
    }
    if (largeFiles.length > 5) {
      lines.push(`- [WARN] ... +${largeFiles.length - 5} more large files (use --json for full list)`);
    }
  }
  lines.push('', `> ${result.disclaimer}`);
  return lines.join('\n');
}
