[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Assert-True {
  param(
    [Parameter(Mandatory = $true)]
    [bool]$Condition,
    [Parameter(Mandatory = $true)]
    [string]$Message
  )

  if (-not $Condition) {
    throw $Message
  }
}

function Assert-Contains {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Text,
    [Parameter(Mandatory = $true)]
    [string]$Expected,
    [Parameter(Mandatory = $true)]
    [string]$Message
  )

  if (-not $Text.Contains($Expected)) {
    throw "$Message Missing: $Expected"
  }
}

function Assert-Match {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Text,
    [Parameter(Mandatory = $true)]
    [string]$Pattern,
    [Parameter(Mandatory = $true)]
    [string]$Message
  )

  if ($Text -notmatch $Pattern) {
    throw "$Message Pattern: $Pattern"
  }
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$skillRoot = Join-Path $repoRoot 'skills\ai-cto-system'
$skillFile = Join-Path $skillRoot 'SKILL.md'
$metadataFile = Join-Path $skillRoot 'agents\openai.yaml'
$quickValidate = Join-Path $env:USERPROFILE '.codex\skills\.system\skill-creator\scripts\quick_validate.py'

Assert-True (Test-Path -LiteralPath $skillFile) 'SKILL.md must exist.'
Assert-True (Test-Path -LiteralPath $metadataFile) 'agents/openai.yaml must exist.'

$skillText = Get-Content -LiteralPath $skillFile -Raw -Encoding UTF8
$metadataText = Get-Content -LiteralPath $metadataFile -Raw -Encoding UTF8
$doNotUse = (-join @([char]0x4E0D, [char]0x8981, [char]0x4F7F, [char]0x7528)) + ' AI CTO System'
$ordinaryMode = -join @([char]0x666E, [char]0x901A, [char]0x6A21, [char]0x5F0F, [char]0x5904, [char]0x7406)
$disableForRequest = (-join @([char]0x672C, [char]0x6B21, [char]0x7981, [char]0x7528)) + ' AI CTO Skill'

Assert-Match $skillText '^---\r?\nname: ai-cto-system\r?\n' 'Skill name must be canonical.'
Assert-Contains $skillText 'AI_CTO_MODE: OFF' 'Explicit OFF must be documented.'
Assert-Contains $skillText 'AI_CTO_MODE: ON' 'Explicit ON must be documented.'
Assert-Contains $skillText $doNotUse 'Chinese opt-out must be documented.'
Assert-Contains $skillText $ordinaryMode 'Ordinary-mode opt-out must be documented.'
Assert-Contains $skillText $disableForRequest 'Request opt-out must be documented.'
Assert-Contains $skillText 'AI_CTO_SYSTEM_ROOT' 'Portable authority-root configuration must be documented.'
Assert-Contains $skillText 'NOT_AVAILABLE' 'Missing authority roots must fail honestly.'
Assert-Contains $skillText 'Never hard-code a developer''s local path' 'Machine-specific authority paths must be prohibited.'
Assert-True (-not $skillText.Contains('D:\AI Project\AI-CTO-System')) 'The Skill must not contain the original developer-specific authority path.'
Assert-Contains $skillText 'docs/00-CONSTITUTION_AND_ROUTING.md' 'Constitution playbook route must be present.'
Assert-Contains $skillText 'docs/01-TECH_DECISION_AND_FRAMING.md' 'Tech decision route must be present.'
Assert-Contains $skillText 'docs/04-ONBOARDING_AND_OPS.md' 'Onboarding playbook route must be present.'
Assert-Contains $skillText 'IDEA_INTAKE_PROTOCOL' 'New-project route must be present.'
Assert-Contains $skillText 'PROJECT_ONBOARDING_PROTOCOL' 'Existing-project route must be present.'
Assert-Contains $metadataText 'allow_implicit_invocation: true' 'Implicit invocation must be enabled.'
Assert-Contains $metadataText 'Automatically classify this request' 'The default prompt must describe implicit classification.'
Assert-True ($skillText.Length -lt 12000) 'Gateway must remain thin.'

Assert-Contains $skillText 'Automatic intervention contract' 'The Skill must expose an automatic-intervention contract.'
Assert-Contains $skillText 'Do not require the user to invoke $ai-cto-system' 'Automatic entry must not require a manual Skill command.'
Assert-Contains $skillText 'PROJECT_STATE.md' 'Continuation must use the target project state.'
Assert-Contains $skillText 'PROJECT_MEMORY.md' 'Continuation must use the target project memory.'
Assert-Contains $skillText 'Current result' 'Governed responses must report the current result.'
Assert-Contains $skillText 'Unique next action' 'Governed responses must report one next action.'
Assert-True (Test-Path -LiteralPath (Join-Path $repoRoot 'docs\00-CONSTITUTION_AND_ROUTING.md')) 'The v3.0 constitution playbook must exist.'

