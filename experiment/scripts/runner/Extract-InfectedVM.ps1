#Requires -Version 5.1
<#
.SYNOPSIS
  Extract and prepare infected samples for execution only on the isolated VM.
#>
[CmdletBinding()]
param(
    [string]$RepoRoot = "C:\TOMWare"
)

$ErrorActionPreference = "Stop"

$sevenZip = "C:\Program Files\7-Zip\7z.exe"
if (-not (Test-Path $sevenZip)) {
    throw "7-Zip not found at $sevenZip. Install 7-Zip on the VM."
}

$srcDir = Join-Path $RepoRoot "samples\infected"
$dstDir = Join-Path $RepoRoot "malwares\infected"

if (-not (Test-Path $srcDir)) {
    throw "Source directory not found: $srcDir"
}

New-Item -ItemType Directory -Force -Path $dstDir | Out-Null

# 1. Add a Defender exclusion on the VM
try {
    Add-MpPreference -ExclusionPath $dstDir -ErrorAction SilentlyContinue
    Write-Host "Defender exclusion configured for: $dstDir" -ForegroundColor Green
} catch {}

# 2. Extract the main zip files
$zips = Get-ChildItem -Path $srcDir -Filter "*.zip"
Write-Host "Extracting $($zips.Count) zip files to $dstDir..." -ForegroundColor Cyan

foreach ($z in $zips) {
    & $sevenZip x $z.FullName "-o$dstDir" -pinfected -y | Out-Null
}

# 3. Extract nested zips if any
$nestedZips = Get-ChildItem -Path $dstDir -Filter "*.zip"
if ($nestedZips.Count -gt 0) {
    Write-Host "Extracting $($nestedZips.Count) nested zips..." -ForegroundColor Cyan
    foreach ($nz in $nestedZips) {
        & $sevenZip x $nz.FullName "-o$dstDir" -pinfected -y | Out-Null
        Remove-Item $nz.FullName -Force -ErrorAction SilentlyContinue
    }
}

# 4. Rename executables to <SHA256>.exe if they are not already
$exes = Get-ChildItem -Path $dstDir -Filter "*.exe"
foreach ($e in $exes) {
    if ($e.BaseName -notmatch '^[0-9a-fA-F]{64}$') {
        $hash = (Get-FileHash -Path $e.FullName -Algorithm SHA256).Hash.ToLower()
        $target = Join-Path $dstDir "$hash.exe"
        if (-not (Test-Path $target)) {
            Rename-Item -Path $e.FullName -NewName "$hash.exe" -Force
            Write-Host "Renomeado $($e.Name) -> $hash.exe" -ForegroundColor Green
        } else {
            Remove-Item $e.FullName -Force -ErrorAction SilentlyContinue
        }
    }
}

# 5. Remove non-executable helper files (.doc, .msi, .txt, etc.) from malwares/infected
Get-ChildItem -Path $dstDir -File | Where-Object { $_.Extension -ne '.exe' } | Remove-Item -Force -ErrorAction SilentlyContinue

$finalExes = Get-ChildItem -Path $dstDir -Filter "*.exe"
Write-Host "`n=== Concluido com sucesso! ===" -ForegroundColor Green
Write-Host "Ready samples in $dstDir : $($finalExes.Count)" -ForegroundColor Green
$finalExes | Select-Object Name, Length | Format-Table -AutoSize
