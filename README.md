# Portable Releases

[English](README.md) | [简体中文](README.zh-CN.md)

Public release-asset repository for portable Windows builds that are consumed by the
companion [scoop-bucket](https://github.com/iceblyte/scoop-bucket).

Source code may live in public or private repositories. Only redistributable build
artifacts, checksums and — where required by the license — corresponding source archives
are published here.

## Repositories

- Release assets (this repository): https://github.com/iceblyte/portable-releases
- Scoop bucket: https://github.com/iceblyte/scoop-bucket

## Available applications

| Application | Tag pattern | Manifest |
| --- | --- | --- |
| Arke | `arke-v<version>` | `arke` |
| Argus | `argus-v<version>` | `argus` |
| 班级魔方自动签到 (AutoSignBJMF) | `autosignbjmf-v<version>` | `autosignbjmf` |
| BatteryHub | `batteryhub-v<version>` | `batteryhub` |
| BongoCat | `bongocat-v<version>` | `bongocat` |
| BongoCat C | `bongocat-c-v<version>` | `bongocat-c` |
| MyFinder Device Battery | `myfinder-device-battery-v<version>` | `myfinder-device-battery` |
| OpenIDEA | `openidea-v<version>` | `openidea` |
| Orca | `orca-v<version>` | `orca` |
| NextTodo | `nexttodo-v<version>` | `nexttodo` |

## Why this repository exists

- Some upstream projects do not publish ready-to-use release binaries.
- Some builds need local patches to become fully portable or to remove vendor updaters.
- Scoop needs a stable, public download URL and a checksum for every version.

This repository is only a distribution point. It does not contain the upstream source
code unless the license requires publishing a corresponding source archive.

## Asset naming

Every application release uses a namespaced tag:

```text
<app>-v<version>
```

Example:

```text
myfinder-device-battery-v1.4.3
```

Each release should contain:

| Asset | Required | Purpose |
| --- | --- | --- |
| `<app>-v<version>-windows-x64.zip` | yes | Portable application folder |
| `SHA256SUMS.txt` | yes | SHA-256 checksums consumed by Scoop and CI |
| `<app>-v<version>-source.zip` or `.tar.gz` | license-dependent | Corresponding source for AGPL/GPL builds |
| `<third-party>-<version>.tar.gz` | when bundled GPL/AGPL components exist | Corresponding source of a bundled third-party component (for example `headsetcontrol-4.3.0.tar.gz` in BatteryHub releases) |
| `PROVENANCE.md` | recommended | Upstream URL, commit, build environment and modifications |

The zip must contain a single top-level folder; the Scoop manifest's `extract_dir`
must match it.

Because one repository hosts multiple applications, bucket manifests cannot use the
default "latest release" GitHub check. They use the release Atom feed with an
application-specific regex, for example:

```json
"checkver": {
  "url": "https://github.com/iceblyte/portable-releases/releases.atom",
  "regex": "myfinder-device-battery-v([\\d.]+)"
}
```

## Publishing a release

1. Build the portable zip in the source repository.
2. Prepare a provenance note (see `templates/PROVENANCE.md`).
3. Publish with the helper script:

```powershell
.\scripts\Publish-Release.ps1 `
  -Tag myfinder-device-battery-v1.4.3 `
  -ZipPath .\myfinder-device-battery-v1.4.3-windows-x64.zip `
  -SourceArchive .\myfinder-device-battery-v1.4.3-source.zip `
  -NotesFile .\PROVENANCE.md
```

The script writes `SHA256SUMS.txt`, verifies the archive names, and creates the GitHub
release with `gh`. You can also publish manually; the release must still contain the
zip and `SHA256SUMS.txt`.

4. Update the manifest in `scoop-bucket` (or run `scoop checkver`/`autoupdate` there).
5. Verify the published assets with `verify-release.yml` in the Actions tab.

## Licensing and redistribution rules

Only publish software when its license allows redistribution. Keep the upstream
license and notices inside the zip.

For **AGPL-3.0** and **GPL-3.0** software (including modified builds), publish the
corresponding source archive in the same release. Distributing the binary without offering
equivalent source access is not compliant. If the build bundles a third-party GPL component
(for example HeadsetControl in BatteryHub), attach that component's corresponding source
archive to the same release as well.

Do not mirror proprietary vendor installers, drivers or utilities. Do not strip
copyright notices or trademarks.

## Security rules

- Build from a known upstream commit/tag and record it in `PROVENANCE.md`.
- Keep the private signing key (if any) outside this repository and outside CI logs.
- Enable 2FA on the GitHub account; limit who can publish releases.
- Do not store large archives in git history — use GitHub Releases only.
- Keep the set of mirrored applications modest and documented; GitHub Releases is not
  intended as a general-purpose CDN.

## Verification

The `verify-release.yml` workflow runs when a release is published. It downloads the
release assets and runs `sha256sum -c SHA256SUMS.txt`. A failing verification means the
release is not safe to consume.
