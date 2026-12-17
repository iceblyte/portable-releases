# BongoCat C 1.15.0 — Windows x64 portable build

## Release notes

- Portable build of BongoCat C 1.15.0 for Windows x64 (unpack and run, no installer).
- On Windows the application data root resolves to the `data` folder next to `BongoCat.exe`; preferences, session, imported models, logs and update staging stay inside that folder. Deleting the folder removes the application and its data.
- Start at Windows sign-in is implemented by a shortcut in the Windows Startup folder (`BongoCat C.lnk`, launched with `--autostart`), not the registry.
- BongoCat C does not require administrator privileges and shows no elevation prompt. Launching it as administrator still keeps data in the `data` folder, and the app itself writes no registry values for elevation or autostart. If the executable's Compatibility properties enable "Run this program as an administrator", Windows stores a `~ RUNASADMIN` flag under `HKCU\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers`, outside the portable folder; uncheck it for a clean portable footprint.
- Built-in **Check for Updates** in Preferences/About: for the portable copy it reads the `bongocat-c-v<version>` release feed from `iceblyte/portable-releases`, downloads `bongocat-c-v<version>-windows-x64.zip`, verifies its SHA-256 against `SHA256SUMS.txt`, stages the files under `data\updates\staging\<version>`, and replaces the program files on restart while keeping `data`. For Scoop installations it only shows `scoop update bongocat-c` and never executes Scoop itself.
- The Scoop distribution of the same archive keeps `data` in `%USERPROFILE%\scoop\persist\bongocat-c\data` through `persist: data`, creates the Start menu shortcut in `Scoop Apps`, and updates through `scoop update bongocat-c`.
- The corresponding source archive `bongocat-c-v1.15.0-source.zip` is published with this release (AGPL-3.0). The upstream Cubism SDK is not redistributed; it is fetched locally into the git-ignored `vendor/CubismSdkForNative` directory to build.

## Provenance

- Application: BongoCat C 1.15.0
- Fork repository: https://github.com/iceblyte/bongocat-c
- Upstream project URL: https://github.com/vladelaina/BongoCat
- Upstream tag / commit: `v1.15.0` (`29ccda67802e6b6727acae0bdf42f50277f9aade`); fork commit `9e35a1697b3d322ef485c6a6be217b9c72c760b9` on top of it
- Upstream license: AGPL-3.0 (root `LICENSE`); the embedded asset-license notice `LICENSE-MIT` is also included in the zip
- Local modifications:
  - Unified the version source to CMake `project(BongoCat VERSION 1.15.0)` and injected it through the `BONGO_CAT_VERSION` compile definition; removed the stale `0.1.0` hardcode from `include/bongo_cat/common.h`.
  - Routed the Windows data root in `src/runtime/startup.c` to `<executable directory>/data` (Scoop maps this directory through `persist: data`).
  - Rewrote Windows autostart in `src/platform/windows_startup.c` to create/remove `BongoCat C.lnk` in the current user's Startup folder using `IShellLinkW`/`IPersistFile` with `--autostart`, removing the HKCU `Run` registry implementation.
  - Added the update feature (`src/runtime/update.c`, `src/platform/windows_update*.c`): release Atom feed parsing for `bongocat-c-v` tags, Scoop path detection (`apps\bongocat-c\current` or `persist\bongocat-c\data`), WinHTTP HTTPS download, `SHA256SUMS.txt` verification, `tar.exe` extraction to `data\updates\staging\<version>`, and a `--apply-portable-update` helper that waits for the running process, copies program files while skipping `data`, and restarts the application. Wired the Preferences/About check-update button and localized the new notices in 10 locale files.
  - Added portable/Scoop documentation to `README.md` and `docs/README.zh-CN.md`.
- Build environment: Windows 11 x64 (10.0.26300.0), Visual Studio 2022 Build Tools MSVC 14.44.35207, CMake 3.31.6-msvc6, SDL 3.2.31, Cubism SDK for Native 5-r.5 and GLEW 2.2.0 in the local git-ignored `vendor/CubismSdkForNative` directory
- Build command: `cmake -S . -B build -G "Visual Studio 17 2022" -DCMAKE_BUILD_TYPE=Release -DBONGO_CAT_REQUIRE_CUBISM=ON -DBONGO_CAT_WARNINGS_AS_ERRORS=ON` then `cmake --build build --config Release`
- Source archive asset: `bongocat-c-v1.15.0-source.zip` (`git archive HEAD`, prefix `bongocat-c-v1.15.0-source/`)
- SHA-256 of source archive: `6c50f6a4d56547038efff2377ebfd3176ffa5eb37c3b05bb9255bef2f2fb1a4d` (also in `SHA256SUMS.txt`)
- Portable zip asset: `bongocat-c-v1.15.0-windows-x64.zip`
- SHA-256 of portable zip: `9d4b750deca95eb98485dc6b94267930c1116e0b5dfee68cf075c2c4f0d6660d` (also in `SHA256SUMS.txt`)
- Known limitations: Windows x64 only; no commercial code signing (SmartScreen may warn); enabling the Startup shortcut leaves `BongoCat C.lnk` outside the portable folder; the built-in updater verifies the published SHA-256 checksum rather than a signing key; Scoop installations do not update from inside the app; the in-app network update flow was verified by build/tests and local checksum/launch smoke, not against the live release feed; the Cubism SDK must be obtained separately and is not included in the source archive or binary zip.
- Verification performed: CMake Release build with `BONGO_CAT_REQUIRE_CUBISM=ON` and `BONGO_CAT_WARNINGS_AS_ERRORS=ON` succeeded; CTest 6/6 passed (`bongo_cat_app_state_tests`, `bongo_cat_core_tests`, `bongo_cat_i18n_tests`, `bongo_cat_mver_import_tests`, `bongo_cat_ui_tests`, `bongo_cat_windows_capture_tests`); line-count policy check passed; zip layout validated (single top-level folder `bongocat-c-v1.15.0-windows-x64` with `BongoCat.exe`, `LICENSE`, `LICENSE-MIT`, `README.md`); extracted archive launched with `--ci-smoke --ci-exit-ms=1500` and exited 0, creating `data\` beside the executable while `%APPDATA%\BongoCat` remained absent; source archive generated from `HEAD` and hashed.
