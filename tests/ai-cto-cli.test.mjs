import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const REPO_ROOT = path.resolve(__dirname, '..');
const CLI_PATH = path.join(REPO_ROOT, 'bin', 'ai-cto.mjs');

function makeTempRepo(prefix = 'ai-cto-v3-test-') {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), prefix));
  execFileSync('git', ['init'], { cwd: dir, stdio: 'ignore' });
  execFileSync('git', ['config', 'user.email', 'test@example.com'], { cwd: dir, stdio: 'ignore' });
  execFileSync('git', ['config', 'user.name', 'Test User'], { cwd: dir, stdio: 'ignore' });
  return dir;
}

function runCli(args) {
  try {
    const stdout = execFileSync(process.execPath, [CLI_PATH, ...args], {
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'pipe']
    });
    return { status: 0, stdout, stderr: '' };
  }
  catch (err) {
    return {
      status: typeof err.status === 'number' ? err.status : 1,
      stdout: err.stdout ? String(err.stdout) : '',
      stderr: err.stderr ? String(err.stderr) : ''
    };
  }
}

test('CLI-01 inspect detects stack, >3000 LOC monolith CRITICAL, redacted secret, and leaves repo clean', () => {
  const dir = makeTempRepo();
  try {
    fs.writeFileSync(path.join(dir, 'package.json'), JSON.stringify({ name: 'demo', dependencies: { vue: '^3.0.0' } }), 'utf8');
    const bigLines = Array.from({ length: 3050 }, (_, i) => `export const line${i} = ${i};`).join('\n');
    fs.writeFileSync(path.join(dir, 'monolith.ts'), bigLines, 'utf8');
    const secretLiteral = 'SuperSecretTestPass98765';
    fs.writeFileSync(path.join(dir, 'config.js'), `const db_pass = "${secretLiteral}";\n`, 'utf8');
    fs.writeFileSync(path.join(dir, '.env'), 'SECRET_TOKEN=abc123456\n', 'utf8');
    execFileSync('git', ['add', '-A'], { cwd: dir, stdio: 'ignore' });
    execFileSync('git', ['commit', '-m', 'init'], { cwd: dir, stdio: 'ignore' });

    const beforeStatus = execFileSync('git', ['status', '--porcelain'], { cwd: dir, encoding: 'utf8' });
    const res = runCli(['inspect', dir, '--json']);
    assert.equal(res.status, 0);
    assert.ok(!res.stdout.includes(secretLiteral), 'CLI inspect must NEVER echo raw secret literal');

    const data = JSON.parse(res.stdout);
    assert.ok(data.techStack.includes('Vue'));
    assert.equal(data.sourceSummary.suggestedTier, 'L');
    assert.equal(data.topHotspots[0].file, 'monolith.ts');
    assert.equal(data.topHotspots[0].level, 'CRITICAL');
    assert.ok(data.securityAndHygiene.trackedSensitive.some((s) => s.type === 'tracked_env'));
    assert.ok(data.securityAndHygiene.secretFindings.some((f) => f.file === 'config.js' && f.value === '[REDACTED]'));

    const afterStatus = execFileSync('git', ['status', '--porcelain'], { cwd: dir, encoding: 'utf8' });
    assert.equal(afterStatus, beforeStatus, 'inspect must be 100% read-only');
  }
  finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
});

