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
  'knowledge_base\KN-QUAL-002-tarball-mtime-and-heuristic-cache.md',
  'knowledge_base\KN-SEC-001-zero-secret-and-pii-minimization.md',
  'knowledge_base\KN-ENV-001-windows-unicode-dual-shell-and-line-endings.md',
  'knowledge_base\KN-AI-001-advisory-ai-boundary-and-monolith-modification.md',
  'knowledge_base\KN-AI-002-reasoning-effort-and-multimodal-dimension-guardrails.md',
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
  'knowledge_base\en\KN-QUAL-002-tarball-mtime-and-heuristic-cache.md',
  'knowledge_base\en\KN-SEC-001-zero-secret-and-pii-minimization.md',
  'knowledge_base\en\KN-ENV-001-windows-unicode-dual-shell-and-line-endings.md',
  'knowledge_base\en\KN-AI-001-advisory-ai-boundary-and-monolith-modification.md',
  'knowledge_base\en\KN-AI-002-reasoning-effort-and-multimodal-dimension-guardrails.md'
)

foreach ($rel in $requiredFiles) {
  Assert-True (Test-Path -LiteralPath (Join-Path $root $rel) -PathType Leaf) "Missing required file: $rel"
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
foreach ($tplDir in @('templates', 'templates\en')) {
  foreach ($tpl in @('AGENTS_TEMPLATE.md','PROJECT_STATE_TEMPLATE.md','PROJECT_MEMORY_TEMPLATE.md')) {
    $tplPath = Join-Path $root ("$tplDir\$tpl")
    $tplText = Get-Content -LiteralPath $tplPath -Raw -Encoding UTF8
    $placeholders = [regex]::Matches($tplText, '\{\{([A-Z0-9_]+)\}\}') | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique
    foreach ($ph in $placeholders) {
      Assert-True ($initText -match "\b$ph\s*:") "Template $tplDir\$tpl uses unmapped placeholder: $ph"
    }
  }
}
foreach ($agentsTpl in @('templates\AGENTS_TEMPLATE.md', 'templates\en\AGENTS_TEMPLATE.md')) {
  $agentsTplText = Get-Content -LiteralPath (Join-Path $root $agentsTpl) -Raw -Encoding UTF8
  foreach ($nsPh in @('{{ONE_LINE_PURPOSE}}', '{{PERSISTENT_NON_GOALS}}', '{{TRADEOFF_PRIORITY}}')) {
    Assert-True ($agentsTplText.Contains($nsPh)) "North Star placeholder $nsPh missing from $agentsTpl"
  }
}

$knCards = @(Get-ChildItem -LiteralPath (Join-Path $root 'knowledge_base') -Filter 'KN-*.md' -File | Sort-Object Name)
Assert-True ($knCards.Count -le 20) "Knowledge base exceeds 20 logical-card cap: $($knCards.Count)"
$kbZhReadme = Get-Content -LiteralPath (Join-Path $root 'knowledge_base\README.md') -Raw -Encoding UTF8
$kbEnReadme = Get-Content -LiteralPath (Join-Path $root 'knowledge_base\en\README.md') -Raw -Encoding UTF8
foreach ($card in $knCards) {
  $zhCardText = Get-Content -LiteralPath $card.FullName -Raw -Encoding UTF8
  $enCardPath = Join-Path $root ("knowledge_base\en\$($card.Name)")
  Assert-True (Test-Path -LiteralPath $enCardPath -PathType Leaf) "Missing English mirror for card: $($card.Name)"
  $enCardText = Get-Content -LiteralPath $enCardPath -Raw -Encoding UTF8
  $zhStatusMatch = [regex]::Match($zhCardText, '\*\*状态[：:]\*\*\s*`(CANDIDATE|VERIFIED)`')
  $enStatusMatch = [regex]::Match($enCardText, '\*\*Status:\*\*\s*`(CANDIDATE|VERIFIED)`')
  Assert-True ($zhStatusMatch.Success -and $enStatusMatch.Success) "Card $($card.Name) missing valid CANDIDATE/VERIFIED status."
  $zhStatus = $zhStatusMatch.Groups[1].Value
  $enStatus = $enStatusMatch.Groups[1].Value
  Assert-True ($zhStatus -eq $enStatus) "Card status mismatch between zh ($zhStatus) and en ($enStatus) for $($card.Name)."
  Assert-True ($kbZhReadme -match ("`$([regex]::Escape($card.Name))") -or $kbZhReadme.Contains($card.Name)) "Card $($card.Name) missing from knowledge_base/README.md"
  Assert-True ($kbEnReadme.Contains($card.Name)) "Card $($card.Name) missing from knowledge_base/en/README.md"
  $cardIdMatch = [regex]::Match($card.Name, '^(KN-[A-Z]+-\d+)')
  Assert-True ($cardIdMatch.Success) "Unexpected card filename: $($card.Name)"
  $cardId = $cardIdMatch.Groups[1].Value
  Assert-True ($kbZhReadme -match "\| ``$cardId`` \|[^|]+\| ``$zhStatus`` \|") "knowledge_base/README.md status mismatch for $cardId (expected $zhStatus)"
  Assert-True ($kbEnReadme -match "\| ``$cardId`` \|[^|]+\| ``$enStatus`` \|") "knowledge_base/en/README.md status mismatch for $cardId (expected $enStatus)"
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
  ('D:' + [char]47 + 'AI Project'),
  ('C:' + [char]92 + 'Users' + [char]92),
  ('C:' + [char]47 + 'Users' + [char]47)
)

$scanFiles = @(Get-ChildItem -LiteralPath $root -Recurse -File | Where-Object {
  $_.FullName -notmatch '\\\.git\\' -and $_.FullName -notmatch '\\\.worktrees\\' -and $_.FullName -notmatch '\\\.ai-cto\\' -and $_.Extension -in @('.md', '.json', '.yaml', '.yml')
})

$linkRegex = [regex]'\[[^\]]+\]\(([^)#\s]+)(?:#[^)]*)?\)'
foreach ($sf in $scanFiles) {
  $content = Get-Content -LiteralPath $sf.FullName -Raw -Encoding UTF8
  foreach ($marker in $forbiddenMarkers) {
    Assert-True (-not $content.Contains($marker)) "Forbidden private/local marker ($marker) found in $($sf.FullName)"
  }
  if ($sf.Extension -eq '.md') {
    foreach ($m in $linkRegex.Matches($content)) {
      $target = $m.Groups[1].Value
      if ($target -match '^(https?|mailto|customization):') { continue }
      $resolved = [System.IO.Path]::GetFullPath((Join-Path $sf.DirectoryName $target))
      Assert-True (Test-Path -LiteralPath $resolved) "Broken relative link '$target' in $($sf.FullName)"
    }
  }
}

$pkgVersion = ((Get-Content -LiteralPath (Join-Path $root 'package.json') -Raw -Encoding UTF8) | ConvertFrom-Json).version
$codexManifest = (Get-Content -LiteralPath (Join-Path $root '.codex-plugin\plugin.json') -Raw -Encoding UTF8) | ConvertFrom-Json
Assert-True ($codexManifest.version -eq $pkgVersion) "Codex plugin manifest version ($($codexManifest.version)) must match package.json ($pkgVersion)."
Assert-True ($codexManifest.interface.longDescription.Contains("$($knCards.Count) production pitfall cards")) "Codex plugin longDescription must mention '$($knCards.Count) production pitfall cards'."
$readmeZhText = Get-Content -LiteralPath (Join-Path $root 'README.md') -Raw -Encoding UTF8
$readmeEnText = Get-Content -LiteralPath (Join-Path $root 'README_EN.md') -Raw -Encoding UTF8
$rootSkillText = Get-Content -LiteralPath (Join-Path $root 'SKILL.md') -Raw -Encoding UTF8
Assert-True ($readmeZhText.Contains("$($knCards.Count) 张脱敏")) "README.md must mention '$($knCards.Count) 张脱敏'."
Assert-True ($readmeEnText.Contains("$($knCards.Count) sanitized production")) "README_EN.md must mention '$($knCards.Count) sanitized production'."
Assert-True ($rootSkillText.Contains("$($knCards.Count) 张脱敏")) "SKILL.md must mention '$($knCards.Count) 张脱敏'."

foreach ($verDoc in @('README.md', 'README_EN.md', 'SKILL.md', 'docs\GETTING_STARTED.md', 'docs\en\GETTING_STARTED.md')) {
  $verText = Get-Content -LiteralPath (Join-Path $root $verDoc) -Raw -Encoding UTF8
  Assert-True ($verText.Contains("v$pkgVersion")) "Version drift: $verDoc must reference v$pkgVersion (matching package.json)."
  $v3Matches = [regex]::Matches($verText, '\bv3\.\d+\.\d+\b') | ForEach-Object { $_.Value } | Select-Object -Unique
  foreach ($vm in $v3Matches) {
    Assert-True ($vm -eq "v$pkgVersion") "Stale semver '$vm' found in $verDoc (expected only v$pkgVersion)."
  }
}
$versionlessHeaderSpecs = @(
  @{ Path = 'AGENTS.md'; Lines = 6 },
  @{ Path = 'AGENTS_EN.md'; Lines = 6 },
  @{ Path = 'SKILL.md'; Lines = 6 },
  @{ Path = 'skills\ai-cto-system\SKILL.md'; Lines = 10 },
  @{ Path = 'docs\00-CONSTITUTION_AND_ROUTING.md'; Lines = 10 },
  @{ Path = 'docs\01-TECH_DECISION_AND_FRAMING.md'; Lines = 10 },
  @{ Path = 'docs\02-ARCHITECTURE_PLAYBOOK.md'; Lines = 10 },
  @{ Path = 'docs\03-QUALITY_AND_DELIVERY.md'; Lines = 10 },
  @{ Path = 'docs\04-ONBOARDING_AND_OPS.md'; Lines = 10 },
  @{ Path = 'docs\en\00-CONSTITUTION_AND_ROUTING.md'; Lines = 10 },
  @{ Path = 'docs\en\01-TECH_DECISION_AND_FRAMING.md'; Lines = 10 },
  @{ Path = 'docs\en\02-ARCHITECTURE_PLAYBOOK.md'; Lines = 10 },
  @{ Path = 'docs\en\03-QUALITY_AND_DELIVERY.md'; Lines = 10 },
  @{ Path = 'docs\en\04-ONBOARDING_AND_OPS.md'; Lines = 10 },
  @{ Path = 'docs\GETTING_STARTED.md'; Lines = 3 },
  @{ Path = 'docs\en\GETTING_STARTED.md'; Lines = 3 }
)
foreach ($spec in $versionlessHeaderSpecs) {
  $headText = ((Get-Content -LiteralPath (Join-Path $root $spec.Path) -Encoding UTF8 | Select-Object -First $spec.Lines) -join "`n")
  Assert-True ($headText -notmatch '\bv3\.\d+\b') "Hardcoded minor version found in top $($spec.Lines) lines of $($spec.Path)"
}

foreach ($hostDoc in @(
  'README.md',
  'README_EN.md',
  'SKILL.md',
  'docs\00-CONSTITUTION_AND_ROUTING.md',
  'docs\en\00-CONSTITUTION_AND_ROUTING.md',
  'docs\adr\ADR-0001-GOVERNANCE-HOST-SEPARATION.md',
  'docs\en\adr\ADR-0001-GOVERNANCE-HOST-SEPARATION.md'
)) {
  $hostDocText = Get-Content -LiteralPath (Join-Path $root $hostDoc) -Raw -Encoding UTF8
  Assert-True ($hostDocText -notmatch '五宿主|5-host|Five-Host|all five host') "Stale 5-host reference found in $hostDoc (expected 7-host)."
}

Write-Output "PASS: v$pkgVersion playbooks, templates, user_brain, $($knCards.Count) knowledge cards, version headers, and links are valid."
