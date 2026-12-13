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
.PARAMETER AgentHome
    Home directory that contains the agent folders. Defaults to $HOME.
.PARAMETER DryRun
    Show the actions without changing anything.
#>
[CmdletBinding()]
param(
    [string]$Target = (Join-Path $HOME '.agents/skills/mfmx-project-conventions'),
    [string]$RepoUrl = 'https://github.com/Mefamex/mfmx-project-conventions.git',
    [string]$AgentHome = $HOME,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw 'git is not installed or not on PATH.'
}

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

$agentDirs = @(
    (Join-Path $AgentHome '.claude/skills'),
    (Join-Path $AgentHome '.gemini/config/skills'),
    (Join-Path $AgentHome '.codex/skills'),
    (Join-Path $AgentHome '.copilot/skills'),
    (Join-Path $AgentHome '.cline/skills'),
    (Join-Path $AgentHome '.pi/agent/skills'),
    (Join-Path $AgentHome '.qwen/skills'),
    (Join-Path $AgentHome '.config/opencode/skills')
)

function Get-NormalizedPath {
    param([string]$Path)
    if (-not $Path) { return '' }
    $clean = $Path -replace '^\\\\\?\\', ''
    return [System.IO.Path]::GetFullPath($clean).TrimEnd('\')
}

$status = 0
foreach ($dir in $agentDirs) {
    if (-not (Test-Path $dir -PathType Container)) { continue }
    $link = Join-Path $dir 'mfmx-project-conventions'

    if (Test-Path $link) {
        $item = Get-Item $link -Force
        $linkTarget = if ($item.LinkType -eq 'Junction') { @($item.Target)[0] } else { $null }
        if ($linkTarget -and (Get-NormalizedPath $linkTarget) -eq (Get-NormalizedPath $Target)) {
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
