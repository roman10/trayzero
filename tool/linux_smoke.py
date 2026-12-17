"""Exercise the installed desktop in check_linux_container.sh's throwaway account."""

import argparse
import json
import os
from pathlib import Path
import sqlite3
import subprocess
import time

from assistant_e2e import assert_exit_ok, wait_for

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--after-upgrade", action="store_true",
                    help="reopen the disposable test account after installing a newer .deb")
upgrade = parser.parse_args().after_upgrade
home = Path.home()
data = home / ".local/share/app.cleartray"
if home != Path("/home/tester") or data.exists() != upgrade:
    raise SystemExit("Use check_linux_container.sh in its disposable Ubuntu container")

title = "ubuntu smoke"


def run(*args):
    return subprocess.run(args, check=True, text=True, capture_output=True).stdout


def screenshot(name):
    time.sleep(1)
    run("scrot", f"{name}.png")


def visible_window():
    result = subprocess.run(
        ["xdotool", "search", "--onlyvisible", "--name", "^Trayzero$"],
        capture_output=True, text=True,
    )
    return result.stdout.splitlines()[0] if result.stdout else None


def captured():
    with sqlite3.connect(f"file:{data}/cleartray.sqlite?mode=ro", uri=True) as db:
        rows = db.execute("SELECT status FROM items WHERE title = ?", (title,))
        return rows.fetchall() == [("inbox",)]


def initialized():
    path = data / "cleartray.sqlite"
    if not path.exists():
        return False
    with sqlite3.connect(f"file:{path}?mode=ro", uri=True) as db:
        return db.execute("PRAGMA user_version").fetchone()[0] > 0


def launch(stage):
    app = subprocess.Popen(["trayzero"])
    try:
        window = wait_for("Trayzero first frame", visible_window, timeout=40)
        wait_for("complete schema in the assistant's data directory", initialized, timeout=30)
        run("xdotool", "windowactivate", "--sync", window)
        screenshot(stage)
        if stage == "capture":
            run("xdotool", "key", "ctrl+n")
            time.sleep(0.5)
            run("xdotool", "type", "--delay", "40", title)
            time.sleep(0.5)
            run("xdotool", "key", "--clearmodifiers", "--delay", "120", "Return")
            wait_for("one Inbox item from Ctrl+N", captured)
            screenshot("inbox")
        if stage in ("restart", "upgrade"):
            assert captured(), "Expected the same item after restart"
            run("xdotool", "windowsize", "--sync", window, "840", "620")
            run("xdotool", "key", "ctrl+f")
            time.sleep(0.5)
            run("xdotool", "type", "ubuntu")
            screenshot(f"{stage}-compact-search")
        run("wmctrl", "-i", "-c", hex(int(window)))
        assert_exit_ok(app)
    except Exception:
        screenshot("failure")
        raise
    finally:
        if app.poll() is None:
            app.kill()
            app.wait()


os.environ["XDG_RUNTIME_DIR"] = str(home / "run")
(home / "run").mkdir(mode=0o700, exist_ok=upgrade)
wait_for("Xvfb", lambda: subprocess.run(
    ["xdotool", "getdisplaygeometry"], capture_output=True
).returncode == 0)
manager = subprocess.Popen(["openbox"])
try:
    wait_for("Openbox", lambda: subprocess.run(
        ["wmctrl", "-m"], capture_output=True
    ).returncode == 0)
    if upgrade:
        launch("upgrade")
    else:
        launch("onboarding")
        # Bypass onboarding in this isolated profile without relying on coordinates.
        prefs = data / "shared_preferences.json"
        settings = json.loads(prefs.read_text()) if prefs.exists() else {}
        settings["flutter.onboarding_complete_v1"] = True
        prefs.write_text(json.dumps(settings))
        launch("capture")
        launch("restart")
finally:
    manager.terminate()
    manager.wait()
