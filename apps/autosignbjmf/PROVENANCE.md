# Provenance: AutoSignBJMF 1.3.1 (portable Scoop build)

- Application: 班级魔方自动签到 (AutoSignBJMF)
- Upstream project URL: https://github.com/iceblyte/AutoSignBJMF
- Upstream tag / commit: `v1.3.1`
- Upstream license: MIT
- Local modifications:
  - Replaced the HKCU Run autostart entry with a Start Menu Startup shortcut (`IShellLinkW`).
  - Added GitHub Releases update checking, SHA-256 verification and an update helper script.
  - Added Scoop-aware update behavior (`scoop update autosignbjmf`).
  - Built the portable archive without a bundled `data/` directory; the Scoop manifest
    declares `persist: data`, so user data lives under the Scoop persist directory and
    survives updates.
- Build environment:
  - Windows 10/11 x64
  - Rust stable `x86_64-pc-windows-msvc`
  - Static CRT (`-C target-feature=+crt-static`), release profile with LTO
- Build command:
  - `powershell -File build/build-rust.ps1 -Release`
- Portable zip asset: `autosignbjmf-v1.3.1-windows-x64.zip`
- SHA-256 of portable zip: `0cde802ba94b6adf85c8a34de152a0d3e9125608261fc1cb158a55a3749977d9`
- Release highlight: settings-window dialogs no longer panic (`component window state is missing`).
- Corresponding source: not required by the MIT license; source is public at the upstream URL.
- Known limitations:
  - Windows SmartScreen may warn because the executable is not code-signed.
  - Scoop installs do not use the built-in updater; use `scoop update autosignbjmf`.
- Verification performed:
  - `cargo test --workspace` passed (188 tests).
  - Release build produced the zip with a single top-level directory and no account data.
