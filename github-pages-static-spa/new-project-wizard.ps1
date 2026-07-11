[CmdletBinding()]
param(
  [string]$TargetPath = (Get-Location).Path,
  [string]$ResultPath = '',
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

function Get-DevCnameDefaultFromProd {
  param(
    [string]$ProdCname
  )

  if ([string]::IsNullOrWhiteSpace($ProdCname)) {
    return ''
  }

  $parts = $ProdCname.Trim() -split '\.'
  if ($parts.Count -lt 2) {
    return ($ProdCname.Trim() + '-dev')
  }

  $parts[0] = $parts[0] + '-dev'
  return ($parts -join '.')
}

function Get-DevTargetRepoDefaultFromSource {
  param(
    [string]$SourceRepo
  )

  if ([string]::IsNullOrWhiteSpace($SourceRepo)) {
    return ''
  }

  $parts = $SourceRepo.Trim() -split '/'
  if ($parts.Count -ne 2) {
    return ''
  }

  $owner = $parts[0].Trim()
  $repoName = $parts[1].Trim()
  if ([string]::IsNullOrWhiteSpace($owner) -or [string]::IsNullOrWhiteSpace($repoName)) {
    return ''
  }

  return ('{0}/{1}-dev' -f $owner, $repoName)
}

function Get-YesNoInput {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Label,
    [bool]$DefaultYes = $true
  )

  $suffix = if ($DefaultYes) { ' [Y/n]' } else { ' [y/N]' }
  $value = Read-Host ($Label + $suffix)
  if ([string]::IsNullOrWhiteSpace($value)) {
    return $DefaultYes
  }

  return ($value -match '^(y|yes)$')
}

function Show-ConfigSummary {
  param(
    [Parameter(Mandatory = $true)]
    [hashtable]$SummaryMap
  )

  Write-Host 'Current configuration:' -ForegroundColor Cyan
  foreach ($key in $SummaryMap.Keys) {
    Write-Host ('- {0}: {1}' -f $key, [string]$SummaryMap[$key])
  }
  Write-Host ''
}

function Update-ConfigValue {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Key,
    [Parameter(Mandatory = $true)]
    [hashtable]$State
  )

  switch ($Key) {
    'projectName' { $State.projectName = Get-TextInput -Label 'Project name' -DefaultValue $State.projectName }
    'sourceRepo' { $State.sourceRepo = Get-TextInput -Label 'Source repository (owner/repo)' -DefaultValue $State.sourceRepo }
    'mainBranch' { $State.mainBranch = Get-TextInput -Label 'Main branch' -DefaultValue $State.mainBranch }
    'devBranch' { $State.devBranch = Get-TextInput -Label 'Dev branch' -DefaultValue $State.devBranch }
    'singleRepoPages' { $State.singleRepo = Get-YesNoInput -Label 'Enable single-repo Pages profile?' -DefaultYes ([bool]$State.singleRepo) }
    'dualRepoDevDeployment' { $State.dualRepo = Get-YesNoInput -Label 'Enable dual-repo dev deployment profile?' -DefaultYes ([bool]$State.dualRepo) }
    'devCname' { $State.devCname = Get-TextInput -Label 'Dev CNAME' -DefaultValue $State.devCname }
    'prodCname' { $State.prodCname = Get-TextInput -Label 'Prod CNAME' -DefaultValue $State.prodCname }
    'devTargetRepo' { $State.devTargetRepo = Get-TextInput -Label 'Dev target repo (owner/repo)' -DefaultValue ($(if ([string]::IsNullOrWhiteSpace($State.devTargetRepo)) { Get-DevTargetRepoDefaultFromSource -SourceRepo $State.sourceRepo } else { $State.devTargetRepo })) }
    'publishTokenSecretName' { $State.publishTokenSecretName = Get-TextInput -Label 'Dev publish token secret name' -DefaultValue $State.publishTokenSecretName }
    'publishRepoSecretName' { $State.publishRepoSecretName = Get-TextInput -Label 'Dev publish repo secret name' -DefaultValue $State.publishRepoSecretName }
    'publishDir' { $State.publishDir = Get-TextInput -Label 'Publish directory' -DefaultValue $State.publishDir }
    'pagesPublishBranch' { $State.pagesPublishBranch = Get-TextInput -Label 'Pages publish branch' -DefaultValue $State.pagesPublishBranch }
    default { throw "Unknown config key: $Key" }
  }

  if (-not ($State.singleRepo -or $State.dualRepo)) {
    throw 'At least one CI/CD profile must be enabled.'
  }

  $State.tagRelease = $true

  if (-not $State.dualRepo) {
    $State.devTargetRepo = ''
    $State.publishTokenSecretName = ''
    $State.publishRepoSecretName = ''
  }
  else {
    if ([string]::IsNullOrWhiteSpace($State.publishTokenSecretName)) {
      $State.publishTokenSecretName = 'DEV_PAGES_TOKEN'
    }
    if ([string]::IsNullOrWhiteSpace($State.publishRepoSecretName)) {
      $State.publishRepoSecretName = 'DEV_PAGES_REPO'
    }
  }
}

