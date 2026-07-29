# Install animejs skill for OpenCode, Codex, and Claude Code (Windows).
# Copies from this repo directory — no remote download required.
#
# Usage:
#   .\install.ps1            # install to all supported agent paths
#   .\install.ps1 -DryRun    # show what would be copied without writing
#   .\install.ps1 -InstallRoot "$env:TEMP\animejs-skill-smoke"

param(
    [switch]$DryRun,
    [string]$InstallRoot
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SkillName = "animejs"

# Files to install (relative to ScriptDir)
$Files = @(
    "SKILL.md",
    "references\api-reference.md",
    "references\examples.md",
    "agents\openai.yaml"
)

function Install-Skill {
    param(
        [string]$TargetDir,
        [string]$Label
    )

    if ($DryRun) {
        Write-Host "  [dry-run] $Label" -ForegroundColor Yellow
        Write-Host "    -> $TargetDir" -ForegroundColor DarkGray
        foreach ($f in $Files) {
            Write-Host "      $f" -ForegroundColor DarkGray
        }
        return
    }

    $refsDir = Join-Path $TargetDir "references"
    $agentsDir = Join-Path $TargetDir "agents"
    New-Item -ItemType Directory -Force -Path $refsDir | Out-Null
    New-Item -ItemType Directory -Force -Path $agentsDir | Out-Null

    foreach ($f in $Files) {
        $src = Join-Path $ScriptDir $f
        $dst = Join-Path $TargetDir $f
        Copy-Item $src $dst -Force
    }

    Write-Host "  [ok] $Label" -ForegroundColor Green
    Write-Host "    -> $TargetDir" -ForegroundColor DarkGray
}

function Get-SHA256 {
    param([string]$Path)
    $stream = [System.IO.File]::OpenRead($Path)
    try {
        $hash = [System.Security.Cryptography.SHA256]::Create().ComputeHash($stream)
        return ($hash | ForEach-Object { $_.ToString("x2") }) -join ""
    } finally {
        $stream.Dispose()
    }
}

function Validate-Install {
    param(
        [string]$TargetDir,
        [string]$Label
    )

    $ok = $true
    foreach ($f in $Files) {
        $src = Join-Path $ScriptDir $f
        $dst = Join-Path $TargetDir $f
        if (-not (Test-Path $dst)) {
            Write-Host "  [MISSING] $dst" -ForegroundColor Red
            $ok = $false
            continue
        }
        $srcHash = Get-SHA256 $src
        $dstHash = Get-SHA256 $dst
        if ($srcHash -ne $dstHash) {
            Write-Host "  [MISMATCH] $dst" -ForegroundColor Red
            $ok = $false
        }
    }

    if ($ok) {
        Write-Host "  [ok] validated: $Label" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] validation failed: $Label" -ForegroundColor Red
        return $false
    }
    return $true
}

Write-Host ""
if ($DryRun) {
    Write-Host "[dry-run] Would install animejs skill from: $ScriptDir" -ForegroundColor Yellow
} else {
    Write-Host "Installing animejs skill from: $ScriptDir" -ForegroundColor DarkGray
}
Write-Host ""

$userHome = if ([string]::IsNullOrWhiteSpace($InstallRoot)) {
    $env:USERPROFILE
} else {
    [System.IO.Path]::GetFullPath($InstallRoot)
}

if ([string]::IsNullOrWhiteSpace($userHome)) {
    throw "No install root is available. Set USERPROFILE or pass -InstallRoot."
}

$Targets = @(
    @{ Dir = (Join-Path $userHome ".claude\skills\$SkillName"); Label = "Claude Code (~/.claude/skills/)" },
    @{ Dir = (Join-Path $userHome ".codex\skills\$SkillName");  Label = "Codex (~/.codex/skills/)" },
    @{ Dir = (Join-Path $userHome ".agents\skills\$SkillName"); Label = "OpenCode / Codex (~/.agents/skills/)" },
    @{ Dir = (Join-Path $userHome ".config\opencode\skills\$SkillName"); Label = "OpenCode (~/.config/opencode/skills/)" }
)

foreach ($t in $Targets) {
    Install-Skill -TargetDir $t.Dir -Label $t.Label
}

if (-not $DryRun) {
    Write-Host ""
    Write-Host "Validating installed files..." -ForegroundColor DarkGray
    Write-Host ""
    $allOk = $true
    foreach ($t in $Targets) {
        $result = Validate-Install -TargetDir $t.Dir -Label $t.Label
        if (-not $result) { $allOk = $false }
    }

    Write-Host ""
    if ($allOk) {
        Write-Host "Done. Skill installed and validated at all supported agent paths." -ForegroundColor Green
    } else {
        Write-Host "Done with errors. See validation output above." -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host ""
    Write-Host "[dry-run] No files were written." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Project-local install (optional):" -ForegroundColor DarkGray
Write-Host "  Copy-Item -Recurse '$ScriptDir' '.codex\skills\$SkillName'" -ForegroundColor DarkGray
Write-Host "  # or .agents\skills\ / .opencode\skills\ / .claude\skills\$SkillName" -ForegroundColor DarkGray
Write-Host ""
