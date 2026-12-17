# Arke 0.13.2 — Windows x64 portable build

## Release notes

- Portable build of Arke 0.13.2 for Windows x64 (unpack and run, no installer).
- The archive carries a `portable` marker file beside `arke.exe`, so settings, logs, search index, thumbnails, update downloads, remote preview cache, temporary hand-offs and drop scratch files stay in the `data` folder next to the executable; deleting the folder removes the application and its data.
- Start at Windows sign-in is implemented by a shortcut in the Windows Startup folder (`Arke.lnk`), not the registry. It is available in portable mode and disabled by default.
- Portable mode writes no shortcuts to the Start menu, registers no folder handler, installs no search service and does not write the jump list. Remembered SFTP/WebDAV passwords are disabled in portable mode instead of using Windows Credential Manager.
- A portable-only **Temporary files** action in Settings › General clears `data\temp` (remote previews and scratch files) while skipping files in use.
- Built-in **Check for Updates** for the portable copy reads the `arke-v<version>` release feed from `iceblyte/portable-releases`, downloads `arke-v<version>-windows-x64.zip`, verifies it against `SHA256SUMS.txt`, extracts `arke.exe` and replaces the running executable on restart while keeping `data`.
- The Scoop distribution of the same archive keeps `data` in `%USERPROFILE%\scoop\persist\arke\data` through `persist: data`, creates the Start menu shortcut in `Scoop Apps`, and updates through `scoop update arke`; its built-in check only points to that command.

## Provenance

- Application: Arke 0.13.2
- Fork repository: https://github.com/iceblyte/Arke
- Upstream project URL: https://github.com/Koimsurai/Arke
- Upstream tag / commit: `v0.13.2` / `6299f8da` (fork commit `80945cec` on top of fork `main` `2488504b`, which adds two GitHub issue-form commits)
- Upstream license: AGPL-3.0-only (`LICENSE`, `NOTICE`, `THIRD_PARTY_NOTICES.md` and `THIRD_PARTY_LICENSES.md` are included in the zip)
- Local modifications:
  - Added `deploy/package-windows-portable.ps1` to build the release executable, stage the single-top-level-folder portable archive with a `portable` marker, and archive the corresponding source.
  - Routed remote preview cache, external hand-off list files and drag-and-drop scratch files into `data\temp` in portable mode; disabled Credential Manager and hid the "Remember my credentials" checkbox in portable mode.
  - Enabled the existing Startup folder autostart shortcut for portable builds; hid folder-handler and Start menu offers on the welcome page and updated the portable settings note.
  - Added the portable-only Settings › General › Temporary files cleanup action.
  - Added portable/Scoop update handling: portable copies read `iceblyte/portable-releases` Atom feed (`arke-v<version>`), verify `SHA256SUMS.txt` and swap `arke.exe` extracted from `arke-v<version>-windows-x64.zip`; Scoop installs continue to point to `scoop update arke`.
  - Pointed the fork's source and release links at `iceblyte/Arke`.
- Build environment: Windows 11 x64 (10.0.26200), Rust 1.100.0 (`x86_64-pc-windows-msvc`, pinned by `rust-toolchain.toml`), Cargo 1.100.0, static CRT (`-C target-feature=+crt-static`), release profile with fat LTO
- Version source: `Cargo.toml` `[workspace.package].version` (`0.13.2`), read by `deploy/package-windows-portable.ps1`
- Build command: `powershell -NoProfile -ExecutionPolicy Bypass -File deploy/package-windows-portable.ps1` (with `CARGO_TARGET_DIR` set to a short path locally)
- Portable zip asset: `arke-v0.13.2-windows-x64.zip`
- SHA-256 of portable zip: `648987c3763b3694a7653d17b3dee4a1ed7bf52e71d49d21469a0235153cb5d9` (also in `SHA256SUMS.txt`)
- Corresponding source asset: `arke-v0.13.2-source.zip`
- SHA-256 of source archive: `1a06ed603aec9a6617b376aaeecd7a8482f0be49e6d352e5a6b29c6d9cbc9706` (also in `SHA256SUMS.txt`)
- Known limitations: Windows x64 only; no commercial code signing (SmartScreen may warn); portable mode does not remember SFTP/WebDAV passwords; portable updates verify the published SHA-256 checksum rather than Arke's upstream minisign key; Scoop installations do not update from inside the app.
- Verification performed: `cargo fmt --all --check`; `cargo clippy --locked --workspace --all-targets -- -D warnings`; `cargo test --locked -p arke-platform --lib paths::tests`, `cargo test --locked -p arke-app --lib update::tests` (26 passed, 2 network tests ignored), `workspace::settings_panel::general::tests`, `source_checks` (13 passed) and `tests_onboarding` (16 passed); zip layout validated (single top-level folder, no data directory, `portable` marker and license/notice files present); `arke.exe --version` reports `arke 0.13.2 (80945cec)`; extracted portable copy launched with `--background` in an isolated profile created `data\settings.json` and `data\arke.log`, created the Startup folder `Arke.lnk` pointing to the portable exe with `--background`, left `%APPDATA%\Arke` and `%LOCALAPPDATA%\Arke` absent, wrote no `HKCU\...\Run` value, and stopped cleanly with `--quit`; isolated Scoop install from the manifest verified the published SHA-256, extracted the single top-level folder, created the `Scoop Apps\Arke.lnk` shortcut pointing to `apps\arke\current\arke.exe`, linked `current\data` to `persist\arke\data`, stored `settings.json`/`arke.log` in `persist\arke\data`, created the optional Startup shortcut on launch, and `pre_uninstall` removed that Startup shortcut. The `verify-release` workflow passed for `arke-v0.13.2`.
