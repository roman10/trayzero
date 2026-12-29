#!/bin/bash
# Team-signed local QA, with an independent database and MCP endpoint.
# Never distribute this build or install it over the everyday app.
set -euo pipefail
cd "$(dirname "$0")/.."
out="$PWD/build/macos-qa"
app="$out/Build/Products/Release/Trayzero.app"
if pgrep -fx "$app/Contents/MacOS/Trayzero" >/dev/null; then
  echo "Quit the QA copy before rebuilding it." >&2
  exit 1
fi
flutter build macos --release --config-only
xcodebuild -workspace macos/Runner.xcworkspace -scheme Runner \
  -configuration Release -derivedDataPath "$out" \
  TRAYZERO_BUNDLE_ID=app.cleartray.mac.qa TRAYZERO_DISPLAY_NAME="Trayzero QA" \
  TRAYZERO_OTHER_DART_SDK="${TRAYZERO_OTHER_DART_SDK:-}" \
  CODE_SIGN_IDENTITY="Developer ID Application" DEVELOPMENT_TEAM=368WCFCZ65 \
  CODE_SIGN_STYLE=Manual PROVISIONING_PROFILE_SPECIFIER="" \
  OTHER_CODE_SIGN_FLAGS=--timestamp=none CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO build
tool/check_macos_identity.sh "$app" qa
echo "Local QA app: $app"
echo "QA helper: $app/Contents/Helpers/trayzero-mcp-qa"
echo "QA command: $app/Contents/Helpers/trayzero"
