[CmdletBinding(SupportsShouldProcess = $true)]
param(
  [Parameter(Mandatory = $true)]
  [string]$ConfigPath,
  [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Read-Config {
  param([string]$Path)
  if (-not (Test-Path -LiteralPath $Path)) {
    throw "Config file not found: $Path"
  }

  $raw = Get-Content -LiteralPath $Path -Raw
  $cfg = $raw | ConvertFrom-Json
  if (-not $cfg) {
    throw "Unable to parse config: $Path"
  }
  return $cfg
}

function Ensure-ParentDirectory {
  param([string]$Path)
  $parent = Split-Path -Parent $Path
  if (-not [string]::IsNullOrWhiteSpace($parent) -and -not (Test-Path -LiteralPath $parent)) {
    New-Item -ItemType Directory -Path $parent -Force | Out-Null
  }
}

function Copy-TemplateFile {
  param(
    [string]$SourcePath,
    [string]$TargetPath,
    [switch]$Force
  )

  if (-not (Test-Path -LiteralPath $SourcePath)) {
    throw "Template file missing: $SourcePath"
  }

  if ((Test-Path -LiteralPath $TargetPath) -and -not $Force) {
    Write-Host "Skipping existing file (use -Force to overwrite): $TargetPath" -ForegroundColor Yellow
    return
  }

  Ensure-ParentDirectory -Path $TargetPath
  if ($PSCmdlet.ShouldProcess($TargetPath, "Copy template from $SourcePath")) {
    Copy-Item -LiteralPath $SourcePath -Destination $TargetPath -Force
    Write-Host "Wrote file: $TargetPath" -ForegroundColor Green
  }
}

$config = Read-Config -Path $ConfigPath
$targetRoot = if ($config.targetPath) { [string]$config.targetPath } else { (Get-Location).Path }

$profiles = $config.profiles
$useSingleRepo = $profiles.singleRepoPages -eq $true
$useDualRepo = $profiles.dualRepoDevDeployment -eq $true

$templateRoot = Join-Path (Split-Path -Parent $PSScriptRoot) 'templates'

$baseFiles = @(
  @{ Source = (Join-Path $templateRoot 'scripts\build.ps1'); Target = (Join-Path $targetRoot 'build.ps1') },
  @{ Source = (Join-Path $templateRoot 'scripts\release.ps1'); Target = (Join-Path $targetRoot 'release.ps1') },
  @{ Source = (Join-Path $templateRoot '.vscode\launch.json'); Target = (Join-Path $targetRoot '.vscode\launch.json') }
)

if ($useDualRepo) {
  $baseFiles = @(
    @{ Source = (Join-Path $templateRoot 'scripts\build.ps1'); Target = (Join-Path $targetRoot 'build.ps1') },
    @{ Source = (Join-Path $templateRoot 'scripts\dev-publish.ps1'); Target = (Join-Path $targetRoot 'dev-publish.ps1') },
    @{ Source = (Join-Path $templateRoot 'scripts\release.ps1'); Target = (Join-Path $targetRoot 'release.ps1') },
    @{ Source = (Join-Path $templateRoot '.vscode\launch.json'); Target = (Join-Path $targetRoot '.vscode\launch.json') }
  )
}

foreach ($item in $baseFiles) {
  Copy-TemplateFile -SourcePath $item.Source -TargetPath $item.Target -Force:$Force
}

if ($useDualRepo) {
  Copy-TemplateFile -SourcePath (Join-Path $templateRoot '.github\workflows\deploy-dev-pages.yml') -TargetPath (Join-Path $targetRoot '.github\workflows\deploy-dev-pages.yml') -Force:$Force
}

Copy-TemplateFile -SourcePath (Join-Path $templateRoot '.github\workflows\release.yml') -TargetPath (Join-Path $targetRoot '.github\workflows\release.yml') -Force:$Force

if ($useSingleRepo -or $useDualRepo) {
  $docsDir = Join-Path $targetRoot 'docs'
  if (-not (Test-Path -LiteralPath $docsDir)) {
    if ($PSCmdlet.ShouldProcess($docsDir, 'Create docs deployment source directory')) {
      New-Item -ItemType Directory -Path $docsDir -Force | Out-Null
      Write-Host "Ensured directory: $docsDir" -ForegroundColor Green
    }
  }
}

Write-Host 'Bootstrap complete.' -ForegroundColor Cyan
