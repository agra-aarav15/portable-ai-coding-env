# AppData inventory (sanitized)

Measured on the host on 2026-12-04. This is a summary only; no file contents, credentials, or databases are published.

| Scope | Files | Bytes | Raw publish |
| --- | ---: | ---: | --- |
| `%APPDATA%\RustDesk` | 29 | 36,666 | No |
| `%APPDATA%\RustDesk\config` | 5 | 3,526 | No |
| `%APPDATA%\RustDesk\log` | 24 | 33,140 | No |
| `%APPDATA%\9router` | 434 | 103,700,677 | No |
| `%APPDATA%\9router\auth` | 1 | 64 | No |
| `%APPDATA%\9router\db` | 5 | 16,068,608 | No |
| `%APPDATA%\9router\mitm` | 3 | 3,133 | No |
| `%APPDATA%\9router\runtime` | 418 | 32,396,163 | No |

## What is in those files

- RustDesk config: device ID, permanent-password hash and salt, network settings.
- RustDesk logs: connection IDs, timestamps, failures.
- 9Router auth: JWT and CLI secrets.
- 9Router db: provider accounts, routes, stored credentials.
- 9Router mitm: CA certificate and private key.
- 9Router runtime: reinstallable Node dependencies.

## Exact file list

Generate a names-and-sizes-only manifest:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\appdata-inventory.ps1
```

Output: `appdata-inventory.json` (git-ignored). It does not read file contents.

See [APPDATA.md](APPDATA.md) for the full policy and the safe template.
