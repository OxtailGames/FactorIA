#!/usr/bin/env python3
"""A release player runs only its pack (docs/exporting/EXPORTING_DESKTOP.md, "A release build runs only its pack").

usage: player_release_test.py <path-to-factoria> <path-to-factoria_player>

Exports a small game twice, with --release (game.pak marked `release`) and without (a game/ folder). Next to each exe it
puts a decoy game/ folder, and it runs the exported player with a decoy project as argument and as the current folder and
with `--scene scenes/other.scene.json`. --dump-state (offscreen, like player_replay_test.py) tells which entities ran:
the release build runs its own start scene and says what it ignored on stderr; the development build still honours the
argument and --scene. The GPU is used (offscreen): label gpu.
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile

FACTORIA = os.path.abspath(sys.argv[1])
PLAYER = os.path.abspath(sys.argv[2])
HOST = {"darwin": "macos", "win32": "windows"}.get(sys.platform, "linux")
failures = []
IGNORED = "ignored: this is a release build, it runs only its game.pak"


def check(cond, what, detail=""):
    print(("  ok    " if cond else "  FAIL  ") + what, flush=True)
    if not cond:
        failures.append(what)
        if detail:
            print(detail[-3000:])
    return cond


def make_game(path, name, marker, other=None):
    """A 2d-empty project whose start scene holds one entity named `marker` (and a second scene with `other`)."""
    p = subprocess.run([FACTORIA, "new", path, "--template", "2d-empty", "--name", name], capture_output=True, text=True)
    if not check(p.returncode == 0, "factoria new " + name, p.stdout + p.stderr):
        return False
    scene_file = os.path.join(path, "scenes", "main.scene.json")
    with open(scene_file, encoding="utf-8") as f:
        scene = json.load(f)
    entity = {"id": "m", "name": marker, "components": {"Transform": {"position": [0, 0, 0]}}}
    scene["entities"].append(entity)
    with open(scene_file, "w", encoding="utf-8") as f:
        json.dump(scene, f, indent=2)
    if other:
        scene["entities"][-1] = dict(entity, name=other)
        with open(os.path.join(path, "scenes", "other.scene.json"), "w", encoding="utf-8") as f:
            json.dump(scene, f, indent=2)
    return True


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


def main():
    tmp = tempfile.mkdtemp(prefix="fa_player_release_")
    try:
        game = os.path.join(tmp, "game")
        decoy = os.path.join(tmp, "decoy")
        cwd_decoy = os.path.join(tmp, "cwd")
        if not (make_game(game, "Pack Game", "PackedMain", other="PackedOther") and make_game(decoy, "Decoy", "DecoyArg")
                and make_game(cwd_decoy, "Decoy Cwd", "DecoyCwd")):
            return
        home = os.path.join(tmp, "home")
        env = dict(os.environ, APPDATA=home, HOME=home, XDG_DATA_HOME=home)

        def export(release):
            out = os.path.join(tmp, "export-rel" if release else "export-dev")
            args = [FACTORIA, "export", game, "--out", out, "--player", PLAYER] + (["--release"] if release else [])
            # A release export signs its pack: the keys go to a key store of this test, not to the user's.
            p = subprocess.run(args, capture_output=True, text=True,
                               env=dict(os.environ, FACTORIA_HOME=os.path.join(tmp, "factoria-home")))
            if not check(p.returncode == 0, "factoria export%s" % (" --release" if release else ""), p.stdout + p.stderr):
                return None
            root = os.path.join(out, "pack-game-" + HOST)
            if HOST == "macos":
                app = os.path.join(root, "Pack Game.app", "Contents")
                return os.path.join(app, "MacOS", "pack-game"), os.path.join(app, "Resources")
            return os.path.join(root, "pack-game" + (".exe" if HOST == "windows" else "")), root

        def play(exe, tag, *args, cwd=tmp):
            state = os.path.join(tmp, "state-%s.json" % tag)
            try:
                r = subprocess.run([exe, "--frames", "3", "--dump-state", state, *args], env=env, capture_output=True,
                                   text=True, timeout=180, cwd=cwd)
            except subprocess.TimeoutExpired:
                return "timeout", "", ""
            return r.returncode, r.stdout + r.stderr, read(state) if os.path.isfile(state) else ""

        # ---- a release export ----
        rel = export(True)
        if rel:
            exe, res = rel
            shutil.copytree(decoy, os.path.join(res, "game"))  # a loose game/ folder next to the shipped one
            code, out, state = play(exe, "rel", cwd=cwd_decoy)
            if check(code == 0, "the release player starts with decoys around it (exit %s)" % code, out):
                check("PackedMain" in state and "DecoyArg" not in state and "DecoyCwd" not in state, "it runs the packed game, not the folder or the current folder", state[:300])
                check("loose game folder" in out and IGNORED in out, "it says it ignored the loose game folder", out)
            code, out, state = play(exe, "rel2", decoy, "--scene", "scenes/other.scene.json", cwd=cwd_decoy)
            if check(code == 0, "the release player given a project and --scene starts (exit %s)" % code, out):
                check("PackedMain" in state and "PackedOther" not in state and "DecoyArg" not in state,
                      "it runs the packed start scene, ignoring the argument and --scene", state[:300])
                check("--scene" in out and "the argument" in out and out.count(IGNORED) >= 2, "it names each ignored thing on stderr", out)
            code, out, state = play(exe, "rel3", "--scene=scenes/other.scene.json")
            check(code == 0 and "PackedOther" not in state and IGNORED in out, "--scene=<scene> is ignored too (exit %s)" % code, out)

        # ---- a development export ----
        dev = export(False)
        if dev:
            exe, res = dev
            code, out, state = play(exe, "dev")
            check(code == 0 and "PackedMain" in state and IGNORED not in out, "a development export runs its game/ folder (exit %s)" % code, out)
            code, out, state = play(exe, "dev2", decoy)
            check(code == 0 and "DecoyArg" in state and "PackedMain" not in state and IGNORED not in out,
                  "a development export still runs the project given as argument (exit %s)" % code, out)
            code, out, state = play(exe, "dev3", "--scene", "scenes/other.scene.json")
            check(code == 0 and "PackedOther" in state and IGNORED not in out, "a development export still honours --scene (exit %s)" % code, out)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


main()
if failures:
    print("%d check(s) failed: %s" % (len(failures), "; ".join(failures)))
    sys.exit(1)
print("player_release_test: all checks passed")
