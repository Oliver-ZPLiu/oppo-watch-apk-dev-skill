<#
.SYNOPSIS
    Capture and filter logcat from an OPPO Watch device.
.DESCRIPTION
    Clears logcat (optional), captures logs, filters by key terms, and saves
    to a file. Does NOT modify the device.
.PARAMETER Device
    ADB device serial.
.PARAMETER Package
    Package name to filter log lines for.
.PARAMETER OutFile
    Output file path. Default: watch-logcat.txt
.PARAMETER Clear
    If specified, clears logcat before capturing.
#>
param(
    [string]$Device,
    [string]$Package,
    [string]$OutFile = "watch-logcat.txt",
    [switch]$Clear
)

$ErrorActionPreference = "Stop"

# Filter keywords for common issues
$filterTerms = @(
    "AndroidRuntime",
    "FATAL EXCEPTION",
    "UnsatisfiedLinkError",
    "NoClassDefFoundError",
    "SecurityException",
    "NetworkOnMainThreadException",
    "SSLHandshakeException",
    "Wrist",
    "TTS",
    "IME"
)

# Determine device serial and build adb prefix
$targetSerial = $Device
if (-not $targetSerial) {
    try {
        $devicesRaw = & adb devices 2>&1
        $deviceLines = $devicesRaw | Where-Object { $_ -match "^\S+\s+device$" }
        if ($deviceLines.Count -eq 1) {
            $targetSerial = ($deviceLines -split "\s+")[0]
            Write-Host "[INFO] Using device: $targetSerial" -ForegroundColor Cyan
        } elseif ($deviceLines.Count -gt 1) {
            Write-Host "[WARN] Multiple devices connected. Specify -Device." -ForegroundColor Yellow
            $devicesRaw | ForEach-Object { Write-Host "  $_" -ForegroundColor Gray }
            exit 1
        } else {
            Write-Host "[FAIL] No devices found." -ForegroundColor Red
            exit 1
        }
    } catch {
        Write-Host "[FAIL] Could not run adb devices" -ForegroundColor Red
        exit 1
    }
}
# Build adb command prefix as a string for reliable argument passing
$adbPrefix = "adb -s $targetSerial"

Write-Host ""
Write-Host "=== OPPO Watch Logcat Capture ===" -ForegroundColor Cyan
Write-Host ""

# Clear if requested
if ($Clear) {
    Write-Host "[INFO] Clearing logcat..." -ForegroundColor Cyan
    Invoke-Expression "$adbPrefix logcat -c"
    Write-Host "[OK] Logcat cleared." -ForegroundColor Green
    Write-Host ""
}

# Capture
Write-Host "[INFO] Capturing logcat..." -ForegroundColor Cyan
try {
    $logContent = Invoke-Expression "$adbPrefix logcat -d -v time" 2>&1
} catch {
    Write-Host "[FAIL] Failed to capture logcat" -ForegroundColor Red
    exit 1
}

$lineCount = ($logContent | Measure-Object).Count
Write-Host "[INFO] Captured $lineCount lines" -ForegroundColor Cyan

# Save full log
$logContent | Out-File -FilePath $OutFile -Encoding UTF8
Write-Host "[OK] Full log saved to: $OutFile" -ForegroundColor Green

# Filter and display summary
Write-Host ""
Write-Host "--- Filtered Summary ---" -ForegroundColor Yellow

$filtered = @()

# If package specified, add it to filter
$allTerms = $filterTerms
if ($Package) {
    $allTerms = @($Package) + $filterTerms
}

foreach ($term in $allTerms) {
    $matches = $logContent | Select-String -Pattern $term -SimpleMatch
    if ($matches) {
        $filtered += $matches
        $count = ($matches | Measure-Object).Count
        Write-Host "  [$term] $count line(s)" -ForegroundColor White
    }
}

# Deduplicate and show first 50 relevant lines
if ($filtered.Count -gt 0) {
    $unique = $filtered | Sort-Object -Unique | Select-Object -First 50
    Write-Host ""
    Write-Host "--- Top $([math]::Min(50, $unique.Count)) relevant lines ---" -ForegroundColor Yellow
    foreach ($line in $unique) {
        Write-Host "  $line" -ForegroundColor Gray
    }
} else {
    Write-Host "  No matching lines found for filter terms." -ForegroundColor Gray
}

Write-Host ""
Write-Host "=== Logcat capture complete ===" -ForegroundColor Cyan
