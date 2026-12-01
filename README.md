# fcitx5-android-mozc-plugin

Fcitx5 for Android 用の日本語入力プラグイン集です。

## プラグイン

- Mozc — Mozc エンジンによる日本語入力
- Mozkey — Mozkey エンジンによる日本語入力

アドオン本体は両プラグインで共通で、変換エンジンだけが異なります。

## 特徴

- ローマ字入力 → ひらがな変換、スペースでの漢字変換、候補タップでの確定に対応
- 入力メソッドを切り替えたとき、未確定の文字を確定してから切り替えます
- エンジンとは JSON 境界の C API で接続し、アドオン本体はエンジンを絶対パスで dlopen します
- 辞書データを同梱

## 動作環境

- arm64-v8a の Android 端末
- Fcitx5 for Android 本体（プラグインと同じ署名でビルドされたもの）
  プラグインの仕組み上、本体と署名が一致しないと読み込まれません

## 構成

- `mozc/` — Mozc プラグインのモジュール
- `mozkey/` — Mozkey プラグインのモジュール
- `shared/` — 両プラグイン共通のソース
- `scripts/` — ビルドとリリースのスクリプト

## ビルド方法

1. `scripts/sync-plugins.sh` で fcitx5-android のツリーへ配置します
2. ツリーの `settings.gradle.kts` に `include(":plugin:mozc")` と `include(":plugin:mozkey")` を追加します
3. `./gradlew :plugin:mozc:assembleDebug` のようにモジュールごとにビルドします

各モジュールの `src/main/assets/` はビルド時に自動生成されるため、リポジトリには含めていません。

## エンジンの再ビルド

- Mozc エンジン: `scripts/build-engine.sh`
- Mozkey エンジン: `scripts/build-engine-mozkey.sh`

Mozc エンジンは Mozc（commit `3f235b4eb6fcff7d14ef5f0fb8ee56de7ee4c732`）から、Mozkey エンジンは koyasi777/mozkey（commit `67b1ba1`）から bazel でビルドしたものです。
Mozkey の辞書データは、mozkey リポジトリに含まれる sample プロファイルで生成しています。

## リリース

- Mozc: `scripts/release.sh <tag>` で GitHub リリースを作成します
- Mozkey: `scripts/release-mozkey.sh mozkey-v<版>` でビルドと署名までを行います。GitHub リリースは別途作成します

## インストール

1. 本体アプリを入れたあと、プラグイン apk をインストールします
2. 本体アプリの設定 → 入力メソッド で使いたいプラグインを有効化します

## ライセンス

- このリポジトリで新規に書いたコードは MIT License です（`LICENSE` ファイル参照）
- Mozc 本体・辞書データは BSD 3-Clause License（Google）です。ライセンス全文は `licenses/Mozc-LICENSE.txt` に同梱しています
- Mozkey 本体は Mozc のフォークで、ライセンスは BSD 3-Clause License を引き継ぎます
- `build.gradle.kts` や `src/main/res/` など fcitx5-android の anthy プラグインから流用した部分は、fcitx5-android のライセンス（LGPL-2.1-or-later）に従います。全文は `licenses/fcitx5-android-LICENSE.txt` に同梱しています
- nlohmann/json は MIT License で、各ヘッダファイル内にライセンス文が含まれています
- 各依存のライセンス情報は `licenses/libraries/` にも JSON 形式でまとめています
