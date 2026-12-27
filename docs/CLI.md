# The `factoria` command line

`factoria` is the one binary humans and AIs use: create projects, run and test games headless, expose the engine
over MCP, run the built-in AI agent, manage `ENGINE_FEEDBACK.json`.

- Every command has `--help` with examples. `factoria help [command]` works too.
- Exit codes: `0` ok, `1` failure (the command ran and failed), `2` usage error (bad flag or argument).
- Unknown commands, subcommands, flags, templates, platforms... answer with a "did you mean" suggestion.
- Commands that inform (not just do) take `--json` for machine-readable output. With `--json` a failure is JSON too:
  stdout holds `{"ok": false, "error": {"code", "message", "hint"}}` (`code` is `invalid_argument` for bad arguments,
  exit code 2; `internal` for a bug in factoria; `failed` otherwise, exit code 1), and the same text for people goes to
  stderr.
- Diagnostics and logs go to stderr; stdout carries the result, with LF line endings on every platform (Windows
  too). `--log-level trace|debug|info|warn|error`
  (default `warn`) is accepted by every command.
- A command that needs a project takes it as the optional first argument, or via `--project DIR`; without
  either it uses the project that contains the current directory (the nearest `factoria.json`).

## Paths

A path given to a command-line option follows one of three rules, so `factoria run games/x --headless --input
replays/jump.json` works from any folder:

| Kind | Options | Rule |
|---|---|---|
| Input file | `--input` (`run`, `call`, `session`), `@args.json` and `--batch-file` (`call`) | Absolute: used as it is. Relative: the file in the **current directory** if it exists there, otherwise the one in the **project folder**. When neither is a file, the error lists every location tried (absolute) and suggests a similarly named file; exit code 2. |
| Output file | `--state-out`, `--screenshot-pattern`, `--record-audio` and `--record-video` (`run`), `--out` (`screenshot`, `api`) | Relative to the **current directory**, like any shell tool; parent folders are created. The report prints the absolute path written. Defaults live in the project: `<project>/.factoria/screenshots/...`. |
| Project path | `--scene`, and the paths inside command arguments (`scene.load`, `scene.import_ascii` `path`/`from`, `game.screenshot`, `fs.*`) | Relative to the **project folder** (the engine's file system). Not looked up in the current directory. |

Writes made by commands (`scene.save`, `scene.import_ascii` with `path`, `fs.write`, `fs.edit`, `fs.delete`) never go
into `.factoria/` or the version-control folder, except the scratch folder `.factoria/tmp/`, where files can be created
and deleted.

The path a command writes to (`scene.save`, `scene.import_ascii` `path`, `scene.ascii_edit` `file`, `input.record` `path`,
`anim.*`, `mesh.save`) is confined to the project for an MCP client or an agent: no `..` out
of the project, no absolute path (`absolute_path_denied`, `path_outside_root`). From `factoria call` you may name an absolute
path, except into the project's managed folders (`managed_path_denied`: the version-control folder, `.factoria/` outside
`.factoria/tmp/` and the AI tools' configuration, `.claude/`, `.codex/`, `.cursor/`, `.gemini/`, `.vscode/` and
`.mcp.json`, which the user edits by hand). `scene.import_ascii`, `scene.ascii_edit`,
`anim.*` and `mesh.save` are authoring commands: they exist in the CLI, the editor and MCP, not in an exported game.

A symbolic link is judged by where it leads, not by its name: a relative path that goes through a link to a folder outside the
project (a shared asset folder linked into the project, say) is `path_outside_root` for every caller, the command-line user
included, because the file would land outside the project. The command-line user can name the target with its absolute path
instead; an MCP client or an agent cannot write there, and keeps the linked folder for reading.

## Projects