function Write-ConfigFile {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Path,
    [Parameter(Mandatory = $true)]
    [object]$Data,
    [switch]$WhatIf
  )

  $json = $Data | ConvertTo-Json -Depth 8
  if ($WhatIf) {
    Write-Host "[WhatIf] Would write config: $Path" -ForegroundColor Yellow
    return
  }

  $dir = Split-Path -Parent $Path
  if (-not (Test-Path -LiteralPath $dir)) {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
  }

  Set-Content -LiteralPath $Path -Value $json -Encoding utf8
  Write-Host "Wrote config: $Path" -ForegroundColor Green
}

function Write-ResultPayload {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Path,
    [Parameter(Mandatory = $true)]
    [object]$Payload
  )

  if ([string]::IsNullOrWhiteSpace($Path)) {
    throw 'ResultPath is required for project wizard payload output.'
  }

  $payloadJson = $Payload | ConvertTo-Json -Depth 6
  Set-Content -LiteralPath $Path -Value $payloadJson -Encoding utf8
}

function Invoke-GitCommand {
  param(
    [Parameter(Mandatory = $true)]
    [string]$RepoPath,
    [Parameter(Mandatory = $true)]
    [string[]]$Arguments,
    [switch]$WhatIf
  )

  $displayArgs = $Arguments -join ' '
  if ($WhatIf) {
    Write-Host "[WhatIf] Would run: git -C `"$RepoPath`" $displayArgs" -ForegroundColor Yellow
    return
  }

  & git -C $RepoPath @Arguments
  if ($LASTEXITCODE -ne 0) {
    throw "Git command failed: git -C `"$RepoPath`" $displayArgs"
  }
}

function Test-GitRepository {
  param([string]$RepoPath)

  & git -C $RepoPath rev-parse --is-inside-work-tree *> $null
  return ($LASTEXITCODE -eq 0)
}

function Test-GitBranchExists {
  param(
    [Parameter(Mandatory = $true)]
    [string]$RepoPath,
    [Parameter(Mandatory = $true)]
    [string]$BranchName
  )

  & git -C $RepoPath rev-parse --verify --quiet "refs/heads/$BranchName" *> $null
  return ($LASTEXITCODE -eq 0)
}

function Test-GitHasCommit {
  param([string]$RepoPath)

  & git -C $RepoPath rev-parse --verify --quiet HEAD *> $null
  return ($LASTEXITCODE -eq 0)
}

$projectType = 'github-pages-static-spa'
$targetPath = [IO.Path]::GetFullPath($TargetPath)
$wizardRoot = Split-Path -Parent $PSCommandPath
$ciCdScriptRoot = Join-Path $wizardRoot 'ci-cd\scripts'