test('CLI-02 init supports dry-run, Tier S vs M, .gitignore safeguard, and never overwrites existing files', () => {
  const dir = makeTempRepo();
  try {
    const customAgents = '# Custom AGENTS\nDo not overwrite me.\n';
    fs.writeFileSync(path.join(dir, 'AGENTS.md'), customAgents, 'utf8');

    const dry = runCli(['init', dir, '--tier', 'M', '--dry-run', '--json']);
    assert.equal(dry.status, 0);
    assert.ok(!fs.existsSync(path.join(dir, 'PROJECT_STATE.md')), 'dry-run must not write files');

    const apply = runCli(['init', dir, '--tier', 'M', '--json']);
    assert.equal(apply.status, 0);
    const applyData = JSON.parse(apply.stdout);
    assert.equal(fs.readFileSync(path.join(dir, 'AGENTS.md'), 'utf8'), customAgents, 'existing AGENTS.md must stay intact');
    assert.ok(applyData.actions.some((a) => a.file === 'AGENTS.md' && a.status === 'SKIPPED_EXISTING'));
    assert.ok(fs.existsSync(path.join(dir, 'PROJECT_STATE.md')));
    assert.ok(fs.existsSync(path.join(dir, 'PROJECT_MEMORY.md')));
    assert.ok(fs.existsSync(path.join(dir, 'docs', 'adr')));
    const gitignore = fs.readFileSync(path.join(dir, '.gitignore'), 'utf8');
    assert.ok(gitignore.includes('SECRETS.local.md'));
    assert.ok(gitignore.includes('.env.local'));

    const dirS = makeTempRepo('ai-cto-v3-tier-s-');
    try {
      const applyS = runCli(['init', dirS, '--tier', 'S', '--json']);
      assert.equal(applyS.status, 0);
      assert.ok(fs.existsSync(path.join(dirS, 'AGENTS.md')));
      const agentsS = fs.readFileSync(path.join(dirS, 'AGENTS.md'), 'utf8');
      assert.ok(agentsS.includes('北极星罗盘') && agentsS.includes('核心北极星'), 'zh AGENTS.md must include North Star Compass heading and Core North Star');
      assert.ok(agentsS.includes('Persistent Non-Goals') && agentsS.includes('Trade-off Priority'), 'zh AGENTS.md must include 3-line North Star Compass fields');
      assert.ok(!agentsS.includes('{{'), 'zh AGENTS.md must have zero unreplaced placeholders');
      assert.ok(!fs.existsSync(path.join(dirS, 'PROJECT_STATE.md')), 'Tier S init must not force PROJECT_STATE.md');
      assert.ok(!fs.existsSync(path.join(dirS, 'PROJECT_MEMORY.md')), 'Tier S init must not force PROJECT_MEMORY.md');
      const gitignoreS = fs.readFileSync(path.join(dirS, '.gitignore'), 'utf8');
      assert.ok(gitignoreS.includes('.env'));
      assert.ok(gitignoreS.includes('.env.local'));
      assert.ok(gitignoreS.includes('SECRETS.local.md'));
    }
    finally {
      fs.rmSync(dirS, { recursive: true, force: true });
    }
  }
  finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
});

test('CLI-03 gate blocks tracked .env, conflict markers, and stale handoff; passes when clean', () => {
  const dir = makeTempRepo();
  try {
    fs.writeFileSync(path.join(dir, 'AGENTS.md'), '# Agents\n', 'utf8');
    fs.writeFileSync(path.join(dir, 'PROJECT_STATE.md'), '# State\n', 'utf8');
    fs.writeFileSync(path.join(dir, 'app.js'), '<<<<<<< HEAD\nconst a = 1;\n=======\nconst a = 2;\n>>>>>>> branch\n', 'utf8');
    execFileSync('git', ['add', '-A'], { cwd: dir, stdio: 'ignore' });
    execFileSync('git', ['commit', '-m', 'add conflict'], { cwd: dir, stdio: 'ignore' });

    const blocked = runCli(['gate', dir, '--stage', 'delivery', '--json']);
    assert.equal(blocked.status, 1);
    const blockedData = JSON.parse(blocked.stdout);
    assert.equal(blockedData.result, 'GATE_BLOCKED');
    assert.ok(blockedData.blockers.some((b) => b.includes('conflict')));

    fs.writeFileSync(path.join(dir, 'app.js'), 'export const a = 2;\n', 'utf8');
    execFileSync('git', ['add', 'app.js'], { cwd: dir, stdio: 'ignore' });
    execFileSync('git', ['commit', '-m', 'resolve conflict'], { cwd: dir, stdio: 'ignore' });

    const passed = runCli(['gate', dir, '--stage', 'handoff', '--json']);
    assert.equal(passed.status, 0);
    const passedData = JSON.parse(passed.stdout);
    assert.equal(passedData.result, 'GATE_PASSED');
    assert.ok(passedData.disclaimer.includes('STATIC_GATE_ONLY'));

    const tierS = makeTempRepo('ai-cto-v3-gate-s-');
    try {
      fs.writeFileSync(path.join(tierS, 'AGENTS.md'), '# Tier S Tool\n', 'utf8');
      fs.writeFileSync(path.join(tierS, 'tool.mjs'), 'export const x = 1;\n', 'utf8');
      execFileSync('git', ['add', '-A'], { cwd: tierS, stdio: 'ignore' });
      execFileSync('git', ['commit', '-m', 'tier s'], { cwd: tierS, stdio: 'ignore' });
      const passS = runCli(['gate', tierS, '--stage', 'handoff', '--json']);
      assert.equal(passS.status, 0, 'Tier S handoff gate must pass with current AGENTS.md alone');
      assert.equal(JSON.parse(passS.stdout).result, 'GATE_PASSED');
    }
    finally {
      fs.rmSync(tierS, { recursive: true, force: true });
    }

    const tierM = makeTempRepo('ai-cto-v3-gate-m-');
    try {
      fs.writeFileSync(path.join(tierM, 'AGENTS.md'), '# Tier M App\n', 'utf8');
      const mLines = Array.from({ length: 2100 }, (_, i) => `export const m${i} = ${i};`).join('\n');
      fs.writeFileSync(path.join(tierM, 'app.ts'), mLines, 'utf8');
      execFileSync('git', ['add', '-A'], { cwd: tierM, stdio: 'ignore' });
      execFileSync('git', ['commit', '-m', 'tier m'], { cwd: tierM, stdio: 'ignore' });
      const blockM = runCli(['gate', tierM, '--stage', 'handoff', '--json']);
      assert.equal(blockM.status, 1, 'Tier M handoff gate must block without PROJECT_STATE.md or HANDOVER.md');
      assert.equal(JSON.parse(blockM.stdout).result, 'GATE_BLOCKED');
    }
    finally {
      fs.rmSync(tierM, { recursive: true, force: true });
    }
  }
  finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
});