### `factoria new <dir> [--template T] [--name NAME] [--id ID] [--force] [--json]`
Creates a project (default template `2d-empty`; also `2d-platformer`, `3d-empty`, `3d-racing`, `retro-2d`, `retro-3d`, `diorama`, `xr-room`). Writes `factoria.json`, a scene,
a script, a test, a project tool, `AGENTS.md` (the guide for AIs) and `CLAUDE.md` (the one line `@AGENTS.md`, which
Claude Code imports; projects made earlier keep their own copy of the guide), `ENGINE_FEEDBACK.json`, `.mcp.json`
and the real script typings `types/factoria.d.ts` (generated from the engine's script API, not a placeholder).
```
factoria new my-game
factoria new platformer --template 2d-platformer --name "Pixel Hop" --id com.acme.pixelhop
```

### `factoria trust [project] [--folder] [--forget] [--status] [--json]`
Says whether this computer trusts a project to run its code (native plugins, tools and tests; see [Project trust](EXTENDING.md#g5-project-trust)),
and records or forgets the answer. It prints the plugins, tools and tests that ask for a decision, the modules they import,
the capabilities each declares and what changed since the project was trusted, then asks `Trust this version? [y/N]` and
records the hashes of exactly what it listed (**version** trust: a new or changed file asks again); `--status` only prints
(with `--json`: what `project.trust_status` returns); `--folder` trusts whatever changes in the folder while
`factoria.json` keeps its `id` (your own project); `--forget` removes the record. It refuses when stdin is not a terminal,
and there is no `--yes`: no command, MCP tool or script API grants. That is a boundary inside the engine; a program with a
shell of its own can drive a terminal, so run it yourself, in your own terminal. `factoria new`, and `project.create` when
you call it, start the project trusted as the folder (not inside a project that is not in your trust record). A CI machine names its
absolute project folders in `FACTORIA_TRUSTED_PROJECTS` instead, read by the `factoria` command line only (never by
`factoria mcp`, `factoria dap` or the editor: they ignore it and `FACTORIA_PROJECT_TRUST_FILE` (the record's location,
which the command line and the tests do read) and remove both from what they start; the client's own settings, such as `.claude/settings.json` `env`, can set the environment of the command line too). When the scan cannot tell exactly
what would run (a module named in a way only running it would tell, compiled bytecode, a module or plugin build outside
the project), the status says `INCOMPLETE` and why, and only `--folder` can trust it; `--folder` needs an `id` in
`factoria.json`. A project with nothing to review (no plugins, tools or tests) is trusted to run, but it is not in the record, and the record
is what an AI assistant reads as instructions (its `AGENTS.md`, `CLAUDE.md` and skills are data until it is recorded): `factoria trust` records
it too, after the same question, and says it (a project with no `id` is recorded by version only). The read-only command is `factoria call project.trust_status`. Until a project is trusted, every command
that starts its game (`run`, `test`, `call`, `mcp`, `dap`, the headless reports) loads none of its native
plugins: each is one start-up problem that names the file, says when its path is outside the project and says to run
`factoria trust <project>`; the run goes on (a script that uses the plugin is told "the native plugin is not loaded").
```
factoria trust --status             # only print what the project would run
factoria trust my-game              # list it, ask, trust this version
factoria trust my-game --folder     # my own project: trust whatever changes
factoria trust my-game --forget
```

### `factoria templates [--json]`
Lists templates with dimension and description.

### `factoria validate [project] [--json] [--no-scenes] [--fix-types]`
Checks `factoria.json`, every scene/prefab, asset references, `ENGINE_FEEDBACK.json` and the JavaScript syntax of
`scripts/**/*.js` and `tools/*.js`. Messages give file, JSON pointer, the problem and a fix. Exit 1 on any error.
The log lines the engine writes while it opens the project (a scene that failed to load, a plugin that is not loaded)
are not printed on stderr: they go into the report, each once (a log line that says what the report already says is
dropped; a different one becomes a warning, also an `ERROR` line: the exit code stays 0 for it, because the failures that
make a project unusable, such as a script whose top level throws, are errors of their own). With `--json` stdout is only the JSON and stderr stays empty except for a
fatal error.
"Every scene/prefab" means every `*.scene.json` and `*.prefab.json` of the project, wherever it lives (`scenes/`,
`prefabs/`, `levels/`...; folders starting with `.`, `node_modules` and a top-level `build/` are skipped, like
`scene.format`). Each is loaded, prefabs on their own too, and what the loader refuses is an error with its JSON pointer:
an unknown field, or a number outside a field's range (`Shape2D.sides` 200 when the range is 3..64: the value is
refused, never clamped, and the message gives the range and the nearest allowed value). A file that is not in the
canonical layout (a hand-written scene) is valid: it gives ONE note listing the files (`note:` lines, `notes` in `--json`; not an
error, not a warning), and `factoria call scene.format '{"paths":[...]}'` is the optional fix that keeps later diffs small. `scene.format` with `check` and
`strict` is the CI gate if you want the layout enforced.
`Script.props` keys that do not exist on the behaviour (typos) and a placeholder `types/factoria.d.ts` are reported as
warnings. A `.gltf`/`.glb` whose texture or buffer file is missing is an error (docs/ASSETS.md, "Checks"), a `MeshRenderer.materialColors` key that is not a material of its model is an error with a "did you mean", and loudness warnings use the gain that `defaults.audio.normalize` applies. `--fix-types` regenerates `types/factoria.d.ts` from the engine (same as `factoria api --dts --project .`).

### Upgrading a project: `project.upgrade_check`
`factoria call project.upgrade_check` (read-only, optional `{"to":"0.53"}`) compares the engine version in factoria.json (`"engine"`, e.g. `"0.52"`) with the installed engine and reports `from`, `to`, `installed`, a `summary` (`breaking`, `new`, `deprecated`, `kit`) and the sections `components[]`, `commands[]`, `script[]`, `menuKit{manifest, parts, note?, files[{file, part, status, edit?}]}` (per menu-kit file `unchanged`, `kit_changed`, `game_changed`, `both_changed` or `not_added`, or `identical` / `differs` when the copy has no `menu-kit.lock.json`; docs/MENUS.md, "Update a copy when the kit changes"), `edits[]` and `nextSteps[]`. A game made with a newer engine than the one checked against is an error that says which factoria to install; a game with no `"engine"` key is checked from 0.1.

- Each item of `components[]`, `commands[]` and `script[]` has `name`, `kind`, `since`, `use` and `removedIn` when known, and its `edits[]`. `kind` is `added` or `field_added` (new after `from`, up to `to`: nothing to do), `deprecated` (still works), `removed` (the game must change) or `unknown_field` (a scene or prefab writes a field the component does not have, with a "did you mean").
- An edit is `{kind, file, pointer, what, how}` for scenes, prefabs and `.factoria/*.json` hooks (the matcher or command of a hook that names a deprecated command), or `{..., line, column}` for scripts (a `fa.call("command")` with a literal name, or a use of a deprecated script export). `edits[]` at the top lists all of them sorted by file. The list stops at 2000 edits (`truncated`).
- It only knows what the engine records: additions are recorded since 0.1 (`tools/common/api_since.json`); deprecations only as recorded in its `deprecated` table (with the version that removes them); removed fields only through `removed_field_hint`. Unknown fields are judged against the installed engine, whatever `to` says. A rename, a removal or a behaviour change that was never recorded cannot be found: read CHANGELOG.md and run `factoria validate` too. Prefab instance `overrides` in scenes are scanned like components. A file it cannot read (invalid JSON, over the size caps: 32 MiB for JSON, 1 MiB for scripts) is listed in `skipped` (`{file, why}`) with a next step; every `fa.call` of a deprecated command is an edit, not only the first of a file.

### `factoria export [project] [--platform P] [--format apk|aab|gradle|appimage|msix|folder] [--out DIR] [--release [--allow-debug-key]] [--allow-player-mismatch] [--allow-missing-plugins] [--player PATH] [--single-file [--single-file-max-mb N]] [--engine-root DIR] [--mobile-dir DIR] [--json]`
Packages the game (linux/windows/macos bundle, Android APK or AAB, iOS project, `--platform web`: a page, the web player and `game.pak` plus a zip for itch.io; `--platform playable`: a playable ad for an ad network, one html page or a zip, see [EXPORTING_PLAYABLE.md](exporting/EXPORTING_PLAYABLE.md)). Without `--platform` the
current machine's platform is used; `--out` is the parent folder (default `<project>/build/export`); the export is written to `<out>/<slug>-<platform>/`,
which is replaced only when it is empty or an earlier export wrote it (it holds `.factoria-export`): any other folder of
that name is an error, never deleted ([EXPORTING.md](exporting/EXPORTING_CONTENTS.md#replacing-an-earlier-export)).
The exported game (and `factoria_player <game folder>`) takes `--frames N`: draw N frames, then exit 0, or 1 after a script error (a smoke test for CI, [EXPORTING.md](EXPORTING.md#ci-for-your-game)). With `--frames N` it also takes `--input <replay>`, `--dump-state <file>` and `--screenshot <file>`: a headless run like `factoria run --headless`, so a shipped build can be checked against the editor's ([EXPORTING.md](EXPORTING.md#checking-an-exported-build)).

`--network ID`, `--store-url URL`, `--ios-url URL`, `--android-url URL`, `--end-card-title TEXT`, `--end-card-text TEXT`, `--end-card-button TEXT`, `--no-end-card-icon`, `--max-seconds N`, `--no-hint-hand`, `--hint-x F`, `--hint-y F`, `--strict` and `--no-install-button` are for `--platform playable` only ([the options](exporting/EXPORTING_PLAYABLE.md#options)); with another platform they are refused. `--single-file` (web only) writes ONE html page with the player, the wasm and the game inlined, that opens from a double click; it is refused over `--single-file-max-mb` megabytes (default 64, 1 to 256, a fraction such as 1.5 is fine) or with a threaded web player ([EXPORTING.md](exporting/EXPORTING_WEB.md#one-html-file-singlefile)). `--player` selects the `factoria_player` binary to bundle (web: the folder with `factoria_player.js` and `.wasm`). Android/iOS exports are `prebuilt` (the ready-made `mobile/`
folder next to `factoria`, or `--mobile-dir`) or `source` (`--engine-root`, `$FACTORIA_ENGINE_DIR`, or the checkout a
development build came from); the mode is printed and reported as `mode`, and the rule is in [EXPORTING.md](EXPORTING.md).
A desktop export checks that the `factoria_player` comes from the same build as `factoria` and stops with an error naming both builds when it does not; `--allow-player-mismatch` bundles it anyway ([EXPORTING.md](exporting/EXPORTING_DESKTOP.md#desktop-linux-windows-macos)). `--allow-missing-plugins` exports without the native plugins whose build for that platform is missing and lists them ([EXPORTING.md](exporting/EXPORTING_DESKTOP.md#desktop-linux-windows-macos)).
Android builds the app itself with the Gradle wrapper it writes into the project: `--format apk` (default), `aab` (the
Google Play bundle) or `gradle` (only the project; no JDK or SDK needed), `--release` for the signed release build (without a keystore it fails; `--allow-debug-key` signs with the debug key for tests on your own device); Gradle's
output scrolls on stderr (not with `--json`) and is kept in `build.log` of the export (see [EXPORTING.md](exporting/EXPORTING_MOBILE.md#android)).
`--release` on linux, windows and macos puts the whole game in one `game.pak` next to the executable instead of a `game/` folder (the player then runs only that pack: it ignores a `game/` folder, a project argument and `--scene`), with the
scripts compiled to bytecode unless `export.scriptBytecode` is `false` in `factoria.json` ([EXPORTING.md](exporting/EXPORTING_DESKTOP.md#release-build-gamepak)),
each file compressed with its type's codec and the files in the order play sessions first read them (`export.pack`, [EXPORTING.md](exporting/EXPORTING_DESKTOP.md#compression-and-pack-order)).
Linux: `--format appimage` also builds `<slug>-x86_64.AppImage`, the game as one file (Linux x86_64 or WSL, after
`factoria setup appimage`; see [EXPORTING.md](exporting/EXPORTING_DESKTOP.md#linux-appimage)). On a Mac, `factoria call sign.macos` signs and
notarizes the exported app ([EXPORTING.md](exporting/EXPORTING_DESKTOP.md#signing-and-notarizing-for-macos)), and
`factoria call project.new_ci_workflow` writes a GitHub Actions workflow for the game ([EXPORTING.md](EXPORTING.md#ci-for-your-game)).
Prints the output folder, the built file, warnings and the next steps. The command `project.export` (`platform`, `format`,
`out`, `release`, `dryRun`) does the same for MCP clients and `factoria call`, and the editor's Export Game item in the menu bar for people; see
[EXPORTING.md](EXPORTING.md).

Uploading a build to a store has no flags of its own: the commands `publish.steam`, `publish.itch`, `publish.epic`,
`publish.gog` (desktop exports), `publish.appstore` and `publish.googleplay` (the iOS `.ipa` and the Android `.aab`) run the store's
uploader (`factoria call publish.itch '{"dryRun":true}'`); see [Uploading to stores](exporting/EXPORTING_STORES.md#uploading-to-stores).

### `factoria editor [project]`
Opens the visual editor (only in builds with the editor). It is AI-first: the viewport, the AI Assistant chat, the Console and View > Audio
are described in `docs/EDITOR.md`. There is no hand-editing UI; the AI Assistant and the Console run engine commands (`scene.spawn`,
`scene.set_component`, `scene.import_ascii`, `audio.log`...), so everything the editor does can also be done with `factoria call`.

### `factoria setup [android|players|webplayer|cmake|xcode|appimage|shaders|vscode|ffmpeg|launcher|directstorage|streamline|xess|fidelityfx|dxc] [--accept-licenses] [--platforms LIST] [--force] [--json]`
Checks this computer for exporting and installs what is missing into `~/.factoria` (`$FACTORIA_HOME`), so nobody has to install
a JDK or an SDK by hand. `factoria setup` alone prints what each component has (nothing is written or downloaded, except the
Android license text with `--json`) and says which `factoria setup <component>` to run. `android` installs Eclipse Temurin
JDK 21, the Android command-line tools (revision 22.0, the classic Java `sdkmanager`), platform-tools, platform 36 and
build-tools 35.0.0, and saves their folders in `~/.factoria/export.json`; it shows the Android SDK license and asks `[y/N]`
in a terminal, and without one refuses until `--accept-licenses` says you have read and accepted it. `players` downloads the
`factoria_player` of the other desktop OSes and the Android/iOS libraries from the GitHub release of this version
(`--platforms windows,linux,macos,mobile,web` narrows it); a development build whose version has no release gets the newest
release's players and a warning that their fingerprint will not match (exports then need `--allow-player-mismatch`).
`webplayer` builds the web player from the engine checkout `factoria` was built from (CMake preset `web-release`, into
`build/web-release/player`, where the web export looks first), with the Emscripten SDK it finds or the pinned 6.0.10 fetched into
the checkout's `.cache/emsdk`; it takes several minutes.
`cmake` installs CMake 3.31 for the iOS export unless a 3.24+ is found. `xcode` (macOS) checks Xcode, opens its App Store page
when missing and lists what you do next (it never runs `sudo`). `appimage` (Linux x86_64, also WSL) installs appimagetool and the
AppImage runtime, about 16 MB pinned by SHA-256, for `factoria export --platform linux --format appimage`. `shaders` installs sokol-shdc, the shader compiler of custom
materials (8-12 MB, the build for this computer, pinned by commit and SHA-256); the downloads of factoria already carry
one, so it is for source builds. `ffmpeg` installs the static ffmpeg 6.0 build (19-28 MB, pinned by SHA-256) that
`factoria run --record-video trailer.mp4` converts its recording with, so it works without installing ffmpeg by hand. `directstorage` downloads the NuGet package
Microsoft.Direct3D.DirectStorage 1.3.0 (about 3 MB, pinned by SHA-256) and keeps its x64 `dstorage.dll` and `dstoragecore.dll`
in `~/.factoria/tools/directstorage/1.3.0/`; a Windows release export with `export.pack.directStorage` copies them next to the
game, which then reads its gdeflate files through DirectStorage (any computer can install it; off Windows its status is
`unsupported`, not needed there, and `factoria setup` without a component does not install it). `streamline`, `xess` and
`fidelityfx` download NVIDIA Streamline (DLSS, Frame Generation, Reflex; about 276 MB), Intel XeSS (about 77 MB) and the AMD FidelityFX
SDK (FSR; about 160 MB), each pinned by SHA-256, and keep their x64 DLLs and license texts in `~/.factoria/tools/<id>/<version>/`
(older versions are removed). Each shows its vendor's license first and asks `[y/N]`; without a terminal it refuses with
`license_required` until `--accept-licenses` says you have read and accepted it (NVIDIA's asks you to notify NVIDIA before a
commercial release); `--force` installs again and asks for the license again, so it needs `--force --accept-licenses` without a terminal. A Windows export copies them next to the game as `export.pack.vendorSdks` says (default `"auto"`: the
installed ones the project's render settings can use), with the license texts in `licenses/<id>/`
([EXPORTING_SETUP.md](exporting/EXPORTING_SETUP.md#vendor-sdk-licences)). `dxc` installs DXC 1.9.2609, Microsoft's DirectX Shader Compiler (13 MB on Linux x86_64, 31 MB on Windows, pinned by SHA-256), into `~/.factoria/tools/dxc/1.9.2609/`: it is only for contributors who edit the engine's ray tracing kernels (`tools/shaders/compile_rt_shaders.sh`), never for making games; macOS and Linux Arm have no DXC build, so there its status is `unsupported` and the install explains where the DXIL comes from (the Linux CI job). `$FA_DXC_DIR` names a DXC folder of your own. `vscode` installs the FactorIA debugger extension into VS Code (and VS Code Insiders,
VSCodium and Cursor when present) in one step: it copies the extension that is built into `factoria` (nothing is
downloaded) to `~/.vscode/extensions/oxtailgames.factoria-<version>/`, records the path of this `factoria` next to it and
removes older versions; restart VS Code and press F5 in a project ([DEBUGGING.md](DEBUGGING.md)). `launcher` writes an app
that opens this `factoria`'s editor with the FactorIA icon (nothing is downloaded): `~/Applications/FactorIA.app` on macOS
(for the Dock, Launchpad and Spotlight; it passes its arguments to the editor, which the restart after an update uses; its output goes to `~/Library/Logs/FactorIA/editor.log`), a `factoria.desktop`
entry (with `StartupWMClass=FactorIA`) and its icon under `~/.local/share` (or `$XDG_DATA_HOME`) on Linux; Windows needs none (the installer adds the Start
menu entry). After an update the editor rewrites, at start, a launcher that opens it but carries the old version or icon;
a launcher that opens another `factoria` is left alone until `factoria setup launcher` points it at this one. `--force`
installs again even when something is found.
Progress goes to stderr; `--json` prints the report (status: components with `state`, `problems`, `licenses`). Every download is
checked against its publisher's checksum. Details, what is trusted and what an AI may do (`setup.status` checks; `setup.install` is the
user's call and an AI gets `capability_denied`):
[EXPORTING.md](exporting/EXPORTING_SETUP.md#setting-up-this-computer).
```
factoria setup
factoria setup android
factoria setup android --accept-licenses
factoria setup players --platforms windows,linux
factoria setup webplayer
factoria setup appimage
factoria setup shaders
factoria setup vscode
factoria setup launcher
```

## Running

### `factoria run [project] [options]`
Windowed by default (hot reload on). With `--headless` it runs deterministically without a window and prints a report.

| Option | Meaning |
|---|---|
| `--scene S`, `--width W`, `--height H` | Start scene / resolution override |
| `--headless` | No window; every frame is exactly `1/fixedHz` s |
| `--frames N` | Frames to simulate (default 60) |
| `--input replay.json` | Input replay (current directory first, then the project; see Paths): `{"frames": {"0": {"press": ["jump"]}, "30": {"release": ["jump"]}}}`; entries also take `keys`, `actions` (`{"move_left": true}`: an action forced down or released, what `input.record` writes for `game.input` by action name), `mouse`, `gamepad`, `touch`, `clipboard` and `http` (the answers of the game's `http.fetch` calls, `docs/NETWORKING.md`; see `docs/AI_GUIDE.md` 11.2); a top-level `"date": "YYYY-MM-DD"` (editor recordings have it) sets `game.today()` |
| `--screenshot-at 10,60` | Frames to capture as PNG |
| `--render-scale S` | Screenshot size = design size * S (0.25 to 4, default 1), drawn natively and sharp, not upscaled: the HUD, camera and visible area are the same as at 1. 1.5 on a 1280x720 game gives 1920x1080 for store pages. (`--width/--height` change the design instead.) |
| `--screenshot-simulate MODE` | Save the screenshots as a colour-blind viewer sees them: `greyscale`, `protanopia`, `deuteranopia` or `tritanopia` (Machado 2009, severity 1.0, applied to the sRGB pixels in linear light; `greyscale` is Rec. 709 luminance). Only the saved PNGs change (not the video, not what the game draws; a colour filter of the game's `PostProcess` is part of the frame and shows in both). The same option is `simulate` of `game.screenshot`. |
| `--screenshot-pattern P` | PNG path containing `{frame}` (a name ending in `.exr` writes the scene's linear light as OpenEXR instead, [ASSETS_EXR.md](assets/ASSETS_EXR.md)), relative to the current directory (default `<project>/.factoria/screenshots/frame_{frame}.png`) |
| `--state-out f.json` | Final world state dump (relative to the current directory) |
| `--record-audio f.wav` | Record the audio mix (relative to the current directory) |
| `--record-video f.avi` | Record a video of the run: every frame drawn at `--render-scale` (at a scale other than 1 `render.lowRes` and `render.screen` are off in the video; at 1 it shows them), at the project's `fixedHz` fps, all of the size of the first frame (a change of the picture's size mid-run, by `window.lowRes`, `window.screen` or the design size, stops the video with a message in the report: the frames before the change are kept in the file, the run goes on to the end and `run` exits 2), with the audio mix when the run is not silent. `.avi` (Motion-JPEG + PCM) needs nothing; `.mp4` (H.264 + AAC) needs ffmpeg (`FACTORIA_FFMPEG`, `publish.ffmpeg` in `~/.factoria/export.json`, or `PATH`). Relative to the current directory; prints `recording: N of TOTAL frames (P%)` on stderr about every tenth of the run; see `docs/EXPORTING.md` "Store page material" |
| `--timeline FILE` | Play a timeline document (`*.timeline.json`, [animation/ANIMATION_TIMELINE.md](animation/ANIMATION_TIMELINE.md)) from frame 0, headless. Without `--frames` the run ends when the timeline does (its length in fixed steps at the Timeline's `speed` and the game's `time.scale`, plus the frame that shows the end; a looping timeline lasts one lap), so `factoria run --headless --timeline assets/timelines/trailer.timeline.json --record-video trailer.avi` records the whole trailer, sound and music included; with `--frames N` it runs N frames. The project path of the file; a file that does not exist or has errors, or an entity the timeline names that the start scene lacks (with "did you mean"), is a usage error before the first frame (exit 2). The report has `timeline: {path, duration, ended}` |
| `--seed N` | World RNG seed |
| `--props JSON\|FILE` | Props of the start scene: a JSON object (`'{"level":3}'`) or a `.json` file (current directory first, then the project). The scene's scripts read them with `game.sceneProps()` from their first `onStart`; a reload keeps them. Works windowed and headless. Anything that is not an object is a usage error (exit 2) |
| `--date YYYY-MM-DD[THH:MM[:SS]]` | The calendar date `game.today()` returns. Headless runs use the fixed date `2026-01-01` by default (never the clock), and a replay (`--input`) that recorded a `"date"` plays with it; `--date` wins over both. An impossible date (`2026-02-29`) or another format is a usage error (exit 2) that says what is wrong. A windowed run uses the real local date |
| `--allow-script-errors` | Exit 0 even if scripts raised errors |
| `--render-all` | Draw every frame (default headless: simulate every frame, draw only screenshot frames and the last frame; screenshots are pixel-identical either way) |
| `--touch` | Show the touch interface on a desktop: touch-only controls (`TouchStick`, `TouchButton`) are drawn and `input.lastDevice` says `"touch"`, windowed or headless (the same switch as the `ui.force_touch` command and `game.screenshot {forceTouch}`) |
| `--persist-storage` | Let scripts' `storage.*` use the real save file (default headless: in memory, so runs do not leak state) |
| `--json` | Print the report as JSON (lists the PNG paths) |

```
factoria run
factoria run --headless --frames 120 --screenshot-at 10,60 --json
```
Report (JSON): `{ok, exitCode, frames, screenshots:[paths], scriptErrors:[...], sceneErrors:[...], stateOut?, audioOut?, videoPath?, videoFrames?, timeline?, perf}`. `perf` is what the run cost (CPU ms per frame avg/p95/max, peak memory, draw calls, entities) and the input of the budgets in [PERFORMANCE.md](PERFORMANCE.md) (`factoria call perf.check`).
Same seed + same input = same state and pixels.

### `factoria screenshot [project] [--frames N] [--out shot.png] [--render-scale S] [--date YYYY-MM-DD] [--json]`
Runs `N` frames (default 30) headless and saves a PNG (default `<project>/.factoria/screenshots/shot.png`). `--render-scale S` (0.25 to 4) makes it design size * S, drawn natively
(1.5 on 1280x720 = 1920x1080, same HUD and visible area).

### `factoria test [project] [FILE|GLOB...] [--filter TEXT] [--render-all] [--persist-storage] [--date YYYY-MM-DD] [--json]`
Runs `tests/**/*.test.js` on a headless engine (or only the files, folders or globs named after the project, relative to
it: `factoria test tests/saves.test.js`, `factoria test my-game "tests/ui*.test.js"`; a path that is not a `*.test.js`
file is an error). One engine runs the whole run, so use a `--filter` or a file name to check one thing quickly; to call one
exported function of a pure module without tests, use `factoria call script.eval '{"module":"scripts/rules.js","call":"price","args":["wood",3]}'`
(no scene is needed); prints one line per test, failure messages with expected/actual and
the totals. Exit 1 if a test fails or a test file does not load. Tests simulate every frame but only draw when a
screenshot is taken (`--render-all` draws every frame; much slower with software rendering), `storage.*` is in memory,
and the same commands as `factoria call` (including `fs.*`) are available to scripts via `fa.call(name, args)`.
A test whose `capabilities` option asks for more than `{read, state}` runs only in a trusted project (`factoria trust`,
[Project trust](EXTENDING.md#g5-project-trust)): otherwise the line is `SKIP` with the capabilities it asked for and how to
trust the project, the totals say `N skipped`, and the exit code is not affected (a run where every test was skipped adds a `WARNING: no test ran` line, and `warning` in `--json`, because nothing was checked); in a trusted one the line is followed by
`granted beyond {read, state}: ...` (`--json`: `skipped` on the case and in the report, `grantedCapabilities` per case).
`game.today()` returns the fixed date `2026-01-01` in tests (`--date` changes it for the run, `game.setDate(iso)` per test; it is
reset before each test).
`console.log/warn/error` output of test files and behaviours is shown by default, indented under the test as
`| text` (also with `--log-level warn`); engine info logs stay hidden. With `--json` it is `logs` per case (and a
top-level `logs` for output outside tests).
When several tests fail with the same error (the same message and place), the human output prints the trace once, marks
the others "(same error as ...)"; the sentence about an exception thrown inside the test is printed once per run, right
after the first trace that has it. `--json` keeps the whole message of every case.

## Commands (the tool surface of MCP and the AI agent)

### `factoria dap`
The script debugger as a Debug Adapter Protocol server on stdin/stdout. VS Code starts it for you (the extension that
`factoria setup vscode` installs runs `factoria dap`); you do not run it by hand. The session's launch arguments (`mode`:
`play`, `headless` or `test`, `project`, `scene`, `frames`, `input`, `tests`, `filter`, `stopOnEntry`) come from the
client's `launch` request. stdout carries only protocol; logs go to stderr and to the debug console. Any DAP client can
use it. Guide, launch attributes and limits: [DEBUGGING.md](DEBUGGING.md). For AIs the same facility is the command
`script.trace`.

### `factoria call play.auto [JSON args]`
The game plays itself, headless and fast, with its bot (`scripts/autoplay.js`, `game.autoplay`) or a generic explorer, and the run is written
as a play session under `.factoria/sessions/`. `factoria call --project DIR play.auto '{"seconds":60,"seed":1}'` prints the summary (how it ended, score,
phases, problems, the command that replays the input) and `play.report` reads the session. The arguments (`scene`, `seconds`, `seed`, `speed`, `stuckSeconds`, `bot`,
`screenshots`) and what a run finds: [DEBUGGING.md](DEBUGGING.md#let-the-game-play-itself). It draws its pictures with a graphics device of its
own (the run is a second engine), so the global `--no-graphics` does not switch them off: it only keeps the session that hosts the command off the GPU.
Pass `"screenshots": false` for a run without pictures; a machine without a display (no GPU the engine can use) gives a session without pictures and a note.

### `factoria call <command> ['<json args>'] [options]` / `factoria call --batch '<json array>'`
Runs registered commands on a headless engine and prints the JSON result. Arguments: inline JSON, `@file.json`, or
`-` (stdin). Failures print `error: code: message`, the hint and, when the command returned structured `data`
(e.g. a project tool's `ToolError`), `data: {...}` on stderr, exit 1; `--json` also prints
`{"ok":false,"error":{code,message,hint,data}}` on stdout. Outside a project a scratch
project is used, so `docs.*` and `project.create` work anywhere. Options: `--project DIR`, `--scene S` (start scene),
`--no-scene` (start with an empty world: no scene is loaded and no script of a scene runs; for sessions that only need the commands, as the lightmap bake's helper; refused with `--scene`),
`--seed N`, `--date YYYY-MM-DD` (the date `game.today()` returns, default `2026-01-01`), `--press a,b` (hold actions/keys before the command), `--input replay.json` (input replay applied while
stepping; steps through its last frame unless `--frames-before N` is given), `--frames-before N`, `--no-graphics`,
`--render-all`, `--persist-storage`.

`script.eval` takes `code` (JavaScript, the last expression is the result) or `module` (a project path) with `call` (the name of
an exported function, `"default"` for the default export) and `args` (a JSON array): it imports the module and returns the
function's result, so a pure module (a map generator, a rules table) runs on its own. A wrong `call` or `module` says what
was meant ("did you mean").

**Every `call` starts a new engine**, so `game.step` in one call is not seen by `script.eval` in the next. To run
several commands against the SAME game use `--batch` (or `--batch-file F.json`, `-` = stdin): an array of
`{"command": "...", "args": {...}}` executed in order on one engine. It prints
`{"ok": bool, "results": [{"ok": true, "result": ...} | {"ok": false, "error": {code, message, hint, data?}}]}`, stops at
the first failure (`--keep-going` continues) and exits 1 if any command failed.
```
factoria call scene.list_entities
factoria call scene.spawn '{"name":"Enemy","components":{"Transform":{"position":[100,50,0]}}}'
factoria call scene.import_ascii @level1.json   # ASCII rows + legend -> Tilemap + coins/enemies; "path": "scenes/level1.scene.json" writes that scene FILE and leaves the running game alone
factoria call prefab.save '{"id":"boss","path":"prefabs/boss.prefab.json"}'   # an entity of the start scene (or one spawned earlier in a --batch) -> prefab file
factoria call scene.format '{"check":true}'     # list scene/prefab files not in the canonical layout
factoria call scene.format '{"paths":["scenes"]}'   # rewrite those files/folders; '{"all":true}' = the whole project; with none of paths/all/check it writes nothing and fails
factoria call scene.format '{"check":true,"strict":true}'   # same, but exits non-zero when any file is not canonical (CI)
factoria call game.screenshot '{"path":"/tmp/s.png"}' --frames-before 60
factoria call game.screenshot '{"region":[100,60,48,27],"zoom":8,"path":"/tmp/seam.png"}'   # a part of the view, magnified (sharp up to 4x)
factoria call game.screenshot '{"frames":24,"everyFrames":4,"columns":4,"path":"/tmp/film.png"}'   # a labelled contact sheet of 7 frames
factoria call render.inspect '{"from":[100,90],"to":[220,90],"threshold":20}'   # where the brightness jumps along a line
factoria call render.pick '{"position":[160,90]}'   # what draws that pixel, topmost first
factoria call render.frame_graph '{"profileFrames":8}'   # the last frame's passes with the CPU and (D3D11/OpenGL) GPU time of each; the profiler is on for the call
factoria call render.debug_view '{"view":"depth"}'   # the next screenshot shows the depth prepass ("normals", "ao", "cascades", "motionVectors", "albedo", "material", "overdraw", "cost", "uvDensity", "probeVolumes", "none"; no argument reports the view)
factoria call game.state --scene scenes/level2.scene.json --press move_right --frames-before 30
factoria call --batch '[{"command":"game.step","args":{"frames":30}},{"command":"script.eval","args":{"code":"time.elapsed"}}]'
```
Commands that create or patch entities (`scene.spawn`, `scene.set_component`) fail (exit 1, with a "did you mean"
hint) on unknown component or field names instead of creating a half-built entity.
`scene.set_component` also refuses a number outside the field's range, naming the range. Its `merge` argument reads `fields` as a
JSON merge-patch (RFC 7386) so that `Script.props` can be changed key by key: `factoria call scene.set_component
'{"id":"level","component":"Script","merge":true,"fields":{"props":{"levelIndex":3}}}'` keeps every other prop
(`null` deletes a key). `scene.import_ascii`'s `edits` do the same per edit with `"$merge": true`.
`physics.raycast` takes `mask`, `ignore` and `ignoreTriggers` like `physics.shape_cast`.

### `factoria validator --data-dir DIR (--project DIR | --game-id ID) [--config FILE] [--host ADDR] [--port N] [--json]`
Runs the purchase validator (`platform.serve_validator`) until Ctrl+C or SIGTERM: plain HTTP/1.1 for a TLS terminator in front,
answers signed with the project's key, every grant written to `<data-dir>/grants.jsonl` before the answer. `--project` (default: the
project here) takes the id and the signing key from the key store; `--game-id` takes the key from `FACTORIA_PACK_SIGNING_SEED`
(a server that never sees the project). `--config` is the server's `validator.json`. Everything about it, the limits and what it
stores: [PLATFORM_VALIDATOR.md](platform/PLATFORM_VALIDATOR.md).

### `factoria relay [--host ADDR] [--port N] [--web-port N | --no-web] [--token-env NAME | --token-file FILE] [--origins LIST] [--json]`
Runs a relay (`net.serve_relay`) until Ctrl+C or SIGTERM: rooms by code for games whose host and players cannot reach
each other, over UDP (7778) and WebSocket (7779, plain: put TLS in front for `wss://`). Listens on 127.0.0.1 unless
`--host` says otherwise. Limits: `--max-rooms`, `--max-peers`, `--max-per-address`, `--max-kbytes`, `--idle-seconds`,
`--trusted-proxies`. `FACTORIA_RELAY_TOKEN` is the token when neither flag names one. How to host it:
[NETWORKING_REALTIME.md](NETWORKING_REALTIME.md#a-relay).

### `factoria session [project] [options]`
A JSON-lines loop on ONE engine for AIs without MCP: read one request per stdin line, write one JSON answer per stdout
line. State persists between lines. Same options as `call` (`--scene`, `--no-scene`, `--press`, `--input`, `--frames-before`, ...).
```
$ factoria session
{"ready":true,"project":"/work/game","graphics":true,"frame":0,"commands":46}
> {"command":"game.step","args":{"frames":30}}
{"ok":true,"result":{"frame":30,"time":0.5,"scene":"scenes/main.scene.json",...}}
> {"command":"script.eval","args":{"code":"world.findByTag('player')[0].position"}}
{"ok":true,"result":{"value":[0,0,0]}}
> {"command":"nope"}
{"ok":false,"error":{"code":"unknown_command","message":"Unknown command 'nope'","hint":"Valid: ..."}}
```
A line may also be an array of requests (answered with an array of results). `{"command":"session.quit"}` or EOF
ends the session. Logs go to stderr, so stdout is pure JSON lines.

### `factoria commands [prefix-or-name] [--project DIR] [--json]`
Lists commands by category (`*` = modifies state). With an exact name it prints the description and argument schema.
With an exact name the text also has a `Capabilities:` line (for example `Capabilities: read, state`): the capabilities the
command needs, in camelCase, `none` for a command that needs nothing, or `not declared yet` when the command has not declared
them (its set is then derived from `readOnly`). The generated reference prints the same line on every command page, and
`--json` has `capabilities` and `capabilitiesDeclared` on every command (docs/design/ARCHITECTURE_COMMANDS.md, "Capabilities"; repository only, not in the binary).

### `factoria api [--md|--json|--dts|--schema scene|prefab|project] [--out FILE] [--project DIR]`
Prints the API reference: components, commands, scripting. `--dts` writes the TypeScript declarations; with
`--project` and no `--out` it writes `<project>/types/factoria.d.ts`. `--schema` prints a JSON Schema.

The reference says which version added things: a component or command newer than 0.1.0 has a `Since 0.1.x.` line
under its heading, a field newer than its component ends with `(since 0.1.x)`, `--json` has a `since` key on every
component, field and command, and `--dts` has `@since` in the JSDoc. `Not released yet (on main after 0.1.6)` marks
what is only on the main branch, so a factoria download does not have it. Nothing is printed for what 0.1.0 had; if
your `factoria --version` is older than a mark, that item is missing in your install.

A deprecated component, field, command or script export (it still works and has a replacement, or a reason for none) is
marked the same way: a `Deprecated since 0.30.0 - use `x`. Removed in 0.32.0.` line, `@deprecated` in the typings and a
`deprecated` object in `--json` (also in `factoria commands <name>`); using it logs one warning that names the replacement,
once per process, from a command call, a scene or prefab load, a component patch or a script call (a field a script assigns
through a component view does not warn). It is removed two minor versions
after the one that deprecated it (docs/design/ARCHITECTURE_CORE.md, "Deprecations"; repository only, not in the binary).

The repository keeps the same reference as browsable Markdown: `docs/reference/` (an index plus one page per component
and per command category) and `docs/COMPONENTS.md` (the whole `factoria api --md` text, 1.8 MB; for GitHub readers). The command
`factoria call docs.write_reference '{"out":"docs"}'` regenerates both from the repository root, outside any game project;
the test `api_reference` fails when the committed files differ. Neither is embedded in the binary: AIs get the
same data through `docs.components`, `docs.commands` and `factoria api`.

## MCP

### `factoria mcp [--project DIR] [--scene S] [--date YYYY-MM-DD] [--no-graphics] [--no-hot-reload] [--tools PROFILE]`
Model Context Protocol server on stdio (details: [MCP.md](MCP.md)). Creates a headless engine for the project
(GPU if available, otherwise logic-only: `game_screenshot` then reports why), registers the engine, tooling,
project (`project.create`, `project.templates`, `project.test`) and `ai.*` commands, and serves them. `mcp`, `call`,
`session`, `test` and the editor all register the same command set (`fa::register_project_commands`), so `fs.*`,
`docs.*`, `feedback.*` and `project.validate` work everywhere, including inside tests. Frames are simulated but only
drawn when `game_screenshot` asks (`--render-all` draws every frame); `storage.*` is in memory (`--persist-storage`). Scripts
and `tools/*.js` are watched; clients receive `notifications/tools/list_changed` when the tool set changes.
stdout carries protocol messages only. Without a project it starts with documentation and project-creation
tools so an AI can bootstrap one. `--tools all` (the default) lists every command; `--tools core` lists the core set
plus `tool_load`, `tool_describe` and `tool_call`; `--tools core,anim,physics` adds those groups (command categories
or exact command names) to the list. An unknown group is refused at start with suggestions (MCP.md, "Tool profiles").
```
claude mcp add factoria -- factoria mcp --project .
```

## AI agent

Providers and roles are configured in `~/.factoria/ai.json` ([AI_PROVIDERS.md](AI_PROVIDERS.md)); keys are never printed.

| Command | Purpose |
|---|---|
| `factoria ai doctor [--project DIR] [--json]` | Which CLIs/keys are usable right now, which asset providers make what (`[makes image, voice]`), and which provider each kind of asset is assigned to. In a project (the current folder or a parent, or `--project`) it lists the project's AI settings: the values its file sets, what a file you have not accepted would change, or what is wrong with it |
| `factoria ai providers [--project DIR] [--json]` | Providers and the role mapping of the project (or yours) |
| `factoria ai config [--project DIR] [--json]` | Config path, effective settings (redacted), example file |
| `factoria ai run [project] "<task>" [--provider P] [--role orchestrator\|worker\|fast] [--model M] [--max-turns N] [--max-cost USD] [--no-delegate] [--json]` | Run a task; streams text, tool calls and cost |

`factoria hooks run <hooks/module.js> [--project DIR] [--event NAME] [--timeout S]` runs a JavaScript hook module as a hook
program: the event as JSON on stdin, the module's answer as JSON on stdout ([HOOKS.md](HOOKS.md)). Claude Code starts it for `js` hooks.
Hooks of `beforeCommand` / `afterCommand` also apply to `factoria call` and to every command the CLI runs.

`ai run`, `ai review` and the commands above run in the project given as argument or `--project`, else the one that contains the current
folder, and use its AI settings (`<project>/.factoria/ai/settings.json`; [AI_PROVIDERS.md](ai-providers/AI_PROVIDERS_CONFIG.md#per-project)): `ai run --role artist` in a
project that turned the artist off is refused and says which setting did it. To read or change those settings use the commands
`factoria call ai.settings.get '{"scope":"resolved"}'` and `factoria call ai.settings.set '{"scope":"project","pointer":"/roles/artist/enabled","value":false}'`
(a project change waits until you accept the file in the editor).

`ai run` gives the agent the project's command registry as tools (the `ai.*` commands are hidden from it). Use `-`
as the task to read stdin, `@file` to read it from a file. The transcript is saved in `<project>/.factoria/ai/sessions/`.
Command results containing `"$image": {"path"|"base64", "mimeType"}` are sent to the model as images. A temporary
image (`"temporary": true`, a `game.screenshot` without `path`) is deleted once it has been read.

## Feedback and docs

### `factoria feedback init|add|list|update|check|discard|validate|collect|sharing|share|signin|signout|pull|reject|unreject|keep|quarantine|ban|unban|bans|delete|stats|fixed`
```
factoria feedback add --category physics --severity major --title "No fluid simulation" \
    --missing "There is no liquid solver" --workaround "scripts/water.js" --files scripts/water.js
factoria feedback add --json '{"category":"docs","severity":"minor","title":"...","missing":"...","workaround":"..."}'
factoria feedback list --status open
factoria feedback update games/my-game FB-001 --status fixed-in-engine --engine-issue abc123 [--note TEXT] [--json]
factoria feedback check --title "No fluid simulation" --missing "There is no liquid solver"   # the check `add` runs; exit 1 = the engine has it
factoria feedback check --entries [--reject]    # the open entries that claim something the engine has (--reject closes them as rejected)
factoria feedback update FB-001 --status rejected --reason "Collider2D.oneWay exists (docs.components)"   # rejected needs --reason
factoria feedback discard FB-004                # delete a closed entry (file or archive); ids are never reused
factoria feedback validate
factoria feedback collect games/ examples/ --out roadmap.md      # .json => JSON; --include-closed
factoria feedback add ... --share-title T --share-missing TEXT [--share-suggestion TEXT] [--share-workaround TEXT] --reviewed
factoria feedback sharing [always|ask|never|default] [--project DIR] [--clear]    # a person chooses whether feedback goes to the engine developer (your default, or one project with --project: any folder inside it, the nearest factoria.json is used); no argument = status
factoria feedback share [project] [--preview | --verdicts] [--yes] [--json]   # show what would be sent / send THIS project's outbox items now (--yes confirms only them) / ask the verdicts
factoria feedback signin github                 # optional identity (device flow); `signout` forgets it
```
`sharing`, `share`, `signin` and `signout` send generic, engine-terms-only copies of your feedback (`share`) to the engine
developer. Only you change the mode: no engine command does. See [ENGINE_FEEDBACK.md](ENGINE_FEEDBACK.md), "Sharing with
the engine developer".

`add` first runs the check (does the engine already have what the report says is missing?) and refuses a report that names an existing component, field or command as missing, with what exists and where it is documented (docs/ENGINE_FEEDBACK.md, "The check before filing"); it then merges into a similar open entry (occurrences++). `update [project] <id>` triages an entry: `--status open|fixed-in-engine|wont-fix|duplicate|rejected`, `--reason TEXT` (required for `rejected`: plain text, up to 500 characters), `--engine-issue REF`, `--note TEXT` (appended to `notes`). `collect` groups reports of the same gap across projects even
when the titles differ ("Bug:" prefixes, plurals, stop words and synonyms such as stub/placeholder are ignored; a
short title contained in a longer one counts; same-category or similar-suggestion entries score higher, and a
cluster may span categories). The score of a group is `sum over projects of severity weight x trust x min(occurrences, 3)`
(trust 1 for local and verified, 0.5 for anonymous pulled entries); the report shows installations, verified
installations and occurrences. See [ENGINE_FEEDBACK.md](ENGINE_FEEDBACK.md).

The engine developer's side of feedback sharing (needs `feedback-admin.json` next to `ai.json`, written by
`tools/feedback-server/deploy.sh`; routine in [EXTENDING_FEEDBACK.md](design/EXTENDING_FEEDBACK.md), section F.1; repository only, not in the binary):
```
factoria feedback pull [--out DIR] [--full] [--classify | --no-classify] [--json]
factoria feedback reject <shareId>... --reason TEXT | --file batch.json | --suggested [shareId...] | --quarantined --reason TEXT [--json]
factoria feedback unreject <shareId>... | --file batch.json [--json]
factoria feedback keep [<shareId>...]
factoria feedback quarantine [list | restore <shareId> | clear] [--out DIR]
factoria feedback ban <installKey|reporterKey|shareId> [--install | --reporter] [--purge] [--reason TEXT]
factoria feedback unban <key> [--install | --reporter]
factoria feedback bans
factoria feedback delete <shareId> [--local]
factoria feedback stats
factoria feedback fixed add --category C --title T [--title T2] --version V [--note N] [--file PATH]
factoria feedback fixed list [--file PATH]
```
`pull` downloads the reports shared since the saved cursor into `~/.factoria/feedback-inbox/<installKey>/ENGINE_FEEDBACK.json`
(`%APPDATA%\factoria\feedback-inbox` on Windows; never inside a git checkout unless `--out` is given), merging by
`shareId`. `--full` ignores the cursor and updates the occurrences of reports users sent again (the server keeps them in
place and only raises the count). With a usable `fast` AI role each new report is judged valid, doubtful or junk
(`--no-classify` skips it, `--classify` fails without an AI); junk goes to the quarantine. `ban` needs `--install` or
`--reporter` unless the key is a `shareId` or an inbox folder. `fixed add` records which release fixed a gap in
`feedback/fixed.json`; `feedback update <inbox project> <id> --status fixed-in-engine` prints the matching `fixed add`.
`pull` also runs the check on every new report and lists the ones that claim a gap the engine already has as SUGGESTED rejections,
each with a ready reason. `reject` answers reports with a reason the installation shows to its person (never asks anything; exit 1
when a shareId is not on the server), `unreject` takes it back, `keep` drops a wrong suggestion. The loop is in
[ENGINE_FEEDBACK.md](ENGINE_FEEDBACK.md), "Triage loop".
Server errors (wrong token, rate limit, unreachable, not the feedback server) are explained with what to do.

### `factoria docs [name] | list | read <name> | search <query...>`
The docs embedded in the binary (offline). `factoria docs scripting` prints SCRIPTING.md. Two are generated:
`components` (the component reference) and `licenses` (FactorIA's MIT license and every third-party license inside
the binaries; the downloads ship it as `THIRD_PARTY_NOTICES.txt`).
Docs are embedded with LF line endings whatever the checkout uses, and stdout is LF on Windows too, so
`factoria docs read x > f` and `docs.read` never carry `\r`.

`factoria docs list` prints each doc with a one-sentence summary (`--json`: name, title, summary, `audience`, path, bytes;
`audience` is a list of `gameAi`, `user` and `engineDev`). The `docs.list` command (`factoria call docs.list
'{"audience":"gameAi"}'`) filters by audience. Pick a doc by its summary and read only the section the task needs.

`factoria docs read <name>` prints the whole page (for `> file`); do not use it on a long guide. `--contents` prints only the
page's headings with their line numbers (the `contents` of `docs.read`) and the command that reads one section. With `--heading TITLE` (a section and its subsections;
case-insensitive, an exact title wins, else part of a title), `--start-line N`, `--max-lines N` or `--max-bytes N`
(default 40000, 1000 to 90000; a value out of range is a usage error, never clamped) it runs the `docs.read` command itself,
so a long guide is read by section like over MCP. When the read is cut, stderr gets the exact next call and the page's
contents (headings with line numbers); stdout stays the text. With `--json` stdout is the `docs.read` result instead
(`content`, `startLine`, `endLine`, `totalLines`, `truncated`, `next`, `contents`).
A big doc is split into an entry page (the name you know, with an index of its pages) and pages (`scripting-input`, ...):
a `--heading` that is not in the entry page but is on one of its pages is read from that page, and stderr says
`this section is on page \`scripting-input\``; `--json` then has `page` and `requestedName`. A heading on two pages is an
error that lists both. `--contents` of an entry page also lists its pages (name, title, size), `--json` has them as `pages`, and
`docs list --json` gives a page its `family` (the entry page's name).
Read `ai-guide` this way, never whole: `factoria docs read ai-guide --heading Index`, then `factoria docs read ai-guide --heading "Platformer character"`.

### `factoria version` / `--version`, `factoria help [command]`

## Embedding

`fa::cli::cli_main(args, out, err, in)` (`tools/cli/include/fa/cli/cli.h`) runs the whole CLI in-process; the unit
tests and the editor use it.
