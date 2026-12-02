#!/usr/bin/env python3
"""A protected release export runs, and a changed or foreign pack does not (docs/exporting/EXPORTING_DESKTOP.md, "Protecting the
game files").

usage: player_protect_test.py <path-to-factoria> <path-to-factoria_player>

Exports a small game with --release and export.protect {encrypt: true} (the pack is encrypted and signed, the player's slot
holds the keys), with the keys in a key store of this test (FACTORIA_HOME). Then runs the real exported player offscreen
(--dump-state, like player_release_test.py):
  - the protected game starts and runs its scene;
  - one flipped byte in a block of the pack or in its index makes the player exit non-zero with the player's words, and so
    does one flipped in a block that only a script loads some frames into the game (the game stops at that read);
  - the pack of another game (another key), an unprotected pack of the same game and a player with an empty slot all fail,
    the first and the last with the message about the files not belonging to this program;
  - delete game.pak and leave the game as a folder next to the player, as a folder argument, as the current folder or the
    pack itself as the argument (with --scene): the protected player refuses all four (it runs only the game.pak next to it,
    opened with its keys);
  - a player that only encrypts refuses an unencrypted pack of another game, and the pack of another game's key;
  - on macOS the ad-hoc signed app still verifies and launches after the keys were patched in.
The GPU is used (offscreen): label gpu.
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
CHANGED = "The game's files were changed or damaged"
FOREIGN = "cannot open its files"
MISSING = "game.pak is missing"
LATE = "LATE-LOAD-START"


def check(cond, what, detail=""):
    print(("  ok    " if cond else "  FAIL  ") + what, flush=True)
    if not cond:
        failures.append(what)
        if detail:
            print(detail[-3000:])
    return cond


def make_game(path, name, ident, marker, protect, late=False):
    p = subprocess.run([FACTORIA, "new", path, "--template", "2d-empty", "--name", name], capture_output=True, text=True)
    if not check(p.returncode == 0, "factoria new " + name, p.stdout + p.stderr):
        return False
    with open(os.path.join(path, "factoria.json"), encoding="utf-8") as f:
        manifest = json.load(f)
    manifest["id"] = ident
    manifest.setdefault("export", {})["protect"] = protect
    with open(os.path.join(path, "factoria.json"), "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2)
    scene_file = os.path.join(path, "scenes", "main.scene.json")
    with open(scene_file, encoding="utf-8") as f:
        scene = json.load(f)
    scene["entities"].append({"id": "m", "name": marker, "components": {"Transform": {"position": [0, 0, 0]}}})
    with open(scene_file, "w", encoding="utf-8") as f:
        json.dump(scene, f, indent=2)
    if late:
        # A script that, six frames in, loads a scene the start never read. The scene is large (a long name of random hex:
        # about 600 KB once compressed, several blocks) and its file sorts last by path, and a file no recorded session read
        # is placed by path (fa/core/pack.h, "PACK ORDER"), so the end of the data region is its blocks: the test below
        # flips bytes there and proves the guess (the game starts, and stops at the read).
        os.makedirs(os.path.join(path, "scripts"), exist_ok=True)
        with open(os.path.join(path, "scripts", "late.js"), "w", encoding="utf-8") as f:
            f.write("import { Behaviour, scene } from \"factoria\";\n"
                    "export default class Late extends Behaviour {\n"
                    "  onStart() { this.frames = 0; }\n"
                    "  onUpdate() {\n"
                    "    if (++this.frames === 6) { console.warn(\"%s\"); scene.load(\"zz_late.scene.json\"); }\n"
                    "  }\n"
                    "}\n" % LATE)
        scene["entities"][0]["components"]["Script"] = {"path": "scripts/late.js"}
        with open(scene_file, "w", encoding="utf-8") as f:
            json.dump(scene, f, indent=2)
        late = {"format": "factoria.scene/1", "entities": [
            {"id": "cam", "name": "Late Camera", "components": {"Camera": {"projection": "orthographic", "primary": True}}},
            {"id": "l", "name": "LateMarker", "components": {"Transform": {"position": [0, 0, 0]}}},
            {"id": "pad", "name": os.urandom(600000).hex(), "components": {"Transform": {"position": [1, 0, 0]}}}]}
        with open(os.path.join(path, "zz_late.scene.json"), "w", encoding="utf-8") as f:
            json.dump(late, f, indent=2)
    return True


def main():
    tmp = tempfile.mkdtemp(prefix="fa_player_protect_")
    try:
        home = os.path.join(tmp, "home")
        keys = os.path.join(tmp, "factoria-home")
        env = dict(os.environ, APPDATA=home, HOME=home, XDG_DATA_HOME=home, FACTORIA_HOME=keys)
        for var in ("FACTORIA_PACK_KEY", "FACTORIA_PACK_SIGNING_SEED"):
            env.pop(var, None)
        games = {
            "main": ("Protect Game", "com.example.protectgame", "ProtectedMain", {"encrypt": True}, True),
            "other": ("Other Game", "com.example.othergame", "OtherMain", {"encrypt": True}),
            "plain": ("Plain Game", "com.example.protectgame", "PlainMain", {"encrypt": False, "sign": False}),
            "enca": ("Enc A", "com.example.enca", "EncAMain", {"encrypt": True, "sign": False}),
        }
        for key, (name, ident, marker, protect, *late) in games.items():
            if not make_game(os.path.join(tmp, key), name, ident, marker, protect, bool(late)):
                return

        def export(key):
            out = os.path.join(tmp, "export-" + key)
            p = subprocess.run([FACTORIA, "export", os.path.join(tmp, key), "--out", out, "--player", PLAYER, "--release"],
                               capture_output=True, text=True, env=env)
            if not check(p.returncode == 0, "factoria export --release (%s)" % key, p.stdout + p.stderr):
                return None
            slug = games[key][0].lower().replace(" ", "-")
            root = os.path.join(out, slug + "-" + HOST)
            if HOST == "macos":
                app = os.path.join(root, games[key][0] + ".app")
                contents = os.path.join(app, "Contents")
                return os.path.join(contents, "MacOS", slug), os.path.join(contents, "Resources"), p.stdout + p.stderr, app
            return os.path.join(root, slug + (".exe" if HOST == "windows" else "")), root, p.stdout + p.stderr, root

        def play(exe, tag, frames=3, extra=(), cwd=None):
            state = os.path.join(tmp, "state-%s.json" % tag)
            try:
                r = subprocess.run([exe, *extra, "--frames", str(frames), "--dump-state", state], env=env,
                                   capture_output=True, text=True, timeout=180, cwd=cwd or tmp)
            except subprocess.TimeoutExpired:
                return "timeout", "", ""
            text = ""
            if os.path.isfile(state):
                with open(state, encoding="utf-8") as f:
                    text = f.read()
            return r.returncode, r.stdout + r.stderr, text

        main_export = export("main")
        other_export = export("other")
        plain_export = export("plain")
        enca_export = export("enca")
        if not (main_export and other_export and plain_export and enca_export):
            return
        exe, res, said, app = main_export
        pack = os.path.join(res, "game.pak")
        check("Protection: pack encrypted and signed" in said, "the export report says the pack is encrypted and signed", said)
        check("AFTER" in said, "it says when to code-sign", said)

        # Long enough for the script to load its late scene (frame 6): proves that scene reads fine while the pack is intact.
        code, out, state = play(exe, "ok", frames=30)
        if check(code == 0, "the protected game starts (exit %s)" % code, out):
            check(LATE in out and "LateMarker" in state, "it loads the scene a script asks for after the start", out + state[:300])
        if HOST == "macos":
            p = subprocess.run(["codesign", "--verify", "--deep", "--strict", app], capture_output=True, text=True)
            check(p.returncode == 0, "the ad-hoc signed app still verifies after the keys were patched in", p.stderr)

        with open(pack, "rb") as f:
            original = f.read()

        def run_with_pack(tag, data, expect_text):
            with open(pack, "wb") as f:
                f.write(data)
            code, out, state = play(exe, tag)
            check(code not in (0, "timeout") and expect_text in out, "%s: it exits non-zero and says: %s... (exit %s)" %
                  (tag, expect_text[:30], code), out)
            check("ProtectedMain" not in state and "OtherMain" not in state and "PlainMain" not in state,
                  "%s: no scene of the game ran" % tag, state[:300])

        # One flipped byte: in the first block of data (a file the game reads at start), and in the index at the end.
        for tag, at in (("flipped-block", 120), ("flipped-index", len(original) - 130)):
            data = bytearray(original)
            data[at] ^= 0x55
            run_with_pack(tag, bytes(data), CHANGED)
        # The pack of another game, signed by another key: the player's own public key does not know that signer.
        with open(other_export[1] + "/game.pak", "rb") as f:
            run_with_pack("other-games-pack", f.read(), CHANGED)
        with open(plain_export[1] + "/game.pak", "rb") as f:
            run_with_pack("unprotected-pack", f.read(), CHANGED)

        # A block that only a script reads, six frames in. The late scene's blocks are the last of the data (see make_game), so a
        # byte just before the index is in its last block and one 300 KB before it in a block in the middle of the file. Each
        # run first proves the guess: the start (3 frames, before the script reads the scene) is fine with the byte changed, so
        # it is a block the start does not read; then the read at frame 6 finds the change and the game stops with the
        # player's words instead of going on.
        footer = len(original) - 24  # the footer ends the file: u64 index offset, u64 index size, "FAPKEND!"
        index_offset = int.from_bytes(original[footer:footer + 8], "little")
        for tag, at in (("late-block-last", index_offset - 5), ("late-block-middle", index_offset - 300000)):
            data = bytearray(original)
            data[at] ^= 0x55
            with open(pack, "wb") as f:
                f.write(data)
            code, out, state = play(exe, tag + "-start", frames=3)
            check(code == 0 and "ProtectedMain" in state,
                  "%s: a block the start does not read, changed: the game still starts (exit %s)" % (tag, code), out)
            code, out, state = play(exe, tag, frames=30)
            check(code not in (0, "timeout") and LATE in out and CHANGED in out and "LateMarker" not in state,
                  "%s: a block read mid-game that was changed stops the game with the player's words (exit %s)" % (tag, code), out)
        with open(pack, "wb") as f:
            f.write(original)

        # No game.pak: a loose game next to the player, as a folder argument and as the current folder is not run.
        project = os.path.join(tmp, "main")
        hidden = pack + ".hidden"
        os.rename(pack, hidden)
        loose = os.path.join(res, "game")
        shutil.copytree(project, loose)
        code, out, state = play(exe, "loose-next-to-exe")
        check(code not in (0, "timeout") and MISSING in out and "ProtectedMain" not in state,
              "no game.pak, a game folder next to the player: it is not run (exit %s)" % code, out)
        shutil.rmtree(loose)
        code, out, state = play(exe, "folder-argument", extra=(project,))
        check(code not in (0, "timeout") and MISSING in out and "ProtectedMain" not in state,
              "no game.pak, a game folder as argument: it is not run (exit %s)" % code, out)
        code, out, state = play(exe, "current-folder", cwd=project)
        check(code not in (0, "timeout") and MISSING in out and "ProtectedMain" not in state,
              "no game.pak, the game in the current folder: it is not run (exit %s)" % code, out)
        # The pack itself, moved elsewhere and given as the argument (with --scene): the player does not run it either, even
        # though it is this game's own pack (it runs only the game.pak next to it).
        elsewhere = os.path.join(tmp, "elsewhere")
        os.makedirs(elsewhere)
        moved = os.path.join(elsewhere, "game.pak")
        shutil.copy(hidden, moved)
        code, out, state = play(exe, "pack-argument", extra=(moved, "--scene", "main.scene.json"))
        check(code not in (0, "timeout") and MISSING in out and "ProtectedMain" not in state,
              "no game.pak next to it, the pack as the argument with --scene: it is not run (exit %s)" % code, out)
        os.rename(hidden, pack)

        # A game that only encrypts (its player holds a pack key, no public key): another game's pack is encrypted with
        # another key, and an unencrypted pack is not encrypted at all (a plain pack ignores the key it is given): both say
        # so in the words for the files that do not belong to this program.
        enca_exe, enca_res = enca_export[0], enca_export[1]
        code, out, state = play(enca_exe, "enc-ok")
        check(code == 0 and "EncAMain" in state, "an encrypt-only game starts (exit %s)" % code, out)
        enca_pack = os.path.join(enca_res, "game.pak")
        with open(enca_pack, "rb") as f:
            enca_original = f.read()
        for tag, other in (("enc-foreign-key", other_export), ("enc-plain-pack", plain_export)):
            with open(other[1] + "/game.pak", "rb") as f:
                foreign = f.read()
            with open(enca_pack, "wb") as f:
                f.write(foreign)
            code, out, state = play(enca_exe, tag)
            check(code not in (0, "timeout") and FOREIGN in out and "OtherMain" not in state and "PlainMain" not in state,
                  "%s: the message about the files (exit %s)" % (tag, code), out)
        with open(enca_pack, "wb") as f:
            f.write(enca_original)

        # A player with an empty slot (the one that was not exported) next to the protected pack.
        with open(pack, "wb") as f:
            f.write(original)
        raw = os.path.join(os.path.dirname(exe), "raw_player" + (".exe" if HOST == "windows" else ""))
        shutil.copy(PLAYER, raw)
        code, out, state = play(raw, "empty-slot")
        check(code not in (0, "timeout") and FOREIGN in out, "a player with an empty slot cannot open the protected pack (exit %s)" % code, out)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


main()
if failures:
    print("%d check(s) failed: %s" % (len(failures), "; ".join(failures)))
    sys.exit(1)
print("player_protect_test: all checks passed")
