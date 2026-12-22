# SPDX-License-Identifier: MIT
# Saves a Git restore point, then starts an AI coding CLI. Guide: docs/ai-safety-net.md
#   Start:  .\ai-safety-net.ps1 claude      or  .\ai-safety-net.ps1 aider --model sonnet
#   List:   git for-each-ref refs/ai-safety-net
#   Look:   git diff <restore point>
#   Undo:   git restore --source <restore point> :/
# It saves tracked, changed and new files. It does not save files that .gitignore lists.
# Your branch, staged files and tags do not change. "git push" does not send the restore points, but "git push --mirror" does.
$ErrorActionPreference = 'Stop'
$root = git rev-parse --show-toplevel
if (-not $root -or -not $args) { throw 'Run this in a Git repository and name a command, for example: .\ai-safety-net.ps1 claude' }
if (-not (Get-Command $args[0] -ErrorAction SilentlyContinue)) { throw "Cannot find the command '$($args[0])'. Nothing was saved or started." }
$index = git rev-parse --path-format=absolute --git-path index
# Git works on a copy of the index, so your staged files do not change.
$env:GIT_INDEX_FILE = Join-Path $env:TEMP "ai-safety-net-$PID.index"
try {
    if (Test-Path -LiteralPath $index) { Copy-Item -LiteralPath $index -Destination $env:GIT_INDEX_FILE }
    # With core.safecrlf on, Git can refuse to add a file because of its line endings.
    git -c core.safecrlf=false -C $root add --all
    if ($LASTEXITCODE) { throw 'Git could not save the folder. The agent did not start.' }
    $parent = @(git rev-parse --verify --quiet HEAD | ForEach-Object { '-p', $_ })
    $commit = git -c user.name=ai-safety-net -c user.email=ai-safety-net@localhost commit-tree (git write-tree) @parent -m "Before $($args[0])"
    if ($LASTEXITCODE -or -not $commit) { throw 'Git could not save the restore point. The agent did not start.' }
    $point = 'refs/ai-safety-net/{0:yyyyMMdd-HHmmss-fff}' -f (Get-Date)
    # The zeros tell Git to stop if a restore point with this name exists.
    git update-ref $point $commit ('0' * $commit.Length)
    if ($LASTEXITCODE) { throw 'Git could not save the restore point. The agent did not start.' }
} finally { Remove-Item -Path $env:GIT_INDEX_FILE, Env:GIT_INDEX_FILE -ErrorAction SilentlyContinue }
Write-Output "Restore point saved. See changes: git diff $point"
Write-Output "To go back: git restore --source $point :/"
$ErrorActionPreference = 'Continue'
$rest = @($args | Select-Object -Skip 1)
& $args[0] @rest
exit $LASTEXITCODE
