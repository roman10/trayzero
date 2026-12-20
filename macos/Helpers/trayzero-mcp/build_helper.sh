#!/bin/bash
# Builds trayzero-mcp (ADR 0023 §2) into the app bundle being built:
# compiles main.swift for every architecture in ARCHS, embeds Info.plist as
# the __TEXT,__info_plist section (a sandboxed command-line binary traps at
# launch without it), copies it to Contents/Helpers and signs it with the
# build's own identity, its own entitlements and identifier.
#
# Run by the Runner target's "Build trayzero-mcp" phase, which comes after
# every other phase, so Xcode seals the app over the signed helper. Copying the
# helper in after the build instead would break the app's signature.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
source_file="$here/main.swift"
identifier="${PRODUCT_BUNDLE_IDENTIFIER:?}.mcphelper"
group="${TRAYZERO_MCP_GROUP:?}"
expected="368WCFCZ65.$PRODUCT_BUNDLE_IDENTIFIER"
if [[ "$PRODUCT_BUNDLE_IDENTIFIER" == app.cleartray.mac ]]; then
  expected=368WCFCZ65.app.cleartray.assistants
fi
if [[ "$group" != "$expected" ]]; then
  echo "MCP app group does not match $PRODUCT_BUNDLE_IDENTIFIER" >&2
  exit 1
fi

work="${DERIVED_FILE_DIR:?}/trayzero-mcp"
binary="$work/trayzero-mcp"
stamp="$work/stamp"
helpers="${TARGET_BUILD_DIR:?}/${CONTENTS_FOLDER_PATH:?}/Helpers"
mkdir -p "$work" "$helpers"

info_plist="$work/Info.plist"
entitlements="$work/helper.entitlements"
cp "$here/helper.entitlements" "$entitlements"
/usr/libexec/PlistBuddy -c "Set :com.apple.security.application-groups:0 $group" "$entitlements"
settings="${ARCHS:?} ${MACOSX_DEPLOYMENT_TARGET:?} ${CONFIGURATION:-} $identifier $group"
if [[ ! -f "$binary" || "$source_file" -nt "$binary" || "$here/Info.plist" -nt "$binary" ||
  "$here/build_helper.sh" -nt "$binary" ||
  "$(cat "$stamp" 2>/dev/null)" != "$settings" ]]; then
  cp "$here/Info.plist" "$info_plist"
  plutil -replace CFBundleIdentifier -string "$identifier" "$info_plist"
  slices=()
  for arch in $ARCHS; do
    out="$work/trayzero-mcp-$arch"
    xcrun --sdk macosx swiftc -O -whole-module-optimization \
      -target "$arch-apple-macos$MACOSX_DEPLOYMENT_TARGET" \
      "$source_file" -o "$out" \
      -Xlinker -dead_strip \
      -Xlinker -sectcreate -Xlinker __TEXT -Xlinker __info_plist -Xlinker "$info_plist"
    slices+=("$out")
  done
  xcrun lipo -create "${slices[@]}" -output "$binary"
  echo "$settings" >"$stamp"
fi

# A QA setup command must never replace the user's production server entry.
name=trayzero-mcp-qa
if [[ "$PRODUCT_BUNDLE_IDENTIFIER" == app.cleartray.mac ]]; then
  name=trayzero-mcp
fi
rm -f "$helpers/trayzero-mcp" "$helpers/trayzero-mcp-qa"
cp "$binary" "$helpers/$name"

if [[ "${CODE_SIGNING_ALLOWED:-YES}" != "YES" ]]; then
  echo "trayzero-mcp: code signing not allowed for this build; left unsigned"
  exit 0
fi

identity="${EXPANDED_CODE_SIGN_IDENTITY:--}"
[[ -z "$identity" ]] && identity="-"
flags=(--force --sign "$identity" --identifier "$identifier" --entitlements "$entitlements")
if [[ "${ENABLE_HARDENED_RUNTIME:-NO}" == "YES" ]]; then
  flags+=(--options runtime)
fi
# Notarization needs a secure timestamp on every Developer ID signature.
if [[ "${EXPANDED_CODE_SIGN_IDENTITY_NAME:-}" == "Developer ID Application"* &&
  "${OTHER_CODE_SIGN_FLAGS:-}" != *--timestamp* ]]; then
  flags+=(--timestamp)
fi
# shellcheck disable=SC2206 # OTHER_CODE_SIGN_FLAGS is a word list by design.
extra=(${OTHER_CODE_SIGN_FLAGS:-})
/usr/bin/codesign "${flags[@]}" ${extra[@]+"${extra[@]}"} "$helpers/$name"
echo "trayzero-mcp: signed with ${EXPANDED_CODE_SIGN_IDENTITY_NAME:-$identity}"
