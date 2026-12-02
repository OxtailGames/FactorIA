#!/usr/bin/env python3
"""End-to-end test of native plugins (docs/EXTENDING.md, "Native plugins").

usage: plugin_test.py <path-to-factoria> <path-to-the-example-plugin-library> <path-to-factoria_player>

The library is platforms/plugin/src/plugin.c (the template project.new_plugin writes) built by the engine's build as
the plugin "example". The test makes a game, scaffolds the plugin in a private folder outside it (${VARIABLE} path),
checks `factoria validate` before and after the build is in place, runs the game headless (`plugins.example.add(1, 2)`
and the command example.info from a script, and `factoria call example.info`), exports it for this computer and runs
the exported game, which must find the plugin next to its executable.
"""
import json
import os
import platform
import shutil
import subprocess
import sys
import tempfile

FACTORIA = os.path.abspath(sys.argv[1])
LIBRARY = os.path.abspath(sys.argv[2])
PLAYER = os.path.abspath(sys.argv[3])  # multi-config builds keep it in player/<config>/, where export does not look
HOST = {"Windows": "windows", "Darwin": "macos"}.get(platform.system(), "linux")
failures = []

LIBRARY_FILE = {"windows": "example.dll", "macos": "libexample.dylib"}.get(HOST, "libexample.so")
PROBE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "plugin_probe.js")


def check(cond, what, detail=""):
    print(("  ok    " if cond else "  FAIL  ") + what, flush=True)
    if not cond:
        failures.append(what)
        if detail:
            print(detail[-3000:])
    return cond


def run(args, env=None, timeout=180):
    p = subprocess.run([FACTORIA] + args, env={**os.environ, **(env or {})}, capture_output=True, text=True, timeout=timeout)
    return p.returncode, p.stdout, p.stderr


