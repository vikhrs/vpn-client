#!/usr/bin/env bash
set -euo pipefail
ROOT="$(pwd)"
WORK="$ROOT/.build/libxray"
if [[ -z "$ANDROID_HOME" ]]; then echo "Set ANDROID_HOME to your Android SDK" >&2; exit 1; fi
command -v git >/dev/null
command -v go >/dev/null
command -v python3 >/dev/null
mkdir -p "$(dirname "$WORK")"
if [[ ! -d "$WORK/.git" ]]; then
  git clone --depth 1 https://github.com/XTLS/libXray.git "$WORK"
else
  git -C "$WORK" fetch --depth 1 origin
  git -C "$WORK" reset --hard FETCH_HEAD
fi
(cd "$WORK" && python3 build/main.py android)
test -f "$WORK/libXray.aar"
mkdir -p "$ROOT/android/app/libs"
cp "$WORK/libXray.aar" "$ROOT/android/app/libs/libXray.aar"
echo "libXray.aar copied into android/app/libs/"
