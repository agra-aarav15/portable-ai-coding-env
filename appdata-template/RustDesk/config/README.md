# RustDesk config

RustDesk creates `RustDesk.toml`, `RustDesk2.toml`, and logs under `%APPDATA%\RustDesk` on the host. The ID and permanent-password material live there, not on the USB.

`RustDesk.toml.example` documents the shape only. It is not valid for a real login and contains no secret.

To configure the host:

1. Launch RustDesk once.
2. Put the private password in `C:\Tools\RustDesk\credentials.txt`.
3. Run `host\configure_host.ps1`.

The script generates the real `password` and `salt` values and writes them into the host config.
