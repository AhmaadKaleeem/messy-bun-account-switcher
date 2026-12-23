# Set up Messy Bun on Windows

## Before you start

- Use Windows 11.
- Install [Git](https://git-scm.com/downloads/win).
- Install Claude Code, Codex or both. Messy Bun finds them on your computer. If it finds none, the **Accounts** page can install them with WinGet.

## Install with the script

1. Download [`install.ps1`](../scripts/install.ps1) and read it.
2. Run it:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\install.ps1
   ```

The script does these steps:

1. It asks GitHub for the latest release.
2. It downloads the installer to `%LOCALAPPDATA%\MessyBunSetup`.
3. It compares the SHA-256 hash with the hash in the release and the hash that GitHub calculated.
4. It starts the installer only if the hashes are the same. If they are not, it deletes the file.
5. It deletes the download when the installer closes.

The script does not need administrator rights and does not change a Windows security setting. The installer puts the app in your own user folder.

- To see what the script would do, add `-WhatIf`.
- To download and check the installer without starting it, add `-DownloadOnly`. The file stays in the folder.
- To use another folder, add `-Directory` and the path.

## Install by hand

1. Download `MessyBun-Setup.exe` from the [release page](https://github.com/AhmaadKaleeem/messy-bun-account-switcher/releases).
2. Compare its hash with the hash in the release notes:

   ```powershell
   (Get-FileHash .\MessyBun-Setup.exe -Algorithm SHA256).Hash
   ```

3. If the hash is the same, start the installer.

The beta is not code signed, so Windows SmartScreen shows a warning. A correct hash proves that the file is the released file. It does not replace a signature.

## Add accounts

1. Open **Accounts**. Add each account that you use, for example Claude Code and Codex, or a work and a personal account.
2. Sign in on the provider's own page. Messy Bun never sees your password.
3. Sign in to each account in its own browser profile or in a private window. Chrome calls this window Incognito. Edge calls it InPrivate.
4. Before you approve, make sure that the page shows the correct account.

Your normal browser window can still be signed in to the first account. If you use that window again, you can add the first account twice.

The sign-in page always opens in your default browser. To move it to the other profile or the private window:

- For Codex, select **Copy link** in the sign-in window of Messy Bun. Open the link in the other profile or the private window.
- For Claude Code, Messy Bun has no link to copy. Copy the address from the page that opened, and open it in the other profile or the private window. You can also sign out of Claude in your browser and start again.

The terms and usage limits of each provider apply to your accounts.

## Label folders and accounts

- A folder counts as Work until you label it. An account counts as Personal until you label it.
- Messy Bun refuses to send a Work folder to a Personal account.
- An administrator can set the labels with a machine policy.

Labels control only the requests that Messy Bun sends. They do not stop copy and paste, a separate CLI or a changed program. To control hostile users, enforce access outside the app.

## Restore points

Messy Bun saves a folder before an agent that can edit starts work. If it cannot save the folder, the agent does not start.

A restore point does not include:

- files that Git ignores and does not track
- files larger than 10 MB
- files with common secret names, such as `.env` and `.pem`

A restore point cannot undo an action outside the folder.

## Update

Messy Bun looks for a new version on GitHub when it starts. If there is one, the title bar shows an update button. Select it to install the new version. The button is off while a chat runs, because the update restarts the app. The app installs only an update that has the Messy Bun update signature.

### If you have an earlier build

We replaced the installer of beta 1 on 2026-12-23. The bottom of the sidebar must show `0.1.0-beta.1`. An earlier build calls itself `0.1.0`. That number is higher, so the earlier build shows no update button. Install again by hand one time:

1. Close Messy Bun.
2. Download [`install.ps1`](../scripts/install.ps1) again and run it.
3. The installer says that a newer version is already installed. Select **Do not uninstall** and continue.

The installer replaces the app and keeps your chats, accounts and settings.

## Remove

Open **Settings > Apps > Installed apps** in Windows and uninstall Messy Bun Agent. Your chats stay on the computer unless you select the option to delete the app data.

## Known limits of the beta

- The installer is not code signed.
- An automatic test installs, opens and removes the app on new Windows 11 (ARM) and Windows Server 2025 computers. It does not sign in or send a message.
- A build of beta 1 from before 2026-12-23 cannot update itself. See [If you have an earlier build](#if-you-have-an-earlier-build).
- We tested two Claude Code accounts in the same chat, and three Codex accounts in separate chats. We have no test yet of a move from one Codex account to another in the same chat.
- There is no version for macOS or Linux.
