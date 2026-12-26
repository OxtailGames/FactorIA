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


def macho_code_byte(data):
    """A byte a third of the way into the code this Mac runs: in a universal file, inside the slice of this Mac's
    architecture (a byte of the other slice is never run nor checked by the system)."""
    if len(data) >= 8 and data[:4] == b"\xca\xfe\xba\xbe":
        import platform
        want = 0x0100000C if platform.machine() == "arm64" else 0x01000007  # CPU_TYPE_ARM64, CPU_TYPE_X86_64
        count = int.from_bytes(data[4:8], "big")
        for i in range(count):
            entry = data[8 + 20 * i:8 + 20 * (i + 1)]
            if int.from_bytes(entry[0:4], "big") == want:
                offset, size = int.from_bytes(entry[8:12], "big"), int.from_bytes(entry[12:16], "big")
                return offset + size // 3
    return len(data) // 3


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
            if HOST == "macos":
                check("ad hoc" in exe_info["detail"], "integrity: the detail says the macOS signature is ad hoc", str(exe_info))
            check(report["checkedAt"]["frame"] >= 0 and "installer" not in report, "integrity: checkedAt is the engine's, no installer on a desktop")
        plain_report = integrity_of(play(plain_export[0], "plain-integrity")[1])
        if check(plain_report is not None, "the unprotected game prints game.integrity()"):
            check(plain_report["pack"]["present"] and not plain_report["pack"]["signed"] and "keyId" not in plain_report["pack"],
                  "integrity: an unsigned pack is present but not signed", str(plain_report["pack"]))
            if HOST == "macos":
                check(plain_report["executable"].get("signer") == "ad hoc",
                      "integrity: executable.signer names who signed it (%s)" % plain_report["executable"], str(plain_report["executable"]))
                check(plain_report["executable"]["checkedBy"] == "system" and plain_report["executable"]["ok"],
                      "integrity: the ad-hoc signature is still checked by the system", str(plain_report["executable"]))
            else:
                check(plain_report["executable"]["checkedBy"] == "none" and plain_report["executable"]["ok"] is False,
                      "integrity: no signed pack, no hash to trust: checkedBy none, ok false", str(plain_report["executable"]))
        def write_new_file(path, data):
            # macOS: a new file renamed over the old one, never a write into it: macOS remembers that the code pages of
            # a signed file it ran were invalid and kills every later run of that same file (SIGKILL), even once the
            # bytes are right again. Elsewhere a write into the file: Windows refuses to replace an executable that
            # has just run (the system or a virus scanner still holds it), while writing into it works.
            if HOST != "macos":
                with open(path, "wb") as f:
                    f.write(data)
                os.chmod(path, 0o755)
                return
            tmp = path + ".new"
            with open(tmp, "wb") as f:
                f.write(data)
            os.chmod(tmp, 0o755)
            os.replace(tmp, path)

        # One byte added to the executable (the player still runs), then put back.
        # (macOS: the system's check covers the signed code and not bytes after it, so there one byte inside the code is flipped.)
        # Linux: a Vulkan player that cannot start Vulkan (a CI VM) runs <name>-gl next to it, and that one hashes itself,
        # so every player file of the export is changed.
        exe_files = [exe] + ([exe + "-gl"] if HOST == "linux" and os.path.isfile(exe + "-gl") else [])
        exe_originals = {}
        for path in exe_files:
            with open(path, "rb") as f:
                exe_originals[path] = f.read()
        for path, original_bytes in exe_originals.items():
            if HOST == "macos":
                changed = bytearray(original_bytes)
                changed[macho_code_byte(original_bytes)] ^= 0x55
                changed = bytes(changed)
            else:
                changed = original_bytes + b"\x00"
            write_new_file(path, changed)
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
            for path, original_bytes in exe_originals.items():
                write_new_file(path, original_bytes)
        code, out2, state2 = play(exe, "restored-exe")
        check(code == 0 and (integrity_of(out2) or {}).get("executable", {}).get("ok") is True,
              "integrity: the executable is ok again once the byte is gone (exit %s)" % code, out2)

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

        def flipped(at):
            data = bytearray(original)
            data[at] ^= 0x55
            return bytes(data)

        # The files are stored in path order: ".factoria-data-hash" (a few bytes, only a network session reads it), then
        # ".player-hash" (only game.integrity() reads it), then the game's own files. A byte flipped in .player-hash does not stop the game (a script that asks game.integrity() is told
        # the executable cannot be checked, or, where the system checks it, nothing changes); a byte flipped in the first block
        # that the start does read does. The offset of that block is found by halving: it is the first offset at which the
        # start (3 frames) stops.
        for at in (90, 120, 150, 60):  # .player-hash is at one of them, however long the file before it is
            with open(pack, "wb") as f:
                f.write(flipped(at))
            code, out, state = play(exe, "flipped-player-hash")
            damaged = integrity_of(out)
            if HOST == "macos" or code != 0 or damaged is None or not damaged["executable"]["ok"]:
                break
        if check(code == 0 and damaged is not None, "flipped-player-hash: the game starts and reports game.integrity() (exit %s)" % code, out):
            check(damaged["pack"]["signatureVerified"], "flipped-player-hash: its pack's signature still verified")
            if HOST == "macos":
                check(damaged["executable"]["checkedBy"] == "system" and damaged["executable"]["ok"],
                      "flipped-player-hash: the system's verdict does not need the hash (%s)" % damaged["executable"], out)
            else:
                check(damaged["executable"]["checkedBy"] == "none" and damaged["executable"]["ok"] is False and
                      "no hash of the executable can be trusted" in damaged["executable"]["detail"],
                      "flipped-player-hash: no hash can be trusted, so nothing is ok (%s)" % damaged["executable"], out)
        low, high = 60, 2000
        with open(pack, "wb") as f:
            f.write(flipped(high))
        code, out, state = play(exe, "flipped-search")
        if check(code not in (0, "timeout"), "flipped-block: a byte 2000 into the data is in a block the start reads (exit %s)" % code, out):
            while high - low > 1:
                mid = (low + high) // 2
                with open(pack, "wb") as f:
                    f.write(flipped(mid))
                code, out, state = play(exe, "flipped-search")
                if code == 0:
                    low = mid
                else:
                    high = mid
            run_with_pack("flipped-block (offset %d)" % high, flipped(high), CHANGED)
        run_with_pack("flipped-index", flipped(len(original) - 130), CHANGED)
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
