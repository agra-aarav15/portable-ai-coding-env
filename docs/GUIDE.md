# Full setup and usage guide

This is the end-to-end guide for the portable Windows USB build and its RustDesk remote-access layer.

**Public host ID:** `90710411`

> The live password is private. It is not in this repository and is not on the USB. Read it from `C:\Tools\RustDesk\credentials.txt` on the laptop and share it only with people you trust.

## 1. What the build contains

| Layer | Purpose |
| --- | --- |
| Portable Node, Git, Python | Run coding tools without installing them on the school PC |
| Claude Code and DeepSeek Harness | Coding agents |
| 9Router | Local OpenAI-compatible proxy at `127.0.0.1:20128` |
| Antigravity | Electron IDE, portable data and extensions |
| RustDesk | Remote control of the laptop |
| `projects` | Working folders carried on the drive |

See [ENVIRONMENT.md](ENVIRONMENT.md) for the exact tree and versions. See [BUILD.md](BUILD.md) for the rebuild outline.

The full 1+ GB runtime tree is not in this Git repository; the release contains the RustDesk client. The USB was detached when this repository was published.

## 2. Host laptop: one-time setup

The host is the Windows laptop that will be controlled.

### 2.1 Confirm the files exist

```text
C:\Tools\RustDesk\app\RustDesk.exe
C:\Tools\RustDesk\app\data\app.so
C:\Tools\RustDesk\credentials.txt
```

`data\app.so` is required. Without it RustDesk starts but cannot create its UI.

### 2.2 Create the private credentials file

`C:\Tools\RustDesk\credentials.txt` should contain exactly:

```text
RustDesk unattended access
ID=90710411
PASSWORD=<your-private-password>
```

Use a long random password. Do not place this file on the USB drive.

### 2.3 Apply the permanent password

Launch RustDesk once so it writes its config, close it, then run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Tools\RustDesk\configure_host.ps1
```

This does **not** require admin. It:

- stops the running app
- writes the permanent password in RustDesk 1.5.3's `01` storage format
- writes a matching 32-character salt
- creates the `HKCU` startup entry with `--tray`
- starts the app in the tray
- prints the ID and verification flags, never the password

Expected output includes:

```text
PROC=RUNNING PID=...
ID=90710411
CONFIG_HASH_OK=True
CONFIG_SALT_OK=True
RUN_KEY_OK=True
```

### 2.4 Confirm the startup entry

```powershell
Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name RustDesk
```

Expected value:

```text
"C:\Tools\RustDesk\app\RustDesk.exe" --tray
```

### 2.5 Keep the host awake on AC

```bat
powercfg /change standby-timeout-ac 0
powercfg /change hibernate-timeout-ac 0
powercfg /change disk-timeout-ac 0
powercfg /setacvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 0
powercfg /setactive SCHEME_CURRENT
```

On the current laptop: AC standby, hibernate, and disk timeouts are `0`; AC lid close does nothing; battery lid close still sleeps.

### 2.6 Understand the service limitation

No Windows service is installed. That requires elevation and was outside the no-admin flow. As a result:

- the laptop is reachable while `AUSU` is signed in and RustDesk is running
- after a reboot or logoff, the login screen is not reachable
- UAC secure-desktop prompts still need someone at the laptop

## 3. USB client: prepare the drive

1. Download `RustDesk-1.5.3-portable.zip` from the [release](https://github.com/agra-aarav15/portable-ai-coding-env/releases/tag/v1.5.3).
2. Extract it so these exist:

```text
<USB>:\RustDesk\app\RustDesk.exe
<USB>:\RustDesk\app\data\app.so
```

3. Copy `start_rustdesk.bat` from the repository root to `<USB>:\`.
4. Confirm the launcher does not hardcode a drive letter; it uses `%~d0`.

Do not copy `credentials.txt`, `.env`, or any 9Router database to the USB.

## 4. Connect from the school PC

1. Insert the USB drive.
2. Run `<USB>:\start_rustdesk.bat`.
3. Enter ID `90710411`.
4. Enter the private password supplied by the owner.

No installer and no admin rights are needed on the school PC.

If the school blocks executables from removable media, use the RustDesk web client from a browser. If the school network blocks the connection, use a phone hotspot.

## 5. Verification checklist

### On the laptop

```powershell
& 'C:\Tools\RustDesk\app\RustDesk.exe' --get-id
Get-Process -Name RustDesk
Get-Service -Name RustDesk -ErrorAction SilentlyContinue
```

Expected: ID `90710411`, one running process, no service. The process may show no main window in tray mode.

### On the USB

```text
RustDesk\app\RustDesk.exe
RustDesk\app\data\app.so
```

`data\app.so` should be about 13.7 MB.

### End to end

Make one real connection from the school PC before relying on it. A running process and a valid config do not prove the network path works.

## 6. Troubleshooting

| Symptom | Check |
| --- | --- |
| `RustDesk is missing from ...` | The ZIP was not extracted to `RustDesk\app`. |
| `runtime is incomplete: data\app.so is missing` | Re-extract the release or run `host\repair_usb.ps1`. |
| `Unable to start engine without AOT data` | Same missing `data\app.so`. |
| `RustDesk is already running` | Expected single-instance behavior. |
| Cannot connect at school | Test TCP/UDP 21115-21119 outbound; try a hotspot. |
| Connects, then drops when lid closes | Laptop is on battery; DC lid close sleeps. Keep it on AC. |
| Cannot connect after reboot | No service; someone must sign in locally first. |
| UAC prompt freezes the remote session | Secure desktop requires a local click. |
| `start_9router.bat` does nothing | Port `20128` is already owned, usually by an installed 9Router. |
| Password rejected | Confirm `credentials.txt` and `RustDesk.toml` hash/salt values; rerun `configure_host.ps1`. |

## 7. AppData handling

Raw `%APPDATA%` is **not** published. It contains live secrets and personal state.

Relevant host locations:

```text
%APPDATA%\RustDesk\config\RustDesk.toml
%APPDATA%\RustDesk\config\RustDesk2.toml
%APPDATA%\9router\jwt-secret
%APPDATA%\9router\auth\cli-secret
%APPDATA%\9router\db\data.sqlite
%APPDATA%\9router\mitm\rootCA.key
```

These must stay private. Use [APPDATA.md](APPDATA.md) and the safe `appdata-template` directory instead.

## 8. Security rules

- Never commit the real password, `.env`, API keys, `credentials.txt`, or 9Router data.
- A public RustDesk password is equivalent to handing over the signed-in desktop and every credential available to that user.
- If the password leaks, change it and rotate API keys and GitHub credentials.
- Keep the USB physically secure; it is unencrypted.

## 9. Rebuild

See [BUILD.md](BUILD.md). The build is not fully automated, and two known items remain incomplete:

- DeepSeek Harness `lib\bin.js`
- Antigravity extension manifest
