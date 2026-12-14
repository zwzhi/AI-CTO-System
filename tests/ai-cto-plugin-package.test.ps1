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

function Assert-NotContains {
  param([Parameter(Mandatory = $true)][string]$Text, [Parameter(Mandatory = $true)][string]$Forbidden, [Parameter(Mandatory = $true)][string]$Message)
  if ($Text.Contains($Forbidden)) { throw "$Message Found: $Forbidden" }
}

$root = Split-Path -Parent $PSScriptRoot
$manifestPath = Join-Path $root '.codex-plugin\plugin.json'
$builderPath = Join-Path $root 'scripts\build-ai-cto-plugin.ps1'

Assert-True (Test-Path -LiteralPath $manifestPath -PathType Leaf) 'Plugin manifest must exist.'
Assert-True (Test-Path -LiteralPath $builderPath -PathType Leaf) 'Plugin builder must exist.'

$manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
Assert-True ($manifest.name -eq 'ai-cto-system') 'Plugin name must be canonical.'
Assert-True ([string]$manifest.version -match '^\d+\.\d+\.\d+$') 'Plugin version must be strict SemVer.'
Assert-True (-not ($manifest.PSObject.Properties.Name -contains 'hooks')) 'Plugin must not declare hooks.'
Assert-True (-not ($manifest.PSObject.Properties.Name -contains 'apps')) 'Plugin must not declare apps.'
Assert-True (-not ($manifest.PSObject.Properties.Name -contains 'mcpServers')) 'Plugin must not declare MCP servers.'
Assert-True (-not [string]::IsNullOrWhiteSpace([string]$manifest.author.name)) 'Plugin author.name is required.'
Assert-True (-not [string]::IsNullOrWhiteSpace([string]$manifest.interface.displayName)) 'Plugin interface.displayName is required.'
Assert-True (-not [string]::IsNullOrWhiteSpace([string]$manifest.interface.shortDescription)) 'Plugin interface.shortDescription is required.'
Assert-True (-not [string]::IsNullOrWhiteSpace([string]$manifest.interface.longDescription)) 'Plugin interface.longDescription is required.'
Assert-True (-not [string]::IsNullOrWhiteSpace([string]$manifest.interface.category)) 'Plugin interface.category is required.'
Assert-True (-not [string]::IsNullOrWhiteSpace([string]$manifest.interface.developerName)) 'Plugin interface.developerName is required.'
Assert-True ($null -ne $manifest.interface.defaultPrompt -and @($manifest.interface.defaultPrompt).Count -ge 1) 'Plugin interface.defaultPrompt is required.'

$tempRoot = Join-Path $env:TEMP ('ai-cto-plugin-package-test-' + [guid]::NewGuid().ToString('N'))
$zipPath = Join-Path $tempRoot 'ai-cto-system.zip'
$extractRoot = Join-Path $tempRoot 'extract'
New-Item -ItemType Directory -Path $tempRoot | Out-Null
try {
  & powershell -NoProfile -ExecutionPolicy Bypass -File $builderPath -OutputPath $zipPath -Force
  Assert-True ($LASTEXITCODE -eq 0) 'Plugin builder must succeed.'
  Assert-True (Test-Path -LiteralPath $zipPath -PathType Leaf) 'Plugin archive must be created.'
  Expand-Archive -LiteralPath $zipPath -DestinationPath $extractRoot -Force
  $packageRoot = Get-ChildItem -LiteralPath $extractRoot -Directory | Select-Object -First 1
  Assert-True ($null -ne $packageRoot) 'Plugin archive must have one top-level directory.'

  $required = @(
    'LICENSE',
    '.codex-plugin\plugin.json',
    'skills\ai-cto-system\SKILL.md',
    'skills\ai-cto-system\agents\openai.yaml',
    'docs\strategy\AI_CTO_SYSTEM_MASTER_PLAN.md',
    'docs\architecture\AI_CTO_V2_DOCUMENT_INDEX.md',
    'docs\GETTING_STARTED.md',
    'templates\PROJECT_USAGE_FEEDBACK_TEMPLATE.md',
    'evaluations\project_usage\README.md'
  )
  foreach ($path in $required) {
    Assert-True (Test-Path -LiteralPath (Join-Path $packageRoot.FullName $path) -PathType Leaf) "Package is missing required file: $path"
  }

  $forbiddenNames = @('memory','projects','runtime','self-evolution','optimization-execution','tests','hooks','custom-agents','.git','.worktrees','.superpowers')
  $forbiddenDirectories = @(Get-ChildItem -LiteralPath $packageRoot.FullName -Recurse -Directory -Force | Where-Object { $forbiddenNames -contains $_.Name })
  Assert-True ($forbiddenDirectories.Count -eq 0) ('Package contains forbidden directories: ' + (($forbiddenDirectories | Select-Object -ExpandProperty FullName) -join ', '))
  Assert-True (-not (Test-Path -LiteralPath (Join-Path $packageRoot.FullName 'docs\DEVELOPMENT_PROGRESS.md'))) 'Package must not contain private progress history.'
  Assert-True (-not (Test-Path -LiteralPath (Join-Path $packageRoot.FullName 'docs\portfolio\AI_MATRIX_EXTERNAL_PROJECT_RECORD.md'))) 'Package must not contain private external project records.'
  Assert-True (-not (Test-Path -LiteralPath (Join-Path $packageRoot.FullName 'docs\evolution\SELF_EVOLUTION_REAL_PROJECT_FEEDBACK_EVIDENCE.md'))) 'Package must not contain real-project feedback evidence.'
  $files = @(Get-ChildItem -LiteralPath $packageRoot.FullName -Recurse -File -Force)
  foreach ($file in $files) {
    $text = Get-Content -LiteralPath $file.FullName -Raw -ErrorAction SilentlyContinue
    if ($null -ne $text) {
      Assert-NotContains $text ('D:' + [char]92 + 'AI Project' + [char]92 + 'AI-CTO-System') "Package contains developer-specific path: $($file.FullName)"
      Assert-NotContains $text ('D:' + [char]47 + 'AI Project' + [char]47 + 'AI-CTO-System') "Package contains developer-specific path: $($file.FullName)"
      Assert-NotContains $text ('C:' + [char]92 + 'Users' + [char]92) "Package contains developer-specific user path: $($file.FullName)"
      Assert-NotContains $text ('C:' + [char]47 + 'Users' + [char]47) "Package contains developer-specific user path: $($file.FullName)"
    }
  }
  Write-Output 'PASS: thin Plugin package boundary is valid.'
}
finally {
  $separator = [char]92
  $resolvedTempRoot = [System.IO.Path]::GetFullPath($tempRoot).TrimEnd($separator)
  $resolvedTemp = [System.IO.Path]::GetFullPath($env:TEMP).TrimEnd($separator) + $separator
  if ($resolvedTempRoot.StartsWith($resolvedTemp, [System.StringComparison]::OrdinalIgnoreCase) -and (Test-Path -LiteralPath $tempRoot)) {
    Remove-Item -LiteralPath $tempRoot -Recurse -Force
  }
}
