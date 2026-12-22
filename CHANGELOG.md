# Changelog

## 0.1.0-beta.1 (2026-12-22)

The first public beta for Windows 11. See the [release page](https://github.com/AhmaadKaleeem/messy-bun-account-switcher/releases/tag/v0.1.0-beta.1).

### The app

- Run Claude Code and Codex with several accounts. Each account has its own local profile.
- Move a chat to another account or provider between turns.
- Label folders and accounts Work or Personal. A Work folder refuses a Personal account.
- Keep or undo each file change. Restore files from a restore point.
- Use local Git in the app.
- Install new versions from the title bar. The first build of beta 1 does not have this function.

### This repository

- Add `scripts/install.ps1`. It replaces `Install-MessyBun.ps1`, which needed a signed installer.
- Add `scripts/ai-safety-net.ps1`, which saves a Git restore point before an AI CLI starts.
- Add the setup guide and the launch film.
- Rename the repository from `messy-bun-releases` to `messy-bun-account-switcher`. The old links still work.
