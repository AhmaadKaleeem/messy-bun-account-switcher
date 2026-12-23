# Which AI coding tools work with Messy Bun

| Tool | In the Messy Bun app | With the restore point script |
|---|---|---|
| Claude Code | Yes | Yes |
| Codex CLI | Yes | Yes |
| Aider | No | Yes |
| Cursor | No | No, unless you use its command line tool |
| Antigravity | Planned, no date | No |

## Claude Code and Codex

Messy Bun starts the Claude Code and Codex that are installed on your computer. It does not replace them. Each account keeps its own sign-in and its own profile folder. These functions were tested with real accounts:

- Send messages, stop an answer and continue a chat after a restart.
- Move one chat from Claude Code to Codex and back.
- Show the usage limits that the provider reports.
- Ask before a command or a file change, at the level that you choose for the folder.
- Show the files that an agent changed, and undo one of them.

In a folder that you trust, Messy Bun also loads the skills, plugins, hooks and MCP servers that you set up for these tools.

Two Claude Code accounts and three Codex accounts have answered in Messy Bun. On 22 December 2026, the two Claude Code accounts answered in the same chat. The three Codex accounts answered in separate chats. On 23 December 2026, an automated test moved a chat from one Codex account to another. The test ran the app's code without the window. The second account answered a question about the message to the first account. Each account kept its own sign-in and history.

## Aider

Messy Bun does not start or control Aider. You can use Aider in the same folder. Do not let two agents edit the same files at the same time.

To save a restore point before Aider starts, use the script:

```powershell
.\ai-safety-net.ps1 aider --model sonnet
```

See the [script guide](ai-safety-net.md).

## Cursor

Messy Bun does not start or control Cursor. You can keep the same folder open in Cursor and see the changes there. Cursor has its own accounts and limits. Messy Bun does not show them.

## Ask for another tool

[Open a feature request](https://github.com/AhmaadKaleeem/messy-bun-account-switcher/issues/new/choose) and tell us how you use the tool.

Claude Code is a product of Anthropic. Codex is a product of OpenAI. Messy Bun is an independent project, and neither company made or approved it.
