<#
.SYNOPSIS
    Windows Health & Maintenance Toolkit (Windows 10 & 11)
.DESCRIPTION
    A safe, transparent, open-source PowerShell toolkit using ONLY official built-in
    Windows utilities to inspect hardware health (SSD SMART & Battery), clean safe
    temporary files, repair Windows system files (DISM & SFC), scan NTFS drives,
    and optimize SSDs (TRIM).
.NOTES
    Author      : Mohammed Khrees
    Compatible  : Windows 10 & Windows 11 (PowerShell 5.1 & PowerShell 7+)
    License     : MIT
    Safety      : Uses official Windows tools only. Never touches personal files.
#>

[CmdletBinding()]
param(
    [switch]$SkipPrompts
)

# ============================================================================
# 1. REQUIRE ADMINISTRATOR PRIVILEGES
# ============================================================================
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)

if (-not $isAdmin) {
    Write-Host ""
    Write-Host "  [!] Administrator privileges are required." -ForegroundColor Red
    Write-Host "  Please right-click PowerShell -> 'Run as administrator' and try again." -ForegroundColor Yellow
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}

# ============================================================================
# 2. DISABLE CONSOLE QUICKEDIT MODE (Prevents accidental freeze on click!)
# ============================================================================
try {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class ConsoleQuickEdit {
    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern IntPtr GetStdHandle(int nStdHandle);
    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool GetConsoleMode(IntPtr hConsoleHandle, out uint lpMode);
    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool SetConsoleMode(IntPtr hConsoleHandle, uint dwMode);

    public static void Disable() {
        IntPtr handle = GetStdHandle(-10); // STD_INPUT_HANDLE
        uint mode;
        if (GetConsoleMode(handle, out mode)) {
            mode &= ~0x0040u; // Clear ENABLE_QUICK_EDIT_MODE
            mode |= 0x0080u;  // Set ENABLE_EXTENDED_FLAGS
            SetConsoleMode(handle, mode);
        }
    }
}
"@ -ErrorAction SilentlyContinue
    [ConsoleQuickEdit]::Disable()
} catch {
    # Safe to ignore in non-standard terminals
}

# ============================================================================
# HELPER FUNCTIONS
# ============================================================================
function Write-Banner {
    Clear-Host
    Write-Host "======================================================================" -ForegroundColor Cyan
    Write-Host "         WINDOWS HEALTH & MAINTENANCE TOOLKIT (Win 10 / 11)           " -ForegroundColor White
    Write-Host "             Created by Mohammed Khrees | Open-Source                 " -ForegroundColor Yellow
    Write-Host "   100% Official Built-in Tools | Safe | Open-Source | No Bloatware   " -ForegroundColor DarkCyan
    Write-Host "======================================================================" -ForegroundColor Cyan
    Write-Host ""
}

function Write-Section([string]$Step, [string]$Title) {
    Write-Host ""
    Write-Host "----------------------------------------------------------------------" -ForegroundColor DarkGray
    Write-Host " [$Step] $Title" -ForegroundColor Cyan
    Write-Host "----------------------------------------------------------------------" -ForegroundColor DarkGray
}

function Ask-YesNo([string]$Question, [bool]$DefaultNo = $true) {
    if ($SkipPrompts) { return (-not $DefaultNo) }
    $hint = if ($DefaultNo) { "[y/N]" } else { "[Y/n]" }
    $ans = Read-Host "  $Question $hint"
    if ([string]::IsNullOrWhiteSpace($ans)) { return (-not $DefaultNo) }
    return ($ans.Trim().ToLower() -in @('y', 'yes'))
}

function Get-DriveFreeGB([string]$DriveLetter) {
    $disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='${DriveLetter}:'" -ErrorAction SilentlyContinue
    if ($disk) { return [math]::Round($disk.FreeSpace / 1GB, 2) }
    return 0
}

# Start transcript log on Desktop for easy review
$logPath = Join-Path $env:USERPROFILE "Desktop\Windows-Health-Report.txt"
try { Start-Transcript -Path $logPath -Force -ErrorAction SilentlyContinue | Out-Null } catch {}

