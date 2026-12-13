#Requires -Version 5.1
<#
.SYNOPSIS
    Windows CI smoke test for the skill helper scripts.
.DESCRIPTION
    Runs on windows-latest under both Windows PowerShell 5.1 and PowerShell 7.
    It parses scripts/*.ps1, exercises install-skill.ps1 against a local repo
    (clone + NTFS junction + idempotent second run), and exercises
    check-update.ps1 against a non-git folder and a local bare remote with
    annotated tags. No network access is needed.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$env:GIT_TERMINAL_PROMPT = '0'

$repoRoot = if ($env:GITHUB_WORKSPACE) {
    $env:GITHUB_WORKSPACE
} else {
    Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
}
$scriptsDir = Join-Path $repoRoot 'scripts'
$shellExe = (Get-Process -Id $PID).Path
$tempBase = if ($env:RUNNER_TEMP) { $env:RUNNER_TEMP } else { [System.IO.Path]::GetTempPath() }
$tmpRoot = Join-Path $tempBase ("mfmx-win-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $tmpRoot | Out-Null

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw "FAIL: $Message" }
}

function Invoke-ChildScript {
    param([string]$Script, [string[]]$Arguments = @())
    # Do not merge stderr (2>&1): in Windows PowerShell 5.1 native stderr becomes an
    # ErrorRecord and $ErrorActionPreference = 'Stop' would abort the smoke test.
    $output = & $shellExe -NoProfile -ExecutionPolicy Bypass -File $Script @Arguments
    [pscustomobject]@{
        Output   = ($output | Out-String)
        ExitCode = $LASTEXITCODE
    }
}

function New-TestRepo {
    param([string]$Path)
    New-Item -ItemType Directory -Force $Path | Out-Null
    git -C $Path init -q
    git -C $Path config user.email 'ci@example.invalid'
    git -C $Path config user.name 'ci'
    Set-Content -Path (Join-Path $Path 'file.txt') -Value 'seed' -Encoding ASCII
    git -C $Path add .
    git -C $Path commit -qm 'seed'
}

try {
    Write-Host "==> Shell: $($PSVersionTable.PSVersion) ($shellExe)"

    Write-Host '==> Parsing PowerShell scripts'
    $selfPath = if ($PSCommandPath) { $PSCommandPath } else { $MyInvocation.MyCommand.Path }
    $psFiles = @(Get-ChildItem -Path (Join-Path $scriptsDir '*.ps1')) + @(Get-Item $selfPath)
    foreach ($file in $psFiles) {
        $tokens = $null
        $errors = $null
        [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
        if ($errors) {
            throw "FAIL: parse error in $($file.Name): $($errors[0].Message)"
        }
        Write-Host "    OK: $($file.Name)"
    }

    Write-Host '==> install-skill.ps1 (isolated home, local repo)'
    $homeDir = Join-Path $tmpRoot 'home'
    $claudeDir = Join-Path $homeDir '.claude/skills'
    $geminiDir = Join-Path $homeDir '.gemini/config/skills'
    New-Item -ItemType Directory -Force $claudeDir, $geminiDir | Out-Null
    $sourceRepo = Join-Path $tmpRoot 'source-repo'
    New-TestRepo $sourceRepo
    $installScript = Join-Path $scriptsDir 'install-skill.ps1'
    $target = Join-Path $tmpRoot 'installed-skill'
    $common = @('-RepoUrl', $sourceRepo, '-Target', $target, '-AgentHome', $homeDir)

    $dryRun = Invoke-ChildScript $installScript ($common + @('-DryRun'))
    Assert-True ($dryRun.ExitCode -eq 0) "install --dry-run exited $($dryRun.ExitCode): $($dryRun.Output)"
    Assert-True (-not (Test-Path $target)) 'install --dry-run created the target'
    Assert-True (-not (Test-Path (Join-Path $claudeDir 'mfmx-project-conventions'))) 'install --dry-run created a junction'

    $first = Invoke-ChildScript $installScript $common
    Assert-True ($first.ExitCode -eq 0) "install exited $($first.ExitCode): $($first.Output)"
    Assert-True (Test-Path (Join-Path $target '.git')) 'install did not clone the target'
    foreach ($dir in @($claudeDir, $geminiDir)) {
        $link = Join-Path $dir 'mfmx-project-conventions'
        Assert-True (Test-Path $link) "install did not create $link"
        $item = Get-Item $link -Force
        Assert-True ($item.LinkType -eq 'Junction') "$link is not a junction (LinkType=$($item.LinkType))"
        $probe = "probe-$([guid]::NewGuid().ToString('N')).txt"
        Set-Content -Path (Join-Path $target $probe) -Value 'probe' -Encoding ASCII
        Assert-True (Test-Path (Join-Path $link $probe)) "$link does not resolve to the target"
        Remove-Item (Join-Path $target $probe) -Force
    }

    $second = Invoke-ChildScript $installScript $common
    Assert-True ($second.ExitCode -eq 0) "second install exited $($second.ExitCode): $($second.Output)"
    Assert-True ($second.Output -match 'Existing clean clone found') 'second install run did not detect the existing clone'
    Assert-True ($second.Output -match 'OK \(already linked\)') 'second install run did not report existing links'

    Write-Host '==> check-update.ps1 (non-git folder)'
    $emptyDir = Join-Path $tmpRoot 'empty'
    New-Item -ItemType Directory -Force $emptyDir | Out-Null
    $checkScript = Join-Path $scriptsDir 'check-update.ps1'
    $nonGit = Invoke-ChildScript $checkScript @('-Target', $emptyDir)
    Assert-True ($nonGit.ExitCode -eq 0) "check-update non-git exited $($nonGit.ExitCode): $($nonGit.Output)"
    Assert-True ($nonGit.Output -match 'Not a Git clone') 'check-update non-git output missing the message'

    Write-Host '==> check-update.ps1 (local bare remote, annotated tags)'
    $bare = Join-Path $tmpRoot 'remote.git'
    git init -q --bare $bare
    $work = Join-Path $tmpRoot 'work'
    New-TestRepo $work
    git -C $work remote add origin $bare
    git -C $work tag -a v1.0.0 -m 'v1.0.0'
    git -C $work push -q origin HEAD:main --tags
    git -C $bare symbolic-ref HEAD refs/heads/main

    $updateTarget = Join-Path $tmpRoot 'update-target'
    git clone -q $bare $updateTarget
    git -C $updateTarget checkout -q v1.0.0

    $upToDate = Invoke-ChildScript $checkScript @('-Target', $updateTarget, '-TimeoutSec', '10')
    Assert-True ($upToDate.ExitCode -eq 0) "check-update up-to-date exited $($upToDate.ExitCode): $($upToDate.Output)"
    Assert-True ($upToDate.Output -match 'Up to date') "expected 'Up to date', got: $($upToDate.Output)"

    Set-Content -Path (Join-Path $work 'file.txt') -Value 'second' -Encoding ASCII
    git -C $work commit -qam 'second'
    git -C $work tag -a v1.1.0 -m 'v1.1.0'
    git -C $work push -q origin HEAD:main --tags

    $available = Invoke-ChildScript $checkScript @('-Target', $updateTarget, '-TimeoutSec', '10')
    Assert-True ($available.ExitCode -eq 0) "check-update update-available exited $($available.ExitCode): $($available.Output)"
    Assert-True ($available.Output -match 'UPDATE AVAILABLE: v1\.0\.0 -> v1\.1\.0') "expected update block, got: $($available.Output)"
    Assert-True ($available.Output -match 'CHANGELOG\.md') 'update block missing the CHANGELOG link'
    Assert-True ($available.Output -match 'pull --ff-only') 'update block missing the manual pull command'

    Write-Host '==> All Windows smoke tests passed.'
}
finally {
    foreach ($dir in @($claudeDir, $geminiDir)) {
        if (-not $dir) { continue }
        $link = Join-Path $dir 'mfmx-project-conventions'
        if (Test-Path $link) { [System.IO.Directory]::Delete($link, $false) }
    }
    Remove-Item $tmpRoot -Recurse -Force -ErrorAction SilentlyContinue
}
