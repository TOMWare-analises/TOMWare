#Requires -Version 5.1
<#
.SYNOPSIS
    Check that this Windows checkout can start the hybrid orchestrator.

.DESCRIPTION
    Looks for the files the first run needs: the orchestrator, Intel Pin,
    TOMWare.dll, and EvasiveMalwareSim.exe. Optionally reports the PE
    architecture of one sample and whether the matching pintool DLL is present.
    This script does not run Pin and does not execute a sample.

.PARAMETER Sample
    Optional path to a PE. An x86 sample also requires TOMWare32.dll.

.EXAMPLE
    .\scripts\Test-FrameworkReady.ps1

.EXAMPLE
    .\scripts\Test-FrameworkReady.ps1 -Sample .\samples\benign\FAEC71CBEC895076A56FEF148474EF9E32DEC8B4FB13DB771A71CB205BE2665F.exe
#>
[CmdletBinding()]
param(
    [string]$Sample = ""
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

function Test-Required([string]$RelativePath) {
    $ok = Test-Path -LiteralPath $RelativePath
    $mark = if ($ok) { "OK  " } else { "MISSING" }
    Write-Host ("  [{0}] {1}" -f $mark, $RelativePath)
    return $ok
}

function Get-PeArch([string]$Path) {
    $bytes = [System.IO.File]::ReadAllBytes((Resolve-Path -LiteralPath $Path))
    if ($bytes.Length -lt 64) { return "unknown" }
    $pe = [BitConverter]::ToInt32($bytes, 0x3C)
    if ($pe -lt 0 -or ($pe + 6) -gt $bytes.Length) { return "unknown" }
    $machine = [BitConverter]::ToUInt16($bytes, $pe + 4)
    switch ($machine) {
        0x014c { return "x86" }
        0x8664 { return "x64" }
        default { return ("unknown-0x{0:X4}" -f $machine) }
    }
}

Write-Host "TOMWare.M framework preflight"
Write-Host "Repository root: $root"
Write-Host ""

$pythonOk = $false
$py = Get-Command py -ErrorAction SilentlyContinue
if ($py) {
    & py -3 --version
    $pythonOk = ($LASTEXITCODE -eq 0)
} else {
    $python = Get-Command python -ErrorAction SilentlyContinue
    if ($python) {
        & python --version
        $pythonOk = ($LASTEXITCODE -eq 0)
    }
}
if ($pythonOk) {
    Write-Host "  [OK  ] Python 3"
} else {
    Write-Host "  [MISSING] Python 3 (py -3 or python)"
}

Write-Host ""
Write-Host "Required files:"
$required = @(
    ".\framework\tomware_orchestrator.py",
    ".\framework\tomware_static_triage.py",
    ".\pin\pin.exe",
    ".\x64\Release\TOMWare.dll",
    ".\experiment\apps\oracles\EvasiveMalwareSim.exe"
)
$missing = -not $pythonOk
foreach ($path in $required) {
    if (-not (Test-Required $path)) { $missing = $true }
}

$dll32 = Test-Path -LiteralPath ".\x86\Release\TOMWare32.dll"
Write-Host ("  [{0}] .\x86\Release\TOMWare32.dll (required only for an x86 sample)" -f $(if ($dll32) { "OK  " } else { "note" }))

if ($Sample) {
    Write-Host ""
    if (-not (Test-Path -LiteralPath $Sample)) {
        Write-Host "  [MISSING] sample $Sample"
        $missing = $true
    } else {
        $arch = Get-PeArch $Sample
        Write-Host "  [OK  ] sample $Sample"
        Write-Host "         PE architecture: $arch"
        if ($arch -eq "x86" -and -not $dll32) {
            Write-Host "  [MISSING] this sample is x86, so build step 5 and place x86\Release\TOMWare32.dll"
            $missing = $true
        }
    }
}

Write-Host ""
if ($missing) {
    Write-Host "Preflight failed. Follow README.md, How to run the framework, steps 2 through 7."
    Write-Host "Pin, the DLLs, and EvasiveMalwareSim.exe are not stored in git."
    exit 1
}

Write-Host "Preflight passed. First run:"
Write-Host '  py -3 .\framework\tomware_orchestrator.py --sample .\experiment\apps\oracles\EvasiveMalwareSim.exe --sample-args="--profile packer" --pin .\pin\pin.exe --tomware-dll .\x64\Release\TOMWare.dll --out-dir .\hybrid_results'
exit 0
