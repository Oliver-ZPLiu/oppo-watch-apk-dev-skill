# OPPO Watch APK Dev Skill

A Codex skill for safe, repeatable OPPO Watch and Android wearable APK development on real devices.

It helps an agent build, install, mirror, and debug watch APKs with ADB, scrcpy, logcat, APK inspection, input method diagnostics, and wearable permission checks.

## Quick Start

```powershell
git clone <repo-url>
cd oppo-watch-apk-dev-skill
Copy-Item -Recurse ".\oppo-watch-apk-dev" "$env:USERPROFILE\.codex\skills\oppo-watch-apk-dev"
```

Then start Codex in an Android wearable APK project and ask it to use the OPPO Watch APK dev skill.

For best results, add a `PROJECT_CONTEXT.md` file to each APK project. See `examples/PROJECT_CONTEXT.example.md`.

## Prerequisites

- Windows PowerShell
- ADB available on `PATH`
- Android SDK / build tools for your project
- scrcpy for screen mirroring
- OPPO Watch or Android wearable with Developer Mode enabled
- ADB authorization accepted on the watch

## What It Does

| Capability | Reference |
|---|---|
| ADB device connect, install, launch, screenshot | `oppo-watch-apk-dev/references/adb-workflows.md` |
| scrcpy screen mirroring | `oppo-watch-apk-dev/references/scrcpy.md` |
| logcat crash capture and triage | `oppo-watch-apk-dev/references/logcat.md` |
| System IME / voice input debugging | `oppo-watch-apk-dev/references/ime.md` |
| APK contents, native libs, ABI mismatch | `oppo-watch-apk-dev/references/packaging.md` |
| AndroidManifest permissions | `oppo-watch-apk-dev/references/permissions.md` |
| Reusable debugging lessons | `oppo-watch-apk-dev/references/lessons.md` |

## Safety Guarantees

The skill is designed for real watches where preserving app state matters.

By default it instructs agents to:

- Use `adb install -r` to preserve app data
- Check `adb devices` before build/install/debug actions
- Avoid touching unrelated apps
- Avoid destructive device operations unless the user explicitly asks
- Never default to `adb uninstall`, `adb shell pm clear`, `fastboot`, `wipe`, or device resets
- Keep project-specific facts in the target project's `PROJECT_CONTEXT.md`

## Standard Workflow

1. Orient: read `PROJECT_CONTEXT.md`, confirm package, activity, APK path, build command, and device id.
2. Check device: run `adb devices`, confirm the watch is `device` rather than `unauthorized` or `offline`.
3. Build: use the target project's existing build command.
4. Install: use `adb install -r` only.
5. Launch: use `adb shell am start -n <package>/<activity>`.
6. Mirror: use scrcpy for visual reproduction.
7. Capture logs: clear logcat, reproduce, then collect filtered logs.
8. Diagnose: inspect crash, permission, ABI, IME, and network signals.
9. Learn: record reusable lessons in `references/lessons.md`; keep project-specific findings in `PROJECT_CONTEXT.md`.

## Repository Layout

```text
oppo-watch-apk-dev-skill/
|-- .github/
|   `-- workflows/
|       `-- validate.yml
|-- examples/
|   `-- PROJECT_CONTEXT.example.md
|-- scripts/
|   `-- validate_skill.ps1
|-- oppo-watch-apk-dev/
|   |-- SKILL.md
|   |-- agents/
|   |   `-- openai.yaml
|   |-- references/
|   |   |-- adb-workflows.md
|   |   |-- ime.md
|   |   |-- lessons.md
|   |   |-- logcat.md
|   |   |-- packaging.md
|   |   |-- permissions.md
|   |   |-- project-context-template.md
|   |   `-- scrcpy.md
|   `-- scripts/
|       |-- inspect_apk.ps1
|       |-- watch_doctor.ps1
|       `-- watch_logcat.ps1
|-- CHANGELOG.md
|-- CONTRIBUTING.md
|-- LICENSE
`-- README.md
```

## Skill Scripts

These scripts are bundled inside the skill and can be copied into a project workflow or called directly.

```powershell
.\oppo-watch-apk-dev\scripts\watch_doctor.ps1 -Device <device-id> -Package <package-name>
.\oppo-watch-apk-dev\scripts\watch_logcat.ps1 -Device <device-id> -Package <package-name>
.\oppo-watch-apk-dev\scripts\inspect_apk.ps1 -ApkPath .\build\outputs\app-debug.apk
```

## Validate This Repository

Run the repository-level validator before pushing changes:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\validate_skill.ps1
```

The validator checks required skill files, frontmatter, reference files, agent metadata, and PowerShell script syntax.

## Project Integration

Create `PROJECT_CONTEXT.md` in each target APK project. It should contain only project-specific facts such as package name, activity, APK path, build command, device id, known device findings, and safety rules.

Do not put API keys, tokens, secrets, or private user data in `PROJECT_CONTEXT.md`.

Use `examples/PROJECT_CONTEXT.example.md` as a starting point.

## Self-Iteration

This skill has a lightweight learning loop:

- Reusable lessons go to `oppo-watch-apk-dev/references/lessons.md`.
- Project-specific conclusions stay in the project's own `PROJECT_CONTEXT.md`.
- Do not write secrets, device-private paths, or personal identifiers into reusable lessons.

## License

MIT