Show-Step -Number 2 -Title 'Project Identity' -Description 'Enter repository identity and branch names used by generated scripts and workflows.'
$projectName = Get-TextInput -Label 'Project name' -DefaultValue (Split-Path -Leaf $targetPath)
$sourceRepo = Get-TextInput -Label 'Source repository (owner/repo)' -DefaultValue ''
$mainBranch = Get-TextInput -Label 'Main branch' -DefaultValue 'main'
$devBranch = Get-TextInput -Label 'Dev branch' -DefaultValue 'dev'

Show-Step -Number 3 -Title 'Profiles' -Description 'Choose whether this setup should also wire a separate dev repo pages workflow that publishes the dev branch to a second repository.'
$singleRepo = $true
$dualRepo = Get-YesNoInput -Label 'Enable separate dev repo pages workflow?' -DefaultYes $true
$tagRelease = $true
Write-Host 'Single-repo Pages profile is always enabled. Tag-driven release profile is always enabled.' -ForegroundColor Gray

if (-not ($singleRepo -or $dualRepo)) {
  throw 'At least one deployment profile must be enabled.'
}

Show-Step -Number 4 -Title 'Domains And Paths' -Description 'Set environment domains and key project file paths used by CI/CD scripts.'
$prodCname = Get-TextInput -Label 'Prod CNAME' -DefaultValue ''
$devCname = Get-TextInput -Label 'Dev CNAME' -DefaultValue (Get-DevCnameDefaultFromProd -ProdCname $prodCname)
$publishDir = Get-TextInput -Label 'Publish directory' -DefaultValue './docs'
$pagesPublishBranch = Get-TextInput -Label 'Pages publish branch' -DefaultValue 'main'

$devTargetRepo = ''
$publishTokenSecretName = ''
$publishRepoSecretName = ''

if ($dualRepo) {
  Show-Step -Number 5 -Title 'Dual-Repo Settings' -Description 'Provide the destination repo and secret names used for dev publish workflow dispatch. DEV_PAGES_TOKEN should use a PAT with Contents: Read and write for the target dev repo. The DEV_PAGES_REPO secret value should match the dev target repo entered below (owner/repo).'
  $devTargetRepo = Get-TextInput -Label 'Dev target repo (owner/repo)' -DefaultValue (Get-DevTargetRepoDefaultFromSource -SourceRepo $sourceRepo)
  $publishTokenSecretName = Get-TextInput -Label 'Dev publish token secret name' -DefaultValue 'DEV_PAGES_TOKEN'
  $publishRepoSecretName = Get-TextInput -Label 'Dev publish repo secret name' -DefaultValue 'DEV_PAGES_REPO'
  if (-not [string]::IsNullOrWhiteSpace($devTargetRepo)) {
    Write-Host ("Set secret value for {0} to: {1}" -f $publishRepoSecretName, $devTargetRepo) -ForegroundColor Gray
  }
}

$state = @{
  projectName = $projectName
  sourceRepo = $sourceRepo
  mainBranch = $mainBranch
  devBranch = $devBranch
  singleRepo = $singleRepo
  dualRepo = $dualRepo
  tagRelease = $tagRelease
  devCname = $devCname
  prodCname = $prodCname
  devTargetRepo = $devTargetRepo
  publishTokenSecretName = $publishTokenSecretName
  publishRepoSecretName = $publishRepoSecretName
  releaseNotesPath = 'RELEASE_NOTES.md'
  publishDir = $publishDir
  pagesPublishBranch = $pagesPublishBranch
}

