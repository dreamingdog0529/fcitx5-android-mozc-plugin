#!/usr/bin/env bash
# リポジトリの各プラグインモジュールを fcitx5-android ツリーへ配置する。
#
# 使い方: scripts/sync-plugins.sh [ツリーのパス]
#   ツリーのパスを省略すると $FCITX_TREE、次に ~/work/fcitx5-android-stock を使う。
#
# shared/cpp の共通ソースを各モジュールへ取り込んでから、モジュール全体を
# ツリーの plugin/<名前> へ同期する。ツリー側の build/ は残す。
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
FCITX_TREE="${1:-${FCITX_TREE:-$HOME/work/fcitx5-android-stock}}"

sync_plugin() {
    local name="$1"
    local dest="$FCITX_TREE/plugin/$name"
    local stage
    stage="$(mktemp -d)"
    cp -r "$REPO_DIR/$name/." "$stage/"
    cp "$REPO_DIR/shared/cpp/mozc.cpp" "$REPO_DIR/shared/cpp/mozc_engine_capi.h" "$stage/src/main/cpp/"
    cp -r "$REPO_DIR/shared/cpp/nlohmann" "$stage/src/main/cpp/"
    mkdir -p "$dest"
    find "$dest" -mindepth 1 -maxdepth 1 ! -name build -exec rm -rf {} +
    cp -r "$stage/." "$dest/"
    rm -rf "$stage"
}

sync_plugin mozc
sync_plugin mozkey
echo "SYNC_DONE $FCITX_TREE"