def main():
    tmp = tempfile.mkdtemp(prefix="fa_plugin_test_")
    try:
        game = os.path.join(tmp, "game")
        private = os.path.join(tmp, "private")
        # The trust record of this test: never the user's or CI's own.
        env = {"FA_TEST_PLUGINS": private, "FACTORIA_PROJECT_TRUST_FILE": os.path.join(tmp, "trust", "project-trust.json")}
        code, out, err = run(["new", game, "--template", "2d-empty", "--name", "Plugin Game"], env=env)
        if not check(code == 0, "factoria new", out + err):
            return

        # The plugin, outside the game's folder: its path goes through an environment variable.
        args = json.dumps({"name": "example", "path": "${FA_TEST_PLUGINS}/example", "optional": False})  # not optional: validate must fail without the build
        code, out, err = run(["call", "project.new_plugin", args, "--project", game], env=env)
        check(code == 0, "project.new_plugin", out + err)
        folder = os.path.join(private, "example")
        java = "android/src/main/java/factoria/plugin/example/Plugin.java"  # the Gradle module of the Android build
        for f in ["src/plugin.c", "include/fa_plugin.h", "CMakeLists.txt", "README.md", "android/build.gradle",
                  "android/consumer-rules.pro", "android/src/main/AndroidManifest.xml", java]:
            check(os.path.isfile(os.path.join(folder, f)), "the plugin has " + f)
        with open(os.path.join(folder, java), encoding="utf-8") as f:
            check("package factoria.plugin.example;" in f.read(), "the Java class is in the plugin's package")
        for dirpath, _, names in os.walk(folder):
            for name in names:
                path = os.path.join(dirpath, name)
                with open(path, encoding="utf-8") as f:
                    check("{{NAME}}" not in path + f.read(), "the template's {{NAME}} is replaced in " + path)
        with open(os.path.join(game, "factoria.json"), encoding="utf-8") as f:
            declared = json.load(f).get("plugins", {}).get("example", {})
        check(declared == {"path": "${FA_TEST_PLUGINS}/example", "platforms": [HOST]}, "factoria.json declares it: %s" % declared)
        code, out, err = run(["call", "project.new_plugin", args, "--project", game], env=env)
        check(code != 0 and "already declared" in out + err, "a second project.new_plugin of the same name fails", out + err)
        code, out, err = run(["call", "project.new_plugin", '{"name": "scene"}', "--project", game], env=env)
        check(code != 0 and "a name the engine uses" in out + err, "an engine area is not a plugin name", out + err)

        # validate: the build is missing, then the variable is not set.
        code, out, err = run(["validate", game], env=env)
        check(code != 0 and "build is missing" in out + err, "validate reports the missing build", out + err)
        code, out, err = run(["validate", game], env={"FA_TEST_PLUGINS": ""})
        check(code != 0 and "FA_TEST_PLUGINS" in out + err, "validate names the variable that is not set", out + err)

        # The build, where the plugin's CMakeLists.txt would copy it.
        dest = os.path.join(folder, HOST)
        os.makedirs(dest, exist_ok=True)
        shutil.copy(LIBRARY, os.path.join(dest, LIBRARY_FILE))
        code, out, err = run(["validate", game], env=env)
        check(code == 0, "validate passes with the build in place", out + err)

        # factoria run: a script calls the function and the command.
        os.makedirs(os.path.join(game, "scripts"), exist_ok=True)
        shutil.copy(PROBE, os.path.join(game, "scripts", "probe.js"))
        scene_file = os.path.join(game, "scenes", "main.scene.json")
        with open(scene_file, encoding="utf-8") as f:
            scene = json.load(f)
        scene["entities"].append({"id": "probe", "name": "Probe", "components": {"Script": {"path": "scripts/probe.js", "props": {"quitAfter": 5}}}})
        with open(scene_file, "w", encoding="utf-8") as f:
            json.dump(scene, f, indent=2)
        code, out, err = run(["run", game, "--headless", "--frames", "10"], env=env)
        check(code == 0, "factoria run: the probe script gets add(1, 2) = 3 and example.info", out + err)
        code, out, err = run(["call", "example.info", "--project", game], env=env)
        check(code == 0 and '"example"' in out, "factoria call example.info", out + err)

        # A copy of the game that this computer never trusted (`factoria new` trusted the first one as the user's own): its
        # plugin is not opened, the problem names the library and how to trust, and the game still runs.
        other = os.path.join(tmp, "downloaded")
        shutil.copytree(game, other)
        code, out, err = run(["run", other, "--headless", "--frames", "10"], env=env)
        text = out + err
        check("plugin 'example' is not loaded: this project is not trusted to run native code" in text,
              "an untrusted project's plugin is not loaded, and the problem says why", text)
        check("factoria trust" in text and "is outside the project" in text and LIBRARY_FILE in text,
              "...it names the library, that its path is outside the project, and how to trust", text)
        check("plugins.example.add: the native plugin 'example' is not loaded" in text and "OK: ran" not in text,
              "...the game started, and the script that uses the plugin is told it is not loaded", text)
        code, out, err = run(["call", "example.info", "--project", other], env=env)
        check(code != 0 and "example.info" in out + err, "...and its command is not there", out + err)
        # The machine's owner names the folder (the factoria command line reads FACTORIA_TRUSTED_PROJECTS): it loads.
        code, out, err = run(["run", other, "--headless", "--frames", "10"],
                             env={**env, "FACTORIA_TRUSTED_PROJECTS": os.path.abspath(other)})
        check(code == 0 and "is not loaded" not in out + err, "FACTORIA_TRUSTED_PROJECTS trusts it, and the plugin runs", out + err)

        # The player on that untrusted folder opens no plugin either (it trusts only what an export brought).
        home0 = os.path.join(tmp, "home0")
        penv = dict(os.environ, APPDATA=home0, HOME=home0, XDG_DATA_HOME=home0, **env)
        try:
            p = subprocess.run([PLAYER, other, "--frames", "5"], env=penv, capture_output=True, text=True, timeout=120)
            if p.returncode == 77:  # the player's display watchdog (see below)
                print("skipped: " + (p.stdout + p.stderr).strip()[-300:], flush=True)
                sys.exit(1 if failures else 77)
            ptext = p.stdout + p.stderr
        except subprocess.TimeoutExpired:
            ptext = "timeout"
        for dirpath, _, files in os.walk(home0):
            for f in files:
                if f == "log.txt":
                    with open(os.path.join(dirpath, f), encoding="utf-8", errors="replace") as fh:
                        ptext += fh.read()
        check("plugin 'example' is not loaded: this project is not trusted to run native code" in ptext
              and "probe add=3" not in ptext,
              "the player on an untrusted game folder does not open the plugin and says why", ptext)

        # A pack with its libraries beside it, handed to the player as an argument (what a downloaded zip would hold):
        # the player trusts only the game that sits next to its own executable, so the plugin stays shut.
        pak_test = os.path.join(tmp, "pak_test")
        os.makedirs(pak_test)
        pak_exports = os.path.join(tmp, "pak_export")
        # A release export signs its pack: its keys go to a key store of this test, not to the user's.
        code, out, err = run(["export", game, "--out", pak_exports, "--player", PLAYER, "--release"],
                             env={**env, "FACTORIA_HOME": os.path.join(tmp, "factoria-home")})
        if check(code == 0, "factoria export (for the pack argument test)", out + err):
            proot = os.path.join(pak_exports, "plugin-game-" + HOST)
            found = []
            for dirpath, _, files in os.walk(proot):
                for f in files:
                    if f == "game.pak" or f == LIBRARY_FILE:
                        found.append(os.path.join(dirpath, f))
            for f in found:
                shutil.copy(f, pak_test)
            check(os.path.isfile(os.path.join(pak_test, "game.pak")) and os.path.isfile(os.path.join(pak_test, LIBRARY_FILE)),
                  "the export has a game.pak and the plugin library to copy beside it", str(found))
            home1 = os.path.join(tmp, "home1")
            qenv = dict(os.environ, APPDATA=home1, HOME=home1, XDG_DATA_HOME=home1)
            qenv.pop("FA_TEST_PLUGINS", None)
            try:
                p = subprocess.run([PLAYER, os.path.join(pak_test, "game.pak"), "--frames", "5"], env=qenv,
                                   capture_output=True, text=True, timeout=120)
                if p.returncode == 77:
                    print("skipped: " + (p.stdout + p.stderr).strip()[-300:], flush=True)
                    sys.exit(1 if failures else 77)
                qtext = p.stdout + p.stderr
            except subprocess.TimeoutExpired:
                qtext = "timeout"
            for dirpath, _, files in os.walk(home1):
                for f in files:
                    if f == "log.txt":
                        with open(os.path.join(dirpath, f), encoding="utf-8", errors="replace") as fh:
                            qtext += fh.read()
            check("is not loaded: this project is not trusted" in qtext and "probe add=3" not in qtext,
                  "the player on a game.pak given as an argument, with the library beside it, does not open the plugin", qtext)
            # The twin: the same game.pak and library beside a copy of the player binary is an export, so its plugin loads.
            twin = os.path.join(tmp, "pak_twin")
            os.makedirs(twin)
            for f in (os.path.join(pak_test, "game.pak"), os.path.join(pak_test, LIBRARY_FILE), PLAYER):
                shutil.copy(f, twin)
            home2 = os.path.join(tmp, "home2")
            tenv = dict(os.environ, APPDATA=home2, HOME=home2, XDG_DATA_HOME=home2)
            tenv.pop("FA_TEST_PLUGINS", None)
            try:
                p = subprocess.run([os.path.join(twin, os.path.basename(PLAYER)), "--frames", "5"], env=tenv,
                                   capture_output=True, text=True, timeout=120)
                if p.returncode == 77:
                    print("skipped: " + (p.stdout + p.stderr).strip()[-300:], flush=True)
                    sys.exit(1 if failures else 77)
                ttext = p.stdout + p.stderr
            except subprocess.TimeoutExpired:
                ttext = "timeout"
            for dirpath, _, files in os.walk(home2):
                for f in files:
                    if f == "log.txt":
                        with open(os.path.join(dirpath, f), encoding="utf-8", errors="replace") as fh:
                            ttext += fh.read()
            check("probe add=3" in ttext,
                  "the same game.pak with its library beside a copy of the player opens the plugin", ttext)
            # A release pack ignores the project given as an argument, and says so once. Covered here: the OpenGL player
            # alone, and (when the Vulkan player is built beside it) the Vulkan player that hands the game to the OpenGL
            # one at start (FA_GPU_BACKEND=gl): it prints nothing and the OpenGL one prints the lines. Not covered: the
            # hand-over after a window that cannot draw with Vulkan (FA_INTERNAL_IGNORED_SAID), which needs a GPU that fails.
            try:
                p = subprocess.run([os.path.join(twin, os.path.basename(PLAYER)), other, "--frames", "5"], env=tenv,
                                   capture_output=True, text=True, timeout=120)
                if p.returncode == 77:
                    print("skipped: " + (p.stdout + p.stderr).strip()[-300:], flush=True)
                    sys.exit(1 if failures else 77)
                itext = p.stdout + p.stderr
            except subprocess.TimeoutExpired:
                itext = "timeout"
            check(itext.count("ignored: this is a release build") == 1,
                  "a release pack run with a project argument says what it ignored once", itext)
            vk_name = os.path.basename(PLAYER).replace("factoria_player", "factoria_player_vulkan", 1)
            vk_player = os.path.join(os.path.dirname(PLAYER), vk_name)
            if HOST == "linux" and not os.path.isfile(vk_player):
                print("skipped: no vulkan player next to " + PLAYER, flush=True)
            if HOST == "linux" and os.path.isfile(vk_player):
                shutil.copy(vk_player, twin)
                try:
                    p = subprocess.run([os.path.join(twin, vk_name), other, "--frames", "5"],
                                       env=dict(tenv, FA_GPU_BACKEND="gl"), capture_output=True, text=True, timeout=120)
                    if p.returncode == 77:
                        print("skipped: " + (p.stdout + p.stderr).strip()[-300:], flush=True)
                        sys.exit(1 if failures else 77)
                    vtext = p.stdout + p.stderr
                except subprocess.TimeoutExpired:
                    vtext = "timeout"
                check(vtext.count("ignored: this is a release build") == 1,
                      "the Vulkan player handing a release pack to the OpenGL player says what it ignored once", vtext)
            # A truncated game.pak next to a copy of the player: it stops with an error that names the file.
            broken = os.path.join(tmp, "pak_broken")
            os.makedirs(broken)
            shutil.copy(PLAYER, broken)
            with open(os.path.join(pak_test, "game.pak"), "rb") as fh:
                head = fh.read(40)
            with open(os.path.join(broken, "game.pak"), "wb") as fh:
                fh.write(head)
            try:
                p = subprocess.run([os.path.join(broken, os.path.basename(PLAYER)), other, "--frames", "5"], env=tenv,
                                   capture_output=True, text=True, timeout=120)
                btext = p.stdout + p.stderr
                bcode = p.returncode
            except subprocess.TimeoutExpired:
                btext, bcode = "timeout", "timeout"
            check("ignored:" not in btext, "a game.pak that cannot be read says nothing was ignored", btext)
            check(bcode not in (0, "timeout") and "error: cannot read" in btext
                  and "pak_broken/game.pak" in btext.replace("\\", "/") and btext.count("hint:") == 1,
                  "a truncated game.pak next to a copy of the player: an error with the file's path and one hint (exit %s)"
                  % bcode, btext)
            shutil.rmtree(pak_exports, ignore_errors=True)

        # factoria export, then the exported game alone (no environment variable: the library ships with it).
        exports = os.path.join(tmp, "export")
        code, out, err = run(["export", game, "--out", exports, "--player", PLAYER], env=env)
        if not check(code == 0, "factoria export", out + err):
            return
        root = os.path.join(exports, "plugin-game-" + HOST)
        if HOST == "macos":
            exe = os.path.join(root, "Plugin Game.app", "Contents", "MacOS", "plugin-game")
            shipped = os.path.join(root, "Plugin Game.app", "Contents", "Frameworks", "libexample.dylib")
        else:
            exe = os.path.join(root, "plugin-game" + (".exe" if HOST == "windows" else ""))
            shipped = os.path.join(root, "example.dll" if HOST == "windows" else "libexample.so")
        check(os.path.isfile(shipped), "the export puts the library next to the executable: " + shipped)
        # The player writes log.txt into the game's user folder: point it into the temporary folder.
        home = os.path.join(tmp, "home")
        user_env = dict(os.environ, APPDATA=home, HOME=home, XDG_DATA_HOME=home)
        user_env.pop("FA_TEST_PLUGINS", None)
        try:
            p = subprocess.run([exe], env=user_env, capture_output=True, text=True, timeout=120)
            code = p.returncode
            if code == 77:  # the player's display watchdog: every display of this Mac sleeps, no frame can come
                print("skipped: " + (p.stdout + p.stderr).strip()[-300:], flush=True)
                sys.exit(1 if failures else 77)  # 77 is ctest's SKIP_RETURN_CODE; a failure already seen stays one
        except subprocess.TimeoutExpired:
            code = "timeout"
        logs = []
        for dirpath, _, files in os.walk(home):
            for f in files:
                if f == "log.txt":
                    with open(os.path.join(dirpath, f), encoding="utf-8", errors="replace") as fh:
                        logs.append(fh.read())
        log = "\n".join(logs)
        check(code == 0 and "probe add=3" in log, "the exported game: plugins.example.add(1, 2) is 3 (exit %s)" % code, log)
        check('"plugin":"example"' in log, "the exported game: fa.call('example.info')", log)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


main()
if failures:
    print("%d check(s) failed: %s" % (len(failures), "; ".join(failures)))
    sys.exit(1)
print("plugin_test: all checks passed")
