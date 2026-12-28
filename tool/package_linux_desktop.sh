#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
bundle=${1:-build/linux/x64/release/bundle}
version=$(awk '/^version:/ { print $2 }' pubspec.yaml)
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+\+[0-9]+$ ]]; then
  echo "Expected x.y.z+build in pubspec.yaml" >&2
  exit 1
fi
test -x "$bundle/trayzero"
test -x "$bundle/trayzero-mcp"
test -x "$bundle/trayzero-cli"
# A stale bundle would make the in-app updater report the wrong build.
python3 - "$bundle/data/flutter_assets/version.json" "$version" <<'PY'
import json, sys
with open(sys.argv[1]) as file:
    info = json.load(file)
if f"{info['version']}+{info['build_number']}" != sys.argv[2]:
    sys.exit("Bundle version does not match pubspec.yaml")
PY
# The bundle may have been built on a different machine.
machine=$(LC_ALL=C readelf -h "$bundle/trayzero" | awk -F ': *' '$1 ~ /^[[:space:]]*Machine$/ { print $2 }')
case "$machine" in
  'Advanced Micro Devices X86-64') arch=amd64; cpu=x86_64 ;;
  'AArch64') arch=arm64; cpu=aarch64 ;;
  *) printf 'Unsupported Trayzero ELF architecture: %s\n' "$machine" >&2; exit 1 ;;
esac

package_dir=$(mktemp -d)
trap 'rm -rf "$package_dir"' EXIT
chmod 0755 "$package_dir"
mkdir -p "$package_dir"/{DEBIAN,opt/trayzero,usr/bin}
cp -a "$bundle/." "$package_dir/opt/trayzero/"
ln -s /opt/trayzero/trayzero "$package_dir/usr/bin/trayzero"
install -Dm644 linux/app.cleartray.desktop \
  "$package_dir/usr/share/applications/app.cleartray.desktop"
install -Dm644 assets/icon/trayzero-1024.png \
  "$package_dir/usr/share/icons/hicolor/1024x1024/apps/app.cleartray.png"
install -Dm644 LICENSE "$package_dir/usr/share/doc/trayzero/copyright"
cat > "$package_dir/DEBIAN/control" <<EOF
Package: trayzero
Version: $version
Section: office
Priority: optional
Architecture: $arch
Maintainer: Trayzero <support@trayzero.app>
Depends: libgtk-3-0t64, libstdc++6, libsqlite3-0, libcurl4t64, libsecret-1-0, libgl1, libegl1, libgles2, gstreamer1.0-plugins-base, gstreamer1.0-plugins-good, gstreamer1.0-libav, xdg-desktop-portal, xdg-desktop-portal-gtk
Recommends: libayatana-appindicator3-1, gnome-keyring, avahi-daemon
Homepage: https://trayzero.app
Description: Local-first GTD task manager
 Capture, organize, and review tasks and Projects offline.
EOF

# Trayzero can be running without a window, for an AI assistant (ADR 0023).
# Removing the package ends it; an upgrade leaves it running. The helpers go
# first, since they would start the app again.
cat > "$package_dir/DEBIAN/prerm" <<'EOF'
#!/bin/sh
set -e
if [ "$1" = remove ]; then
  for program in trayzero-mcp trayzero; do
    for exe in /proc/[0-9]*/exe; do
      case "$(readlink "$exe" || true)" in
        "/opt/trayzero/$program" | "/opt/trayzero/$program (deleted)")
          pid=${exe#/proc/}
          kill "${pid%/exe}" 2>/dev/null || true
          ;;
      esac
    done
  done
fi
EOF
chmod 0755 "$package_dir/DEBIAN/prerm"

mkdir -p build/desktop
deb="trayzero_${version}_${arch}.deb"
archive="trayzero-${version/+/-}-linux-${cpu}.tar.gz"
dpkg-deb --root-owner-group --build "$package_dir" "build/desktop/$deb"
# Arch uses the same installed tree, without Debian control scripts.
tar --sort=name --owner=0 --group=0 --numeric-owner \
  -czf "build/desktop/$archive" -C "$package_dir" opt usr
cd build/desktop
sha256sum "$deb" "$archive" > SHA256SUMS-linux.txt
sha256sum -c SHA256SUMS-linux.txt
