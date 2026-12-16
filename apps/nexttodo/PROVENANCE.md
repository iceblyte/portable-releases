# NextTodo 1.0.970 — Windows x64 portable build

## Release notes

- Portable build of NextTodo 1.0.970 for Windows x64 (unpack and run, no installer).
- All settings, local-mode data, reminders, caches, attachment files, update staging and WebView2 data stay in the `data` folder beside `nexttodo-desktop.exe`; deleting the folder removes the application and its data.
- Start at login is implemented by a shortcut in the Windows Startup folder (`NextTodo.lnk`), not the registry. The built-in command-line PATH installer is disabled: use the bundled `bin\nexttodo.exe`, and Scoop exposes `nexttodo` through its shims.
- Built-in **Check for Updates** for the portable copy downloads the next `nexttodo-v<version>` release from this repository, verifies `SHA256SUMS.txt`, stages it under `data\updates`, and replaces the program files on restart while keeping `data`.
- Fixed the portable self-update helper on Windows: it now receives plain paths (without Tauri's `\\?\` prefix) and waits for the running app to exit before replacing files.
- The Scoop distribution of the same archive keeps `data` in Scoop's `persist\nexttodo\data` directory and updates through `scoop update nexttodo`; its built-in check only points to that command.

## Provenance

- Application: NextTodo 1.0.970
- Fork repository: https://github.com/iceblyte/NextTodo
- Upstream project URL: https://github.com/JunieXD/NextTodo
- Upstream tag / commit: `e6ca732c` (`main`, based on `v1.0.822` plus later commits; fork commit `16e5979a` on top of `b0cc0b44e48d9e4834d7dfe45684eecfe8ce1608`)
- Upstream license: MIT (LICENSE included in the zip)
- Local modifications:
  - Windows data/config/cache/WebView2 directories all resolve to `./data` beside the executable through Tauri's `appDirectoriesOverride`; Scoop's `persist: data` links this folder to the persist directory.
  - Replaced the registry Run autostart with a Startup folder shortcut created and removed by PowerShell, refreshed on launch.
  - Added install-kind detection (`apps\nexttodo\current` = Scoop), Scoop-aware update guidance, and portable updates from `iceblyte/portable-releases` with SHA-256 verification and a restart replacement helper.
  - Kept the bundled command line in `bin\nexttodo.exe` without modifying PATH; bundled CLI reads local-mode data and stores its login config under the app's `data` directory. Removed the `@tauri-apps/plugin-autostart` frontend dependency and permission.
  - Added `deploy/package-windows-portable.ps1` and Windows portable build fixes (`cli.sh` native-host branch, updater artifact signing disabled for Windows).
- Build environment: Windows 11 x64 (10.0.26200), Node.js v24.21.0, pnpm 12.12.1, Rust 1.99.1 (`x86_64-pc-windows-msvc`), Tauri 2.13.1, WebView2 Runtime 159.0.4402.55
- Build command: `powershell -NoProfile -ExecutionPolicy Bypass -File deploy/package-windows-portable.ps1` (version from `deploy/version` + `git rev-list --count HEAD` = 1.0.970)
- Source archive asset: not required (MIT); fork source is public at https://github.com/iceblyte/NextTodo
- Portable zip asset: `nexttodo-v1.0.970-windows-x64.zip`
- SHA-256 of portable zip: `0f04bf11c2daf4ad9922112220b2fee349f18c7945a56500719a2379f9ade7c7` (also in `SHA256SUMS.txt`)
- Known limitations: Windows x64 only; requires an installed WebView2 Runtime; no commercial code signing (SmartScreen may warn); the `nexttodo://` protocol is not registered by the portable build, so clicking Windows system toast notifications (with the in-app reminder card turned off) does not open a task; the CLI PATH installer does not modify the registry.
- Verification performed: desktop crate `cargo fmt --check`, `cargo clippy --locked --all-targets -- -D warnings` and `cargo test --locked` (5 tests in `portable_update`, including install detection, feed/checksum parsing, zip unpacking and verbatim-path stripping) passed; CLI crate `cargo fmt --check`, `cargo clippy --locked -p nexttodo-cli -- -D warnings` and tests passed; web ESLint, `rust-strings --ci` and `untranslated` passed; portable zip layout (single top-level folder, no `data`) and checksum validated; extracted app launched with all data under its own `data` folder and no files written to `%APPDATA%\cn.juniexd.nexttodo`, `%LOCALAPPDATA%\cn.juniexd.nexttodo` or the HKCU Run key; Startup shortcut create/query/remove verified (`TargetPath`/`--hidden`/working directory, no registry Run entry); `install_kind` and `cli_status` portable responses verified through the app; Scoop install verified (`Scoop Apps\NextTodo.lnk`, `persist\nexttodo\data`, `nexttodo` shim, `install_kind = scoop`, startup shortcut cleanup on uninstall); portable update from 1.0.969 downloaded and SHA-256-verified 1.0.970 and staged it under `data\updates` (that build's restart helper failed on Tauri's `\\?\` paths, which 1.0.970 fixes); the 1.0.970 helper was verified by restarting a 1.0.970 copy with a simulated staged `1.0.971` folder, which replaced the top-level files, preserved `data`, cleared `data\updates` and relaunched the app without errors.
