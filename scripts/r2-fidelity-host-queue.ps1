#Requires -Version 5.1
<#
.SYNOPSIS
  Host helper: zero-share checklist + (optional) vmrun automation.

.DESCRIPTION
  Default MANUAL flow (safer, no share while malware runs):
    guest 1 sample -> you copy the CSV -> restore snapshot -> return the CSV -> repeat

  If you have VMware Workstation + vmrun + guest credentials, use -UseVmrun.

.EXAMPLE
  # Only prints the checklist and checks the CSV on the host
  .\scripts\r2-fidelity-host-queue.ps1 -Mode Expanded

  # With vmrun (fill in VmxPath / user / password)
  .\scripts\r2-fidelity-host-queue.ps1 -Mode Expanded -UseVmrun `
    -VmxPath "D:\VMs\Win10-tomware\Win10-tomware.vmx" `
    -SnapshotName "pre-r2-fidelity-safe" `
    -GuestUser "user" -GuestPassword "****"
#>
[CmdletBinding()]
param(
    [ValidateSet("Subset66", "Expanded")]
    [string]$Mode = "Expanded",
    [string]$HostEvidenceRoot = "",
    [switch]$UseVmrun,
    [string]$VmxPath = "",
    [string]$SnapshotName = "pre-r2-fidelity-safe",
    [string]$GuestUser = "",
    [string]$GuestPassword = "",
    [string]$VmrunExe = "",
    [int]$TimeoutSeconds = 60,
    [int]$MaxSamples = 20
)

$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
if (-not $HostEvidenceRoot) {
    $HostEvidenceRoot = Join-Path (Split-Path -Parent $repo) "evidencias_VM_R2"
}

$tag = if ($Mode -eq "Subset66") { "behavioral_fidelity" } else { "behavioral_fidelity_expanded" }
$hostDir = Join-Path $HostEvidenceRoot $tag
New-Item -ItemType Directory -Force -Path $hostDir | Out-Null
$hostCsv = Join-Path $hostDir "fidelity_results.csv"
$guestCsv = "C:\TOMWare\experiment\apps\local\r2\$tag\fidelity_results.csv"
$guestCsvLegacy = "C:\TOMWare\Resultados\evidencias_VM_R2\$tag\fidelity_results.csv"
$guestScript = "C:\TOMWare\scripts\r2-fidelity-one-sample-noshares.ps1"

function Get-CompleteCount([string]$CsvPath) {
    if (-not (Test-Path $CsvPath)) { return 0 }
    $data = @(Import-Csv $CsvPath)
    $by = @{}
    foreach ($r in $data) {
        $k = ([string]$r.Sha8).ToLowerInvariant()
        if (-not $by.ContainsKey($k)) { $by[$k] = New-Object 'System.Collections.Generic.HashSet[string]' }
        [void]$by[$k].Add([string]$r.Level)
    }
    $need = @("native", "pin_empty", "pin_fidelity", "tomware_disabled", "tomware_do")
    $n = 0
    foreach ($k in $by.Keys) {
        $ok = $true
        foreach ($lv in $need) { if (-not $by[$k].Contains($lv)) { $ok = $false; break } }
        if ($ok) { $n++ }
    }
    return $n
}

$target = if ($Mode -eq "Subset66") { 3 } else { 14 }
$done = Get-CompleteCount $hostCsv

Write-Host @"

============================================================
 R2-6 ZERO-SHARE queue (host)
 Mode=$Mode | complete_on_host=$done / target~$target
 Host CSV: $hostCsv
============================================================

GOLDEN RULE
  Shared Folders = DISABLED while malware runs
  Guest network = OFF
  Snap = $SnapshotName

MANUAL CYCLE (recommended)
  A) On the VM (already on the clean snapshot, CSV restored if present):
       cd C:\TOMWare
       .\scripts\r2-fidelity-one-sample-noshares.ps1 -Mode $Mode -TimeoutSeconds $TimeoutSeconds

  B) When READY_FOR_HOST appears:
       - Drag ONLY fidelity_results.csv from the VM to:
         $hostDir\
       - Do NOT drag .exe files / sample folders

  C) VMware -> Snapshot -> Restore '$SnapshotName'
       (guest returns clean; share stays off)

  D) Drag the CSV from the host BACK to:
       $guestCsv
       (create the folder if needed)

  E) Repeat A-D until complete_on_host >= target
     Subset66 target: 3 SHA | Expanded target: 14 SHA

"@ -ForegroundColor Cyan

if (-not $UseVmrun) {
    Write-Host "Manual mode is active (no vmrun). Follow the cycle above." -ForegroundColor Green
    Write-Host ("Current host progress: {0} SHA with a 5/5 matrix" -f $done) -ForegroundColor Yellow
    return
}

function Find-Vmrun {
    param([string]$Hint)
    if ($Hint -and (Test-Path $Hint)) { return $Hint }
    $cands = @(
        "${env:ProgramFiles(x86)}\VMware\VMware Workstation\vmrun.exe",
        "${env:ProgramFiles}\VMware\VMware Workstation\vmrun.exe"
    )
    foreach ($c in $cands) { if (Test-Path $c) { return $c } }
    $cmd = Get-Command vmrun.exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    throw "vmrun.exe not found. Install VMware Workstation or use manual mode."
}

if (-not $VmxPath) { throw "-VmxPath is required with -UseVmrun" }
if (-not (Test-Path $VmxPath)) { throw "VMX not found: $VmxPath" }
if (-not $GuestUser -or -not $GuestPassword) { throw "-GuestUser/-GuestPassword are required with -UseVmrun" }

$vmrun = Find-Vmrun -Hint $VmrunExe
Write-Host "Using vmrun: $vmrun" -ForegroundColor DarkGray

function Invoke-Vmrun([string[]]$Args) {
    & $vmrun @Args
    if ($LASTEXITCODE -ne 0) { throw "vmrun failed ($LASTEXITCODE): $($Args -join ' ')" }
}

for ($i = 1; $i -le $MaxSamples; $i++) {
    $done = Get-CompleteCount $hostCsv
    Write-Host ("--- cycle {0}/{1} | complete={2} ---" -f $i, $MaxSamples, $done) -ForegroundColor Cyan
    if ($done -ge $target) {
        Write-Host "Host queue complete ($done/$target)." -ForegroundColor Green
        break
    }

    Write-Host "Revert snapshot + start..." -ForegroundColor DarkGray
    Invoke-Vmrun @("-T", "ws", "revertToSnapshot", $VmxPath, $SnapshotName)
    Invoke-Vmrun @("-T", "ws", "start", $VmxPath, "gui")
    Start-Sleep -Seconds 25

    # Push latest host CSV into guest (resume state)
    if (Test-Path $hostCsv) {
        Write-Host "Push CSV host -> guest..." -ForegroundColor DarkGray
        Invoke-Vmrun @("-T", "ws", "-gu", $GuestUser, "-gp", $GuestPassword,
            "createDirectoryInGuest", $VmxPath, (Split-Path -Parent $guestCsv))
        Invoke-Vmrun @("-T", "ws", "-gu", $GuestUser, "-gp", $GuestPassword,
            "copyFileFromHostToGuest", $VmxPath, $hostCsv, $guestCsv)
    }

    Write-Host "Run one sample in guest (NO share)..." -ForegroundColor DarkGray
    $cmd = "powershell.exe"
    $args = "-NoProfile -ExecutionPolicy Bypass -File `"$guestScript`" -Mode $Mode -TimeoutSeconds $TimeoutSeconds"
    Invoke-Vmrun @("-T", "ws", "-gu", $GuestUser, "-gp", $GuestPassword,
        "runProgramInGuest", $VmxPath, $cmd, $args)

    Write-Host "Pull CSV guest -> host..." -ForegroundColor DarkGray
    $tmp = Join-Path $hostDir ("_pull_{0}.csv" -f (Get-Date -Format "yyyyMMdd_HHmmss"))
    Invoke-Vmrun @("-T", "ws", "-gu", $GuestUser, "-gp", $GuestPassword,
        "copyFileFromGuestToHost", $VmxPath, $guestCsv, $tmp)
    Copy-Item $tmp $hostCsv -Force

    # Optional: power off before next revert (cleaner)
    try { Invoke-Vmrun @("-T", "ws", "stop", $VmxPath, "hard") } catch {}
}

Write-Host ("Done. Host CSV: {0} | complete={1}" -f $hostCsv, (Get-CompleteCount $hostCsv)) -ForegroundColor Green
