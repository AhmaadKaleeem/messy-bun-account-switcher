# SPDX-License-Identifier: MIT
# Checks ai-safety-net.ps1 in a temporary repository: a fake agent destroys files, then the restore point brings them back.
$ErrorActionPreference = 'Stop'
$Failed = $false
$net = Join-Path $PSScriptRoot 'ai-safety-net.ps1'
$repo = Join-Path $env:TEMP "ai-safety-net-test-$PID"
function Assert-Equal($Actual, $Expected, $Name) {
    if ("$Actual" -ne "$Expected") { Write-Output "FAILED: $Name. Expected '$Expected' but got '$Actual'."; $script:Failed = $true; return }
    Write-Output "ok: $Name"
}
function Invoke-SafetyNet {
    # Error text on stderr would stop this test. The exit code is what matters.
    $ErrorActionPreference = 'Continue'
    powershell -NoProfile -ExecutionPolicy Bypass -File $net @args 2>&1 | Out-Null
}
New-Item -ItemType Directory -Path "$repo\sub" | Out-Null
Push-Location $repo
try {
    git init --quiet
    git config user.name test; git config user.email test@example.com; git config core.autocrlf false
    Set-Content agent.cmd "@echo off`r`necho broken> tracked.txt`r`ndel new.txt sub\deep.txt`r`necho %1 %2> args.txt`r`nexit /b 7"
    Set-Content .gitignore 'ignored.txt'; Set-Content ignored.txt 'keep'; Set-Content tracked.txt 'one'; Set-Content sub\deep.txt 'deep'

    # A repository without a commit.
    Invoke-SafetyNet cmd /c exit 0
    Assert-Equal @(git for-each-ref refs/ai-safety-net).Count 1 'saves a repository that has no commit'

    git add --all; git add --force ignored.txt; git commit --quiet -m first
    Set-Content tracked.txt 'two, not committed'; Set-Content new.txt 'never added'; Set-Content staged.txt 'staged'; git add staged.txt
    $before = git status --porcelain
    Invoke-SafetyNet .\agent.cmd --model sonnet
    Assert-Equal $LASTEXITCODE 7 'returns the exit code of the agent'
    Assert-Equal (Get-Content args.txt) '--model sonnet' 'passes the arguments to the agent'
    Assert-Equal (Get-Content tracked.txt) 'broken' 'the fake agent destroyed a file'
    $point = git for-each-ref refs/ai-safety-net --sort=-refname --count=1 --format='%(refname)'
    Assert-Equal (git show "${point}:ignored.txt") 'keep' 'saves an ignored file that Git tracks'
    Set-Location sub; git restore --source $point :/; Set-Location ..
    Assert-Equal (Get-Content tracked.txt) 'two, not committed' 'restores a change that was not committed'
    Assert-Equal (Get-Content new.txt) 'never added' 'restores a file that was never added'
    Assert-Equal (Get-Content sub\deep.txt) 'deep' 'restores a deleted file from a subfolder'
    Remove-Item args.txt
    Assert-Equal ((git status --porcelain) -join '|') ($before -join '|') 'keeps the staged files as they were'
    Assert-Equal @(git tag).Count 0 'adds no tags'

    # A command that does not exist must not look like an agent that ran and succeeded.
    $pointCount = @(git for-each-ref refs/ai-safety-net).Count
    Invoke-SafetyNet no-such-agent
    Assert-Equal ($LASTEXITCODE -ne 0) $true 'fails when the command does not exist'
    Assert-Equal @(git for-each-ref refs/ai-safety-net).Count $pointCount 'saves no restore point for a command that does not exist'

    # Git refuses to add an LF file when these two settings are on. The save must still work.
    git config core.autocrlf true; git config core.safecrlf true
    [IO.File]::WriteAllText("$repo\lf.txt", "one`ntwo`n")
    Invoke-SafetyNet cmd /c exit 0
    Assert-Equal $LASTEXITCODE 0 'saves when core.safecrlf is true'
    git config core.autocrlf false; git config --unset core.safecrlf

    # A linked worktree has its own index.
    git worktree add --quiet "$repo-worktree" -b side
    Set-Content "$repo-worktree\only-here.txt" 'side work'
    Push-Location "$repo-worktree"
    Invoke-SafetyNet cmd /c exit 0
    $point = git for-each-ref refs/ai-safety-net --sort=-refname --count=1 --format='%(refname)'
    Assert-Equal (git show "${point}:only-here.txt") 'side work' 'saves a linked worktree'
    Pop-Location
    git worktree remove --force "$repo-worktree"

    # A new computer often has no Git name and email.
    git config --unset user.name; git config --unset user.email; git config user.useConfigOnly true
    $env:GIT_CONFIG_GLOBAL = "$repo\no-global-config"; $env:GIT_CONFIG_NOSYSTEM = '1'
    Invoke-SafetyNet cmd /c exit 0
    Assert-Equal $LASTEXITCODE 0 'saves when Git has no name and email'
} finally {
    Remove-Item -Path Env:GIT_CONFIG_GLOBAL, Env:GIT_CONFIG_NOSYSTEM -ErrorAction SilentlyContinue
    Pop-Location
    Remove-Item -LiteralPath $repo -Recurse -Force
}
if ($Failed) { exit 1 }
