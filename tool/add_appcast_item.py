#!/usr/bin/env python3
"""Add or replace one desktop release in the Trayzero update feed.

The feed is the Sparkle appcast at website/public/updates/appcast.xml,
served as https://trayzero.app/updates/appcast.xml. macOS reads it with
Sparkle; Windows and Linux read it in Dart and open the download.

Signs the artifact with Sparkle's `sign_update` (EdDSA) and writes one
<item> for (os, build), newest build first. An item with the same os and
build is replaced, so re-running after a rebuild is safe.

    python3 mobile/tool/add_appcast_item.py --os windows \\
        --file build/Trayzero-1.1.0-Setup.exe --version 1.1.0 --build 74 \\
        --url https://github.com/roman10/trayzero/releases/download/v1.1.0/Trayzero-1.1.0-Setup.exe

Environment:
  SPARKLE_BIN       directory holding sign_update (else found on PATH)
  SPARKLE_KEY_FILE  private key, default $HOME/private_keys/sparkle_ed25519_private.key

Python 3 standard library only. Tests: python3 -m unittest mobile/tool/test_add_appcast_item.py
"""

from __future__ import annotations

import argparse
import email.utils
import os
import re
import shutil
import subprocess
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

SPARKLE_NS = "http://www.andymatuschak.org/xml-namespaces/sparkle"
OSES = ("macos", "windows", "linux")
REPO_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_APPCAST = REPO_ROOT / "website" / "public" / "updates" / "appcast.xml"

ET.register_namespace("sparkle", SPARKLE_NS)


def sp(name: str) -> str:
    return f"{{{SPARKLE_NS}}}{name}"


def default_key_file() -> Path:
    env = os.environ.get("SPARKLE_KEY_FILE")
    if env:
        return Path(env).expanduser()
    return Path(os.environ.get("HOME", "~")).expanduser() / "private_keys" / "sparkle_ed25519_private.key"


def find_sign_update() -> str:
    bin_dir = os.environ.get("SPARKLE_BIN")
    if bin_dir:
        candidate = Path(bin_dir).expanduser() / "sign_update"
        if candidate.is_file():
            return str(candidate)
        raise SystemExit(f"sign_update not found in SPARKLE_BIN={bin_dir}")
    found = shutil.which("sign_update")
    if not found:
        raise SystemExit("sign_update not found: set SPARKLE_BIN to Sparkle's bin directory")
    return found


def parse_sign_output(output: str) -> tuple[str, int]:
    """Reads `sparkle:edSignature="..." length="..."` from sign_update."""
    sig = re.search(r'sparkle:edSignature="([^"]+)"', output)
    length = re.search(r'length="(\d+)"', output)
    if not sig or not length:
        raise ValueError(f"Unexpected sign_update output: {output.strip()!r}")
    return sig.group(1), int(length.group(1))


def sign(file: Path, key_file: Path) -> tuple[str, int]:
    if not key_file.is_file():
        raise SystemExit(f"Sparkle private key not found: {key_file} (set SPARKLE_KEY_FILE)")
    result = subprocess.run(
        [find_sign_update(), "-f", str(key_file), str(file)],
        check=True,
        capture_output=True,
        text=True,
    )
    return parse_sign_output(result.stdout)


def empty_feed() -> ET.ElementTree:
    rss = ET.Element("rss", {"version": "2.0"})
    channel = ET.SubElement(rss, "channel")
    ET.SubElement(channel, "title").text = "Trayzero"
    ET.SubElement(channel, "link").text = "https://trayzero.app"
    ET.SubElement(channel, "description").text = "Trayzero desktop updates"
    ET.SubElement(channel, "language").text = "en"
    return ET.ElementTree(rss)


def load_feed(path: Path) -> ET.ElementTree:
    if not path.exists():
        return empty_feed()
    tree = ET.parse(path)
    if tree.getroot().tag != "rss" or tree.getroot().find("channel") is None:
        raise SystemExit(f"{path} is not an RSS appcast")
    return tree


def item_key(item: ET.Element) -> tuple[str, int]:
    """(os, build) of an item; os defaults to macos as Sparkle reads it."""
    enclosure = item.find("enclosure")
    os_name = (enclosure.get(sp("os")) if enclosure is not None else None) or "macos"
    try:
        build = int((item.findtext(sp("version")) or "").strip())
    except ValueError:
        build = -1
    return os_name, build


