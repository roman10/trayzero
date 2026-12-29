#!/bin/bash
# Downloads Flutter's version of the Dart SDK for the other kind of Mac (Intel
# on Apple silicon, and the reverse) and prints its folder. The Mac release
# needs it to compile the `trayzero` command for both (ADR 0028). Kept in
# build/, about 230 MB to download once for each Dart version. Running the
# Intel one needs Rosetta.
set -euo pipefail
cd "$(dirname "$0")/.."

flutter_root="$(cd "$(dirname "$(readlink -f "$(command -v flutter)")")/.." && pwd)"
own="$flutter_root/bin/cache/dart-sdk"
case "$(lipo -archs "$own/bin/dart")" in
  arm64) other=x64 ;;
  x86_64) other=arm64 ;;
  *) echo "Unexpected Dart SDK in $own" >&2; exit 1 ;;
esac
version="$(cat "$own/version")"
case "$version" in
  *-*) echo "Not a stable Dart version: $version" >&2; exit 1 ;;
esac
name="dartsdk-macos-$other-release.zip"
url="https://storage.googleapis.com/dart-archive/channels/stable/release/$version/sdk/$name"
folder="$PWD/build/dart-sdk-$version-$other"

if [ ! -f "$folder/dart-sdk/revision" ]; then
  mkdir -p "$PWD/build"
  tmp="$(mktemp -d "$PWD/build/dart-sdk.XXXXXX")"
  trap 'rm -rf "$tmp"' EXIT
  echo "Downloading Dart $version for $other" >&2
  curl -fsSL --retry 3 -o "$tmp/$name" "$url"
  curl -fsSL --retry 3 -o "$tmp/$name.sha256sum" "$url.sha256sum"
  # The published line marks the file as binary: "<sum> *<name>".
  (cd "$tmp" && shasum -a 256 -c "$name.sha256sum" >&2)
  unzip -q "$tmp/$name" -d "$tmp/sdk"
  rm -rf "$folder"
  mv "$tmp/sdk" "$folder"
fi
if ! cmp -s "$own/revision" "$folder/dart-sdk/revision"; then
  echo "$folder is not the Dart version Flutter uses" >&2
  exit 1
fi
echo "$folder/dart-sdk"
