# CLAUDE.md

This is the `oppo-watch-apk-dev-skill` repository — a reusable Codex skill for OPPO Watch / Android wearable APK development and debugging.

## Rules

- Do NOT modify files outside `oppo-watch-apk-dev/` unless explicitly asked.
- After any change to the skill, run: `powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\validate_skill.ps1`
- Keep `SKILL.md` concise. Put detailed procedures in `references/`.
- Put deterministic repeated checks in `scripts/`.
- Never hard-code project-specific data (package names, device ids, API keys) into the skill.
- Project-specific context belongs in each target project's `PROJECT_CONTEXT.md`, not here.
- Reusable debugging lessons go to `oppo-watch-apk-dev/references/lessons.md`.
- Do not commit secrets, tokens, or device-private data.
