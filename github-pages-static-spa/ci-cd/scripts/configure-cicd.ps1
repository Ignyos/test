[CmdletBinding(SupportsShouldProcess = $true)]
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

  $cfg = (Get-Content -LiteralPath $Path -Raw) | ConvertFrom-Json
  if (-not $cfg) {
    throw "Unable to parse config: $Path"
  }
  return $cfg
}

function Replace-TokensInFile {
  param(
    [string]$FilePath,
    [hashtable]$TokenMap
  )

  if (-not (Test-Path -LiteralPath $FilePath)) {
    return
  }

  $content = Get-Content -LiteralPath $FilePath -Raw
  $updated = $content
  foreach ($key in $TokenMap.Keys) {
    $token = '{{' + $key + '}}'
    $updated = $updated.Replace($token, [string]$TokenMap[$key])
  }

  if ($updated -ne $content) {
    if ($PSCmdlet.ShouldProcess($FilePath, 'Apply token replacements')) {
      Set-Content -LiteralPath $FilePath -Value $updated -Encoding utf8
      Write-Host "Configured: $FilePath" -ForegroundColor Green
    }
  }
}

function Get-UnresolvedTokens {
  param([string]$FilePath)
  if (-not (Test-Path -LiteralPath $FilePath)) {
    return @()
  }

  $content = Get-Content -LiteralPath $FilePath -Raw
  $matches = [regex]::Matches($content, '\{\{[A-Z0-9_]+\}\}')
  $tokens = @{}
  foreach ($m in $matches) { $tokens[$m.Value] = $true }
  return $tokens.Keys
}

$config = Read-Config -Path $ConfigPath
$targetRoot = if ($config.targetPath) { [string]$config.targetPath } else { (Get-Location).Path }

$profiles = $config.profiles
$useDualRepo = $profiles.dualRepoDevDeployment -eq $true

$tokenMap = @{
  'PROJECT_NAME' = [string]($config.projectName)
  'SOURCE_REPO' = [string]($config.sourceRepo)
  'MAIN_BRANCH' = [string]($config.mainBranch)
  'DEV_BRANCH' = [string]($config.devBranch)
  'DEV_CNAME' = [string]($config.devCname)
  'PROD_CNAME' = [string]($config.prodCname)
  'DEV_PAGES_REPO' = [string]($config.devTargetRepo)
  'DEV_PAGES_TOKEN_SECRET_NAME' = [string]($config.publishTokenSecretName)
  'DEV_PAGES_REPO_SECRET_NAME' = [string]($config.publishRepoSecretName)
  'RELEASE_NOTES_PATH' = [string]($config.releaseNotesPath)
  'PUBLISH_DIR' = [string]($config.publishDir)
  'PAGES_PUBLISH_BRANCH' = [string]($config.pagesPublishBranch)
}

$files = @(
  (Join-Path $targetRoot 'build.ps1'),
  (Join-Path $targetRoot 'release.ps1'),
  (Join-Path $targetRoot '.vscode\launch.json')
)

if ($useDualRepo) {
  $files += (Join-Path $targetRoot 'dev-publish.ps1')
  $files += (Join-Path $targetRoot '.github\workflows\deploy-dev-pages.yml')
}
$files += (Join-Path $targetRoot '.github\workflows\release.yml')

foreach ($file in $files) {
  Replace-TokensInFile -FilePath $file -TokenMap $tokenMap
}

$unresolved = @()
foreach ($file in $files) {
  $tokens = Get-UnresolvedTokens -FilePath $file
  foreach ($tok in $tokens) {
    $unresolved += "$file -> $tok"
  }
}

if ($unresolved.Count -gt 0) {
  $msg = "Unresolved template tokens found:`n" + ($unresolved -join "`n")
  throw $msg
}

Write-Host 'Configuration complete. No unresolved tokens found.' -ForegroundColor Cyan
