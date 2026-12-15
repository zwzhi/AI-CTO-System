#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { inspectProject, formatInspectReport } from '../lib/inspect.mjs';
import { initProject, formatInitReport } from '../lib/init.mjs';
import { runGate, formatGateReport } from '../lib/gate.mjs';
import { distillProject, formatDistillReport } from '../lib/distill.mjs';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const CTO_ROOT = path.resolve(__dirname, '..');
const PKG_VERSION = JSON.parse(fs.readFileSync(path.join(CTO_ROOT, 'package.json'), 'utf8')).version;

function parseArgs(argv) {
  const positionals = [];
  const flags = {};
  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    if (arg.startsWith('--')) {
      const key = arg.slice(2);
      const next = argv[i + 1];
      if (!next || next.startsWith('--')) {
        flags[key] = true;
      }
      else {
        flags[key] = next;
        i++;
      }
    }
    else {
      positionals.push(arg);
    }
  }
  return { positionals, flags };
}

function printHelp() {
  console.log(`AI CTO System v${PKG_VERSION} — Deterministic Architecture Probe & Gate CLI

Usage (npx ai-cto-system / ai-cto / node bin/ai-cto.mjs):
  npx ai-cto-system inspect [dir] [--json] [--top N]
  npx ai-cto-system init [dir] [--tier S|M|L] [--lang zh|en] [--with-claude-md] [--dry-run] [--json]
  npx ai-cto-system gate [dir] [--stage design|delivery|handoff] [--json]
  npx ai-cto-system distill [dir] [--lang zh|en] [--json]`);
}

function main() {
  const { positionals, flags } = parseArgs(process.argv.slice(2));
  const cmd = positionals[0];
  if (flags.version || cmd === '--version' || cmd === '-v') {
    console.log(PKG_VERSION);
    process.exit(0);
  }
  if (!cmd || flags.help || cmd === '--help' || cmd === '-h') {
    printHelp();
    process.exit(0);
  }

  const targetDir = positionals[1] || process.cwd();
  const asJson = Boolean(flags.json);

  try {
    if (cmd === 'inspect') {
      const top = flags.top ? Number.parseInt(String(flags.top), 10) : 10;
      const result = inspectProject(targetDir, { top });
      console.log(asJson ? JSON.stringify(result, null, 2) : formatInspectReport(result));
      process.exit(0);
    }
    if (cmd === 'init') {
      const result = initProject(targetDir, {
        tier: typeof flags.tier === 'string' ? flags.tier : 'M',
        lang: typeof flags.lang === 'string' ? flags.lang : 'zh',
        withClaudeMd: Boolean(flags['with-claude-md']),
        dryRun: Boolean(flags['dry-run']),
        ctoRoot: CTO_ROOT
      });
      console.log(asJson ? JSON.stringify(result, null, 2) : formatInitReport(result));
      process.exit(0);
    }
    if (cmd === 'gate') {
      const result = runGate(targetDir, {
        stage: typeof flags.stage === 'string' ? flags.stage : 'delivery'
      });
      console.log(asJson ? JSON.stringify(result, null, 2) : formatGateReport(result));
      process.exit(result.result === 'GATE_PASSED' ? 0 : 1);
    }
    if (cmd === 'distill') {
      const result = distillProject(targetDir, {
        lang: typeof flags.lang === 'string' ? flags.lang : 'zh'
      });
      console.log(asJson ? JSON.stringify(result, null, 2) : formatDistillReport(result));
      process.exit(0);
    }
    console.error(`Unknown command: ${cmd}`);
    printHelp();
    process.exit(2);
  }
  catch (err) {
    console.error(`Error: ${err instanceof Error ? err.message : String(err)}`);
    process.exit(1);
  }
}

main();
