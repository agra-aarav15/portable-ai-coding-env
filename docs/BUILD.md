# Rebuild outline

This is the observed build recipe, not a single automated installer. It targets a Windows 10/11 x64 school PC and a removable USB drive.

## 1. Prepare the USB

- Use a removable drive with enough free space; the full build is over 1 GB.
- Keep the filesystem as shipped. The build used exFAT.
- Do not format internal `C:`-`F:` drives.
- All scripts must derive their root from `%~d0`, never a fixed letter.

## 2. Runtimes

1. Extract the official Node.js x64 ZIP to `runtimes\node`.
2. Extract PortableGit to `runtimes\git`.
3. Extract the Python embeddable x64 ZIP to `runtimes\python`.
4. In `runtimes\python`, uncomment `import site` in the `._pth` file.
5. Run `get-pip.py` with the portable Python.
6. Create `runtimes\python\Scripts\pip.cmd`:

```bat
@echo off
"%~dp0..\python.exe" -m pip %*
```

## 3. Agent tooling

- Install Claude Code under the portable Node prefix.
- Clone the Claude Code and DeepSeek Harness portable repositories under `agents`.
- Install 9Router under `agents\proxy\9router\app`.
- Copy the 9Router data directory to `agents\proxy\AppData\Roaming\9router`.
- Put non-secret settings under `agents\configs`: `npmrc`, `pip.ini`, `claude\settings.json`, and `.env.template`.
- Create the real `.env` locally. Never commit it.

## 4. Antigravity

- Copy the Antigravity application to `ide\Antigravity\app`.
- Copy extensions to `ide\Antigravity\extensions`.
- Launch with `--user-data-dir` and `--extensions-dir` pointed at the USB.

## 5. RustDesk

- Download the official RustDesk 1.5.3 Windows x64 installer.
- Extract the MSI with `msiexec /a` to obtain the full application files.
- Place the runtime at `RustDesk\app`, including `data\app.so`.
- Copy `start_rustdesk.bat` from this repository to the USB root.
- Use `host\repair_usb.ps1` to restore the runtime if `data\app.so` goes missing.

## 6. Launchers

Set `USB=%~d0` at the top of each launcher. Prepend the portable runtime directories to `PATH`, set `HOME`, `USERPROFILE`, `APPDATA`, `LOCALAPPDATA`, `TEMP`, and `TMP` to USB-local folders, and clear any inherited `ELECTRON_RUN_AS_NODE`.

## 7. Verify

- `where node`, `where git`, `where python`, and `where pip` resolve inside the USB tree.
- `claude --version` runs from the portable Node install.
- RustDesk starts from `RustDesk\app\rustdesk.exe` and its ID is stable.
- Power settings on AC: standby, hibernate, and disk timeouts are `0`; lid close does nothing.

## Known incomplete items

- DeepSeek Harness `lib\bin.js` was not produced.
- The Antigravity extension manifest was missing.
- RustDesk has no Windows service, so login-screen access is unavailable.
