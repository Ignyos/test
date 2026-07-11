[CmdletBinding()]
param(
  [switch]$WhatIfMode
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$scriptDir = Split-Path -Parent $PSCommandPath
$publishDir = Join-Path $scriptDir '{{PUBLISH_DIR}}'

if (-not (Test-Path -LiteralPath $publishDir)) {
  throw "Required directory not found: $publishDir"
}

if ($WhatIfMode) {
  Write-Host "[WhatIf] Validation completed. Deployment source is {{PUBLISH_DIR}}." -ForegroundColor Yellow
}
else {
  Write-Host "Validation completed. Deployment source is {{PUBLISH_DIR}}." -ForegroundColor Green
}
