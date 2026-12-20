#!/usr/bin/env bash
# In the disposable Arch container only. Reserve stdout for .SRCINFO.
set -euo pipefail
test -f /.dockerenv && test -f /input/PKGBUILD || exit 1
exec 3>&1 1>&2
pacman -Syu --noconfirm --needed base-devel
useradd -m builder
cd /home/builder
cp /input/* .
chown builder:builder PKGBUILD trayzero-*.tar.gz
# makepkg uses the local archive with the same name as the remote source.
# Reject a bad digest before allowing it to extract or package any files.
runuser -u builder -- makepkg --verifysource
runuser -u builder -- makepkg --printsrcinfo > .SRCINFO
mapfile -t deps < <(awk '$1 == "depends" { print $3 }' .SRCINFO)
pacman -S --needed --noconfirm "${deps[@]}"
runuser -u builder -- makepkg --noconfirm
pacman -U --noconfirm ./trayzero-bin-*.pkg.tar.zst
test "$(readlink -f /usr/bin/trayzero)" = /opt/trayzero/trayzero
test -f /opt/trayzero/.arch-package
test -x /opt/trayzero/trayzero-mcp
trayzero --version
test -f /usr/share/applications/app.cleartray.desktop
test -f /usr/share/icons/hicolor/1024x1024/apps/app.cleartray.png
for exe in trayzero trayzero-mcp trayzero-cli; do
  ldd "/opt/trayzero/$exe" | tee linked.txt
  if grep -q 'not found' linked.txt; then exit 1; fi
done
# The runner only shows its window after the first Flutter frame.
pacman -S --needed --noconfirm xorg-server-xvfb xdotool mesa ttf-dejavu dbus
runuser -u builder -- xvfb-run -a dbus-run-session -- bash -eu -c '
  export XDG_RUNTIME_DIR=$(mktemp -d) LIBGL_ALWAYS_SOFTWARE=1
  trayzero &
  pid=$!
  trap "kill $pid 2>/dev/null || true" EXIT
  timeout 60 xdotool search --sync --onlyvisible --name "^Trayzero$"
  kill -0 "$pid"
'
pacman -R --noconfirm trayzero-bin
test ! -e /opt/trayzero
test ! -L /usr/bin/trayzero
cat .SRCINFO >&3
