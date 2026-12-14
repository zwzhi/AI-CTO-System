[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Assert-True {
  param([Parameter(Mandatory = $true)][bool]$Condition, [Parameter(Mandatory = $true)][string]$Message)
  if (-not $Condition) { throw $Message }
}

function Assert-Contains {
  param([Parameter(Mandatory = $true)][string]$Text, [Parameter(Mandatory = $true)][string]$Expected, [Parameter(Mandatory = $true)][string]$Message)
  if (-not $Text.Contains($Expected)) { throw "$Message Missing: $Expected" }
}

$root = Split-Path -Parent $PSScriptRoot
$feedback = Get-Content (Join-Path $root 'templates\PROJECT_USAGE_FEEDBACK_TEMPLATE.md') -Raw -Encoding UTF8
$execution = Get-Content (Join-Path $root 'docs\governance\EXECUTION_FEEDBACK_RECORD_STANDARD.md') -Raw -Encoding UTF8
$sync = Get-Content (Join-Path $root 'docs\governance\PROJECT_USAGE_FEEDBACK_SYNC_STANDARD.md') -Raw -Encoding UTF8
$evolution = Get-Content (Join-Path $root 'docs\evolution\SELF_EVOLUTION_ARCHITECTURE.md') -Raw -Encoding UTF8
$skill = Get-Content (Join-Path $root 'skills\ai-cto-system\SKILL.md') -Raw -Encoding UTF8

Assert-Contains $feedback 'Repository Fingerprint' 'Feedback must bind a repository fingerprint.'
Assert-Contains $feedback 'Requested Model Policy' 'Feedback must separate requested model policy.'
Assert-Contains $feedback 'Runtime Model Evidence' 'Feedback must separate runtime model evidence.'
Assert-Contains $feedback 'Diagnostic Model Observation' 'Feedback must separate diagnostic observation.'
Assert-Contains $execution 'Independent Task Count' 'Execution feedback must capture independent task count.'
Assert-Contains $execution 'Proposal Fingerprint' 'Execution feedback must support proposal deduplication.'
Assert-Contains $sync 'Repository Fingerprint' 'Cross-project sync must preserve repository identity.'
Assert-Contains $evolution 'Proposal Fingerprint' 'Self Evolution must define proposal fingerprinting.'
Assert-Contains $skill 'Primary Skill' 'Skill routing must expose the primary-skill budget.'
Assert-Contains $skill 'Supporting Skill' 'Skill routing must expose the supporting-skill budget.'

Write-Output 'PASS: selective absorption contract is present.'
