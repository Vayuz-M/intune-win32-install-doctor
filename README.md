# Intune Win32 Install Doctor

An agent skill that helps find out why a Microsoft Intune Win32 app failed to install.

Give your agent an error code, Intune Management Extension logs or the app's settings. It works out which stage failed, shows the evidence, suggests the smallest fix and explains how to verify it.

## Covers

- MSI, EXE and PSADT packages
- Detection rules and return codes
- SYSTEM account and 32-bit PowerShell problems

## Contents

| Path | Purpose |
|---|---|
| `SKILL.md` | The diagnosis workflow |
| `references/codes.md` | Return codes and error codes |
| `scripts/Get-ImeInstallEvents.ps1` | Read-only log reader |

## Use

Copy this folder into your agent's skills folder. For Claude Code, that is `~/.claude/skills/intune-win32-install-doctor`. Then ask, for example:

> My Intune app shows 0x87D1041C on every device, but it installed fine. What is wrong?

## Status

Early version. The log script has been tested on sample log entries in PowerShell 7 only, not yet on real device logs or in Windows PowerShell 5.1.

Logs can contain usernames, device names and tenant IDs. Remove them before sharing.
