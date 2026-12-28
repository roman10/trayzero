#!/usr/bin/env python3
"""Drives the built desktop app through trayzero-mcp, as an AI client does.

Linux, in a throwaway home folder:
  xvfb-run -a dbus-run-session -- python3 tool/assistant_e2e.py <bundle folder>
Needs xvfb, dbus, openbox, xdotool and wmctrl. With passwordless sudo it also checks
that another user is refused (--other-user nobody).

Windows uses the signed-in user's real Trayzero data, so it runs only where CI
is set, and needs a build with --dart-define=TRAYZERO_WINDOWS_ASSISTANTS=true.

Never run it on macOS: there the helper starts the installed app.
See ADR 0023 §2 for the behavior under test.
"""

import argparse
import json
import os
import pathlib
import queue
import re
import shutil
import sqlite3
import stat
import subprocess
import sys
import tempfile
import threading
import time

WINDOWS = sys.platform == "win32"
BACKGROUND = "--assistant-background"
IDLE_QUIT = 10  # Seconds after the last client leaves.


def wait_for(what, check, timeout=15.0):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        value = check()
        if value:
            return value
        time.sleep(0.1)
    raise AssertionError(f"timed out waiting for: {what}")


class LinuxDesktop:
    app_name, helper_name = "trayzero", "trayzero-mcp"

    def __init__(self, bundle):
        self.bundle = bundle
        # Short: socket paths hold about 100 bytes.
        self.root = pathlib.Path(tempfile.mkdtemp(prefix="tz"))
        runtime = self.root / "run"
        runtime.mkdir(mode=0o700)
        self.env = {
            k: v for k, v in os.environ.items() if not k.startswith("XDG_")
        } | {"HOME": str(self.root), "XDG_RUNTIME_DIR": str(runtime)}
        self.data = self.root / ".local/share/app.cleartray"
        self.data.mkdir(parents=True)
        self.socket = runtime / "trayzero/mcp.sock"
        self.manager = subprocess.Popen(
            ["openbox"], env=self.env, stderr=subprocess.DEVNULL
        )

    def set_enabled(self, on):
        switch = self.data / "assistants-enabled"
        switch.touch() if on else switch.unlink(missing_ok=True)

    def pids(self, name):
        found = []
        for link in pathlib.Path("/proc").glob("[0-9]*/exe"):
            try:
                if os.readlink(link) == str(self.bundle / name):
                    found.append(int(link.parent.name))
            except OSError:
                pass
        return found

    def visible_window(self):
        result = subprocess.run(
            ["xdotool", "search", "--onlyvisible", "--name", "^Trayzero$"],
            env=self.env,
            capture_output=True,
            text=True,
        )
        return result.stdout.split()[0] if result.stdout.split() else None

    def close_window(self):
        window = hex(int(self.visible_window()))
        subprocess.run(["wmctrl", "-i", "-c", window], env=self.env, check=True)

    def cleanup(self):
        self.manager.terminate()
        shutil.rmtree(self.root, ignore_errors=True)


class WindowsDesktop:
    app_name, helper_name = "Trayzero.exe", "trayzero-mcp.exe"
    key = r"Software\Trayzero\Assistants"

    def __init__(self, bundle):
        if not os.environ.get("CI"):
            sys.exit("On Windows this changes your own Trayzero data: CI only.")
        self.bundle = bundle
        self.env = dict(os.environ)
        self.data = pathlib.Path(os.environ["APPDATA"]) / "Trayzero/Trayzero"
        self.data.mkdir(parents=True, exist_ok=True)
        self.socket = pathlib.Path(os.environ["LOCALAPPDATA"]) / "Trayzero/mcp/mcp.sock"

    def set_enabled(self, on):
        import winreg

        with winreg.CreateKey(winreg.HKEY_CURRENT_USER, self.key) as key:
            winreg.SetValueEx(key, "Enabled", 0, winreg.REG_DWORD, int(on))

    def pids(self, name):
        out = subprocess.run(
            ["tasklist", "/FO", "CSV", "/NH", "/FI", f"IMAGENAME eq {name}"],
            capture_output=True,
            text=True,
            check=True,
        ).stdout
        return [int(pid) for pid in re.findall(r'^"[^"]+","(\d+)"', out, re.M)]

    def visible_window(self):
        import ctypes

        user32 = ctypes.windll.user32
        user32.FindWindowW.restype = ctypes.c_void_p
        window = user32.FindWindowW("FLUTTER_RUNNER_WIN32_WINDOW", "Trayzero")
        visible = window and user32.IsWindowVisible(ctypes.c_void_p(window))
        return window if visible else None

    def close_window(self):
        import ctypes

        window = ctypes.c_void_p(self.visible_window())
        ctypes.windll.user32.PostMessageW(window, 0x0010, 0, 0)  # WM_CLOSE

    def cleanup(self):
        self.set_enabled(False)