while ($true) {
  Show-Step -Number 6 -Title 'Review And Edit' -Description 'Review all configuration values. Choose whether to edit any key before generation.'

  $summary = [ordered]@{
    targetPath = $targetPath
    projectType = $projectType
    projectName = $state.projectName
    sourceRepo = $state.sourceRepo
    mainBranch = $state.mainBranch
    devBranch = $state.devBranch
    singleRepoPages = $state.singleRepo
    dualRepoDevDeployment = $state.dualRepo
    devCname = $state.devCname
    prodCname = $state.prodCname
    releaseNotesPath = 'RELEASE_NOTES.md'
    publishDir = $state.publishDir
    pagesPublishBranch = $state.pagesPublishBranch
  }

  if ($state.dualRepo) {
    $summary.devTargetRepo = $state.devTargetRepo
    $summary.publishTokenSecretName = $state.publishTokenSecretName
    $summary.publishRepoSecretName = $state.publishRepoSecretName
  }

  Show-ConfigSummary -SummaryMap $summary

  $needsUpdate = Get-YesNoInput -Label 'Update any value?' -DefaultYes $false
  if (-not $needsUpdate) {
    break
  }

  $keyToUpdate = Get-TextInput -Label 'Enter key name to update' -DefaultValue ''
  if ([string]::IsNullOrWhiteSpace($keyToUpdate)) {
    Write-Warning 'No key entered. Please enter one of the key names shown in the summary.'
    continue
  }

  if (-not $state.dualRepo -and @('devTargetRepo', 'publishTokenSecretName', 'publishRepoSecretName') -contains $keyToUpdate.Trim()) {
    Write-Warning 'That setting only applies when separate dev repo pages workflow is enabled.'
    continue
  }

  Update-ConfigValue -Key $keyToUpdate.Trim() -State $state
}

$projectName = [string]$state.projectName
$sourceRepo = [string]$state.sourceRepo
$mainBranch = [string]$state.mainBranch
$devBranch = [string]$state.devBranch
$singleRepo = [bool]$state.singleRepo
$dualRepo = [bool]$state.dualRepo
$tagRelease = [bool]$state.tagRelease
$devCname = [string]$state.devCname
$prodCname = [string]$state.prodCname
$devTargetRepo = [string]$state.devTargetRepo
$publishTokenSecretName = [string]$state.publishTokenSecretName
$publishRepoSecretName = [string]$state.publishRepoSecretName
$releaseNotesPath = 'RELEASE_NOTES.md'
$publishDir = [string]$state.publishDir
$pagesPublishBranch = [string]$state.pagesPublishBranch

$config = [ordered]@{
  schemaVersion = 1
  generatedAt = (Get-Date).ToUniversalTime().ToString('o')
  projectType = $projectType
  targetPath = $targetPath
  projectName = $projectName
  sourceRepo = $sourceRepo
  mainBranch = $mainBranch
  devBranch = $devBranch
  devCname = $devCname
  prodCname = $prodCname
  devTargetRepo = $devTargetRepo
  publishTokenSecretName = $publishTokenSecretName
  publishRepoSecretName = $publishRepoSecretName
  releaseNotesPath = $releaseNotesPath
  publishDir = $publishDir
  pagesPublishBranch = $pagesPublishBranch
  profiles = [ordered]@{
    singleRepoPages = $singleRepo
    dualRepoDevDeployment = $dualRepo
    tagDrivenRelease = $true
  }
}

Show-Step -Number 7 -Title 'Final Confirmation' -Description 'Approve generation to run bootstrap, token replacement, validation, and cleanup. Choose No to cancel and start over. If the repo is empty, the setup will create a README and an initial commit before creating the prod and dev branches.'
$finalSummary = [ordered]@{
  targetPath = $targetPath
  projectType = $projectType
  projectName = $projectName
  sourceRepo = $sourceRepo
  mainBranch = $mainBranch
  devBranch = $devBranch
  singleRepoPages = $singleRepo
  dualRepoDevDeployment = $dualRepo
  devCname = $devCname
  prodCname = $prodCname
  releaseNotesPath = $releaseNotesPath
  publishDir = $publishDir
  pagesPublishBranch = $pagesPublishBranch
}

