import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { inspectProject } from './inspect.mjs';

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

function findConflictMarkers(targetDir) {
  const raw = runGit(targetDir, ['ls-files']);
  if (!raw) return [];
  const hits = [];
  for (const rel of raw.split(/\r?\n/).filter(Boolean)) {
    const abs = path.join(targetDir, rel);
    try {
      const st = fs.statSync(abs);
      if (st.size > 512 * 1024) continue;
      const text = fs.readFileSync(abs, 'utf8');
      if (text.includes('\u0000')) continue;
      if (/^<<<<<<<\s/m.test(text) && /^=======\s*$/m.test(text) && /^>>>>>>>\s/m.test(text)) {
        hits.push(rel);
      }
    }
    catch {
      // ignore unreadable
    }
  }
  return hits;
}

export function runGate(targetDir, options = {}) {
  const stage = (options.stage || 'delivery').toLowerCase();
  if (!['design', 'delivery', 'handoff'].includes(stage)) {
    throw new Error(`Unsupported gate stage: ${stage}. Expected design | delivery | handoff.`);
  }

  const inspection = inspectProject(targetDir);
  const blockers = [];
  const warnings = [];

  if (stage === 'design') {
    if (!inspection.governance.docs.agentsMd && !inspection.governance.docs.projectMemoryMd) {
      blockers.push('Missing AGENTS.md or PROJECT_MEMORY.md baseline for design gate.');
    }
    const agentsPath = path.join(inspection.targetDir, 'AGENTS.md');
    if (fs.existsSync(agentsPath) && /GATE_BLOCKER/.test(fs.readFileSync(agentsPath, 'utf8'))) {
      blockers.push('AGENTS.md contains unresolved GATE_BLOCKER marker.');
    }
  }

  if (stage === 'delivery' || stage === 'handoff') {
    for (const ts of inspection.securityAndHygiene.trackedSensitive) {
      blockers.push(`Tracked sensitive file in Git (${ts.type}): ${ts.file}`);
    }
    for (const sf of inspection.securityAndHygiene.secretFindings) {
      blockers.push(`Suspected hardcoded secret (${sf.rule}) at ${sf.file}:${sf.line} [REDACTED]`);
    }
    for (const bf of inspection.securityAndHygiene.boundaryFindings || []) {
      blockers.push(`Renderer bundle leaks Node/main runtime module (${bf.rule}) at ${bf.file}:${bf.line} (${bf.detail})`);
    }
    if (inspection.git.isGitRepo) {
      const conflicts = findConflictMarkers(inspection.targetDir);
      for (const c of conflicts) {
        blockers.push(`Unresolved merge conflict markers in ${c}`);
      }
    }
    for (const h of inspection.topHotspots) {
      if (h.level === 'CRITICAL') {
        warnings.push(`Monolith hotspot >3000 lines (${h.lines}): ${h.file}`);
      }
    }
  }

  if (stage === 'handoff') {
    const isTierS = inspection.sourceSummary.suggestedTier === 'S';
    const hasHandoffDoc = isTierS
      ? (inspection.governance.docs.agentsMd || inspection.governance.docs.projectStateMd || inspection.governance.docs.handoverMd)
      : (inspection.governance.docs.projectStateMd || inspection.governance.docs.handoverMd);
    if (!hasHandoffDoc) {
      blockers.push(
        isTierS
          ? 'Missing AGENTS.md or PROJECT_STATE.md for Tier S session handoff.'
          : 'Missing PROJECT_STATE.md or HANDOVER.md for session handoff.'
      );
    }
    else if (inspection.governance.staleness.startsWith('STALE_')) {
      blockers.push(`State document is stale (${inspection.governance.staleness}) relative to latest code commit.`);
    }
    else if (
      inspection.governance.stateDrift &&
      (inspection.governance.stateDrift.anchorFile === 'PROJECT_STATE.md' || inspection.governance.stateDrift.anchorFile === 'HANDOVER.md') &&
      inspection.governance.stateDrift.commitsBehind > 0
    ) {
      warnings.push(
        `${inspection.governance.stateDrift.anchorFile} is ${inspection.governance.stateDrift.commitsBehind} commit(s) (${inspection.governance.stateDrift.driftedFileCount} file(s)) behind HEAD; refresh Session Handoff Block before ending session.`
      );
    }
  }

  return {
    targetDir: inspection.targetDir,
    stage,
    result: blockers.length === 0 ? 'GATE_PASSED' : 'GATE_BLOCKED',
    blockers,
    warnings,
    disclaimer: 'STATIC_GATE_ONLY: Static gate passing does not replace runtime, DB transaction, or browser verification.'
  };
}

export function formatGateReport(gate) {
  const lines = [
    `# AI CTO Gate: ${gate.result} (stage: ${gate.stage})`,
    `- Target: ${gate.targetDir}`
  ];
  if (gate.blockers.length > 0) {
    lines.push('', '## Blockers');
    for (const b of gate.blockers) lines.push(`- [BLOCK] ${b}`);
  }
  if (gate.warnings.length > 0) {
    lines.push('', '## Warnings');
    for (const w of gate.warnings) lines.push(`- [WARN] ${w}`);
  }
  lines.push('', `> ${gate.disclaimer}`);
  return lines.join('\n');
}