def assert_exit_ok(process, timeout=10):
    """A failure says how the app ended: a negative code is the signal."""
    code = process.wait(timeout=timeout)
    assert code == 0, f"Trayzero exited with {code}"


class Client:
    """An MCP client: starts the helper and speaks JSON lines with it."""

    started = []  # Every client, so that a failure can show what helpers said.

    def __init__(self, desktop, name="e2e-client", env=None):
        Client.started.append(self)
        self.name = name
        self.process = subprocess.Popen(
            [str(desktop.bundle / desktop.helper_name)],
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            env=env or desktop.env,
        )
        self.lines = queue.Queue()
        self.log = []
        threading.Thread(target=self._read, daemon=True).start()
        threading.Thread(target=self._read_log, daemon=True).start()
        self.next_id = 0

    def _read(self):
        for line in self.process.stdout:
            self.lines.put(line)
        self.lines.put(None)

    def _read_log(self):
        for line in self.process.stderr:
            self.log.append(line.decode(errors="replace"))

    def send(self, method, params=None, request=True):
        message = {"jsonrpc": "2.0", "method": method, "params": params or {}}
        if request:
            self.next_id += 1
            message["id"] = self.next_id
        self.process.stdin.write(json.dumps(message).encode() + b"\n")
        self.process.stdin.flush()
        return self.next_id

    def answer(self, request_id, timeout=20):
        deadline = time.monotonic() + timeout
        while True:
            line = self.lines.get(timeout=max(0.01, deadline - time.monotonic()))
            if line is None:
                raise AssertionError(f"connection closed; helper: {self.log}")
            message = json.loads(line)
            if message.get("id") == request_id:
                return message

    def request(self, method, params=None, timeout=20):
        return self.answer(self.send(method, params), timeout)

    def initialize(self):
        reply = self.request(
            "initialize",
            {
                "protocolVersion": "2025-06-18",
                "capabilities": {},
                "clientInfo": {"name": self.name, "version": "1"},
            },
            # Longer than the helper waits for a copy that is starting (30 s).
            timeout=40,
        )
        if "result" in reply:
            self.send("notifications/initialized", request=False)
        return reply

    def call(self, tool, **arguments):
        reply = self.request("tools/call", {"name": tool, "arguments": arguments})
        result = reply.get("result")
        assert result and not result.get("isError"), reply
        return json.loads(result["content"][0]["text"])

    def leave(self):
        """Closes stdin; returns the helper's exit code."""
        self.process.stdin.close()
        return self.process.wait(timeout=10)


def client_key(name):
    """AssistantClientKey.value for a client started by this script."""
    path = os.path.realpath(sys.executable)
    if WINDOWS:
        # The process may be the real interpreter behind a venv launcher.
        path = getattr(sys, "_base_executable", path)
    path = re.sub(
        r"[^/\\]+",
        lambda m: "*" if re.fullmatch(r"v?\d+\.\d+[\w.+-]*", m[0]) else m[0],
        path,
    )
    return path, f"{name}\n{path}"


