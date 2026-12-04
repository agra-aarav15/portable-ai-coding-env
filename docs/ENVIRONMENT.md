# USB environment layout

This describes the build that was assembled on the removable drive. Only the safe, reusable pieces are committed here; large runtimes and live credentials are not.

## Layout

```text
<USB>:\
  start_env.bat
  launch_antigravity.bat
  start_rustdesk.bat
  verify_env.bat
  runtimes\node
  runtimes\git
  runtimes\python
  agents\claude-code
  agents\deepseek-harness
  agents\proxy\9router\app
  agents\proxy\AppData\Roaming\9router
  agents\configs\.env              # NOT committed
  agents\configs\.env.template
  agents\configs\claude\settings.json
  agents\configs\npmrc
  agents\configs\pip.ini
  ide\Antigravity\app
  ide\Antigravity\extensions
  projects\leadforge
  projects\noova
  RustDesk\app
  home
  temp
```

All launchers derive the root from `%~d0`; they do not hardcode a drive letter. This keeps the build working if Windows assigns a different letter at school.

## Observed versions

| Component | Version |
| --- | --- |
| Node.js | 26.14.0 x64 |
| PortableGit | 2.56.1.windows.2 x64 |
| Python | 3.15.2 embeddable x64 |
| pip | 26.3 |
| Claude Code CLI | 2.1.178 |
| 9Router | 0.5.119 |
| Antigravity | 44.9.1 |
| RustDesk | 1.5.3 x64 |

## Important portability limits

- RustDesk's executable runs from the USB, but its device ID, permanent password, and config are stored in the Windows user profile under `%APPDATA%\RustDesk`, not on the USB.
- The portable 9Router must own `127.0.0.1:20128`. If an installed 9Router already owns that port, the portable copy will not start.
- The DeepSeek Harness bootstrap pins Node 24.21.0 and was not fully completed.
- The Antigravity extension manifest was still missing after the extensions were copied.

See `BUILD.md` for the rebuild outline.
