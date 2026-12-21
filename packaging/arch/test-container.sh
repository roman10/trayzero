#!/usr/bin/env bash
# Run from any directory. Only export the recipe after testing the exact
# release archive in a disposable Arch system. No network release is needed.
set -euo pipefail
cd "$(dirname "$0")/../.."
version=$(awk '/^version:/ { print $2 }' pubspec.yaml)
[[ $version =~ ^([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)$ ]] || exit 1
release=${BASH_REMATCH[1]}
build=${BASH_REMATCH[2]}
archive=trayzero-$release-$build-linux-x86_64.tar.gz
out=build/desktop
test -f "$out/$archive" || { echo "Missing $out/$archive" >&2; exit 1; }
hash=$(awk -v file="$archive" '$2 == file { print $1 }' "$out/SHA256SUMS-linux.txt")
[[ $hash =~ ^[a-f0-9]{64}$ ]] || { echo "Missing or duplicate checksum for $archive" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
tag=v$release
if [[ ${GITHUB_REF_NAME:-} == linux-v* ]]; then tag=linux-v$release-$build; fi
sed -e "s/@TAG@/$tag/g" -e "s/@VERSION@/$release/g" -e "s/@BUILD@/$build/g" -e "s/@SHA256@/$hash/g" \
  packaging/arch/PKGBUILD.in > "$tmp/PKGBUILD"
bash -n "$tmp/PKGBUILD"
docker run --rm --platform linux/amd64 \
  -v "$PWD/$out/$archive:/input/$archive:ro" \
  -v "$tmp/PKGBUILD:/input/PKGBUILD:ro" \
  -v "$PWD/packaging/arch/check.sh:/check.sh:ro" \
  archlinux:base bash /check.sh > "$tmp/.SRCINFO"
grep -Fxq "pkgbase = trayzero-bin" "$tmp/.SRCINFO"
grep -Fq "sha256sums = $hash" "$tmp/.SRCINFO"
cd "$out"
COPYFILE_DISABLE=1 tar -czf trayzero-bin-arch.tar.gz -C "$tmp" PKGBUILD .SRCINFO
if command -v sha256sum >/dev/null; then
  sha256sum trayzero-bin-arch.tar.gz > SHA256SUMS-arch.txt
else
  shasum -a 256 trayzero-bin-arch.tar.gz > SHA256SUMS-arch.txt
fi
