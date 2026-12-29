#!/bin/bash
# Verify the actual app, nested helper and widget extension before archiving or launching them.
set -euo pipefail
cd "$(dirname "$0")/.."
app="${1:?Expected path to Trayzero.app}"
case "${2:?Expected dev, qa or production}" in
  dev|qa) id="app.cleartray.mac.$2"; group="368WCFCZ65.$id"; name=trayzero-mcp-qa; icon=AppIcon-Dev ;;
  production) id=app.cleartray.mac; group=368WCFCZ65.app.cleartray.assistants; name=trayzero-mcp; icon=AppIcon ;;
  *) exit 64 ;;
esac
case "$2" in
  dev) title="Trayzero Dev" ;;
  qa) title="Trayzero QA" ;;
  production) title=Trayzero ;;
esac
helper="$app/Contents/Helpers/$name"
widgets="$app/Contents/PlugIns/TrayzeroWidgets.appex"
tmp="$(mktemp -d)"
trap 'rm -f "$tmp/check" "$tmp/entitlements"; rmdir "$tmp"' EXIT
xcrun swiftc macos/Runner/DesktopIdentity.swift \
  macos/TrayzeroWidgets/WidgetStore.swift tool/check_macos_identity.swift -o "$tmp/check"
"$tmp/check"
codesign --verify --deep --strict "$app"
test -x "$helper"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Contents/Info.plist")" = "$id"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$widgets/Contents/Info.plist")" = "$id.widgets"
for key in CFBundleName CFBundleDisplayName; do
  test "$(/usr/libexec/PlistBuddy -c "Print :$key" "$app/Contents/Info.plist")" = "$title"
done
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIconName' "$app/Contents/Info.plist")" = "$icon"
# macOS ignores an extension whose version differs from its app's.
for key in CFBundleShortVersionString CFBundleVersion; do
  test "$(/usr/libexec/PlistBuddy -c "Print :$key" "$widgets/Contents/Info.plist")" = \
    "$(/usr/libexec/PlistBuddy -c "Print :$key" "$app/Contents/Info.plist")"
done
for bin in "$app" "$helper" "$widgets"; do
  expected="$id"
  if [[ "$bin" == "$helper" ]]; then expected="$id.mcphelper"; fi
  if [[ "$bin" == "$widgets" ]]; then expected="$id.widgets"; fi
  info="$(codesign -dv "$bin" 2>&1)"
  grep -Fxq "Identifier=$expected" <<<"$info"
  if [[ "$2" != dev ]]; then grep -Fxq 'TeamIdentifier=368WCFCZ65' <<<"$info"; fi
  codesign -d --entitlements :- "$bin" >"$tmp/entitlements" 2>/dev/null
  python3 - "$tmp/entitlements" "$group" <<'PY'
import plistlib, sys
with open(sys.argv[1], 'rb') as file:
    ent = plistlib.load(file)
if ent.get('com.apple.security.app-sandbox') is not True or ent.get('com.apple.security.application-groups') != [sys.argv[2]]:
    sys.exit("Unexpected Trayzero sandbox or MCP group")
PY
done
# The `trayzero` command (ADR 0028) runs outside the sandbox, to start the helper.
for file in trayzero trayzero-cli; do
  test -x "$app/Contents/Helpers/$file"
  info="$(codesign -dv "$app/Contents/Helpers/$file" 2>&1)"
  grep -Fxq "Identifier=$id.$file" <<<"$info"
  if codesign -d --entitlements - "$app/Contents/Helpers/$file" 2>/dev/null | grep -q app-sandbox; then
    echo "Unexpected sandbox on $file" >&2
    exit 1
  fi
done
"$app/Contents/Helpers/trayzero" add --help | grep -Fq 'trayzero add'
echo "Verified $id, its helper, its command and its widgets in $group"
