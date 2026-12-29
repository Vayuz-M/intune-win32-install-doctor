# Codes

## Contents

- Converting codes
- Intune default return codes
- Windows Installer (MSI) codes
- Intune and Windows codes
- PSADT codes

## Converting codes

- `0x8007xxxx` wraps a Win32 code. Convert the last four hex digits to decimal: `0x80070643` is `0x0643`, which is 1603.
- Intune sometimes shows a negative decimal. Convert it to hex: `'0x{0:X8}' -f -2016345060` gives `0x87D1041C`.

## Intune default return codes

| Code | Treated as |
|---|---|
| 0, 1707 | Success |
| 3010 | Soft reboot |
| 1641 | Hard reboot |
| 1618 | Retry: three times, five minutes apart |
| Anything else | Failed, unless the app defines it |

EXE installers choose their own codes. Check the vendor's documentation before applying the MSI table to an EXE.

## Windows Installer (MSI) codes

| Code | Meaning | First check |
|---|---|---|
| 1602 | User cancelled | Silent switches; a PSADT deferral |
| 1603 | Fatal error (generic) | Verbose MSI log: search `Return value 3` and read the lines above it |
| 1605 | Product not installed | Wrong product code in an uninstall command |
| 1618 | Another install in progress | What else was installing at that time |
| 1619 | Package could not be opened | File name, path, missing content in the package |
| 1620 | Package invalid | Corrupt or incomplete MSI |
| 1633 | Platform not supported | x86, x64 or ARM64 mismatch |
| 1638 | Another version already installed | Remove or upgrade the old version |
| 1641 | Success, restart started | Expected if mapped as hard reboot |
| 3010 | Success, restart needed | Expected if mapped as soft reboot |

1603 is a symptom, not a cause. Do not name a root cause without the MSI log.

## Intune and Windows codes

| Code | Meaning | First check |
|---|---|---|
| `0x87D1041C` | Not detected after a successful install | Detection rule; whether the user removed the app |
| `0x80070643` | Win32 1603 | See 1603 above |
| `0x80070005` | Access denied | Install behavior, permissions, security software |
| `0x80070002` | File not found | Install command, file name, working directory |
| `0x8000FFFF` | Unexpected error | Client logs; the cause varies |

For any other code, look it up in Microsoft's reference and do not guess:
https://learn.microsoft.com/en-us/troubleshoot/mem/intune/app-management/app-install-error-codes

## PSADT codes

Ranges: 60000-68999 are reserved for the toolkit; 69000-79999 are for custom codes, so look in the deployment script.

| Code | Usual meaning | First check |
|---|---|---|
| 60001 | Error in the deployment script | Toolkit log and script syntax |
| 60008 | v4: module failed to load or session failed to open | Module folder is in the package; toolkit log |

Published meanings of 60008 differ between toolkit versions. Confirm the version, then use the matching page at https://psappdeploytoolkit.com/docs
