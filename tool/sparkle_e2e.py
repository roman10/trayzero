#!/usr/bin/env python3
"""Exercise Sparkle in two disposable, sandboxed copies of Trayzero.

On a Mac with Flutter, Xcode, Node and the team's Developer ID, run:
    python3 mobile/tool/sparkle_e2e.py /path/to/older/Trayzero.app

Builds the current committed native shell with an in-process UI test driver.
The initial copy uses the older release's signed Flutter App.framework and
version. Use releases from the same Flutter SDK with compatible plugins.
No production feed, signing key for updates, app group or database is used.
macOS keeps the unique test container printed by the script after the run.
"""
import argparse
import email.utils
import os
from pathlib import Path
import plistlib
import re
import secrets
import shutil
import subprocess
import tempfile
import threading
from http.server import BaseHTTPRequestHandler, HTTPServer

import add_appcast_item as appcast

MOBILE = Path(__file__).resolve().parents[1]
TEAM = "368WCFCZ65"


def run(*args, **kwargs):
    return subprocess.run(args, check=True, **kwargs)


def build(work):
    archive = run("git", "archive", "HEAD", "--", ".", cwd=MOBILE, capture_output=True)
    run("tar", "-xf", "-", cwd=work, input=archive.stdout)
    delegate = work / "macos/Runner/AppDelegate.swift"
    source = delegate.read_text()
    if source.count("AppUpdater.shared.start()") != 1:
        raise RuntimeError("Review the test insertion point in AppDelegate.swift")
    driver = Path(__file__).with_suffix(".swift").read_text()
    instrumented = source.replace("AppUpdater.shared.start()",
                                  "AppUpdater.shared.start()\n    SparkleSmoke.run()")
    delegate.write_text(instrumented + "\n" + driver)
    run("flutter", "build", "macos", "--release", "--config-only", cwd=work)
    run("xcodebuild", "-workspace", "macos/Runner.xcworkspace", "-scheme", "Runner",
        "-configuration", "Release", "-derivedDataPath", work / "build/macos-release",
        "CODE_SIGN_IDENTITY=Developer ID Application", "DEVELOPMENT_TEAM=" + TEAM,
        "CODE_SIGN_STYLE=Manual", "PROVISIONING_PROFILE_SPECIFIER=",
        "OTHER_CODE_SIGN_FLAGS=--timestamp=none", "CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO",
        "build", cwd=work)


def info(app):
    return plistlib.loads((app / "Contents/Info.plist").read_bytes())


