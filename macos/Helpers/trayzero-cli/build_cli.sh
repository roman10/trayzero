#!/bin/bash
# Builds the `trayzero` command (ADR 0028) into the app bundle being built:
#
#   Contents/Helpers/trayzero               what people run (trayzero.c)
#   Contents/Helpers/trayzero-cli           Dart's runtime for compiled code
#   Contents/Helpers/trayzero-cli-<arch>.aot  bin/trayzero_cli.dart, compiled
#
# Not one file, as on Linux: hardened runtime stops a program that Dart has
# appended code to, unless it may also run unsigned code. Kept apart, every
# part is signed and needs no entitlement.
#
# Run by the Runner target's "Build trayzero command" phase, after every phase
# that builds the app, so Xcode seals the app over the signed files. Debug
# builds leave the command out: it needs a build signed by the team.
#
# Dart compiles only for the kind of Mac it runs on. For the other kind, set
# TRAYZERO_OTHER_DART_SDK to that Mac's SDK of the same version
# (tool/fetch_other_dart_sdk.sh); without it the command is built for this
# kind only. tool/build_macos_release.sh sets it.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
helpers="${TARGET_BUILD_DIR:?}/${CONTENTS_FOLDER_PATH:?}/Helpers"
mkdir -p "$helpers"
rm -f "$helpers/trayzero" "$helpers/trayzero-cli" "$helpers"/trayzero-cli-*.aot
if [[ "${CONFIGURATION:?}" == Debug ]]; then exit 0; fi

work="${DERIVED_FILE_DIR:?}/trayzero-cli"
rm -rf "$work"
mkdir -p "$work"
own_sdk="${FLUTTER_ROOT:?}/bin/cache/dart-sdk"
host="$(lipo -archs "$own_sdk/bin/dart")"

cd "${SRCROOT:?}/.."
"$own_sdk/bin/dart" compile kernel bin/trayzero_cli.dart -o "$work/cli.dill" \
  "-DTRAYZERO_VERSION=${FLUTTER_BUILD_NAME:?}+${FLUTTER_BUILD_NUMBER:?}"

runtimes=()
launcher_arch=()
files=(trayzero trayzero-cli)
for arch in ${ARCHS:?}; do
  launcher_arch+=(-arch "$arch")
  if [[ "$arch" == "$host" ]]; then
    sdk="$own_sdk"
  elif [[ -n "${TRAYZERO_OTHER_DART_SDK:-}" ]]; then
    sdk="$TRAYZERO_OTHER_DART_SDK"
    if [[ "$(lipo -archs "$sdk/bin/dart")" != "$arch" ]] ||
      ! cmp -s "$sdk/revision" "$own_sdk/revision"; then
      echo "error: $sdk is not Flutter's Dart version for $arch" >&2
      exit 1
    fi
  else
    echo "trayzero command: left out for $arch (no TRAYZERO_OTHER_DART_SDK)"
    continue
  fi
  "$sdk/bin/dart" compile aot-snapshot "$work/cli.dill" \
    -o "$helpers/trayzero-cli-$arch.aot"
  runtimes+=("$sdk/bin/dartaotruntime")
  files+=("trayzero-cli-$arch.aot")
done
if [[ ${#runtimes[@]} -eq 0 ]]; then
  echo "error: no Dart SDK for the trayzero command on $ARCHS" >&2
  exit 1
fi
xcrun lipo -create "${runtimes[@]}" -output "$helpers/trayzero-cli"
xcrun --sdk macosx clang -Os -Wall -Werror "${launcher_arch[@]}" \
  "-mmacosx-version-min=${MACOSX_DEPLOYMENT_TARGET:?}" \
  "$here/trayzero.c" -o "$helpers/trayzero"
chmod 755 "$helpers/trayzero" "$helpers/trayzero-cli"

if [[ "${CODE_SIGNING_ALLOWED:-YES}" != "YES" ]]; then
  echo "trayzero command: code signing not allowed for this build"
  exit 0
fi

identity="${EXPANDED_CODE_SIGN_IDENTITY:--}"
[[ -z "$identity" ]] && identity="-"
flags=(--force --sign "$identity")
# With an ad-hoc signature, hardened runtime would refuse the compiled code:
# there is no team to match.
if [[ "${ENABLE_HARDENED_RUNTIME:-NO}" == "YES" && "$identity" != "-" ]]; then
  flags+=(--options runtime)
fi
# Notarization needs a secure timestamp on every Developer ID signature.
if [[ "${EXPANDED_CODE_SIGN_IDENTITY_NAME:-}" == "Developer ID Application"* &&
  "${OTHER_CODE_SIGN_FLAGS:-}" != *--timestamp* ]]; then
  flags+=(--timestamp)
fi
# shellcheck disable=SC2206 # OTHER_CODE_SIGN_FLAGS is a word list by design.
extra=(${OTHER_CODE_SIGN_FLAGS:-})
for file in "${files[@]}"; do
  /usr/bin/codesign "${flags[@]}" ${extra[@]+"${extra[@]}"} \
    --identifier "${PRODUCT_BUNDLE_IDENTIFIER:?}.${file%.aot}" "$helpers/$file"
done
echo "trayzero command: signed with ${EXPANDED_CODE_SIGN_IDENTITY_NAME:-$identity}"
