#!/usr/bin/env python3
"""The live link end to end (docs/LIVE_EDITS.md): `factoria session` serves project.live on 127.0.0.1 and
factoria_player_dev runs a copy of the game without a window, so edits of the computer's files reach a game that runs.

usage: player_live_test.py <path-to-factoria> <path-to-factoria_player> <path-to-factoria_player_dev>

Also what the players that ship must not have: factoria_player has no --live and its bytes, like those of a --release
export, hold nothing of the protocol; and a release pack is never linked, not even by the development player.
No window and no GPU. Every wait is for a state, with a limit far above what it needs.
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile
import threading
import time

FACTORIA, PLAYER, DEV = (os.path.abspath(a) for a in sys.argv[1:4])
MARKER = b"fa-live/1"  # the name of the protocol: in every program that speaks it
LIMIT = 120.0
failures = []
processes = []  # what this test started, and only that, is ended at the end


def check(cond, what, detail=""):
    print(("  ok    " if cond else "  FAIL  ") + what, flush=True)
    if not cond:
        failures.append(what)
        if detail:
            print(detail[-4000:])
    return cond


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

    def count(self):
        with self.changed:
            return len(self.lines)

    def wait(self, part, after=0):
        """The first line from index `after` on that holds `part`: (index, line), or None."""
        end = time.monotonic() + LIMIT
        with self.changed:
            while True:
                for i in range(after, len(self.lines)):
                    if part in self.lines[i]:
                        return i, self.lines[i]
                after = len(self.lines)
                if self.closed or time.monotonic() >= end:
                    return None
                self.changed.wait(1.0)

    def last(self, part):
        with self.changed:
            return next((l for l in reversed(self.lines) if part in l), "")

    def text(self):
        with self.changed:
            return "\n".join(self.lines[-60:])


def number_after(line, part):
    return float(line[line.index(part) + len(part):].split()[0])


def walk(tag, step):
    return ('import { Behaviour } from "factoria";\n'
            "export default class Walk extends Behaviour {\n"
            "  onFixedUpdate() {\n"
            "    this.entity.position = [this.entity.position.x + %d, 0, 0];\n"
            "    this.n = (this.n || 0) + 1;\n"
            '    if (this.n %% 15 === 0) console.log("WALK %s " + this.entity.position.x);\n'
            "  }\n"
            "}\n") % (step, tag)


FLAG = ('import { Behaviour } from "factoria";\n'
        "export default class Flag extends Behaviour {\n"
        "  onFixedUpdate() {\n"
        "    this.n = (this.n || 0) + 1;\n"
        '    if (this.n % 15 === 0) console.log("FLAG " + this.n);\n'
        "  }\n"
        "}\n")


def write(path, text):
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)


def marker_files(root):
    found = []
    for folder, _, names in os.walk(root):
        for name in names:
            with open(os.path.join(folder, name), "rb") as f:
                if MARKER in f.read():
                    found.append(os.path.join(folder, name))
    return found


def run(args, env):
    try:
        p = subprocess.run(args, env=env, capture_output=True, timeout=LIMIT)
        return p.returncode, (p.stdout + p.stderr).decode("utf-8", "replace")
    except subprocess.TimeoutExpired:
        return "timeout", ""


def shipped_players(tmp, game, env):
    with open(PLAYER, "rb") as f:
        check(MARKER not in f.read(), "factoria_player holds nothing of the live link")
    with open(DEV, "rb") as f:
        check(MARKER in f.read(), "factoria_player_dev holds it (so the check above can fail)")
    code, out = run([PLAYER, game, "--live", "x.json"], env)
    check(code == 2 and "unknown option '--live'" in out, "factoria_player does not know --live (exit %s)" % code, out)

    for player, out_name in ((PLAYER, "release"), (DEV, "release-dev")):
        out_dir = os.path.join(tmp, out_name)
        code, out = run([FACTORIA, "export", game, "--out", out_dir, "--player", player, "--release"], env)
        if not check(code == 0, "factoria export --release with %s" % os.path.basename(player), out):
            return
    found = marker_files(os.path.join(tmp, "release"))
    check(not found, "a --release export holds nothing of the live link", "\n".join(found))

    # A development player next to a release pack runs it and links to nothing. (The export signs it and writes the
    # game's keys into it: the one file of the export that is a program's size.)
    exported = [os.path.join(d, n) for d, _, names in os.walk(os.path.join(tmp, "release-dev"))
                for n in names if os.path.getsize(os.path.join(d, n)) > 4 * 1024 * 1024]
    if check(len(exported) == 1, "the exported player is found", "\n".join(exported)):
        code, out = run([exported[0], "--headless", "--frames", "5"], env)
        check(code == 0 and "no live link: this is a release build" in out,
              "a release pack is never linked (exit %s)" % code, out)


def live(tmp, game, device, env):
    session = subprocess.Popen([FACTORIA, "session", "--project", game], env=env, stdin=subprocess.PIPE,
                               stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    processes.append(session)
    replies, host_log = Lines(session.stdout), Lines(session.stderr)
    ready = replies.wait('"ready"')
    if not check(ready is not None, "factoria session is ready", host_log.text()):
        return
    seen = [ready[0] + 1]

    def call(command, args=None):
        session.stdin.write((json.dumps({"command": command, "args": args or {}}) + "\n").encode("utf-8"))
        session.stdin.flush()
        reply = replies.wait("{", after=seen[0])
        if reply is None:
            return {"ok": False}
        seen[0] = reply[0] + 1
        return json.loads(reply[1])

    def wait_device(condition):
        """devices.list until the one device satisfies `condition`; the device's entry, or {}."""
        end = time.monotonic() + LIMIT
        while time.monotonic() < end:
            devices = call("devices.list").get("result", {}).get("devices", [])
            if devices and condition(devices[0]):
                return devices[0]
            time.sleep(0.05)  # the poll's pace; what ends the wait is the condition
        return {}

    started = call("project.live")
    if not check(started.get("ok") and started["result"].get("running"), "project.live starts", json.dumps(started)):
        return
    pairing = started["result"]["pairingFile"]
    player = subprocess.Popen([DEV, device, "--headless", "--live", pairing], env=env, stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT)
    processes.append(player)
    out = Lines(player.stdout)
    if not check(out.wait("Linked to the computer") is not None, "the development player links", out.text()):
        return
    if not check(wait_device(lambda d: d.get("state") == "upToDate"), "devices.list shows it up to date"):
        return
    first = out.wait("WALK v1 ")
    if not check(first is not None, "the game runs", out.text()):
        return

    # A script: the new code runs from where the game was (v1 is fast, v2 slow: a restart would show a small number).
    write(os.path.join(game, "scripts", "walk.js"), walk("v2", 1))
    changed = out.wait("WALK v2 ", after=first[0])
    if not check(changed is not None, "the changed script reaches the running game", out.text()):
        return
    before = number_after(out.last("WALK v1 "), "WALK v1 ")
    after = number_after(changed[1], "WALK v2 ")
    check(after >= before, "the position survives a script change (%s, then %s)" % (before, after), out.text())

    # A scene: the new entity arrives and the walker is not put back at its start.
    walked = number_after(out.last("WALK v2 "), "WALK v2 ")
    with open(os.path.join(game, "scenes", "main.scene.json"), encoding="utf-8") as f:
        scene = json.load(f)
    scene["entities"].append({"id": "flag", "components": {"Script": {"path": "scripts/flag.js"}}})
    mark = out.count()
    write(os.path.join(game, "scenes", "main.scene.json"), json.dumps(scene, indent=2))
    flag = out.wait("FLAG ", after=mark)
    if not check(flag is not None, "an entity added to the scene appears in the game", out.text()):
        return
    later = out.wait("WALK v2 ", after=flag[0])
    check(later is not None and number_after(later[1], "WALK v2 ") >= walked,
          "the position survives a scene change (%s)" % walked, out.text())
    entry = wait_device(lambda d: d.get("state") == "upToDate" and (d.get("lastResult") or {}).get("scene"))
    check((entry.get("lastResult") or {}).get("scene") == "patched", "the computer says it was patched",
          json.dumps(entry))

    # A script error comes back with its place, and the game goes on.
    mark = out.count()
    write(os.path.join(game, "scripts", "walk.js"),
          'import { Behaviour } from "factoria";\n'
          "export default class Walk extends Behaviour {\n"
          "  onFixedUpdate() { this.nothing.here = 1; }\n"
          "}\n")
    entry = wait_device(lambda d: d.get("scriptErrors"))
    error = (entry.get("scriptErrors") or [{}])[0]
    check(error.get("file") == "scripts/walk.js" and error.get("line") == 3,
          "the script error arrives with file and line", json.dumps(entry) + out.text())
    check(host_log.wait("scripts/walk.js:3") is not None, "and it is in the computer's log", host_log.text())
    check(out.wait("FLAG ", after=out.count()) is not None and player.poll() is None, "the game keeps running",
          out.text())

    with open(pairing, encoding="utf-8") as f:
        token = json.load(f)["token"]
    check(token not in out.text() and token not in host_log.text() and token not in json.dumps(started),
          "the token is in no log and in no result")
    session.stdin.write(b'{"command": "session.quit"}\n')
    session.stdin.flush()
    check(session.wait(timeout=LIMIT) == 0, "the session ends")