def build_item(
    *,
    os_name: str,
    version: str,
    build: int,
    url: str,
    signature: str,
    length: int,
    pub_date: str,
    notes_url: str | None,
    critical: bool,
    min_system: str | None,
) -> ET.Element:
    item = ET.Element("item")
    ET.SubElement(item, "title").text = f"Version {version}"
    ET.SubElement(item, "pubDate").text = pub_date
    ET.SubElement(item, sp("version")).text = str(build)
    ET.SubElement(item, sp("shortVersionString")).text = version
    if notes_url:
        ET.SubElement(item, sp("releaseNotesLink")).text = notes_url
    if critical:
        ET.SubElement(item, sp("criticalUpdate"))
    if min_system:
        ET.SubElement(item, sp("minimumSystemVersion")).text = min_system
    ET.SubElement(
        item,
        "enclosure",
        {
            "url": url,
            "length": str(length),
            "type": "application/octet-stream",
            sp("os"): os_name,
            sp("edSignature"): signature,
        },
    )
    return item


def upsert(tree: ET.ElementTree, item: ET.Element) -> None:
    """Replaces the item with the same (os, build), then orders items newest
    build first (macOS, Windows, Linux within one build)."""
    channel = tree.getroot().find("channel")
    key = item_key(item)
    items = [i for i in channel.findall("item") if item_key(i) != key]
    for old in channel.findall("item"):
        channel.remove(old)
    items.append(item)

    def order(i: ET.Element) -> tuple[int, int]:
        os_name, build = item_key(i)
        return (-build, OSES.index(os_name) if os_name in OSES else len(OSES))

    for i in sorted(items, key=order):
        channel.append(i)


def write_feed(tree: ET.ElementTree, path: Path) -> None:
    ET.indent(tree, space="  ")
    path.parent.mkdir(parents=True, exist_ok=True)
    tree.write(path, encoding="utf-8", xml_declaration=True)
    with path.open("a", encoding="utf-8") as f:
        f.write("\n")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--os", required=True, choices=OSES, dest="os_name")
    parser.add_argument("--file", type=Path, help="the artifact to sign (needed unless --signature and --length)")
    parser.add_argument("--version", required=True, help="x.y.z")
    parser.add_argument("--build", required=True, type=int, help="build number, the +N of the pubspec version")
    parser.add_argument("--url", required=True, help="https GitHub release asset URL")
    parser.add_argument("--notes-url", help="https release notes page")
    parser.add_argument("--critical", action="store_true", help="mark as a critical update")
    parser.add_argument("--min-system", help="minimum macOS version, e.g. 11.0 (macOS only)")
    parser.add_argument("--appcast", type=Path, default=DEFAULT_APPCAST)
    parser.add_argument("--pub-date", help="RFC 822 date (default: now)")
    parser.add_argument("--signature", help="skip signing: use this edSignature (tests)")
    parser.add_argument("--length", type=int, help="skip signing: use this length (tests)")
    args = parser.parse_args(argv)

    if not re.fullmatch(r"\d+\.\d+\.\d+", args.version):
        parser.error("--version must be x.y.z")
    if args.build <= 0:
        parser.error("--build must be positive")
    for name in ("url", "notes_url"):
        value = getattr(args, name)
        if value and not value.startswith("https://"):
            parser.error(f"--{name.replace('_', '-')} must be an https URL")
    if args.min_system and args.os_name != "macos":
        parser.error("--min-system applies to macOS only")

    if (args.signature is None) != (args.length is None):
        parser.error("--signature and --length go together")
    if args.signature is not None:
        signature, length = args.signature, args.length
    else:
        if not args.file or not args.file.is_file():
            parser.error("--file must name the artifact to sign")
        signature, length = sign(args.file, default_key_file())

    tree = load_feed(args.appcast)
    upsert(
        tree,
        build_item(
            os_name=args.os_name,
            version=args.version,
            build=args.build,
            url=args.url,
            signature=signature,
            length=length,
            pub_date=args.pub_date or email.utils.formatdate(usegmt=True),
            notes_url=args.notes_url,
            critical=args.critical,
            min_system=args.min_system,
        ),
    )
    write_feed(tree, args.appcast)
    print(f"{args.appcast}: {args.os_name} {args.version} ({args.build})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
