#!/usr/bin/env python3
"""Rewrite the RustDesk permanent password in the current 01 storage format.

Requirements:
  - Windows
  - RustDesk 1.5.3
  - PyNaCl installed at C:\\Tools\\pynacl or already on sys.path
  - RustDesk closed
  - C:\\Tools\\RustDesk\\credentials.txt with ID= and PASSWORD= lines

The script prints only lengths and verification flags, never the password.
"""

from __future__ import annotations

import base64
import hashlib
import os
import re
import secrets
import sys
import winreg
from pathlib import Path

sys.path.insert(0, r"C:\Tools\pynacl")
try:
    from nacl.secret import SecretBox
except ImportError as exc:
    raise SystemExit("PyNaCl is required. Install it under C:\\Tools\\pynacl or on sys.path.") from exc

CFG = Path(os.environ.get("RUSTDESK_CFG", Path(os.environ["APPDATA"]) / "RustDesk" / "config" / "RustDesk.toml"))
CRED = Path(os.environ.get("RUSTDESK_CRED", r"C:\Tools\RustDesk\credentials.txt"))
ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789"


def machine_guid_ascii() -> bytes:
    with winreg.OpenKey(winreg.HKEY_LOCAL_MACHINE, r"SOFTWARE\Microsoft\Cryptography") as key:
        guid, _ = winreg.QueryValueEx(key, "MachineGuid")
    raw = guid.encode("ascii")[:32]
    return raw + b"\0" * (32 - len(raw))


def make_storage(password: str, salt: str, box: SecretBox) -> str:
    digest = hashlib.sha256((password + salt).encode("utf-8")).digest()
    hashed = "00" + base64.b64encode(digest).decode("ascii")
    encrypted = box.encrypt(hashed.encode("ascii"))
    payload = b"\x01" + encrypted.nonce + encrypted.ciphertext
    return "01" + base64.b64encode(payload).decode("ascii")


def open_storage(storage: str, box: SecretBox) -> str:
    raw = base64.b64decode(storage[2:])
    if not raw or raw[0] != 1:
        raise ValueError("unexpected storage prefix")
    nonce = raw[1:25]
    ciphertext = raw[25:]
    return box.decrypt(ciphertext, nonce).decode("ascii")


def main() -> int:
    if not CFG.exists():
        raise SystemExit(f"RustDesk config not found: {CFG}")
    if not CRED.exists():
        raise SystemExit(f"credentials.txt not found: {CRED}")

    credential_text = CRED.read_text(encoding="utf-8", errors="replace")
    match = re.search(r"(?m)^PASSWORD=(.+)$", credential_text)
    if not match:
        raise SystemExit("PASSWORD= line missing from credentials.txt")
    password = match.group(1)
    if len(password) < 8:
        raise SystemExit("password too short")

    salt = "".join(secrets.choice(ALPHABET) for _ in range(32))
    box = SecretBox(machine_guid_ascii())
    storage = make_storage(password, salt, box)

    if len(storage) != 118 or not storage.startswith("01"):
        raise SystemExit("generated storage has unexpected length/prefix")
    expected = "00" + base64.b64encode(hashlib.sha256((password + salt).encode("utf-8")).digest()).decode("ascii")
    if open_storage(storage, box) != expected:
        raise SystemExit("round-trip verification failed")

    config_text = CFG.read_text(encoding="utf-8")
    if not re.search(r"(?m)^password\s*=", config_text):
        raise SystemExit("password key missing in config")
    if not re.search(r"(?m)^salt\s*=", config_text):
        raise SystemExit("salt key missing in config")
    config_text = re.sub(r"(?m)^password\s*=.*$", lambda _: f"password = '{storage}'", config_text)
    config_text = re.sub(r"(?m)^salt\s*=.*$", lambda _: f"salt = '{salt}'", config_text)
    with CFG.open("w", encoding="utf-8", newline="") as handle:
        handle.write(config_text)

    check = CFG.read_text(encoding="utf-8")
    if "password = '" + storage + "'" not in check:
        raise SystemExit("password write verification failed")
    if "salt = '" + salt + "'" not in check:
        raise SystemExit("salt write verification failed")

    print(f"PW_LEN={len(password)}")
    print(f"SALT_LEN={len(salt)}")
    print(f"HASH_LEN={len(expected)}")
    print(f"STORAGE_PREFIX={storage[:2]}")
    print(f"STORAGE_LEN={len(storage)}")
    print("ROUNDTRIP=True")
    print(f"CFG_BYTES={CFG.stat().st_size}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
