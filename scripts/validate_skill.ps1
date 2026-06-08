param(
    [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

$ErrorActionPreference = "Stop"

function Assert-Path {
    param([string]$Path, [string]$Label)
    if (-not (Test-Path -LiteralPath $Path)) {
        throw "Missing ${Label}: $Path"
    }
    Write-Host "OK: $Label"
}

function Assert-Contains {
    param([string]$Text, [string]$Pattern, [string]$Label)
    if ($Text -notmatch $Pattern) {
        throw "Missing or invalid ${Label}"
    }
    Write-Host "OK: $Label"
}

$skillDir = Join-Path $Root "oppo-watch-apk-dev"
$skillMd = Join-Path $skillDir "SKILL.md"
$agentYaml = Join-Path $skillDir "agents\openai.yaml"
$references = @(
    "adb-workflows.md",
    "scrcpy.md",
    "logcat.md",
    "ime.md",
    "packaging.md",
    "permissions.md",
    "lessons.md",
    "project-context-template.md"
)
$skillScripts = @(
    "inspect_apk.ps1",
    "watch_doctor.ps1",
    "watch_logcat.ps1"
)

Assert-Path (Join-Path $Root "README.md") "README.md"
Assert-Path (Join-Path $Root "LICENSE") "LICENSE"
Assert-Path (Join-Path $Root "CHANGELOG.md") "CHANGELOG.md"
Assert-Path (Join-Path $Root "CONTRIBUTING.md") "CONTRIBUTING.md"
Assert-Path (Join-Path $Root "examples\PROJECT_CONTEXT.example.md") "example project context"
Assert-Path $skillMd "SKILL.md"
Assert-Path $agentYaml "agents/openai.yaml"

$skillText = Get-Content -Raw -Encoding UTF8 -LiteralPath $skillMd
Assert-Contains $skillText "(?m)^---\s*\r?\n" "frontmatter start"
Assert-Contains $skillText "(?m)^name:\s*oppo-watch-apk-dev\s*$" "frontmatter name"
Assert-Contains $skillText "(?m)^description:\s*>" "frontmatter description"
Assert-Contains $skillText "PROJECT_CONTEXT\.md" "project context guidance"

$agentText = Get-Content -Raw -Encoding UTF8 -LiteralPath $agentYaml
Assert-Contains $agentText "(?m)^display_name:" "agent display_name"
Assert-Contains $agentText "(?m)^short_description:" "agent short_description"
Assert-Contains $agentText "(?m)^default_prompt:" "agent default_prompt"

foreach ($ref in $references) {
    Assert-Path (Join-Path $skillDir "references\$ref") "reference $ref"
}

foreach ($script in $skillScripts) {
    $path = Join-Path $skillDir "scripts\$script"
    Assert-Path $path "skill script $script"
    $tokens = $null
    $errors = $null
    [System.Management.Automation.Language.Parser]::ParseFile($path, [ref]$tokens, [ref]$errors) | Out-Null
    if ($errors.Count -gt 0) {
        $message = ($errors | ForEach-Object { $_.Message }) -join "; "
        throw "PowerShell syntax error in ${script}: $message"
    }
    Write-Host "OK: syntax $script"
}

Write-Host "Skill validation passed."