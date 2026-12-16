# OpenIDEA 0.1.60 — Windows x64 portable build

## Release notes

- Portable build of OpenIDEA 0.1.60 for Windows x64 (unpack and run, no installer).
- All settings, user data, caches, WebView2 data and logs stay in the `data` folder beside `openidea.exe`; deleting the folder removes the application and its data.
- Built-in **Check for Updates** downloads the next portable release from this repository, verifies `SHA256SUMS.txt` before replacing `openidea.exe`, and preserves `data`, `openidea.properties` and license files.
- The Scoop distribution of the same archive keeps `data` in Scoop's `persist` directory and updates through `scoop update openidea`.

## Provenance

- Application: OpenIDEA 0.1.60
- Fork repository: https://github.com/iceblyte/openidea
- Upstream project URL: https://github.com/l0ng-ai/openidea
- Upstream tag / commit: `2b2b28c09264ac34d96785700cd6f805526aef16` (`main`)
- Upstream license: Apache-2.0 (license, NOTICE and third-party licenses are included in the zip)
- Local modifications: fork adds strict portable data isolation in `openidea.properties` (relative `data` root), skips Jump List writes and hides the CLI installer in portable mode, and routes app updates for portable/Scoop installs to this repository or Scoop instead of the upstream installer endpoint.
- Build environment: Windows 11 x64, Node.js v24.21.0, pnpm 12.12.1, Rust 1.99.1
- Build command: `pnpm tauri build --no-bundle && pnpm package:portable`
- Source archive asset: not required (Apache-2.0); fork source is public at the fork repository.
- Portable zip asset: `openidea-v0.1.60-windows-x64.zip`
- SHA-256 of portable zip: `987e81914a2321fb39616ffb1b159139517805ab05e7468f1a0957dd72bae53a` (also in `SHA256SUMS.txt`)
- Known limitations: Windows x64 only; the `openidea` command-line installer is disabled in portable mode.
- Verification performed: release build completed locally with `pnpm tauri build --no-bundle`; portable zip layout and checksum validated; portable app launched from an extracted zip with `data` kept beside `openidea.exe` (settings, caches, WebView2 profile and logs) and no files added to `%APPDATA%` or `%LOCALAPPDATA%`; unit tests for install-method detection and portable archive unpacking/checksum handling passed.
