[Back to the index](../README.md)

# Commands: script

## `script.errors`

List script errors (load/runtime) and scene load problems.

Capabilities: read

Cleared by scene.load, scene.reload and script.reload. Example: script.errors {}

| Argument | Type | Required | Description |
|---|---|---|---|
| `device` | any | no | Run it on a game linked to project.live: a devices.list id or ref, or "any". |

## `script.eval` (modifies state)

Evaluate JavaScript in the running game context (REPL) and return the value, or call an exported function of a module.

Capabilities: read, state

The last expression is returned as JSON. Example: script.eval {"code":"world.find('player').get('Transform').position"}. With `module` (a project path such as scripts/game/rules.js) and `call` (the name of an exported function, "default" for the default export) it imports the module and returns what the function returns, passing `args` (a JSON array) as its arguments; it needs no scene, so a pure module (no engine state) can be run on its own. An async function is awaited if it settles without time passing. Before the import, every loaded module whose file changed on disk is re-imported (like script.reload), so an edit shows at once. Example: script.eval {"module":"scripts/game/rules.js","call":"price","args":["wood",3]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `code` | string | no | JavaScript source. Required unless `module` is given. |
| `module` | string | no | Project path of a script module to import (scripts/game/rules.js); use with `call`. |
| `call` | string | no | Name of the exported function of `module` to call ("default" for the default export). |
| `args` | array | no | Arguments (JSON values) for the call. |
| `device` | any | no | Run it on a game linked to project.live: a devices.list id or ref, or "any". |

## `script.reload` (modifies state)

Re-import script modules edited on disk and restart the behaviours (the world is kept).

Capabilities: read, state

scene.load and scene.reload already re-import every module whose file changed (by modification time) and clear the script errors; use this to do the same without reloading the scene (entity state is kept, onStart runs again), or with `force` to re-import every module even if no file changed. Example: script.reload {}

| Argument | Type | Required | Description |
|---|---|---|---|
| `force` | boolean | no | Re-import all modules, not only the changed ones. Default false. |

## `script.symbolicate`

Since 0.43.0.

Turn a stack trace from a shipped game back into files and lines, with the export's script map.

Capabilities: read

A release export built without script debug info (export.scriptDebugInfo false, the default for --release) writes <game>-<platform>.scriptmap.json beside the export. A stack trace in a player's log then reads "at onUpdate (<null>:0:1)"; this reads it with the map: {map, trace}. `trace` is text with one or more such lines (a whole log is fine: the frames are found in it). Returns {build, frames: [{traceLine, name, status: resolved|probable|ambiguous|unknown|otherBuild, file, line, column, function, candidates}], resolved, probable, ambiguous, unknown, otherBuild, trace (the text with each frame rewritten), notes}. A frame gives the function's DEFINITION line, not the line that failed: the line table is not shipped. A name several functions share lists them as candidates, narrowed by the frame that called it, only when that frame's module is known: otherwise every candidate is listed and the frame is marked ambiguous, with a note that says why. Example: {"map":"build/export/my-game-linux.scriptmap.json","trace":"TypeError: x is undefined\n    at onUpdate (<null>:0:1)"}.

Another build: when the trace names one build and it is not the map's, the call fails with "no map for this build" (pass the map of that build); when a log names several builds, the frames after another build's `script build <id>` line come back as status otherBuild with a note naming the map to use, and the rest are resolved. Why only the definition line: QuickJS stores the file name each function records and its line table in its debug info, and that is what the export strips (module names and import specifiers stay in the bytecode), so what a frame keeps is the function's own name. The map holds, per module, its path and imports and, per function, its name, line and column (from the debugger's parser), and the id of the build (the game logs "script build <id>" once at start, and the pack holds the same id). A module that uses import() or import.meta keeps its debug info and shows its file and line as it is. Anonymous functions are all called <anonymous>. See docs/EXPORTING.md, "Scripts without their map".

| Argument | Type | Required | Description |
|---|---|---|---|
| `map` | string | yes | Path of the .scriptmap.json the export wrote (absolute, relative to the current folder, or relative to the project). At most 64 MB. |
| `trace` | string | yes | The stack trace, or a log that holds one or more: lines like "    at onUpdate (<null>:0:1)". A line "script build <id>" in it is checked against the map's build. At most 8 MB. |

