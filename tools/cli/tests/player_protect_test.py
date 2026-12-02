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
  - on macOS the ad-hoc signed app still verifies and launches after the keys were patched in;
  - game.integrity() (docs/platform/PLATFORM_API.md): a script prints it. The protected game reports its pack signed and verified (with the
    key id of the export report) and its executable ok (macOS: checked by the system after the ad-hoc signature; Linux and
    Windows: by the hash the signed pack records); an unsigned pack reports no hash to trust; one changed byte of the executable
    makes ok false (the hash, or the system's signature check on macOS).
The GPU is used (offscreen): label gpu.
"""
import json
import os
import shutil
import struct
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
    # game.integrity(): the script prints what the game can tell about its own files (the test reads the line back).
    os.makedirs(os.path.join(path, "scripts"), exist_ok=True)
    with open(os.path.join(path, "scripts", "integrity_probe.js"), "w", encoding="utf-8") as f:
        f.write('import { Behaviour, game } from "factoria";\n'
                "export default class IntegrityProbe extends Behaviour {\n"
                '  onStart() { console.log("INTEGRITY " + JSON.stringify(game.integrity())); }\n'
                "}\n")
    scene["entities"].append({"id": "probe", "name": "IntegrityProbe", "components": {"Script": {"path": "scripts/integrity_probe.js"}}})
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

        # game.integrity() of the protected game, of the unprotected one and of the executable with one byte added.
        def integrity_of(output):
            lines = [l[l.index("INTEGRITY {") + 10:] for l in output.splitlines() if "INTEGRITY {" in l]
            return json.loads(lines[-1]) if lines else None

        expected_by = "system" if HOST == "macos" else "hash"
        report = integrity_of(out)
        if check(report is not None, "the script printed game.integrity()", out):
            pack_info, exe_info = report["pack"], report["executable"]
            check(pack_info["present"] and pack_info["release"] and pack_info["encrypted"] and pack_info["signed"] and
                  pack_info["signatureVerified"], "integrity: the pack is present, release, encrypted, signed and verified", str(pack_info))
            key_id = [l.split("key id", 1)[1].split()[0] for l in said.splitlines() if "key id" in l]
            check(len(pack_info.get("keyId", "")) == 16 and (not key_id or pack_info["keyId"] in key_id[0]),
                  "integrity: keyId is the signer's 16 hex characters (%s; export said %s)" % (pack_info.get("keyId"), key_id), said)
            check(exe_info["checkedBy"] == expected_by and exe_info["ok"] is True,
                  "integrity: the executable is ok, checked by %s (%s)" % (expected_by, exe_info), str(exe_info))
            check(report["checkedAt"]["frame"] >= 0 and "installer" not in report, "integrity: checkedAt is the engine's, no installer on a desktop")
        plain_report = integrity_of(play(plain_export[0], "plain-integrity")[1])
        if check(plain_report is not None, "the unprotected game prints game.integrity()"):
            check(plain_report["pack"]["present"] and not plain_report["pack"]["signed"] and "keyId" not in plain_report["pack"],
                  "integrity: an unsigned pack is present but not signed", str(plain_report["pack"]))
            if HOST == "macos":
                check(plain_report["executable"]["checkedBy"] == "system" and plain_report["executable"]["ok"],
                      "integrity: the ad-hoc signature is still checked by the system", str(plain_report["executable"]))
            else:
                check(plain_report["executable"]["checkedBy"] == "none" and plain_report["executable"]["ok"] is False,
                      "integrity: no signed pack, no hash to trust: checkedBy none, ok false", str(plain_report["executable"]))
        # One byte added to the executable (the player still runs), then put back.
        # (macOS: the system's check covers the signed code and not bytes after it, so there one byte inside the code is flipped.)
        with open(exe, "rb") as f:
            exe_original = f.read()
        if HOST == "macos":
            changed = bytearray(exe_original)
            changed[len(changed) // 3] ^= 0x55
            changed = bytes(changed)
        else:
            changed = exe_original + b"\x00"
        with open(exe, "wb") as f:
            f.write(changed)
        try:
            code, tout, _ = play(exe, "tampered-exe")
            tampered = integrity_of(tout)
            if code == 0 and tampered is not None:
                check(tampered["executable"]["ok"] is False and tampered["executable"]["checkedBy"] == expected_by,
                      "integrity: a changed executable reports ok false (%s)" % tampered["executable"], tout)
                check(tampered["pack"]["signatureVerified"], "integrity: its pack is still the signed one")
            else:
                # macOS may refuse to start a program whose signed file changed: that is the system's own check.
                check(HOST == "macos" and code != "timeout", "a changed executable reports ok false or, on macOS, does not start (exit %s)" % code, tout)
        finally:
            with open(exe, "wb") as f:
                f.write(exe_original)
            os.chmod(exe, 0o755)
        code, out2, state2 = play(exe, "restored-exe")
        check(code == 0 and (integrity_of(out2) or {}).get("executable", {}).get("ok") is True,
              "integrity: the executable is ok again once the byte is gone (exit %s)" % code, out2)

        with open(pack, "rb") as f:
            original = f.read()

        def run_with_pack(tag, data, expect_text, scene_may_run=False):
            with open(pack, "wb") as f:
                f.write(data)
            code, out, state = play(exe, tag)
            check(code not in (0, "timeout") and expect_text in out, "%s: it exits non-zero and says: %s... (exit %s)" %
                  (tag, expect_text[:30], code), out)
            # A block that the game reads after its scene started (a script) is found there: the player exits then.
            if not scene_may_run:
                check("ProtectedMain" not in state and "OtherMain" not in state and "PlainMain" not in state,
                      "%s: no scene of the game ran" % tag, state[:300])

        # One flipped byte: in the last block of data (the files are stored in path order; the first one is .player-hash,
        # which only game.integrity() reads, so the game would start with a flipped byte there), and in the index at the end.
        index_at = struct.unpack("<Q", original[-24:-16])[0]
        for tag, at in (("flipped-block", index_at - 20), ("flipped-index", len(original) - 130)):
            data = bytearray(original)
            data[at] ^= 0x55
            run_with_pack(tag, bytes(data), CHANGED, scene_may_run=(tag == "flipped-block"))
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
