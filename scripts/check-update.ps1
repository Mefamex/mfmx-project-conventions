#Requires -Version 5.1
<#
.SYNOPSIS
    Read-only update check for the globally installed skill.
.DESCRIPTION
    Compares the local tag/HEAD with the latest remote release tag. Never runs
    git pull and never changes the working tree.
.PARAMETER Target
    Skill clone. Default: ~/.agents/skills/mfmx-project-conventions
.PARAMETER TimeoutSec
    Network timeout in seconds. Default: 20
#>
[CmdletBinding()]
param(
    [string]$Target = (Join-Path $HOME '.agents/skills/mfmx-project-conventions'),
    [int]$TimeoutSec = 20
)

$PSNativeCommandUseErrorActionPreference = $false

$changelog = 'https://github.com/Mefamex/mfmx-project-conventions/blob/main/CHANGELOG.md'

if (-not (Test-Path (Join-Path $Target '.git'))) {
    Write-Host "Not a Git clone: $Target"
    Write-Host 'Skipping update check.'
    exit 0
}
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host 'git not found; skipping update check.'
    exit 0
}

function Test-Newer([string]$a, [string]$b) {
    if ($b -eq 'none') { return $true }
    $av = (($a -replace '^v', '') -split '\.') | ForEach-Object { [int]$_ }
    $bv = (($b -replace '^v', '') -split '\.') | ForEach-Object { [int]$_ }
    for ($i = 0; $i -lt [Math]::Max($av.Count, $bv.Count); $i++) {
        $x = if ($i -lt $av.Count) { $av[$i] } else { 0 }
        $y = if ($i -lt $bv.Count) { $bv[$i] } else { 0 }
        if ($x -gt $y) { return $true }
        if ($x -lt $y) { return $false }
    }
    return $false
}

Push-Location $Target
$tmp = $null
try {
    $branch = (git rev-parse --abbrev-ref HEAD) -join ''
    $dirty = @(git --no-optional-locks status --porcelain).Count
    $localDesc = (git describe --tags --dirty --always --match 'v*') -join ''
    $localTag = (git describe --tags --abbrev=0 --match 'v*' 2>$null) -join ''
    if (-not $localTag) { $localTag = 'none' }

    Write-Host '==> mfmx-project-conventions'
    Write-Host "    Install : $Target"
    Write-Host "    Branch  : $branch"
    Write-Host "    Local   : $localDesc"
    if ($dirty -gt 0) {
        Write-Host "    WARNING : $dirty uncommitted change(s); git pull --ff-only will refuse."
    }

    if (-not (git remote get-url origin 2>$null)) {
        Write-Host "    No 'origin' remote; skipping."
        exit 0
    }

    $env:GIT_TERMINAL_PROMPT = '0'
    $tmp = [System.IO.Path]::GetTempFileName()
    $err = "$tmp.err"
    $proc = $null
    try {
        $proc = Start-Process -FilePath 'git' `
            -ArgumentList @('ls-remote', '--tags', '--refs', 'origin', 'v*') `
            -WorkingDirectory $Target `
            -RedirectStandardOutput $tmp -RedirectStandardError $err `
            -NoNewWindow -PassThru
    }
    catch {
        Write-Host '    Could not start git; skipping.'
        exit 0
    }

    if (-not $proc.WaitForExit($TimeoutSec * 1000)) {
        try { & taskkill.exe /PID $proc.Id /T /F *> $null } catch { }
        Write-Host '    Remote check timed out; skipping.'
        exit 0
    }

    $lines = @(Get-Content $tmp -Encoding ASCII -ErrorAction SilentlyContinue)
    if (-not $lines) {
        Write-Host '    Could not reach the remote (offline?); skipping.'
        exit 0
    }

    $tags = $lines |
        ForEach-Object { ($_ -split "`t")[1] -replace '^refs/tags/', '' } |
        Where-Object { $_ -match '^v\d+\.\d+\.\d+$' }
    if (-not $tags) {
        Write-Host '    No release tags on the remote; skipping.'
        exit 0
    }
    $latest = $tags | Sort-Object { [version]($_ -replace '^v', '') } | Select-Object -Last 1

    Write-Host "    Remote  : $latest (latest tag)"

    if ($latest -eq $localTag -or -not (Test-Newer $latest $localTag)) {
        Write-Host '==> Up to date.'
        exit 0
    }

    Write-Host ''
    Write-Host "==> UPDATE AVAILABLE: $localTag -> $latest"
    Write-Host "    What changed : $changelog"
    Write-Host "    Update       : git -C `"$Target`" pull --ff-only"
    Write-Host '    Note         : the loaded skill is not reloaded mid-session; start a new'
    Write-Host '                   agent session after updating.'
}
finally {
    Pop-Location
    if ($tmp) {
        Remove-Item $tmp, "$tmp.err" -ErrorAction SilentlyContinue
    }
}