if ($dualRepo) {
  $finalSummary.devTargetRepo = $devTargetRepo
  $finalSummary.publishTokenSecretName = $publishTokenSecretName
  $finalSummary.publishRepoSecretName = $publishRepoSecretName
}

Show-ConfigSummary -SummaryMap $finalSummary

if ($dualRepo) {
  Show-ConfigSummary -SummaryMap ([ordered]@{
    devTargetRepo = $devTargetRepo
    publishTokenSecretName = $publishTokenSecretName
    publishRepoSecretName = $publishRepoSecretName
  })
}

$confirmed = Get-YesNoInput -Label 'Proceed with bootstrap/configure/validate, or cancel and restart?' -DefaultYes $true
if (-not $confirmed) {
  Write-Host 'Wizard cancelled. No changes were made.' -ForegroundColor Yellow
  exit 1
}

Show-Step -Number 8 -Title 'Repository Setup' -Description 'Ensure the repository has a README and matching prod/dev branches before generation continues.'
if (-not (Test-GitRepository -RepoPath $targetPath)) {
  throw "Target path is not a git repository: $targetPath"
}

if (Test-GitBranchExists -RepoPath $targetPath -BranchName $mainBranch) {
  Invoke-GitCommand -RepoPath $targetPath -Arguments @('checkout', $mainBranch) -WhatIf:$WhatIf
}
else {
  Invoke-GitCommand -RepoPath $targetPath -Arguments @('checkout', '-b', $mainBranch) -WhatIf:$WhatIf
}

$readmePath = Join-Path $targetPath 'README.md'
$readmeCreated = $false
if (-not (Test-Path -LiteralPath $readmePath)) {
  $readmeContent = @(
    ('# ' + $projectName)
    ''
  ) -join "`r`n"

  if ($WhatIf) {
    Write-Host "[WhatIf] Would create README: $readmePath" -ForegroundColor Yellow
  }
  else {
    Set-Content -LiteralPath $readmePath -Value $readmeContent -Encoding utf8
    Write-Host "Created README: $readmePath" -ForegroundColor Green
  }

  $readmeCreated = $true
}

if (-not (Test-GitHasCommit -RepoPath $targetPath)) {
  Invoke-GitCommand -RepoPath $targetPath -Arguments @('add', 'README.md') -WhatIf:$WhatIf
  if (-not $WhatIf) {
    $commitArgs = @('-c', 'user.name=KAP Wizard', '-c', 'user.email=wizard@localhost', 'commit', '-m', 'Initial commit')
    Invoke-GitCommand -RepoPath $targetPath -Arguments $commitArgs
  }
}
elseif ($readmeCreated) {
  Invoke-GitCommand -RepoPath $targetPath -Arguments @('add', 'README.md') -WhatIf:$WhatIf
  if (-not $WhatIf) {
    $commitArgs = @('-c', 'user.name=KAP Wizard', '-c', 'user.email=wizard@localhost', 'commit', '-m', 'chore: add README')
    Invoke-GitCommand -RepoPath $targetPath -Arguments $commitArgs
  }
}

if (Test-GitBranchExists -RepoPath $targetPath -BranchName $devBranch) {
  Invoke-GitCommand -RepoPath $targetPath -Arguments @('checkout', $devBranch) -WhatIf:$WhatIf
}
else {
  Invoke-GitCommand -RepoPath $targetPath -Arguments @('checkout', '-b', $devBranch, $mainBranch) -WhatIf:$WhatIf
}

Show-Step -Number 9 -Title 'Generate Project' -Description 'Creating files from templates, replacing tokens, and validating output.'
$configPath = Join-Path $targetPath '.architecture\project-init.config.json'
Write-ConfigFile -Path $configPath -Data $config -WhatIf:$WhatIf

