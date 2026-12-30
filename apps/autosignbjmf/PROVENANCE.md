# Provenance: AutoSignBJMF 1.3.4 (portable Scoop build)

- Application: 班级魔方自动签到 (AutoSignBJMF)
- Upstream project URL: https://github.com/iceblyte/AutoSignBJMF
- Upstream tag / commit: `v1.3.4`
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
- Portable zip asset: `autosignbjmf-v1.3.4-windows-x64.zip`
- SHA-256 of portable zip: `71929ba18ba89b6d4bf867011a113b40acb6b9c306417c3715e38395dbe9dfd3`
- Release highlight: schedule changes now take effect immediately (removed time points
  no longer fire and newly added earlier time points are honored), retry attempts/delay
  changes apply without restart, and transient settings read failures keep the last valid
  configuration instead of falling back to defaults.
- Corresponding source: not required by the MIT license; source is public at the upstream URL.
- Known limitations:
  - Windows SmartScreen may warn because the executable is not code-signed.
  - Scoop installs do not use the built-in updater; use `scoop update autosignbjmf`.
- Verification performed:
  - `cargo test --workspace` passed (197 tests).
  - Release build produced the zip with a single top-level directory and no account data.
  - Real-process checks confirmed a changed schedule fires at the new time and does not
    fire at the removed old time; release executable reports FileVersion 1.3.4.