test('CLI-04 distill extracts pitfall rules and scrubs IPs, URLs, emails, and user paths', () => {
  const dir = makeTempRepo();
  try {
    fs.writeFileSync(
      path.join(dir, 'PROJECT_MEMORY.md'),
      [
        '# Memory',
        '- 教训：严禁把 192.168.10.22 或 https://internal.example.org/admin 写进仓库；联系人 admin@example.com；本机 C:\\Users\\Alice\\secret 禁止入库。',
        '- 普通记录：今天开了个会。'
      ].join('\n'),
      'utf8'
    );
    fs.writeFileSync(
      path.join(dir, 'AGENTS.md'),
      [
        '# Rules',
        '1. 严禁直连生产数据库手工改表，必须执行可重放迁移脚本。'
      ].join('\n'),
      'utf8'
    );
    const res = runCli(['distill', dir, '--json']);
    assert.equal(res.status, 0);
    const data = JSON.parse(res.stdout);
    assert.equal(data.candidateCount, 2, 'distill must extract both bulleted and numbered rules');
    const text = data.candidates[0].text;
    assert.ok(!text.includes('192.168.10.22'));
    assert.ok(!text.includes('internal.example.org'));
    assert.ok(!text.includes('admin@example.com'));
    assert.ok(!text.includes('Alice'));
    assert.ok(text.includes('<REDACTED_IP>'));
    assert.ok(text.includes('<REDACTED_URL>'));
    assert.ok(text.includes('<REDACTED_EMAIL>'));
    assert.ok(text.includes('<REDACTED_USER_PATH>'));
  }
  finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
});

