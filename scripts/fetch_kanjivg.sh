#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CACHE_DIR="$ROOT_DIR/.cache/kanjivg"
ZIP_PATH="$CACHE_DIR/kanjivg.zip"
TMP_DIR="$CACHE_DIR/tmp"

mkdir -p "$CACHE_DIR" "$TMP_DIR"

curl -L --fail --retry 3 --connect-timeout 15 --max-time 600 \
  "https://github.com/KanjiVG/kanjivg/archive/refs/heads/master.zip" \
  -o "$ZIP_PATH"

rm -rf "$TMP_DIR"
mkdir -p "$TMP_DIR"
unzip -q -o "$ZIP_PATH" -d "$TMP_DIR"
rm -rf "$CACHE_DIR/kanji"
mv "$TMP_DIR"/kanjivg-*/kanji "$CACHE_DIR/kanji"
rm -rf "$TMP_DIR"

echo "KanjiVG baixado em $CACHE_DIR/kanji"
