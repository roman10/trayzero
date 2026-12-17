"""Tests for add_appcast_item.py.

    python3 -m unittest mobile/tool/test_add_appcast_item.py
"""

import shutil
import sys
import tempfile
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import add_appcast_item as tool  # noqa: E402

URL = "https://github.com/roman10/trayzero/releases/download/v{v}/{name}"


class AddAppcastItemTest(unittest.TestCase):
    def setUp(self):
        self.dir = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.dir)
        self.feed = self.dir / "appcast.xml"
        tool.write_feed(tool.empty_feed(), self.feed)

    def add(self, os_name, version, build, *extra, sig="sig=="):
        name = {"macos": "Trayzero.zip", "windows": "Setup.exe", "linux": "a.deb"}[os_name]
        tool.main(
            [
                "--os", os_name,
                "--version", version,
                "--build", str(build),
                "--url", URL.format(v=version, name=name),
                "--appcast", str(self.feed),
                "--pub-date", "Thu, 10 Dec 2026 09:00:00 GMT",
                "--signature", sig,
                "--length", "1234",
                *extra,
            ]
        )

    def items(self):
        channel = ET.parse(self.feed).getroot().find("channel")
        return [tool.item_key(i) for i in channel.findall("item")]

    def test_writes_a_complete_item(self):
        self.add("macos", "1.1.0", 74, "--notes-url", "https://trayzero.app/r/1.1.0",
                 "--critical", "--min-system", "11.0")
        root = ET.parse(self.feed).getroot()
        channel = root.find("channel")
        self.assertEqual(channel.findtext("title"), "Trayzero")
        item = channel.find("item")
        self.assertEqual(item.findtext(tool.sp("version")), "74")
        self.assertEqual(item.findtext(tool.sp("shortVersionString")), "1.1.0")
        self.assertEqual(item.findtext(tool.sp("releaseNotesLink")), "https://trayzero.app/r/1.1.0")
        self.assertIsNotNone(item.find(tool.sp("criticalUpdate")))
        self.assertEqual(item.findtext(tool.sp("minimumSystemVersion")), "11.0")
        enclosure = item.find("enclosure")
        self.assertEqual(enclosure.get(tool.sp("os")), "macos")
        self.assertEqual(enclosure.get(tool.sp("edSignature")), "sig==")
        self.assertEqual(enclosure.get("length"), "1234")
        self.assertEqual(enclosure.get("type"), "application/octet-stream")
        text = self.feed.read_text()
        self.assertIn('xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle"', text)
        self.assertTrue(text.startswith("<?xml"))

    def test_newest_first_and_one_item_per_os_and_build(self):
        self.add("windows", "1.1.0", 74)
        self.add("linux", "1.1.0", 74)
        self.add("macos", "1.2.0", 80)
        self.add("macos", "1.1.0", 74)
        self.add("windows", "1.2.0", 80)
        self.assertEqual(
            self.items(),
            [("macos", 80), ("windows", 80), ("macos", 74), ("windows", 74), ("linux", 74)],
        )

    def test_replaces_the_same_os_and_build(self):
        self.add("windows", "1.1.0", 74, sig="old==")
        self.add("windows", "1.1.0", 74, sig="new==")
        channel = ET.parse(self.feed).getroot().find("channel")
        items = channel.findall("item")
        self.assertEqual(len(items), 1)
        self.assertEqual(items[0].find("enclosure").get(tool.sp("edSignature")), "new==")

    def test_rejects_bad_input(self):
        for bad in (
            ["--version", "1.1"],
            ["--url", "http://example.com/a.exe"],
            ["--min-system", "11.0"],
        ):
            with self.subTest(bad=bad), self.assertRaises(SystemExit):
                args = {
                    "--os": "windows", "--version": "1.1.0", "--build": "74",
                    "--url": "https://example.com/a.exe",
                }
                flat = []
                for k, v in args.items():
                    if k not in bad:
                        flat += [k, v]
                tool.main(flat + bad + ["--appcast", str(self.feed),
                                        "--signature", "s", "--length", "1"])

    def test_parses_sign_update_output(self):
        sig, length = tool.parse_sign_output('sparkle:edSignature="abc+/=" length="42"\n')
        self.assertEqual((sig, length), ("abc+/=", 42))
        with self.assertRaises(ValueError):
            tool.parse_sign_output("error: no key")

    def test_repo_feed_is_a_valid_channel(self):
        root = ET.parse(tool.DEFAULT_APPCAST).getroot()
        channel = root.find("channel")
        self.assertEqual(root.tag, "rss")
        self.assertEqual(channel.findtext("link"), "https://trayzero.app")
        self.assertEqual(channel.findtext("language"), "en")
        seen = set()
        for item in channel.findall("item"):
            key = tool.item_key(item)
            self.assertNotIn(key, seen)
            seen.add(key)
            self.assertIn(key[0], ("macos", "windows", "linux"))
            self.assertGreater(key[1], 0)
            enclosure = item.find("enclosure")
            self.assertTrue(enclosure.get("url").startswith("https://github.com/roman10/trayzero/releases/download/"))
            self.assertTrue(enclosure.get(tool.sp("edSignature")))
            self.assertGreater(int(enclosure.get("length")), 0)


if __name__ == "__main__":
    unittest.main()
