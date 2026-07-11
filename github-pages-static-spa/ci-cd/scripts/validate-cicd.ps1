[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$ConfigPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Read-Config {
  param([string]$Path)
  if (-not (Test-Path -LiteralPath $Path)) {
    throw "Config file not found: $Path"
  }
  return ((Get-Content -LiteralPath $Path -Raw) | ConvertFrom-Json)
}

function Assert-FileExists {
  param([string]$Path)
  if (-not (Test-Path -LiteralPath $Path)) {
    throw "Required file missing: $Path"
  }
}

function Assert-NoUnresolvedTokens {
  param([string]$Path)
  $content = Get-Content -LiteralPath $Path -Raw
  $matches = [regex]::Matches($content, '\{\{[A-Z0-9_]+\}\}')
  if ($matches.Count -gt 0) {
    $values = @{}
    foreach ($m in $matches) { $values[$m.Value] = $true }
    throw ("Unresolved tokens in {0}: {1}" -f $Path, ($values.Keys -join ', '))
  }
}

$config = Read-Config -Path $ConfigPath
$targetRoot = if ($config.targetPath) { [string]$config.targetPath } else { (Get-Location).Path }
$profiles = $config.profiles

$requiredFiles = @(
  (Join-Path $targetRoot 'build.ps1'),
  (Join-Path $targetRoot 'release.ps1'),
  (Join-Path $targetRoot '.vscode\launch.json')
)

if ($profiles.dualRepoDevDeployment -eq $true) {
  $requiredFiles += (Join-Path $targetRoot 'dev-publish.ps1')
  $requiredFiles += (Join-Path $targetRoot '.github\workflows\deploy-dev-pages.yml')
}
$requiredFiles += (Join-Path $targetRoot '.github\workflows\release.yml')

foreach ($file in $requiredFiles) {
  Assert-FileExists -Path $file
  Assert-NoUnresolvedTokens -Path $file
}

if ($profiles.dualRepoDevDeployment -eq $true) {
  if ([string]::IsNullOrWhiteSpace([string]$config.devTargetRepo)) {
    throw 'dualRepoDevDeployment requires devTargetRepo.'
  }
  if ([string]::IsNullOrWhiteSpace([string]$config.publishTokenSecretName)) {
    throw 'dualRepoDevDeployment requires publishTokenSecretName.'
  }
  if ([string]::IsNullOrWhiteSpace([string]$config.publishRepoSecretName)) {
    throw 'dualRepoDevDeployment requires publishRepoSecretName.'
  }
}

Write-Host 'Validation successful.' -ForegroundColor Green
