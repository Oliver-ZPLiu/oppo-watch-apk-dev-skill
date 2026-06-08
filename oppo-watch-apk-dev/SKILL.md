---
name: oppo-watch-apk-dev
description: >
  OPPO Watch Android APK development, install, screen mirror, and debug skill.
  Use when: building/watch APK on OPPO Watch or Android wearable devices, ADB
  device debugging, APK install -r, scrcpy screen mirroring, logcat crash
  triage, Android input method / IME debugging, Android wearable permissions
  and manifest checks, native lib ABI mismatch investigation, Windows
  PowerShell Android debugging. Triggers on: OPPO Watch APK build, install,
  debug, scrcpy, logcat, IME, wearable permissions, ADB device issues.
---

# OPPO Watch APK Dev Skill

A universal skill for OPPO Watch / Android wearable APK real-device development
and debugging. Not tied to any specific project — project-specific context goes
in a `PROJECT_CONTEXT.md` file at the project root.

---

## A. Core Principles

1. **Check device state first** — always confirm `adb devices` before building,
   installing, or debugging.
2. **Preserve data by default** — use `adb install -r` (replace) so the user
   does not lose app data on reinstall.
3. **Never destructive by default** — do NOT execute:
   - `adb uninstall`
   - `adb shell pm clear`
   - `fastboot`
   - `reset`
   - `wipe`
   - `rm -rf` on device
4. **Do not touch other apps** — only the target package.
5. **Visual first, then logs** — use scrcpy to reproduce the UI issue before
   diving into logcat.
6. **PowerShell safety** — run scripts with
   `-NoProfile -ExecutionPolicy Bypass`.
7. **Project context is external** — all project-specific info (package name,
   activity, device id, build command, known decisions) must come from
   `PROJECT_CONTEXT.md` or user explanation. Never hard-code into this skill.

---

## B. Standard Workflow

### 1. Orient

- Find the project root directory.
- Read `PROJECT_CONTEXT.md` if it exists.
- Confirm: package name, main activity, APK path, build command, device id.

### 2. Device Check

```bash
adb devices
```

- If device shows `unauthorized` → prompt user to authorize on the watch.
- If device shows `offline` → suggest re-plugging USB or restarting adb server.
- Get ABI list:
  ```bash
  adb -s <DEVICE> shell getprop ro.product.cpu.abilist
  ```
- Optional: screen size, display info:
  ```bash
  adb -s <DEVICE> shell wm size
  adb -s <DEVICE> shell dumpsys display | Select-String "mDisplayInfo"
  ```

### 3. Build

- Use the project's existing build command.
- For PowerShell-based projects:
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
  ```

### 4. Install

```bash
adb -s <DEVICE> install -r <path-to-apk>
```

- Do NOT use `adb uninstall` first.
- After install, verify:
  ```bash
  adb -s <DEVICE> shell dumpsys package <PACKAGE> | Select-String "versionCode|versionName|granted=true"
  ```

### 5. Launch

```bash
adb -s <DEVICE> shell am start -n <PACKAGE>/<ACTIVITY>
```

### 6. Visual Debug (scrcpy)

```bash
scrcpy -s <DEVICE> --max-size 800 --stay-awake
```

If scrcpy fails, read `references/scrcpy.md`.

### 7. Logs

```bash
adb -s <DEVICE> logcat -c
# reproduce the issue
adb -s <DEVICE> logcat -d -v time > crash-log.txt
```

Filter for:
- `AndroidRuntime`
- `FATAL EXCEPTION`
- Package name
- `UnsatisfiedLinkError`
- `SecurityException`

See `references/logcat.md` for full workflow.

### 8. Diagnose

Common categories — read the corresponding reference for details:

| Issue Category | Reference File |
|---|---|
| ADB / install / device | `references/adb-workflows.md` |
| scrcpy mirror | `references/scrcpy.md` |
| Crash / logcat | `references/logcat.md` |
| IME / voice input | `references/ime.md` |
| APK packaging / native libs | `references/packaging.md` |
| Permissions / manifest | `references/permissions.md` |

### 9. Learn

- If you discover a reusable OPPO Watch debugging lesson, append it to
  `references/lessons.md`.
- Project-specific conclusions go into the project's `PROJECT_CONTEXT.md`,
  not here — unless the insight is universal to OPPO Watch development.

---

## CRITICAL: Before You Finish

Before ending ANY debugging session, you MUST:

1. Ask yourself: **"Did I discover something reusable about OPPO Watch development?"**
2. If YES → append to `references/lessons.md` immediately, using the template format.
3. If NO → you may skip, but briefly confirm: "No new reusable lessons from this session."

**Skipping this step means future sessions will repeat the same debugging.
This step is mandatory, not optional.**

---

## C. Reference Files

| File | When to read |
|---|---|
| `references/adb-workflows.md` | ADB install, launch, device state issues |
| `references/scrcpy.md` | scrcpy screen mirroring problems |
| `references/logcat.md` | Crash log capture and triage |
| `references/ime.md` | System input method, voice input, IME |
| `references/packaging.md` | APK contents, native libs, ABI mismatch |
| `references/permissions.md` | AndroidManifest permissions, SecurityException |
| `references/lessons.md` | Reusable OPPO Watch debugging lessons |
| `references/project-context-template.md` | Template for new projects |
