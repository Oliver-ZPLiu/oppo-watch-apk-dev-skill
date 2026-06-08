# APK Packaging & Native Libs

## Inspect APK Contents

```bash
jar tf app.apk
```

Or use PowerShell:
```powershell
jar tf app.apk | Select-String "lib/"
```

## Check Native Libraries

```bash
jar tf app.apk | Select-String "lib/"
```

Typical output:
```
lib/arm64-v8a/libfoo.so
lib/armeabi-v7a/libfoo.so
```

## ABI Matching

Device ABI (from `getprop ro.product.cpu.abilist`) must match the ABI
directories inside the APK.

Common mismatch scenario:
- APK only has `lib/x86_64/` but OPPO Watch is `arm64-v8a`
- APK has `lib/armeabi-v7a/` but not `lib/arm64-v8a/` (may still work
  via translation layer, but `arm64-v8a` is preferred)

## UnsatisfiedLinkError

If logcat shows `UnsatisfiedLinkError`:

1. Check which `.so` file is missing.
2. Verify the ABI directory exists in the APK.
3. Check if the `.so` was compiled for the correct ABI.
4. Check if dependencies of the `.so` are present (use `readelf` or
   `objdump` on the `.so` to see NEEDED libraries).

## aapt / apksigner Checks

If `aapt` is available:
```bash
aapt dump badging app.apk
```

Shows: package name, version, SDK versions, permissions, native code ABIs.

If `apksigner` is available:
```bash
apksigner verify --verbose app.apk
```

## Build Script Pitfalls

For hand-written `build.ps1` or similar:

- Ensure the correct SDK/build-tools path is used.
- Do not accidentally package deprecated or unused dependencies.
- Verify the output APK path matches what the install command expects.
- After build, always check APK contents before installing.

## Quick ABI Audit

```powershell
# Device ABI
$abi = adb -s <DEVICE> shell getprop ro.product.cpu.abilist
Write-Host "Device ABI: $abi"

# APK ABIs
Write-Host "APK ABIs:"
jar tf app.apk | Select-String "^lib/" | ForEach-Object { ($_ -split "/")[1] } | Sort-Object -Unique
```