test('CLI-05 inspect excludes backups/dot-dirs from LOC, detects subpackage stacks, and collapses >5 SQL backups', () => {
  const dir = makeTempRepo();
  try {
    fs.mkdirSync(path.join(dir, 'frontend'), { recursive: true });
    fs.writeFileSync(path.join(dir, 'frontend', 'package.json'), JSON.stringify({ dependencies: { vue: '^3.4.0', 'element-plus': '^2.0.0' } }), 'utf8');
    fs.writeFileSync(path.join(dir, 'pyproject.toml'), '[project]\ndependencies = ["fastapi", "pytest"]\n', 'utf8');
    fs.mkdirSync(path.join(dir, 'src'), { recursive: true });
    fs.writeFileSync(path.join(dir, 'src', 'app.ts'), 'export const ok = true;\nexport const x = 1;', 'utf8');
    fs.mkdirSync(path.join(dir, 'src', '.mimosa'), { recursive: true });
    fs.writeFileSync(path.join(dir, 'src', '.mimosa', 'cache.ts'), Array.from({ length: 500 }, () => 'const c = 1;').join('\n'), 'utf8');
    fs.mkdirSync(path.join(dir, 'backups'), { recursive: true });
    for (let i = 1; i <= 7; i++) {
      fs.writeFileSync(path.join(dir, 'backups', `dump-${i}.sql`), Array.from({ length: 200 }, () => 'SELECT 1;').join('\n'), 'utf8');
    }
    execFileSync('git', ['add', '-A'], { cwd: dir, stdio: 'ignore' });
    execFileSync('git', ['commit', '-m', 'init'], { cwd: dir, stdio: 'ignore' });

    const jsonRes = runCli(['inspect', dir, '--json']);
    assert.equal(jsonRes.status, 0);
    const data = JSON.parse(jsonRes.stdout);
    assert.ok(data.techStack.includes('Vue'));
    assert.ok(data.techStack.includes('Element Plus'));
    assert.ok(data.techStack.includes('FastAPI'));
    assert.ok(data.techStack.includes('Pytest'));
    assert.equal(data.sourceSummary.totalSourceLines, 2, 'backups and .mimosa must be excluded from source LOC');
    assert.equal(data.securityAndHygiene.trackedSensitive.length, 7, 'all 7 SQL backups must still be detected');

    const mdRes = runCli(['inspect', dir]);
    assert.equal(mdRes.status, 0);
    assert.ok(mdRes.stdout.includes('tracked_sql_backup: 7 files'));
    assert.ok(mdRes.stdout.includes('+4 more'));
  }
  finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
});

test('CLI-06 inspect detects Gitleaks-class API tokens and DB URI passwords with [REDACTED], ignoring placeholders', () => {
  const dir = makeTempRepo();
  try {
    const openaiKey = 'sk-proj-' + 'A1b2C3d4E5f6G7h8I9j0K1l2M3';
    const githubPat = 'ghp_' + 'Z9y8X7w6V5u4T3s2R1q0P9o8N7';
    const dbPass = 'ProdDbSecret99!';
    const dbUri = `postgres://appuser:${dbPass}@db.internal:5432/prod`;
    const weakPin = '123' + '456';
    const weakPg = 'post' + 'gres';
    fs.writeFileSync(
      path.join(dir, 'secrets.ts'),
      [
        `export const k1 = "${openaiKey}";`,
        `export const k2 = "${githubPat}";`,
        `export const dsn = "${dbUri}";`,
        `const mysql_pwd = "${weakPin}";`,
        `export const pgWeak = "postgres://admin:${weakPg}@db.internal:5432/prod";`,
        `export const doc1 = "postgres://user:password@localhost:5432/dev";`,
        `export const doc2 = "postgres://user:<password>@localhost:5432/dev";`
      ].join('\n'),
      'utf8'
    );
    execFileSync('git', ['add', '-A'], { cwd: dir, stdio: 'ignore' });
    execFileSync('git', ['commit', '-m', 'add secrets fixture'], { cwd: dir, stdio: 'ignore' });

    const res = runCli(['inspect', dir, '--json']);
    assert.equal(res.status, 0);
    assert.ok(!res.stdout.includes(openaiKey), 'must never echo raw OpenAI key');
    assert.ok(!res.stdout.includes(githubPat), 'must never echo raw GitHub PAT');
    assert.ok(!res.stdout.includes(dbPass), 'must never echo raw DB password');

    const data = JSON.parse(res.stdout);
    const findings = data.securityAndHygiene.secretFindings;
    assert.equal(findings.length, 5, `expected 5 real secret findings, got ${findings.length}`);
    assert.equal(findings.filter((f) => f.rule === 'ai_or_platform_api_token').length, 2);
    assert.equal(findings.filter((f) => f.rule === 'connection_string_password').length, 2);
    assert.equal(findings.filter((f) => f.rule === 'hardcoded_password').length, 1);
    assert.ok(findings.every((f) => f.value === '[REDACTED]'));
  }
  finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
});

