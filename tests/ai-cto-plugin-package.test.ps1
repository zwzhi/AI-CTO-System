[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Assert-True {
  param([Parameter(Mandatory = $true)][bool]$Condition, [Parameter(Mandatory = $true)][string]$Message)
  if (-not $Condition) { throw $Message }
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

$pkg = Get-Content -LiteralPath (Join-Path $root 'package.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
Assert-True ($manifest.name -eq 'ai-cto-system') 'Plugin name must be canonical.'
Assert-True ($manifest.version -eq $pkg.version) "Plugin version must match package.json ($($pkg.version))."
Assert-True (-not ($manifest.PSObject.Properties.Name -contains 'hooks')) 'Plugin must not declare hooks.'
Assert-True (-not ($manifest.PSObject.Properties.Name -contains 'apps')) 'Plugin must not declare apps.'
Assert-True (-not ($manifest.PSObject.Properties.Name -contains 'mcpServers')) 'Plugin must not declare MCP servers.'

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
    'README.md',
    'README_EN.md',
    'SKILL.md',
    'package.json',
    '.codex-plugin\plugin.json',
    'assets\logo.svg',
    'assets\logo.png',
    'skills\ai-cto-system\SKILL.md',
    'skills\ai-cto-system\agents\openai.yaml',
    'bin\ai-cto.mjs',
    'lib\inspect.mjs',
    'lib\init.mjs',
    'lib\gate.mjs',
    'lib\distill.mjs',
    'docs\00-CONSTITUTION_AND_ROUTING.md',
    'docs\en\00-CONSTITUTION_AND_ROUTING.md',
    'docs\GETTING_STARTED.md',
    'docs\en\GETTING_STARTED.md',
    'templates\AGENTS_TEMPLATE.md',
    'templates\en\AGENTS_TEMPLATE.md',
    'knowledge_base\README.md',
    'knowledge_base\en\README.md',
    'evaluations\project_usage\README.md'
  )
  foreach ($path in $required) {
    Assert-True (Test-Path -LiteralPath (Join-Path $packageRoot.FullName $path) -PathType Leaf) "Package is missing required file: $path"
  }

  $forbiddenNames = @('memory','projects','runtime','self-evolution','optimization-execution','tests','scripts','hooks','custom-agents','.git','.worktrees','.superpowers')
  $forbiddenDirectories = @(Get-ChildItem -LiteralPath $packageRoot.FullName -Recurse -Directory -Force | Where-Object { $forbiddenNames -contains $_.Name })
  Assert-True ($forbiddenDirectories.Count -eq 0) ('Package contains forbidden directories: ' + (($forbiddenDirectories | Select-Object -ExpandProperty FullName) -join ', '))

  $files = @(Get-ChildItem -LiteralPath $packageRoot.FullName -Recurse -File -Force)
  foreach ($file in $files) {
    $text = Get-Content -LiteralPath $file.FullName -Raw -ErrorAction SilentlyContinue
    if ($null -ne $text) {
      Assert-NotContains $text ('D:' + [char]92 + 'AI Project') "Package contains developer-specific path: $($file.FullName)"
      Assert-NotContains $text ('D:' + [char]47 + 'AI Project') "Package contains developer-specific path: $($file.FullName)"
      Assert-NotContains $text ('C:' + [char]92 + 'Users' + [char]92) "Package contains developer-specific user path: $($file.FullName)"
      Assert-NotContains $text ('C:' + [char]47 + 'Users' + [char]47) "Package contains developer-specific user path: $($file.FullName)"
      Assert-NotContains $text ('wuxistar' + '.com') "Package contains private domain: $($file.FullName)"
      Assert-NotContains $text ('101.' + '35.') "Package contains private IP: $($file.FullName)"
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
