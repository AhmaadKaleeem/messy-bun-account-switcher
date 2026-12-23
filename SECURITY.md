# Security policy

## Report a problem

Do not open a public issue for a security problem. Use [Report a vulnerability](https://github.com/AhmaadKaleeem/messy-bun-account-switcher/security/advisories/new). Only the maintainer can read it.

Tell us the version, the steps, and what an attacker could do. Do not send passwords, keys or private code. One person maintains this project, so we do not promise a fixed answer time.

We fix problems in the latest release. Older versions do not get fixes.

## What the app sends and stores

- Your messages and the files that an agent reads go to the provider of the account that you selected. Claude Code or Codex sends them, not a Messy Bun server. We do not run a server for the app.
- You sign in on the provider's page. Messy Bun does not receive your password.
- Chats, account profiles and restore points stay on your computer. An administrator or another program with your user rights can read them.
- When the app starts, it asks GitHub for a new version. On the first start, and once a week after that, it asks for a copy of the same file with a different name. GitHub counts the downloads, so we know how many PCs use the app. The app sends no ID, account or chat data. GitHub sees your IP address, as it does for each download. We do not see it.
- When you select **Report a problem**, your browser opens a public form on GitHub. The app fills in its version, the system type, the log folder and up to 20 recent event names. You can read and change the text before you send it.
- When you search for connectors, the app sends your search words to the public MCP registry. If you let the app install Claude Code or Codex, it uses WinGet.
- Claude Code and Codex are separate programs. They can send their own usage data to their makers.

## What the app does not protect

- The Work and Personal labels control only the messages that you send through Messy Bun. They do not stop copy and paste or another program.
- In a folder that you trust, an agent can run commands and change files at the level that you selected. A restore point cannot undo an action outside the folder.
- Restore points leave out files with common secret names. A secret in a file with another name is saved.

## Check a download

- Download only from the [releases of this repository](https://github.com/AhmaadKaleeem/messy-bun-account-switcher/releases).
- Compare the SHA-256 hash of the installer with the `.sha256` file. `scripts/install.ps1` does this for you.
- The installer is not code signed. The hash shows that your file is the released file. It does not show who made it.
- The update button installs only a file that has the Messy Bun update signature.
