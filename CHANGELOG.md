# Changelog

## 0.1.0-beta.2 (2026-12-23)

See the [release page](https://github.com/AhmaadKaleeem/messy-bun-account-switcher/releases/tag/v0.1.0-beta.2).

- **Report a problem** replaces **Copy diagnostics**. It opens the bug form on GitHub with the app version and recent event names filled in. You send the form yourself.
- The update check now counts how many PCs use the app. It sends no ID, account or chat data. The [security policy](SECURITY.md) explains how it works.
- The sidebar and Windows show the full version, `0.1.0-beta.2`.
- Beta 1 cannot update itself to beta 2. See [From beta 1 to beta 2](docs/setup.md#from-beta-1-to-beta-2).

## Repository changes after 0.1.0-beta.1 (2026-12-23)

The app and its installer did not change.

- `scripts/install.ps1` finds the latest release. It compares the installer with two hashes, checks a signature if there is one, and deletes the download when the installer closes.
- `scripts/ai-safety-net.ps1` now works in three cases that failed. It stops when the agent command does not exist. It saves when `core.safecrlf` is `true` and when Git has no name and email.
- An automatic test installs, opens and removes the app on new Windows 11 (ARM) and Windows Server 2025 computers.
- Add guides for the restore point script, for problems and for supported tools. Add a security policy and issue forms.
- Make the demo, the film and the pictures again. They show one Claude Code account and one Codex account.

## 0.1.0-beta.1 (2026-12-22)

The first public beta for Windows 11. See the [release page](https://github.com/AhmaadKaleeem/messy-bun-account-switcher/releases/tag/v0.1.0-beta.1).

### The app

- Run Claude Code and Codex in one app. Each account has its own local profile.
- Move a chat between Claude Code and Codex, or to another account, between turns.
- Label folders and accounts Work or Personal. A Work folder refuses a Personal account.
- Keep or undo each file change. Restore files from a restore point.
- Use local Git in the app.
- Install new versions from the title bar. The first build of beta 1 does not have this function.

### This repository

- Add `scripts/install.ps1`. It replaces `Install-MessyBun.ps1`, which needed a signed installer.
- Add `scripts/ai-safety-net.ps1`, which saves a Git restore point before an AI CLI starts.
- Add the setup guide and the launch film.
- Rename the repository from `messy-bun-releases` to `messy-bun-account-switcher`. The old links still work.