test('CLI-07 self-dogfooding audit on REPO_ROOT passes inspect, all 3 gate stages, init --tier S, and distill', () => {
  const inspectRes = runCli(['inspect', REPO_ROOT, '--json']);
  assert.equal(inspectRes.status, 0);
  const inspectData = JSON.parse(inspectRes.stdout);
  assert.equal(inspectData.sourceSummary.suggestedTier, 'S');
  assert.equal(inspectData.securityAndHygiene.trackedSensitive.length, 0);
  assert.equal(inspectData.securityAndHygiene.secretFindings.length, 0);
  assert.equal(inspectData.governance.docs.agentsMd, true);

  for (const stage of ['design', 'delivery', 'handoff']) {
    const gateRes = runCli(['gate', REPO_ROOT, '--stage', stage, '--json']);
    assert.equal(gateRes.status, 0, `self-gate stage=${stage} must pass`);
    const gateData = JSON.parse(gateRes.stdout);
    assert.equal(gateData.result, 'GATE_PASSED');
    assert.equal(gateData.blockers.length, 0);
  }

  const initDry = runCli(['init', REPO_ROOT, '--tier', 'S', '--dry-run', '--json']);
  assert.equal(initDry.status, 0);
  const initData = JSON.parse(initDry.stdout);
  assert.ok(initData.actions.every((a) => a.status === 'SKIPPED_EXISTING'), 'REPO_ROOT AGENTS.md and .gitignore must already be complete');

  const distillRes = runCli(['distill', REPO_ROOT, '--json']);
  assert.equal(distillRes.status, 0);
  const distillData = JSON.parse(distillRes.stdout);
  assert.ok(distillData.candidateCount >= 5, `expected >= 5 distilled rules from REPO_ROOT, got ${distillData.candidateCount}`);
});

test('CLI-08 init and distill support --lang en cleanly with zero unreplaced placeholders', () => {
  const dir = makeTempRepo('ai-cto-v32-en-');
  try {
    const initRes = runCli(['init', dir, '--tier', 'M', '--lang', 'en', '--json']);
    assert.equal(initRes.status, 0);
    const initData = JSON.parse(initRes.stdout);
    assert.equal(initData.lang, 'en');

    const agentsText = fs.readFileSync(path.join(dir, 'AGENTS.md'), 'utf8');
    const stateText = fs.readFileSync(path.join(dir, 'PROJECT_STATE.md'), 'utf8');
    const memoryText = fs.readFileSync(path.join(dir, 'PROJECT_MEMORY.md'), 'utf8');
    assert.ok(agentsText.includes('3-Minute Project Overview') || agentsText.includes('Non-Negotiable Engineering Redlines'));
    assert.ok(agentsText.includes('North Star Compass') && agentsText.includes('Core North Star') && agentsText.includes('Persistent Non-Goals') && agentsText.includes('Trade-off Priority'), 'en AGENTS.md must include 3-line North Star Compass');
    assert.ok(!agentsText.includes('{{') && !stateText.includes('{{') && !memoryText.includes('{{'), 'must have zero unreplaced placeholders');

    fs.appendFileSync(path.join(dir, 'PROJECT_MEMORY.md'), '\n- Guardrail: Never store raw credentials or 192.168.1.50 in repository files.\n', 'utf8');
    const distillMd = runCli(['distill', dir, '--lang', 'en']);
    assert.equal(distillMd.status, 0);
    assert.ok(distillMd.stdout.includes('# KN-CANDIDATE: Sanitized Lessons Distilled from'));
    assert.ok(distillMd.stdout.includes('<REDACTED_IP>'));

    const distillJson = runCli(['distill', dir, '--lang', 'en', '--json']);
    assert.equal(distillJson.status, 0);
    const distillData = JSON.parse(distillJson.stdout);
    assert.equal(distillData.lang, 'en');
    assert.ok(distillData.candidateCount >= 1);
  }
  finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
});

test('CLI-09 init --with-claude-md generates non-destructive CLAUDE.md bridge pointing to @AGENTS.md', () => {
  const dir = makeTempRepo('ai-cto-v33-claude-');
  try {
    const first = runCli(['init', dir, '--tier', 'S', '--with-claude-md', '--json']);
    assert.equal(first.status, 0);
    const claudePath = path.join(dir, 'CLAUDE.md');
    assert.ok(fs.existsSync(claudePath), 'CLAUDE.md must be created when --with-claude-md is passed');
    const claudeContent = fs.readFileSync(claudePath, 'utf8');
    assert.ok(claudeContent.includes('@AGENTS.md'), 'CLAUDE.md must reference @AGENTS.md');

    const customClaude = '# Custom CLAUDE\n@AGENTS.md\nCustom rule.\n';
    fs.writeFileSync(claudePath, customClaude, 'utf8');
    const second = runCli(['init', dir, '--tier', 'S', '--with-claude-md', '--json']);
    assert.equal(second.status, 0);
    const secondData = JSON.parse(second.stdout);
    assert.ok(secondData.actions.some((a) => a.file === 'CLAUDE.md' && a.status === 'SKIPPED_EXISTING'));
    assert.equal(fs.readFileSync(claudePath, 'utf8'), customClaude, 'existing CLAUDE.md must never be overwritten');
  }
  finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
});

