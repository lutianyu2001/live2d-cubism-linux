# Linux で Live2D Cubism Editor を実行する

> [!WARNING]
> このプロジェクトは実験的なものです。ご利用は自己責任でお願いします。

<p align="right">
    <a href="../README.md">English</a> | <a href="./README_CN.md">中文</a> | <strong>日本語</strong>
</p>

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)

公式 Live2D Cubism Editor の Windows インストーラーからファイルを抽出し、
Wine ベースのランチャーを作成するセットアップツールです。手動設定なしで
Linux 上でエディターを実行できます。

## 目次

- [機能](#機能)
- [必要な環境](#必要な環境)
- [インストール](#インストール)
- [使い方](#使い方)
- [仕組み](#仕組み)
- [免責事項](#免責事項)
- [ライセンス](#ライセンス)

## 機能

- 公式 Windows インストーラーからワンコマンドでセットアップ
- インストーラー付属の Windows JRE と DLL を Wine 上で直接使用
- アプリケーションメニューにデスクトップエントリを自動作成
- Mesa llvmpipe（ソフトウェアレンダリング）または GPU ドライバーによる
  OpenGL レンダリング

## 必要な環境

- Linux x86_64
- Wine 7 以上
- 7-Zip（`p7zip-full` または `7zip`）

```bash
# Debian/Ubuntu
sudo apt install p7zip-full wine
```

## インストール

1. [Live2D 公式サイト](https://www.live2d.com/en/cubism/download/editor/)から
   公式 Windows インストーラーをダウンロードします。
2. セットアップスクリプトを実行します：

```bash
git clone https://github.com/lutianyu2001/live2d-cubism-linux-native.git
cd live2d-cubism-linux-native
sh setup_linux.sh <インストーラー.exe>
```

エディターは `cubism_editor/` ディレクトリにインストールされ、アプリケーション
メニューに追加されます。

| オプション | 説明 |
|------------|------|
| `--output <ディレクトリ>` | 出力ディレクトリ（デフォルト：`cubism_editor/`） |

## 使い方

```bash
./cubism_editor/launch.sh
```

環境変数：

| 変数 | デフォルト | 説明 |
|------|-----------|------|
| `WINEPREFIX` | `~/.local/share/cubism-wine` | エディターが使用する Wine プレフィックス |
| `WINEDEBUG` | `-all` | Wine デバッグチャンネル |

## 仕組み

Live2D Cubism Editor は、Windows JRE とプラットフォーム固有の DLL を同梱した
Java アプリケーションです。このプロジェクトでは、各ネイティブライブラリを
Linux 用に置き換えるのではなく、アプリケーション全体を Wine 上で実行します。
Wine は Windows API 互換性、ファイルシステム変換、およびエディターが必要とする
`os.name=Windows` 環境を提供します。

セットアップスクリプトは 7z で NSIS インストーラーを展開し、同梱の JAR ファイル
から Java classpath を構築し、`wine java.exe` を呼び出すランチャーを生成します。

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
