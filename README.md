# Portable AI Coding Environment (Windows USB)

A zero-install, removable-drive coding setup for school Windows PCs. This repository publishes the safe, reusable pieces: the RustDesk portable access layer, host setup scripts, and the USB layout documentation.

**Start here:** [Full setup and usage guide](docs/GUIDE.md).

**Public host ID:** `90710411`

> **No live secrets are published.** The RustDesk password, `credentials.txt`, `.env`, provider API keys, and runtime logs are deliberately excluded. Share the password separately with people you trust. See [SECURITY.md](SECURITY.md).

## What is included

- `start_rustdesk.bat` - drive-relative portable RustDesk launcher.
- `host/configure_host.ps1` - writes a hashed permanent password and the current-user startup entry; no service install.
- `host/repair_usb.ps1` - restores the complete RustDesk runtime onto the removable drive. It defaults to `C:\Tools\RustDesk\portable_full`; pass `-SourceApp` if the extracted client is elsewhere.
- `host/fix_permanent_password.py` - advanced `01`-format password repair helper.
- `client/` - download instructions for the portable client release.
- `docs/GUIDE.md` - full end-to-end host, USB, school, verification, and troubleshooting guide.
- `docs/ENVIRONMENT.md` - USB layout and observed versions.
- `docs/BUILD.md` - rebuild outline.
- `docs/APPDATA.md` - why raw AppData is private and what is published instead.
- `docs/APPDATA_INVENTORY.md` - sanitized file counts and sizes only.
- `appdata-template/` - sanitized directory skeleton; no secrets.
- `tools/appdata-inventory.ps1` - writes a names-and-sizes-only manifest; it never reads file contents.

## Client quick start

1. Open the [Releases](https://github.com/agra-aarav15/portable-ai-coding-env/releases) page and download `RustDesk-1.5.3-portable.zip`.
2. Extract it so the USB contains `<USB>:\RustDesk\app\RustDesk.exe` and `<USB>:\RustDesk\app\data\app.so`.
3. Copy `start_rustdesk.bat` to the USB root.
4. Run `start_rustdesk.bat`. No installer and no admin rights are needed on the client PC.
5. Enter ID `90710411` and the password supplied privately by the owner.

If the school blocks executables from removable media, use the RustDesk web client from a browser instead.

## Host setup

The host is the Windows laptop being controlled. The scripts assume:

```text
C:\Tools\RustDesk\app\RustDesk.exe
C:\Tools\RustDesk\credentials.txt
```

`credentials.txt` must contain:

```text
RustDesk unattended access
ID=90710411
PASSWORD=<your-password>
```

Launch RustDesk once so its config exists, close it, then run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Tools\RustDesk\configure_host.ps1
```

That script:

- stops the running app
- writes the permanent password in RustDesk's current `01` format
- stores the matching 32-character salt
- creates `HKCU\Software\Microsoft\Windows\CurrentVersion\Run\RustDesk` with `--tray`
- starts the app in the tray
- prints the ID and verification status without printing the password

It intentionally does **not** install a Windows service. That requires elevation and is outside the no-admin client flow.

## Power settings for unattended use

On AC power:

```bat
powercfg /change standby-timeout-ac 0
powercfg /change hibernate-timeout-ac 0
powercfg /change disk-timeout-ac 0
powercfg /setacvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 0
powercfg /setactive SCHEME_CURRENT
```

The current laptop has AC standby/hibernate/disk set to never and AC lid close set to do nothing. On battery, lid close still sleeps.

## AppData

Raw `%APPDATA%` is **not** published. It contains live RustDesk password material, 9Router JWT/CLI secrets, its SQLite database, and the MITM private key. See [APPDATA.md](docs/APPDATA.md) and [APPDATA_INVENTORY.md](docs/APPDATA_INVENTORY.md).

`appdata-template/` documents the safe, non-secret shape only. The real files are created by the applications on first run.

## Honest limits

- **No Windows service.** Unattended access works only while `AUSU` is signed in and RustDesk is running.
- **No login-screen access after reboot.** Someone must sign in locally first.
- **UAC secure-desktop prompts still need a local click.**
- **RustDesk identity is not portable.** The executable runs from the USB, but the ID and password live in `%APPDATA%\RustDesk` on the laptop.
- **The full runtime tree is not in this repository.** The USB was detached when the repository was published; the 1+ GB runtime tree, agents, and Antigravity binaries are not committed.
- **DeepSeek Harness is incomplete.** Its final `lib\bin.js` was never produced.
- **Antigravity is incomplete.** The extension manifest was missing.
- **9Router needs port `20128`.** An installed 9Router that already owns the port prevents the portable copy from starting.

## Repository map

```text
start_rustdesk.bat
host/configure_host.ps1
host/repair_usb.ps1
host/fix_permanent_password.py
client/README.md
docs/GUIDE.md
docs/ENVIRONMENT.md
docs/BUILD.md
docs/APPDATA.md
docs/APPDATA_INVENTORY.md
appdata-template/
tools/appdata-inventory.ps1
SECURITY.md
```

## Security

Remote control of a signed-in Windows desktop is equivalent to handing someone the keyboard. The GitHub account and API keys on that desktop are reachable by anyone who can connect. Keep the password out of public channels and rotate credentials if it leaks.

## License

MIT. See [LICENSE](LICENSE).
