# Orca 1.4.318 — Windows x64 portable build

## Release notes

- Portable build of Orca 1.4.318 for Windows x64 (unpack and run, no installer).
- The archive carries a `portable` marker file beside `Orca.exe`. On startup Electron's `userData`, `sessionData`, `logs`, `crashDumps` and `temp` directories are redirected into the `data` folder next to the executable, and Orca's own `~/.orca` state (credential stores, agent hooks, keybindings, connector state, theme sync) is kept in `data\.orca`. Deleting the folder removes the application and its data.
- Windows daemon host runtimes live in `data\daemon-host` instead of `%LOCALAPPDATA%\Orca\daemon-host-profiles`.
- Portable and Scoop builds do not register the `orca://` URL protocol and do not install a CLI `PATH` entry (the Windows CLI PATH installer writes `HKCU\Environment\Path`, so it is reported as unsupported). Run `resources\bin\orca.exe` from the app folder instead.
- Orca has no built-in start-at-login option, so this build adds no Startup shortcut and writes no `Run` registry value.
- Built-in **Check for Updates** for the portable copy reads the `orca-v<version>` release feed from `iceblyte/portable-releases`, downloads `orca-v<version>-windows-x64.zip`, verifies its SHA-256 against `SHA256SUMS.txt`, stages the files under `data\updates\staging\<version>`, and replaces the program files on restart through a detached PowerShell script while keeping `data`.
- The Scoop distribution of the same archive keeps `data` in `%USERPROFILE%\scoop\persist\orca\data` through `persist: data`, creates the Start menu shortcut `Scoop Apps\Orca.lnk`, and updates through `scoop update orca`; its built-in check only displays that command and never runs Scoop itself.
- Standard NSIS installs keep the upstream electron-updater behaviour unchanged.

## Provenance

- Application: Orca 1.4.318
- Fork repository: https://github.com/iceblyte/orca (branch `portable-windows`)
- Upstream project URL: https://github.com/stablyai/orca
- Upstream tag / commit: `v1.4.318` / `a00f02cf34e` (`release: v1.4.318`)
- Fork commits on top of upstream: `badbfcdcb75` (`feat(portable): isolate app data for portable and Scoop installs`), `416fd097d0d` (`feat(updater): route portable and Scoop installs to portable-releases`), `86264c99fa4` (`build(portable): add Windows portable packaging script`)
- Upstream license: MIT (`LICENSE` is included in the zip)
- Local modifications:
  - Added `src/main/distribution/install-kind.ts` and `orca-home-dir.ts` to detect the `portable` marker beside the executable and the Scoop `apps\orca\current` / versioned layout; `windows-app-data-path.ts` redirects `userData`, `sessionData`, `logs`, `crashDumps` and `temp` to `<app>\data\...` and exports `ORCA_PORTABLE_DATA_DIR`.
  - Routed Orca-owned `~/.orca` state (credential stores, agent hooks, keybindings, connector state, theme sync, orcad paths and related stores) through `getOrcaHomeDir()` so portable/Scoop builds keep it in `data\.orca`.
  - Kept Windows daemon host runtimes under `data\daemon-host`; skipped `orca://` protocol registration and disabled CLI PATH registration in portable/Scoop mode.
  - Added `src/main/updater/distribution/` (`portable-release.ts`, `portable-download.ts`, `updater-distribution.ts`, `updater-portable-install.ts`) to check the `iceblyte/portable-releases` Atom feed, download and SHA-256 verify the portable zip, stage it under `data\updates`, and apply it on restart with `data` preserved; Scoop installs surface `scoop update orca` only. Added `managedBy` / `externallyManaged` status fields, failure copy and localized strings (en, zh, zh-Hant), and reused the existing update card and settings row.
  - Added `scripts/package-portable.mjs` and the `build:win:portable` script to stage `orca-v1.4.318-windows-x64/` with the `portable` marker and `LICENSE`, reject a bundled `data` folder, and create the single-top-level-folder zip with SHA-256 output.
  - Added unit tests `src/main/distribution/install-kind.test.ts` and `src/main/updater/distribution/portable-release.test.ts`.
- Build environment: Windows 11 x64 (10.0.26300), Node.js 24.21.0, pnpm 12.18.0, Rust 1.99.1, bundled Bun 1.5.0, Electron 45.6.1, Visual Studio 2022 Build Tools
- Version source: `package.json` `version` (`1.4.318`), matching the upstream release tag `v1.4.318`; `scripts/package-portable.mjs` rejects non-stable versions
- Build command: `pnpm run build:release`, then `pnpm run ensure:electron-runtime`, `electron-builder --config <config> --win --dir --publish never`, then `node scripts/package-portable.mjs`
- Portable zip asset: `orca-v1.4.318-windows-x64.zip`
- SHA-256 of portable zip: `b015ae66f86f945d324a0d95c3a7fc2e5a924f015ee3803bd4f5900f2c1d3893` (also in `SHA256SUMS.txt`)
- Corresponding source asset: not required (MIT License; fork source is public at https://github.com/iceblyte/orca/tree/portable-windows)
- Known limitations: Windows x64 only; no commercial code signing (SmartScreen may warn); portable/Scoop builds do not register `orca://` or CLI PATH; no start-at-login feature exists; portable updates verify the published SHA-256 checksum rather than upstream's code signature; Scoop installations do not update from inside the app; bundled tools and plugins may use `%TEMP%` for transient scratch files, and workspaces/WSL/remote hosts the user opens are managed by Orca outside the data folder.
- Verification performed: `tc:node` typecheck (25,299 files, no errors); `tc:web` typecheck (20,881 files, no errors); `vitest` for `install-kind.test.ts` and `portable-release.test.ts` (10 tests passed); `pnpm run build:release`; `electron-builder --win --dir` packaged checks (main chunks, node-pty, daemon entry, plugin resources, serve payload, Rust terminal host); zip layout validated (single top-level folder `orca-v1.4.318-windows-x64`, `Orca.exe`, `portable` marker, `LICENSE`, no `data` folder, 6357 entries); extracted portable copy launched with `ORCA_BACKGROUND_LAUNCH=1` created `data\` (including `.orca`, `daemon-host`, `logs`, `Crashpad`, `temp`, 258 files within 25 s) and left zero newer files under `%APPDATA%\Orca`, `%LOCALAPPDATA%\Orca`, `%APPDATA%\orca` and `%USERPROFILE%\.orca` after launch. The local Scoop installation was verified end-to-end: `scoop install iceblyte/orca` loaded `orca-v1.4.318-windows-x64.zip`, confirmed its SHA-256, created the `Scoop Apps\Orca.lnk` shortcut, and junctioned `apps\orca\current\data` to `persist\orca\data`; launching the installed copy wrote only under `persist\orca\data` (259 files within 25 s) and left zero newer files in the same external locations. The published Atom feed and `SHA256SUMS.txt` were confirmed to list `orca-v1.4.318`. The portable in-app update download/apply path was not exercised end-to-end against a published older release; Atom feed parsing, SHA-256 checksum parsing and URL construction are covered by the unit tests.