test('CLI-10 inspect and delivery gate block direct and transitive node:* runtime leaks in src/renderer while allowing type-only and browser-safe shared imports', () => {
  const dir = makeTempRepo('ai-cto-v33-boundary-');
  try {
    fs.mkdirSync(path.join(dir, 'src', 'utils'), { recursive: true });
    fs.mkdirSync(path.join(dir, 'src', 'core'), { recursive: true });
    fs.mkdirSync(path.join(dir, 'src', 'shared'), { recursive: true });
    fs.mkdirSync(path.join(dir, 'src', 'renderer'), { recursive: true });

    fs.writeFileSync(path.join(dir, 'AGENTS.md'), '# Boundary App\n', 'utf8');
    fs.writeFileSync(path.join(dir, 'src', 'utils', 'hash.ts'), "import { createHash } from 'node:crypto';\nexport const sha = (s: string) => createHash('sha256').update(s).digest('hex');\n", 'utf8');
    fs.writeFileSync(path.join(dir, 'src', 'core', 'updater.ts'), "import { sha } from '../utils/hash.ts';\nexport const checkHash = (s: string) => sha(s);\n", 'utf8');
    fs.writeFileSync(path.join(dir, 'src', 'shared', 'semver.ts'), 'export const isNewer = (a: string, b: string) => a > b;\n', 'utf8');
    fs.writeFileSync(
      path.join(dir, 'src', 'renderer', 'App.tsx'),
      "import type { Stats } from 'node:fs';\nimport { checkHash } from '@core/updater.ts';\nexport const ok = (x: Stats | null) => Boolean(x) || checkHash('1') !== '';\n",
      'utf8',
    );
    execFileSync('git', ['add', '-A'], { cwd: dir, stdio: 'ignore' });
    execFileSync('git', ['commit', '-m', 'add transitive node leak'], { cwd: dir, stdio: 'ignore' });

    const inspectBad = runCli(['inspect', dir, '--json']);
    assert.equal(inspectBad.status, 0);
    const badData = JSON.parse(inspectBad.stdout);
    assert.equal(badData.securityAndHygiene.boundaryFindings.length, 1);
    assert.equal(badData.securityAndHygiene.boundaryFindings[0].file, 'src/renderer/App.tsx');
    assert.ok(badData.securityAndHygiene.boundaryFindings[0].detail.includes('node:crypto'));

    const gateBlocked = runCli(['gate', dir, '--stage', 'delivery', '--json']);
    assert.equal(gateBlocked.status, 1, 'delivery gate must block transitive node:* leak in renderer');
    assert.equal(JSON.parse(gateBlocked.stdout).result, 'GATE_BLOCKED');

    // Fix: point renderer to browser-safe @shared/semver.ts while keeping type-only node:fs import
    fs.writeFileSync(
      path.join(dir, 'src', 'renderer', 'App.tsx'),
      "import type { Stats } from 'node:fs';\nimport { isNewer } from '@shared/semver.ts';\nexport const ok = (x: Stats | null) => Boolean(x) || isNewer('2', '1');\n",
      'utf8',
    );
    execFileSync('git', ['add', '-A'], { cwd: dir, stdio: 'ignore' });
    execFileSync('git', ['commit', '-m', 'fix boundary to shared'], { cwd: dir, stdio: 'ignore' });

    const inspectGood = runCli(['inspect', dir, '--json']);
    assert.equal(inspectGood.status, 0);
    const goodData = JSON.parse(inspectGood.stdout);
    assert.equal(goodData.securityAndHygiene.boundaryFindings.length, 0);

    const gatePassed = runCli(['gate', dir, '--stage', 'delivery', '--json']);
    assert.equal(gatePassed.status, 0, 'delivery gate must pass once renderer uses browser-safe shared helper');
    assert.equal(JSON.parse(gatePassed.stdout).result, 'GATE_PASSED');
  }
  finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
});

