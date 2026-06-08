# PROJECT_CONTEXT.md

This file lives in the root of an Android wearable APK project that uses the `oppo-watch-apk-dev` skill.

Do not put secrets, API keys, tokens, or private user data in this file.

## Project

- Name: example-watch-app
- Purpose: Short description of the watch APK
- Target device: OPPO Watch / Android wearable

## Paths

- Project root: `E:\path\to\example-watch-app`
- APK path: `build\outputs\example-watch-app-debug.apk`
- Build script: `build.ps1`

## Android

- Package name: `com.example.watchapp`
- Main activity: `com.example.watchapp/.MainActivity`
- Min SDK: `<fill-in>`
- Target SDK: `<fill-in>`
- ABI requirements: `armeabi-v7a` or project-specific value

## Device

- Device id: `<adb-device-id>`
- CPU ABI list: `<adb shell getprop ro.product.cpu.abilist>`
- Screen size: `<adb shell wm size>`
- Input method: `<adb shell settings get secure default_input_method>`

## Commands

```powershell
# Build
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1

# Install while preserving data
adb -s <device-id> install -r .\build\outputs\example-watch-app-debug.apk

# Launch
adb -s <device-id> shell am start -n com.example.watchapp/.MainActivity

# Logs
adb -s <device-id> logcat -c
adb -s <device-id> logcat -d -v time
```

## Current Architecture

- UI: `<native Android / WebView / other>`
- Backend/API: `<local / direct API / gateway / mock>`
- Data storage: `<SharedPreferences / Keystore / files / database>`
- Input: `<system IME / app audio / external service>`
- Output: `<text / TTS / media>`

## Product Decisions

- Preserve app data during reinstall.
- Use `adb install -r` by default.
- Do not uninstall or clear data unless explicitly requested by the user.
- Keep this section focused on the current project, not reusable skill policy.

## Known Device Findings

- `<finding 1>`
- `<finding 2>`

## Useful In-App Commands

- `<command>`: `<description>`

## Validation Checklist

- Build succeeds.
- APK installs with `adb install -r`.
- App launches with `am start`.
- Core UI can be reproduced in scrcpy.
- No fatal crash appears in logcat after launch.