# Provenance: AutoSignBJMF 1.3.0 (portable Scoop build)

- Application: 班级魔方自动签到 (AutoSignBJMF)
- Upstream project URL: https://github.com/iceblyte/AutoSignBJMF
- Upstream tag / commit: `v1.3.0`
- Upstream license: MIT
- Local modifications:
  - Replaced the HKCU Run autostart entry with a Start Menu Startup shortcut (`IShellLinkW`).
  - Added GitHub Releases update checking, SHA-256 verification and an update helper script.
  - Added Scoop-aware update behavior (`scoop update autosignbjmf`).
  - Built the portable archive without a bundled `data/` directory so user data stays in
    `%USERPROFILE%\AutoSignBJMF\` across Scoop updates.
- Build environment:
  - Windows 10/11 x64
  - Rust stable `x86_64-pc-windows-msvc`
  - Static CRT (`-C target-feature=+crt-static`), release profile with LTO
- Build command:
  - `powershell -File build/build-rust.ps1 -Release`
- Portable zip asset: `autosignbjmf-v1.3.0-windows-x64.zip`
- SHA-256 of portable zip: `e862f4b8379b64311ea2bb2decb2efcde688b19ee8669999a3d95a9e3f16535e`
- Corresponding source: not required by the MIT license; source is public at the upstream URL.
- Known limitations:
  - Windows SmartScreen may warn because the executable is not code-signed.
  - Scoop installs do not use the built-in updater; use `scoop update autosignbjmf`.
- Verification performed:
  - `cargo test --workspace` passed (188 tests).
  - Release build produced the zip with a single top-level directory and no account data.
