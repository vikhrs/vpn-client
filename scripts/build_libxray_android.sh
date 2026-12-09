#!/usr/bin/env bash
set -euo pipefail

ROOT="$(pwd)"
WORK="$ROOT/.build/libxray"
UPSTREAM="https://github.com/XTLS/libXray.git"
LIBXRAY_COMMIT="69def19be2028c4f7f2b638dc46c359808bae525"

if [[ -z "$ANDROID_HOME" ]]; then
  echo "Set ANDROID_HOME to your Android SDK" >&2
  exit 1
fi
command -v git >/dev/null
command -v go >/dev/null
command -v python3 >/dev/null

mkdir -p "$WORK"
if [[ ! -d "$WORK/.git" ]]; then
  git -C "$WORK" init
  git -C "$WORK" remote add origin "$UPSTREAM"
fi
git -C "$WORK" fetch --depth 1 origin "$LIBXRAY_COMMIT"
git -C "$WORK" checkout --force --detach FETCH_HEAD

(
  cd "$WORK"
  python3 build/main.py android
)

AAR="$WORK/libXray.aar"
if [[ ! -f "$AAR" ]]; then
  echo "Upstream build completed without libXray.aar" >&2
  exit 1
fi
mkdir -p "$ROOT/android/app/libs"
cp "$AAR" "$ROOT/android/app/libs/libXray.aar"
echo "Built pinned libXray commit $LIBXRAY_COMMIT"
echo "AAR copied into android/app/libs/"
