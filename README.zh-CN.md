# Portable Releases

[English](README.md) | 简体中文

面向便携版 Windows 构建的公开发布资产仓库，供配套的 [scoop-bucket](https://github.com/iceblyte/scoop-bucket) 使用。

源码可以放在公开或私有仓库。本仓库只发布允许再分发的构建产物、校验和，以及在许可证要求时发布的对应源码归档。

## 仓库

- 发布资产（本仓库）：https://github.com/iceblyte/portable-releases
- Scoop bucket：https://github.com/iceblyte/scoop-bucket

## 可用应用

| 应用 | Tag 格式 | 清单 |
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

## 为什么需要这个仓库

- 有些上游项目不提供可直接使用的发布二进制。
- 有些构建需要本地补丁才能真正便携，或移除厂商更新程序。
- Scoop 需要每个版本都有稳定的公开下载 URL 和校验和。

本仓库只是分发点。除非许可证要求发布对应源码归档，否则这里不包含上游源码。

## 资产命名

每个应用的 release 使用带命名空间的 tag：

```text
<app>-v<version>
```

示例：

```text
myfinder-device-battery-v1.4.3
```

每个 release 应包含：

| 资产 | 是否必需 | 用途 |
| --- | --- | --- |
| `<app>-v<version>-windows-x64.zip` | 是 | 便携应用目录 |
| `SHA256SUMS.txt` | 是 | Scoop 和 CI 使用的 SHA-256 校验和 |
| `<app>-v<version>-source.zip` 或 `.tar.gz` | 视许可证 | AGPL/GPL 构建的对应源码 |
| `<third-party>-<version>.tar.gz` | 捆绑 GPL/AGPL 组件时 | 捆绑的第三方组件对应源码（例如 BatteryHub release 中的 `headsetcontrol-4.3.0.tar.gz`） |
| `PROVENANCE.md` | 建议 | 上游 URL、commit、构建环境和修改说明 |

zip 必须包含单一顶层目录；Scoop manifest 的 `extract_dir` 必须与之匹配。

由于一个仓库承载多个应用，bucket manifest 不能使用默认的 “latest release” 检查。它们使用 release Atom feed 加应用专属正则，例如：

```json
"checkver": {
  "url": "https://github.com/iceblyte/portable-releases/releases.atom",
  "regex": "myfinder-device-battery-v([\\d.]+)"
}
```

## 发布流程

1. 在源码仓库中构建便携 zip。
2. 准备溯源说明（参见 `templates/PROVENANCE.md`）。
3. 使用辅助脚本发布：

```powershell
.\scripts\Publish-Release.ps1 `
  -Tag myfinder-device-battery-v1.4.3 `
  -ZipPath .\myfinder-device-battery-v1.4.3-windows-x64.zip `
  -SourceArchive .\myfinder-device-battery-v1.4.3-source.zip `
  -NotesFile .\PROVENANCE.md
```

脚本会写入 `SHA256SUMS.txt`、校验归档名称，并通过 `gh` 创建 GitHub release。也可以手动发布；release 仍然必须包含 zip 和 `SHA256SUMS.txt`。

4. 更新 `scoop-bucket` 中的 manifest（或在其中运行 `scoop checkver`/`autoupdate`）。
5. 在 Actions 页面使用 `verify-release.yml` 验证已发布资产。

## 许可证与再分发规则

只发布许可证允许再分发的软件。保留 zip 内的上游许可证和声明。

对于 **AGPL-3.0** 和 **GPL-3.0** 软件（包括修改版），必须在同一个 release 中发布对应源码归档。只分发二进制而不提供等价源码访问是不合规的。如果构建中捆绑了第三方 GPL 组件（例如 BatteryHub 捆绑的 HeadsetControl），也要在同一 release 中附上该组件的对应源码归档。

不要镜像专有厂商安装包、驱动或工具。不要移除版权声明或商标。

## 安全规则

- 从已知的上游 commit/tag 构建，并记录在 `PROVENANCE.md` 中。
- 私钥（如有）不得放入本仓库或 CI 日志。
- 启用 GitHub 账号 2FA；限制可发布 release 的人员。
- 不要将大型归档存入 git 历史，只使用 GitHub Releases。
- 镜像的应用数量保持适度并有文档记录；GitHub Releases 不是通用 CDN。

## 验证

`verify-release.yml` 在 release 发布时运行，下载 release 资产并执行 `sha256sum -c SHA256SUMS.txt`。验证失败表示该 release 不应被使用。
