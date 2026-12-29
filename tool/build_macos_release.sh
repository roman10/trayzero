#!/bin/bash
# Build the Mac app for distribution: Release, signed with the Trayzero team's
# Developer ID and hardened runtime, optionally notarized.
#
#   tool/build_macos_release.sh              build and sign
#   tool/build_macos_release.sh --notarize   also notarize, staple and assess,
#                                            then zip for Sparkle and sign it
#
# The Xcode project itself stays ad-hoc signed, so anyone can build it. AI
# assistants (ADR 0023) need the team's signature. For local testing with
# assistants use tool/build_macos_qa.sh and its separate container.
#
# Do not open a build made here over data an ad-hoc build created: macOS ties
# the app's container to its signature, and the launch hangs. Back up first.
#
# For --notarize, set NOTARY_KEYCHAIN_PROFILE to a notarytool profile or
# supply a team API key via ASC_KEY_PATH (.p8), ASC_KEY_ID and ASC_ISSUER_ID.
# SENTRY_DSN is passed to the build when set.
#
# With --notarize the stapled app is zipped to build/desktop/Trayzero-macOS.zip
# and signed for Sparkle (ADR 0026) with the EdDSA private key:
#   SPARKLE_KEY_FILE (default ~/private_keys/sparkle_ed25519_private.key)
#   SPARKLE_BIN      directory with Sparkle's sign_update (default: the copy
#                    SwiftPM downloads into this build's SourcePackages)
set -euo pipefail

notarize=false
case "${1:-}" in
  "") ;;
  --notarize) notarize=true ;;
  *) echo "usage: $0 [--notarize]" >&2; exit 64 ;;
esac
sparkle_key="${SPARKLE_KEY_FILE:-$HOME/private_keys/sparkle_ed25519_private.key}"
if $notarize; then
  if [ -n "${NOTARY_KEYCHAIN_PROFILE:-}" ]; then
    notary_auth=(--keychain-profile "$NOTARY_KEYCHAIN_PROFILE")
  else
    : "${ASC_KEY_PATH:?set NOTARY_KEYCHAIN_PROFILE or ASC_KEY_PATH}" "${ASC_KEY_ID:?set ASC_KEY_ID}" "${ASC_ISSUER_ID:?set ASC_ISSUER_ID}"
    notary_auth=(--key "$ASC_KEY_PATH" --key-id "$ASC_KEY_ID" --issuer "$ASC_ISSUER_ID")
  fi
  # Checked before the long build, not after notarizing.
  if [ ! -r "$sparkle_key" ]; then
    echo "No Sparkle signing key at $sparkle_key (set SPARKLE_KEY_FILE)" >&2
    exit 1
  fi
fi

team=368WCFCZ65
cd "$(dirname "$0")/.."
out="$PWD/build/macos-release"
app="$out/Build/Products/Release/Trayzero.app"
mkdir -p "$out"

defines=()
[ -n "${SENTRY_DSN:-}" ] && defines+=("--dart-define=SENTRY_DSN=$SENTRY_DSN")
flutter build macos --release --config-only ${defines[@]+"${defines[@]}"}

# The `trayzero` command for the other kind of Mac (ADR 0028).
other_dart_sdk="$(tool/fetch_other_dart_sdk.sh)"

# Without CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO Xcode adds get-task-allow,
# which notarization rejects.
build() {
  xcodebuild -workspace macos/Runner.xcworkspace -scheme Runner \
    -configuration Release -derivedDataPath "$out" \
    TRAYZERO_BUNDLE_ID=app.cleartray.mac TRAYZERO_MCP_GROUP="$team.app.cleartray.assistants" \
    TRAYZERO_DISPLAY_NAME=Trayzero TRAYZERO_APP_ICON=AppIcon \
    TRAYZERO_OTHER_DART_SDK="$other_dart_sdk" \
    CODE_SIGN_IDENTITY="Developer ID Application" DEVELOPMENT_TEAM="$team" \
    CODE_SIGN_STYLE=Manual PROVISIONING_PROFILE_SPECIFIER="" \
    OTHER_CODE_SIGN_FLAGS="--timestamp" \
    CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO build >"$out/build.log" 2>&1
}
echo "Building (log: $out/build.log)"
tries=1
until build; do
  # Apple's timestamp server drops requests now and then; the next try
  # continues where this one stopped.
  if [ $tries -lt 4 ] && grep -qiE "timestamp (was expected|service is not available)" "$out/build.log"; then
    tries=$((tries + 1))
    echo "Apple's timestamp server did not answer; try $tries of 4"
    sleep 5
    continue
  fi
  grep -E "error:|A timestamp was expected" "$out/build.log" >&2 || tail -20 "$out/build.log" >&2
  exit 1
done

# Retries a signing command while Apple's timestamp server does not answer.
with_timestamp_retry() {
  local try=1 log
  until log="$("$@" 2>&1)"; do
    if [ $try -lt 4 ] && grep -qiE "timestamp" <<<"$log"; then
      try=$((try + 1))
      sleep 5
      continue
    fi
    echo "$log" >&2
    return 1
  done
}

