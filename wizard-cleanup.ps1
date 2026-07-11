[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$TargetPath,
  [string[]]$CleanupArtifacts = @(),
  [string]$SelfDeletePath = '',
  [switch]$WhatIf
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$targetRoot = [IO.Path]::GetFullPath($TargetPath)

function Resolve-CleanupPath {
  param(
    [Parameter(Mandatory = $true)]
    [string]$BasePath,
    [Parameter(Mandatory = $true)]
    [string]$InputPath
  )

  if ([IO.Path]::IsPathRooted($InputPath)) {
    return [IO.Path]::GetFullPath($InputPath)
  }

  return [IO.Path]::GetFullPath((Join-Path $BasePath $InputPath))
}

function Test-IsUnderRoot {
  param(
    [Parameter(Mandatory = $true)]
    [string]$RootPath,
    [Parameter(Mandatory = $true)]
    [string]$CandidatePath
  )

  $rootWithSep = $RootPath.TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
  return $CandidatePath.StartsWith($rootWithSep, [System.StringComparison]::OrdinalIgnoreCase)
}

$resolvedSelfDeletePath = ''
if (-not [string]::IsNullOrWhiteSpace($SelfDeletePath)) {
  $resolvedSelfDeletePath = Resolve-CleanupPath -BasePath $targetRoot -InputPath $SelfDeletePath
}

foreach ($artifact in $CleanupArtifacts) {
  if ([string]::IsNullOrWhiteSpace($artifact)) {
    continue
  }

  $resolvedPath = Resolve-CleanupPath -BasePath $targetRoot -InputPath $artifact
  if (-not (Test-IsUnderRoot -RootPath $targetRoot -CandidatePath $resolvedPath)) {
    throw "Refusing to clean path outside target root: $resolvedPath"
  }

  if ($resolvedPath -eq $targetRoot) {
    throw "Refusing to clean target root path: $resolvedPath"
  }

  if (-not (Test-Path -LiteralPath $resolvedPath)) {
    continue
  }

  if ($WhatIf) {
    Write-Host "[WhatIf] Would remove setup artifact: $resolvedPath" -ForegroundColor Yellow
    continue
  }

  if (-not [string]::IsNullOrWhiteSpace($resolvedSelfDeletePath) -and $resolvedPath -eq $resolvedSelfDeletePath) {
    continue
  }

  Remove-Item -LiteralPath $resolvedPath -Recurse -Force
  Write-Host "Removed setup artifact: $resolvedPath" -ForegroundColor Green
}

if (-not $WhatIf -and -not [string]::IsNullOrWhiteSpace($resolvedSelfDeletePath)) {
  if (-not (Test-IsUnderRoot -RootPath $targetRoot -CandidatePath $resolvedSelfDeletePath)) {
    throw "Refusing to self-delete path outside target root: $resolvedSelfDeletePath"
  }

  if (Test-Path -LiteralPath $resolvedSelfDeletePath) {
    $escaped = $resolvedSelfDeletePath.Replace('"', '""')
    $deleteCmd = "ping 127.0.0.1 -n 2 > nul & del /f /q `"$escaped`""
    Start-Process -FilePath 'cmd.exe' -ArgumentList '/c', $deleteCmd -WindowStyle Hidden
    Write-Host "Scheduled setup artifact removal: $resolvedSelfDeletePath" -ForegroundColor Green
  }
}