Write-Banner
$startTime = Get-Date
$freeCBefore = Get-DriveFreeGB "C"
Write-Host ("  System      : {0}" -f (Get-CimInstance Win32_OperatingSystem).Caption) -ForegroundColor Gray
Write-Host ("  C: Free Now : {0:N2} GB" -f $freeCBefore) -ForegroundColor Gray
Write-Host ("  Log File    : {0}" -f $logPath) -ForegroundColor Gray

# ============================================================================
# STEP 1: HARDWARE HEALTH DIAGNOSTICS (SSD SMART + BATTERY)
# ============================================================================
Write-Section "1/6" "Hardware Health Check (Storage SMART & Battery)"

Write-Host "  >> Storage Drives:" -ForegroundColor Yellow
Get-PhysicalDisk | ForEach-Object {
    $rel = $_ | Get-StorageReliabilityCounter -ErrorAction SilentlyContinue
    [PSCustomObject]@{
        Disk        = $_.FriendlyName
        Type        = $_.MediaType
        Health      = $_.HealthStatus
        TempC       = if ($null -ne $rel.Temperature) { "$($rel.Temperature) C" } else { "N/A" }
        WearPct     = if ($null -ne $rel.Wear) { "$($rel.Wear)%" } else { "N/A" }
        ReadErr     = $rel.ReadErrorsTotal
        WriteErr    = $rel.WriteErrorsTotal
        PowerOnHrs  = $rel.PowerOnHours
    }
} | Format-Table -AutoSize

$battery = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue
if ($battery) {
    Write-Host "  >> Laptop Battery Health:" -ForegroundColor Yellow
    $batXml = Join-Path $env:TEMP "win_health_battery.xml"
    powercfg /batteryreport /xml /output $batXml | Out-Null
    if (Test-Path $batXml) {
        try {
            [xml]$xml = Get-Content $batXml
            foreach ($b in $xml.BatteryReport.Batteries.Battery) {
                $design = [double]$b.DesignCapacity
                $full   = [double]$b.FullChargeCapacity
                $pct    = if ($design -gt 0) { [math]::Round(($full / $design) * 100, 1) } else { 0 }
                $color  = if ($pct -ge 70) { "Green" } elseif ($pct -ge 45) { "Yellow" } else { "Red" }
                Write-Host ("     Battery: {0} | Health: {1}% ({2} / {3} mWh) | Cycles: {4}" -f $b.Id, $pct, $full, $design, $b.CycleCount) -ForegroundColor $color
            }
        } catch {}
        Remove-Item $batXml -Force -ErrorAction SilentlyContinue
    }
} else {
    Write-Host "  >> Battery: Desktop PC detected (no battery)." -ForegroundColor DarkGray
}

# ============================================================================
# STEP 2: SAFE TEMPORARY FILES & DNS CLEANUP
# ============================================================================
Write-Section "2/6" "Safe Temporary Files & Network Cache Cleanup"

$tempTargets = @(
    $env:TEMP,
    "C:\Windows\Temp",
    "C:\Windows\SoftwareDistribution\Download"
)

foreach ($dir in $tempTargets) {
    if (Test-Path $dir) {
        Get-ChildItem -Path $dir -Force -ErrorAction SilentlyContinue | ForEach-Object {
            Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction SilentlyContinue
        }
        Write-Host "  [OK] Cleaned: $dir" -ForegroundColor Green
    }
}

ipconfig /flushdns | Out-Null
Write-Host "  [OK] Flushed DNS resolver cache." -ForegroundColor Green

if (Ask-YesNo "Empty Recycle Bin on all drives?" $true) {
    try {
        Clear-RecycleBin -Force -ErrorAction SilentlyContinue
        Write-Host "  [OK] Recycle Bin emptied." -ForegroundColor Green
    } catch {}
}

# ============================================================================
# STEP 3: ONLINE NTFS FILE SYSTEM SCAN (AUTO-DETECT ALL FIXED DRIVES)
# ============================================================================
Write-Section "3/6" "Online File System Integrity Scan (chkdsk /scan)"

$ntfsDrives = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3 AND FileSystem='NTFS'"
foreach ($drv in $ntfsDrives) {
    $letter = $drv.DeviceID
    Write-Host "  >> Scanning $letter ($($drv.VolumeName))..." -ForegroundColor Yellow
    chkdsk $letter /scan
}

