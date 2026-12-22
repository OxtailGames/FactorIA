#!/usr/bin/env python3
"""factoria_player_dev in a window (docs/LIVE_EDITS.md): it links to `factoria session` on 127.0.0.1, takes a changed
script while it draws, and ends when the new code calls game.quit().

usage: player_dev_window_test.py <path-to-factoria> <path-to-factoria_player_dev>

It opens a window, so the test carries the gpu and window labels. It exits 77 (skipped) when there is no display: on Linux
without DISPLAY or WAYLAND_DISPLAY, and on a Mac whose displays all sleep (the player's display watchdog). Every wait is
for a state, with a limit far above what it needs; player_live_test.py covers the link itself without a window.
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile
import threading
import time

FACTORIA, DEV = (os.path.abspath(a) for a in sys.argv[1:3])
LIMIT = 120.0
processes = []  # what this test started, and only that, is ended at the end


class Lines:
    """The lines a process writes, read on a thread so that waiting for one has a limit."""

    def __init__(self, stream):
        self.lines = []
        self.changed = threading.Condition()
        self.closed = False
        threading.Thread(target=self._read, args=(stream,), daemon=True).start()

    def _read(self, stream):
        for raw in stream:
            with self.changed:
                self.lines.append(raw.decode("utf-8", "replace").rstrip("\r\n"))
                self.changed.notify_all()
        with self.changed:
            self.closed = True
            self.changed.notify_all()

    def wait(self, part):
        """The first line that holds `part`, or None when the stream ends or the limit passes."""
        end = time.monotonic() + LIMIT
        seen = 0
        with self.changed:
            while True:
                for line in self.lines[seen:]:
                    if part in line:
                        return line
                seen = len(self.lines)
                if self.closed or time.monotonic() >= end:
                    return None
                self.changed.wait(1.0)

    def text(self):
        with self.changed:
            return "\n".join(self.lines[-60:])


class Failed(Exception):
    pass


def check(cond, what, detail=""):
    print(("  ok    " if cond else "  FAIL  ") + what, flush=True)
    if not cond:
        if detail:
            print(detail[-4000:])
        raise Failed(what)


def script(tag, quits):
    return ('import { Behaviour, game } from "factoria";\n'
            "export default class Probe extends Behaviour {\n"
            "  onUpdate() {\n"
            "    this.n = (this.n || 0) + 1;\n"
            '    if (this.n %% 15 === 0) console.log("PROBE %s");\n'
            "%s"
            "  }\n"
            "}\n") % (tag, "    if (this.n % 30 === 0) game.quit();\n" if quits else "")


def write(path, text):
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)


def skip_if_asleep(player, out):
    """The player ends with 77 when every display of this Mac sleeps: no frame can come."""
    try:
        code = player.wait(timeout=5)
    except subprocess.TimeoutExpired:
        return
    if code == 77:
        print("skipped: " + out.text()[-300:], flush=True)
        sys.exit(77)


def run_test(tmp):
    home = os.path.join(tmp, "home")  # logs, saves and settings stay here
    env = dict(os.environ, APPDATA=home, HOME=home, XDG_DATA_HOME=home)
    if "XAUTHORITY" not in env and os.environ.get("HOME"):  # the X server's cookie stays where it is
        env["XAUTHORITY"] = os.path.join(os.environ["HOME"], ".Xauthority")
    game = os.path.join(tmp, "game")
    p = subprocess.run([FACTORIA, "new", game, "--template", "2d-empty", "--name", "Window Game"], env=env,
                       capture_output=True, timeout=LIMIT)
    check(p.returncode == 0, "factoria new", (p.stdout + p.stderr).decode("utf-8", "replace"))
    os.makedirs(os.path.join(game, "scripts"), exist_ok=True)
    write(os.path.join(game, "scripts", "probe.js"), script("v1", False))
    scene_file = os.path.join(game, "scenes", "main.scene.json")
    with open(scene_file, encoding="utf-8") as f:
        scene = json.load(f)
    scene["entities"].append({"id": "probe", "components": {"Script": {"path": "scripts/probe.js"}}})
    write(scene_file, json.dumps(scene, indent=2))
    device = os.path.join(tmp, "device")  # the player's own copy: only the link changes what it runs
    shutil.copytree(game, device)

    session = subprocess.Popen([FACTORIA, "session", "--project", game], env=env, stdin=subprocess.PIPE,
                               stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    processes.append(session)
    replies, host_log = Lines(session.stdout), Lines(session.stderr)
    check(replies.wait('"ready"') is not None, "factoria session is ready", host_log.text())
    session.stdin.write((json.dumps({"command": "project.live", "args": {}}) + "\n").encode("utf-8"))
    session.stdin.flush()
    reply = replies.wait('"pairingFile"')
    check(reply is not None, "project.live starts", replies.text())
    pairing = json.loads(reply)["result"]["pairingFile"]

    player = subprocess.Popen([DEV, device, "--live", pairing], env=env, stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT)
    processes.append(player)
    out = Lines(player.stdout)
    if out.wait("PROBE v1") is None:
        skip_if_asleep(player, out)
        check(False, "the development player draws and runs the game", out.text())
    check(True, "the development player draws and runs the game")
    check(out.wait("Linked to the computer") is not None, "it links to the computer", out.text())

    write(os.path.join(game, "scripts", "probe.js"), script("v2", True))
    check(out.wait("PROBE v2") is not None, "the changed script reaches the window", out.text())
    try:
        code = player.wait(timeout=LIMIT)
    except subprocess.TimeoutExpired:
        code = "timeout"
    check(code == 0, "game.quit() from the new code ends the player with 0 (exit %s)" % code, out.text())


def main():
    if sys.platform.startswith("linux") and not (os.environ.get("DISPLAY") or os.environ.get("WAYLAND_DISPLAY")):
        print("skipped: no display (DISPLAY and WAYLAND_DISPLAY are not set)")
        return 77
    tmp = tempfile.mkdtemp(prefix="fa_player_dev_window_")
    try:
        run_test(tmp)
        return 0
    except Failed:
        return 1
    finally:
        for p in processes:  # only the processes this test started
            if p.poll() is None:
                p.kill()
                p.wait()
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == "__main__":
    sys.exit(main())
