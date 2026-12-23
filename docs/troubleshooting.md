# Fix a problem with Messy Bun

## Installation

### "Running scripts is disabled on this system"

Windows blocks scripts by default. Start the script with this command. The option applies only to this one command and does not change a Windows setting.

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

If it is still blocked, your organisation controls the setting. Ask your administrator.

### "GitHub did not give the latest release"

The script asks GitHub for the latest version. GitHub allows 60 of these requests in one hour from one network. Wait, or download the installer from the [release page](https://github.com/AhmaadKaleeem/messy-bun-account-switcher/releases).

### "The SHA-256 hash is wrong"

The file is not the released file, or the download stopped early. The script deleted it. Run the script again. If you see the message again, do not install the file. [Tell us](https://github.com/AhmaadKaleeem/messy-bun-account-switcher/issues) and copy the full message.

### Windows shows a blue SmartScreen warning

The installer is not code signed yet, so Windows does not know who made it. Check the hash first. The [setup guide](setup.md#install-by-hand) shows how. If the hash is not the same, do not start the file. Do not turn SmartScreen off.

## Accounts

### "Not installed on this computer"

Messy Bun cannot find Claude Code or Codex.

1. Open **Accounts**.
2. Select **Install**. Messy Bun installs the tool with WinGet in a new window. You can also install it yourself from the [Claude Code](https://code.claude.com/docs) or [Codex](https://developers.openai.com/codex/cli) page.
3. Select **Check again**.

### The second account is the same as the first

Your browser was still signed in to the first account. Remove the second account. Add it again, and sign in from another browser profile or a private window. See [Add accounts](setup.md#add-accounts).

### "Personal accounts cannot access this Work folder"

This is the Work and Personal check. A folder counts as Work and an account counts as Personal until you label them. To change a label, select the button that shows both labels, for example **Work folder · Personal account**. Label the folder Personal only if it has no work files. Label the account Work only if it belongs to your work.

### The new account does not know what the chat was about

A new account gets up to the last 8 turns, and long turns are shortened. It also gets the summary of the chat, if there is one. It does not get the full history. Tell it the facts that it needs in your next message.

## Files

### The agent only reads and suggests

A new folder is read-only. Below the message box, change **suggests changes** to **asks for approval**. Messy Bun then asks if you trust the folder. Trust only a folder that you know.

### "This folder has too many files for version history"

Messy Bun saves a folder before an agent edits it. The limit is 50,000 files. Add build output and downloaded packages to `.gitignore`, or choose a smaller folder.

### A file did not come back after an undo

A restore point does not include files over 10 MB, files that Git ignores, links, other repositories in the folder, or files with secret names such as `.env`. See [Restore points](setup.md#restore-points).

## Updates

### There is no update button

The button shows only when there is a new version. If the bottom of the sidebar does not show `0.1.0-beta.1`, you have an earlier build that cannot update itself. See [If you have an earlier build](setup.md#if-you-have-an-earlier-build).

### The update button is off

The update restarts the app, so the button is off while a chat runs. Wait for the answer or stop it.

## Report a problem

1. In Messy Bun, select **Report a problem** at the bottom of the sidebar. Your browser opens the form on GitHub. The app version, the system type, the log folder and up to 20 recent event names are filled in. They have no chats, project names or account names.
2. Tell us what happened and submit the form. You need a GitHub account, and the page is public.

If the app does not open, use the [same form](https://github.com/AhmaadKaleeem/messy-bun-account-switcher/issues/new?template=bug.yml) in your browser. An earlier build has **Copy diagnostics** instead. Paste its text into the form.

For a security problem, use the steps in the [security policy](../SECURITY.md).