$fmMatch = [regex]::Match($skillText, '^---\r?\n([\s\S]*?)\r?\n---\r?\n')
Assert-True $fmMatch.Success 'SKILL.md must start with valid YAML frontmatter.'
$fmLines = $fmMatch.Groups[1].Value -split '\r?\n'
$allowedProps = @('name', 'description', 'license', 'allowed-tools', 'metadata')
$descVal = ''
foreach ($line in $fmLines) {
  if ($line -match '^([A-Za-z0-9_-]+)\s*:\s*(.*)$') {
    $k = $Matches[1]
    Assert-True ($allowedProps -contains $k) "Unexpected key in SKILL.md frontmatter: $k"
    if ($k -eq 'description') {
      $rawDesc = $Matches[2].Trim()
      if ($rawDesc.Contains(': ')) {
        Assert-True (($rawDesc.StartsWith('"') -and $rawDesc.EndsWith('"')) -or ($rawDesc.StartsWith("'") -and $rawDesc.EndsWith("'"))) 'skills/ai-cto-system/SKILL.md description containing ": " must be quoted for YAML parsers.'
      }
      $descVal = $rawDesc.Trim('"').Trim("'")
    }
  }
}
Assert-True ($descVal.Length -gt 0 -and $descVal.Length -le 1024) 'Frontmatter description must be 1..1024 chars.'
Assert-True (-not ($descVal.Contains('<') -or $descVal.Contains('>') -or $descVal.StartsWith('[TODO:'))) 'Frontmatter description contains invalid angle brackets or TODO.'

$rootSkillFile = Join-Path $repoRoot 'SKILL.md'
Assert-True (Test-Path -LiteralPath $rootSkillFile -PathType Leaf) 'Repository root SKILL.md must exist for self-contained .zip uploads.'
$rootSkillText = Get-Content -LiteralPath $rootSkillFile -Raw -Encoding UTF8
$rootFmMatch = [regex]::Match($rootSkillText, '^---\r?\n([\s\S]*?)\r?\n---\r?\n')
Assert-True $rootFmMatch.Success 'Root SKILL.md must start with valid YAML frontmatter.'
$rootDescRaw = ''
foreach ($line in ($rootFmMatch.Groups[1].Value -split '\r?\n')) {
  if ($line -match '^description\s*:\s*(.*)$') { $rootDescRaw = $Matches[1].Trim() }
}
Assert-True ($rootDescRaw.Length -gt 0) 'Root SKILL.md frontmatter must declare description.'
if ($rootDescRaw.Contains(': ')) {
  Assert-True (($rootDescRaw.StartsWith('"') -and $rootDescRaw.EndsWith('"')) -or ($rootDescRaw.StartsWith("'") -and $rootDescRaw.EndsWith("'"))) 'Root SKILL.md description containing ": " must be quoted for YAML parsers.'
}

if (Test-Path -LiteralPath $quickValidate -PathType Leaf) {
  $env:PYTHONUTF8 = '1'
  & python $quickValidate $skillRoot
  if ($LASTEXITCODE -ne 0) {
    throw "Official Skill validation failed with exit code $LASTEXITCODE."
  }
}
else {
  Write-Output 'INFO: Local Codex quick_validate.py not present (CI runner); built-in frontmatter contract passed.'
}

$expectedHash = (Get-FileHash -LiteralPath $skillFile -Algorithm SHA256).Hash
$wbHome = if (-not [string]::IsNullOrWhiteSpace($env:WORKBUDDY_HOME)) { $env:WORKBUDDY_HOME } else { Join-Path $env:USERPROFILE '.workbuddy' }
$localCopies = @(
  @{ Host = 'antigravity'; Marker = (Join-Path $env:USERPROFILE '.gemini\config\plugins\ai-cto-system\.antigravity-source.json'); Skill = (Join-Path $env:USERPROFILE '.gemini\config\plugins\ai-cto-system\skills\ai-cto-system\SKILL.md') },
  @{ Host = 'workbuddy'; Marker = (Join-Path $wbHome 'skills\ai-cto-system\.ai-cto-source.json'); Skill = (Join-Path $wbHome 'skills\ai-cto-system\SKILL.md') },
  @{ Host = 'doubao'; Marker = (Join-Path $env:USERPROFILE 'Doubao\skills\ai-cto-system\.ai-cto-source.json'); Skill = (Join-Path $env:USERPROFILE 'Doubao\skills\ai-cto-system\SKILL.md') }
)
foreach ($copy in $localCopies) {
  if (Test-Path -LiteralPath $copy.Marker -PathType Leaf) {
    $markerObj = Get-Content -LiteralPath $copy.Marker -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($markerObj.canonicalRepositoryRoot -eq $repoRoot) {
      $actualHash = if (Test-Path -LiteralPath $copy.Skill -PathType Leaf) { (Get-FileHash -LiteralPath $copy.Skill -Algorithm SHA256).Hash } else { '' }
      Assert-True ($actualHash -eq $expectedHash) "Installed $($copy.Host) SKILL.md is out of sync with canonical source. Run: scripts\install-ai-cto-skill.ps1 -TargetHost $($copy.Host)"
    }
  }
}

Write-Output 'PASS: AI CTO Skill package contract is valid.'
