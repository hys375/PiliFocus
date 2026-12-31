# 构建 PiliFocus

PiliFocus 的发布目标为 Android 和 Windows x64。项目使用带补丁的 Flutter 3.50.4，普通 Flutter 环境直接运行可能会缺少接口。以下步骤适用于 Windows 上的 PowerShell 7。

## 准备独立环境

在项目目录旁建立 `.pilifocus-sdk`。脚本会修改这里的 Flutter 源码和部分依赖，请使用独立副本。目录约定见 [env.ps1](../tool/env.ps1)。

| 目录 | 内容 |
| --- | --- |
| `flutter` | 保留 Git 元数据的 Flutter 3.50.4，提交 `fd84ba6db81a704a5cc59ea539c3ecc244c930b3` |
| `pub-cache` | 项目专用的 Pub 缓存 |
| `jdk`、`android-sdk` | Android 构建使用 JDK 21、SDK 37、Build Tools 37.0.0 和 NDK 28.2.13676358 |
| `vs2026` | Windows 构建使用 Visual Studio Build Tools、MSVC x64、CMake 和 Windows SDK，打包脚本从这里读取 VC 运行库 |
| `inno6` | 生成 Windows 安装程序时使用 Inno Setup 6 |

安装 Git，确保 Windows 构建所需的 NuGet 可用。在项目根目录运行以下命令，首次恢复依赖需联网。

```powershell
. .\tool\env.ps1
flutter doctor -v
flutter pub get --enforce-lockfile
```

如果 Windows 报插件链接创建失败，可在生成 `.flutter-plugins-dependencies` 后运行 `.\tool\windows-links.ps1`，再执行一次依赖恢复。

## 调试和测试

[prepare.ps1](../tool/prepare.ps1) 从 [lib/scripts](../lib/scripts) 读取补丁。两个平台共享 SDK，按顺序构建。调试和发布脚本会自动切换补丁。

```powershell
.\tool\dev.ps1 android
.\tool\dev.ps1 windows
flutter test --no-pub
```

## 发布

版本和构建号见 [pubspec.yaml](../pubspec.yaml)。Android 首次自行签名可运行 `.\tool\release.ps1 android -CreateSigningKey`。之后的更新沿用同一签名。私钥保存在用户目录的 `.pilifocus-signing` 中，请单独备份，不要提交到仓库。

```powershell
.\tool\release.ps1 android
.\tool\package.ps1 android
.\tool\release.ps1 windows
.\tool\package.ps1 windows
.\tool\setup.ps1
```

安装包、便携包和校验文件输出到本地 `dist` 目录，Git 会忽略它们。
