#!/usr/bin/env bash
# Pairs and syncs a released version with the current source over real TLS,
# each as host and as client. Uses loopback and in-memory stores only: no
# real device, app data or keystore.
#
#   tool/test_lan_sync_versions.sh [release tag]   (default mac-v1.0.12-78)
set -euo pipefail

cd "$(dirname "$0")/.."
release="${1:-mac-v1.0.12-78}"
work="$(mktemp -d "${TMPDIR:-/tmp}/lan-versions.XXXXXX")"
old_pid=
finish() {
  if [ -n "$old_pid" ]; then kill "$old_pid" 2>/dev/null || true; fi
  git worktree remove --force "$work/old" 2>/dev/null || true
  rm -rf "$work"
}
trap finish EXIT

mkdir "$work/meet"
git worktree add --quiet --detach "$work/old" "$release"
mkdir -p "$work/old/mobile/test/compat"
cp test/compat/lan_versions.dart "$work/old/mobile/test/compat/"
(cd "$work/old/mobile" && flutter pub get --enforce-lockfile >/dev/null)

(
  cd "$work/old/mobile"
  LAN_VERSION=old LAN_DIR="$work/meet" exec flutter test --no-pub \
    --reporter expanded test/compat/lan_versions.dart
) >"$work/old.log" 2>&1 &
old_pid=$!

new_status=0
LAN_VERSION=new LAN_DIR="$work/meet" flutter test --no-pub \
  --reporter expanded test/compat/lan_versions.dart || new_status=$?
old_status=0
wait "$old_pid" || old_status=$?
old_pid=

echo "--- $release ---"
cat "$work/old.log"
if [ "$new_status" -ne 0 ] || [ "$old_status" -ne 0 ]; then
  echo "Versions do not work together (current $new_status, $release $old_status)"
  exit 1
fi
echo "Current source and $release work together."
