#!/bin/bash
# Mozkey エンジンと辞書データを koyasi777/mozkey から再ビルドする手順スクリプト。
# このリポジトリの mozkey/ に同梱のビルド済みファイルは、以下の手順で生成した。
#
# 前提: bazelisk、Android NDK r29、ホスト用 gcc が使えること。
# ビルド用ツリーは ~/work/mozkey-addon にある（mozkey 本体ツリーと補助スクリプト）。
set -e

MOZKEY_COMMIT=67b1ba1

# 1. Mozkey を固定コミットで取得する
#    git clone https://github.com/koyasi777/mozkey.git
#    cd mozkey && git checkout $MOZKEY_COMMIT
#    src/third_party/ndk/android-ndk-r29 に NDK への symlink を張る
#    src/data/dictionary_oss/dictionary10.txt に空ファイルを置く

# 2. エンジン側ラッパを Mozkey ツリーに入れる（Mozc プラグインと同じ追加物）
#    cp shared/engine/mozc_engine_capi.cc src/android/jni/
#    cp mozc_json_test.cc src/android/jni/（ホスト検証用、Mozc ツリーから複製）
#    cp -r src/android/fcitx_engine（Mozc ツリーから複製）
#    src/android/jni/BUILD.bazel の末尾に mozc_engine / mozc_json_test
#    ターゲットのブロックを追加する（Mozc ツリーへの追加と同じ内容）

# 3. bazel でビルドする（src/ で実行）
#    bazelisk build //android/jni:mozc_engine.arm64 --config oss_android --config release_build
#    bazelisk build //data_manager/oss:mozc.data    --config oss_linux   --config release_build

# 4. 成果物をこのリポジトリへ配置する
#    bazel-bin/android/jni/libmozc_engine.so -> mozkey/src/main/jniLibs/arm64-v8a/
#    bazel-bin/data_manager/oss/mozc.data    -> mozkey/src/main/cpp/prebuilt/
echo "手順はこのファイル内のコメントを参照してください。"
