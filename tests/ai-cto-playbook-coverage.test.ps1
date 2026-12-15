[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Assert-True {
  param([Parameter(Mandatory = $true)][bool]$Condition, [Parameter(Mandatory = $true)][string]$Message)
  if (-not $Condition) { throw $Message }
}

$root = Split-Path -Parent $PSScriptRoot

$requiredFiles = @(
  'docs\00-CONSTITUTION_AND_ROUTING.md',
  'docs\01-TECH_DECISION_AND_FRAMING.md',
  'docs\02-ARCHITECTURE_PLAYBOOK.md',
  'docs\03-QUALITY_AND_DELIVERY.md',
  'docs\04-ONBOARDING_AND_OPS.md',
  'docs\GETTING_STARTED.md',
  'docs\adr\ADR-0001-GOVERNANCE-HOST-SEPARATION.md',
  'docs\adr\ADR-0002-TIERED-EVIDENCE-DRIVEN-CTO.md',
  'docs\adr\ADR-0003-V3-DISTILLATION-AND-PROBE-CLI.md',
  'templates\AGENTS_TEMPLATE.md',
  'templates\PROJECT_STATE_TEMPLATE.md',
  'templates\PROJECT_MEMORY_TEMPLATE.md',
  'templates\ADR_TEMPLATE.md',
  'templates\KNOWLEDGE_CARD_TEMPLATE.md',
  'knowledge_base\README.md',
  'knowledge_base\KN-ARCH-001-shared-server-and-db-isolation.md',
  'knowledge_base\KN-ARCH-002-notification-and-workflow-blast-radius.md',
  'knowledge_base\KN-ARCH-003-electron-renderer-node-boundary.md',
  'knowledge_base\KN-DATA-001-deterministic-pagination-and-silent-refresh.md',
  'knowledge_base\KN-DATA-002-prod-only-schema-and-rollback-tx-testing.md',
  'knowledge_base\KN-QUAL-001-falsifiable-control-group-and-deploy-readback.md',
  'knowledge_base\KN-SEC-001-zero-secret-and-pii-minimization.md',
  'knowledge_base\KN-ENV-001-windows-unicode-dual-shell-and-line-endings.md',
  'knowledge_base\KN-AI-001-advisory-ai-boundary-and-monolith-modification.md',
  'README_EN.md',
  'AGENTS_EN.md',
  'docs\en\00-CONSTITUTION_AND_ROUTING.md',
  'docs\en\01-TECH_DECISION_AND_FRAMING.md',
  'docs\en\02-ARCHITECTURE_PLAYBOOK.md',
  'docs\en\03-QUALITY_AND_DELIVERY.md',
  'docs\en\04-ONBOARDING_AND_OPS.md',
  'docs\en\GETTING_STARTED.md',
  'docs\en\adr\ADR-0001-GOVERNANCE-HOST-SEPARATION.md',
  'docs\en\adr\ADR-0002-TIERED-EVIDENCE-DRIVEN-CTO.md',
  'docs\en\adr\ADR-0003-V3-DISTILLATION-AND-PROBE-CLI.md',
  'templates\en\AGENTS_TEMPLATE.md',
  'templates\en\PROJECT_STATE_TEMPLATE.md',
  'templates\en\PROJECT_MEMORY_TEMPLATE.md',
  'templates\en\ADR_TEMPLATE.md',
  'templates\en\KNOWLEDGE_CARD_TEMPLATE.md',
  'knowledge_base\en\README.md',
  'knowledge_base\en\KN-ARCH-001-shared-server-and-db-isolation.md',
  'knowledge_base\en\KN-ARCH-002-notification-and-workflow-blast-radius.md',
  'knowledge_base\en\KN-ARCH-003-electron-renderer-node-boundary.md',
  'knowledge_base\en\KN-DATA-001-deterministic-pagination-and-silent-refresh.md',
  'knowledge_base\en\KN-DATA-002-prod-only-schema-and-rollback-tx-testing.md',
  'knowledge_base\en\KN-QUAL-001-falsifiable-control-group-and-deploy-readback.md',
  'knowledge_base\en\KN-SEC-001-zero-secret-and-pii-minimization.md',
  'knowledge_base\en\KN-ENV-001-windows-unicode-dual-shell-and-line-endings.md',
  'knowledge_base\en\KN-AI-001-advisory-ai-boundary-and-monolith-modification.md'
)

foreach ($rel in $requiredFiles) {
  Assert-True (Test-Path -LiteralPath (Join-Path $root $rel) -PathType Leaf) "Missing required v3.2 file: $rel"
}

$parityPairs = @(
  @('docs', 'docs\en'),
  @('docs\adr', 'docs\en\adr'),
  @('templates', 'templates\en'),
  @('knowledge_base', 'knowledge_base\en')
)
foreach ($pair in $parityPairs) {
  $zhNames = @(Get-ChildItem -LiteralPath (Join-Path $root $pair[0]) -Filter '*.md' -File | Select-Object -ExpandProperty Name | Sort-Object)
  $enNames = @(Get-ChildItem -LiteralPath (Join-Path $root $pair[1]) -Filter '*.md' -File | Select-Object -ExpandProperty Name | Sort-Object)
  $diff = @(Compare-Object -ReferenceObject $zhNames -DifferenceObject $enNames)
  Assert-True ($diff.Count -eq 0) ("Bilingual directory parity mismatch between $($pair[0]) and $($pair[1]): " + (($diff | ForEach-Object { "$($_.SideIndicator) $($_.InputObject)" }) -join ', '))
}

$initText = Get-Content -LiteralPath (Join-Path $root 'lib\init.mjs') -Raw -Encoding UTF8
foreach ($tpl in @('AGENTS_TEMPLATE.md','PROJECT_STATE_TEMPLATE.md','PROJECT_MEMORY_TEMPLATE.md')) {
  $enTplPath = Join-Path $root ("templates\en\$tpl")
  $enTplText = Get-Content -LiteralPath $enTplPath -Raw -Encoding UTF8
  $placeholders = [regex]::Matches($enTplText, '\{\{([A-Z0-9_]+)\}\}') | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique
  foreach ($ph in $placeholders) {
    Assert-True ($initText -match "\b$ph\s*:") "English template $tpl uses unmapped placeholder: $ph"
  }
}

$brainFiles = @(Get-ChildItem -LiteralPath (Join-Path $root 'memory\user_brain') -Filter '*.md' -File)
Assert-True ($brainFiles.Count -eq 5) 'Expected 5 user_brain markdown files.'
$allMemoryFiles = @(Get-ChildItem -LiteralPath (Join-Path $root 'memory') -Recurse -Filter '*.md' -File)
foreach ($mf in $allMemoryFiles) {
  $text = Get-Content -LiteralPath $mf.FullName -Raw -Encoding UTF8
  Assert-True (-not $text.Contains('TODO')) "Memory file must not contain TODO: $($mf.FullName)"
}

$forbiddenMarkers = @(
  ('wuxistar' + '.com'),
  ('101.' + '35.'),
  ('D:' + [char]92 + 'AI Project'),
  ('C:' + [char]92 + 'Users' + [char]92)
)

$mdFiles = @(Get-ChildItem -LiteralPath $root -Recurse -Filter '*.md' -File | Where-Object {
  $_.FullName -notmatch '\\\.git\\' -and $_.FullName -notmatch '\\\.worktrees\\'
})

$linkRegex = [regex]'\[[^\]]+\]\(([^)#\s]+)(?:#[^)]*)?\)'
foreach ($md in $mdFiles) {
  $content = Get-Content -LiteralPath $md.FullName -Raw -Encoding UTF8
  foreach ($marker in $forbiddenMarkers) {
    Assert-True (-not $content.Contains($marker)) "Forbidden private/local marker ($marker) found in $($md.FullName)"
  }
  foreach ($m in $linkRegex.Matches($content)) {
    $target = $m.Groups[1].Value
    if ($target -match '^(https?|mailto|customization):') { continue }
    $resolved = [System.IO.Path]::GetFullPath((Join-Path $md.DirectoryName $target))
    Assert-True (Test-Path -LiteralPath $resolved) "Broken relative link '$target' in $($md.FullName)"
  }
}

$pkgVersion = ((Get-Content -LiteralPath (Join-Path $root 'package.json') -Raw -Encoding UTF8) | ConvertFrom-Json).version
$codexManifest = (Get-Content -LiteralPath (Join-Path $root '.codex-plugin\plugin.json') -Raw -Encoding UTF8) | ConvertFrom-Json
Assert-True ($codexManifest.version -eq $pkgVersion) "Codex plugin manifest version ($($codexManifest.version)) must match package.json ($pkgVersion)."
foreach ($verDoc in @('README.md', 'README_EN.md', 'SKILL.md', 'docs\GETTING_STARTED.md', 'docs\en\GETTING_STARTED.md')) {
  $verText = Get-Content -LiteralPath (Join-Path $root $verDoc) -Raw -Encoding UTF8
  Assert-True ($verText.Contains("v$pkgVersion")) "Version drift: $verDoc must reference v$pkgVersion (matching package.json)."
}

Write-Output 'PASS: v3.0 playbooks, templates, user_brain, knowledge cards, and links are valid.'
