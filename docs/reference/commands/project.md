[Back to the index](../README.md)

# Commands: project

## `checkpoint.create` (modifies state)

Since 0.2.0.

Save a checkpoint: a snapshot of every file of the project that checkpoint.restore can put back.

Capabilities: read, writeProject

Copies the project's files into .factoria/checkpoints (content-addressed: a file that did not change since an earlier checkpoint is not copied again, so the second checkpoint of a project is cheap). Includes scripts, scenes, tests and assets; skips folders starting with '.', node_modules and a top-level build/. Keeps the newest 30 checkpoints. The editor makes one before every AI run (the Revert button of the AI Assistant), so call this yourself only before a risky change the user did not ask the editor to track. Returns {id, label, created (epoch seconds), files, bytes (size of the files), bytesStored (newly copied), filesHashed}. Example: {"label":"before the refactor"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `label` | string | no | A short name shown by checkpoint.list and the editor, e.g. "before the refactor". |

## `checkpoint.diff`

Since 0.2.0.

Show which files changed since a checkpoint (modified, added, deleted).

Capabilities: read

Compares the files now with checkpoint `id`. Returns {modified, added, deleted} (project-relative paths) and counts. Changes nothing. Example: {"id":"20261022-153012-7"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | A checkpoint id from checkpoint.list. |

## `checkpoint.list`

Since 0.2.0.

List the project's checkpoints, newest first.

Capabilities: read

Returns {checkpoints: [{id, label, created (epoch seconds), files, bytes}], limit}. Only the newest `limit` checkpoints are kept.

## `checkpoint.read`

Since 0.4.0.

Read one file as it was at a checkpoint (text inline; a binary as base64 or into a file) without restoring anything.

Capabilities: read

Returns the content `path` (project-relative, forward slashes) had at checkpoint `id`, so you can compare or copy one old file without checkpoint.restore touching the rest of the project. Text (valid UTF-8, no NUL bytes) comes back in `text` when it is at most 262144 bytes. A binary comes back as `base64` when it is at most 262144 bytes. Anything bigger, and any file when you pass `out`, is written to the project-relative path `out` instead (the folders are created, an existing file there is overwritten) and only {path, size, binary, out} is returned. `out` stays inside the project and cannot start with '.' folders or go through '..' (not into .factoria). Errors: an unknown id or a path the checkpoint does not hold fails with a "did you mean". factoria.json is returned with the value of storage.encryptionSecret shown as "(hidden)" and cannot be copied with `out` (checkpoint.restore brings the real file back). Returns {id, path, size, binary, text | base64 | out}. Example: {"id":"20261022-153012-7","path":"scripts/player.js"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | A checkpoint id from checkpoint.list. |
| `path` | string | yes | File to read, relative to the project folder, forward slashes: scripts/player.js. |
| `out` | string | no | Write the file here (project-relative path) instead of returning its content; needed for files over the inline limit. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |

## `checkpoint.restore` (modifies state)

Since 0.2.0.

Put the project's files back as they were at a checkpoint (the user's Revert); ask the user before calling it.

Capabilities: read, writeProject

Writes back the files that were modified or deleted since checkpoint `id` and deletes the files added since (anything the user edited by hand in those files is lost). First it saves an automatic checkpoint "Before restoring <label>" and returns its id as safetyCheckpointId: restoring that one takes this restore back. Files are written through a temp file and a rename, so a crash never leaves half a file. This does NOT reload the scene open in the editor (the editor's Revert button does). With `paths` only those files are put back as the checkpoint had them (a file the checkpoint holds is written back, a file the checkpoint does not hold is deleted) and every other file of the project stays untouched; the same safety checkpoint is made first. A path that is neither in the checkpoint nor in the project fails with a "did you mean" before anything changes; a listed file that already equals the checkpoint is left alone. The configuration of AI tools (.claude/, .codex/, .cursor/, .gemini/, .vscode/, .mcp.json) is neither written back nor deleted: such files that differ are listed in `kept`, and naming one in `paths` fails (managed_path_denied). Returns {modified, added, deleted (what was done), safetyCheckpointId, kept (only when there are)}. Examples: {"id":"20261022-153012-7"}, {"id":"20261022-153012-7","paths":["scripts/player.js"]}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | A checkpoint id from checkpoint.list. |
| `paths` | array | no | Restore only these files (project-relative, forward slashes); the rest of the project is not touched. |

## `devices.deploy` (modifies state)

Since 0.76.0.

Run the game on a phone, an emulator or a simulator, linked to project.live: one call builds the development app, installs it and launches it.

Capabilities: read, writeProject, network, process

Starts project.live when it is off, exports the development app (project.export with live) into build/live, builds it, installs it, gives it the pairing, launches it and waits until it connects. Android (adb): installs with `install -r`, writes the pairing into the app's private folder and sets `adb reverse`, which is set again when the device comes back after a cable is pulled. iOS: a booted simulator, or with lan an iPhone (devicectl; needs a signing team). Returns {device, deviceName, platform, lan, entry (the link, as in devices.list), steps[], warnings[]}.

Only the chosen device is touched: nothing is uninstalled or cleared and no emulator or simulator is started. A first build compiles the engine when there are no prebuilt players, which takes many minutes; `factoria setup android` installs the Android tools. After this, edits reach the running game by themselves (scripts, scenes and assets): deploy again only after a change to factoria.json or native settings, and many commands then take `device` to run in that game. Needs a process that stays alive (the editor, `factoria mcp`, `factoria session`), except with dryRun. Details: docs_read {"name":"live-edits"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `device` | string | no | Which attached device: an adb serial, a UDID or an iOS device's name. Left out: the only one attached. |
| `platform` | string ["android","ios"] | no | Only devices of this platform. Left out: whatever the chosen device is. |
| `headset` | string ["none","quest","pico","androidxr"] | no | Android: the headset the development app is made for, as `headset` of project.export; none = the phone app. Left out: export.android.headset of factoria.json. An iOS device ignores it. |
| `lan` | boolean | no | The device reaches this computer over the network. An iPhone needs it; an Android device without it uses the cable. true needs the publish capability. Default false. |
| `dryRun` | boolean | no | Check what the export checks and return the steps, without asking any device for anything (needs platform). Default false. |

## `devices.list`

Since 0.76.0.

The devices linked to project.live, what each one last applied and its script errors.

Capabilities: read

Returns {running, devices[{id, name, platform, scene, state ("upToDate" or "sending"), lastResult {seq, files, scene ("patched", "reloaded" or ""), reason, entities {spawned, changed, destroyed}, notes[]}, scriptErrors[{file, line, column, message, seq (the last batch the game had applied when it happened)}]}], notSent[{path, reason}] (assets a linked device does not get: over 128 MB, or an app older than this link), restartNeeded (factoria.json changed), problems[] (files that were not sent or not taken, and why)}. Without a running server it returns {running:false, devices:[]}. A device started by devices.deploy also has ref (its id there). attached[{id, name, platform, kind ("device", "emulator" or "simulator"), state ("ready", "unauthorized", "offline", "noPermissions" or "unpaired")}] lists the Android devices and emulators (adb), booted iOS simulators and iPhones (xcrun) that are attached and not linked, and attachedProblems[] a missing adb and the queries that failed; a caller without the process capability gets neither. The command does not wait for adb and xcrun: they are asked on a thread of their own and the answer is kept 5 s. The first call says attachedPending: true with an empty list, and a list older than 5 s comes with attachedAgeSeconds while a new one is asked: call again a moment later.

## `perf.baseline` (modifies state)

Since 0.2.0.

Measure the game and write or refresh THIS runner's entry in its performance budget file (perf.json).

Capabilities: read, writeProject

Measures like perf.measure (3 runs, median) and stores the result under runners.<runner> of the budget file, keeping the other runners' entries, the run settings and any "tolerance" already there. Run it once per kind of machine you want checked (the runner id is os-compiler-renderer, e.g. windows-msvc-d3d11-warp, linux-gcc-llvmpipe, macos-clang-metal-paravirtual; a Debug build adds -debug), and again when the game got heavier ON PURPOSE. A game sets its own budget the same way: `factoria call perf.baseline` writes <project>/perf.json, commit it, and `factoria call perf.check` (in CI it fails past the tolerance) checks it. Example: {"frames":300,"input":"replays/play.json"}.

File: {format:"factoria.perf/1", frames, scene?, input?, tolerance?: {cpuMedian:1.0 (warn ratio over the baseline; cpuAvg is its old name), cpuP95:1.5, cpuFail:5.0 (fail ratio of both), cpuFailSlackMs:10, memory:0.1, memoryFail:0.5, memoryFailSlackMB:32, drawCalls:0, entities:0, triangles:0, lights:0 (counters: exact), textureMB:0.1, startup:2.0, cpuSlackMs:1, memorySlackMB:8, textureSlackMB:1, startupSlackMs:500, countSlack:0}, budgets?: {maxTriangles, maxLights, maxTextureMB, maxTextureWantedMB, maxDrawCalls, maxEntities, maxStartupMs} (absolute caps, see perf.check; maxTextureWantedMB caps textureWantedMB, measured only with texture streaming; maxStartupMs is the `perf.startup` budget), runners: {<id>: sample}}. A sample may hold "provisional": true (an estimate: only the counters are enforced; the entry perf.baseline writes never has it). A warn limit is max(baseline*(1+ratio), baseline+slack), a fail limit max(baseline*(1+failRatio), baseline+failSlack). `tolerance` here sets the file's tolerances. Returns {file, runner, sample, created}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `file` | string | no | Budget file, project-relative and inside the project (an absolute path only from the command line). Default "perf.json". Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `frames` | integer | no | Frames per run; stored in the file (default: the file's value, else 300). |
| `scene` | string | no | Start scene; stored in the file. |
| `input` | string | no | Project-relative input replay; stored in the file. |
| `repeats` | integer | no | Runs to take the median of. Default 3. |
| `tolerance` | object | no | Tolerances to store in the file: cpuMedian, cpuP95, cpuFail, memory, memoryFail, drawCalls, entities, triangles, lights, textureMB, startup (ratios), cpuSlackMs, cpuFailSlackMs, memorySlackMB, memoryFailSlackMB, textureSlackMB, startupSlackMs, countSlack. |

## `perf.check`

Since 0.2.0.

Measure the game and fail when it costs more than its performance budget (perf.json) allows on this runner.

Capabilities: read

Measures with the settings of the budget file (frames, scene, input) and compares with runners.<this runner> of the file (see perf.baseline for the format and the tolerances). The counters (draw calls, entities; triangles and lights when the baseline has them) are exact: one more than the baseline FAILS always (fewer passes). The median and p95 frame time and the peak memory have a wide band: past a warn limit the status is "warn" and the message says so, and only past the fail limit (about 6x for a time, +50% for memory, each with an absolute floor) does it FAIL, so a baseline is never refreshed to pass (docs/PERFORMANCE.md, "The band"). The average and the maximum are not gated; the message names the slowest frames. An entry with "provisional": true enforces only the counters. Texture memory fails past +10% and 1 MB. Example: {} or {"file":"perf.json"}.

The file's "budgets" object ({maxTriangles, maxLights, maxTextureMB, maxTextureWantedMB, maxDrawCalls, maxEntities, maxStartupMs}) or the `budgets` argument sets absolute caps that fail whatever the baseline says, also on a runner with no baseline. maxStartupMs is the `perf.startup` budget: the most CPU milliseconds the game may take from reading its files to its first frame (startupMs of the sample); the templates ship one with a wide margin, and the message tells how to bring start-up down. A time (cpuMsMedian, cpuMsP95, startupMs, maxStartupMs) past its fail limit FAILS when the CI environment variable is set; elsewhere it only WARNS (status "warn"), because a developer machine can be busy. A time past its fail limit is measured up to twice more (the best time of each metric counts) before it fails. A runner with no entry passes with status "no_baseline" and returns `baselineEntry`: the exact JSON to add under "runners" (or run perf.baseline here); with requireBaseline it fails instead (error `perf_no_baseline`, same data). Returns {runner, status: pass|warn|no_baseline, file, sample, rows: [{metric, measured, baseline, limit (where it fails), warnLimit?, warned?, exceeded}], message, provisional?, baselineEntry?}; a failure is an error `perf_budget_exceeded` with the same data.

| Argument | Type | Required | Description |
|---|---|---|---|
| `file` | string | no | Budget file, project-relative (or absolute). Default "perf.json". Path the command reads. |
| `strictTime` | boolean | no | Make a time over its limit fail even outside CI (default: only in CI). |
| `requireBaseline` | boolean | no | Fail when this runner has no entry in the file, so a CI job cannot pass without checking anything. Default false. |
| `budgets` | object | no | Absolute caps that fail whatever the baseline says (they replace the same keys of the file's "budgets"): maxTriangles, maxLights, maxTextureMB, maxTextureWantedMB, maxDrawCalls, maxEntities, maxStartupMs. |

## `perf.measure`

Since 0.2.0.

Run the game headless for N frames and report its cost: CPU time per frame, peak memory, draw calls, entities, triangles, lights, texture memory.

Capabilities: read

Runs the project in a second headless engine inside this process, drawing every frame with the GPU renderer when there is one (graphics "none" otherwise: draw calls are 0), and returns {runner, sample: {frames, cpuMsAvg, cpuMsMedian, cpuMsP95, cpuMsMax (process CPU per frame; perf.check gates the median and the p95, the rest is reported), slowestFrames ([{frame, ms}], the five slowest frames of the run, slowest first: a spike is named here), peakMemoryMB (peak resident memory of the process), drawCalls, entities, triangles (of the main pass), lights (3D lights of the main pass plus Light2D lights of the same frame), textureMB (GPU texture memory and decal CPU copies), audioDecodedMB (decoded audio, read every 8th frame) and musicMB (the music alone, every frame; neither gated), all max over the run, startupMs (CPU milliseconds from reading the game's files to its first frame: scenes, scripts, textures, shaders), graphics}}. `runner` is the id of this machine's and build's kind (os-compiler-renderer, plus -debug for a Debug build, e.g. linux-gcc-llvmpipe) that budget files key their baselines by. `input` is an input replay (like `factoria run --input`) to reach the heavy part of the game. Peak memory is the whole process's, so measure with the same host every time (`factoria call --no-graphics perf.measure`). Example: {"frames":300}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `frames` | integer | no | How many frames to run (fixed step). Default 300. |
| `scene` | string | no | Start scene (default: the project's mainScene). |
| `input` | string | no | Project-relative input replay JSON applied during the run. |
| `repeats` | integer | no | Run this many times; time metrics are the median, memory/draw calls/entities the max. Default 1. |

## `perf.profile`

Since 0.2.0.

Run the game headless with the profiler on and report where the time goes: per engine system, per script behaviour class, GPU time, memory.

Capabilities: read

Use it when the game is slow and you need to know WHY (perf.measure only says how slow). Runs the project like perf.measure (drawing every frame with the GPU renderer when there is one) with the profiler on and returns {runner, graphics, profile}. profile = {frames, clock:"wall", frameMs:{avg,p95,max} (engine time of a frame), systems: {platform, physics, scriptsFixedUpdate, animation, scriptsEvents, ui, scriptsUpdate, audio, scriptsLateUpdate, localization, render, endOfFrame: {avgMs, p95Ms, maxMs}}, behaviours: [{class, path, avgMs (per frame, counting the frames it did not run), maxMs, callsPerFrame}] slowest first (every per-behaviour callback counts: onStart, onUpdate, onFixedUpdate, onLateUpdate, collision/trigger handlers, onEvent; timers, world.on handlers and promise jobs are the bucket "(timers, events and promises)"), gpu: {avgMs, p95Ms, maxMs, samples, reason} (milliseconds the GPU took to draw the world; null with a `reason` where the graphics backend has no timer queries: Metal, GLES3, WebGL2, or no GPU), memory: {start, end, peak: {processMB, jsHeapMB, textureMB, geometryCacheMB, audioDecodedMB, musicMB, entities}}}. Example: {"frames":300,"input":"replays/play.json"}.

profile also has zones: [{name, avgMs, maxMs, callsPerFrame}], the 30 slowest named stretches inside a system: each pass of the renderer's frame graph, named `<job>/<pass>` like `camera:0/bloom-bright` (its CPU time; render.frame_graph shows every pass with its GPU time too). Times are wall-clock milliseconds and vary a little from run to run: compare the ORDER and the big gaps, not the decimals. A system's time includes the behaviours it runs (scriptsUpdate holds every onUpdate). `warmup` frames (default 30) run first and are not counted, because the first frames load assets. Use `input` (an input replay) to reach the heavy part of the game. The profiler only measures: game.state, replays and saves are identical with it on. The editor's play sessions record the same section in play.report, and Panels > Performance shows it live. profile also has overBudget: [{name:"scripts", limitMs, frames, maxMs}], the frames of the run whose script time went over runtime.scriptFrameBudgetMs (default 8 ms, set per platform in factoria.json; frames that load a scene are not counted; [] when none). With the profiler off the same frames only log one warning in the category `script.budget` (at most every 5 s of game time), which game.logs and play.report list but game.state leaves out.

| Argument | Type | Required | Description |
|---|---|---|---|
| `frames` | integer | no | How many frames to profile (fixed step), after the warm-up. Default 300. |
| `warmup` | integer | no | Frames to run first and leave out of the numbers (assets load, caches fill). Default 30. |
| `scene` | string | no | Start scene (default: the project's mainScene). |
| `input` | string | no | Project-relative input replay JSON applied during the run. |

## `player.run_ios_sim` (modifies state)

Since 0.3.0.

Play an input replay on the iOS player in the iOS Simulator (an iPhone or an iPad), turn the screen and take a screenshot.

Capabilities: read, writeProject, process

Needs a Mac with Xcode. `xcrun simctl` can neither tap nor rotate, so the player takes both itself: this command boots a simulator, installs `app` (the Simulator build of the player, ./build_ios.sh --simulator in the iOS export folder), launches it with the environment variables FA_INPUT_REPLAY (the replay `input.record` writes, the one `factoria run --input` plays) and FA_ORIENTATION (portrait or landscape; iOS refuses an orientation the Info.plist does not allow), waits for the player's "player: replay done after N frames" line (without `input`: for its 60-frame run marker), waits `settleMilliseconds` more, writes a PNG of the simulator's screen when `screenshot` is given and terminates the app. Example: {"app":"build/export/my-game-ios/build/Debug-iphonesimulator/factoria_player.app","input":"replays/play.json","device":"iPad Pro 13-inch","orientation":"landscape","screenshot":"build/ipad.png"}.

The replay is applied by frame number to the window's frames at their real duration (not the fixed step of a headless run): presses and releases play as recorded, but a game that moves by dt may end up elsewhere than in the recording, so check what it leaves with the screenshot and the `console`. Returns {device, deviceName, bundleId, replayFrames, finished, orientationRequested, screenshot, errors[], console[] (the last 80 lines), nextSteps[], ok}; it is an error (with the end of the console in its message) when the replay does not end in `seconds` or the player logged an error. dryRun returns the simctl commands and runs nothing (any host).

| Argument | Type | Required | Description |
|---|---|---|---|
| `app` | string | yes | The player built for the iOS Simulator: a factoria_player.app folder (project-relative or absolute). Path the command reads. |
| `input` | string | no | An input replay JSON ({"frames":{"0":{"press":["jump"]}}}), project-relative, absolute or relative to the current folder. Without it the player just runs. Path the command reads. |
| `orientation` | string ["portrait","landscape"] | no | Turn the screen to this orientation about a second after the start. |
| `device` | string | no | The simulator: a UDID or a name or part of one ("iPad Pro 13-inch"). Default: a booted iPhone, else the first iPhone of the newest iOS runtime. |
| `bundleId` | string | no | The app's bundle id. Default: read from the app's Info.plist. |
| `screenshot` | string | no | Write a PNG of the simulator's screen here when the replay is done (project-relative and inside the project; an absolute path only from the command line). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `seconds` | integer | no | How long to wait for the replay to finish. Default 90. |
| `settleMilliseconds` | integer | no | Wait this long after the last replay frame before the screenshot. Default 1500. |
| `dryRun` | boolean | no | Return the simctl commands and run nothing. Default false. |

## `project.add_menu_kit` (modifies state)

Since 0.3.0.

Copy the menu kit (main menu, options, pause, loading screen, ...) into the game and merge its strings into the locales.

Capabilities: read, writeProject

The menu kit of docs/MENUS.md (templates/menus/ in the FactorIA install): `parts` picks what to copy, the files go to the same paths in the game (scripts/, scenes/, prefabs/ui/, tests/recipe.test.js) and the kit's strings are merged into locales/<language>.json for every language of factoria.json "localization" (added when the game has none). Scenes and prefabs are written in the canonical layout of scene.format. Parts that others need come along (the main menu needs core, options and credits) and are listed in `requiredBy`. The shop, ageGate and analyticsConsent parts are optional for the main menu: its Shop button, shop panel, age gate call and analytics question call are written only when those parts are added (all parts by default). A kit file the game already has and has changed is NOT touched unless `overwrite` is true: it is listed in `skipped`; a file that is the same is listed in `unchanged`, so running the command twice changes nothing. String keys the game already has are never replaced, with or without `overwrite`; only missing ones are added. Examples: {} (all parts), {"parts":["pause"]}, {"parts":["main-menu","loading"],"overwrite":true}.

A language the kit has no texts for gets the English ones. The "pause" part also adds the input action "pause" to factoria.json when it is missing. Returns {parts[], requiredBy{}, added[], unchanged[], overwritten[], skipped[{file,reason}], locales[{file,created,merged[],skipped[]}], settings[], nextSteps[]}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `parts` | array | no | Which parts to add; default all. Parts and what they copy: core: Shared by every menu: the player's settings saved in storage (scripts/settings.js), the stack of panels that open over each other (scripts/ui/menu_stack.js), read-aloud for focused widgets (scripts/ui/read_aloud.js) and the menu.* strings.; options: The options panel: video, a colour filter, a graphics tab (quality of the screen effects, bloom, grain, vignette, chromatic aberration, outlines, HDR output, and a second page with the graphics preset, the upscaler mode and quality, the render scale, the sharpness and the dynamic resolution, and a third page with the low-latency mode, a fourth with the frame generation, a fifth with ray tracing and a sixth with the retro display: screen mode, scanline and curvature strength, pixel scaling and filter, the game's palette, each row only where this renderer can draw it), audio per bus, controls (rebinding every action of the game) and language, saved between runs (prefabs/ui/options.prefab.json, scripts/ui/options.js). The textSpeed part adds a dialogue "Text speed" row to the audio tab; addOptionsRow() of scripts/ui/options.js adds a row of the game to any tab.; textSpeed: A "Text speed" row in the options panel's audio tab (slow, normal, fast, instant), saved as settings.textSpeed in characters per second; the game's dialogue box reveals a line with Text.visibleCharacters = revealedCharacters(seconds) (scripts/settings.js). Without this part the options prefab has no such row (all parts by default).; credits: The credits panel that lists the software inside the runtime (scripts/ui/credits.js).; shop: The shop panel for in-app purchases (scripts/ui/shop.js) and the behaviour that pauses a level while the store's overlay is open (scripts/store_events.js). Needs the products in factoria.json "platform" (docs/PLATFORM.md).; ageGate: The age gate for a game whose ads reach children and adults (factoria.json platform.ads.audience "mixed"): a neutral birth-year screen (prefabs/ui/age_gate.prefab.json, scripts/ui/age_gate.js) that tells the ad network whether the player is under the age of consent with platform.ads.setUnderAge(). The main menu, when added too, opens it once, before any ad; its tests/age_gate.test.js checks it.; analyticsConsent: The analytics question for a game whose factoria.json has an "analytics" section (docs/ANALYTICS.md): a short screen (prefabs/ui/analytics_consent.prefab.json, scripts/ui/analytics_consent.js) that asks once whether the game may count anonymous usage, and gives the answer to analytics.setConsent(). Nothing is sent before it. The main menu, when added too, opens it on its first run; the Options switch (options part) changes the answer later. tests/analytics_consent.test.js checks it.; main-menu: The title screen: scenes/menu.scene.json (Play, Options, Credits, Quit, with the options and credits panels in it), scripts/main_menu.js, and tests/recipe.test.js, the kit's test, which drives the menu with a gamepad only. Needs core, options and credits. The Shop button and panel, the line that opens the age gate and the line that opens the analytics question are written only when the shop, ageGate and analyticsConsent parts are added too (all parts by default).; pause: The pause menu (prefabs/ui/pause.prefab.json, scripts/pause_menu.js): Resume, Options, Main menu. Put one entity with scripts/pause_menu.js in every level; adds the "pause" action to factoria.json when the game has none.; loading: The loading screen (scenes/loading.scene.json, scripts/loading.js): the main menu's Play button goes through it to the first level, which it loads in the background (scene.load with {async: true}) while it shows the real progress.; keyboard: The on-screen keyboard for a player without a physical one (prefabs/ui/keyboard.prefab.json, scripts/ui/keyboard.js): put one entity with the script in every scene that has a TextField.; slots: Save slots (scripts/slots.js, scripts/ui/slot_screen.js, prefabs/ui/slots.prefab.json, prefabs/ui/slot_dialog.prefab.json, tests/slots.test.js): five named slots and an autosave in storage, each a record with a counter, name, chapter, play time, picture and the game's data, the cloud merge by counter, and the save / load screen with a dialog that names a save (the on-screen keyboard opens for a gamepad player). Needs core and keyboard. The game supplies what is saved and how a slot is loaded: docs/MENUS.md, "Save slots".; dialogue: Subtitles for spoken lines and hints: say(key, {sound, speaker}) in scripts/dialogue.js, drawn by a Captions entity. Its strings are the example lines captions.* (replace them with the game's own).; dialogueBox: The dialogue box for a conversation run by a DialogueRunner (scripts/ui/dialogue_box.js, prefabs/ui/dialogue_box.prefab.json, tests/dialogue_box.test.js): put one entity with the script in every scene that has conversations. It shows the speaker and the line with a typewriter at the player's text speed (all at once when the speed is 0 or reduce motion is on), the first press of Continue completes the line and the second advances, the choices are buttons with the arrows, pad and touch (a disabled one shows its reason, a list in which every option is disabled says so, and a list taller than the screen scrolls), the line's voice clip plays and stops when the player moves on, the line is read aloud with the read-aloud option, and the box closes on dialogue.ended (a conversation that ended with an error shows its message until Continue is pressed). Needs core. tests/dialogue_box.test.js checks it.; card: A choice card for events, stories and decisions (scripts/ui/card.js, prefabs/ui/card.prefab.json): a modal panel (Panel.modal) with a title, a wrapped body, choice buttons that each have a detail line, a choice greyed out with its reason, a result stage with Continue, and an option to hold the game clock (game.paused) while it is open. The mouse, the arrows and the pad reach only the card. tests/card.test.js checks it.; cameraRig: The strategy camera for a management or strategy game (scripts/camera_rig.js): put the script on the orthographic camera. Drag pan, keys, screen-edge pan, wheel zoom towards the cursor between zoomMin and zoomMax, and a limit from the bounds() of an entity; it ignores the wheel and drags over the UI. Adds the input actions camera_drag, camera_left, camera_right, camera_up, camera_down, camera_zoom_in and camera_zoom_out to factoria.json when the game has none of that name. tests/camera_rig.test.js checks it. |
| `overwrite` | boolean | no | Replace a kit file the game has changed (a file that is the same is left alone). Without it that file is left as it is and listed in `skipped`. String keys the game has are never replaced. Default false. |

## `project.create` (modifies state)

Create a new game project from a template.

Capabilities: read, writeProject

Creates `dir` (relative to the server's working directory unless absolute) with factoria.json, a scene, scripts, a test, AGENTS.md, ENGINE_FEEDBACK.json and the real types/factoria.d.ts. Afterwards start `factoria mcp --project <dir>` to work on it. With `example` instead of `template` the project is a copy of an example game of the installed version (project.examples lists them): its zip is downloaded from the GitHub release (needs the network capability and the internet the first time; it is kept in FactorIA's cache folder), checked against the release's size and SHA-256, and unpacked into a hidden folder that is renamed to `dir` at the end, so a failure leaves nothing. Examples: {"dir":"my-game","template":"2d-platformer","name":"My Game"} and {"dir":"block-push","example":"block-push"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `dir` | string | yes | Target folder (created; must be empty or new). With a project open, a caller that may not write anywhere (an agent, an MCP client) gives a folder inside the project, relative to it; the command line may name any folder. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `template` | string | no | 2d-empty, 2d-platformer, 3d-empty, 3d-racing, retro-2d, retro-3d, diorama or xr-room (see project.templates). Default 2d-empty; not together with `example`. |
| `example` | string | no | Start from this example game of the installed version instead of a template (names: project.examples). Downloads it the first time. Not together with `template`. |
| `name` | string | no | Display name (default: folder name; an example keeps its own unless given). |
| `id` | string | no | Reverse-DNS id, e.g. com.example.mygame (an example keeps its own unless given). |

## `project.create_storage_secret` (modifies state)

Since 0.30.0.

Create the random secret that makes storage.set(..., {encrypt: true}) work, in factoria.json.

Capabilities: read, state, writeProject

Writes "storage": {"encryptionSecret": <64 random hex characters>} into factoria.json, once. Save encryption (storage.set(key, value, {encrypt: true}), the Slots kit's `encrypt` option) derives one key per storage key from it, so run this before the game's first encrypted save and keep the secret for the life of the game: saves written with another secret cannot be opened (they are set aside as damaged files). A project that already has one is left alone (`created: false`) unless `replace` is true, which makes every encrypted save written so far unreadable. The secret is never returned or logged; it ships with the exported game (a protected release export moves it to the player binary's slot), so encryption is tamper-evidence, not secrecy from a determined player (docs/scripting/SCRIPTING_UI_SCENES.md, "Encrypted saves"). The file is written back in the engine's own layout (2-space indent, one array element per line, a trailing newline; key order and values are kept), so a factoria.json formatted by hand shows more changed lines than the new "storage" section. If the file cannot be replaced (read-only, or open in another program: Windows refuses to replace an open file) the command fails with `write_failed` and changes nothing: close the program and run it again. Commit factoria.json. Result: {created, replaced, file}. Example: project.create_storage_secret {}

| Argument | Type | Required | Description |
|---|---|---|---|
| `replace` | boolean | no | Make a new secret even when the project has one. Every save written with {encrypt: true} so far stops opening: use it only when the secret leaked and the saves can be lost. Default false. |

## `project.credits` (modifies state)

Since 0.61.0.

List the game's credit lines (assets by author, AI-made assets, engine software); write data/credits.json.

Capabilities: read, writeProject

Reads the provenance records of assets.json for the files of the project and returns the credit lines grouped by author (the attribution text when a record has one, else a line built from author, licence and source), the AI-made assets as a group of their own (provider and model, with counts), and the software inside the engine runtime. With `write` it also writes data/credits.json, which the menu kit's credits screen shows (docs/MENUS.md). Run it again after the assets change. Example: {"write":true}.

Result: {format "factoria.credits/1", groups[{title, kind "author"|"ai", lines[], assets[]}], software[{name, license, url, usedFor}], noticesFile, uncredited (assets with nothing to credit), written (the path, with `write`), text (with format "text"), noticeText (with `includeNoticeTexts`: the full licence texts of FACTORIA_NOTICES.txt)}. Assets that need a credit but have no author or attribution are listed by assets.check_licenses.

| Argument | Type | Required | Description |
|---|---|---|---|
| `write` | boolean | no | Write data/credits.json (the file the menu kit's credits screen reads). Default false. |
| `format` | string ["json","text"] | no | text adds `text`, the lines as plain text to paste anywhere. Default "json". |
| `includeNoticeTexts` | boolean | no | Add `noticeText`: the full licence texts of the engine's third-party software (large). Default false. |

## `project.examples` (modifies state)

Since 0.30.0.

List the example games of the installed FactorIA version: what each shows and the docs to read first.

Capabilities: read, network

The download of FactorIA carries no example games; every release publishes them as assets. This downloads examples-manifest.json of the release of the INSTALLED version (a few KB), keeps a copy in <FACTORIA_HOME or ~/.factoria>/cache/examples/<version>/ and returns, per example, `name`, `title`, `shows` (what it shows), `readFirst` (docs to read before opening it: `docs.read` them), `size` (bytes to download) and `downloaded` (its zip is already in the cache). `stale` is true, and `staleReason` says why, when the network failed and the copy of an earlier call is returned: the list may then be older than the release. With no network and no copy it fails and says what to do. Create a project from one with project.create {example}. Example: {}.

## `project.export` (modifies state)

Since 0.1.2.

Package the game for a platform: a desktop bundle, an Android APK/AAB, an iOS project, or a web page (HTML5).

Capabilities: read, writeProject, network, process

Validates the project and writes a fresh <out>/<game-slug>-<platform>/ folder, replaced on every call but only when it is empty or an earlier export wrote it; any other existing folder of that name is an error that says how to proceed, never deleted. The project itself is not modified, except that a layered image document (*.image.json) whose PNG is missing or stale is baked first. linux/windows/macos: the game plus the factoria_player runtime next to the running factoria binary, so exporting for another OS than this machine's fails with a hint. android: a Gradle project that is then BUILT with its own wrapper (needs a JDK 17+ and the Android SDK, found automatically; the first build takes minutes): `format` "apk" (default) or "aab" leaves <slug>[-debug].apk/.aab, reported as `artifact`; "gradle" only writes the project. ios: the game plus an Xcode/CMake project. web: a folder with index.html, the player and game.pak, and a zip. `release` builds the release variant (android: signed with export.android.signing), `dryRun` true checks everything and writes nothing. Examples: {"platform":"windows","release":true}, {"platform":"android","format":"aab","release":true}.

`singleFile` true (web) writes one html page; `platform` "playable" writes a playable ad for an ad network (`network`, `storeUrl`, `endCard`...: docs_read {"name":"exporting"}, "Playable ads"); the first Android build needs network. Every export leaves a .factoria-export file at the top of its folder, which is how a later call knows it may replace it; the image documents are described in docs/IMAGES.md. Checked first: factoria.json, the name, mainScene, the reverse-DNS id, the icon and the export settings. android: the first build downloads Gradle and the Android Gradle plugin; "aab" is the Google Play bundle, and "gradle" only writes the project and builds nothing. `release` builds the release variant (signed with export.android.signing; without a keystore it is an error unless `allowDebugKey` is true); on linux, windows and macos it packs the whole game into one archive, game.pak, next to the executable (no game/ folder; the pack is marked release, so the player runs only it and ignores a game/ folder, a project argument and --scene; no loose scripts: they become bytecode unless export.scriptBytecode is false; each file compressed with its type's codec, export.pack.codecs overrides it per extension; the files in the order play sessions first read them unless export.pack.useLoadOrder is false) and reports it as `pack` with the packed paths in `packed` and `packStats` {bytes, fileBytes, codecs: [{codec, files, bytes, storedBytes}], order: "firstUse"|"path", orderedFiles}. A release export of a desktop game, a web page, an android app or an ios app also SIGNS the pack, and encrypts it when factoria.json export.protect.encrypt is true (export.protect.sign false turns the signature off): the pack's key and the public key of its signature go into the exported player, which refuses a pack that was changed or is signed by anyone else; the keys are the project's (project.keys; made in the key store the first time, or FACTORIA_PACK_KEY / FACTORIA_PACK_SIGNING_SEED from the environment) and `protect` {encrypted, signed, keyId, keysCreated, loadCost, directStorage, storageSecretInPlayer} reports it; when the project has a storage secret (storage.encryptionSecret, 128 bytes at most) a protected release export also writes it into the player slot and leaves it out of the pack's factoria.json, which is then rewritten (key order and spacing differ from the project's file; storageSecretInPlayer true). A development export (no `release`) never encrypts or signs. An android release export protects the game as a desktop one does: game.pak goes (uncompressed) into the APK's assets in place of loose game files and the keys go into libfactoria_player.so of every ABI before Gradle signs the APK (a source build does it with a Gradle task that runs project.protect_player). An ios release export puts game.pak in the app instead of the game/ folder: the keys go to the build of the app as player_slot.bin, which a build phase writes into the linked player before Xcode signs it. Code-sign the player AFTER the export (it carries the keys). Those scripts have no line tables unless export.scriptDebugInfo is true, so the export (desktop release and web) also writes <out>/<slug>-<platform>.scriptmap.json NEXT TO the export folder (never inside the pack or the zip), reported as `scriptMap`: keep it, never ship it, and give it to `script.symbolicate` with a stack trace from a player's log (on the web, the browser's developer console). ios: the game plus an Xcode/CMake project and build_ios.sh. Android and iOS have a mode, reported as `mode`: "prebuilt" (the engine is the ready-made player in the mobile/ folder next to the factoria binary of the FactorIA download: no engine source, and for Android no NDK or CMake) or "source" (the engine is compiled from a source checkout, chosen by $FACTORIA_ENGINE_DIR or when factoria runs from a development build); with no players and no checkout the error says what to do. A failed Gradle build is an error that quotes what went wrong and where the log is (<out>/<slug>-android/build.log, <slug>-android-<headset>/build.log for a headset); the Gradle project stays on disk. linux with `format` "appimage" also builds the whole game as one <out>/<slug>-linux/<slug>-x86_64.AppImage (reported as `artifact`; needs Linux x86_64 or WSL and the tools of `setup.install` component appimage; the folder export stays). web: <slug>-web/ holds index.html (the loading page), factoria_player.js and factoria_player.wasm (the Emscripten player, found with `player`, else next to the factoria binary in web/, else installed by `setup.install` component players with platforms ["web"], else a web build of the engine source) and game.pak (the whole game, scripts as bytecode, always, whatever `release` says; with export.web allowedHosts or frameAncestors set the folder and the zip also hold _headers and vercel.json, the frame-ancestors header for Netlify, Cloudflare Pages and Vercel, but not with singleFile), and <out>/<slug>-web.zip next to the folder holds the same with index.html at its root: upload it to itch.io as an HTML5 game (`artifact`, format "zip"; `mode` says where the player came from: explicit, package, installed or build). windows with `format` "msix" (or export.windows.format) also writes <out>/<slug>-windows.msix next to the folder, the package of the Microsoft Store, from any computer (reported as `artifact`, format "msix"; identity in export.windows.msix; sign it with `sign.windows`, upload it with `publish.microsoft`). A browser needs the folder served over http, not opened as a file (nextSteps has the command; `project.serve_web` serves it for you, also to a phone), unless you pass singleFile: true, which writes <slug>-web/<slug>.html as ONE page with everything inlined that opens from a double click (`artifact`, format "html"; no zip; size limit singleFileMaxMb, default 64). macOS: sign and notarize the exported app with `sign.macos`. Every export also writes FACTORIA_NOTICES.txt, the licenses of the engine code inside the game, where it ships with it (`notices`). The built-in fonts that are files (builtin:serif, builtin:hand, builtin:blackletter, builtin:display) are copied to builtin-fonts/ only when a scene, prefab, script, data file or factoria.json names them in full, with their licenses in the notices (`builtinFonts` in the result). Returns {outputDir, mode (android/ios/web), format and artifact (android, web), pack (web too), notices, files[], nextSteps[], warnings[], secretScan{findings[]}}; before writing anything every export scans what it ships for secrets (keys, tokens, keystores, .env files: an ERROR with `release`, a warning otherwise) and for source art (.psd, .blend, .flp ...: a warning); each finding names the file, line and rule and gives the export.exclude line or the export.secretScan.allow entry that fixes it (docs/exporting/EXPORTING_CONTENTS.md, "Nothing private in the pack"). nextSteps lists what to do next (e.g. the adb install command). dryRun: true runs every check and writes nothing (no Gradle either): it returns {platform, outputDir (the folder an export would replace), mode, format, artifact (the file a build would write) and toolchain (android: the JDK and SDK found and where from), player (desktop), warnings[]} or the error the export would give (e.g. no JDK installed). Details: docs_read {"name":"exporting"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `platform` | string | no | linux, windows, macos, android, ios, visionos, web or playable (aliases win, mac, osx, html5, xros, visionpro, playable-ad, ad also work). visionos (Apple Vision Pro): the game plus build_visionos.sh, an Xcode project compiled from a FactorIA source checkout (there are no prebuilt players): an immersive space for a game with xr.start, a window otherwise; export.visionos.immersion, and export.ios for signing and the icon (docs/EXPORTING.md, Apple Vision Pro). playable: a playable ad for an ad network: ONE html page (a zip with index.html for network google or tiktok) with the game inside and the ad wrapper around it (MRAID start and pause, the network's Install call, end card, Install button, hint hand; docs/exporting/EXPORTING_PLAYABLE.md); built like web with singleFile (a threaded player is refused, the size limit is singleFileMaxMb). Its options: network, storeUrl, iosUrl, androidUrl, endCard, maxSeconds, hintHand, hintPosition, installButton. web: a folder with index.html, the web player and game.pak, plus <slug>-web.zip next to it for itch.io. Default: the machine running factoria. |
| `out` | string | no | Parent folder of the export, relative to the project folder and inside it (an absolute path only from the command line). Default: build/export. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `headset` | string ["none","quest","pico","androidxr"] | no | Android: the headset the app is made for (export.android.headset when absent; none = phones and tablets): its manifest, processors, SDK levels and shop checks (docs/EXPORTING.md, Android headsets). Other platforms ignore it. |
| `format` | string ["apk","aab","gradle","appimage","msix","folder"] | no | Windows: msix also writes <slug>-windows.msix next to the export folder, the Microsoft Store package (any host; identity in export.windows.msix); folder (the default unless export.windows.format says otherwise) writes only the folder. Android: apk (an installable app, the default unless export.android.format says otherwise), aab (the Google Play bundle) or gradle (only the Gradle project, nothing is built and no JDK or SDK is needed); apk and aab run Gradle and need a JDK 17+ and the Android SDK. Linux: appimage also builds <slug>-x86_64.AppImage, the whole game as one file (needs Linux x86_64 or WSL, and `setup.install` component appimage once). Other platforms ignore it. |
| `release` | boolean | no | Android: build the release APK/AAB (signed with export.android.signing and the keystore passwords from FACTORIA_ANDROID_KEYSTORE_PASSWORD / FACTORIA_ANDROID_KEY_PASSWORD or ~/.factoria/export.json; without a keystore it is an error, see allowDebugKey). Desktop (linux, windows, macos): the game ships as ONE archive, game.pak, instead of the game/ folder, with the scripts compiled to bytecode unless export.scriptBytecode is false in factoria.json. iOS: only changes the build commands of the iOS script. Default false. |
| `server` | boolean | no | linux, windows and macos only: export a dedicated server into <out>/<slug>-<platform>-server/, a plain folder whose player starts with no window, graphics or sound and hosts the game at once (factoria.json "net": {"server": {...}}; its command line takes --port, --address, --max-peers and --scene). A console program on Windows. Pictures and sounds become stand-ins of the same size and length, except the pictures a Terrain reads; the report's `server` {standIns, leftOut, keptForSimulation, savedBytes} lists them. Export the client separately, without it. Default false. |
| `live` | boolean | no | android and ios only, never with release: export the development app, the player with the live link to this computer (project.live), so changed scripts, scenes and assets arrive in the running game (docs/LIVE_EDITS.md). Same app id as the normal debug export; Android draws with OpenGL and gets the INTERNET permission, iOS gets NSLocalNetworkUsageDescription. devices.deploy does the export, installs it and pairs it in one call. Default false. |
| `allowDebugKey` | boolean | no | Android release build without a keystore (no export.android.signing in factoria.json): sign with the debug key instead of failing. Fine for trying the build on your own device; Google Play rejects such an app, so never upload it. Create a real keystore for the store (keytool -genkeypair, or the editor's Platform settings > Android). Default false. |
| `player` | string | no | The player to bundle, an absolute path or one relative to the project folder; the CLI flag is --player. Desktop (linux, windows, macos): the factoria_player binary, e.g. one built for another OS. Web: the folder with factoria_player.js and factoria_player.wasm, or factoria_player.js. Default: the player next to this factoria for its own platform, or the one `factoria setup players` downloaded for another. Path the command reads. |
| `singleFile` | boolean | no | Web only: write ONE html file, <slug>-web/<slug>.html, with the player's JavaScript, the wasm (deflated), the icon and the game inlined (as base64), that runs offline from a double click (file://) in a browser with no server. No zip, no loose files besides FACTORIA_NOTICES.txt. Refused with an error that says how to fix it when the page would be over singleFileMaxMb, or when the web player needs a server (a threaded build with shared memory needs cross-origin isolation headers, which a file cannot have). The CLI flag is --single-file. Default false. |
| `network` | string | no | Platform playable only: the ad network the page is made for, an id of the network table (google, meta, applovin, unity_ads, ironsource, mintegral, vungle, tiktok, moloco; upper case is accepted). It picks the Install call (ExitApi.exit(), FbPlayableAd.onCTAClick(), window.openAppStore(), parent.postMessage('download','*'), mraid.open), the meta tags and the package: a zip with index.html for google and tiktok (tiktok also gets config.json), one html file for the rest. Empty (default) = one page that finds out which network it runs in (ExitApi, FbPlayableAd, openAppStore, then mraid) and else opens storeUrl in a new tab. An unknown id is refused with the valid ones. Any other platform refuses it. |
| `storeUrl` | string | no | Platform playable only: where Install goes, the game's store page (https://, http://, market: or itms-apps:// links; at most 2048 characters). iosUrl and androidUrl win on those devices; this one is the fallback. Without any of the three, Install has nothing to open on the networks that use mraid.open or window.open (the export warns). |
| `iosUrl` | string | no | Platform playable only: the App Store link Install opens on an iPhone or iPad (same rules as storeUrl). The page picks by the device's user agent. |
| `androidUrl` | string | no | Platform playable only: the Google Play link Install opens on an Android device (same rules as storeUrl). The page picks by the device's user agent. |
| `endCard` | object | no | Platform playable only: the card shown when the game calls playable.end(result) or after maxSeconds, with the game's icon, a title, a line of text and the Install button (it opens the store like the small button does). |
| `maxSeconds` | integer | no | Platform playable only: show the end card this many seconds after the first touch, when the game has not ended by itself. 0 (default) = only when the game calls playable.end(). The count starts at the first touch, never before; a network that forbids a timer (ironsource) ignores it. |
| `hintHand` | boolean | no | Platform playable only: an animated pointing hand over the game until the first touch. Default true. Default true. |
| `hintPosition` | object | no | Platform playable only: where the hint hand points, as fractions of the page. Default {"x":0.5,"y":0.65} (the middle, a little low). |
| `strict` | boolean | no | Platform playable only, with `network`: when a check of that network finds an error (size over its limit, an outside address, a missing install call, a forbidden API, a missing orientation; a size over the limit of a network that measures a zip, on a one-html export, is only a warning), the export returns an error AFTER it wrote the files (they stay on disk and the message holds the findings and the table). Default false: the findings are warnings in the report's playable.checks and the table of networks is in the size report. Without `network` it has no effect (every network is checked and none is blamed). Default false. |
| `installButton` | boolean | no | Platform playable only: a small Install button, always visible after the first touch (the first touch itself never opens the store). Default true. Default true. |
| `singleFileMaxMb` | number | no | With singleFile: the biggest page to write, in megabytes (1 MB = 1048576 bytes; a fraction such as 1.5 is accepted, rounded to the nearest byte), from 1 to 256 (below 1 is refused); the size is worked out from the files BEFORE the page is built, so a game over it fails fast. Default 64. Browsers get slow with pages over about 100 MB, a page of 256 MB is about the biggest string a browser's JavaScript can hold, and base64 makes every byte a third bigger (the wasm is deflated first, so it is usually smaller than its file). The check of a plan only estimates the wasm; the export counts it exactly. The CLI flag is --single-file-max-mb. |
| `allowMissingPlugins` | boolean | no | Leave out a native plugin whose build for the target platform is missing (plugins/<name>/<platform>/, see docs_read EXTENDING.md) instead of stopping the export. Works for optional and non-optional plugins: a warning names each one and the result lists them in pluginsLeftOut[]. The exported game runs without the plugin (scripts that call it fail unless it is "optional" in factoria.json and they check for it). A plugin is built only for the computer you build it on (platform.add_backend and CMake): get the other platforms' builds from CI or another machine. The CLI flag is --allow-missing-plugins. Default false. |
| `allowPlayerMismatch` | boolean | no | Bundle the player (the desktop factoria_player, the web factoria_player.wasm, the prebuilt Android and iOS libraries) even when it was built from another commit than this factoria (its build fingerprint differs or is missing). By default that export stops with an error, because an old player may lack what the game uses (components, script API) or fail to start; the CLI flag is --allow-player-mismatch. Rebuild both from one checkout instead when you can. Default false. |
| `dryRun` | boolean | no | Only check whether the export can run (project, player or mobile mode, output folder, and the scan for secrets: with release a secret is the error a real export gives): returns the plan or the error, writes nothing. Default false. |

## `project.graph`

Since 0.53.0.

Who uses what: the files a file uses, the files that use it, unused assets, what a rename or delete breaks.

Capabilities: read

Reads the project (scenes, prefabs, scripts, factoria.json, assets.json, materials, timelines, songs, dialogues, locale tables) and answers from the references between files. Give ONE of: `path` (a file: returns {uses, usedBy}, each entry with the other file, its kind and the JSON pointer or script line), `unused` (assets nothing reaches), `rename` {from, to} (every reference that would point nowhere), `delete` (a file or folder: what breaks). With none, returns the totals and the references that match a file only in another case. Changes nothing. Example: {"path":"assets/hero.png"}

Edges: the reflected asset fields of each component and the `prefab` of an instance (kind = the asset type, or "prefab"); script imports and string literals that are project paths ("import", "literal"; a path built at run time is invisible); factoria.json ("project", plus locales/<language>.json); assets.json entries ("manifest": weak, they describe a file and do not keep it alive); any other string of a JSON document that is a project path ("timeline", "rewrite", "table", "song", "material", "string"...); the `document` of a VoxelVolume ("voxel") and the `document` of a LevelGeometry ("level"), whose material slots' `texture` and `material` strings are edges of their own; the tables a data table's `row` columns point at ("table"); the files a .gltf names in its buffers and images ("buffer", "image"), the voice recordings ("voice") and the scripts ("call") a .dialogue file uses, the `mtllib` of an .obj ("mtllib") and the `map_*` textures of an .mtl ("map"). Paths are project-relative, compared case-sensitively; a reference that matches only ignoring case has `caseOnly` and is listed in `caseMismatches` (it works on Windows and macOS and breaks on Linux). A reference to a file that is not there has `missing`.
`unused` roots: factoria.json and what it names, every script (*.js), everything under store/, and every *.worldmap.json (so the pictures and biomes it names are used). A candidate is an asset (picture, sound, model, font, video, hdri, material, palette, voxel and level document), scene, prefab, timeline, rewrite rules, table, song, dialogue or locale table outside tools/, tests/, plugins/, docs/ and store/ that no root reaches through non-weak edges. Files a script loads by a name it builds at run time look unused: check the list before deleting.
A .voxel.json is a candidate and a target of references, but it is not scanned for references itself.
`rename` / `delete` take a file or a folder. They return `breaks` (file, pointer or line, kind), and for rename `fixes` (references to a file that is missing today and would work after the rename) and `toExists`. A rename of a script (or of a folder with scripts) also lists, with kind "outgoing", the script's own relative imports and "./x" literals that the move to another folder stops resolving (`names` is the file they reached). To rename or move, call assets.move: it rewrites these references. Lists are cut at 200 entries (`total` says how many).

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | A project file ("assets/hero.png"): returns what it uses and what uses it. |
| `unused` | boolean | no | true: list the files no root reaches (roots in the result). |
| `rename` | object | no | What a rename or move would break. |
| `delete` | string | no | A file or folder (project-relative): returns the references that would point nowhere. |

## `project.graphics` (modifies state)

Since 0.36.0.

Reads or writes the graphics preset, the upscaler, the dynamic resolution, the low-latency mode, the frame generation, the ray tracing, the path tracer, the low resolution and the display screen a game starts with, in factoria.json.

Capabilities: read, writeProject

Edits the keys `render.graphicsPreset`, `render.upscaler`, `render.dynamicResolution`, `render.latency`, `render.frameGeneration`, `render.rayTracing`, `render.pathTracer`, `render.lowRes` and `render.screen` of factoria.json (docs/UPSCALING_PRESETS.md, "Graphics presets"; docs/UPSCALING.md, "Low-resolution rendering"; docs/LATENCY.md; docs/FRAME_GENERATION.md; docs/RAY_TRACING.md; docs/rendering/RENDERING_SCREENS.md): the settings the run starts with, the ones the editor's File > Graphics Settings... page edits. With no argument it only reads and writes nothing. The keys you give replace those of the file, the others stay. A value at its default removes its key (a `render` object left empty is removed) and the rest of the file stays as it is. Every value is checked by the code that loads the project, so a wrong one is named with its JSON pointer and a "did you mean", and nothing is written. Examples: {"preset":"medium"}, {"upscaler":{"mode":"auto","quality":"balanced"}}.

`preset` is low, medium, high, ultra or custom; `upscaler` is {mode, quality, sharpness}, `dynamicResolution` is {enabled, targetMs, minScale, maxScale}, `latency` is {mode, boost} (mode: off, auto, reflex, antilag2 or xell), `frameGeneration` is {mode, minBaseFps} (mode: off, auto, dlss, fsr or xess; minBaseFps a whole number of 0 to 1000), `rayTracing` is {enabled, shadows, ao, reflections, translucency, gi, raysPerPixel, maxInstances} and `pathTracer` is {enabled, maxBounces, samplesPerFrame, maxSamples, fireflyClamp, lights, seed} (the keys of render.ray_tracing and render.path_tracer), `lowRes` is {enabled, width, height, scaling, filter, pixelAspect, hud} (the keys of window.lowRes) and `screen` is {mode, crt, lcd, composite, vhs, ...} (the keys of window.screen; a mode's own object takes any of its keys). It does not change a running game: graphics.preset, render.upscaler, render.dynamic_resolution, render.latency, render.frame_generation, render.ray_tracing, render.path_tracer, window.lowRes and window.screen do that, and the engine does not save the player's choice. Returns {file, preset, upscaler: {mode, quality, sharpness}, dynamicResolution: {enabled, targetMs, minScale, maxScale}, latency: {mode, boost}, frameGeneration: {mode, minBaseFps}, rayTracing: {...}, pathTracer: {...}, lowRes: {...}, screen: {...}, written}; `written` is false when the file's bytes did not change (a read, or the same values written the same way; a key given at its default that the file spelled out is removed, so that counts as a write). Errors: `invalid_argument` (unknown key or wrong value), `failed` (no factoria.json, a file that is not valid JSON, or one that cannot be written).

| Argument | Type | Required | Description |
|---|---|---|---|
| `preset` | string ["low","medium","high","ultra","custom"] | no | render.graphicsPreset: the preset a run starts with (custom removes the key). |
| `upscaler` | object | no | render.upscaler: the keys given replace the file's. |
| `dynamicResolution` | object | no | render.dynamicResolution: the keys given replace the file's. |
| `latency` | object | no | render.latency (docs/LATENCY.md): the keys given replace the file's. |
| `frameGeneration` | object | no | render.frameGeneration (docs/FRAME_GENERATION.md): the keys given replace the file's. |
| `rayTracing` | object | no | render.rayTracing (docs/RAY_TRACING.md): the keys given replace the file's. |
| `pathTracer` | object | no | render.pathTracer (docs/RAY_TRACING.md, "The path tracer"): the keys given replace the file's. |
| `lowRes` | object | no | render.lowRes (docs/UPSCALING.md, "Low-resolution rendering"): the game is drawn at a fixed console-like size and scaled to the window. The keys given replace the file's. |
| `screen` | object | no | render.screen (docs/rendering/RENDERING_SCREENS.md): the picture is shown the way an old display showed it. The keys given replace the file's; a mode's own object takes any of its keys and the others keep their value. |

## `project.info`

Show the project settings, input actions, current scene, scenes and scripts.

Capabilities: read

Returns the parsed factoria.json plus {currentScene, scenes[], scripts[], prefabs[], sceneErrors}. Example: project.info {}

## `project.keys` (modifies state)

Since 0.43.0.

The release keys of this project (pack key and pack-signing key): where they are, make the missing ones, write them as CI variables.

Capabilities: read

A release export (`project.export` with `release`) of a desktop, web or Android game signs game.pak with the PACK-SIGNING key and, with export.protect.encrypt true, encrypts it with the PACK KEY. Both are per project and live OUTSIDE the project, in `~/.factoria/keys/projects/<name>/` (`%USERPROFILE%\.factoria\...` on Windows; `FACTORIA_HOME` moves it), where <name> is the `id` of factoria.json made safe for a folder name (a hash of the exact id is added when it has upper-case letters). `status` only reads; `create` and `exportEnv` need the right to write the project. On Windows the user profile's ACL protects the folder, elsewhere it is 0700 and the files 0600. A key is made the first time a release needs it and never replaced. The environment wins over the files: FACTORIA_PACK_KEY and FACTORIA_PACK_SIGNING_SEED (64 hex characters each) serve a CI that has no key store. `status` says where each key is and where it comes from, and the signing key's PUBLIC key and key id; `create` makes the missing keys; `exportEnv` writes both variables to a file you name (CLI only) for a CI's secret store. A key is never returned, logged or put in an error. Example: {"action":"status"}.

exportEnv writes outside the project, owner-only, and never overwrites a file. The export puts the pack key and the public key into the player it ships, which then refuses a pack that was changed or signed by another key (export.protect.sign is on by default, export.protect.encrypt off); a development export never signs or encrypts. An Android export writes them into the player with project.protect_player, an iOS one with a build phase of the app. A project without an `id` works in a CI that gives every key the export needs in the environment. Back up the key folder: a lost signing key means a new key, which the games already shipped do not trust, and a lost pack key means the packs you shipped cannot be rebuilt with the same key. The protection stops files being read or changed at a glance, not a determined player (the key is in the player). A key folder inside the project is refused (it would be committed). Reflected: docs/exporting/EXPORTING_SETUP.md, "Release keys".

| Argument | Type | Required | Description |
|---|---|---|---|
| `action` | string ["status","create","exportEnv"] | no | status: report the keys without a secret (default). create: make the keys that are missing. exportEnv: make the missing keys and write FACTORIA_PACK_KEY and FACTORIA_PACK_SIGNING_SEED to `file` (command line only). |
| `file` | string | no | exportEnv only: the file to write, an absolute path (or relative to the current folder) OUTSIDE the project. It must not exist; it is made readable by its owner only. Put it in your CI's secret store, then delete it. |

## `project.live` (modifies state)

Since 0.76.0.

Send changed scripts, scenes and assets to a game that is running in a development player, without restarting it.

Capabilities: read, writeProject, network

Starts a server inside this process that development players (factoria_player_dev) connect to, and watches the project: a changed script reloads (behaviours are made again, entities and components stay), a changed scene arrives as a patch (what the game moved and the edit did not touch keeps its value), or the scene is loaded again when a patch cannot say the change, and tables, locales and prefab files reload. A changed texture, model, sound, font, material or shader (compiled here for the device's graphics API) is read again by the running game; a file the device cannot read keeps the old one and says why in problems[]. Returns {running, lan, port, urls[], pairingFile, devices[], notSent[{path, reason}], restartNeeded, problems[]}. Start the player with `factoria_player_dev <project> --live <pairingFile>`.

The player dials the computer (it never listens). It listens on 127.0.0.1 unless `lan` is true. Both sides prove they hold the token in the pairing file before anything else is accepted; the token stays the same for the project and is never in a result or a log: give the device the file. The traffic is not encrypted, only authenticated: use lan on a network you trust. The server lives in the process that runs it (the editor, `factoria mcp`, `factoria session`); a one-shot `factoria call` cannot run it. The device's log and script errors come back to this log with category "device". Calling it again returns the current status; it restarts the server (and drops the devices) only for a `lan` or `port` other than the running one. Details: docs_read {"name":"live-edits"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `lan` | boolean | no | Listen on every network interface so a phone or another computer on the same network can connect. false: only this computer (127.0.0.1, also a USB device through `adb reverse`). Left out: what the running server has, else false. true needs the publish capability. |
| `port` | integer | no | The TCP port. Left out or 0: the running server's; without one, the one the pairing file had when it is free, else any free port. |
| `stop` | boolean | no | Stop the server and close its connections. Cannot be combined with the other arguments. Default false. |

## `project.new_action` (modifies state)

Since 0.84.0.

Write a new menu action of the editor (tools/actions/<name>.js) from a template.

Capabilities: read, writeProject

Writes an action that runs as it is: it moves the selected entities to whole units, offered in the menus of entities that have a Transform. Never writes over a file. With `dryRun` true nothing is written and `text` holds what would be. Returns {file, text?, nextSteps[], dryRun?}. Example: {"name": "snap", "title": "Snap to grid"}. Details: docs_read {"name":"extending-editor"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `name` | string | yes | The file's name without .js: letters, digits, _ - and . (at most 64). |
| `dryRun` | boolean | no | true = write nothing, return the text. Default false. |
| `title` | string | no | What the menus say. Default: the name in words. |

## `project.new_ci_workflow` (modifies state)

Since 0.2.0.

Write a GitHub Actions workflow that validates, tests and exports the game on every push.

Capabilities: read, writeProject

Writes .github/workflows/factoria.yml into the game's folder. On every push to main or master and every pull request it installs FactorIA on an Ubuntu 24.04 runner (the release package of the SAME version as this factoria, checked against the SHA-256 GitHub lists; a build from source has no release of its own, so it follows the newest one and warns), installs the OpenGL/X11/Xvfb libraries, runs `factoria validate` and `factoria test` under xvfb-run, downloads the other players (`factoria setup players`), exports the game for Linux and Windows, and on a macOS runner for macOS, and uploads the exports as workflow artifacts (tar.gz; the Windows one is a zip). It never overwrites a file that differs unless `overwrite` is true (an identical file is left alone). Project templates do not carry the file: call this when the game goes on GitHub. A game in a subfolder of the repository: GitHub reads workflows only from the repository root, so write it with `workingDirectory` set to that folder and move the file to <repo>/.github/workflows/. Returns {path, written, dryRun, version, repo, platforms[], workflow (the YAML), warnings[], nextSteps[]}. Details: docs_read {"name":"exporting"}, "CI for your game". Examples: {}, {"platforms":["linux","windows"],"dryRun":true}, {"workingDirectory":"games/my-game","overwrite":true}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `platforms` | array | no | Which exports the workflow makes: linux, windows, macos (aliases win, mac, osx also work). Default: all three. |
| `path` | string | no | The workflow file, relative to the project: .github/workflows/<name>.yml. Default: .github/workflows/factoria.yml. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `workingDirectory` | string | no | The game's folder relative to the repository root when factoria.json is not at the root of the repository. Default ".". |
| `version` | string | no | The FactorIA release the workflow downloads: "latest" or a version such as 0.1.6. Default: the version of this factoria (a build from source: latest, with a warning). |
| `overwrite` | boolean | no | Replace the file when it exists and differs. Without it that is an error. Default false. |
| `dryRun` | boolean | no | Return the workflow and what would happen; write nothing. Default false. |

## `project.new_control` (modifies state)

Since 0.84.0.

Write a new Inspector control of the project (tools/inspector/<name>.js) from a template.

Capabilities: read, writeProject

Writes a control that runs as it is: how many are selected, and the Inspector's own editor of each field of what `for` names. Never writes over a file. With `dryRun` true nothing is written and `text` holds what would be. Returns {file, for, text?, nextSteps[], dryRun?}. Example: {"name": "surface", "for": "MeshRenderer"}. Details: docs_read {"name":"extending-editor"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `name` | string | yes | The file's name without .js: letters, digits, _ - and . (at most 64). |
| `dryRun` | boolean | no | true = write nothing, return the text. Default false. |
| `for` | string | no | What it draws: a component, "Component.field", a script ("scripts/enemy.js") or a property of one ("scripts/enemy.js#patrol"). Default "Transform". |

## `project.new_editor` (modifies state)

Since 0.84.0.

Write a new file editor of the project (tools/editors/<name>.js) from a template.

Capabilities: read, writeProject

Writes an editor that runs as it is, for the files ending in `ending`: a name and a count, with New in the Project panel. Never writes over a file. With `dryRun` true nothing is written and `text` holds what would be. Returns {file, ending, text?, nextSteps[], dryRun?}. Example: {"name": "recipe", "ending": ".recipe.json"}. Details: docs_read {"name":"extending-editor"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `name` | string | yes | The file's name without .js: letters, digits, _ - and . (at most 64). |
| `dryRun` | boolean | no | true = write nothing, return the text. Default false. |
| `title` | string | no | What the panel's tab says. Default: the name in words. |
| `ending` | string | no | The ending of its files, ".recipe.json". Default: ".<name>.json". |

## `project.new_plugin` (modifies state)

Since 0.1.6.

Create a native plugin (C/C++) for this game and declare it in factoria.json.

Capabilities: read, writeProject

Writes a plugin folder (default plugins/<name>, or `path`: project-relative, absolute, or with ${VARIABLE} parts for a private folder outside the repository) holding src/plugin.c, include/fa_plugin.h (the whole C API), CMakeLists.txt, README.md and android/ (the Gradle module of its Android build), and adds "plugins": {"<name>": {"path", "platforms", "optional"}} to factoria.json (`platforms` defaults to this computer's; `optional` to true: the game runs, and exports with allowMissingPlugins, without the build). The plugin adds the script function plugins.<name>.add(a, b) and the command <name>.info: build it with CMake (nextSteps), then `factoria run` loads it. `template` (default "basic") picks another starting point: a platform backend for a store (the folders of platforms/plugins/ in the engine; docs/platform/PLATFORM_BACKENDS.md, "Writing a backend plugin"). The name: lower-case letters, digits and underscores, not an engine area (scene, game, ...). Fails when factoria.json already declares the plugin or the folder is not empty. Only that key of factoria.json changes: the other keys, their order and the layout stay as they are. Example: {"name": "example"}.

With `dryRun` true nothing is written: the result lists the `files` and the `keys` of factoria.json it would write. An argument that does not exist is an error with a "did you mean". Returns {folder, files[], keys[], plugin, nextSteps[], dryRun?}. Details: docs_read {"name":"extending"} (section G).

| Argument | Type | Required | Description |
|---|---|---|---|
| `name` | string | yes | The plugin's name: scripts call plugins.<name>.<function>() and its commands are <name>.<verb>. |
| `template` | string | no | What to start from: "basic" (an example command and function) or a store backend template shipped with the engine (the folders of platforms/plugins/: they answer the game's platform.* calls, docs/PLATFORM.md). An unknown name lists the available ones. Default "basic". |
| `path` | string | no | Its folder (default plugins/<name>): project-relative and inside the project; from the command line also absolute, or with ${VARIABLE} parts. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `platforms` | array | no | The platforms it will be built for (default: this computer's). |
| `optional` | boolean | no | Written as "optional" in factoria.json: true = the game runs without the plugin (a missing build is a validate warning, not an error). Pass false when the game cannot work without it. Default true. |
| `dryRun` | boolean | no | true = write nothing: list the files and the factoria.json keys it would write. Default false. |

## `project.new_scene` (modifies state)

Since 0.84.0.

Write a new drawing or brush of the scene view (tools/scene/<name>.js) from a template.

Capabilities: read, writeProject

Writes a scene file that runs as it is: a circle and the name around each selected entity of what `for` names, or with `brush` true a brush that spawns a sphere at each dab of a stroke. Never writes over a file. With `dryRun` true nothing is written and `text` holds what would be. Returns {file, for?, text?, nextSteps[], dryRun?}. Example: {"name": "reach", "for": "Light"}. Details: docs_read {"name":"extending-editor"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `name` | string | yes | The file's name without .js: letters, digits, _ - and . (at most 64). |
| `dryRun` | boolean | no | true = write nothing, return the text. Default false. |
| `title` | string | no | What View > Project drawings and the brush's button say. Default: the name in words. |
| `for` | string | no | What it is for: a component or a script ("scripts/enemy.js"). Default: Transform. Not with `brush`. |
| `brush` | boolean | no | true = a brush instead of a drawing. Default false. |

## `project.new_tool` (modifies state)

Since 0.84.0.

Write a new command of the project (tools/<name>.js) from a template.

Capabilities: read, writeProject

Writes a tool that runs as it is: the command project.<name>, which lists the scene's entities, with `capabilities: ["read"]` and an `input` schema. The editor gives it a panel with a form. Never writes over a file. With `dryRun` true nothing is written and `text` holds what would be. Returns {file, command, text?, nextSteps[], dryRun?}. Example: {"name": "count_coins"}. Details: docs_read {"name":"extending"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `name` | string | yes | The command's name after "project.": letters, digits and _ (at most 64). |
| `dryRun` | boolean | no | true = write nothing, return the text. Default false. |
| `summary` | string | no | One line that says what the command does. Default: the name in words. |

## `project.new_window` (modifies state)

Since 0.84.0.

Write a new window of the editor (tools/windows/<name>.js) from a template.

Capabilities: read, writeProject

Writes a window that runs as it is: a button, a count and a list of the scene's entities, with `capabilities: ["read"]`. Never writes over a file. With `dryRun` true nothing is written and `text` holds what would be. Returns {file, panel, text?, nextSteps[], dryRun?}. Then drive it without the editor with window_test.open, window_test.read, window_test.press and window_test.type, or open it in the editor (Panels, under the project's group). Example: {"name": "level_check", "title": "Level check"}. Details: docs_read {"name":"project-windows"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `name` | string | yes | The file's name without .js: letters, digits, _ - and . (at most 64). |
| `dryRun` | boolean | no | true = write nothing, return the text. Default false. |
| `title` | string | no | What the Panels menu and the panel's tab say. Default: the name in words. |

## `project.package_examples` (modifies state)

Since 0.30.0.

Zip every example game of examples/ and write examples-manifest.json, the files a release publishes.

Capabilities: read, writeAnywhere

For the engine's release (docs/design/BUILDING_RELEASE.md, "Example games in the release"). Reads `examples`/examples.json (the title, what each example shows and the docs to read first), checks that every project folder has an entry and every entry a folder, writes <name>.zip per example into `out` (the project without .factoria/ and every other hidden folder, node_modules/, a top-level build/, .DS_Store, Thumbs.db, desktop.ini, *.actual.png, *.fa-tmp and the secrets and local settings .env, ai.local.json, *.key, *.keystore, *.jks, *.p12 and *.pem; a link is never followed; the same files give the same bytes) and examples-manifest.json beside them (format, engineVersion, and per example name, title, shows, readFirst, file, size and sha256). Replaces files of the same names in `out`. Returns the manifest. Run it from a checkout of the repository: a download has no examples/. Example: {"examples":"examples","out":"dist/examples"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `examples` | string | no | The folder that holds the example projects and examples.json (default: examples, relative to the current directory). Default "examples". |
| `out` | string | yes | The folder the zips and examples-manifest.json are written to (created). |
| `only` | array | no | Pack only these examples (default: all). |
| `version` | string | no | The engine version written to the manifest (default: this factoria's version). |

## `project.protect_player` (modifies state)

Since 0.43.0.

Put this project's release keys into the player slot of an Android libfactoria_player*.so.

Capabilities: read, writeAnywhere

Used by the Gradle project of a protected Android export built from the engine source: the native build makes libfactoria_player.so (and the Vulkan variant) AFTER the export, so the keys cannot be put in at export time. A task of app/build.gradle runs `factoria call --project <game> project.protect_player @args.json` on each player library after Gradle merged the native libraries and before it signs the APK. The pack key and the signing key's public key come from the project's key store or the environment (FACTORIA_PACK_KEY, FACTORIA_PACK_SIGNING_SEED); they are never written into the Gradle project. `file` is rewritten in place (written whole, then swapped). `storageSecret` true also puts storage.encryptionSecret of factoria.json into the slot (the exported pack's factoria.json no longer has it). The command fails, and changes nothing, when the file has no player slot, when a key it was asked to put in does not exist, or when `keyId` / `packKeySha256` (what the export recorded) no longer match the keys of this machine. A key is never returned. Example: {"file":"/path/libfactoria_player.so","encrypt":true,"sign":true}.

Patch BEFORE any signature: patching breaks the signature of the file, and Gradle signs the APK after the native libraries are final. The same slot is what `factoria export` patches for the prebuilt players of an Android export. Reflected: docs/exporting/EXPORTING_MOBILE.md, "Protection on Android".

| Argument | Type | Required | Description |
|---|---|---|---|
| `file` | string | yes | The player library to patch, a path (absolute, or relative to the current folder). |
| `encrypt` | boolean | no | Put the project's pack key into the slot (the pack is encrypted). Default false. |
| `sign` | boolean | no | Put the public key of the project's pack-signing key into the slot (the pack is signed). Default false. |
| `keyId` | string | no | Optional: the key id (16 hex characters) the export signed with; the command fails when this machine's signing key has another. |
| `storageSecret` | boolean | no | Put the project's storage.encryptionSecret (factoria.json) into the slot, so the exported game need not carry it in its factoria.json. Default false. |
| `storageSecretSha256` | string | no | Optional: the SHA-256 (64 hex characters) of the storage secret the export left out of the pack; the command fails when this project's secret is another. |
| `packKeySha256` | string | no | Optional: the SHA-256 (64 hex characters) of the pack key the export encrypted with; the command fails when this machine's pack key has another. |

## `project.serve_web` (modifies state)

Since 0.18.0.

Serve the game's web build on this computer, or on the Wi-Fi to try it on a phone; it reloads when the project changes.

Capabilities: read, writeProject, network

Exports the web build (the same as project.export {platform:"web"}, into build/serve-web/, so the real export folder is not touched; the web player must be installed: `factoria setup players --platforms web`) and serves it from a small HTTP server inside this process. It listens on 127.0.0.1 (this computer only) unless `lan` is true, on a random port, and the URL has a random token in its path: http://<address>:<port>/<token>/ (a request without the token is a 404). Returns {running, state, url (this computer), lanUrl and urls[] (lan), port, version, warnings[]}. While the server runs, a changed script, scene, asset or factoria.json exports the build again and every open page reloads itself (a banner on the page says when it is rebuilding or when the export failed); what the page logs (console.log/warn/error and uncaught errors) comes back to the log with category "phone" (read it with game.logs or in the editor console). With lan, open the URL on a phone on the same Wi-Fi; the editor's File > Play on Phone... (in its Devices panel) shows it as a QR code.

Opening the address answers a redirect to / and a session cookie (HttpOnly, SameSite=Lax) that carries the token from then on, so it is not in the browser's address bar; a request with neither the token nor the cookie is a 404, and without lan a Host that is not 127.0.0.1, localhost or [::1] on this port is a 403. With lan the traffic is plain HTTP: anyone on the same network can read the build and the token, so use it on a network you trust. The server stops with the process or with {"stop":true}; it lives in the process that runs it: the editor, `factoria mcp` and `factoria session` keep it, a one-shot `factoria call` ends it when the call returns. Calling it again with the same project and `lan` returns the current status; with another `lan` it restarts the server (new port and token). In the editor the call never waits: it answers {running:false, state:"starting"} while the server starts and exports on a helper thread; call it again (same arguments) until state is "ready" (a start that failed is reported as an error by that call). Elsewhere (CLI, MCP, session) it waits for the first export. Limits: 8 connections answered at a time (32 waiting), requests bounded to 32 KB. Details: docs_read {"name":"exporting"}, section Web, and MOBILE.md.

| Argument | Type | Required | Description |
|---|---|---|---|
| `lan` | boolean | no | Listen on every network interface so a phone or another computer on the same Wi-Fi or Ethernet can open the URL (lanUrl). Default false: only this computer (127.0.0.1) can connect. The first time, Windows and macOS ask whether this program may accept connections from the network: allow it for private networks. A guest Wi-Fi that isolates devices cannot reach this computer. true needs the publish capability (the editor's AI agent does not have it: it asks the user to run the command). Default false. |
| `stop` | boolean | no | Stop the server and close its connections (instead of starting it). Cannot be combined with the other arguments. The server also stops when the process ends. Default false. |
| `player` | string | no | The folder with factoria_player.js and factoria_player.wasm to serve instead of the installed web player, relative to the project folder or absolute (like project.export). Default "". |
| `allowPlayerMismatch` | boolean | no | Serve a web player built from another commit than this factoria (like project.export). Default false. |

## `project.templates`

List the project templates `project.create` can start from.

Capabilities: read

Returns [{name, description, dimension}]. Example: {}.

## `project.test` (modifies state)

Run the project's JavaScript tests (tests/*.test.js) headless and return the report.

Capabilities: read, state

Tests run inside this engine instance and change the world; reload the scene afterwards (scene.reload). `files` runs only those test files: project-relative paths, folders or globs such as tests/ui*.test.js (a path that is not a *.test.js file is an error that says what to pass). A test gets {read, state} plus the capabilities it asks for; in a project nobody trusted a test that asks for more is not run: the report counts it in `skipped` (with `warning` when every test was skipped) and a trusted project's report lists what each test was granted beyond {read, state} in `grantedCapabilities`. Example: project.test {"filter":"player","files":["tests/saves.test.js"]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `filter` | string | no | Only run test cases whose name contains this. |
| `files` | array | no | Test files, folders or globs, project-relative (default: every tests/**/*.test.js). |

## `project.trust_status`

Since 0.40.0.

Say whether this project may run its native plugins, tools and tests, and what changed since you accepted it.

Capabilities: read

Returns {trusted, mode ("version" | "folder"), recorded, inRecord (the person accepted it: false for "nothing to gate" that nobody recorded), source ("record" | "environment" | "nothing to gate" | "none"), when, projectKey, needsDecision, incomplete, items[], changes[], howToTrust, problems[]}. `items` lists what a person must accept: the plugins section of factoria.json, each plugin's native library (with its path, `outsideProject` for an absolute path or a ${NAME}), every tools/**/*.js the tool loader loads, every tests/**/*.test.js the test runner runs, and every module they import (kind "module", with `importedBy`; a module outside the project folder is `outsideProject`; when a script names a module in a way a static scan cannot read, every *.js of the project, importedBy ["(every script)"]; those two, a compiled bytecode script and a folder linked out of the project make the status `incomplete`). Only a person grants the trust (`factoria trust` in their own terminal, or the editor's dialog): no command, MCP tool or script API does. Example: {}. The fields: below, and docs/EXTENDING.md, "G.5 Project trust".

Each item has its SHA-256 ("" when the file is not there), the `declaredCapabilities` a static scan of a tool or test reads (display only, never the decision; ["unknown"] when the source does not say it plainly), `wide` (asks for more than read and state; a module: a wide tool or test imports it) and a `status` against what was accepted (unchanged, new, changed, missing). `changes` says in words what is new or changed since the person accepted; `incomplete` is true when the scan cannot tell exactly what would run (then the project can be trusted only as a folder, and `problems` says why); `howToTrust` is the exact command line; `problems` names why the status is incomplete, an environment variable that was ignored (FACTORIA_TRUSTED_PROJECTS outside the factoria command line, a FACTORIA_PROJECT_TRUST_FILE inside the project) or a damaged record.

## `project.upgrade_check`

Since 0.55.0.

List what changes for this game when it moves to a newer engine version (read-only).

Capabilities: read

Compares the engine version the game was made with (factoria.json "engine", e.g. "0.52") with `to` (default: the installed engine) and reports what the game meets. Never edits the project. Returns {from, to, installed, summary{breaking, new, deprecated, kit}, components[], commands[], script[], menuKit{files[{file, status, edit}]}, edits[], nextSteps[], truncated?}. The menuKit section is explained in docs/MENUS.md, "Update a copy when the kit changes".

menuKit is the copy status of the menu kit (project.add_menu_kit records what it wrote in menu-kit.lock.json): {manifest, parts, note?, files[{file, part, status, edit?}]}, per file unchanged, kit_changed, game_changed, both_changed or not_added, or identical / differs for a copy made before the lock (`note` says why it cannot tell more); summary.kit counts the files to look at. components[], commands[] and script[] list items {name, kind, since, use?, removedIn?, edits[]}: kind `added` or `field_added` (new after `from` up to `to`: nothing to do), `deprecated` (still works), `removed` (gone or about to be: the game must change) or `unknown_field` (a scene writes a field no component has, with a did-you-mean). An edit is {kind, file, pointer (scenes, prefabs, hooks) or line and column (scripts), what, how, use?, removedIn?}: the places in scenes, prefabs, scripts and `.factoria/*.json` hooks that use something deprecated, removed or unknown. summary counts breaking (removed and unknown), new (added items) and deprecated (edits that still work). WHAT IT CAN KNOW: only what the engine records: additions (tools/common/api_since.json), the deprecations ("deprecated" there, with the version that removes them) and the fields removed after a deprecation. A rename or a behaviour change that was never recorded (everything before 0.55 in particular) cannot be found: read CHANGELOG.md too and run `factoria validate`. A game with no "engine" key is checked from 0.1, so `new` lists the whole API. Lists stop at 2000 edits (`truncated`). Errors: a game made with a NEWER engine than `to`, a version that is not "0.52" or "0.52.1". Examples: {} or {"to":"0.53"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `to` | string | no | The version to check the game against, "0.52" or "0.52.1" (not newer than the installed engine). Default: the installed engine. |

## `project.validate`

Check the whole project for errors: project file, scenes, assets, input bindings, scripts, feedback file.

Capabilities: read

Run after every batch of edits. Returns {ok, errors[], warnings[], notes[], scenesChecked, scriptsChecked, materialsChecked}; each issue has file, JSON pointer, message and a fix hint. Example: {}

Checks every *.scene.json and *.prefab.json of the project, wherever it is kept (scenes/, prefabs/, levels/...; folders starting with '.', node_modules and a top-level build/ are skipped, like scene.format). Loads every scene, and every prefab on its own, into a temporary world, so it does not disturb a running game; anything the loader refuses is an error with the JSON pointer, e.g. an unknown field or a value outside a field's range ("Field 'sides': value 200 is outside the allowed range 3..64"; the offending field keeps its default, nothing is clamped). Scene and prefab files whose whitespace differs from what scene.save writes are valid: they give ONE entry in `notes` (informational, not a warning; optional fix: scene.format). The result has `ok`, `errors`, `warnings`, `notes`, `scenesChecked`, `scriptsChecked`, `materialsChecked`. It reports a .json that a script imports and that is not valid JSON once, as that file with line and column. Warns about a scene entity that repeats a prefab's components inline instead of being an instance of it (the copy does not follow later changes of the prefab; the hint gives the {id, prefab, differences} entry that replaces it), and about an instance that also saves two or more components with the prefab's own values. It looks at the entities of scenes (children included) and at the parts of prefab files; it lists the first 5 copies of a file and counts the rest in one more warning. Warns about Script.props keys that do not exist on the behaviour, and about behaviour methods that look like misspelled lifecycle hooks (update() or onupdate() instead of onUpdate()), and about a class field that shadows a Behaviour method (on, after, every, world). Reports, as file:line:column, a name imported from "factoria" that does not exist, a member the engine's objects lack (physics.raycats), a literal component name that is wrong, a module whose top level throws, and a colour array that mixes 0..1 and 0..255, or that has channels over 1 (none over 8) and none in 0..1, so it reads as almost black (for MeshRenderer.emissive the warning points to emissiveStrength), or that is written 0..255 throughout, with the 0..1 value to write (not for emissive and light colours) (docs/SCRIPTING.md, "What factoria validate checks in a script").

## `window_test.close` (modifies state)

Since 0.84.0.

Close a window opened with window_test.open.

Capabilities: read, state

Returns {closed}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `window` | string | yes | The window. |

## `window_test.open` (modifies state)

Since 0.84.0.

Open a window of the project (tools/windows/<id>.js) without the editor.

Capabilities: read, state

Loads the window's file, runs its `open` and `view`, and keeps it for window_test.read, press, type and set until window_test.close (opening it again starts it anew). Its commands run for real, with your rights, no wider than the window declares; a command named in `answers` is not run: the window gets that answer. A project that is not trusted runs a window that asks for more than {read, state} only for who has no more than that (a test). Returns {window, title?, fault?, errors?[], warnings?[], calls[], callsLeftOut?}: what the window called while it opened (the last 1000; `callsLeftOut` counts those before them). Example: {"window": "level_check", "answers": {"project.validate": {"result": {"errors": []}}}}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `window` | string | yes | The window: the name of tools/windows/<window>.js. |
| `width` | integer | no | Of the panel, in points. Default 800. |
| `height` | integer | no | Of the panel, in points. Default 600. |
| `answers` | object | no | Stand-in answers by command name: those commands do not run. |

## `window_test.press` (modifies state)

Since 0.84.0.

Press a widget of a window opened with window_test.open.

Capabilities: read, state

By `id`, or by `role` and `name` (window_test.read gives them). A widget that is off, hidden or covered is an error that says why, as for a person. Returns {window, fault?, errors?, warnings?, calls[]}: what the window called because of it. Example: {"window": "level_check", "role": "button", "name": "Check"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `window` | string | yes | The window: the name of tools/windows/<window>.js. |
| `id` | string | no | The widget, by the id window_test.read gives ("root/form/apply"). |
| `role` | string | no | Or by role ("button", "textField"...), with `name`. |
| `name` | string | no | Its accessible name: the words it shows. |
| `button` | string ["primary","secondary","middle"] | no | secondary: the context menu. Default "primary". |
| `times` | integer | no | 2: a double click. Default 1. |

## `window_test.read` (modifies state)

Since 0.84.0.

The tree of a window opened with window_test.open: what a person sees, by role and name.

Capabilities: read, state

Returns {window, title?, fault?, errors?[{widget, message, hint, at}], warnings?[], nodes[], more?}. A node is {id, role, name, value?, enabled, reason?, shown, actions?}; `role` and `name` narrow the list. `at` of an error is the line of the window's file, as near as it can be told. Example: {"window": "level_check", "role": "button"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `window` | string | yes | The window: the name of tools/windows/<window>.js. |
| `role` | string | no | Only the nodes of this role ("button", "textField", "listItem"...). |
| `name` | string | no | Only the nodes with this name. |

## `window_test.set` (modifies state)

Since 0.84.0.

Give a value to a widget of a window opened with window_test.open.

Capabilities: read, state

For what is not pressed or typed: a slider or a number (a number), a checkbox or a switch (true/false), a choice (its id). By `id`, or by `role` and `name`; the widget's "actions" say "set". Returns {window, fault?, errors?, warnings?, calls[]}. Example: {"window": "batch", "role": "slider", "name": "Quality", "value": 0.5}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `window` | string | yes | The window: the name of tools/windows/<window>.js. |
| `id` | string | no | The widget, by the id window_test.read gives ("root/form/apply"). |
| `role` | string | no | Or by role ("button", "textField"...), with `name`. |
| `name` | string | no | Its accessible name: the words it shows. |
| `value` | any | yes | The value, as the widget reports it in an event. |

## `window_test.type` (modifies state)

Since 0.84.0.

Type a text into a field of a window opened with window_test.open.

Capabilities: read, state

The field's text is replaced with `text`, as typed by a person; with `submit` Enter is pressed after it. By `id`, or by `role` and `name`. Returns {window, fault?, errors?, warnings?, calls[]}. Example: {"window": "table", "role": "textField", "name": "Search", "text": "sword"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `window` | string | yes | The window: the name of tools/windows/<window>.js. |
| `id` | string | no | The widget, by the id window_test.read gives ("root/form/apply"). |
| `role` | string | no | Or by role ("button", "textField"...), with `name`. |
| `name` | string | no | Its accessible name: the words it shows. |
| `text` | string | yes | What the field holds afterwards. |
| `submit` | boolean | no | Press Enter after it. Default false. |