test('CLI-11 inspect tracks PROJECT_STATE.md commit/file drift, handoff gate warns (<10) and blocks (>=10) same-day commits, and --version matches package.json', () => {
  const pkgVersion = JSON.parse(fs.readFileSync(path.join(REPO_ROOT, 'package.json'), 'utf8')).version;
  const verRes = runCli(['--version']);
  assert.equal(verRes.status, 0);
  assert.equal(verRes.stdout.trim(), pkgVersion);

  const dir = makeTempRepo('ai-cto-v34-drift-');
  try {
    fs.writeFileSync(path.join(dir, 'AGENTS.md'), '# Drift App\n', 'utf8');
    fs.writeFileSync(path.join(dir, 'PROJECT_STATE.md'), '# State\n- baseline: init\n', 'utf8');
    fs.writeFileSync(path.join(dir, 'app.js'), 'export const v = 0;\n', 'utf8');
    execFileSync('git', ['add', '-A'], { cwd: dir, stdio: 'ignore' });
    execFileSync('git', ['commit', '-m', 'init state'], { cwd: dir, stdio: 'ignore' });

    for (let i = 1; i <= 2; i++) {
      fs.writeFileSync(path.join(dir, 'app.js'), `export const v = ${i};\n`, 'utf8');
      execFileSync('git', ['add', 'app.js'], { cwd: dir, stdio: 'ignore' });
      execFileSync('git', ['commit', '-m', `feat ${i}`], { cwd: dir, stdio: 'ignore' });
    }

    const inspect2 = runCli(['inspect', dir, '--json']);
    assert.equal(inspect2.status, 0);
    const data2 = JSON.parse(inspect2.stdout);
    assert.ok(data2.governance.stateDrift, 'governance.stateDrift must be present');
    assert.equal(data2.governance.stateDrift.anchorFile, 'PROJECT_STATE.md');
    assert.equal(data2.governance.stateDrift.commitsBehind, 2);
    assert.ok(data2.governance.stateDrift.driftedFileCount >= 1);
    assert.equal(data2.governance.stateDrift.reverifyRequired, true);

    const gateWarn = runCli(['gate', dir, '--stage', 'handoff', '--json']);
    assert.equal(gateWarn.status, 0, 'handoff gate should still pass when <10 commits behind');
    const warnData = JSON.parse(gateWarn.stdout);
    assert.ok(warnData.warnings.some((w) => w.includes('2 commit(s)')), 'handoff gate must warn about commit drift');

    for (let i = 3; i <= 10; i++) {
      fs.writeFileSync(path.join(dir, 'app.js'), `export const v = ${i};\n`, 'utf8');
      execFileSync('git', ['add', 'app.js'], { cwd: dir, stdio: 'ignore' });
      execFileSync('git', ['commit', '-m', `feat ${i}`], { cwd: dir, stdio: 'ignore' });
    }

    const inspect10 = runCli(['inspect', dir, '--json']);
    assert.equal(inspect10.status, 0);
    const data10 = JSON.parse(inspect10.stdout);
    assert.equal(data10.governance.staleness, 'STALE_10C');
    assert.equal(data10.governance.stateDrift.commitsBehind, 10);

    const gateBlock = runCli(['gate', dir, '--stage', 'handoff', '--json']);
    assert.equal(gateBlock.status, 1, 'handoff gate must block when PROJECT_STATE.md is >=10 commits behind');
    assert.equal(JSON.parse(gateBlock.stdout).result, 'GATE_BLOCKED');

    // Refresh PROJECT_STATE.md
    fs.writeFileSync(path.join(dir, 'PROJECT_STATE.md'), '# State\n- baseline: v10 refreshed\n', 'utf8');
    execFileSync('git', ['add', 'PROJECT_STATE.md'], { cwd: dir, stdio: 'ignore' });
    execFileSync('git', ['commit', '-m', 'refresh state'], { cwd: dir, stdio: 'ignore' });

    const inspectClean = runCli(['inspect', dir, '--json']);
    assert.equal(inspectClean.status, 0);
    const cleanData = JSON.parse(inspectClean.stdout);
    assert.equal(cleanData.governance.staleness, 'CURRENT');
    assert.equal(cleanData.governance.stateDrift.commitsBehind, 0);

    const gatePass = runCli(['gate', dir, '--stage', 'handoff', '--json']);
    assert.equal(gatePass.status, 0);
    assert.equal(JSON.parse(gatePass.stdout).result, 'GATE_PASSED');
  }
  finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
});