# ============================================================================
# STEP 4: WINDOWS IMAGE (DISM) & SYSTEM FILE CHECKER (SFC)
# ============================================================================
Write-Section "4/6" "Windows System Repair (DISM & SFC)"

Write-Host "  >> Running DISM RestoreHealth (this may take a few minutes)..." -ForegroundColor Yellow
DISM /Online /Cleanup-Image /RestoreHealth

Write-Host "`n  >> Running System File Checker (sfc /scannow)..." -ForegroundColor Yellow
sfc /scannow

# ============================================================================
# STEP 5: SMART STORAGE OPTIMIZATION (SSD TRIM ONLY)
# ============================================================================
Write-Section "5/6" "Smart Storage Optimization (SSD TRIM)"

$ssdDiskNumbers = (Get-PhysicalDisk | Where-Object { $_.MediaType -eq 'SSD' }).DeviceId
$volumes = Get-Volume | Where-Object { $_.DriveLetter -and $_.DriveType -eq 'Fixed' -and $_.FileSystem -eq 'NTFS' }

foreach ($vol in $volumes) {
    $part = Get-Partition -DriveLetter $vol.DriveLetter -ErrorAction SilentlyContinue
    if ($part -and ($ssdDiskNumbers -contains $part.DiskNumber)) {
        Write-Host "  >> Running TRIM on SSD drive $($vol.DriveLetter):..." -ForegroundColor Yellow
        Optimize-Volume -DriveLetter $vol.DriveLetter -ReTrim -Verbose
    } else {
        Write-Host "  >> Skipping TRIM on non-SSD drive $($vol.DriveLetter):." -ForegroundColor DarkGray
    }
}

# ============================================================================
# STEP 6: OPTIONAL HIBERNATION CLEANUP (USER CHOICE)
# ============================================================================
Write-Section "6/6" "Optional Hibernation Space Recovery"

$hiberPath = "C:\hiberfil.sys"
if (Test-Path -LiteralPath $hiberPath) {
    $hiberGB = [math]::Round((Get-Item -LiteralPath $hiberPath -Force).Length / 1GB, 2)
    Write-Host "  Hibernation file (hiberfil.sys) currently uses: $hiberGB GB" -ForegroundColor Yellow
    Write-Host "  Note: Only disable Hibernation if you do NOT use Hibernate mode." -ForegroundColor DarkGray
    if (Ask-YesNo "Disable Hibernation to free $hiberGB GB?" $true) {
        powercfg /h off
        Write-Host "  [OK] Hibernation disabled (~$hiberGB GB freed)." -ForegroundColor Green
    } else {
        Write-Host "  [SKIP] Hibernation kept enabled." -ForegroundColor DarkGray
    }
} else {
    Write-Host "  Hibernation is already disabled (no hiberfil.sys found)." -ForegroundColor Green
}

# ============================================================================
# FINAL SUMMARY
# ============================================================================
$freeCAfter = Get-DriveFreeGB "C"
$freedC = [math]::Round($freeCAfter - $freeCBefore, 2)
$elapsed = (Get-Date) - $startTime

Write-Host ""
Write-Host "======================================================================" -ForegroundColor Green
Write-Host "                     MAINTENANCE COMPLETED!                           " -ForegroundColor White
Write-Host "======================================================================" -ForegroundColor Green
Write-Host ("  Duration     : {0:mm}m {0:ss}s" -f $elapsed) -ForegroundColor Gray
Write-Host ("  C: Before    : {0:N2} GB free" -f $freeCBefore) -ForegroundColor Gray
Write-Host ("  C: After     : {0:N2} GB free (Freed: +{1:N2} GB)" -f $freeCAfter, $freedC) -ForegroundColor Green
Write-Host ("  Full Report  : {0}" -f $logPath) -ForegroundColor Cyan
Write-Host "  Tip          : Restart your PC once to finalize all repairs." -ForegroundColor Yellow
Write-Host "======================================================================" -ForegroundColor Green
Write-Host ""

try { Stop-Transcript -ErrorAction SilentlyContinue | Out-Null } catch {}
if (-not $SkipPrompts) {
    Read-Host "Press Enter to close"
}
