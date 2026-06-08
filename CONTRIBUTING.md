# Contributing

Thanks for improving `oppo-watch-apk-dev-skill`.

## Scope

This repository is for reusable OPPO Watch and Android wearable APK development workflows.

Good additions include:

- Safer ADB workflows
- scrcpy troubleshooting
- logcat diagnosis patterns
- wearable IME and permission notes
- APK packaging and ABI checks
- Generic lessons that apply across projects

Keep project-specific findings in the target project's `PROJECT_CONTEXT.md`, not in this reusable skill.

## Safety Rules

Do not add workflows that default to destructive operations such as:

- `adb uninstall`
- `adb shell pm clear`
- `fastboot`
- device resets or wipes
- commands that touch unrelated packages

If a destructive action is documented, it must require explicit user confirmation.

## Secrets

Never commit API keys, tokens, device-private data, package-specific secrets, or user-private paths.

## Validation

Before committing, run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\validate_skill.ps1
```

The validator checks required skill files, metadata, references, and PowerShell script syntax.

## Style

- Keep `SKILL.md` concise.
- Put detailed procedures in `references/`.
- Put deterministic repeated checks in `scripts/`.
- Prefer examples that can be copied and adapted.