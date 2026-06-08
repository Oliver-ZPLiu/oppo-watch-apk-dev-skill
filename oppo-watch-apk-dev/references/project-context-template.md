# PROJECT_CONTEXT.md Template

Copy this file to your project root as `PROJECT_CONTEXT.md` and fill in the
fields. This skill reads it at the start of every session to understand your
project without hard-coding anything.

---

```markdown
# Project Context

## Project Root
<path to project root>

## Package
<com.example.myapp>

## Main Activity
<com.example.myapp.MainActivity>

## Device ID
<adb serial from `adb devices`, or "auto" if only one device connected>

## Build Command
<powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1>

## APK Path
<path to output APK, e.g. .\build\app-release.apk>

## Install Command
(leave blank to use default: adb -s <DEVICE> install -r <APK_PATH>)

## Launch Command
(leave blank to use default: adb -s <DEVICE> shell am start -n <PACKAGE>/<ACTIVITY>)

## Debug Script
<path to any custom debug helper script, if applicable>

## Log Tags
<space-separated logcat tags to filter, e.g. "MyApp Vosk TTS">

## Do Not
<things this skill should never do for this project, e.g. "Do not install
the demo variant">

## Current Architecture
<arm64-v8a, armeabi-v7a, etc.>

## Known Decisions
<brief list of architectural or toolchain decisions, e.g. "Using Vosk for
offline STT", "Build script outputs to .\build\dist\">

## Known Device Quirks
<any OPPO Watch-specific issues, e.g. "OPPO Watch 2 does not support
arm64-v8a native libs, must use armeabi-v7a">
```
