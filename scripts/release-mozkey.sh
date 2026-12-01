#!/usr/bin/env bash
# Mozkey プラグインのビルドと署名を行うスクリプト
#
# 使い方: scripts/release-mozkey.sh <tag>
#   例:   scripts/release-mozkey.sh mozkey-v0.1.0
#
# やること:
#   1. 本体アプリと Mozkey プラグインを debug / release でビルドする
#   2. release 版に専用キーストアで署名する（debug 版はそのまま）
#   3. 署名済み apk と変更点メモを出力先へ置く
#      - fcitx5-plugin-mozkey-<版>-debug.apk
#      - fcitx5-plugin-mozkey-<版>-release.apk  (専用キーストア署名)
#      - fcitx5-base-<版>-debug.apk / fcitx5-base-<版>-release.apk
# GitHub リリースの作成は行わない。タグとリリースはユーザーの指示を受けてから
# 別途行う。タグ系列は mozkey-v<版> で、Mozc の v<版> とは分ける。
set -euo pipefail

TAG="${1:?usage: release-mozkey.sh <tag>}"
VERSION="${TAG#mozkey-}"

FCITX_TREE="${FCITX_TREE:-$HOME/work/fcitx5-android-stock}"
REPO_DIR="${REPO_DIR:-$HOME/work/fcitx5-android-mozc-plugin}"
KEYSTORE="${KEYSTORE:-$HOME/android-dev/fcitx-release.jks}"
KEY_ALIAS="${KEY_ALIAS:-fcitx-release}"
PASS_FILE="${PASS_FILE:-$HOME/android-dev/keystore-password.txt}"
BUILD_TOOLS="${BUILD_TOOLS:-$HOME/android-dev/sdk/build-tools/34.0.0}"
OUT="${OUT:-$HOME/release-out/$TAG}"

export PATH="$HOME/.local/bin:$PATH"
export JAVA_HOME="$HOME/android-dev/jdk"
export ANDROID_HOME="$HOME/android-dev/sdk"
export ECM_DIR="$HOME/android-dev/ecm/share/ECM/cmake"
export LD_LIBRARY_PATH="$HOME/android-dev/gettext/root/usr/lib/x86_64-linux-gnu"
export BUILD_ABI="arm64-v8a"
export PATH="$JAVA_HOME/bin:$HOME/android-dev/gettext/root/usr/bin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin"

echo "== sync plugins (tree: $FCITX_TREE) =="
"$REPO_DIR/scripts/sync-plugins.sh" "$FCITX_TREE"

echo "== build (tree: $FCITX_TREE) =="
cd "$FCITX_TREE"
./gradlew :app:assembleDebug :app:assembleRelease :plugin:mozkey:assembleDebug :plugin:mozkey:assembleRelease --console=plain

mkdir -p "$OUT"
PLUGIN_DBG=$(ls plugin/mozkey/build/outputs/apk/debug/*mozkey*debug.apk | head -1)
PLUGIN_REL=$(ls plugin/mozkey/build/outputs/apk/release/*release-unsigned.apk | head -1)
BASE_REL=$(ls app/build/outputs/apk/release/*release-unsigned.apk | head -1)
BASE_DBG=$(ls app/build/outputs/apk/debug/*debug.apk | head -1)

cp "$PLUGIN_DBG" "$OUT/fcitx5-plugin-mozkey-$VERSION-debug.apk"
cp "$BASE_DBG" "$OUT/fcitx5-base-$VERSION-debug.apk"

sign_apk() {
    # $1: unsigned apk, $2: output apk
    "$BUILD_TOOLS/zipalign" -f -p 4 "$1" "$OUT/.aligned.apk"
    "$BUILD_TOOLS/apksigner" sign \
        --ks "$KEYSTORE" --ks-key-alias "$KEY_ALIAS" \
        --ks-pass "file:$PASS_FILE" --key-pass "file:$PASS_FILE" \
        --out "$2" "$OUT/.aligned.apk"
    rm -f "$OUT/.aligned.apk"
    "$BUILD_TOOLS/apksigner" verify "$2"
}

echo "== sign =="
sign_apk "$PLUGIN_REL" "$OUT/fcitx5-plugin-mozkey-$VERSION-release.apk"
sign_apk "$BASE_REL" "$OUT/fcitx5-base-$VERSION-release.apk"
ls -la "$OUT"

NOTES_FILE="$OUT/notes.md"
LAST_TAG=$(git -C "$REPO_DIR" describe --tags --match 'mozkey-v*' --abbrev=0 2>/dev/null || echo "")
{
    echo "Mozkeyプラグイン $TAG"
    echo
    echo "## 変更点"
    if [ -n "$LAST_TAG" ]; then
        git -C "$REPO_DIR" log --format="- %s" "$LAST_TAG..HEAD"
    else
        git -C "$REPO_DIR" log --format="- %s"
    fi
    echo
    echo "## インストールについて"
    echo "- プラグインは本体アプリと同じ署名でないと読み込まれません。"
    echo "- debug版プラグインは、debug版の本体とセットで使ってください。"
    echo "- release版プラグインは、同じキーストアで署名した本体とセットで使ってください。"
} > "$NOTES_FILE"

echo "BUILD_SIGN_DONE $TAG (GitHub リリースは未作成)"
