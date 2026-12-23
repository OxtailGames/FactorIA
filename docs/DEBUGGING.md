# Debugging scripts

The logic of a game is JavaScript. When a behaviour misbehaves you have two ways to see inside it:

- **A person**: press F5 in VS Code. The game stops at your breakpoints; you see the call stack, `this`, the locals, step
  line by line, watch expressions, and type expressions in the debug console.
- **An AI**: the command `script.trace` runs the game headless and records the stack, the locals and any expressions
  every time a line runs. One call, one JSON answer. No UI needed. See [For AIs: `script.trace`](#for-ais-scripttrace).

Both work on the **project** (the folder with `factoria.json`), not on an exported game: an export holds bytecode and
cannot be debugged ([Limits](#limits)).

## Installing (one command)

```
factoria setup vscode
```

That is all. It copies the FactorIA extension, which is built into the `factoria` program (nothing is downloaded), to
`~/.vscode/extensions/oxtailgames.factoria-<version>/`, and also to VS Code Insiders (`~/.vscode-insiders`), VSCodium
(`~/.vscode-oss`) and Cursor (`~/.cursor`) when you have them. It records the path of the `factoria` that installed it, so
the extension starts exactly that one, and removes older versions of the extension. Restart VS Code once (or run
"Developer: Reload Window").

In the editor: File > Set Up This Computer... lists "Visual Studio Code debugger" with an Install button. An AI can do the
same with `factoria setup vscode` (it only copies files; an AI can call `setup_status` to see `installed` or `missing` and tell
you to run it: `setup_install` is refused to AIs).

Install it again after updating FactorIA: the extension version is the engine's version, so `factoria setup` shows it as
missing until you do.

## Starting a session

New projects come with `.vscode/launch.json` holding three configurations. Open the project folder in VS Code, press
F5 (or pick one in the Run and Debug view):

| Configuration | Mode | What it runs |
|---|---|---|
| Play | `play` | The game in its window, like `factoria run`. Hot reload keeps working. |
| Headless (600 frames) | `headless` | 600 frames without a window, like `factoria run --headless`; optionally replaying an input file. Deterministic and fast: the best way to reproduce a bug. |
| Tests | `test` | The project's `tests/*.test.js`, like `factoria test`. Breakpoints work inside the tests and the behaviours they run. |

F5 in a folder with `factoria.json` and no `launch.json` plays the project. The three configurations are also offered
by "Add Configuration..." and in the Run and Debug dropdown.

### Launch attributes

```jsonc
{
  "type": "factoria", "request": "launch", "name": "Play",
  "mode": "play",                 // "play" | "headless" | "test"
  "project": "${workspaceFolder}",
  "scene": "",                    // play/headless: the scene to start in (default: the project's main scene)
  "frames": 600,                  // headless: how many frames (default 600)
  "input": "",                    // headless: an input replay file
  "tests": [],                    // test: files (default: every tests/*.test.js)
  "filter": "",                   // test: only tests whose name contains this
  "stopOnEntry": false,           // stop at the first statement of the first script that runs
  "noDebug": false,               // Run Without Debugging (Ctrl+F5): breakpoints are ignored
  "factoriaPath": ""              // the factoria executable to start (default: the one that installed the extension, else PATH)
}
```

| Attribute | Mode | Meaning |
|---|---|---|
| `mode` | all | `play`, `headless` or `test`. Default `play`. |
| `project` | all | The project folder. Default `${workspaceFolder}`. |
| `scene` | play, headless | Project-relative scene to start in, e.g. `scenes/level2.scene.json`. Default: the project's main scene. |
| `frames` | headless | How many fixed frames to run. Default 600. |
| `input` | headless | An input replay file (for example the `input.json` that `play.report` points to: the session a person played, replayed under the debugger). |
| `tests` | test | Test files, e.g. `["tests/player.test.js"]`. Default: every `tests/*.test.js`. |
| `filter` | test | Only the tests whose name contains this text. |
| `stopOnEntry` | all | Stop at the first statement that runs. |
| `noDebug` | all | Run without stopping (VS Code sets it for Run Without Debugging): breakpoints and pauses are ignored. |
| `factoriaPath` | all | Full path of the `factoria` executable to use as the debug adapter (`factoria dap`). |

An unknown key or a bad value is refused with a message that names it and suggests the closest valid one ("did you mean
`headless`?"). Paths are absolute in VS Code; the debugger maps them to project-relative modules. A breakpoint in a file
outside the project stays unverified (grey) and says why.

Keys that apply only in some modes (`scene`, `frames`, `input`, `tests`, `filter`) are refused in the others, naming the
mode they belong to. VS Code's generic keys (`presentation`, `preLaunchTask`, `postDebugTask`, `console`, `env`, `cwd`,
...) are accepted and ignored.

Engine warnings and errors (script output already comes through the debugger) also reach the debug console.

## What you can do while debugging

### Breakpoints

Click the gutter of a `.js` file of the project. A breakpoint on a line that holds no statement (a blank line, a comment,
a `}`) moves to the next line that has one. Breakable lines are the lines where a statement starts.

- **Condition** (right-click the breakpoint > Edit Breakpoint > Expression): stops only when the JavaScript expression
  is true, evaluated in the scope of that line: `this.jumpSpeed < 100`, `dt > 0.05`.
- **Hit count** (Edit Breakpoint > Hit Count): stops on the Nth hit, e.g. `10`, `> 5` or `% 3`.
- **Logpoint** (right-click the gutter > Add Logpoint): prints a message to the debug console instead of stopping.
  Put expressions in braces: `vy={this.body.velocity.y} dt={dt}`.
- **`debugger;`** in your script always stops (when a debugger is attached; otherwise it does nothing).
- **Exception filters** (Run and Debug view, "Breakpoints"): *Uncaught exceptions* (on by default) stops where an exception
  is about to reach the engine; *All exceptions* also stops at the throw point of exceptions your code catches. The stop
  shows the stack at the throw, and the locals of those frames stay readable.

### Pausing and stepping

Pause (the toolbar) stops at the next statement, also inside an endless loop. Then:

- **Continue** (F5).
- **Step Over** (F10): the next statement of this function, or of the caller when this one ends.
- **Step Into** (F11): the next statement anywhere, including inside the function called on this line.
- **Step Out** (Shift+F11): the next statement after this function returns.

Stepping past the end of the last frame stops at the next JavaScript the engine runs (the next behaviour's callback),
like a browser debugger.

While the game is stopped the simulation is stopped too; when you continue, the next frame's `dt` is clamped (at most
0.25 s, as after any long frame), so physics does not jump.

### Variables, watch and the debug console

- **Variables**: *Locals* (parameters, `this`, `let`/`const`/`var` of the function and its blocks), one *Closure (name)*
  per enclosing function, and *Module* (the file's top-level names and imports). Objects expand: own properties
  (getters are shown as `(getter)` and not run), then `[[Prototype]]`; arrays page by index; `Map` and `Set` list their
  entries. Previews read like Node's: `Player {speed: 300, jumpSpeed: 620, …}`, `Array(3) [1, 2, 3]`,
  `ƒ onUpdate(dt)`. Entities, components and vectors are ordinary objects. A `let` that is not initialised yet shows
  `<uninitialized>`.
- **Edit a value**: double-click a variable (or "Set Value") to assign it. Assigning to a `const` reports the TypeError.
- **Watch** and **hover** evaluate any expression in the selected frame, and so does the **debug console** at the bottom:
  `this.body.velocity`, `world.findByTag("coin").length`, `let n = 2; n * 3`, `{a: 1}` (an object). Calling functions
  works. While the game is running (not stopped) the console evaluates in the global scope.
- `console.log` output and script errors appear in the debug console with the file and line they came from.

### Selecting a frame

Click a frame of the call stack: the Variables view, Watch and the console switch to that frame. Frames of other
behaviours that run later are not on the stack; the stack shows the JavaScript calls that lead to the current line.

## For AIs: `script.trace`

An AI cannot press F5, and a stateful chat with a debugger is slow. `script.trace` (MCP tool `script_trace`, `factoria
call script.trace`, the editor console) is the same facility as one call: it runs the project headless, and each time a
traced line runs it records where it is, the locals and the expressions you asked for. The run is deterministic (fixed
timestep, fake platform, in-memory storage), like `perf.measure`.

Input:

```jsonc
{ "points": [ { "file": "scripts/player.js", "line": 17, "condition": "this.body.velocity.y > 0",
                "watch": ["this.body.velocity", "dt"], "log": "" } ],
  "frames": 300, "input": "", "scene": "", "maxHits": 20, "depth": 1 }
```

| Field | Meaning |
|---|---|
| `points[].file` | Project-relative script, e.g. `scripts/player.js`. |
| `points[].line` | The line (1-based). It must start a statement; otherwise the error names the nearest lines that do. |
| `points[].condition` | Optional JavaScript expression; the point records only when it is true. |
| `points[].watch` | Expressions to evaluate and record at each hit. |
| `points[].log` | If non-empty, the point is a logpoint: it records this text (with `{expression}` parts evaluated) into `logs` and records no hit. |
| `frames` | How many fixed frames to run. |
| `input` | Optional input replay file (a recorded session) to play while tracing. |
| `scene` | Optional scene to start in (default: the main scene). |
| `maxHits` | Maximum hits recorded per point; then `truncated` is true. |
| `depth` | How far objects are expanded into JSON in `locals` and `watch` (0 = short previews only). |

Output:

```jsonc
{ "hits": [ { "point": 0, "frame": 12, "file": "scripts/player.js", "line": 17, "function": "Player.onUpdate",
              "stack": ["Player.onUpdate scripts/player.js:17"], "locals": {"dt": 0.0167, "this": {"speed": 300}},
              "watch": {"this.body.velocity": {"x": 0, "y": 0}, "dt": 0.0167} } ],
  "logs": [ { "frame": 12, "file": "scripts/player.js", "line": 17, "text": "vy=0" } ],
  "errors": [], "framesRun": 300, "truncated": false }
```

`hits[].point` is the index in `points`; `frame` is the frame it ran in; `stack` lists the calls, innermost first.
`errors` lists the script errors thrown during the run (with file and line), whether or not a point was involved; it also
reports a `condition` that threw. Values are JSON: numbers, strings and booleans as such, objects as JSON objects down to
`depth` (below it, and for `undefined`, functions and the like, a short preview string); an object or array shows at most
100 entries; a `watch` expression that throws gives `"<error: ...>"`. `truncated` is true only when a point had more hits
than `maxHits`. The run starts at frame 0; `frame` counts fixed frames.

### Example: why does the player not jump?

`scripts/player.js` of the 2d-platformer template has, in `onUpdate(dt)` (line 16): the move line (17), then
`if (input.pressed("jump") && this.entity.isGrounded()) {` (18) and `this.body.velocity.y = this.jumpSpeed;` (19). The
fields are `speed = 300` and `jumpSpeed = 620`.

1. Look at what the condition sees on line 18 on the frames where the jump action is pressed:

```
script_trace {"points":[{"file":"scripts/player.js","line":18,"condition":"input.pressed(\"jump\")",
                         "watch":["this.entity.isGrounded()","this.body.velocity","this.jumpSpeed"]}],
              "frames":120,"input":"<the input.json path that play_report gave>","maxHits":5}
```

2. Read `hits[*].watch`. If `this.entity.isGrounded()` is always `false`, the body never rests on anything. Follow the
   velocity over time with a logpoint, which is cheaper than hits with locals:

```
script_trace {"points":[{"file":"scripts/player.js","line":17,
                         "log":"x={this.body.velocity.x} y={this.body.velocity.y} grounded={this.entity.isGrounded()}"}],
              "frames":300,"maxHits":50}
```

   `logs` then holds one line per frame (up to `maxHits`).

3. If the jump line (19) runs but the player does not rise, check the field with a condition to keep the answer short:

```
script_trace {"points":[{"file":"scripts/player.js","line":19,"condition":"this.jumpSpeed <= 0",
                         "watch":["this.speed","this.jumpSpeed"]}],
              "frames":120,"maxHits":3}
```

4. Fix the code, then run the same call again: the answer shows the change. When it is right, keep it as a test
   ([SCRIPTING.md](SCRIPTING.md)).

Tips: start with `depth` 1 and few watches, widen only where needed; `maxHits` keeps answers small; a point in a
function that never runs gives `hits: []` and `framesRun` equal to `frames`, which itself tells you the line is not
reached (check the `scene` and the `input`). A point on a line without a statement is an error that lists the nearest
breakable lines; a file that is not a project module is an error with the closest script names.

## Recording and replaying input

The command `input.record` records the input a running game receives, as the replay that `factoria run --input` plays.
Start it, play (or let a script or an AI drive the game), stop it:

```
factoria call --project games/x input.record '{"action":"start"}'
... play ...
factoria call --project games/x input.record '{"action":"stop","path":"replays/bug.json"}'
```

`stop` returns `{ recording: false, frames, replay }`; `path` (relative to the project) also writes the file. Stopping with
no recording running is an error that says to start one. Starting again restarts the recording. The editor records every
Play .. Stop with the same recorder (docs/EDITOR.md, "Play sessions").

- It records keys, actions pressed by name with `game.input` (`"actions"`, played back as forced actions), mouse position and buttons, gamepads (connections, buttons, axes), touches, the Back press, the
  clipboard text the game read, the answers of `http.fetch` (docs/NETWORKING.md, "Replays"), the frame times (`timing`) and
  the calendar date, so the replay plays to the same state.
  What was held when the recording started (a key, a pad button, an action forced with `game.input`) is part of frame 0.
- Frame numbers count from the start of the recording; an entry applies before its frame runs.
- Not recorded: the mouse wheel, the locked-mouse movement and typed text (`TextField`s); a key pressed and released inside
  one frame becomes a single entry. A game that depends on those does not replay exactly.
- Replay it with `factoria run --headless --input replays/bug.json --frames N` (plus `--props` when the scene needs them: props
  are not part of the replay).

## From a session to a test

`play.to_test` (MCP `play_to_test`, `factoria call play.to_test`) turns a recorded session into a test file in `tests/`,
so a playthrough that went well (or the one that showed a bug) becomes a check that runs with `factoria test`. Give it
`session` (a folder name of `.factoria/sessions/`, as `play.sessions` lists them) or `input` (a replay file of the
project, like the one above), not both.

```
factoria call --project games/x play.to_test '{"session":"20260301-101500"}'
factoria call --project games/x play.to_test '{"input":"replays/bug.json","out":"tests/bug.test.js","keys":["score","lives"]}'
```

It replays the recording in a headless engine, one input after another, each followed by `game.settle`: the time between
two inputs is not reproduced, so a bug that depends on how long the player waited between them may not reproduce (add
the wait by hand with `game.step`). Scene props the player changed (the editor's play session) are not kept. It writes
one step for each click, tap, key or action press (a key or an action held for several frames keeps its length; a
modifier held with a key is part of that key's step; a recording of more than 200 steps is refused, cut it first). A
click that hit an interactable widget is written as `game.click("<id>")`, the topmost widget under the pointer, so the
test survives a layout change; any other click is `game.click({ x, y })` and counts in `byPosition`, the part of the
test that breaks when the layout moves. `game.click("<id>")` lands on the widget's centre, so a click on a Slider that
was not near its centre is written by position too (it keeps the value the player chose). After each step the test calls
`game.settle` (waits until the game is still) and `game.expectSeen`, which compares what a player sees: the scene, the
number of errors logged, the widgets (text, value, visible, interactable) that changed since the step before, and the
`game.state` keys named in `keys`. The first expectation lists every widget, later ones only what changed.

The result is `{ path, steps, byId, byPosition, incomplete, scene, skipped, nextSteps }`. `out` defaults to
`tests/<session>.test.js`, must end in `.test.js`, stays inside the project and is never replaced unless `overwrite` is
true. `skipped` names what a test cannot replay (a pointer dragged while a button is held becomes a click where it
began, gamepads, the clipboard and `http.fetch` answers); `steps` is the number of inputs played, `recordedInputs` how
many the recording had and `stoppedAt` the step where the run stopped (`null` when it did not); `scene` is the scene the
session started in (`session.json`, else the project's main scene).

A step that could not be observed completely (a `keys` name `game.state` does not have, a UI that `ui.state` cannot list
in full, a game that never became still) is never dropped and never passes: it stays in the file with a `// INCOMPLETE:`
comment saying why, it is counted in `incomplete`, and in its place the test has a `throw new Error(...)` that names the
step, what could not be observed and how to write the test again (narrower `keys`, or the cause removed), so the test
fails there and never passes by accident. The run stops at the first such step: the file has the steps so far and that
throw, never the inputs after it (a game that never settles would otherwise spend the whole wait on each of up to 200
steps), and `stoppedAt` and `nextSteps` say where. Fix the cause and write the test again with `overwrite`. When the
game logged errors during the replay, the file starts with `game.expectErrors(...)` lines for them (the first line of
each message, at most 8 different ones: past that, `nextSteps` says the test still fails on the others), because a
test fails on an error it does not expect.

The expectations are what the game showed when the file was written, not what it should show. Read them, delete the
widgets that do not matter, run `factoria test`, then change the game: the failing step is named by its number and label
(`3: click "play"`).

## The best stretch of a session

`play.best_window` (MCP `play_best_window`, `factoria call play.best_window`) finds the most eventful seconds of a recorded
session and shows them as a grid of pictures: what the art critic should look at, and where a trailer should cut.

```
factoria call --project games/x play.best_window '{"session":"20260301-101500","seconds":6,"frames":12}'
```

It replays the session in a headless engine (the recorded input applied before each frame, which runs the fixed steps it ran when recorded: the replay's `timing`,
one step per frame without it, so every time in the result is engine time; scene props the player changed, typed text
and the mouse wheel are not reproduced) and scores every
second of engine time as a weighted sum: inputs x1, entities spawned x1 and destroyed x1 (compared between samples, ten per
second), distinct entities that moved x0.5, scene and `game.state` changes x3, widgets whose text or value changed x3,
screen change x20 (the mean absolute difference of two pictures a quarter of a second apart at 64x36, as a fraction of
full scale) and the session's marks and phases x5. The window is the `seconds` in a row (default 5, at most the session)
with the highest total; on a tie the earliest. It then replays the session again and takes `frames` pictures (default 12,
4 to 36) evenly spaced in the window, laid out in a grid with each cell's time in milliseconds, saved as
`best-window-<from>-<to>.png` in the session's folder. The same session on the same machine and graphics device gives the same window.
Each part counts at most 20 in a second of the score (the screen change at most one full-screen change), so a scene that loads
a hundred entities does not outweigh everything; `parts` reports the raw counts. What the world holds after the first frame is
the baseline (loading is not activity), and a scene change resets it: the old scene's entities are not "destroyed" and the new
one's are not "spawned" (the change itself counts as a state change). When nothing measurable happened, the window is the first
seconds and `notes` says so.

The result is `{ from, to, activity, parts, picture, frames, complete, notes }`: `activity` is the score of each second,
`parts` names each part with its weight, its total, what falls in the window and its value per second, and `frames` lists
the time of each cell. The pictures and the screen-change part need a graphics device: without one `picture` is `null`,
`parts.screenChange.measured` is `false` with the reason, and the window is chosen from the other parts (`notes` says so).
`complete` is `false`, with `incomplete` saying why, when the game asked to quit before the session ended, the session
was longer than `maxSeconds` (default 1800, at most 7200; only that many seconds, cut at exactly that many fixed steps, are replayed)
or the pictures could not be taken. If the pictures of the screen change stop working half way, it counts for no second (`notes`
says from which). The command reports progress, stops when cancelled, and checks the session folder is writable before the
second replay.

## Checking a recording

`video.check` (MCP `video_check`, `factoria call video.check`) finds what is wrong with a recording or a trailer without
anyone watching it, and `play.check` does the same for the pictures of a play session.

```
factoria run --headless --frames 600 --input replays/run.json --record-video out/run.avi
factoria call video.check '{"path":"out/run.avi","store":"steam","intended":[{"t0":0,"t1":1}]}'
```

A recording that reaches the 2 GB limit of an AVI is not lost: the file is closed with the frames it has (the sound is cut to
them), the run's report has `videoCutAtFrame` (the frame where it stopped) and a line in `problems`, and the run exits with code 2
(the same code as any video that stopped early).

It reads an `.avi` (the recording `--record-video x.avi` writes) with nothing else installed. An `.mp4`, `.mov`, `.webm`,
`.mkv` or `.m4v` is turned into a temporary Motion-JPEG `.avi` by ffmpeg first (`factoria setup ffmpeg` installs one; without
it the error says so and that an `.avi` needs none). The copy lives under `.factoria/tmp` and is deleted when the check ends;
starting ffmpeg needs the `process` capability. ffmpeg takes at most 10 pictures a second and never more than `maxFrames`
(default 3000, at most 20000), scaled to at most 1280 px wide, and the first 300 seconds of the sound.

Every finding has the time it lasts (`t0`, `t1`), the time of a picture that shows it, the rectangle in that picture, the
measured `value` against its `limit`, a `message` and a `fix`. Each finding that has a picture also has a PNG with its rectangle
drawn in red, `picture`, in `.factoria/video-check/<name of the file>/` (the folder of an earlier check of the same name is
emptied first) or in the project folder `out` names (needs the `writeProject` capability; it is not emptied). The result
adds `verdict` (`clean` or `problems`), `findingCount`, `counts` per kind and `notes`: the sampling step, a picture that
could not be read, the findings of a kind beyond the 20 listed and what was cut.

| Finding | What it means |
|---|---|
| `black`, `frozen` | A stretch of black frames, or of frames that do not change, longer than 0.5 s and 1 s. `intended` lists the fades and holds that are meant; nothing is reported inside them. |
| `low_contrast` | Text-like area below WCAG contrast 4.5:1 (3:1 for large text, 4 % of the frame height or more). |
| `text_too_small` | Text lines shorter than 12 px at the height the store's player shows the video. |
| `text_cut_off`, `outside_title_safe`, `outside_action_safe` | Text cut by the frame edge, text outside the store's title margins, UI or text outside its action margins. |
| `loudness_high`, `loudness_low` | Integrated loudness more than 2 LU over or 6 LU under the store's target. |
| `true_peak`, `clipping`, `silence` | True peak above -1 dBTP, clipped samples, a silent stretch of 1.5 s or more. |

The numbers come from a table per store (`store`: `youtube` by default, `steam`, `app_store`, `google_play`, `tiktok`,
`vertical`, `broadcast`). Only `broadcast` follows a published standard: the broadcast safe areas (action 93 % of the picture,
titles 90 %) and the EBU R128 loudness target of -23 LUFS with a true peak of at most -1 dBTP. Every other row is a convention:
a careful general value for what that kind of player draws over the picture (a control bar along the bottom, buttons along the
side of a phone player) and for the loudness web video settles at (-14 or -16 LUFS). Stores publish rules for sizes and
lengths, not safe margins, so read the store's own page before relying on a number.

The text detector finds text-LIKE areas (clusters of edges in a row with the stroke density of letters): a busy HUD or a
pattern can be taken for text, so read the picture of a finding before fixing it. At most `maxFrames` pictures are analysed
(a longer video is sampled and the notes say with which step), 24 of them are searched for text, and the sound is checked up
to its first 300 seconds. The same recording and options give the same report: nothing reads the clock.

`play.check {session?, store?, replay?, out?}` runs the picture checks on the screenshots of a session (its marks, the phases
of a `play.auto` run and the picture taken when it ended). Each finding says which one shows it in `at` ({kind, n, label,
time, note, screenshot}). The pictures are single moments, not a recording, so black and frozen stretches and the sound are
not checked. With `replay: true` it also replays the session's `input.json` headless (`factoria run --headless --frames <the
session's frames> --input ... --seed <its seed> --allow-script-errors --record-video`) and runs `video.check` on that
recording: the result's `replay` holds that report (with `replayedFrames`, the frames the recording really holds). The input is
the session's `inputFile` (default `input.json`). A classic `.avi` cannot pass 2 GB and a recording that reaches it is lost, so
the replay is drawn at most 1280 px wide (`--render-scale`, from `display.width` of `factoria.json`) and replays only as many
frames as fit at that size (estimated at 0.25 bytes a pixel plus the sound; never more than 36000); `replay.notes` gives the
size and the frames, and says when the session was cut. A replay needs the `process` capability and a graphics device. A run that
exits with a code (1 for a script error, 2 for a video that stopped early) but wrote its recording is checked, and the code and
what it printed go in `replay.notes`; one that wrote nothing is reported under `replay.error` with what it printed, the verdict
becomes `incomplete` and the result of the pictures is kept.

## Let the game play itself

`play.auto` (MCP `play_auto`, `factoria call play.auto`) plays the game with a bot, headless, for a number of GAME seconds, and writes a
session in the format of the editor's play sessions ([EDITOR.md](editor/EDITOR_REVIEW.md#play-sessions)) with `"source": "auto"`. `play.report` reads it
unchanged and `play.sessions` lists it with its ending and score. Use it after a change to see that the game still starts, plays and
ends, or to find where it gets stuck, with nobody at the keyboard.

A run keeps the newest 30 `-auto` sessions (once its own session is written it deletes the older ones) and writes its session folder
only when it is complete: the pictures wait in `.factoria/cache/play-auto-<process id>-<n>/` and move into the session at the end. A
run that is cancelled leaves no session folder, and a run that is killed leaves only its `play-auto-*` folder in `.factoria/cache/`,
which the next run deletes (when its process is gone, or the folder is more than an hour old).

```
factoria call --project games/x play.auto '{"seconds":120,"seed":7}'
factoria call --project games/x play.report '{}'
```

With `device` the bot plays the game that is open on a linked phone or simulator instead, in real time and not repeatably;
the session is written here just the same ([LIVE_EDITS.md](LIVE_EDITS.md#playauto-on-a-device)).

| Argument | Meaning |
|---|---|
| `scene` | Scene to start in (default: the main scene). Wrong names say "did you mean". |
| `seconds` | Game seconds to play at most, 0.1 to 3600 (default 60). The run ends `timeout` when they pass. |
| `seed` | Seed of the world's random numbers and of the bot (default 1). The same project, scene, seed and speed give the same input, phases, ending and numbers; only the milliseconds of the frame times differ between runs. |
| `speed` | 1 to 8 (default 1): the bot answers once per frame and each frame runs that many fixed steps, so the game runs faster for the bot to decide less often. A different speed is a different play. |
| `stuckSeconds` | Game seconds without any change before the run is stuck (default 10, or half of `seconds` when the run is shorter than 20; at most `seconds`). |
| `bot` | `auto` (default: the hook if `scripts/autoplay.js` exists, else the explorer), `hook` (an error without the file) or `explorer` (ignore the hook). |
| `screenshots` | `false` takes no pictures. |
| `closeUps` | `true` (default `false`) adds a crop of every character on screen next to each picture (below). An error with `screenshots` false. |

The hook is the game's own `scripts/autoplay.js` ([SCRIPTING.md](scripting/SCRIPTING_TESTS_TOOLS.md#the-bot-gameautoplay)); without one a generic explorer presses
the declared input actions in patterns drawn from `seed`. Draw from `bot.rng` (not `Math.random`, which would move the
game's own stream) and never read the clock: time is game time (fixed steps), and the real
clock only stops a run that takes far longer than any normal one (`aborted` after 800 real seconds, a safety net that no normal run reaches).

The result and the session hold:

- `ended` and `endedWhy`: `won` or `lost` (the hook or a `game.phase(name, { ends })` said so), `timeout`, `stuck`, `broken` (a script keeps failing, or
  something fell out of the world), `quit` (the game asked to close) or `aborted`. `score` is the last score the hook reported.
- `phases`: the scenes the run loaded and the `game.phase(name)` marks, each with its game time and a screenshot; `end.png` is the picture when it ended.
  A session keeps at most 60 phases and 40 pictures; the notes say when it dropped some.
- With `closeUps: true`, under each picture (a phase, a problem, and `endCloseUps` for `end.png`) a list `closeUps`: `[{entity, name, tags, rect, picture}]`.
  A character is the player (tag, id or name `player`), an entity tagged `enemy`, `character` or `npc`, or one with a `CharacterController3D`; it is listed when
  its bounds are on the screen, at most 8 per picture, nearest the centre first (ties by id). A 2D character is the union of the visuals (Sprite, Shape2D,
  Text, Tilemap) of the entity and its children; a 3D one without a controller is a 1.8 x 0.8 m capsule around its origin, so its crop is approximate. The
  crop is the character padded 15% and at least 64 px (design pixels, `rect` is `[x, y, w, h]`), drawn again at a size whose longest side is 256 px,
  so lines and text are sharp (above 4x zoom, as for a pixel-art sprite, the pixels are enlarged without smoothing), and saved as
  `<picture stem>-close-<n>.png` in the session folder. They count against a budget of their own, 160 per run (the pictures keep theirs, 40); the
  notes say when it was reached. `play.report` lists them with their picture as absolute paths, so the art critic can look at a character
  at a readable size instead of at a speck in the whole screen.
- The frame times, the slowest frames, the warnings, errors and script errors, as in an editor session. The frame times are the engine's simulation
  and script time per frame: a run draws only when it takes a picture (nobody watches), so they do not include rendering; measure that with
  `perf.measure`.
- `problems`: one mark for each thing found, with a screenshot and the fixed `step` it happened at.

| Problem | Found when |
|---|---|
| `stuck` | the player (an entity tagged or named `player`, else the bodies that move, else the scripts) stays put for `stuckSeconds` and nothing else changes: no new scene or `game.phase`, no new score from the hook, no entity spawned or removed, no other text on screen (a text that changes more than twice a second, like a clock, does not count as a change). |
| `menu` | the same, when there is no player and nothing moves, or a modal panel or a focused control is open: a menu with nothing the bot can press to leave it (a soft lock). |
| `exception loop` | at least 5 script errors in each of 3 game seconds in a row (a hook that throws every step counts). |
| `fall` | something pulled by gravity (a dynamic body whose scene has gravity, or a `CharacterController3D`) is far below everything else in the scene. The limit is measured again whenever the scene, its entity count or a tilemap's size changes, so a level a script generates later is fine; a top-down game without gravity never "falls". |
| `not finite` | an entity's position is NaN or infinite. |
| `hook` | `scripts/autoplay.js` could not be loaded (a syntax error, a failed import), or with `bot: "hook"` it never called `game.autoplay`. The run ends before the first step with the message in `scriptErrors`, and the explorer does not play instead. |

A run ends at its first problem. `input.json` of the session is the bot's input in the replay format, and the result's `replay` is the
command that plays it again, so a problem is reproduced without the bot: `factoria run --headless --frames N --input .factoria/sessions/<name>/input.json --seed S`.
Without a GPU (a CI machine with no display) the run still happens; it only has no pictures, and the session's `notes` say so. A graphics device
that is already in use makes `play.auto` play in a child process instead.

### Tune a level with bots: `play.tune`

`play.tune` (MCP `play_tune`, `factoria call play.tune`) answers "how hard is this level?" with numbers. You name a few fields of your
own files (a scene's enemy health, a prefab's speed, a timer) and the values to try; it plays every combination with `play.auto` and
several seeds and reports how often the bot won and how long it took, and which combination fits the target you give.

```
factoria call --project games/x play.tune '{"knobs":[{"path":"prefabs/boss.prefab.json#/components/Health/max","values":{"min":50,"max":200,"steps":4}}],"seeds":5,"seconds":120,"target":{"winRate":[0.6,0.8],"timeToWin":[30,90]}}'
```

- A knob is `path` (`<project-relative file>#/json/pointer` of a field that already exists, so its type is known) and `values`: a list
  (1 to 32 values of that type) or a range `{min, max, steps}` of numbers (both ends included).
- Every combination is played with seeds 1 to `seeds` for up to `seconds` game seconds. The most is 64 combinations and 300 runs
  (combinations x seeds); asking for more fails and says how to cut it. `scene`, `speed`, `bot` and `stuckSeconds` go to `play.auto`.
- The knobs are changed in a copy of the project in `.factoria/tune/run-<n>/` (without exports, builds, `.git` and old sessions; a
  project over 1 GB is refused) that is deleted at the end. Your files are never changed: the answer carries `best.edits`
  (`file`, `pointer`, `value`) for you to apply.
- The answer lists each combination (`won`, `lost`, `timeouts`, `winRate`, `timeToWin` = mean game seconds of the won runs, `score`,
  each seed's result) in a fixed order (the first knob changes slowest), and `best`: the fitting combination whose win rate is nearest
  the middle of `target.winRate`, or, when none fits, the closest one with `fitsTarget: false`.
- The game needs an end `play.auto` can see (the bot hook returns `{ end }`, or `game.phase(name, { ends })`). When no run ends `won` or
  `lost` the command fails and says what to add.
- `budgetSeconds` (real time, default 1800, the copy of the project counts) is a safety net: the tuning stops after the seed it is in
  and reports the combinations it finished (`budgetReached`; the one it was in is dropped and counted in `skippedCombinations`).
  A copy that cannot be removed (an antivirus holding a file) is named in `leftover`. Each run is a child process, so plan minutes, not seconds. Cancelling stops it and removes the copy.
- Project trust is per folder, so the copy has none: a project with native plugins plays without them, and `notes` says so. `scene` must be project-relative (the copy's scene is played).

## Seeing what changed

`game.screenshot_diff {a, b}` compares two screenshots in one call instead of by eye. Use it before and after an edit
(take `game.screenshot` with a `path`, change the scene or script, step, take another), or to compare a golden image of the
project with the game now. It needs no graphics device: it only reads the two PNGs, which must have the same size (capture
both with the same `scale` and `region`; a different size is an error that names both).

The result lists `regions`, largest first: the `box` `[x, y, w, h]`, the `area` in changed pixels, `meanDiff` and `maxDiff`
(0..1), and the mean RGB of those pixels `before` and `after`. `identical` is true when no pixel differs by more than
`threshold`. The `$image` is a sheet: a and b side by side with numbered boxes, then a before|after crop of the largest
regions. It is a temporary file under `.factoria/screenshots/` unless you pass `path` (a `.png` inside the project, which
needs the writeProject capability and refuses a file that exists unless `overwrite: true`; it never replaces `a` or `b`).
No picture is made when the pictures are identical.

A role that cannot write the project (the reviewer and the art critic) has no `path`, and its plain screenshots are deleted
once shown. For a before and an after it takes `game.screenshot {"keep":"before"}` and `{"keep":"after"}`: each is kept as
`.factoria/screenshots/keep_<name>.png` (a name of 1 to 32 characters a-z, 0-9, `_`, `-`; the same name replaces its file;
the newest 16 stay), and `game.screenshot_diff {"a":"keep:before","b":"keep:after"}` reads them.

Tuning: `threshold` (default 24 of 255) ignores faint changes such as filtering or dithering; `minArea` (default 16 pixels)
drops specks, which are counted in `noiseRegions`; changes a few pixels apart are one region; `maxRegions` (default 12) caps the
list, `regionCount` says how many there were. Only the 512 largest groups are merged and listed; the smaller ones beyond that
are counted in `droppedRegions` (they are not noise: raise `threshold` or `minArea` when it is not 0). For what changed between two scenes use `scene.diff`.

## Under the hood

`factoria dap` is a Debug Adapter Protocol server on stdio, which is what VS Code starts. It runs the game on the main
thread (windows must be created there on macOS) with a debugger attached; the scripts it loads are compiled from a copy
of their source with hooks added before each statement (line numbers do not change). Only a debugging run does this; a
normal `factoria run`, a test run and an export are untouched. Other DAP clients (Neovim, Emacs, JetBrains with a DAP
plugin) can launch `factoria dap` with the same launch arguments.

## What an edit changed: `scene.diff`

When a scene looks wrong after a series of edits, ask for the difference instead of reading the whole scene again.

- `scene.diff {"mark":"before"}` keeps the running scene in memory under a name (at most 8 marks; a ninth drops the oldest, the same name replaces itself; they are gone when the engine stops). After the edits, `scene.diff {"since":"before"}` lists the entities added and removed (`id`, `name`, `path`) and, for each changed entity, the components added or removed and every field change as a JSON pointer with `before` and `after` (`{"op":"replace","pointer":"/components/Sprite/color/1","before":0,"after":1}`). Arrays compare by index. The result is ordered by entity id and field name, so the same change always reads the same.
- `scene.diff {"a":"scenes/old.scene.json","b":"scenes/new.scene.json"}` compares two scene files without touching the running scene; with only `a` the file is compared with the running scene (entities a script spawned at runtime are left out).
- `limit` (entities per list, default 100) and `maxChanges` (field changes, default 200) cap the output; `counts` always has the real numbers and `omitted` says what the lists left out.
- Any of `scene.spawn`, `scene.destroy`, `scene.set_parent`, `scene.set_component` and `scene.remove_component` takes `diff: true` and returns the same shape under `diff`, for the entities that call touched. Without it the result is what it always was.

Since a mark, an entity whose edit revision did not move is not read: the result counts them as `counts.notRead` and a `note` says that `identical` then means "no edit moved a revision". The revision moves for commands, the editor, undo, script calls that patch components and for the tilemap, terrain and foliage commands that write (tilemap.set_tiles, fill, stamp, paint_terrain, retile, set_terrains, apply_rules (for the layers it changed); the terrain brushes, generate, undo and redo; foliage scatter, paint, clear, undo and redo). A command that only reads (tilemap.copy, tilemap.terrains, terrain.save) or that is refused before it writes does not move it, so an `expectedRevision` taken before it still holds. It does not move for what physics, animation and script field assignments write every frame, nor for any code that writes component memory directly without `bump_revision`. Pass `full: true` to read every entity and see all of it (slower).

Other things to know:

- Each mark holds a full JSON copy of the scene (entities with every field, defaults included), up to 8 marks. On a big scene (tens of thousands of entities, large tilemaps) that is real memory: take a mark when you need one and re-use names, which replace the old copy.
- A `scene.destroy` with `diff: true` inside a frame is applied at the end of the frame: its `diff` lists the entities as removed and carries `pending: true`.
- `scene.set_component` on `SceneSettings` returns a `diff` with a `note`: scene settings are not compared.
- A changed entity whose field changes did not all fit under `maxChanges` says how many it lost in `changesOmitted`.
- A file against the running scene leaves out the entities scripts spawned and the streamed cells, and `warningsA` / `warningsB` carry the load warnings of the files.

## Limits

- **Exported games cannot be debugged** (they hold bytecode and no instrumenter). Debug the project.
- One thread: the game. Script time is slower while debugging (expect 2-4x).
- A breakpoint in a class field initializer, a computed key or a parameter default moves to the next statement.
- Stepping over an `await` continues in the caller; the rest of the async function stops again only on a breakpoint.
- Identifiers starting with `__fa_` are reserved while debugging: do not use them in your scripts.
- Code run through `script.eval` and the engine's own preludes are not debuggable; JSON modules neither.
- Not supported: attaching to the editor's running game, restarting a frame, stepping back, data breakpoints, column
  breakpoints.

## See also

[SCRIPTING.md](SCRIPTING.md) (behaviours and tests), [EDITOR.md](EDITOR.md) (the Setup window, the Console),
[CLI.md](CLI.md) (`factoria dap`, `factoria setup vscode`), [AI_GUIDE.md](AI_GUIDE.md).

## Stack traces from a release build

A release export strips the source text, the file name each function records and the line tables from its scripts (`export.scriptDebugInfo`; module names and import specifiers stay in the bytecode), so a player's log shows frames
such as `at onUpdate (<null>:0:1)`. `script.symbolicate` reads them with the MAP file the export wrote beside the game: see
[Scripts without their map](exporting/EXPORTING_DESKTOP.md#scripts-without-their-map).
