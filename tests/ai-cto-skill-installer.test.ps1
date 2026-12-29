[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-NormalizedPath {
  param([Parameter(Mandatory = $true)][string]$Path)
  return [System.IO.Path]::GetFullPath($Path).TrimEnd('\')
}

function Test-PathInside {
  param(
    [Parameter(Mandatory = $true)][string]$Child,
    [Parameter(Mandatory = $true)][string]$Parent
  )

  $normalizedChild = Get-NormalizedPath $Child
  $normalizedParent = (Get-NormalizedPath $Parent) + '\'
  return $normalizedChild.StartsWith(
    $normalizedParent,
    [System.StringComparison]::OrdinalIgnoreCase
  )
}

function Assert-True {
  param(
    [Parameter(Mandatory = $true)][bool]$Condition,
    [Parameter(Mandatory = $true)][string]$Message
  )

  if (-not $Condition) {
    throw $Message
  }
}

function Assert-Equal {
  param(
    [Parameter(Mandatory = $true)]$Actual,
    [Parameter(Mandatory = $true)]$Expected,
    [Parameter(Mandatory = $true)][string]$Message
  )

  if ($Actual -ne $Expected) {
    throw "$Message Expected: $Expected Actual: $Actual"
  }
}

function Assert-JunctionTarget {
  param(
    [Parameter(Mandatory = $true)][string]$Path,
    [Parameter(Mandatory = $true)][string]$ExpectedTarget
  )

  $item = Get-Item -LiteralPath $Path -Force
  Assert-Equal $item.LinkType 'Junction' 'Destination must be a Junction.'
  $rawTarget = if ($item.Target -is [System.Array]) { $item.Target[0] } else { $item.Target }
  Assert-True (-not [string]::IsNullOrWhiteSpace([string]$rawTarget)) 'Junction target must be present.'
  Assert-Equal (Get-NormalizedPath ([string]$rawTarget)) (Get-NormalizedPath $ExpectedTarget) 'Junction target must match canonical source.'
}

function Invoke-Installer {
  param([Parameter(Mandatory = $true)][string[]]$Arguments)

  $previousPreference = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    $output = & powershell -NoProfile -ExecutionPolicy Bypass -File $installer @Arguments 2>&1
    $exitCode = $LASTEXITCODE
  }
  finally {
    $ErrorActionPreference = $previousPreference
  }
  return [pscustomobject]@{
    ExitCode = $exitCode
    Output = ($output -join [Environment]::NewLine)
  }
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$installer = Join-Path $repoRoot 'scripts\install-ai-cto-skill.ps1'
$expectedSource = Join-Path $repoRoot 'skills\ai-cto-system'
$tempRoot = Get-NormalizedPath $env:TEMP
$testRoot = Join-Path $tempRoot ("ai-cto-skill-gateway-tests-{0}" -f [guid]::NewGuid().ToString('N'))
$testSkillRoot = Join-Path $testRoot 'skills'
$destination = Join-Path $testSkillRoot 'ai-cto-system'

Assert-True (Test-Path -LiteralPath $installer) 'Installer script must exist.'
Assert-True (Test-PathInside $testRoot $tempRoot) 'Test root must remain inside the system temp directory.'

New-Item -ItemType Directory -Path $testSkillRoot -Force | Out-Null

try {
  $firstInstall = Invoke-Installer @('-SkillRoot', $testSkillRoot)
  Assert-Equal $firstInstall.ExitCode 0 "First installation must succeed. Output: $($firstInstall.Output)"
  Assert-JunctionTarget $destination $expectedSource

  $secondInstall = Invoke-Installer @('-SkillRoot', $testSkillRoot)
  Assert-Equal $secondInstall.ExitCode 0 "Second installation must succeed. Output: $($secondInstall.Output)"
  Assert-True $secondInstall.Output.Contains('ALREADY_INSTALLED') 'Second installation must report idempotent success.'
  Assert-JunctionTarget $destination $expectedSource

  $rollback = Invoke-Installer @('-SkillRoot', $testSkillRoot, '-Remove')
  Assert-Equal $rollback.ExitCode 0 "Verified rollback must succeed. Output: $($rollback.Output)"
  Assert-True (-not (Test-Path -LiteralPath $destination)) 'Rollback must remove the Junction only.'
  Assert-True (Test-Path -LiteralPath $expectedSource) 'Rollback must preserve the canonical source.'

  New-Item -ItemType Directory -Path $destination | Out-Null
  $sentinel = Join-Path $destination 'preserve-me.txt'
  Set-Content -LiteralPath $sentinel -Value 'preserve' -Encoding ASCII

  $conflictInstall = Invoke-Installer @('-SkillRoot', $testSkillRoot)
  Assert-True ($conflictInstall.ExitCode -ne 0) 'Conflict installation must fail.'
  Assert-True (Test-Path -LiteralPath $sentinel) 'Conflict contents must remain untouched.'

  $conflictRollback = Invoke-Installer @('-SkillRoot', $testSkillRoot, '-Remove')
  Assert-True ($conflictRollback.ExitCode -ne 0) 'Unverified rollback must fail.'
  Assert-True (Test-Path -LiteralPath $sentinel) 'Unverified target must remain untouched.'

  $testPluginRoot = Join-Path $testRoot 'agy-plugin'
  $agySkillDest = Join-Path $testPluginRoot 'skills\ai-cto-system'
  $agyManifestPath = Join-Path $testPluginRoot 'plugin.json'

  $agyInstall = Invoke-Installer @('-TargetHost', 'antigravity', '-PluginRoot', $testPluginRoot)
  Assert-Equal $agyInstall.ExitCode 0 "AGY plugin installation must succeed. Output: $($agyInstall.Output)"
  Assert-True $agyInstall.Output.Contains('INSTALLED') 'AGY first installation must report INSTALLED.'
  Assert-True (Test-Path -LiteralPath $agyManifestPath -PathType Leaf) 'AGY plugin.json must be created.'
  $agyManifest = Get-Content -LiteralPath $agyManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
  Assert-Equal $agyManifest.name 'ai-cto-system' 'AGY plugin name must be ai-cto-system.'
  $expectedVersion = ((Get-Content -LiteralPath (Join-Path $repoRoot 'package.json') -Raw -Encoding UTF8) | ConvertFrom-Json).version
  Assert-Equal $agyManifest.version $expectedVersion "AGY plugin version must match package.json ($expectedVersion)."
  Assert-Equal @($agyManifest.suggestedPrompts).Count 3 'AGY plugin must declare 3 suggestedPrompts.'
  $agyItem = Get-Item -LiteralPath $agySkillDest -Force
  Assert-True ($null -eq $agyItem.LinkType) 'AGY skill directory must be a real directory for LS plugin discovery.'
  $agyDestSkill = Join-Path $agySkillDest 'SKILL.md'
  Assert-True (Test-Path -LiteralPath $agyDestSkill -PathType Leaf) 'AGY SKILL.md must be synced.'
  $expectedSkillHash = (Get-FileHash -LiteralPath (Join-Path $expectedSource 'SKILL.md') -Algorithm SHA256).Hash
  $actualSkillHash = (Get-FileHash -LiteralPath $agyDestSkill -Algorithm SHA256).Hash
  Assert-Equal $actualSkillHash $expectedSkillHash 'AGY synced SKILL.md hash must match canonical source.'
  $agySourceMarkerPath = Join-Path $testPluginRoot '.antigravity-source.json'
  Assert-True (Test-Path -LiteralPath $agySourceMarkerPath -PathType Leaf) 'AGY provenance marker must be created.'
  $agySourceMarker = Get-Content -LiteralPath $agySourceMarkerPath -Raw -Encoding UTF8 | ConvertFrom-Json
  Assert-Equal $agySourceMarker.canonicalSkillSource (Get-NormalizedPath $expectedSource) 'AGY provenance marker must bind canonicalSkillSource.'

  $agySecond = Invoke-Installer @('-TargetHost', 'antigravity', '-PluginRoot', $testPluginRoot)
  Assert-Equal $agySecond.ExitCode 0 "AGY second installation must succeed. Output: $($agySecond.Output)"
  Assert-True $agySecond.Output.Contains('ALREADY_INSTALLED') 'AGY second installation must report ALREADY_INSTALLED.'

  $agyRollback = Invoke-Installer @('-TargetHost', 'antigravity', '-PluginRoot', $testPluginRoot, '-Remove')
  Assert-Equal $agyRollback.ExitCode 0 "AGY rollback must succeed. Output: $($agyRollback.Output)"
  Assert-True $agyRollback.Output.Contains('REMOVED') 'AGY rollback must report REMOVED.'
  Assert-True (-not (Test-Path -LiteralPath $agySkillDest)) 'AGY rollback must remove the Junction.'
  Assert-True (-not (Test-Path -LiteralPath $testPluginRoot)) 'AGY rollback must clean empty plugin root.'
  Assert-True (Test-Path -LiteralPath $expectedSource) 'AGY rollback must preserve canonical source.'

  New-Item -ItemType Directory -Path $agySkillDest -Force | Out-Null
  $agySentinel = Join-Path $agySkillDest 'preserve-agy.txt'
  Set-Content -LiteralPath $agySentinel -Value 'preserve' -Encoding ASCII

  $agyConflictInstall = Invoke-Installer @('-TargetHost', 'antigravity', '-PluginRoot', $testPluginRoot)
  Assert-True ($agyConflictInstall.ExitCode -ne 0) 'AGY conflict installation must fail.'
  Assert-True (Test-Path -LiteralPath $agySentinel) 'AGY conflict contents must remain untouched.'
  Assert-True (-not (Test-Path -LiteralPath $agyManifestPath)) 'AGY conflict must fail before writing plugin.json.'

  $agyConflictRollback = Invoke-Installer @('-TargetHost', 'antigravity', '-PluginRoot', $testPluginRoot, '-Remove')
  Assert-True ($agyConflictRollback.ExitCode -ne 0) 'AGY unverified rollback must fail.'
  Assert-True (Test-Path -LiteralPath $agySentinel) 'AGY unverified target must remain untouched.'

  foreach ($h in @('claude', 'cursor')) {
    $hRoot = Join-Path $testRoot "$h-skills"
    New-Item -ItemType Directory -Path $hRoot -Force | Out-Null
    $hInstall = Invoke-Installer @('-TargetHost', $h, '-SkillRoot', $hRoot)
    Assert-Equal $hInstall.ExitCode 0 "$h installation must succeed."
    Assert-JunctionTarget (Join-Path $hRoot 'ai-cto-system') $expectedSource
    $hRemove = Invoke-Installer @('-TargetHost', $h, '-SkillRoot', $hRoot, '-Remove')
    Assert-Equal $hRemove.ExitCode 0 "$h rollback must succeed."
  }

  foreach ($h in @('workbuddy', 'doubao')) {
    $hRoot = Join-Path $testRoot "$h-skills"
    New-Item -ItemType Directory -Path $hRoot -Force | Out-Null
    $hDest = Join-Path $hRoot 'ai-cto-system'
    $hMarkerPath = Join-Path $hDest '.ai-cto-source.json'

    $hInstall = Invoke-Installer @('-TargetHost', $h, '-SkillRoot', $hRoot)
    Assert-Equal $hInstall.ExitCode 0 "$h installation must succeed. Output: $($hInstall.Output)"
    Assert-True $hInstall.Output.Contains('INSTALLED') "$h first install must report INSTALLED."
    $hItem = Get-Item -LiteralPath $hDest -Force
    Assert-True ($null -eq $hItem.LinkType) "$h skill directory must be a real directory for desktop UI discovery."
    $hDestSkill = Join-Path $hDest 'SKILL.md'
    Assert-True (Test-Path -LiteralPath $hDestSkill -PathType Leaf) "$h SKILL.md must be synced."
    $hActualHash = (Get-FileHash -LiteralPath $hDestSkill -Algorithm SHA256).Hash
    Assert-Equal $hActualHash $expectedSkillHash "$h synced SKILL.md hash must match canonical source."
    Assert-True (Test-Path -LiteralPath $hMarkerPath -PathType Leaf) "$h provenance marker must be created."
    $hMarker = Get-Content -LiteralPath $hMarkerPath -Raw -Encoding UTF8 | ConvertFrom-Json
    Assert-Equal $hMarker.canonicalSkillSource (Get-NormalizedPath $expectedSource) "$h provenance marker must bind canonicalSkillSource."
    Assert-Equal $hMarker.version $expectedVersion "$h provenance marker version must match package.json."
    Assert-Equal $hMarker.targetHost $h "$h provenance marker targetHost must match $h."

    $hSecond = Invoke-Installer @('-TargetHost', $h, '-SkillRoot', $hRoot)
    Assert-Equal $hSecond.ExitCode 0 "$h second installation must succeed."
    Assert-True $hSecond.Output.Contains('ALREADY_INSTALLED') "$h second installation must report ALREADY_INSTALLED."

    $hRemove = Invoke-Installer @('-TargetHost', $h, '-SkillRoot', $hRoot, '-Remove')
    Assert-Equal $hRemove.ExitCode 0 "$h rollback must succeed."
    Assert-True $hRemove.Output.Contains('REMOVED') "$h rollback must report REMOVED."
    Assert-True (-not (Test-Path -LiteralPath $hDest)) "$h rollback must remove synced skill directory."
    Assert-True (Test-Path -LiteralPath $expectedSource) "$h rollback must preserve canonical source."

    New-Item -ItemType Directory -Path $hDest -Force | Out-Null
    $hSentinel = Join-Path $hDest 'preserve-desktop.txt'
    Set-Content -LiteralPath $hSentinel -Value 'preserve' -Encoding ASCII
    $hConflictInstall = Invoke-Installer @('-TargetHost', $h, '-SkillRoot', $hRoot)
    Assert-True ($hConflictInstall.ExitCode -ne 0) "$h conflict installation must fail."
    Assert-True (Test-Path -LiteralPath $hSentinel) "$h conflict contents must remain untouched."
    $hConflictRemove = Invoke-Installer @('-TargetHost', $h, '-SkillRoot', $hRoot, '-Remove')
    Assert-True ($hConflictRemove.ExitCode -ne 0) "$h unverified rollback must fail."
    Assert-True (Test-Path -LiteralPath $hSentinel) "$h unverified target must remain untouched."
  }

  Write-Output 'PASS: AI CTO Skill installer is idempotent and conflict-safe.'
}
finally {
  if (Test-Path -LiteralPath $testRoot) {
    Assert-True (Test-PathInside $testRoot $tempRoot) 'Cleanup target escaped the system temp directory.'
    Remove-Item -LiteralPath $testRoot -Recurse -Force
  }
}
