[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$repositoryRoot = Split-Path -Parent $PSScriptRoot
$readmePath = Join-Path $repositoryRoot "README.md"
$readme = Get-Content -LiteralPath $readmePath -Raw -Encoding UTF8
$canonicalRepository = "https://github.com/wang4639/loop-engineering-skill.git"

$requiredSnippets = @(
    'git clone https://github.com/wang4639/loop-engineering-skill.git "$env:USERPROFILE\.agents\skills\loop-engineering"',
    'git clone https://github.com/wang4639/loop-engineering-skill.git "$env:USERPROFILE\.claude\skills\loop-engineering"',
    'git clone https://github.com/wang4639/loop-engineering-skill.git "$HOME/.agents/skills/loop-engineering"',
    'git clone https://github.com/wang4639/loop-engineering-skill.git "$HOME/.claude/skills/loop-engineering"',
    '$skillsRoot = Join-Path $env:USERPROFILE ".agents\skills"',
    '$skillsRoot = Join-Path $env:USERPROFILE ".claude\skills"',
    'New-Item -ItemType Directory -Force -Path $skillsRoot',
    'mkdir -p "$skills_root"',
    'git -C $skillDir pull --ff-only',
    'git -C "$skill_dir" pull --ff-only',
    'Test-Path -LiteralPath (Join-Path $skillDir "SKILL.md")',
    'test -f "$skill_dir/SKILL.md"',
    'git ls-remote https://github.com/wang4639/loop-engineering-skill.git HEAD'
)

foreach ($snippet in $requiredSnippets) {
    if (-not $readme.Contains($snippet)) {
        throw "README installation regression: required snippet is missing: $snippet"
    }
}

$obsoleteCommands = @(
    'git clone https://github.com/wang4639/loop-engineering-skill.git "$env:USERPROFILE\.codex\skills\loop-engineering"',
    'git clone https://github.com/wang4639/loop-engineering-skill.git "<skills-root>\loop-engineering"'
)

foreach ($command in $obsoleteCommands) {
    if ($readme.Contains($command)) {
        throw "README installation regression: obsolete one-line clone command is still present: $command"
    }
}

if (-not $readme.Contains($canonicalRepository)) {
    throw "README installation regression: canonical repository URL is missing."
}

$levelFourHeadings = [regex]::Matches($readme, "(?m)^####\s+")
if ($levelFourHeadings.Count -lt 6) {
    throw "README installation regression: quick and reliable installation subsections are missing."
}

Write-Output "INSTALL_DOCUMENTATION=PASS"
