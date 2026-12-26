#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/docs"
DST="$ROOT/ios/SaveToday/www"

mkdir -p "$DST"
for f in index.html manifest.webmanifest sw.js icon-192.png icon-512.png apple-touch-icon.png; do
  cp "$SRC/$f" "$DST/$f"
done

echo "Synced web assets from docs/ to ios/SaveToday/www/"
