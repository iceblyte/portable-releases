# Argus 0.8.0 — Windows x64 portable build

## Release notes

- Portable build of Argus 0.8.0 for Windows x64 (unpack and run, no installer).
- The archive carries a `portable` marker file beside `argus.exe`, so settings, history, logs and update cache stay in the `data` folder next to the executable, resolved relative to the program folder. Deleting the folder removes the application and its data.
- Start at Windows sign-in is implemented by a shortcut in the Windows Startup folder (`Argus.lnk`), not the registry. It is available in portable mode and disabled by default.
- In portable mode the privileged service, administrator run, task manager replacement and kernel sensors are disabled by default and are not promoted in the first-run onboarding. The underlying capabilities are kept; when the user triggers one manually, a confirmation dialog warns that it leaves persistent traces outside the program folder that deleting the portable folder will not remove, and lets the user decide.
- Built-in **Check for Updates** for the portable copy reads the `argus-v<version>` release feed from `iceblyte/portable-releases`, downloads `argus-v<version>-windows-x64.zip`, verifies its SHA-256 against `SHA256SUMS.txt`, stages the files under `data\updates\staging\<version>` and replaces the program files on restart while keeping `data`.
- The Scoop distribution of the same archive keeps `data` in `%USERPROFILE%\scoop\persist\argus\data` through `persist: data`, creates the Start menu shortcut in `Scoop Apps`, and updates through `scoop update argus`; its built-in check only displays that command and never runs Scoop itself.

## Provenance

- Application: Argus 0.8.0
- Fork repository: https://github.com/iceblyte/Argus
- Upstream project URL: https://github.com/Ray-lea/Argus
- Upstream commit / fork commit: `f14fe1e2` / `647a081a` (fork `main` adds `8dd2569e`, `f3028d12` and `647a081a` on top of upstream `f14fe1e2`)
- Upstream license: AGPL-3.0-or-later (`LICENSE` and `THIRD-PARTY-NOTICES.txt` are included in the zip)
- Local modifications:
  - Added `crates/argus-app/src/distribution.rs` to detect a `portable` marker beside the executable and Scoop layouts (`apps\argus\current`, or a `data` folder pointing at `persist\argus\data`).
  - Routed the application config, local data, log, history, update cache and read-marker directories into the program-adjacent `data` folder in portable mode, using paths relative to the executable; Scoop keeps the same `data` folder through its `persist` junction.
  - Rewrote autostart to create or remove `Argus.lnk` in the current user's Startup folder with `IShellLinkW` pointing at the running executable with `--hidden`, without writing `Run` or `StartupApproved` registry values.
  - Disabled and removed the onboarding steps for administrator run, privileged service, kernel sensors and task manager replacement in portable mode, and added the persistent-trace warning dialog before those capabilities are enabled manually.
  - Rewrote the updater for `iceblyte/portable-releases`: portable copies read the release Atom feed, download and verify `argus-v<version>-windows-x64.zip` against `SHA256SUMS.txt` with SHA-256, stage and swap program files through `--argus-apply-update`, and restart while keeping `data`; Scoop installs only show `scoop update argus`.
  - Added pure-Rust ZIP verification and extraction (`src-gpui/src/update_archive.rs`) using `flate2`, with top-level-folder filtering, `data` skipping, size limits and path-traversal refusal.
  - Added `scripts/package-portable.mjs` and its tests to read the version, validate the release executable, stage the single-top-level-folder portable archive with the `portable` marker, and archive the corresponding source with `git archive`.
  - Updated the 14 locale catalogs and documentation for portable/Scoop behavior, update flow and settings.
- Build environment: Windows 11 x64 (10.0.26300.0), Rust 1.100.0 (`x86_64-pc-windows-msvc` via the pinned `1.100.0-x86_64-pc-windows-msvc` toolchain, Cargo 1.100.0), release profile with fat LTO, Node.js v24.21.0
- Version source: `package.json` `version` and `resources/app.json` `version` (`0.8.0`), cross-checked against the Cargo workspace version (`Cargo.toml` `[workspace.package].version`, `0.8.0`) by `scripts/package-portable.mjs`
- Build command: `$env:ARGUS_BUILD_METADATA=''; cargo +1.100.0-x86_64-pc-windows-msvc build --locked --release -p argus-service --bins; cargo +1.100.0-x86_64-pc-windows-msvc build --locked --release -p argus --bin argus; node scripts/package-portable.mjs`
- Portable zip asset: `argus-v0.8.0-windows-x64.zip`
- SHA-256 of portable zip: `922cbf54bdac6a1e5e28595a80d4904bb3e79e0c01f58cd34cb6f823f7296ab1` (also in `SHA256SUMS.txt`)
- Corresponding source asset: `argus-v0.8.0-source.zip`
- SHA-256 of source archive: `d0680e3e825248c91750ac6c326316d745ef39824700bbd2d9e0d0443a86afff` (also in `SHA256SUMS.txt`)
- Known limitations: Windows x64 only; no commercial code signing (SmartScreen may warn); enabling the Startup shortcut leaves `Argus.lnk` outside the portable folder; manually enabling the privileged service, administrator run, task manager replacement or kernel sensors leaves persistent traces outside the portable folder that deleting the folder does not remove; portable updates verify the published SHA-256 checksum rather than Argus's upstream minisign key; Scoop installations do not update from inside the app.
- Verification performed: `cargo clippy -p argus-app -p argus --lib --bins -- -D warnings` (passed); targeted Rust tests after the rebase (`cargo test -p argus-app --lib distribution`, 3 passed; `cargo test -p argus --lib update_archive`, 4 passed; `updater`, 6 passed; `autostart`, 3 passed; `native_runtime`, 2 passed); `node --test scripts/tests/package-portable.test.mjs` (2 passed); i18n check (14 locales, 3242 keys each, OK); `pnpm docs:lint` (all references OK); `argus.exe --argus-build-info` reports `{"version":"0.8.0","build":"0.8.0","buildKind":"stable","fileVersion":"0.8.0.0"}`; zip layout validated (single top-level folder `argus-v0.8.0-windows-x64`, `argus.exe`, `portable` marker, `LICENSE` and `THIRD-PARTY-NOTICES.txt`); extracted portable copy launched with `--hidden --test --identifier dev.argus.taskmanager.test.portable-run --stop-after 3` exited cleanly, created `data\preferences.json`, `data\logs\diagnostics\argus.log` and `data\history\.argus-history`, and left `%APPDATA%\dev.argus.taskmanager` and `%LOCALAPPDATA%\dev.argus.taskmanager` absent.
