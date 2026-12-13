#Requires -Version 5.1
<#
.SYNOPSIS
    Install this repository as a global agent skill and link existing agent folders.
.DESCRIPTION
    Clones into the canonical location and creates directory junctions for agent
    skill folders that already exist. Never overwrites an existing clone, plain
    copy, or foreign junction/symlink.
.PARAMETER Target
    Canonical clone location. Default: ~/.agents/skills/mfmx-project-conventions
.PARAMETER RepoUrl
    Git remote to clone from.
.PARAMETER DryRun
    Show the actions without changing anything.
#>
[CmdletBinding()]
param(
    [string]$Target = (Join-Path $HOME '.agents/skills/mfmx-project-conventions'),
    [string]$RepoUrl = 'https://github.com/Mefamex/mfmx-project-conventions.git',
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw 'git is not installed or not on PATH.'
}

$agentDirs = @(
    (Join-Path $HOME '.claude/skills'),
    (Join-Path $HOME '.gemini/config/skills'),
    (Join-Path $HOME '.codex/skills'),
    (Join-Path $HOME '.copilot/skills'),
    (Join-Path $HOME '.cline/skills'),
    (Join-Path $HOME '.pi/agent/skills'),
    (Join-Path $HOME '.qwen/skills'),
    (Join-Path $HOME '.config/opencode/skills')
)

Write-Host "==> Skill target: $Target"
Write-Host "==> Repository : $RepoUrl"

if (Test-Path $Target) {
    if (-not (Test-Path (Join-Path $Target '.git'))) {
        throw "Target exists but is not a Git clone (plain copy?): $Target. Move it away first."
    }
    $dirty = git -C $Target --no-optional-locks status --porcelain
    if ($dirty) {
        throw "Existing clone has uncommitted changes: $Target. Commit or stash them first."
    }
    Write-Host '==> Existing clean clone found; skipping clone.'
}
elseif ($DryRun) {
    Write-Host "[dry-run] git clone $RepoUrl $Target"
}
else {
    New-Item -ItemType Directory -Force (Split-Path $Target) | Out-Null
    git clone $RepoUrl $Target
    if ($LASTEXITCODE -ne 0) { throw "git clone failed with exit code $LASTEXITCODE" }
}

$status = 0
foreach ($dir in $agentDirs) {
    if (-not (Test-Path $dir -PathType Container)) { continue }
    $link = Join-Path $dir 'mfmx-project-conventions'

    if (Test-Path $link) {
        $resolved = $null
        $targetResolved = $null
        try { $resolved = (Resolve-Path $link).Path } catch { }
        try { $targetResolved = (Resolve-Path $Target).Path } catch { }
        if ($resolved -and $targetResolved -and $resolved -eq $targetResolved) {
            Write-Host "==> OK (already linked): $link"
        }
        else {
            Write-Warning "Exists and does not point to $Target : $link"
            $status = 1
        }
    }
    elseif ($DryRun) {
        Write-Host "[dry-run] New-Item -ItemType Junction -Path $link -Target $Target"
    }
    else {
        New-Item -ItemType Junction -Path $link -Target $Target | Out-Null
        Write-Host "==> Linked: $link"
    }
}

if ($DryRun) { Write-Host '==> Dry run complete; nothing was changed.' }
exit $status
