# SPDX-License-Identifier: MIT
# Saves a Git restore point, then starts an AI coding CLI.
#   Start:  .\ai-safety-net.ps1 claude      or  .\ai-safety-net.ps1 aider --model sonnet
#   List:   git for-each-ref refs/ai-safety-net
#   Undo:   git restore --source <restore point> :/
# It saves tracked, changed and new files. It does not save files that .gitignore lists.
# Your branch, staged files and tags do not change, and "git push" does not send the restore points.
$ErrorActionPreference = 'Stop'
$root = git rev-parse --show-toplevel
if (-not $root -or -not $args) { throw 'Run this in a Git repository and name a command, for example: .\ai-safety-net.ps1 claude' }
$index = git rev-parse --path-format=absolute --git-path index
$env:GIT_INDEX_FILE = Join-Path $env:TEMP "ai-safety-net-$PID.index"
try {
    if (Test-Path -LiteralPath $index) { Copy-Item -LiteralPath $index -Destination $env:GIT_INDEX_FILE }
    git -C $root add --all
    if ($LASTEXITCODE) { throw 'Git could not save the folder. The agent did not start.' }
    $parent = @(git rev-parse --verify --quiet HEAD | ForEach-Object { '-p', $_ })
    $commit = git commit-tree (git write-tree) @parent -m "Before $($args[0])"
    $point = 'refs/ai-safety-net/{0:yyyyMMdd-HHmmss-fff}' -f (Get-Date)
    git update-ref $point $commit
    if ($LASTEXITCODE) { throw 'Git could not save the restore point. The agent did not start.' }
} finally { Remove-Item -Path $env:GIT_INDEX_FILE, Env:GIT_INDEX_FILE -ErrorAction SilentlyContinue }
Write-Output "Restore point saved. To go back: git restore --source $point :/"
$ErrorActionPreference = 'Continue'
$rest = @($args | Select-Object -Skip 1)
& $args[0] @rest
exit $LASTEXITCODE
