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
if [[ -z "${ANDROID_HOME:-}" ]]; then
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

# Generate the wrapper in an empty temporary project. Running the wrapper task
# inside the real Android project configures Flutter/Kotlin plugins and can
# fail before compilation when Maven Central rate-limits dependency requests.
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT
(
  cd "$TMP_DIR"
  printf "rootProject.name = 'wrapper-bootstrap'\n" > settings.gradle
  printf "// Empty bootstrap project.\n" > build.gradle
  gradle wrapper --gradle-version 8.11.1 --distribution-type bin --no-daemon
)
cp "$TMP_DIR/gradlew" "$ROOT/android/gradlew"
cp "$TMP_DIR/gradlew.bat" "$ROOT/android/gradlew.bat"
mkdir -p "$ROOT/android/gradle/wrapper"
cp "$TMP_DIR/gradle/wrapper/"* "$ROOT/android/gradle/wrapper/"
chmod +x "$ROOT/android/gradlew"
echo "Android Gradle wrapper generated without resolving app plugins."
