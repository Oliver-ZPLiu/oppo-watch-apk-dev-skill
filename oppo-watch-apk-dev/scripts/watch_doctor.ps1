<#
.SYNOPSIS
    OPPO Watch device health check script.
.DESCRIPTION
    Checks adb availability, device connection, ABI, installed package info,
    and APK file existence. Does NOT install or modify anything.
.PARAMETER Device
    ADB device serial (from `adb devices`). Optional if only one device connected.
.PARAMETER Package
    Android package name to inspect (e.g. com.example.app).
.PARAMETER Activity
    Main activity name (e.g. com.example.app.MainActivity). Used for display only.
.PARAMETER ApkPath
    Path to APK file to check existence.
#>
param(
    [string]$Device,
    [string]$Package,
    [string]$Activity,
    [string]$ApkPath
)

$ErrorActionPreference = "Stop"

function Write-Check($Name, $Status, $Detail) {
    $icon = if ($Status -eq "OK") { "[OK]" } elseif ($Status -eq "WARN") { "[WARN]" } elseif ($Status -eq "FAIL") { "[FAIL]" } else { "[INFO]" }
    Write-Host "$icon $Name" -ForegroundColor $(if ($Status -eq "OK") { "Green" } elseif ($Status -eq "WARN") { "Yellow" } elseif ($Status -eq "FAIL") { "Red" } else { "Cyan" })
    if ($Detail) { Write-Host "     $Detail" }
}

Write-Host ""
Write-Host "=== OPPO Watch Doctor ===" -ForegroundColor Cyan
Write-Host ""

# 1. Check adb
try {
    $adbVersion = & adb version 2>&1 | Select-Object -First 1
    Write-Check "adb" "OK" $adbVersion
} catch {
    Write-Check "adb" "FAIL" "adb not found in PATH. Install Android SDK platform-tools."
    exit 1
}

# 2. Check devices
try {
    $devicesRaw = & adb devices 2>&1
    $deviceLines = $devicesRaw | Where-Object { $_ -match "^\S+\s+(device|unauthorized|offline)$" }
    if (-not $deviceLines) {
        Write-Check "adb devices" "FAIL" "No devices found. Connect OPPO Watch via USB and enable USB debugging."
        Write-Host ""
        Write-Host "Raw output:" -ForegroundColor Gray
        $devicesRaw | ForEach-Object { Write-Host "  $_" -ForegroundColor Gray }
        exit 1
    }
    Write-Check "adb devices" "OK" "$($deviceLines.Count) device(s) found"
    foreach ($line in $deviceLines) {
        $parts = $line -split "\s+"
        $serial = $parts[0]
        $state = $parts[1]
        $color = if ($state -eq "device") { "Green" } else { "Yellow" }
        Write-Host "  $serial -> $state" -ForegroundColor $color
    }
} catch {
    Write-Check "adb devices" "FAIL" "Failed to run adb devices"
    exit 1
}

# 3. Determine target device
$targetDevice = $Device
if (-not $targetDevice) {
    $firstDevice = ($deviceLines | Select-Object -First 1) -split "\s+"
    $targetDevice = $firstDevice[0]
    if ($deviceLines.Count -gt 1) {
        Write-Check "Device selection" "WARN" "Multiple devices found. Using first: $targetDevice. Specify -Device to target another."
    } else {
        Write-Check "Device selection" "INFO" "Using: $targetDevice"
    }
}

$adbBase = "adb -s $targetDevice"

# 4. Check device state
$devState = ($deviceLines | Where-Object { $_ -match "^$targetDevice\s+" }) -split "\s+"
if ($devState[1] -ne "device") {
    Write-Check "Device state" "FAIL" "Device $targetDevice is in state '$($devState[1])'. Expected 'device'."
    if ($devState[1] -eq "unauthorized") {
        Write-Host "  -> Please tap 'Allow USB debugging' on the watch screen." -ForegroundColor Yellow
    }
    exit 1
}
Write-Check "Device state" "OK" "device (authorized)"

# 5. ABI
try {
    $abi = & adb -s $targetDevice shell getprop ro.product.cpu.abilist 2>&1
    $abi = $abi.Trim()
    Write-Check "ABI" "OK" $abi
} catch {
    Write-Check "ABI" "WARN" "Could not read ABI"
}

# 6. Screen size (optional)
try {
    $wmSize = & adb -s $targetDevice shell wm size 2>&1 | Select-Object -First 1
    Write-Check "Screen size" "INFO" $wmSize.Trim()
} catch {
    Write-Check "Screen size" "INFO" "Could not read screen size"
}

# 7. Package info
if ($Package) {
    Write-Host ""
    Write-Host "--- Package: $Package ---" -ForegroundColor Cyan
    try {
        $pkgDump = & adb -s $targetDevice shell dumpsys package $Package 2>&1
        $versionCode = ($pkgDump | Select-String "versionCode=") | Select-Object -First 1
        $versionName = ($pkgDump | Select-String "versionName=") | Select-Object -First 1
        $granted = ($pkgDump | Select-String "granted=true") | Measure-Object

        if ($versionCode) { Write-Check "versionCode" "INFO" $versionCode.Line.Trim() }
        if ($versionName) { Write-Check "versionName" "INFO" $versionName.Line.Trim() }
        Write-Check "Granted permissions" "INFO" "$($granted.Count) permission(s) granted"

        $pid = & adb -s $targetDevice shell pidof $Package 2>&1
        $pid = $pid.Trim()
        if ($pid) {
            Write-Check "Running" "OK" "PID: $pid"
        } else {
            Write-Check "Running" "INFO" "App is not currently running"
        }
    } catch {
        Write-Check "Package info" "WARN" "Could not dump package info for $Package"
    }
} else {
    Write-Check "Package" "INFO" "No -Package specified, skipping package inspection"
}

# 8. APK path
if ($ApkPath) {
    Write-Host ""
    Write-Host "--- APK: $ApkPath ---" -ForegroundColor Cyan
    if (Test-Path $ApkPath) {
        $fileInfo = Get-Item $ApkPath
        $sizeMB = [math]::Round($fileInfo.Length / 1MB, 2)
        Write-Check "APK file" "OK" "Exists, ${sizeMB} MB"
    } else {
        Write-Check "APK file" "FAIL" "File not found: $ApkPath"
    }
} else {
    Write-Check "APK" "INFO" "No -ApkPath specified, skipping APK check"
}

Write-Host ""
Write-Host "=== Doctor check complete ===" -ForegroundColor Cyan
