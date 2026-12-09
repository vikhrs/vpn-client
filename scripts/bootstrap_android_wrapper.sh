#!/usr/bin/env bash
set -euo pipefail
ROOT="$(pwd)"
command -v gradle >/dev/null || {
  echo "Install Gradle 8.11.1 and ensure 'gradle' is on PATH." >&2
  exit 1
}
gradle --version | grep -q "Gradle 8.11.1" || {
  echo "This project expects Gradle 8.11.1." >&2
  exit 1
}
cd "$ROOT/android"
gradle wrapper --gradle-version 8.11.1 --distribution-type bin
chmod +x gradlew
echo "Android Gradle wrapper generated."
