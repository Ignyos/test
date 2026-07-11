[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$ConfigPath,
  [switch]$Force,
  [switch]$WhatIf
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$scriptRoot = Split-Path -Parent $PSCommandPath

if ($WhatIf) {
  Write-Host '[WhatIf] Would re-bootstrap templates and re-apply configuration.' -ForegroundColor Yellow
}

& (Join-Path $scriptRoot 'bootstrap-cicd.ps1') -ConfigPath $ConfigPath -Force:$Force -WhatIf:$WhatIf
& (Join-Path $scriptRoot 'configure-cicd.ps1') -ConfigPath $ConfigPath -WhatIf:$WhatIf
& (Join-Path $scriptRoot 'validate-cicd.ps1') -ConfigPath $ConfigPath

Write-Host 'Template sync completed.' -ForegroundColor Green
