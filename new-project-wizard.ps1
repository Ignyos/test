[CmdletBinding()]
param(
  [string]$TargetPath = (Get-Location).Path,
  [switch]$Force,
  [switch]$WhatIf
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Show-Step {
  param(
    [Parameter(Mandatory = $true)]
    [int]$Number,
    [Parameter(Mandatory = $true)]
    [string]$Title,
    [Parameter(Mandatory = $true)]
    [string]$Description
  )

  Clear-Host
  Write-Host ("Step {0}: {1}" -f $Number, $Title) -ForegroundColor Cyan
  Write-Host $Description -ForegroundColor Gray
  Write-Host ''
}

function Get-TextInput {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Label,
    [string]$DefaultValue = ''
  )

  $prompt = if ([string]::IsNullOrWhiteSpace($DefaultValue)) { ('{0}:' -f $Label) } else { ('{0} [{1}]:' -f $Label, $DefaultValue) }
  $value = Read-Host $prompt
  if ([string]::IsNullOrWhiteSpace($value)) {
    return $DefaultValue
  }

  return $value.Trim()
}

function Test-ProjectWizardPayload {
  param(
    [Parameter(Mandatory = $true)]
    [object]$Payload
  )

  if ($null -eq $Payload) {
    return $false
  }

  $requiredProperties = @('PayloadType', 'ProjectType', 'CleanupArtifacts', 'SelfDeletePath')
  foreach ($propertyName in $requiredProperties) {
    if ($null -eq $Payload.PSObject.Properties[$propertyName]) {
      return $false
    }
  }

  return ($Payload.PayloadType -eq 'ProjectWizardResult')
}

$wizardRoot = Split-Path -Parent $PSCommandPath

Show-Step -Number 1 -Title 'Project Type' -Description 'Select the project type this wizard will configure. Only github-pages-static-spa is supported in v1.'
$projectType = Get-TextInput -Label 'Project type' -DefaultValue 'github-pages-static-spa'

$projectTypeScriptMap = @{
  'github-pages-static-spa' = (Join-Path $wizardRoot 'github-pages-static-spa\new-project-wizard.ps1')
}

if (-not $projectTypeScriptMap.ContainsKey($projectType)) {
  throw "Unsupported project type in v1: $projectType"
}

$projectWizardScript = $projectTypeScriptMap[$projectType]
if (-not (Test-Path -LiteralPath $projectWizardScript)) {
  throw "Project type wizard script not found: $projectWizardScript"
}

$payloadPath = Join-Path ([IO.Path]::GetTempPath()) (([IO.Path]::GetRandomFileName()) + '.json')

try {
  & $projectWizardScript -TargetPath $TargetPath -Force:$Force -WhatIf:$WhatIf -ResultPath $payloadPath

  if (-not (Test-Path -LiteralPath $payloadPath)) {
    throw "Project wizard did not write a result payload. Expected file: $payloadPath"
  }

  $payloadText = Get-Content -LiteralPath $payloadPath -Raw
  if ([string]::IsNullOrWhiteSpace($payloadText)) {
    throw "Project wizard wrote an empty result payload: $payloadPath"
  }

  try {
    $projectResult = $payloadText | ConvertFrom-Json
  }
  catch {
    throw "Project wizard wrote an invalid JSON payload: $payloadPath"
  }
}
finally {
  if (Test-Path -LiteralPath $payloadPath) {
    Remove-Item -LiteralPath $payloadPath -Force
  }
}

if (-not (Test-ProjectWizardPayload -Payload $projectResult)) {
  throw 'Project wizard returned a malformed payload. Expected PayloadType, ProjectType, CleanupArtifacts, and SelfDeletePath.'
}

$cleanupScriptPath = Join-Path $wizardRoot 'wizard-cleanup.ps1'
if (-not (Test-Path -LiteralPath $cleanupScriptPath)) {
  throw "Cleanup script not found: $cleanupScriptPath"
}

$cleanupArtifacts = @($projectResult.CleanupArtifacts)
$selfDeletePath = [string]$projectResult.SelfDeletePath

Show-Step -Number 10 -Title 'Cleanup Setup Files' -Description 'Removing wizard/setup-only files so the repository keeps only project runtime assets.'
& $cleanupScriptPath -TargetPath $TargetPath -CleanupArtifacts $cleanupArtifacts -SelfDeletePath $selfDeletePath -WhatIf:$WhatIf

Write-Host 'Wizard complete.' -ForegroundColor Green
