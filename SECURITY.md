# Security

## No live secrets

This repository intentionally does not contain:

- the RustDesk permanent password
- `credentials.txt`
- `agents/configs/.env`
- provider API keys or 9Router tokens
- RustDesk runtime config or logs

The live password remains only on the laptop at:

`C:\Tools\RustDesk\credentials.txt`

Share it only through a private channel with people you trust.

## Public remote access is high risk

RustDesk gives full interactive control of the signed-in Windows desktop. Anyone with the ID and password can:

- read files, including API keys and browser sessions
- use the signed-in GitHub account
- change settings
- install software, subject to UAC

Do not post the password in a public repository, issue, gist, screenshot, or chat.

If the password leaks:

1. Change it in RustDesk.
2. Remove the `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` value and stop the app if access should end.
3. Rotate any API keys and GitHub credentials on the laptop.
4. Review GitHub audit logs.

## Limits

- No Windows service is installed.
- Unattended access works only while the user is signed in and RustDesk is running.
- At the Windows login screen after a reboot, no connection is possible.
- UAC secure-desktop prompts require a local click.

## USB

The USB is exFAT and unencrypted. Do not store the live password or API keys on it.
