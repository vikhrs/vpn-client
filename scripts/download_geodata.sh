#!/usr/bin/env bash
set -euo pipefail

BASE_URL="https://github.com/XTLS/Xray-rules-dat/releases/latest/download"
WORK_DIR="$(mktemp -d)"
DEST="android/app/src/main/assets/geo"
trap 'rm -rf "$WORK_DIR"' EXIT

mkdir -p "$DEST"

for name in geoip-lite geosite; do
  archive="$WORK_DIR/$name.dat.gz"
  checksum="$WORK_DIR/$name.dat.gz.sha256sum"
  curl --fail --location --retry 3 --retry-all-errors \
    "$BASE_URL/$name.dat.gz" --output "$archive"
  curl --fail --location --retry 3 --retry-all-errors \
    "$BASE_URL/$name.dat.gz.sha256sum" --output "$checksum"
  (
    cd "$WORK_DIR"
    sha256sum --check "$(basename "$checksum")"
  )
  case "$name" in
    geoip-lite) output="geoip.dat" ;;
    geosite) output="geosite.dat" ;;
  esac
  gzip --decompress --stdout "$archive" > "$DEST/$output"
  test -s "$DEST/$output"
  echo "Verified $output ($(wc -c < "$DEST/$output") bytes)"
done