## `script.trace`

Since 0.2.0.

Debug scripts: run the game headless and record the stack, locals and watch expressions each time chosen lines run.

Capabilities: read

The way to find out WHY a script misbehaves without an IDE. Runs the project headless for `frames` fixed steps (a second engine in this process, fake platform, in-memory storage, fixed dt: the same input gives the same answer) with the scripts instrumented, and at each traced line records what is there instead of stopping. A point is {file, line, condition?, watch?, log?}: `file` a project-relative script, `line` a line that starts a statement (an error names the nearest ones when it does not), `condition` a JavaScript expression that must be true for the point to record, `watch` expressions evaluated at every hit, `log` a message with {expression} parts that turns the point into a logpoint (it writes into `logs` and records no hit; cheaper than a hit with locals). Example: {"points":[{"file":"scripts/player.js","line":17,"condition":"dt > 0","watch":["this.body.velocity"]}],"frames":120,"maxHits":5}.

Returns {hits: [{point (index in points), frame (0-based fixed frame), file, line, function (e.g. Player.onUpdate), stack (innermost first, "fn file:line"), locals: {name: value}, watch: {expression: value}}], logs: [{frame, file, line, text}], errors (script errors raised during the run, scene problems, conditions that threw), framesRun, truncated}. Values are JSON: numbers, strings and booleans as such; objects are expanded `depth` levels (0 = a short preview string, 1 = the fields as JSON with nested objects as previews); an expression that throws gives "<error: ...>". After `maxHits` hits of a point it stops recording and `truncated` is true. A point in code that never runs gives no hits (check `scene` and `input`). Debugging slows the scripts 2-4x. See docs/DEBUGGING.md.

| Argument | Type | Required | Description |
|---|---|---|---|
| `points` | array | yes | The lines to trace. |
| `frames` | integer | no | How many fixed frames to run. Default 300. |
| `input` | string | no | Project-relative input replay JSON (a recorded session, play.report gives the path) applied during the run. |
| `scene` | string | no | Start scene (default: the project's mainScene). |
| `maxHits` | integer | no | Hits (or log lines) recorded per point; one more sets truncated and the point stops recording. Default 20. |
| `depth` | integer | no | How far objects in locals and watch are expanded into JSON (0 = previews only; nested objects beyond the depth are previews). An object shows at most 100 entries. Default 1. |

## `storage.clear` (modifies state)

Since 0.4.0.

Delete one storage key (`key`) or all of them (`all`) from the game's memory and from the save folder.

Capabilities: read, state, writeProject

Use it to reset a game to a first run without a shell `rm` (fs.delete refuses .factoria/). `key` is the key as the game wrote it ("run.current", see storage.list); `all: true` removes every key and every key file, including damaged ones. Give exactly one of them. The key files in the save folder go whatever the storage mode is. Returns the removed keys. A scene that already read the key keeps its own copy: scene.reload afterwards. During project.test it only clears the test's in-memory storage. Example: storage.clear {"key":"run.current"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `key` | string | no | The storage key to remove (see storage.list). |
| `all` | boolean | no | Remove every key instead of one. Default false. |

## `storage.list`

Since 0.4.0.

List the keys of the game's save storage (storage.set): the ones the running game holds and the key files in the save folder.

Capabilities: read

Shows what `storage.get/set` keeps for this project: each key with `inMemory`, `onDisk`, `compressed`, `encrypted` and `bytes`, the storage `mode`, and the `dir` (<user dir>/storage, one JSON file per key) that the editor and `factoria run` write to. `factoria mcp` and `factoria call` keep the game's storage in memory (--persist-storage opts in), but this command still lists the key files on disk, so a stale save left by the editor or a play run (a "Continue" button that should not be there) is visible. `project.test` runs every test file on its own fresh in-memory storage and never reads or writes the save folder, so a stale save cannot change a test result. `damaged` lists key files that do not parse or, for an encrypted one, do not authenticate (edited, damaged, or written with another storage.encryptionSecret; a `reason` (keyLost, counterLost, rolledBack, unavailable, busy) says that the secret store, not the file, kept it from opening). A sealed key also has `keyVersion` (1: the key of the project's secret alone, 2: mixed with a key of the system's secret store) and `rollback: true` when its writes are counted. Example: storage.list {}

