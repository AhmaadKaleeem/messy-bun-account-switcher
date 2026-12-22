# SPDX-License-Identifier: MIT
# Checks ai-safety-net.ps1 in a temporary repository: a fake agent destroys files, then the restore point brings them back.
$ErrorActionPreference = 'Stop'
$net = Join-Path $PSScriptRoot 'ai-safety-net.ps1'
$repo = Join-Path $env:TEMP "ai-safety-net-test-$PID"
function Assert-Equal($Actual, $Expected, $Name) {
    if ("$Actual" -ne "$Expected") { throw "FAILED: $Name. Expected '$Expected' but got '$Actual'." }
    Write-Output "ok: $Name"
}
New-Item -ItemType Directory -Path "$repo\sub" | Out-Null
Push-Location $repo
try {
    git init --quiet
    git config user.name test; git config user.email test@example.com; git config core.autocrlf false
    Set-Content agent.cmd "@echo off`r`necho broken> tracked.txt`r`ndel new.txt sub\deep.txt`r`necho %1 %2> args.txt`r`nexit /b 7"
    Set-Content .gitignore 'ignored.txt'; Set-Content ignored.txt 'keep'; Set-Content tracked.txt 'one'; Set-Content sub\deep.txt 'deep'

    # A repository without a commit.
    powershell -NoProfile -ExecutionPolicy Bypass -File $net cmd /c exit 0 | Out-Null
    Assert-Equal @(git for-each-ref refs/ai-safety-net).Count 1 'saves a repository that has no commit'

    git add --all; git add --force ignored.txt; git commit --quiet -m first
    Set-Content tracked.txt 'two, not committed'; Set-Content new.txt 'never added'; Set-Content staged.txt 'staged'; git add staged.txt
    $before = git status --porcelain
    powershell -NoProfile -ExecutionPolicy Bypass -File $net .\agent.cmd --model sonnet | Out-Null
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
} finally {
    Pop-Location
    Remove-Item -LiteralPath $repo -Recurse -Force
}
