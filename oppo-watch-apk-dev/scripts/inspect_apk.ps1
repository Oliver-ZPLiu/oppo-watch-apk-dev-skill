<#
.SYNOPSIS
    Inspect APK contents without modifying the file.
.DESCRIPTION
    Lists files inside an APK (which is a ZIP/JAR) and optionally filters
    by pattern. Useful for checking native libs, dex files, manifest, etc.
.PARAMETER ApkPath
    Path to the APK file to inspect.
.PARAMETER Pattern
    Regex pattern to filter file entries. Default: lib/|classes\.dex|AndroidManifest
#>
param(
    [Parameter(Mandatory=$true)]
    [string]$ApkPath,
    [string]$Pattern = "lib/|classes\.dex|AndroidManifest"
)

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "=== APK Inspector ===" -ForegroundColor Cyan
Write-Host ""

# Check jar availability
try {
    $null = & jar --version 2>&1
} catch {
    try {
        $null = & jar 2>&1
    } catch {
        Write-Host "[FAIL] 'jar' command not found. Install JDK or add jar to PATH." -ForegroundColor Red
        exit 1
    }
}

# Check APK exists
if (-not (Test-Path $ApkPath)) {
    Write-Host "[FAIL] APK file not found: $ApkPath" -ForegroundColor Red
    exit 1
}

$fileInfo = Get-Item $ApkPath
$sizeMB = [math]::Round($fileInfo.Length / 1MB, 2)
Write-Host "[INFO] APK: $ApkPath ($sizeMB MB)" -ForegroundColor Cyan
Write-Host ""

# List all contents
Write-Host "--- All entries ---" -ForegroundColor Yellow
try {
    $entries = & jar tf $ApkPath 2>&1
} catch {
    Write-Host "[FAIL] Failed to list APK contents. Is the file a valid APK/ZIP?" -ForegroundColor Red
    exit 1
}

$totalCount = ($entries | Measure-Object).Count
Write-Host "Total entries: $totalCount" -ForegroundColor Cyan
Write-Host ""

# Filter by pattern
Write-Host "--- Matched entries (pattern: $Pattern) ---" -ForegroundColor Yellow
$matched = $entries | Select-String -Pattern $Pattern
if ($matched) {
    foreach ($m in $matched) {
        $line = $m.Line
        # Highlight native libs
        if ($line -match "\.so$") {
            Write-Host "  $line" -ForegroundColor Green
        } elseif ($line -match "AndroidManifest") {
            Write-Host "  $line" -ForegroundColor Magenta
        } elseif ($line -match "classes.*\.dex$") {
            Write-Host "  $line" -ForegroundColor Cyan
        } else {
            Write-Host "  $line" -ForegroundColor White
        }
    }
    Write-Host ""
    $matchCount = ($matched | Measure-Object).Count
    Write-Host "[INFO] $matchCount entries matched." -ForegroundColor Cyan
} else {
    Write-Host "  No entries matched the pattern." -ForegroundColor Gray
}

# ABI summary
$libEntries = $entries | Select-String -Pattern "^lib/"
if ($libEntries) {
    Write-Host ""
    Write-Host "--- Native Library ABIs ---" -ForegroundColor Yellow
    $abis = @()
    foreach ($entry in $libEntries) {
        $parts = ($entry.Line -split "/")
        if ($parts.Count -ge 2) {
            $abis += $parts[1]
        }
    }
    $uniqueAbis = $abis | Sort-Object -Unique
    foreach ($abi in $uniqueAbis) {
        $count = ($abis | Where-Object { $_ -eq $abi } | Measure-Object).Count
        Write-Host "  $abi ($count .so file(s))" -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "=== Inspection complete ===" -ForegroundColor Cyan
