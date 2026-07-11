[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$ConfigPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$scriptRoot = Split-Path -Parent $PSCommandPath
& (Join-Path $scriptRoot 'validate-cicd.ps1') -ConfigPath $ConfigPath

$config = (Get-Content -LiteralPath $ConfigPath -Raw) | ConvertFrom-Json
$targetRoot = if ($config.targetPath) { [string]$config.targetPath } else { (Get-Location).Path }
$buildScript = Join-Path $targetRoot 'build.ps1'

if (Test-Path -LiteralPath $buildScript) {
  Push-Location $targetRoot
  try {
    & $buildScript
    if ($LASTEXITCODE -ne 0) {
      throw 'Build check failed.'
    }
  }
  finally {
    Pop-Location
  }
}

Write-Host 'Local release check completed.' -ForegroundColor Green