def smoke(work, previous):
    release = work / "build/macos-release"
    current = release / "Build/Products/Release/Trayzero.app"
    old, new = info(previous), info(current)
    source, target = old["CFBundleVersion"], new["CFBundleVersion"]
    if int(source) >= int(target):
        raise ValueError("The previous app must have a lower build number")
    old_flutter = previous / "Contents/Frameworks/App.framework"
    requirement = f'=anchor apple generic and certificate leaf[subject.OU] = "{TEAM}"'
    run("codesign", "--verify", "--strict", "-R", requirement, old_flutter)
    identities = subprocess.check_output(["security", "find-identity", "-v", "-p", "codesigning"], text=True)
    match = re.search(r'"(Developer ID Application: [^"]+ \(' + TEAM + r'\))"', identities)
    if not match:
        raise RuntimeError("Developer ID Application identity is required")
    sign = ["codesign", "--force", "--sign", match[1], "--options", "runtime", "--timestamp=none"]
    token = secrets.token_hex(10)
    bundle = "app.cleartray.sparkletest." + token
    print("Test sandbox:", bundle, flush=True)
    stage = Path(tempfile.mkdtemp(dir=work))
    events = []
    done = threading.Event()
    assets = {"appcast.xml": stage / "appcast.xml", "update.zip": stage / "update.zip"}
    expected = [f"started-{source}", "seeded", "appcast.xml", "update.zip", f"started-{target}", "verified"]

    class Handler(BaseHTTPRequestHandler):
        def log_message(self, *args):
            # Do not print the random URL component.
            pass

        def do_GET(self):
            path = self.path.split("?")[0]
            name = path.rsplit("/", 1)[-1]
            if path != f"/{token}/{name}" or name not in [*expected, "timeout"]:
                self.send_error(404)
                return
            events.append(name)
            print(name, flush=True)
            data = assets[name].read_bytes() if name in assets else b"OK"
            self.send_response(200)
            self.send_header("Content-Type", "application/xml" if name == "appcast.xml" else "application/octet-stream")
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            self.wfile.write(data)
            if name in ("verified", "timeout"):
                done.set()

    with HTTPServer(("127.0.0.1", 0), Handler) as server:
        base = f"http://127.0.0.1:{server.server_port}/{token}/"
        key = stage / "key"
        public = subprocess.check_output(["node", "-e", """
          const {privateKey, publicKey} = require('node:crypto').generateKeyPairSync('ed25519')
          const raw = (k,type) => k.export({type,format:'der'}).subarray(-32).toString('base64')
          require('node:fs').writeFileSync(process.argv[1], raw(privateKey,'pkcs8'), {mode:0o600})
          console.log(raw(publicKey,'spki'))
        """, key], text=True).strip()
        entitlements = stage / "test.entitlements"
        ent = plistlib.loads((work / "macos/Runner/Release.entitlements").read_text()
                             .replace("$(PRODUCT_BUNDLE_IDENTIFIER)", bundle).encode())
        del ent["com.apple.security.application-groups"]
        entitlements.write_bytes(plistlib.dumps(ent))
        app = stage / "Trayzero.app"
        run("ditto", current, app)
        contents = app / "Contents"
        # Without the helper the assistant host never accesses the shared group.
        (contents / "Helpers/trayzero-mcp-qa").unlink()
        # Its ID and app group belong to the app this copy was made from.
        shutil.rmtree(contents / "PlugIns/TrayzeroWidgets.appex")
        sparkle = contents / "Frameworks/Sparkle.framework"
        for part in ("XPCServices/Installer.xpc", "XPCServices/Downloader.xpc", "Autoupdate", "Updater.app"):
            run(*sign, "--preserve-metadata=entitlements", sparkle / "Versions/B" / part)
        run(*sign, sparkle)
        new.update(CFBundleIdentifier=bundle, SUFeedURL=base + "appcast.xml", SUPublicEDKey=public,
                   SUEnableAutomaticChecks=False, SmokeTarget=target,
                   NSAppTransportSecurity={"NSAllowsLocalNetworking": True})

        def seal():
            (contents / "Info.plist").write_bytes(plistlib.dumps(new))
            run(*sign, "--entitlements", entitlements, "--identifier", bundle, app)
            run("codesign", "--verify", "--deep", "--strict", app)

        seal()
        run("ditto", "-c", "-k", "--keepParent", app, assets["update.zip"])
        os.environ["SPARKLE_BIN"] = str(release / "SourcePackages/artifacts/sparkle/Sparkle/bin")
        signature, length = appcast.sign(assets["update.zip"], key)
        key.unlink()
        feed = appcast.empty_feed()
        item = appcast.build_item(
            os_name="macos", version=new["CFBundleShortVersionString"],
            build=int(target), url=base + "update.zip", signature=signature, length=length,
            pub_date=email.utils.formatdate(usegmt=True), notes_url=None, critical=False,
            min_system=new["LSMinimumSystemVersion"],
        )
        appcast.upsert(feed, item)
        appcast.write_feed(feed, assets["appcast.xml"])
        new.update(CFBundleVersion=source, CFBundleShortVersionString=old["CFBundleShortVersionString"])
        flutter = contents / "Frameworks/App.framework"
        flutter.rename(stage / "current.framework")
        run("ditto", old_flutter, flutter)
        seal()
        threading.Thread(target=server.serve_forever, daemon=True).start()
        try:
            run("open", "-n", app)
            if not done.wait(150) or events != expected:
                raise RuntimeError(f"Unexpected update sequence: {events}")
            if info(app)["CFBundleVersion"] != target:
                raise RuntimeError("Sparkle did not replace the initial bundle")
            run("codesign", "--verify", "--deep", "--strict", app)
            print(f"PASS: {source} -> {target}, synthetic Inbox row survived relaunch")
        finally:
            server.shutdown()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("previous", type=Path)
    args = parser.parse_args()
    (MOBILE / "build").mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=MOBILE / "build", prefix="sparkle-test.") as tmp:
        build(Path(tmp))
        smoke(Path(tmp), args.previous.resolve())
