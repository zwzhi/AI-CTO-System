import fs from 'node:fs';
import path from 'node:path';

function renderTemplate(templateText, vars) {
  let out = templateText;
  for (const [k, v] of Object.entries(vars)) {
    out = out.split(`{{${k}}}`).join(v);
  }
  return out;
}

export function initProject(targetDir, options = {}) {
  const resolved = path.resolve(targetDir);
  if (!fs.existsSync(resolved) || !fs.statSync(resolved).isDirectory()) {
    throw new Error(`Target directory does not exist: ${resolved}`);
  }

  const tier = ['S', 'M', 'L'].includes((options.tier || 'M').toUpperCase())
    ? options.tier.toUpperCase()
    : 'M';
  const lang = (options.lang || 'zh').toLowerCase() === 'en' ? 'en' : 'zh';
  const dryRun = Boolean(options.dryRun);
  const ctoRoot = options.ctoRoot;
  const templatesDir = lang === 'en' ? path.join(ctoRoot, 'templates', 'en') : path.join(ctoRoot, 'templates');

  const today = new Date().toISOString().slice(0, 10);
  const projectName = path.basename(resolved);
  const vars = {
    PROJECT_NAME: projectName,
    PROJECT_ID: `PRJ-${projectName.replace(/[^A-Za-z0-9]+/g, '-').toUpperCase()}`,
    TIER: tier,
    STAGE: 'DESIGN',
    DATE: today,
    ONE_LINE_PURPOSE: 'TODO: Fill target user & sole core value (North Star)',
    PERSISTENT_NON_GOALS: 'TODO: Fill persistent Non-Goals / over-engineering directions to resist',
    TRADEOFF_PRIORITY: 'TODO: Fill tie-breaker priority (e.g. data correctness > UX simplicity > generality)',
    ENVIRONMENTS_AND_TOPOLOGY: 'TODO: Local / Production topology',
    TECH_STACK: 'TODO: Confirm tech stack via ai-cto inspect',
    OWNER: 'TODO: Project owner',
    SHARED_INFRA_BOUNDARIES: 'TODO: Document shared host/DB boundaries if applicable',
    TEST_COMMAND: 'TODO: Fill regression test command',
    DEPLOY_COMMAND: 'TODO: Fill atomic deploy command',
    HEAD_OR_VERSION: 'UNRELEASED',
    HEALTH_STATUS: 'UNKNOWN',
    TEST_BASELINE: 'NOT_RUN',
    BACKUP_STATUS: 'UNKNOWN',
    RISK_TITLE: 'TODO: Top pre-mortem risk',
    RISK_IMPACT: 'TODO',
    RISK_MITIGATION: 'TODO',
    LAST_ACTION: 'Initialized AI CTO governance skeleton',
    VERIFICATION_EVIDENCE: 'Static init only',
    LIMITATIONS: 'Initial scaffold; business rules pending confirmation',
    UNIQUE_NEXT_ACTION: 'Confirm architecture tier and fill project rules',
    CORE_DOMAIN_RULES: 'TODO: Record confirmed domain rules',
    DATA_AND_MIGRATION_RULES: 'TODO: Record schema and migration rules',
    INTEGRATION_AND_AUTH_RULES: 'TODO: Record external API and auth rules',
    DECISION_OR_LESSON_SUMMARY: 'Initialized governance memory baseline'
  };

  const plan = [
    { rel: 'AGENTS.md', tpl: 'AGENTS_TEMPLATE.md' }
  ];
  if (tier === 'M' || tier === 'L') {
    plan.push({ rel: 'PROJECT_STATE.md', tpl: 'PROJECT_STATE_TEMPLATE.md' });
    plan.push({ rel: 'PROJECT_MEMORY.md', tpl: 'PROJECT_MEMORY_TEMPLATE.md' });
  }
  if (options.withClaudeMd) {
    plan.push({ rel: 'CLAUDE.md', literal: '# CLAUDE.md\n\n@AGENTS.md\n' });
  }

  const actions = [];
  for (const item of plan) {
    const dest = path.join(resolved, item.rel);
    if (fs.existsSync(dest)) {
      actions.push({ file: item.rel, status: 'SKIPPED_EXISTING' });
      continue;
    }
    const content = item.literal ?? renderTemplate(fs.readFileSync(path.join(templatesDir, item.tpl), 'utf8'), vars);
    if (!dryRun) {
      fs.writeFileSync(dest, content, 'utf8');
    }
    actions.push({ file: item.rel, status: dryRun ? 'WOULD_CREATE' : 'CREATED' });
  }

  if (tier === 'M' || tier === 'L') {
    const adrDir = path.join(resolved, 'docs', 'adr');
    if (fs.existsSync(adrDir)) {
      actions.push({ file: 'docs/adr/', status: 'SKIPPED_EXISTING' });
    }
    else {
      if (!dryRun) {
        fs.mkdirSync(adrDir, { recursive: true });
      }
      actions.push({ file: 'docs/adr/', status: dryRun ? 'WOULD_CREATE' : 'CREATED' });
    }
  }

  const gitignorePath = path.join(resolved, '.gitignore');
  const requiredIgnores = ['.env', '.env.local', 'SECRETS.local.md'];
  const existingIgnore = fs.existsSync(gitignorePath) ? fs.readFileSync(gitignorePath, 'utf8') : '';
  const missingIgnores = requiredIgnores.filter((pattern) => !existingIgnore.split(/\r?\n/).some((l) => l.trim() === pattern));
  if (missingIgnores.length > 0) {
    if (!dryRun) {
      const prefix = existingIgnore.length > 0 && !existingIgnore.endsWith('\n') ? '\n' : '';
      fs.writeFileSync(gitignorePath, existingIgnore + prefix + missingIgnores.join('\n') + '\n', 'utf8');
    }
    actions.push({ file: '.gitignore', status: dryRun ? 'WOULD_APPEND' : 'APPENDED', added: missingIgnores });
  }
  else {
    actions.push({ file: '.gitignore', status: 'SKIPPED_EXISTING' });
  }

  return {
    targetDir: resolved,
    tier,
    lang,
    dryRun,
    actions
  };
}

export function formatInitReport(result) {
  const lines = [
    `# AI CTO Init (${result.dryRun ? 'DRY-RUN' : 'APPLIED'})`,
    `- Target: ${result.targetDir}`,
    `- Tier: ${result.tier}`,
    `- Language: ${result.lang || 'zh'}`,
    ''
  ];
  for (const a of result.actions) {
    const extra = a.added ? ` (+ ${a.added.join(', ')})` : '';
    lines.push(`- ${a.status}: ${a.file}${extra}`);
  }
  return lines.join('\n');
}
