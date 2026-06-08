# oppo-watch-apk-dev-skill

A universal Codex skill for OPPO Watch / Android wearable APK real-device development and debugging.

## What It Does

| Capability | Reference |
|---|---|
| ADB device connect, install, launch, screenshot | `references/adb-workflows.md` |
| scrcpy screen mirroring | `references/scrcpy.md` |
| logcat crash capture and triage | `references/logcat.md` |
| System IME / voice input debugging | `references/ime.md` |
| APK contents, native libs, ABI mismatch | `references/packaging.md` |
| AndroidManifest permissions | `references/permissions.md` |

## Standard Workflow

1. Orient — read `PROJECT_CONTEXT.md`, confirm package/activity/device
2. Device check — `adb devices`
3. Build — project build command
4. Install — `adb install -r` (preserve data)
5. Launch — `am start`
6. Visual debug — scrcpy
7. Logs — logcat capture + filter
8. Diagnose — crash / permission / ABI / network / IME
9. Learn — reusable lessons go to `references/lessons.md`

## Scripts

| Script | Purpose |
|---|---|
| `scripts/watch_doctor.ps1` | Device health check (adb, ABI, package info) |
| `scripts/watch_logcat.ps1` | Logcat capture with keyword filtering |
| `scripts/inspect_apk.ps1` | APK internal file inspection |

## Install

### Option 1: Junction (recommended)

Requires admin privileges or Developer Mode.

```powershell
cmd /c "mklink /J C:\Users\<you>\.codex\skills\oppo-watch-apk-dev E:\path\to\oppo-watch-apk-dev-skill\oppo-watch-apk-dev"
```

### Option 2: Copy

```powershell
Copy-Item -Recurse ".\oppo-watch-apk-dev" "C:\Users\<you>\.codex\skills\oppo-watch-apk-dev"
```

## Project Integration

In each project that uses this skill, create a `PROJECT_CONTEXT.md` at the project root.

See `references/project-context-template.md` for the template.

## Self-Iteration

This skill accumulates reusable debugging lessons in `references/lessons.md`.
Every debugging session should check and append new findings.
Project-specific conclusions stay in the project's own `PROJECT_CONTEXT.md`.

## License

MIT
