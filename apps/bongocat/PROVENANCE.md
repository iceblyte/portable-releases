# BongoCat 2.4.1 — Windows x64 portable build

## Release notes

- Portable build of BongoCat 2.4.1 (Rust/GPUI edition) for Windows x64 (unpack and run, no installer).
- The archive carries a `portable` marker file beside `bongocat-app.exe`, so configuration, window state, imported models, logs, backups, plugin data, locks and update staging stay in the `data\production` folder next to the executable. Deleting the folder removes the application and its data.
- Start at Windows sign-in is implemented by a shortcut in the Windows Startup folder (`BongoCat.lnk`, launched with `--run-seconds 0`), not the registry and no longer through Task Scheduler. Removing the shortcut disables it.
- Built-in **Check for Updates** for the portable copy reads the `bongocat-v<version>` release feed from `iceblyte/portable-releases`, downloads `bongocat-v<version>-windows-x64.zip`, verifies its SHA-256 against `SHA256SUMS.txt`, stages the files under `data\production\updates\staging\<version>`, and replaces the program files on restart while keeping `data`. For Scoop installations it only reports the new version and displays `scoop update bongocat`; it never runs Scoop itself.
- The Scoop distribution of the same archive keeps `data` in `%USERPROFILE%\scoop\persist\bongocat\data` through `persist: data`, creates the Start menu shortcut in `Scoop Apps`, and updates through `scoop update bongocat`.

## Provenance

- Application: BongoCat 2.4.1
- Fork repository: https://github.com/iceblyte/bongocat
- Upstream project URL: https://github.com/ayangweb/BongoCat
- Upstream tag / commit: `v2.4.1` (`47a73ed1765b13fdd674ec356d51b5b16a6b5a5b`); fork commit `10395957a3d3e018444f43d79bab1c6a863a177e` on top of it
- Upstream license: Apache-2.0 (`LICENSE` included in the zip)
- Local modifications:
  - Added portable storage detection in `crates/bongocat-config/src/storage.rs`: a `portable` marker beside the executable routes the storage layout to `<executable directory>\data\production\...`; Scoop maps this `data` folder through `persist: data`.
  - Rewrote Windows login startup in `crates/bongocat-platform/src/startup_item_windows.rs` to create/remove `BongoCat.lnk` in the current user's Startup folder using `IShellLinkW`/`IPersistFile` with `--run-seconds 0`; removed the Task Scheduler implementation and its `Win32_System_TaskScheduler` dependency.
  - Added portable/Scoop update support in `crates/bongocat-update/src/portable.rs` and wired it into the update runtime: release Atom feed parsing for `bongocat-v` tags, Scoop layout detection (`apps\bongocat\current` or `persist\bongocat\data`), SHA-256 verification, ZIP extraction with top-level-folder filtering, `data` skipping and size limits, staging under `data\production\updates\staging\<version>`, and a `--apply-portable-update` helper that waits for the running process, copies program files while keeping `data`, and restarts. Added the `ManagedByScoop` update phase, UI status text and nine locale entries, and the orderly shutdown path for a staged update.
  - Added the `--portable-zip` mode to `crates/bongocat-packaging`: builds the production release application, writes the build provenance record, stages model resources and produces the single-top-level-folder archive named `bongocat-v<version>-windows-x64.zip`.
  - Added portable/Scoop documentation to `README.md`, `README.zh-CN.md`, `CHANGELOG.md` and `CHANGELOG.zh-CN.md`.
- Build environment: Windows 11 x64 (10.0.26300.0), Rust 1.99.1 (`x86_64-pc-windows-msvc`, cargo 1.99.1), release profile with fat LTO, Python 3.15.0
- Build command: `$env:RUSTUP_TOOLCHAIN='stable-x86_64-pc-windows-msvc'; cargo run --locked -p bongocat-packaging -- --portable-zip`
- Version source: `[workspace.package].version` in `Cargo.toml` (`2.4.1`, aligned with upstream `v2.4.1`)
- Source archive asset: not required (Apache-2.0); fork source is public at https://github.com/iceblyte/bongocat
- Portable zip asset: `bongocat-v2.4.1-windows-x64.zip`
- SHA-256 of portable zip: `6dc1b36d4fd3e62c2e29632766fa4425c27efb89dc2585e097d284885205d354` (also in `SHA256SUMS.txt`)
- Known limitations: Windows x64 only; no commercial code signing (SmartScreen may warn); enabling the Startup shortcut leaves `BongoCat.lnk` outside the portable folder; the built-in updater verifies the published SHA-256 checksum rather than a signing key; Scoop installations do not update from inside the app; the in-app network update flow was verified by unit tests and local staging/checksum logic, not end-to-end against the live release feed.
- Verification performed: `cargo fmt --all -- --check` passed; `cargo check --locked -p bongocat-ui -p bongocat-app -p bongocat-packaging` passed; `cargo test --locked -p bongocat-config` (84 passed, 1 ignored), `-p bongocat-i18n` (14 passed), `-p bongocat-platform` (63 passed, 2 ignored, including the Startup shortcut round-trip), `-p bongocat-ui-protocol` (46 passed), `-p bongocat-update` (43 unit tests including the portable tests for marker detection, Scoop layout, Atom feed parsing, checksum parsing, ZIP extraction, `data`-preserving copy, plus 9 manifest capability tests), `-p bongocat-ui` (259 passed) and `-p bongocat-packaging` (35 passed); portable release package built successfully and its archive validated; zip layout verified (single top-level folder `bongocat-v2.4.1-windows-x64` with `bongocat-app.exe`, `portable` marker, `resources/models`, `resources/build-provenance.json`, `LICENSE`); extracted archive launched with `bongocat-app.exe --run-seconds 3` and exited 0, writing configuration, window state, locks and logs under `data\production` while `%APPDATA%\com.ayangweb.bongo-cat` and `%LOCALAPPDATA%\com.ayangweb.bongo-cat` remained absent.
