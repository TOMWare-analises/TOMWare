#Requires -Version 5.1
<#
.SYNOPSIS
    Build the TOMWare pintool DLLs and the first-test oracles on Windows.

.DESCRIPTION
    Finds MSBuild with vswhere, builds TOMWare.sln as Release x64, and, when
    -IncludeX86 is set, builds Release Win32 and copies the DLL to
    x86\Release\TOMWare32.dll.

    Oracle compilation needs cl.exe. Run this script from the x64 Native Tools
    Command Prompt for VS 2022, or pass -SkipOracles and compile the oracles
    with the commands in README.md step 6.

    Intel Pin must already be unpacked into pin\, because the Visual Studio
    project includes the Pin headers.

.PARAMETER IncludeX86
    Also build the 32-bit pintool and EvasiveMalwareSim32.exe.

.PARAMETER SkipOracles
    Build only the pintool DLLs.

.EXAMPLE
    .\scripts\Build-Framework.ps1

.EXAMPLE
    .\scripts\Build-Framework.ps1 -IncludeX86
#>
[CmdletBinding()]
param(
    [switch]$IncludeX86,
    [switch]$SkipOracles
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

if (-not (Test-Path -LiteralPath ".\pin\pin.exe")) {
    throw "pin\pin.exe was not found. Unpack Intel Pin 3.28 into pin\ before building. The project includes those headers."
}

$vswhere = Join-Path ${env:ProgramFiles(x86)} "Microsoft Visual Studio\Installer\vswhere.exe"
if (-not (Test-Path -LiteralPath $vswhere)) {
    throw "vswhere.exe was not found. Install Visual Studio 2019 or 2022 with the MSVC v142 toolset."
}

$msbuild = & $vswhere -latest -requires Microsoft.Component.MSBuild -find "MSBuild\**\Bin\MSBuild.exe" | Select-Object -First 1
if (-not $msbuild) {
    throw "MSBuild.exe was not found. Install the Visual Studio MSBuild workload."
}

Write-Host "MSBuild: $msbuild"
Write-Host "Building TOMWare Release|x64"
& $msbuild ".\TOMWare.sln" /p:Configuration=Release /p:Platform=x64 /m
if ($LASTEXITCODE -ne 0) { throw "Release|x64 build failed with exit code $LASTEXITCODE" }
if (-not (Test-Path -LiteralPath ".\x64\Release\TOMWare.dll")) {
    throw "Build finished, but x64\Release\TOMWare.dll was not created."
}
Write-Host "Wrote x64\Release\TOMWare.dll"

if ($IncludeX86) {
    Write-Host "Building TOMWare Release|x86"
    & $msbuild ".\TOMWare.sln" /p:Configuration=Release /p:Platform=x86 /m
    if ($LASTEXITCODE -ne 0) { throw "Release|x86 build failed with exit code $LASTEXITCODE" }
    if (-not (Test-Path -LiteralPath ".\Win32\Release\TOMWare.dll")) {
        throw "Win32 build finished, but Win32\Release\TOMWare.dll was not created."
    }
    New-Item -ItemType Directory -Force -Path ".\x86\Release" | Out-Null
    Copy-Item -LiteralPath ".\Win32\Release\TOMWare.dll" -Destination ".\x86\Release\TOMWare32.dll" -Force
    Write-Host "Wrote x86\Release\TOMWare32.dll"
}

if ($SkipOracles) {
    Write-Host "Skipped oracle compilation."
    exit 0
}

$cl = Get-Command cl.exe -ErrorAction SilentlyContinue
if (-not $cl) {
    Write-Host ""
    Write-Host "The pintool DLL is built. cl.exe is not on this prompt, so the oracles were not compiled."
    Write-Host "Open the x64 Native Tools Command Prompt for VS 2022, go to this repository, and run:"
    Write-Host '  cl /O2 /MD /Oi- /EHsc /W3 /nologo experiment\apps\src\EvasiveMalwareSim\EvasiveMalwareSim.cpp /Fe:experiment\apps\oracles\EvasiveMalwareSim.exe /link psapi.lib winmm.lib advapi32.lib iphlpapi.lib'
    Write-Host '  cl /O2 /MD /Oi- /EHsc /W3 /nologo experiment\apps\src\TestTaxonomySuite\TestTaxonomySuite.cpp /Fe:experiment\apps\oracles\TestTaxonomySuite.exe /link psapi.lib winmm.lib'
    if ($IncludeX86) {
        Write-Host "Then open the x86 Native Tools Command Prompt and build EvasiveMalwareSim32.exe as README step 10 describes."
    }
    exit 0
}

New-Item -ItemType Directory -Force -Path ".\experiment\apps\oracles" | Out-Null
Write-Host "Compiling EvasiveMalwareSim.exe"
& cl.exe /O2 /MD /Oi- /EHsc /W3 /nologo "experiment\apps\src\EvasiveMalwareSim\EvasiveMalwareSim.cpp" /Fe:experiment\apps\oracles\EvasiveMalwareSim.exe /link psapi.lib winmm.lib advapi32.lib iphlpapi.lib
if ($LASTEXITCODE -ne 0) { throw "EvasiveMalwareSim.exe build failed with exit code $LASTEXITCODE" }

Write-Host "Compiling TestTaxonomySuite.exe"
& cl.exe /O2 /MD /Oi- /EHsc /W3 /nologo "experiment\apps\src\TestTaxonomySuite\TestTaxonomySuite.cpp" /Fe:experiment\apps\oracles\TestTaxonomySuite.exe /link psapi.lib winmm.lib
if ($LASTEXITCODE -ne 0) { throw "TestTaxonomySuite.exe build failed with exit code $LASTEXITCODE" }

if ($IncludeX86) {
    Write-Host "EvasiveMalwareSim32.exe still needs the x86 Native Tools prompt. See README step 10."
}

Write-Host "Build finished. Next: .\scripts\Test-FrameworkReady.ps1"
exit 0
