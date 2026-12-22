# Messy Bun, a Windows app for Claude Code and Codex

Messy Bun runs Claude Code and Codex in one Windows desktop app. It has multi-account switching in the middle of a chat, refuses to send a Work folder to a Personal account, and saves Git restore points before an agent edits your files.

[![Messy Bun demo. Claude Code reaches 97% of its 5 hour limit, the chat moves to Codex, and Codex writes the missing test](assets/demo.webp)](https://github.com/AhmaadKaleeem/messy-bun-releases/releases/tag/v0.1.0-beta.1)

[Get the Windows beta](https://github.com/AhmaadKaleeem/messy-bun-releases/releases/tag/v0.1.0-beta.1) | [Download the 30 second film with sound](https://github.com/AhmaadKaleeem/messy-bun-releases/raw/main/assets/launch-film.mp4) | [Setup guide](docs/setup.md) | [Changelog](docs/CHANGELOG.md)

## Why use this

- **Keep client work off your personal account.** Label each folder and each account Work or Personal. Messy Bun refuses to send a Work folder to an account that you have not marked Work. An unlabeled folder counts as Work.
- **Switch provider in the middle of a chat.** Move a chat from Claude Code to Codex, or to another account, between turns. The next agent gets the recent turns, plus a short summary when the chat is long.
- **Get your files back.** Before an agent that can edit starts work, Messy Bun saves the folder to a private Git store outside your repository. Undo one change and keep the others, or restore files from an earlier point. Your branch, staging area and history do not change.
- **Your chats stay on your PC.** Chats, account profiles and restore points are stored on your computer. Your prompts and code go to Claude Code or Codex under your own account.
- **Made for Windows 11.** The app is built with Rust and Tauri. The 30.7 MB installer needs no administrator rights.

| Move the chat | Undo one change | Keep client code apart |
|---|---|---|
| ![A chat that started in Claude Code continues in Codex, which adds the test](assets/switch-account.webp) | ![A code review in Messy Bun with an Undo button for one changed file](assets/undo-change.webp) | ![Work and Personal labels for folders and for Claude Code accounts](assets/work-folder.webp) |

## Quick Start

You need Windows 11, [Git](https://git-scm.com/downloads/win), and Claude Code, Codex or both.

1. Download the [install script](scripts/install.ps1) and run it. It downloads the beta installer, checks its SHA-256 hash, and starts it only if the hash is correct.

   ```powershell
   Invoke-WebRequest https://raw.githubusercontent.com/AhmaadKaleeem/messy-bun-releases/main/scripts/install.ps1 -OutFile install.ps1 -UseBasicParsing
   powershell -ExecutionPolicy Bypass -File .\install.ps1
   ```

2. Open Messy Bun, choose **Accounts**, and add a Claude Code or Codex account. You sign in on the provider's own page. Messy Bun never sees your password.
3. Choose **Add folder**, label it Work or Personal, and send your first message. A new folder is read-only until you trust it.

This is a beta, and the installer is not code signed yet. If you download it by hand, Windows SmartScreen shows a warning. The [setup guide](docs/setup.md) covers the hash check, updates, removal and the known limits.

## Integrations

- **Claude Code CLI.** Messy Bun runs the Claude Code that is installed on your computer, with your own login, permission prompts and usage limits.
- **Codex CLI.** Codex runs in the same window and the same chat list, so you can start in one agent and continue in the other.
- **Cursor IDE.** Open the same folder in Cursor and keep editing while an agent works in Messy Bun. Messy Bun does not control Cursor's own agent.
- **Aider.** Aider runs in your terminal on the same Git repository. Messy Bun does not start Aider, but the script below adds a restore point to it.

### Git restore points for any AI CLI

[`scripts/ai-safety-net.ps1`](scripts/ai-safety-net.ps1) is a small MIT script that works without the app. It saves your repository, including changes you have not committed and new files, then starts the agent.

```powershell
.\ai-safety-net.ps1 claude
.\ai-safety-net.ps1 aider --model sonnet
```

To go back, run the `git restore` command that it prints. The restore points are private Git refs, so your branches and tags stay clean.

The app is closed source. The scripts in this repository are open source under the [MIT License](LICENSE). Messy Bun is an independent project. Anthropic and OpenAI do not make or endorse it. Report a problem or ask for a feature in [Issues](https://github.com/AhmaadKaleeem/messy-bun-releases/issues).
