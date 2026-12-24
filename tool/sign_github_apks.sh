#!/usr/bin/env bash
#
# Sign the APKs from tool/build_github_apks.sh, check them and write
# SHA256SUMS-android.txt beside them.
#
# Usage:  bash tool/sign_github_apks.sh <apk-dir>
#
# Environment:
#   ANDROID_KEYSTORE_BASE64, ANDROID_STORE_PASSWORD,
#   ANDROID_KEY_ALIAS, ANDROID_KEY_PASSWORD   signing key
#   EXPECTED_CERT_SHA256                      certificate installed copies trust
#   ANDROID_HOME                              Android SDK
set -euo pipefail

dir="$(cd "${1:?usage: sign_github_apks.sh <apk-dir>}" && pwd)"
cd "$(dirname "$0")/.."

for name in ANDROID_KEYSTORE_BASE64 ANDROID_STORE_PASSWORD ANDROID_KEY_ALIAS \
  ANDROID_KEY_PASSWORD EXPECTED_CERT_SHA256 ANDROID_HOME; do
  if [[ -z "${!name:-}" ]]; then
    echo "$name is not set" >&2
    exit 1
  fi
done

tools="$(find "$ANDROID_HOME/build-tools" -mindepth 1 -maxdepth 1 -type d \
  -name '[0-9]*.[0-9]*.[0-9]' | sort -V | tail -1)"
[[ -x "$tools/apksigner" && -x "$tools/aapt2" ]] || { echo 'Android build-tools not found' >&2; exit 1; }

full="$(awk '/^version:/ { print $2 }' pubspec.yaml)"
version="${full%%+*}"
build="${full##*+}"
apks=("trayzero-v$version-foss.apk" "trayzero-v$version.apk")

umask 077
private="$(mktemp -d)"
trap 'rm -rf "$private"' EXIT
printf %s "$ANDROID_KEYSTORE_BASE64" | base64 --decode > "$private/key.jks"

cd "$dir"
for apk in "${apks[@]}"; do
  "$tools/apksigner" sign --ks "$private/key.jks" \
    --ks-key-alias "$ANDROID_KEY_ALIAS" \
    --ks-pass env:ANDROID_STORE_PASSWORD --key-pass env:ANDROID_KEY_PASSWORD \
    --v4-signing-enabled false \
    --out "$private/$apk" "$apk"

  certs="$("$tools/apksigner" verify --print-certs "$private/$apk" 2> /dev/null |
    awk '/certificate SHA-256 digest:/ { print $NF }' | sort -u)"
  if [[ "$certs" != "$EXPECTED_CERT_SHA256" ]]; then
    echo "$apk is signed by '$certs', expected $EXPECTED_CERT_SHA256" >&2
    exit 1
  fi

  badging="$("$tools/aapt2" dump badging "$private/$apk")"
  package="package: name='app.cleartray' versionCode='$build' versionName='$version' "
  if [[ "$badging" != "$package"* ]]; then
    echo "$apk is not app.cleartray $full" >&2
    exit 1
  fi
done

# Replace the inputs only after both passed.
for apk in "${apks[@]}"; do
  install -m 644 "$private/$apk" "$apk"
done
if command -v sha256sum > /dev/null; then sum=(sha256sum); else sum=(shasum -a 256); fi
"${sum[@]}" "${apks[@]}" > SHA256SUMS-android.txt
chmod 644 SHA256SUMS-android.txt
cat SHA256SUMS-android.txt
