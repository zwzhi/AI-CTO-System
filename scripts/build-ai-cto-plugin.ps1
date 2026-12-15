[CmdletBinding()]
param(
  [string]$OutputPath = '',
  [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-NormalizedPath {
  param([Parameter(Mandatory = $true)][string]$Path)
  return [System.IO.Path]::GetFullPath($Path).TrimEnd([char]92)
}

function Test-PathInside {
  param(
    [Parameter(Mandatory = $true)][string]$Child,
    [Parameter(Mandatory = $true)][string]$Parent
  )

  $childPath = Get-NormalizedPath $Child
  $parentPath = (Get-NormalizedPath $Parent) + [char]92
  return $childPath.StartsWith($parentPath, [System.StringComparison]::OrdinalIgnoreCase)
}

function Copy-WhitelistedPath {
  param(
    [Parameter(Mandatory = $true)][string]$RepositoryRoot,
    [Parameter(Mandatory = $true)][string]$StagingRoot,
    [Parameter(Mandatory = $true)][string]$RelativePath
  )

  $source = Join-Path $RepositoryRoot $RelativePath
  if (-not (Test-Path -LiteralPath $source)) {
    throw "Required Plugin source is missing: $RelativePath"
  }

  $destination = Join-Path $StagingRoot $RelativePath
  $destinationParent = Split-Path -Parent $destination
  if (-not (Test-Path -LiteralPath $destinationParent)) {
    New-Item -ItemType Directory -Path $destinationParent -Force | Out-Null
  }
  Copy-Item -LiteralPath $source -Destination $destination -Recurse -Force
}

function Assert-PackageSafe {
  param([Parameter(Mandatory = $true)][string]$PackageRoot)

  $forbiddenNames = @(
    'memory', 'projects', 'runtime', 'self-evolution', 'optimization-execution',
    'tests', 'scripts', 'hooks', 'custom-agents', '.git', '.worktrees', '.superpowers'
  )
  $forbiddenDirectories = @(Get-ChildItem -LiteralPath $PackageRoot -Recurse -Directory -Force | Where-Object { $forbiddenNames -contains $_.Name })
  if ($forbiddenDirectories.Count -gt 0) {
    throw ('Forbidden Plugin directories found: ' + (($forbiddenDirectories | Select-Object -ExpandProperty FullName) -join ', '))
  }

  $forbiddenMarkers = @(
    ('D:' + [char]92 + 'AI Project'),
    ('D:' + [char]47 + 'AI Project'),
    ('C:' + [char]92 + 'Users' + [char]92),
    ('C:' + [char]47 + 'Users' + [char]47),
    ('wuxistar' + '.com'),
    ('101.' + '35.')
  )

  foreach ($file in Get-ChildItem -LiteralPath $PackageRoot -Recurse -File -Force) {
    $content = Get-Content -LiteralPath $file.FullName -Raw -ErrorAction SilentlyContinue
    if ($null -eq $content) {
      continue
    }
    foreach ($marker in $forbiddenMarkers) {
      if ($content.Contains($marker)) {
        throw "Forbidden private/local marker ($marker) found in Plugin file: $($file.FullName)"
      }
    }
  }
}

$repositoryRoot = Get-NormalizedPath (Split-Path -Parent $PSScriptRoot)
$version = ((Get-Content -LiteralPath (Join-Path $repositoryRoot 'package.json') -Raw -Encoding UTF8) | ConvertFrom-Json).version
$packageName = "ai-cto-system-v$version"
if ([string]::IsNullOrWhiteSpace($OutputPath)) {
  $OutputPath = Join-Path (Join-Path (Split-Path -Parent $repositoryRoot) 'dist') "$packageName.zip"
}
$OutputPath = Get-NormalizedPath $OutputPath
$outputParent = Split-Path -Parent $OutputPath
$tempRoot = [System.IO.Path]::GetTempPath()
$stagingRoot = Join-Path $tempRoot ("ai-cto-plugin-build-" + [guid]::NewGuid().ToString('N'))
$packageRoot = Join-Path $stagingRoot $packageName

if ((Test-Path -LiteralPath $OutputPath) -and -not $Force) {
  throw "Refusing to overwrite existing Plugin archive without -Force: $OutputPath"
}

try {
  New-Item -ItemType Directory -Path $packageRoot -Force | Out-Null

  $files = @('LICENSE', 'README.md', 'README_EN.md', 'SKILL.md', 'package.json', 'evaluations\project_usage\README.md')
  foreach ($file in $files) {
    Copy-WhitelistedPath -RepositoryRoot $repositoryRoot -StagingRoot $packageRoot -RelativePath $file
  }

  $directories = @(
    '.codex-plugin',
    'assets',
    'skills\ai-cto-system',
    'bin',
    'lib',
    'docs',
    'templates',
    'knowledge_base'
  )
  foreach ($directory in $directories) {
    Copy-WhitelistedPath -RepositoryRoot $repositoryRoot -StagingRoot $packageRoot -RelativePath $directory
  }

  Assert-PackageSafe -PackageRoot $packageRoot
  if (-not (Test-Path -LiteralPath $outputParent)) {
    New-Item -ItemType Directory -Path $outputParent -Force | Out-Null
  }
  Compress-Archive -LiteralPath $packageRoot -DestinationPath $OutputPath -CompressionLevel Optimal -Force
  $fileCount = @(Get-ChildItem -LiteralPath $packageRoot -Recurse -File -Force).Count
  $archiveSize = (Get-Item -LiteralPath $OutputPath).Length
  $archiveHash = (Get-FileHash -LiteralPath $OutputPath -Algorithm SHA256).Hash
  Write-Output "ARCHIVE=$OutputPath"
  Write-Output "PACKAGE_ROOT=$packageName"
  Write-Output "FILE_COUNT=$fileCount"
  Write-Output "SIZE_BYTES=$archiveSize"
  Write-Output "SHA256=$archiveHash"
  Write-Output 'PACKAGE_BOUNDARY=PASS'
}
finally {
  if ((Test-Path -LiteralPath $stagingRoot) -and (Test-PathInside -Child $stagingRoot -Parent $tempRoot)) {
    Remove-Item -LiteralPath $stagingRoot -Recurse -Force
  }
}
