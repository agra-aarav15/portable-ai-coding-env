# AppData, secrets, and portable state

## Why the raw AppData is not published

`%APPDATA%` is not portable application data in the safe sense. On this laptop it contains live authentication material and personal state:

| Path | Why it must stay private |
| --- | --- |
| `%APPDATA%\RustDesk\config\RustDesk.toml` | Permanent-password hash and salt, device ID, network settings |
| `%APPDATA%\RustDesk\config\RustDesk2.toml` | Runtime state |
| `%APPDATA%\RustDesk\log\` | Connection logs and IDs |
| `%APPDATA%\9router\jwt-secret` | JWT signing secret |
| `%APPDATA%\9router\auth\cli-secret` | CLI authentication secret |
| `%APPDATA%\9router\db\data.sqlite` | Provider accounts, routes, and stored credentials |
| `%APPDATA%\9router\mitm\rootCA.key` | MITM certificate private key |
| `%APPDATA%\9router\runtime\node_modules` | Reinstallable dependencies, not state |

Publishing this directory as-is would expose the laptop, the GitHub login, the provider API keys, and any browser sessions reachable from the signed-in desktop.

## What is published instead

```text
appdata-template/
  README.md
  RustDesk/config/README.md
  RustDesk/config/RustDesk.toml.example
  9router/README.md
  home/README.md
```

The template contains no working password, salt, token, database, or private key. It documents the directory shape and the fields RustDesk/9Router create themselves.

## Safe inventory

`tools/appdata-inventory.ps1` enumerates relevant AppData files and writes only:

- relative path
- size
- last-write time

It does **not** read or copy file contents.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\appdata-inventory.ps1
```

Default output: `appdata-inventory.json`.

## How to recreate the portable state safely

1. Start RustDesk and let it create `%APPDATA%\RustDesk\config\RustDesk.toml`.
2. Put the private password in `C:\Tools\RustDesk\credentials.txt`.
3. Run `host\configure_host.ps1`; it writes the hash and salt itself.
4. Start 9Router and let it create its database and secrets.
5. Never copy the live `%APPDATA%` tree to Git or to the USB.

## If you need a full backup

Use a private, encrypted archive. Do not upload it to a public repository. Rotate every key and password first if the archive is ever exposed.
