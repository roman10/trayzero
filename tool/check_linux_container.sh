#!/usr/bin/env bash
# Run from the Flutter project after packaging. The clean Ubuntu image has
# neither the build toolchain nor the developer libraries used by desktop CI.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/linux-screenshots
docker run --rm -i --platform linux/amd64 \
  -v "$PWD/build/desktop:/packages:ro" \
  -v "$PWD/tool:/tool:ro" \
  -v "$PWD/build/linux-screenshots:/screenshots" \
  -e DEBIAN_FRONTEND=noninteractive ubuntu:24.04 bash -seu <<'CONTAINER'
cd /packages
sha256sum -c SHA256SUMS-linux.txt
deb=$(awk '$2 ~ /^trayzero_.*_amd64\.deb$/ {print $2}' SHA256SUMS-linux.txt)
test -f "$deb"
apt-get update -qq
apt-get install -y --no-install-recommends "./$deb"
# Check the executable's full startup dependency tree before test tools add
# libraries. The Flutter bundle also includes an unused Android JNI bridge.
for exe in /opt/trayzero/{trayzero,trayzero-mcp,trayzero-cli}; do
  deps=$(ldd "$exe")
  if grep -q 'not found' <<< "$deps"; then
    echo "$deps"
    exit 1
  fi
done
test "$(readlink -f /usr/bin/trayzero)" = /opt/trayzero/trayzero
# The command is the app's own executable, given arguments (ADR 0028).
trayzero --version
trayzero --help | grep -q 'trayzero add'
test -f /usr/share/icons/hicolor/1024x1024/apps/app.cleartray.png

apt-get install -y --no-install-recommends desktop-file-utils python3 xvfb xauth \
  dbus openbox wmctrl xdotool scrot fonts-dejavu-core
desktop-file-validate /usr/share/applications/app.cleartray.desktop
useradd -m tester
cd /home/tester
trap 'cp -f /home/tester/*.png /screenshots/ 2>/dev/null || true' EXIT
runuser -u tester -- xvfb-run -a -s '-screen 0 1440x900x24' \
  dbus-run-session -- python3 /tool/linux_smoke.py
# Exercise the dpkg upgrade and removal scripts with a real user profile.
# Reinstalling the identical version only tests the package lifecycle.
test -f .local/share/app.cleartray/cleartray.sqlite
sha256sum .local/share/app.cleartray/cleartray.sqlite > /tmp/db.sha256
dpkg -i "/packages/$deb"
sha256sum -c /tmp/db.sha256
dpkg --remove trayzero
sha256sum -c /tmp/db.sha256
test ! -e /opt/trayzero
CONTAINER
