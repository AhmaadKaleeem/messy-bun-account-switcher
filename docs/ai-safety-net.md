# Save a Git restore point before an AI agent starts

[`ai-safety-net.ps1`](../scripts/ai-safety-net.ps1) saves your Git repository and then starts an AI coding CLI. If the agent breaks something, one command brings your files back. The script is free, has the [MIT licence](../LICENSE) and does not need Messy Bun.

It works with any command that starts in PowerShell. The tests use a small fake agent and not a real one.

## Requirements

- Windows PowerShell 5.1 or PowerShell 7
- [Git](https://git-scm.com/downloads/win) 2.31 or later
- A folder that is a Git repository. For a new project, run `git init` first. You do not need a commit.

## Get the script

```powershell
Invoke-WebRequest https://raw.githubusercontent.com/AhmaadKaleeem/messy-bun-account-switcher/main/scripts/ai-safety-net.ps1 -OutFile ai-safety-net.ps1 -UseBasicParsing
```

Read it before you run it. It has fewer than 50 lines.

## Start an agent

Put your usual command after the script name:

```powershell
.\ai-safety-net.ps1 claude
.\ai-safety-net.ps1 codex
.\ai-safety-net.ps1 aider --model sonnet
```

If Windows says that running scripts is disabled, start it like this. The option applies only to this one command.

```powershell
powershell -ExecutionPolicy Bypass -File .\ai-safety-net.ps1 claude
```

The script prints two commands before the agent starts:

```text
Restore point saved. See changes: git diff refs/ai-safety-net/20261223-101500-123
To go back: git restore --source refs/ai-safety-net/20261223-101500-123 :/
```

If the script cannot save the restore point, it stops and the agent does not start.

## Go back

1. List the restore points. The newest is last.

   ```powershell
   git for-each-ref refs/ai-safety-net
   ```

2. Look at what changed since the restore point:

   ```powershell
   git diff refs/ai-safety-net/20261223-101500-123
   ```

3. Restore one file or everything:

   ```powershell
   git restore --source refs/ai-safety-net/20261223-101500-123 -- src/app.js
   git restore --source refs/ai-safety-net/20261223-101500-123 :/
   ```

Read these points before you restore everything:

- Git overwrites the changes that you made after the restore point. Save them first if you need them. To do this, run `.\ai-safety-net.ps1 git status`.
- Git deletes a file that you added with `git add` or committed after the restore point.
- Git keeps a new file that was never added. Use `git status` to find these files, then delete the ones that you do not want.
- Your branch does not move. If the agent made commits, they stay in the history.

This also works after an agent runs `git reset --hard`.

## What it saves

It saves tracked files, changed files and new files. Your branch, staged files and tags do not change.

It does not save:

- files that `.gitignore` lists, such as `.env` or `node_modules`
- files outside the repository, databases, and changes on a server
- the files inside a submodule or another repository in the folder. Git saves only a link to the commit.

A new file with a secret goes into the restore point if `.gitignore` does not list the file. The restore point stays in your local `.git` folder. `git push` does not send it, but `git push --mirror` does.

There is no size limit. A large new file goes into the `.git` folder.

## Delete old restore points

The script does not delete restore points. To delete one:

```powershell
git update-ref -d refs/ai-safety-net/20261223-101500-123
```

To delete all of them:

```powershell
git for-each-ref --format='%(refname)' refs/ai-safety-net | ForEach-Object { git update-ref -d $_ }
```

Git removes the saved data later, when it cleans the repository.

## How it differs from the undo in each agent

Claude Code has `/rewind`. Its [documentation](https://code.claude.com/docs/en/checkpointing) says that it does not track a file that only Bash commands changed. The script saves the repository before the agent starts, so it covers these files. `/rewind` can go back to each message. The script makes one restore point for each start.

Aider makes a Git commit for its edits and has `/undo`. It also [commits your uncommitted changes](https://aider.chat/docs/git.html) before it edits. The script makes no commit on your branch.

## How it works

The script copies the Git index to a temporary file and adds all files to that copy. It then writes a commit with `git commit-tree` and gives it a name in `refs/ai-safety-net/`. No branch points to that commit.

## Test it

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\ai-safety-net.test.ps1
```

The test makes a temporary repository, breaks files in it and restores them.
