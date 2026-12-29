[AGENT]

# XylarBlox Windows FoolProof

An unofficial installation helper for the experimental Windows version of XylarBlox. It automates downloading, verifying, extracting, installing, and launching the client.

## Requirements

- 64-bit Windows 10 or Windows 11.
- Roblox Player installed from [roblox.com](https://www.roblox.com/download). The Microsoft Store version is not supported.
- An internet connection.

No administrator rights, Git, GitHub CLI, Rust, or MSYS2 are required.

## Installation

1. Download `Instalar-XylarBlox.cmd` and `Instalar-XylarBlox.ps1` from `build/windows`.
2. Keep both files in the same folder.
3. Double-click `Instalar-XylarBlox.cmd`.
4. Wait while the helper downloads and verifies XylarBlox.
5. XylarBlox opens automatically when the installation finishes.

## What it automates

- Checks that Windows is 64-bit and that Roblox Player is installed.
- Opens the official Roblox download page and stops if Roblox Player is missing.
- Downloads only the official XylarBlox `v0.55.0-alpha.1` Windows release.
- Verifies the downloaded ZIP against this SHA-256 checksum:

  ```text
  860d6010eb2a564dbcb9f73c1a31930d4e1cf62f0b84dd7c97b0b5e570f2fdae
