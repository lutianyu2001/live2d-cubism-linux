# 在 Linux 上运行 Live2D Cubism Editor

> [!WARNING]
> 本项目处于实验阶段，使用风险自负。

<p align="right">
    <a href="../README.md">English</a> | <strong>中文</strong> | <a href="./README_JP.md">日本語</a>
</p>

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)

一键配置工具，从官方 Live2D Cubism Editor Windows 安装包中提取文件，并创建
基于 Wine 的启动器，无需手动配置即可在 Linux 上运行编辑器。

## 目录

- [功能特性](#功能特性)
- [环境要求](#环境要求)
- [安装](#安装)
- [使用方法](#使用方法)
- [工作原理](#工作原理)
- [免责声明](#免责声明)
- [许可证](#许可证)

## 功能特性

- 从官方 Windows 安装包一键配置
- 直接在 Wine 下使用安装包自带的 Windows JRE 和 DLL
- 自动创建桌面快捷方式
- 通过 Mesa llvmpipe（软件渲染）或 GPU 驱动进行 OpenGL 渲染

## 环境要求

- Linux x86_64
- Wine 7+
- 7-Zip（`p7zip-full` 或 `7zip`）

```bash
# Debian/Ubuntu
sudo apt install p7zip-full wine
```

## 安装

1. 从 [Live2D 官网](https://www.live2d.com/en/cubism/download/editor/)下载官方
   Windows 安装包。
2. 运行配置脚本：

```bash
git clone https://github.com/lutianyu2001/live2d-cubism-linux-native.git
cd live2d-cubism-linux-native
sh setup_linux.sh <安装包.exe>
```

编辑器将安装到 `cubism_editor/` 目录，并添加到应用程序菜单。

| 参数 | 说明 |
|------|------|
| `--output <目录>` | 输出目录（默认：`cubism_editor/`） |

## 使用方法

```bash
./cubism_editor/launch.sh
```

环境变量：

| 变量 | 默认值 | 说明 |
|------|--------|------|
| `WINEPREFIX` | `~/.local/share/cubism-wine` | 编辑器使用的 Wine 前缀 |
| `WINEDEBUG` | `-all` | Wine 调试通道 |

## 工作原理

Live2D Cubism Editor 是一个 Java 应用程序，捆绑了 Windows JRE 和平台相关的
DLL。本项目不逐一替换原生库，而是通过 Wine 运行整个应用程序。Wine 提供
Windows API 兼容层、文件系统转换，以及编辑器所需的 `os.name=Windows` 环境。

配置脚本使用 7z 提取 NSIS 安装包，从捆绑的 JAR 文件构建 Java classpath，
并生成一个调用 `wine java.exe` 的启动器。

## Disclaimer

This project is not affiliated with, endorsed by, or sponsored by Live2D Inc.
"LIVE2D" and "LIVE2D CUBISM" are registered trademarks of Live2D Inc. and are
referenced here solely for descriptive purposes.

Linux® is the registered trademark of Linus Torvalds in the U.S. and other
countries.

## License

Copyright 2026 Tianyu (Sky) Lu

The entire repository is licensed under the Apache License, Version 2.0
(the "License"); you may not use any file in this repository except in
compliance with the License. You may obtain a copy of the License at

```plaintext
http://www.apache.org/licenses/LICENSE-2.0
```

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
