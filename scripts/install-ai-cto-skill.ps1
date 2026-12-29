[CmdletBinding()]
param(
  [ValidateSet('codex', 'zcode', 'claude', 'cursor', 'workbuddy', 'doubao', 'antigravity', 'all')]
  [string]$TargetHost = 'codex',
  [string]$SkillRoot = '',
  [string]$PluginRoot = '',
  [switch]$Remove
)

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

function Get-JunctionTarget {
  param([Parameter(Mandatory = $true)][System.IO.FileSystemInfo]$Item)

  if ($Item.LinkType -ne 'Junction' -or -not $Item.Target) {
    return $null
  }

  $rawTarget = if ($Item.Target -is [System.Array]) { $Item.Target[0] } else { $Item.Target }
  if ([string]::IsNullOrWhiteSpace([string]$rawTarget)) {
    return $null
  }

  $targetPath = [string]$rawTarget
  if (-not [System.IO.Path]::IsPathRooted($targetPath)) {
    $targetPath = Join-Path $Item.DirectoryName $targetPath
  }

  return Get-NormalizedPath $targetPath
}

function Write-Utf8NoBom {
  param(
    [Parameter(Mandatory = $true)][string]$Path,
    [Parameter(Mandatory = $true)][string]$Content
  )

  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

function Remove-DirectoryIfEmpty {
  param([Parameter(Mandatory = $true)][string]$Path)

  if (Test-Path -LiteralPath $Path -PathType Container) {
    $entries = @(Get-ChildItem -LiteralPath $Path -Force)
    if ($entries.Count -eq 0) { Remove-Item -LiteralPath $Path -Force }
  }
}

function Ensure-Directory {
  param([Parameter(Mandatory = $true)][string]$Path)
  if (-not (Test-Path -LiteralPath $Path)) { New-Item -ItemType Directory -Path $Path -Force | Out-Null }
}

function Write-InstallOutput {
  param(
    [Parameter(Mandatory = $true)][string]$Status,
    [Parameter(Mandatory = $true)][string]$SourcePath,
    [Parameter(Mandatory = $true)][string]$DiscoveryPath,
    [string]$PluginRootPath = ''
  )
  Write-Output $Status
  Write-Output "Source: $SourcePath"
  if (-not [string]::IsNullOrWhiteSpace($PluginRootPath)) { Write-Output "PluginRoot: $PluginRootPath" }
  Write-Output "Discovery: $DiscoveryPath"
}

function Test-VerifiedSkillDir {
  param(
    [Parameter(Mandatory = $true)][string]$DestPath,
    [Parameter(Mandatory = $true)][string]$MarkerPath,
    [Parameter(Mandatory = $true)][string]$CanonicalSource,
    [Parameter(Mandatory = $true)][string[]]$AllowedFiles
  )

  if (-not (Test-Path -LiteralPath $DestPath -PathType Container)) { return $false }
  if (-not (Test-Path -LiteralPath $MarkerPath -PathType Leaf)) { return $false }
  try {
    $marker = Get-Content -LiteralPath $MarkerPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($marker.canonicalSkillSource -ne $CanonicalSource) { return $false }
  }
  catch { return $false }
  $actualFiles = @(Get-ChildItem -LiteralPath $DestPath -Recurse -File -Force | ForEach-Object {
    $_.FullName.Substring($DestPath.Length).TrimStart('\')
  })
  foreach ($rel in $actualFiles) {
    if ($AllowedFiles -notcontains $rel) { return $false }
  }
  return $true
}

try {
  $repositoryRoot = Get-NormalizedPath (Split-Path -Parent $PSScriptRoot)
  $source = Get-NormalizedPath (Join-Path $repositoryRoot 'skills\ai-cto-system')

  if (-not (Test-PathInside $source $repositoryRoot)) {
    throw 'Canonical Skill source escaped the repository root.'
  }

  if ($TargetHost -eq 'all') {
    if (-not [string]::IsNullOrWhiteSpace($SkillRoot) -or -not [string]::IsNullOrWhiteSpace($PluginRoot)) {
      throw '-TargetHost all cannot be combined with custom -SkillRoot or -PluginRoot.'
    }
    foreach ($h in @('antigravity', 'codex', 'zcode', 'claude', 'cursor', 'workbuddy', 'doubao')) {
      Write-Output "=== HOST: $h ==="
      if ($Remove) {
        & $PSCommandPath -TargetHost $h -Remove
      }
      else {
        & $PSCommandPath -TargetHost $h
      }
      if ($LASTEXITCODE -ne 0) {
        throw "Installer failed for host '$h' with exit code $LASTEXITCODE."
      }
    }
    exit 0
  }

  $skillFile = Join-Path $source 'SKILL.md'
  $metadataFile = Join-Path $source 'agents\openai.yaml'
  if (-not (Test-Path -LiteralPath $skillFile -PathType Leaf)) {
    throw "Canonical Skill source is missing SKILL.md: $skillFile"
  }
  if (-not (Test-Path -LiteralPath $metadataFile -PathType Leaf)) {
    throw "Canonical Skill source is missing agents/openai.yaml: $metadataFile"
  }

  $useAntigravityPlugin = ($TargetHost -eq 'antigravity') -and [string]::IsNullOrWhiteSpace($SkillRoot)

  if ($useAntigravityPlugin) {
    if ([string]::IsNullOrWhiteSpace($PluginRoot)) {
      $PluginRoot = Join-Path $env:USERPROFILE '.gemini\config\plugins\ai-cto-system'
    }
    $normalizedPluginRoot = Get-NormalizedPath $PluginRoot
    $skillsDir = Get-NormalizedPath (Join-Path $normalizedPluginRoot 'skills')
    $destination = Get-NormalizedPath (Join-Path $skillsDir 'ai-cto-system')
    $sourceMarkerPath = Join-Path $normalizedPluginRoot '.antigravity-source.json'
    $destSkillFile = Join-Path $destination 'SKILL.md'
    $destAgentsDir = Join-Path $destination 'agents'
    $destMetadataFile = Join-Path $destAgentsDir 'openai.yaml'
    $sourceSkillHash = (Get-FileHash -LiteralPath $skillFile -Algorithm SHA256).Hash
    $sourceMetaHash = (Get-FileHash -LiteralPath $metadataFile -Algorithm SHA256).Hash
    $agyAllowed = @('SKILL.md', 'agents\openai.yaml')

    if (-not (Test-PathInside $destination $normalizedPluginRoot)) {
      throw 'Discovery path escaped the configured Antigravity plugin root.'
    }

    $existing = Get-Item -LiteralPath $destination -Force -ErrorAction SilentlyContinue

    if ($Remove) {
      if ($null -eq $existing -and -not (Test-Path -LiteralPath $normalizedPluginRoot)) {
        Write-InstallOutput 'NOT_INSTALLED' $source $destination $normalizedPluginRoot
        exit 0
      }
      if ($null -eq $existing) { throw "Refusing to remove an unverified discovery path: $destination" }

      $existingTarget = Get-JunctionTarget $existing
      if ($null -ne $existingTarget) {
        if ($existingTarget -ne $source) { throw "Refusing to remove an unverified discovery path: $destination" }
        [System.IO.Directory]::Delete($destination, $false)
      }
      else {
        if (-not (Test-VerifiedSkillDir $destination $sourceMarkerPath $source $agyAllowed)) {
          throw "Refusing to remove an unverified discovery path: $destination"
        }
        foreach ($f in @($destMetadataFile, $destSkillFile)) {
          if (Test-Path -LiteralPath $f -PathType Leaf) { Remove-Item -LiteralPath $f -Force }
        }
        Remove-DirectoryIfEmpty -Path $destAgentsDir
        Remove-DirectoryIfEmpty -Path $destination
      }

      if (-not (Test-Path -LiteralPath $skillFile -PathType Leaf)) {
        throw 'Canonical Skill source was unexpectedly affected during rollback.'
      }
      foreach ($generatedName in @('plugin.json', 'README.md', '.antigravity-source.json', 'assets\logo.png', 'assets\logo.svg')) {
        $generatedPath = Join-Path $normalizedPluginRoot $generatedName
        if (Test-Path -LiteralPath $generatedPath -PathType Leaf) { Remove-Item -LiteralPath $generatedPath -Force }
      }
      Remove-DirectoryIfEmpty -Path (Join-Path $normalizedPluginRoot 'assets')
      Remove-DirectoryIfEmpty -Path $skillsDir
      Remove-DirectoryIfEmpty -Path $normalizedPluginRoot

      Write-InstallOutput 'REMOVED' $source $destination $normalizedPluginRoot
      exit 0
    }

    $wasVerifiedRealDir = $false
    if ($null -ne $existing) {
      $existingTarget = Get-JunctionTarget $existing
      if ($null -ne $existingTarget) {
        if ($existingTarget -ne $source) { throw "Refusing to replace a conflicting discovery path: $destination" }
        [System.IO.Directory]::Delete($destination, $false)
      }
      else {
        if (-not (Test-VerifiedSkillDir $destination $sourceMarkerPath $source $agyAllowed)) {
          throw "Refusing to replace a conflicting discovery path: $destination"
        }
        $wasVerifiedRealDir = $true
      }
    }

    $isCurrent = $wasVerifiedRealDir -and (Test-Path -LiteralPath $destSkillFile -PathType Leaf) -and (Test-Path -LiteralPath $destMetadataFile -PathType Leaf) -and ((Get-FileHash -LiteralPath $destSkillFile -Algorithm SHA256).Hash -eq $sourceSkillHash) -and ((Get-FileHash -LiteralPath $destMetadataFile -Algorithm SHA256).Hash -eq $sourceMetaHash)

    foreach ($dir in @($normalizedPluginRoot, $skillsDir, $destination, $destAgentsDir)) { Ensure-Directory $dir }

    $pkgVersion = ((Get-Content -LiteralPath (Join-Path $repositoryRoot 'package.json') -Raw -Encoding UTF8) | ConvertFrom-Json).version
    $manifestObj = [ordered]@{
      name = 'ai-cto-system'
      displayName = 'AI CTO System'
      version = $pkgVersion
      description = 'Principal Architect & Quality Gatekeeper entry for Antigravity, Claude Code, Cursor, Codex, ZCode, WorkBuddy, and Doubao.'
      logo = 'assets/logo.png'
      author = [ordered]@{ name = 'AI CTO System' }
      repository = 'https://github.com/zwzhi/AI-CTO-System'
      suggestedPrompts = @(
        '我想做一个新项目，请先按 AI CTO System 做 Idea 分析，不要直接编码。',
        '请接管当前项目，先运行只读体检并补齐治理四件套，不要修改业务代码。',
        '继续当前项目，读取 PROJECT_STATE.md 与 PROJECT_MEMORY.md 并推进下一个已授权任务。'
      )
    }
    Write-Utf8NoBom -Path (Join-Path $normalizedPluginRoot 'plugin.json') -Content (($manifestObj | ConvertTo-Json -Depth 4) + "`n")

    $logoFile = Join-Path $repositoryRoot 'assets\logo.png'
    if (Test-Path -LiteralPath $logoFile -PathType Leaf) {
      $destAssetsDir = Join-Path $normalizedPluginRoot 'assets'
      Ensure-Directory $destAssetsDir
      [System.IO.File]::Copy($logoFile, (Join-Path $destAssetsDir 'logo.png'), $true)
    }

    $readmeText = @(
      '# AI CTO System (Antigravity Thin Plugin)',
      '',
      'This plugin is a thin discovery wrapper for the canonical `skills/ai-cto-system` gateway.',
      'It contains only the provenance-bound gateway entry (`SKILL.md` and `agents/openai.yaml`) and no personal memory, project feedback, secrets, hooks, or duplicate governance corpus.',
      ''
    ) -join "`n"
    Write-Utf8NoBom -Path (Join-Path $normalizedPluginRoot 'README.md') -Content $readmeText

    [System.IO.File]::Copy($skillFile, $destSkillFile, $true)
    [System.IO.File]::Copy($metadataFile, $destMetadataFile, $true)

    $markerObj = [ordered]@{
      canonicalRepositoryRoot = $repositoryRoot
      canonicalSkillSource = $source
      skillSha256 = $sourceSkillHash
      metadataSha256 = $sourceMetaHash
      version = $pkgVersion
    }
    Write-Utf8NoBom -Path $sourceMarkerPath -Content (($markerObj | ConvertTo-Json -Depth 4) + "`n")

    Write-InstallOutput $(if ($isCurrent) { 'ALREADY_INSTALLED' } else { 'INSTALLED' }) $source $destination $normalizedPluginRoot
    exit 0
  }

  if ([string]::IsNullOrWhiteSpace($SkillRoot)) {
    switch ($TargetHost) {
      'zcode'     { $SkillRoot = Join-Path $env:USERPROFILE '.zcode\skills' }
      'claude'    { $SkillRoot = Join-Path $env:USERPROFILE '.claude\skills' }
      'cursor'    { $SkillRoot = Join-Path $env:USERPROFILE '.cursor\skills' }
      'workbuddy' {
        $wbHome = if (-not [string]::IsNullOrWhiteSpace($env:WORKBUDDY_HOME)) { $env:WORKBUDDY_HOME } else { Join-Path $env:USERPROFILE '.workbuddy' }
        $SkillRoot = Join-Path $wbHome 'skills'
      }
      'doubao'    { $SkillRoot = Join-Path $env:USERPROFILE 'Doubao\skills' }
      default     { $SkillRoot = Join-Path $env:USERPROFILE '.codex\skills' }
    }
  }

  $normalizedSkillRoot = Get-NormalizedPath $SkillRoot
  if (-not (Test-Path -LiteralPath $normalizedSkillRoot)) {
    New-Item -ItemType Directory -Path $normalizedSkillRoot -Force | Out-Null
  }
  if (-not (Test-Path -LiteralPath $normalizedSkillRoot -PathType Container)) {
    throw "Skill root is not a directory: $normalizedSkillRoot"
  }

  $destination = Get-NormalizedPath (Join-Path $normalizedSkillRoot 'ai-cto-system')
  if (-not (Test-PathInside $destination $normalizedSkillRoot)) {
    throw 'Discovery path escaped the configured Skill root.'
  }

  $existing = Get-Item -LiteralPath $destination -Force -ErrorAction SilentlyContinue

  if ($TargetHost -in @('workbuddy', 'doubao')) {
    $sourceMarkerPath = Join-Path $destination '.ai-cto-source.json'
    $destSkillFile = Join-Path $destination 'SKILL.md'
    $destAgentsDir = Join-Path $destination 'agents'
    $destMetadataFile = Join-Path $destAgentsDir 'openai.yaml'
    $sourceSkillHash = (Get-FileHash -LiteralPath $skillFile -Algorithm SHA256).Hash
    $sourceMetaHash = (Get-FileHash -LiteralPath $metadataFile -Algorithm SHA256).Hash
    $pkgVersion = ((Get-Content -LiteralPath (Join-Path $repositoryRoot 'package.json') -Raw -Encoding UTF8) | ConvertFrom-Json).version
    $provAllowed = @('SKILL.md', 'agents\openai.yaml', '.ai-cto-source.json')

    if ($Remove) {
      if ($null -eq $existing) {
        Write-InstallOutput 'NOT_INSTALLED' $source $destination
        exit 0
      }
      $existingTarget = Get-JunctionTarget $existing
      if ($null -ne $existingTarget) {
        if ($existingTarget -ne $source) { throw "Refusing to remove an unverified discovery path: $destination" }
        [System.IO.Directory]::Delete($destination, $false)
      }
      else {
        if (-not (Test-VerifiedSkillDir $destination $sourceMarkerPath $source $provAllowed)) {
          throw "Refusing to remove an unverified discovery path: $destination"
        }
        foreach ($f in @($destMetadataFile, $destSkillFile, $sourceMarkerPath)) {
          if (Test-Path -LiteralPath $f -PathType Leaf) { Remove-Item -LiteralPath $f -Force }
        }
        Remove-DirectoryIfEmpty -Path $destAgentsDir
        Remove-DirectoryIfEmpty -Path $destination
      }
      if (-not (Test-Path -LiteralPath $skillFile -PathType Leaf)) {
        throw 'Canonical Skill source was unexpectedly affected during rollback.'
      }
      Write-InstallOutput 'REMOVED' $source $destination
      exit 0
    }

    $wasVerifiedRealDir = $false
    if ($null -ne $existing) {
      $existingTarget = Get-JunctionTarget $existing
      if ($null -ne $existingTarget) {
        if ($existingTarget -ne $source) { throw "Refusing to replace a conflicting discovery path: $destination" }
        [System.IO.Directory]::Delete($destination, $false)
      }
      else {
        if (-not (Test-VerifiedSkillDir $destination $sourceMarkerPath $source $provAllowed)) {
          throw "Refusing to replace a conflicting discovery path: $destination"
        }
        $wasVerifiedRealDir = $true
      }
    }

    $isCurrent = $false
    if ($wasVerifiedRealDir -and (Test-Path -LiteralPath $destSkillFile -PathType Leaf) -and (Test-Path -LiteralPath $destMetadataFile -PathType Leaf) -and (Test-Path -LiteralPath $sourceMarkerPath -PathType Leaf)) {
      $existingMarker = Get-Content -LiteralPath $sourceMarkerPath -Raw -Encoding UTF8 | ConvertFrom-Json
      if (((Get-FileHash -LiteralPath $destSkillFile -Algorithm SHA256).Hash -eq $sourceSkillHash) -and ((Get-FileHash -LiteralPath $destMetadataFile -Algorithm SHA256).Hash -eq $sourceMetaHash) -and ($existingMarker.PSObject.Properties.Name -contains 'version') -and ($existingMarker.version -eq $pkgVersion)) {
        $isCurrent = $true
      }
    }

    Ensure-Directory $destination
    Ensure-Directory $destAgentsDir
    [System.IO.File]::Copy($skillFile, $destSkillFile, $true)
    [System.IO.File]::Copy($metadataFile, $destMetadataFile, $true)

    $markerObj = [ordered]@{
      canonicalRepositoryRoot = $repositoryRoot
      canonicalSkillSource = $source
      targetHost = $TargetHost
      skillSha256 = $sourceSkillHash
      metadataSha256 = $sourceMetaHash
      version = $pkgVersion
    }
    Write-Utf8NoBom -Path $sourceMarkerPath -Content (($markerObj | ConvertTo-Json -Depth 4) + "`n")
    Write-InstallOutput $(if ($isCurrent) { 'ALREADY_INSTALLED' } else { 'INSTALLED' }) $source $destination
    exit 0
  }

  if ($Remove) {
    if ($null -eq $existing) {
      Write-InstallOutput 'NOT_INSTALLED' $source $destination
      exit 0
    }
    $existingTarget = Get-JunctionTarget $existing
    if ($null -eq $existingTarget -or $existingTarget -ne $source) {
      throw "Refusing to remove an unverified discovery path: $destination"
    }
    [System.IO.Directory]::Delete($destination, $false)
    if (-not (Test-Path -LiteralPath $skillFile -PathType Leaf)) {
      throw 'Canonical Skill source was unexpectedly affected during rollback.'
    }
    Write-InstallOutput 'REMOVED' $source $destination
    exit 0
  }

  if ($null -ne $existing) {
    $existingTarget = Get-JunctionTarget $existing
    if ($null -eq $existingTarget -or $existingTarget -ne $source) {
      throw "Refusing to replace a conflicting discovery path: $destination"
    }
    Write-InstallOutput 'ALREADY_INSTALLED' $source $destination
    exit 0
  }

  New-Item -ItemType Junction -Path $destination -Target $source | Out-Null
  $created = Get-Item -LiteralPath $destination -Force
  if ((Get-JunctionTarget $created) -ne $source) {
    throw "Created Junction does not resolve to the canonical source: $destination"
  }
  Write-InstallOutput 'INSTALLED' $source $destination
  exit 0
}
catch {
  [Console]::Error.WriteLine($_.Exception.Message)
  exit 1
}