# An Xcode build (unlike archive and export) re-signs Sparkle.framework on
# copy but leaves its XPC services and helpers ad-hoc signed, which
# notarization rejects. Sign them inside out, then the framework, then the
# app again, since its seal covers the framework's signature.
identity="$(security find-identity -v -p codesigning |
  sed -n "s/.*\"\(Developer ID Application: .*($team)\)\"$/\1/p" | head -1)"
if [ -z "$identity" ]; then
  echo "No Developer ID Application identity for team $team" >&2
  exit 1
fi
sparkle="$app/Contents/Frameworks/Sparkle.framework"
sparkle_code=(
  "$sparkle/Versions/B/XPCServices/Installer.xpc"
  "$sparkle/Versions/B/XPCServices/Downloader.xpc"
  "$sparkle/Versions/B/Autoupdate"
  "$sparkle/Versions/B/Updater.app"
  "$sparkle"
)
for code in "${sparkle_code[@]}"; do
  [ -e "$code" ] || { echo "Missing from Sparkle: $code" >&2; exit 1; }
  # Keeps the Downloader service's own entitlements; the others have none.
  with_timestamp_retry codesign --force --sign "$identity" --options runtime \
    --timestamp --preserve-metadata=entitlements "$code"
done
with_timestamp_retry codesign --force --sign "$identity" --options runtime \
  --timestamp --preserve-metadata=identifier,entitlements,requirements,flags "$app"

tool/check_macos_identity.sh "$app" production
command=("$app/Contents/Helpers/trayzero" "$app/Contents/Helpers/trayzero-cli")
for arch in arm64 x86_64; do
  command+=("$app/Contents/Helpers/trayzero-cli-$arch.aot")
  for binary in "${command[@]:0:2}"; do
    lipo "$binary" -verify_arch "$arch" || { echo "No $arch in $binary" >&2; exit 1; }
  done
  # Signed and hardened, each half must still start.
  arch "-$arch" "$app/Contents/Helpers/trayzero" add --help >/dev/null
done
for binary in "$app" "$app/Contents/Helpers/trayzero-mcp" "${command[@]}" \
  "$app/Contents/PlugIns/TrayzeroWidgets.appex" "${sparkle_code[@]}"; do
  info="$(codesign -dvv "$binary" 2>&1)"
  if ! grep -q "^TeamIdentifier=$team$" <<<"$info" || ! grep -q "flags=.*runtime" <<<"$info"; then
    echo "Not signed for distribution: $binary" >&2
    exit 1
  fi
  if codesign -d --entitlements - "$binary" 2>/dev/null | grep -q get-task-allow; then
    echo "Debug entitlement in $binary" >&2
    exit 1
  fi
done

if $notarize; then
  zip="$out/Trayzero-notarize.zip"
  rm -f "$zip"
  ditto -c -k --keepParent "$app" "$zip"
  result="$out/notarization.json"
  echo "Submitting to Apple (result: $result)"
  submit_status=0
  xcrun notarytool submit "$zip" "${notary_auth[@]}" --output-format json \
    --wait --timeout 30m >"$result" || submit_status=$?
  rm -f "$zip"
  submission="$(plutil -extract id raw "$result" 2>/dev/null || true)"
  status="$(plutil -extract status raw "$result" 2>/dev/null || true)"
  echo "Notarization: ${status:-unknown} (submission ${submission:-unknown})"
  if [ "$submit_status" -ne 0 ] || [ "$status" != Accepted ] || [ -z "$submission" ]; then
    if [ -n "$submission" ]; then
      log="$out/notarization-$submission.json"
      xcrun notarytool log "$submission" "$log" "${notary_auth[@]}" && echo "Apple log: $log" >&2
    fi
    exit 1
  fi
  xcrun stapler staple "$app"
  xcrun stapler validate "$app"
  spctl --assess --type execute --verbose "$app"

  # The download Sparkle installs from (ADR 0026), for the GitHub release.
  sparkle_bin="${SPARKLE_BIN:-$out/SourcePackages/artifacts/sparkle/Sparkle/bin}"
  if [ ! -x "$sparkle_bin/sign_update" ]; then
    echo "No sign_update in $sparkle_bin (set SPARKLE_BIN)" >&2
    exit 1
  fi
  mkdir -p build/desktop
  update_zip="$PWD/build/desktop/Trayzero-macOS.zip"
  rm -f "$update_zip"
  ditto -c -k --sequesterRsrc --keepParent "$app" "$update_zip"
  plist="$app/Contents/Info.plist"
  echo "Sparkle update: $update_zip"
  echo "  sparkle:version=\"$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$plist")\"" \
    "sparkle:shortVersionString=\"$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$plist")\""
  "$sparkle_bin/sign_update" -f "$sparkle_key" "$update_zip"
fi
echo "Ready: $app"