def main():
    tmp = tempfile.mkdtemp(prefix="fa_player_live_")
    try:
        home = os.path.join(tmp, "home")  # logs, saves and settings stay here
        env = dict(os.environ, APPDATA=home, HOME=home, XDG_DATA_HOME=home)
        game = os.path.join(tmp, "game")
        code, out = run([FACTORIA, "new", game, "--template", "2d-empty", "--name", "Live Game"], env)
        if not check(code == 0, "factoria new", out):
            return
        os.makedirs(os.path.join(game, "scripts"), exist_ok=True)
        write(os.path.join(game, "scripts", "walk.js"), walk("v1", 1000))
        write(os.path.join(game, "scripts", "flag.js"), FLAG)
        scene_file = os.path.join(game, "scenes", "main.scene.json")
        with open(scene_file, encoding="utf-8") as f:
            scene = json.load(f)
        scene["entities"].append({"id": "walker", "components": {"Script": {"path": "scripts/walk.js"}}})
        write(scene_file, json.dumps(scene, indent=2))
        shipped_players(tmp, game, env)
        device = os.path.join(tmp, "device")  # the device's own copy: only the link changes what it runs
        shutil.copytree(game, device)
        live(tmp, game, device, env)
    finally:
        for p in processes:
            if p.poll() is None:
                p.kill()
                p.wait()
        shutil.rmtree(tmp, ignore_errors=True)


main()
if failures:
    print("%d check(s) failed: %s" % (len(failures), "; ".join(failures)))
    sys.exit(1)
print("player_live_test: all checks passed")
