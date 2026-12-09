#!/usr/bin/env bash
set -euo pipefail

ROOT="$(pwd)"
command -v gradle >/dev/null || {
  echo "Install Gradle 8.11.1 and ensure 'gradle' is on PATH." >&2
  exit 1
}
command -v flutter >/dev/null || {
  echo "Install Flutter stable and ensure 'flutter' is on PATH." >&2
  exit 1
}
if [[ -z "$ANDROID_HOME" ]]; then
  echo "Set ANDROID_HOME to your Android SDK." >&2
  exit 1
fi

gradle --version | grep -q "Gradle 8.11.1" || {
  echo "This project expects Gradle 8.11.1." >&2
  exit 1
}

FLUTTER_BIN="$(readlink -f "$(command -v flutter)")"
FLUTTER_SDK="$(cd "$(dirname "$FLUTTER_BIN")/.." && pwd)"
printf 'sdk.dir=%s\nflutter.sdk=%s\n' "$ANDROID_HOME" "$FLUTTER_SDK" > "$ROOT/android/local.properties"

cd "$ROOT/android"
gradle wrapper --gradle-version 8.11.1 --distribution-type bin
chmod +x gradlew
echo "Android Gradle wrapper generated."