& (Join-Path $ciCdScriptRoot 'bootstrap-cicd.ps1') -ConfigPath $configPath -Force:$Force -WhatIf:$WhatIf
& (Join-Path $ciCdScriptRoot 'configure-cicd.ps1') -ConfigPath $configPath -WhatIf:$WhatIf
& (Join-Path $ciCdScriptRoot 'validate-cicd.ps1') -ConfigPath $configPath

$reportPath = Join-Path $targetPath '.architecture\project-init.report.md'
$report = @()
$report += '# Project Init Report'
$report += ''
$report += ('GeneratedAt: ' + (Get-Date).ToUniversalTime().ToString('u'))
$report += ('ProjectType: ' + $projectType)
$report += ('TargetPath: ' + $targetPath)
$report += ('Profiles: singleRepoPages=' + $singleRepo + '; dualRepoDevDeployment=' + $dualRepo + '; tagDrivenRelease=true')
$report += ''
$report += '## Manual Next Steps'
$report += '1. Configure GitHub repository secrets (names only were captured in config).'
if ($dualRepo) {
  $report += ('2. Set secret {0} to a PAT that can push to {1}; include Contents: Read and write.' -f $publishTokenSecretName, $devTargetRepo)
  $report += ('3. Set secret {0} to this target repo value: {1}.' -f $publishRepoSecretName, $devTargetRepo)
  $report += '4. If the repo is in an organization, ensure token SSO/organization authorization is completed.'
  $report += '5. Verify domain/DNS for dev/prod CNAME values.'
  $report += '6. Run first dev deployment and first tag release dry run.'
}
else {
  $report += '2. Verify domain/DNS for dev/prod CNAME values.'
  $report += '3. Run first dev deployment and first tag release dry run.'
}

if ($WhatIf) {
  Write-Host "[WhatIf] Would write report: $reportPath" -ForegroundColor Yellow
}
else {
  Set-Content -LiteralPath $reportPath -Value ($report -join "`r`n") -Encoding utf8
  Write-Host "Wrote report: $reportPath" -ForegroundColor Green
}

Show-Step -Number 10 -Title 'Seed Publish Output' -Description 'Ensure a starter docs/index.html exists so the first dev publish has visible content.'
$docsPath = Join-Path $targetPath 'docs'
$docsIndexPath = Join-Path $docsPath 'index.html'

if (-not (Test-Path -LiteralPath $docsIndexPath)) {
  $helloWorldHtml = @(
    '<!doctype html>',
    '<html lang="en">',
    '<head>',
    '  <meta charset="utf-8" />',
    '  <meta name="viewport" content="width=device-width, initial-scale=1" />',
    '  <title>Hello from KAP</title>',
    '</head>',
    '<body>',
    '  <h1>Hello, world!</h1>',
    '  <p>Your project setup is complete and ready to publish.</p>',
    '</body>',
    '</html>'
  ) -join "`r`n"

  if ($WhatIf) {
    Write-Host "[WhatIf] Would create starter page: $docsIndexPath" -ForegroundColor Yellow
  }
  else {
    if (-not (Test-Path -LiteralPath $docsPath)) {
      New-Item -ItemType Directory -Path $docsPath -Force | Out-Null
    }
    Set-Content -LiteralPath $docsIndexPath -Value $helloWorldHtml -Encoding utf8
    Write-Host "Created starter page: $docsIndexPath" -ForegroundColor Green
  }
}
else {
  Write-Host "Starter page already exists: $docsIndexPath" -ForegroundColor Gray
}

$cleanupArtifacts = @(
  'new-project-wizard.ps1',
  'greenfield-wizard-spec.md',
  'github-pages-static-spa',
  '.architecture'
)

$resultPayload = [pscustomobject]@{
  PayloadType = 'ProjectWizardResult'
  ProjectType = $projectType
  CleanupArtifacts = $cleanupArtifacts
  SelfDeletePath = ''
}

Write-ResultPayload -Path $ResultPath -Payload $resultPayload
