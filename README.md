# Messy Bun

Messy Bun is a Windows desktop app that runs both Claude Code and Codex. You can move a chat from one to the other and carry on from where you were, and you can keep your work and personal accounts apart. It saves a Git restore point before an agent edits your files, and your chats stay on your PC.

[![Messy Bun demo. Claude Code reaches 97% of its 5 hour limit, the chat moves to Codex, and Codex writes the missing test](assets/demo.webp)](https://github.com/AhmaadKaleeem/messy-bun-account-switcher/releases/latest)

Here Claude Code is at 97% of its 5 hour limit, so the chat moves to Codex, which writes the missing test.

[Get the Windows beta](https://github.com/AhmaadKaleeem/messy-bun-account-switcher/releases/latest) | [Setup guide](docs/setup.md) | [Fix a problem](docs/troubleshooting.md) | [Changelog](CHANGELOG.md) | [Download the 30 second film with sound](https://github.com/AhmaadKaleeem/messy-bun-account-switcher/raw/main/assets/launch-film.mp4)

## Install

You need Windows 11, [Git](https://git-scm.com/downloads/win), and Claude Code or Codex (or both). Paste this into PowerShell:

```powershell
Invoke-WebRequest https://raw.githubusercontent.com/AhmaadKaleeem/messy-bun-account-switcher/main/scripts/install.ps1 -OutFile install.ps1 -UseBasicParsing
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

[The script](scripts/install.ps1) gets the latest release (31 MB) and runs the installer only if its SHA-256 hash matches. You don't need admin rights. The beta isn't code signed yet, so if you download the installer by hand, Windows SmartScreen will warn you.

Then open **Accounts**, add an account and sign in on the provider's own page. Choose **Add folder**, label it Work or Personal, and send a message. New folders are read-only until you trust them. When a new version comes out, an update button appears in the title bar.

If you add a work and a personal account from the same provider, sign in to each one in its own browser profile or in an Incognito window. Otherwise your browser may sign you in to the first account again. The [setup guide](docs/setup.md#add-accounts) shows how.

## Switch between Claude Code and Codex mid-chat

Sign in to Claude Code and Codex once. Each one keeps its own sign-in and shows its own usage limits. To move a chat, pick the other one and send your next message. It gets up to the last 8 turns (long ones are shortened), plus the chat's summary if it has one.

At 80% of a limit, Messy Bun tells you, so you can move the chat before you're cut off. It never switches by itself.

![A chat that started in Claude Code continues in Codex, which adds the test](assets/switch-account.webp)

This has been tested with real accounts, in both directions.

## Keep work and personal accounts apart

Label each folder and each account Work or Personal. Messy Bun won't send a Work folder to an account you haven't marked Work, and a folder with no label counts as Work. This only covers what you send through Messy Bun. It can't stop you pasting code somewhere else.

![Accounts in Messy Bun with their labels, and the rule that a Work folder never goes to a Personal account](assets/work-folder.webp)

The two accounts can be from the same provider, such as a work and a personal Claude Code account. We've tested the app with two Claude Code accounts in the same chat, and with three Codex accounts in separate chats. Each kept its own sign-in and history. If a move between two Codex accounts goes wrong for you, please [open an issue](https://github.com/AhmaadKaleeem/messy-bun-account-switcher/issues).

People have asked for the same thing in Claude Desktop, where you have to sign out to change accounts. That [request](https://github.com/anthropics/claude-code/issues/18435) had 1,697 reactions in December 2026.

## Undo what an agent changed

Messy Bun saves your folder before an agent starts editing. If the save fails, the agent doesn't start. Afterwards you can undo one file and keep the rest, or restore files from an earlier point.

This works in folders that don't use Git. In folders that do, your branch, staged files and history stay as they were. Messy Bun doesn't save files over 10 MB, files Git ignores, or files with secret names such as `.env`.

![A code review in Messy Bun with an Undo button for one changed file](assets/undo-change.webp)

## Questions

### Can I use my work and personal Claude Code accounts on one PC?

Yes. Each account keeps its own sign-in and its own profile, and Messy Bun runs the Claude Code already on your PC. It doesn't change your usage limits. Your provider's terms apply to each account, so check them first.

### Does it see my password or my code?

You sign in on the provider's page, so Messy Bun never sees your password. Chats, account profiles and saved files stay on your PC. Your prompts and code go to Claude Code or Codex, under the account you picked. When the app starts, it checks GitHub for a new version. That check also counts how many PCs use the app, with no ID, account or chat data. The [security policy](SECURITY.md) explains what it sends and where.

### Does it work with Cursor or Aider?

You can keep the same folder open in Cursor or Aider while you use Messy Bun, but it doesn't run or control either of them. For Aider, use the script below. See [which tools work with it](docs/integrations.md).

### Is there a Mac or Linux version?

No. It's a Rust and Tauri app for Windows 11.

### Is it open source?

The app is closed source. The scripts in this repo are [MIT](LICENSE).

## Git restore point script for Claude Code, Codex and Aider

If you only want the undo part, [`ai-safety-net.ps1`](scripts/ai-safety-net.ps1) works without the app. It saves your repo, including new files and changes you haven't committed, and then starts the agent.

```powershell
.\ai-safety-net.ps1 claude
.\ai-safety-net.ps1 aider --model sonnet
```

It prints the `git restore` command that takes you back. Your branches and tags don't change. Files in `.gitignore` aren't saved. The [script guide](docs/ai-safety-net.md) shows how to get one file back and what it can't save.

## Help and feedback

Try [Fix a problem](docs/troubleshooting.md) first. If that doesn't help, or you want something Messy Bun doesn't do, [open an issue](https://github.com/AhmaadKaleeem/messy-bun-account-switcher/issues/new/choose). Report security problems [privately](SECURITY.md).

Messy Bun is an independent project. It isn't made or endorsed by Anthropic or OpenAI.
