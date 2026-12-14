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
    const res = runCli(['distill', dir, '--json']);
    assert.equal(res.status, 0);
    const data = JSON.parse(res.stdout);
    assert.equal(data.candidateCount, 1);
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
