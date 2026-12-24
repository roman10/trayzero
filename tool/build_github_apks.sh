#!/usr/bin/env bash
#
# Build the two APKs published on GitHub: standard, then FOSS. Neither is
# signed for release here: without android/key.properties, Gradle uses the
# debug key. tool/sign_github_apks.sh replaces that signature afterwards, so
# the build never needs the release key.
#
# Usage:  bash tool/build_github_apks.sh <empty-output-dir>
set -euo pipefail

out="${1:?usage: build_github_apks.sh <empty-output-dir>}"
mkdir -p "$out"
out="$(cd "$out" && pwd)"
cd "$(dirname "$0")/.."

if [[ -n "$(ls -A "$out")" ]]; then
  echo "$out is not empty" >&2
  exit 1
fi

version="$(awk '/^version:/ { sub(/\+.*/, "", $2); print $2 }' pubspec.yaml)"
built=build/app/outputs/flutter-apk/app-release.apk

# No --no-pub: that can keep a debug plugin registrant that references
# integration_test, which release builds exclude.
flutter build apk --release
cp "$built" "$out/trayzero-v$version.apk"

rm -f "$built"
bash tool/build_foss_apk.sh
cp "$built" "$out/trayzero-v$version-foss.apk"
ls -l "$out"
