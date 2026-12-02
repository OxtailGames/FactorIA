#!/usr/bin/env python3
"""A protected release export runs, and a changed or foreign pack does not (docs/exporting/EXPORTING_DESKTOP.md, "Protecting the
game files").

usage: player_protect_test.py <path-to-factoria> <path-to-factoria_player>

Exports a small game with --release and export.protect {encrypt: true} (the pack is encrypted and signed, the player's slot
holds the keys), with the keys in a key store of this test (FACTORIA_HOME). Then runs the real exported player offscreen
(--dump-state, like player_release_test.py):
  - the protected game starts and runs its scene;
  - one flipped byte in a block of the pack or in its index makes the player exit non-zero with the player's words;
  - the pack of another game (another key), an unprotected pack of the same game and a player with an empty slot all fail,
    the first and the last with the message about the files not belonging to this program;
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


def check(cond, what, detail=""):
    print(("  ok    " if cond else "  FAIL  ") + what, flush=True)
    if not cond:
        failures.append(what)
        if detail:
            print(detail[-3000:])
    return cond


def make_game(path, name, ident, marker, protect):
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
            "main": ("Protect Game", "com.example.protectgame", "ProtectedMain", {"encrypt": True}),
            "other": ("Other Game", "com.example.othergame", "OtherMain", {"encrypt": True}),
            "plain": ("Plain Game", "com.example.protectgame", "PlainMain", {"encrypt": False, "sign": False}),
            "enca": ("Enc A", "com.example.enca", "EncAMain", {"encrypt": True, "sign": False}),
            "encb": ("Enc B", "com.example.encb", "EncBMain", {"encrypt": True, "sign": False}),
        }
        for key, (name, ident, marker, protect) in games.items():
            if not make_game(os.path.join(tmp, key), name, ident, marker, protect):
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

        def play(exe, tag):
            state = os.path.join(tmp, "state-%s.json" % tag)
            try:
                r = subprocess.run([exe, "--frames", "3", "--dump-state", state], env=env, capture_output=True, text=True,
                                   timeout=180, cwd=tmp)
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
        enca_export, encb_export = export("enca"), export("encb")
        if not (main_export and other_export and plain_export and enca_export and encb_export):
            return
        exe, res, said, app = main_export
        pack = os.path.join(res, "game.pak")
        check("Protection: pack encrypted and signed" in said, "the export report says the pack is encrypted and signed", said)
        check("AFTER" in said, "it says when to code-sign", said)

        code, out, state = play(exe, "ok")
        if check(code == 0, "the protected game starts (exit %s)" % code, out):
            check("ProtectedMain" in state, "it runs its own scene", state[:300])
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

        # A game that only encrypts (its player holds a pack key, no public key): another game's pack is encrypted with
        # another key, which says so in the words for the files that do not belong to this program.
        enca_exe, enca_res = enca_export[0], enca_export[1]
        code, out, state = play(enca_exe, "enc-ok")
        check(code == 0 and "EncAMain" in state, "an encrypt-only game starts (exit %s)" % code, out)
        enca_pack = os.path.join(enca_res, "game.pak")
        with open(enca_pack, "rb") as f:
            enca_original = f.read()
        with open(encb_export[1] + "/game.pak", "rb") as f:
            foreign = f.read()
        with open(enca_pack, "wb") as f:
            f.write(foreign)
        code, out, state = play(enca_exe, "enc-foreign")
        check(code not in (0, "timeout") and FOREIGN in out and "EncBMain" not in state,
              "another game's encrypted pack gives the message about the files (exit %s)" % code, out)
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