class Suite:
    def __init__(self, desktop, other_user):
        self.d = desktop
        self.other_user = other_user
        self.app = str(desktop.bundle / desktop.app_name)

    # ---------- helpers ----------

    def app_pids(self):
        return self.d.pids(self.d.app_name)

    def start_app(self, *arguments, env=None):
        return subprocess.Popen(
            [self.app, *arguments],
            env=env or self.d.env,
            stdin=subprocess.DEVNULL,
            stdout=subprocess.DEVNULL,
            stderr=open(self.d.data / "app.log", "ab"),
        )

    def start_background(self, env=None):
        """Starts the app for an assistant and waits until it listens.

        A client started sooner finds no socket and starts a copy of its own,
        and either copy may then be the one that runs.
        """
        deadline = time.monotonic() + 15
        while True:
            app = self.start_app(BACKGROUND, env=env)
            wait_for(
                "the app to listen",
                # lexists: on Windows a socket is a reparse point stat() refuses.
                lambda: os.path.lexists(self.d.socket) or app.poll() is not None,
            )
            if app.poll() is None:
                return app
            # A copy that has just ended can hold the data a moment longer
            # (41, already running); the helper asks again then too.
            code = app.returncode
            assert code == 41 and time.monotonic() < deadline, (
                f"Trayzero exited with {code}"
            )
            time.sleep(0.4)

    def wait_until_closed(self, timeout=15.0):
        wait_for("Trayzero to end", lambda: not self.app_pids(), timeout)

    def query(self, sql, *parameters):
        db = sqlite3.connect(self.d.data / "cleartray.sqlite", timeout=10)
        try:
            with db:
                return db.execute(sql, parameters).fetchall()
        finally:
            db.close()

    def approve(self, name, access, path=None):
        """As if the person allowed [name], started by [path] or this script."""
        if path is None:
            path, value = client_key(name)
        else:
            value = f"{name}\n{path}"
        self.query(
            "INSERT OR REPLACE INTO assistant_clients "
            "(client_key, name, parent_path, access, approved_at) "
            "VALUES (?, ?, ?, ?, ?)",
            value,
            name,
            str(path),
            access,
            int(time.time()),
        )

    # ---------- checks, in order: each leaves the app closed ----------

    def check_turned_off(self):
        self.d.set_enabled(False)
        started = time.monotonic()
        reply = Client(self.d).initialize()
        assert reply["id"] == 1, reply
        assert "turned off in Trayzero" in reply["error"]["message"], reply
        assert time.monotonic() - started < 10
        self.wait_until_closed()
        assert not (self.d.data / "cleartray.sqlite").exists() or WINDOWS

    def check_not_set_up(self):
        self.d.set_enabled(True)
        client = Client(self.d)
        started = time.monotonic()
        reply = client.initialize()
        # The first start of a new build: Windows scans its files.
        print(f"    first start answered in {time.monotonic() - started:.1f} s")
        assert "not set up yet" in json.dumps(reply), reply
        assert not self.d.visible_window()
        client.leave()
        self.wait_until_closed(IDLE_QUIT + 10)
        (self.d.data / "shared_preferences.json").write_text(
            json.dumps({"flutter.onboarding_complete_v1": True})
        )

    def check_unknown_client_brings_window(self):
        client = Client(self.d, "unknown-app")
        assert "result" in client.initialize()
        wait_for("the approval window", self.d.visible_window)
        # The window stays when the client leaves: the person has it now.
        assert client.leave() == 0
        time.sleep(IDLE_QUIT + 3)
        assert self.d.visible_window() and len(self.app_pids()) == 1
        self.d.close_window()
        self.wait_until_closed()
        for name in ("e2e-client", "second-client"):
            self.approve(name, "capture")

    def check_background_start_and_tools(self):
        client = Client(self.d)
        started = time.monotonic()
        reply = client.initialize()
        assert reply["result"]["serverInfo"]["name"] == "trayzero", reply
        print(f"    cold start answered in {time.monotonic() - started:.1f} s")
        tools = [
            t["name"] for t in client.request("tools/list")["result"]["tools"]
        ]
        assert "list_items" in tools and "capture" in tools, tools
        assert "change_items" not in tools, tools
        before = client.call("list_items", view="inbox")["total"]
        # Keep the large multibyte request, respecting the 20,000-character
        # limit on each note. Check all four notes after the app exits.
        notes = "é日本!" * 5_000
        titles = ["Réserver", "Billets", "Hôtel", "Trajet"]
        client.call("capture", items=[{"title": t, "notes": notes} for t in titles])
        expected_total = before + len(titles)
        inbox = client.call("list_items", view="inbox")
        assert inbox["total"] == expected_total, inbox
        item = next(i for i in inbox["items"] if i["title"] == "Réserver")
        assert client.call("get_item", id=item["id"])
        assert not self.d.visible_window()

        second = Client(self.d, "second-client")
        assert "result" in second.initialize()
        assert second.call("list_contexts")
        assert client.leave() == 0
        # One client left: still running after the idle time.
        time.sleep(IDLE_QUIT + 3)
        assert second.call("list_items", view="inbox")["total"] == expected_total
        assert len(self.app_pids()) == 1 and not self.d.visible_window()
        assert second.leave() == 0
        self.wait_until_closed(IDLE_QUIT + 10)
        for title in titles:
            rows = self.query("SELECT added_by, notes FROM items WHERE title = ?", title)
            assert rows == [("e2e-client", notes)], f"Unexpected stored data for {title}"

    def check_idle_quit_is_clean(self):
        app = self.start_background()
        client = Client(self.d)
        assert "result" in client.initialize()
        assert len(self.app_pids()) == 1
        assert client.leave() == 0
        left = time.monotonic()
        code = app.wait(timeout=IDLE_QUIT + 10)
        elapsed = time.monotonic() - left
        print(f"    quit {elapsed:.1f} s after the last client, code {code}")
        assert code == 0
        assert IDLE_QUIT - 1 < elapsed < IDLE_QUIT + 5
        assert self.query("PRAGMA integrity_check") == [("ok",)]

    def check_simultaneous_starts(self):
        for _ in range(2):
            clients = [Client(self.d) for _ in range(6)]
            most = 0
            ids = [
                c.send(
                    "initialize",
                    {
                        "protocolVersion": "2025-06-18",
                        "capabilities": {},
                        "clientInfo": {"name": c.name, "version": "1"},
                    },
                )
                for c in clients
            ]
            for client, request_id in zip(clients, ids):
                assert "result" in client.answer(request_id)
                most = max(most, len(self.app_pids()))
            assert most == 1, f"{most} copies"
            assert not self.d.visible_window()
            for client in clients:
                client.leave()
            self.wait_until_closed(IDLE_QUIT + 10)

    def check_reconnect_while_quitting(self):
        """A client that arrives as the app quits gets the old copy or a new one."""
        for step in range(4):
            app = self.start_background()
            client = Client(self.d)
            assert "result" in client.initialize()
            client.leave()
            left = time.monotonic()
            time.sleep(max(0, IDLE_QUIT - 0.1 + step * 0.07 - (time.monotonic() - left)))
            late = Client(self.d)
            reply = late.initialize()
            assert "result" in reply, (step, reply)
            assert late.call("list_contexts")
            assert len(self.app_pids()) == 1
            late.leave()
            self.wait_until_closed(IDLE_QUIT + 10)
            assert app.wait(timeout=5) == 0

    def check_opening_ends_the_background(self):
        app = self.start_background()
        client = Client(self.d)
        assert "result" in client.initialize()
        assert not self.d.visible_window()
        assert self.start_app().wait(timeout=10) == 0
        wait_for("the window", self.d.visible_window)
        assert client.leave() == 0
        time.sleep(IDLE_QUIT + 3)
        assert app.poll() is None and self.d.visible_window()
        self.d.close_window()
        assert_exit_ok(app)

    def check_open_app_answers(self):
        app = self.start_app()
        wait_for("the window", self.d.visible_window)
        # A start from the helper leaves the open copy alone.
        assert self.start_app(BACKGROUND).wait(timeout=10) == 41
        client = Client(self.d)
        assert "result" in client.initialize()
        assert client.call("review_summary")
        assert len(self.app_pids()) == 1
        # Quitting closes the connection, and the helper ends.
        self.d.close_window()
        assert_exit_ok(app)
        assert client.process.wait(timeout=10) == 0

    def check_open_with_assistants_off(self):
        self.d.set_enabled(False)
        app = self.start_app()
        wait_for("the window", self.d.visible_window)
        reply = Client(self.d).initialize()
        assert "turned off in Trayzero" in reply["error"]["message"], reply
        self.d.close_window()
        assert_exit_ok(app)
        self.d.set_enabled(True)

    # ---------- Linux only ----------

    def command(self, *arguments, timeout=60):
        """Runs `trayzero …` as a shell does; (exit code, stdout, stderr)."""
        result = subprocess.run(
            [self.app, *arguments],
            env=self.d.env,
            stdin=subprocess.DEVNULL,
            capture_output=True,
            text=True,
            timeout=timeout,
        )
        return result.returncode, result.stdout, result.stderr

    def check_linux_command(self):
        """The `trayzero` command (ADR 0028)."""
        # Answered without the app.
        for arguments in (["--help"], ["add", "--help"], ["--version"]):
            code, out, err = self.command(*arguments)
            assert code == 0 and out and not err, (arguments, code, out, err)
            # A command that lost its program prints the Dart runtime's help.
            assert "trayzero" in out.lower(), (arguments, out)
        for arguments in (["nxt"], ["--hlep"], ["add"]):
            code, out, err = self.command(*arguments)
            assert code == 2 and not out and "--help" in err, (arguments, err)
        assert not self.app_pids()

        self.d.set_enabled(False)
        code, out, err = self.command("next")
        assert code == 1 and not out, (code, out)
        assert "turned off in Trayzero" in err, err
        self.d.set_enabled(True)

        # The grant names the command itself, so every shell shares it.
        self.approve("trayzero-cli", "capture", self.d.bundle / "trayzero-cli")
        started = time.monotonic()
        code, out, err = self.command("add", "Réserver", "un", "train", "--json")
        print(f"    add, starting the app: {time.monotonic() - started:.1f} s")
        assert code == 0 and not err, (code, err)
        added = json.loads(out)
        assert added["title"] == "Réserver un train", added
        rows = self.query(
            "SELECT status, added_by FROM items WHERE id = ?", added["id"]
        )
        assert rows == [("inbox", "Trayzero CLI")], rows
        # Out of the Inbox by hand: the command only captures there.
        self.wait_until_closed(IDLE_QUIT + 10)
        self.query(
            "UPDATE items SET status = 'nextAction' WHERE id = ?", added["id"]
        )
        assert self.command("next") == (0, "Réserver un train\n", "")
        started = time.monotonic()
        code, out, err = self.command("next", "--json")
        print(f"    next, app running: {time.monotonic() - started:.1f} s")
        assert [i["id"] for i in json.loads(out)] == [added["id"]], out
        code, out, err = self.command("next", "@nowhere")
        assert code == 1 and "No context" in err and not out, (out, err)
        # From a shell and through a link, as installed.
        link = self.d.root / "trayzero"
        link.symlink_to(self.app)
        out = subprocess.run(
            ["sh", "-c", f"{link} next | head -n 1"],
            env=self.d.env,
            capture_output=True,
            text=True,
            timeout=30,
        )
        assert out.stdout == "Réserver un train\n" and not out.stderr, out
        assert not self.d.visible_window()
        self.wait_until_closed(IDLE_QUIT + 10)

    def check_linux_socket_is_private(self):
        client = Client(self.d)
        assert "result" in client.initialize()
        folder = self.d.socket.parent
        assert stat.S_ISSOCK(self.d.socket.stat().st_mode)
        assert stat.S_IMODE(folder.stat().st_mode) == 0o700
        if self.other_user:
            attempt = (
                "import socket; s = socket.socket(socket.AF_UNIX); "
                f"s.connect({str(self.d.socket)!r}); "
                "s.sendall(b'x'); print(s.recv(1))"
            )
            sudo = ["sudo", "-n", "-u", self.other_user, "python3", "-c", attempt]
            result = subprocess.run(sudo, capture_output=True, text=True, cwd="/")
            assert "PermissionError" in result.stderr, result
            # Even with the folders open, the app looks at who connects.
            opened = [self.d.root, folder.parent, folder]
            for path in opened:
                path.chmod(0o755)
            self.d.socket.chmod(0o777)
            result = subprocess.run(
                sudo, capture_output=True, text=True, cwd="/", timeout=10
            )
            for path in opened:
                path.chmod(0o700)
            refused = result.stdout.strip() == "b''" or any(
                e in result.stderr for e in ("ConnectionReset", "BrokenPipe")
            )
            assert refused, result
        else:
            print("    no --other-user: another user was not tried")
        client.leave()
        self.wait_until_closed(IDLE_QUIT + 10)
        assert not self.d.socket.exists()

    def check_linux_without_session_bus(self):
        """Without D-Bus, GApplication cannot find the running copy."""
        env = self.d.env | {"DBUS_SESSION_BUS_ADDRESS": "unix:path=/nonexistent"}
        app = self.start_background(env=env)
        client = Client(self.d, env=env)
        assert "result" in client.initialize()
        assert self.start_app(env=env).wait(timeout=10) == 0
        wait_for("the window", self.d.visible_window)
        assert len(self.app_pids()) == 1
        self.d.close_window()
        assert_exit_ok(app)

    def check_linux_bare_environment(self):
        """Some clients pass on HOME and PATH only."""
        tools = self.d.root / "bin"
        tools.mkdir()
        systemctl = tools / "systemctl"
        given = "\n".join(
            f"{k}={self.d.env[k]}"
            for k in ("DISPLAY", "XAUTHORITY", "DBUS_SESSION_BUS_ADDRESS")
            if k in self.d.env
        )
        bare = {
            "HOME": self.d.env["HOME"],
            "PATH": f"{tools}:/usr/bin:/bin",
        }
        systemctl.write_text("#!/bin/sh\nexit 1\n")
        systemctl.chmod(0o755)
        reply = Client(self.d, env=bare).initialize()
        assert "no desktop session" in reply["error"]["message"], reply
        systemctl.write_text(f"#!/bin/sh\ncat <<'END'\n{given}\nEND\n")
        client = Client(self.d, env=bare)
        assert "result" in client.initialize()
        assert client.call("list_contexts")
        client.leave()
        self.wait_until_closed(IDLE_QUIT + 10)

    def run(self, only):
        checks = [
            name
            for name in vars(Suite)
            if name.startswith("check_")
            and not (WINDOWS and name.startswith("check_linux"))
        ]
        for name in checks:
            # The first three prepare the data the others need.
            if only and only not in name and checks.index(name) > 2:
                continue
            print(f"--- {name[6:].replace('_', ' ')}", flush=True)
            started = time.monotonic()
            getattr(self, name)()
            print(f"    ok ({time.monotonic() - started:.0f} s)", flush=True)
        assert not self.d.pids(self.d.helper_name), "a helper is still running"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("bundle", type=pathlib.Path)
    parser.add_argument("--other-user", help="Linux: a user sudo can become")
    parser.add_argument("--only", help="run the checks whose name contains this")
    args = parser.parse_args()
    if sys.platform == "darwin":
        sys.exit("Linux and Windows only.")
    desktop = (WindowsDesktop if WINDOWS else LinuxDesktop)(args.bundle.resolve())
    suite = Suite(desktop, args.other_user)
    if suite.app_pids():
        sys.exit("Trayzero is already running.")
    try:
        suite.run(args.only)
        print("All checks passed.")
    except BaseException:
        for client in Client.started[-3:]:
            if client.log:
                print(f"helper of {client.name}:", "".join(client.log), sep="\n")
        log = desktop.data / "app.log"
        if log.exists():
            print(log.read_text(errors="replace")[-8000:])
        raise
    finally:
        for name in (desktop.app_name, desktop.helper_name):
            for pid in desktop.pids(name):
                os.kill(pid, 9)
        desktop.cleanup()


if __name__ == "__main__":
    main()
