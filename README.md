# Live2D Cubism Editor on Linux

> [!WARNING]
> This project is experimental. Use it at your own risk.

<p align="right">
    <strong>English</strong> | <a href="./README/README_CN.md">中文</a> | <a href="./README/README_JP.md">日本語</a>
</p>

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)

A setup tool that extracts the official Live2D Cubism Editor Windows installer
and creates a Wine-based launcher, so the editor runs on Linux with no manual
configuration.

## Table of Contents

- [Features](#features)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Usage](#usage)
- [How It Works](#how-it-works)
- [Disclaimer](#disclaimer)
- [License](#license)

## Features

- One-command setup from the official Windows installer
- Uses the installer's bundled Windows JRE and DLLs directly under Wine
- Desktop entry for the application menu
- OpenGL rendering via Mesa's llvmpipe (software) or GPU drivers

## Prerequisites

- Linux x86_64
- Wine 7+
- 7-Zip (`p7zip-full` or `7zip`)

```bash
# Debian/Ubuntu
sudo apt install p7zip-full wine
```

## Installation

1. Download the official Windows installer from the
   [Live2D website](https://www.live2d.com/en/cubism/download/editor/).
2. Run the setup script:

```bash
git clone https://github.com/lutianyu2001/live2d-cubism-linux-native.git
cd live2d-cubism-linux-native
sh setup_linux.sh <installer.exe>
```

The editor is installed into `cubism_editor/` and added to the application menu.

| Flag | Effect |
|------|--------|
| `--output <dir>` | Output directory (default: `cubism_editor/`) |

## Usage

```bash
./cubism_editor/launch.sh
```

Environment variables:

| Variable | Default | Effect |
|----------|---------|--------|
| `WINEPREFIX` | `~/.local/share/cubism-wine` | Wine prefix for the editor |
| `WINEDEBUG` | `-all` | Wine debug channels |

## How It Works

Live2D Cubism Editor is a Java application bundled with a Windows JRE and
platform-specific DLLs. Rather than replacing each native library with a Linux
equivalent, this project runs the entire application through Wine, which
provides Windows API compatibility, filesystem translation, and the correct
`os.name=Windows` environment that the editor expects.

The setup script extracts the NSIS installer with 7z, builds the Java classpath
from the bundled JARs, and writes a launcher that invokes `wine java.exe` with
the original classpath and library paths.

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
