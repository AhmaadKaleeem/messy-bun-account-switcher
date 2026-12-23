# Changelog

## 0.1.0-beta.1 (2026-12-23)

The first public beta for Windows 11. See the [release page](https://github.com/AhmaadKaleeem/messy-bun-account-switcher/releases/tag/v0.1.0-beta.1).

We replaced the installer of beta 1 on 2026-12-23, so its SHA-256 hash is new. If your sidebar does not show `0.1.0-beta.1`, [install it again](docs/setup.md#if-you-have-an-earlier-build).

### The app

- Run Claude Code and Codex in one app. Each account has its own local profile.
- Move a chat between Claude Code and Codex, or to another account, between turns.
- Label folders and accounts Work or Personal. A Work folder refuses a Personal account.
- Keep or undo each file change. Restore files from a restore point.
- Use local Git in the app.
- Install new versions from the title bar.
- **Report a problem** opens the bug form on GitHub with the app version and recent event names filled in. You send the form yourself. It replaces **Copy diagnostics** from the earlier build.
- The update check counts how many PCs use the app. It sends no ID, account or chat data. The [security policy](SECURITY.md) explains how it works.

### This repository

- Add `scripts/install.ps1`. It finds the latest release, compares the installer with two hashes and checks a signature if there is one. It deletes the download when the installer closes.
- Add `scripts/ai-safety-net.ps1`, which saves a Git restore point before an AI CLI starts. It stops when the agent command does not exist. It saves when `core.safecrlf` is `true` and when Git has no name and email.
- An automatic test installs, opens and removes the app on new Windows 11 (ARM) and Windows Server 2025 computers.
- Add guides for setup, the restore point script, problems and supported tools. Add a security policy and issue forms.
- Add the demo, the film and the pictures. They show one Claude Code account and one Codex account.
- Rename the repository from `messy-bun-releases` to `messy-bun-account-switcher`. The old links still work.
