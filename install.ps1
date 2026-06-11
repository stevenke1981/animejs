# Install animejs skill for OpenCode, Codex, and Claude Code (Windows).
# Copies from this repo directory — no remote download required.

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SkillName = "animejs"

function Install-Skill {
    param(
        [string]$TargetDir,
        [string]$Label
    )

    $refsDir = Join-Path $TargetDir "references"
    New-Item -ItemType Directory -Force -Path $refsDir | Out-Null

    Copy-Item (Join-Path $ScriptDir "SKILL.md") (Join-Path $TargetDir "SKILL.md") -Force
    Copy-Item (Join-Path $ScriptDir "references\api-reference.md") (Join-Path $refsDir "api-reference.md") -Force
    Copy-Item (Join-Path $ScriptDir "references\examples.md") (Join-Path $refsDir "examples.md") -Force

    Write-Host "  ✓ $Label" -ForegroundColor Green
    Write-Host "    → $TargetDir" -ForegroundColor DarkGray
}

Write-Host ""
Write-Host "Installing animejs skill from: $ScriptDir" -ForegroundColor DarkGray
Write-Host ""

$userHome = $env:USERPROFILE

# Claude Code
Install-Skill (Join-Path $userHome ".claude\skills\$SkillName") "Claude Code (~/.claude/skills/)"

# Codex (native path)
Install-Skill (Join-Path $userHome ".codex\skills\$SkillName") "Codex (~/.codex/skills/)"

# OpenCode + Codex (shared .agents path)
Install-Skill (Join-Path $userHome ".agents\skills\$SkillName") "OpenCode / Codex (~/.agents/skills/)"

# OpenCode native path
Install-Skill (Join-Path $userHome ".config\opencode\skills\$SkillName") "OpenCode (~/.config/opencode/skills/)"

Write-Host ""
Write-Host "Done. Skill installed to all supported agent paths." -ForegroundColor Green
Write-Host ""
Write-Host "Project-local install (optional):" -ForegroundColor DarkGray
Write-Host "  Copy-Item -Recurse '$ScriptDir' '.codex\skills\$SkillName'" -ForegroundColor DarkGray
Write-Host "  # or .agents\skills\ / .opencode\skills\ / .claude\skills\$SkillName" -ForegroundColor DarkGray
Write-Host ""