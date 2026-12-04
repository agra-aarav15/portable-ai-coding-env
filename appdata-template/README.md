# AppData template (sanitized)

This directory is a safe skeleton for the portable state directories. It is not a copy of the live profile.

It intentionally contains no passwords, hashes, salts, tokens, databases, private keys, logs, or personal files.

Use it to understand where each application stores state. The applications create the real files on first run.

- `RustDesk/config/` - example TOML and field notes
- `9router/` - where the database, JWT secret, CLI secret, and MITM key live; none are included
- `home/` - how the portable launcher redirects the Windows profile folders

Never run a publish command against a real `%APPDATA%` tree.
