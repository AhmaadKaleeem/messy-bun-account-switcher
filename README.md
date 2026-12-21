# Messy Bun: Local-First AI Agent Safety Harness for Windows

<img src="assets/mark.png" alt="Messy Bun logo" width="96" height="96">

Messy Bun is a Windows desktop workspace for Claude Code and Codex. It uses native browser sign-in, keeps provider profiles separate, and lets you choose an account or provider between turns in a chat. Work and Personal labels control which profiles can use a folder through Messy Bun.

## Why use this

- Multi-account switching. Choose a signed-in Claude Code or Codex profile between turns and keep relevant chat context.
- Folder isolation. Work folders block Personal profiles under the default local policy. An unlabeled folder counts as Work.
- Restore points and local Git. Review supported changes and restore files from an available checkpoint. Checkpoints cover supported write operations and have documented limits.
- Windows desktop workflow. Open a folder, choose a provider, review approvals, and inspect changes from one window.

## Quick Start

A public Windows installer is pending qualification. When a signed release is published, download the installer and its SHA-256 sidecar from Releases, or use the PowerShell script in this repository. The script checks the release checksum and the expected signer before launch.

After installation, open Messy Bun, select a folder, and use Add account to sign into Claude Code or Codex on the provider's site. Review the folder and profile labels before sending a message.

## Integrations and Compatibility

Claude Code and Codex CLI are the native provider integrations. You can open a local Git project in your existing editor, including Cursor. Messy Bun uses its Claude Code or Codex integration to send messages. Aider and Cursor agent integration are outside the current release scope.

Work and Personal labels govern requests made by Messy Bun. Device-wide controls require policies outside the application.

## Distribution

This repository holds Windows distribution documentation, release notes, and installer verification. See the [changelog](CHANGELOG.md) for availability.
