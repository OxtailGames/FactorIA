[Back to the index](../README.md)

# Commands: play

## `design.review`

Since 0.61.0.

Grade play sessions against game-design rules (stuck, broken, slow first stage, lopsided pacing, too easy, too hard, perf) with the evidence and what to fix.

Capabilities: read

Reads recorded play sessions (the latest by default; `session`, `sessions` or `last` pick others) and applies the rule table: each finding has a rule id, a severity (error, warning, info), the session and phase, the numbers it is based on, a fix and the section of docs/GAME_DESIGN.md it comes from. Run play.auto first, several seeds for a set. Changes nothing. Example: {"last":3}.

Rules: D01 ended broken; D02 ended stuck; D03 script errors; D04 problem marks (fall, menu, not finite, exception loop, hook); D05 the first stage change (second phase) comes after 30 s of game time; D06 a long run with no game.phase marks (info); D07 a phase at least 20 s long and over 4 times the median of the other phases; D08 p95 frame over 33.3 ms; D09 a frame over 200 ms; D10 at least 3 play.auto sessions, every one won with no error or warning (too easy, info); D11 at least 3 play.auto sessions lost or timed out and none won (too hard, or the bot has no hook; stuck, broken, aborted and quit runs do not count; ignore it for an endless game). D12 a session recorded in the editor, which has no end state (info). Returns {sessions, graded, verdict (ok, warnings, errors), counts, findings: [{rule, name, severity, sessions, phase?, evidence, fix, doc}], note}. A bot is not a person: a clean verdict means the build works and its numbers are sane, not that the game is fun.

| Argument | Type | Required | Description |
|---|---|---|---|
| `session` | string | no | One session folder name from play.sessions. Cannot be combined with sessions or last. |
| `sessions` | array | no | Session folder names to grade together (a set of play.auto runs, to find too easy and too hard). |
| `last` | integer | no | Grade this many of the newest sessions. Default (when no session is picked): 1, the latest. Cannot be combined with session or sessions. |

## `play.auto` (modifies state)

Since 0.18.0.

Let the game play itself, headless and fast, and write the run as a play session: phases, score, how it ended, problems found, pictures.

Capabilities: read, state

Run this after you build a feature and BEFORE you ask the user to play: it plays the game with nobody at the keyboard and tells you whether it can be finished, where it gets stuck and what breaks. A second headless engine in this process (fake platform, in-memory saves, fixed 1/fixedHz steps, the same `seed` plays the same game) plays up to `seconds` GAME seconds. The bot is the game's own: scripts/autoplay.js calls game.autoplay(fn) and fn(bot) answers, every step, the input actions to hold (docs/SCRIPTING.md, "The bot"; the project templates ship one that finishes their sample level). Without that file a generic explorer holds the declared input actions in seeded patterns (and taps the menu actions when the scene has buttons), so any game still gets smoke-played; bot "explorer" forces it. Example: {"seconds":120,"seed":7} or {"scene":"scenes/level2.scene.json","bot":"explorer","speed":4}.

The run ends with `ended`: "won" or "lost" (the hook returned { end } or the game called game.phase(name, { ends })), "timeout" (the seconds passed), "quit" (the game quit), "stuck" (nothing moved and nothing changed for stuckSeconds, or a menu has nobody to press it), "broken" (a script raised errors every second for 3 seconds, something pulled by gravity fell out of the world, a position became NaN, or scripts/autoplay.js could not be loaded) or "aborted" (a real-time safety net of 800 seconds, far above any normal run). Each problem becomes a mark with its `kind`, the `step`, a screenshot and a one-line note. The session is written to .factoria/sessions/<name>/ with "source": "auto" next to the editor's: session.json (perf, spikes, warnings, errors, marks, `phases` = the scenes and the game.phase("boss") marks with their game time and a screenshot, `score`, `ended`, `endedWhy`, `notes`, `scriptErrors`, `auto`), input.json (the bot's input in the replay format) and the pictures. Returns {session, dir, ended, endedWhy, score, gameSeconds, steps, frames, bot ("hook" or "explorer"), seed, speed, phases, problems, scriptErrors, warningsAndErrorsLogged, notes, avgFrameMs, maxFrameMs, screenshots, endScreenshot, replay, next, and with closeUps: closeUps (the count), endCloseUps} and the picture of the end ($image). Read the details with play.report {session}; replay the problem with the `replay` command (factoria run --headless --input ... --seed ...). Without a GPU the numbers, phases and marks are complete and `notes` says there are no pictures (a Linux machine without a display needs Mesa's EGL, llvmpipe). From the editor or any process that already uses the graphics card the command runs `factoria call play.auto` in a child process. The result never depends on how fast the machine is.

With `device` the bot plays the game open on a linked device, in real time (`speed` is 1): from what it shows, or from the start of its scene with `restart`, until it ends, `seconds` of game time pass or the call is cancelled. The session is written on this computer; its run is not repeatable and has no replay command (docs/LIVE_EDITS.md, "Commands on a device").

| Argument | Type | Required | Description |
|---|---|---|---|
| `scene` | string | no | Project-relative scene to start in (default: the project's mainScene). |
| `seconds` | number | no | How many GAME seconds to play at most (simulation time: steps / fixedHz, never the clock). The run ends "timeout" when they pass. Default 60. |
| `seed` | integer | no | Seed of the world's random numbers, of the explorer and of bot.rng in the hook: the same seed plays the same game. Default 1. |
| `speed` | integer | no | Fixed steps run per frame. The bot answers once per frame, so 4 plays about four times as much game time per second of real time, with a coarser bot. Replays keep the same timing. Default 1. |
| `stuckSeconds` | number | no | Game seconds without the player (or whatever can move) moving and without a scene, phase, score or menu-focus change before the run is called stuck. Must not be more than seconds. Default 10, or half of seconds when the run is shorter than 20. |
| `bot` | string ["auto","hook","explorer"] | no | auto: scripts/autoplay.js when the project has one, else the generic explorer. hook: the file is required (error without it). explorer: ignore the file and press the declared actions in seeded patterns. Default "auto". |
| `screenshots` | boolean | no | Take a screenshot per phase, per problem and at the end (needs a GPU; without one the session says so in its notes). false: numbers only, a little faster. Default true. |
| `clients` | integer | no | Several players: the run is the server and this many client engines join it in the same process over links in memory, each with its own bot (bot.client is 1, 2...; the server is 0). The game's own net.host counts (its mode too); a game that does not host when it starts is hosted by the run. The result adds net, clients (one per player, with its timeline in <session>/client-<n>), differences and netProblems (docs/MULTIPLAYER.md, "Playing with several"). At most 3 in a rollback or lockstep match. |
| `mode` | string ["replicate","rollback","lockstep"] | no | With clients: the mode the run hosts with when the game does not call net.host itself (default replicate). |
| `net` | object | no | With clients: a bad network between them, one way per link and in each direction. |
| `closeUps` | boolean | no | true: next to each picture, a crop of every character on screen so an artist or art critic sees them at a readable size: the player (tag, id or name player), entities tagged enemy, character or npc, and entities with a CharacterController3D; only those whose bounds are inside the view, at most 8 per picture, nearest the screen centre first. Each crop is padded 15%, at least 64 px, drawn again at 256 px on its longest side (sharp, nearest-neighbour above 4x zoom) and saved as <picture stem>-close-<n>.png; the picture's entry (phase, problem, endCloseUps) lists closeUps [{entity, name, tags, rect [x,y,w,h] in design pixels, picture}]. The crops have a budget of their own (160 per run; the notes say when it is reached). Needs screenshots (an error with screenshots false). Default false. |
| `device` | any | no | Run it on a game linked to project.live: a devices.list id or ref, or "any". |
| `restart` | boolean | no | With `device` only: load the scene again and seed the world with `seed` before the bot starts; without it the run starts from what the game shows now. Default false. |

## `play.best_window` (modifies state)

Since 0.50.0.

Find the most eventful stretch of a recorded play session and show it as a grid of frames (for the art critic and for trailers).

Capabilities: read, writeProject

Replays a recorded session (play.sessions lists them) headless, scores every second of engine time (inputs, entities spawned, destroyed and moved, scene and widget changes, screen change, marks), picks the `seconds` in a row with the highest total (the earliest on a tie) and shows `frames` pictures of it as a grid saved in the session folder. The same session on the same machine and graphics device gives the same window. Needs a graphics device for the pictures. Example: {"session":"20260131-142500","seconds":6,"frames":12}. docs/DEBUGGING.md, "The best stretch of a session".

The score of a second is a weighted sum: inputs x1 (clicks, taps, key and action presses, Back), spawned x1 and destroyed x1 (entities that appeared or disappeared between two samples, 10 per second), moved x0.5 (distinct entities that moved more than 0.05 units between samples), stateChanges x3 (the scene and the keys a game adds to game.state that changed, 4 samples per second), uiChanges x3 (widgets that appeared, disappeared or changed text or value), screenChange x20 (the mean absolute difference of two pictures 0.25 s apart, at 64x36, as a fraction of full scale: a picture that changed completely is 20) and marks x5 (the session's marks and phases). Each part counts at most 20 in a second (the screen change at most one full-screen change), so one big moment does not outweigh everything; the `parts` report the raw counts. What the world holds after the first frame is the baseline (loading is not activity), and a scene change resets it: the entities of the old scene are not counted as destroyed nor those of the new one as spawned (the scene change itself counts as a state change). The window is clamped to the session. The session is replayed a second time to take the pictures, evenly spaced in the window, each cell labelled with its time in milliseconds of the session, saved as best-window-<from>-<to>.png. Without a graphics device the window is chosen from the other parts and the result says so (`notes`, parts.screenChange.measured false, picture null). Time is engine time: the fixed steps each frame ran when it was recorded (the replay's timing; one per frame without it). Not reproduced: scene props the player changed, typed text and the mouse wheel. `maxSeconds` (default 1800, at most 7200) is the longest stretch replayed, in seconds of engine time, cut at exactly that many fixed steps. When nothing measurable happened the window is the first seconds and `notes` says so. The command reports its progress and stops when cancelled. complete is false, with `incomplete` saying why, when the game asked to quit before the session's end, the session was cut, or the pictures could not be taken. Returns {session, scene, from, to (seconds of the session), seconds, replayedSeconds, activity (the score of each second), activityOfWindow, parts: {inputs, spawned, destroyed, moved, stateChanges, uiChanges, screenChange, marks: {weight, measured, total, inWindow, perSecond}}, picture (project path or null), frames: [{at (seconds), frame, cell}], complete, incomplete?, notes, $image}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `session` | string | yes | Name of a recorded play session (the folder under .factoria/sessions/ that play.sessions lists). |
| `seconds` | integer | no | Length of the stretch to find, in seconds of the session. A session shorter than this gives the whole session. Default 5. |
| `frames` | integer | no | How many pictures the grid has, evenly spaced in the window and each labelled with its time. Default 12. |
| `maxSeconds` | integer | no | The longest stretch of the session to replay, in seconds of engine time (cut at exactly that many fixed steps); a longer session is replayed up to there and the result is complete:false. This is the replay's time budget. Default 1800. |

## `play.check` (modifies state)

Since 0.52.0.

Check the screenshots of a play session (and, with replay, a recording of its input) for unreadable text and text outside a store's safe margins.

Capabilities: read, state

Runs the checks of video.check on the pictures a play session took: its marks, its phases (play.auto) and the end of the run. Each finding names the mark, phase or end picture that shows it (`at`) and has a PNG with the rectangle drawn. With `replay: true` it also replays the session's input.json headless (the same frames and seed, `factoria run --headless --record-video`) and runs video.check on that recording, so black and frozen stretches and the sound are checked too; that needs the `process` capability and a graphics device, and is drawn at most 1280 px wide and bounded by the session's frames and what an .avi holds. `session` defaults to the latest (play.sessions lists them). Example: {"session":"20260131-142500","replay":true}.

The pictures are single moments, not a recording, so a black or frozen stretch is only found in the replay. A replay that fails (no graphics device, the game quit early) is reported under `replay.error` with its hint and makes the verdict "incomplete"; the pictures' result is kept. A replay that ends with an error code but wrote its recording is checked and the code goes in the notes. A longer session is replayed up to the frames an .avi holds (replay.notes says how many). Returns {session, store, verdict (clean, problems or incomplete), findingCount, screenshots: {pictures, findings: [{kind, ..., at: {kind, n, label, time, note, screenshot}, picture}], counts, notes, folder}, replay?: {the report of video.check, or error}, $image}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `session` | string | no | Session folder name from play.sessions. Default: the latest. |
| `store` | string | no | Where the game's video goes: youtube, steam, app_store, google_play, tiktok, vertical or broadcast. Default "youtube". |
| `replay` | boolean | no | Also replay the session's input headless, record it and run video.check on the recording. Default false. |
| `out` | string | no | Project folder for the finding pictures (needs writeProject, never inside .git or .factoria). Default .factoria/video-check/<session>/. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |

## `play.report`

What happened while the game was played (by the user or by play.auto): perf, spikes, warnings/errors, the problem marks and screenshots.

Capabilities: read

Call it when the user says they played the game and saw problems (slow, ugly UI, bugs), and after play.auto. Example: play.report {"mark":2}

Returns the session.json content (perf: avg/p95/max frame ms and frames over 16.7/33 ms; profile: where the time went, per engine system, per script behaviour class (ms and calls per frame, slowest first), GPU ms or null + reason, memory, overBudget ([{name "scripts", limitMs, frames, maxMs}]: the frames whose script time went over runtime.scriptFrameBudgetMs); loading: timeToFirstFrameMs, each scene's loadMs (from the start of its load to the end of the first frame after it), files and bytes, slowestAssets (kind, path, bytes, readMs, decodeMs) and reads (count, bytes, fromPack, packStoredBytes): this machine's times, rounded, to compare runs, never a pass or a fail; spikes: slowest frames with entity count and render stats; logs: warnings and errors (a `script.budget` warning names the slowest script callbacks of a frame over that budget; it is logged also when the profiler is off); marks: frame, time, note and screenshot path, 1-based `n`; for a play.auto session (`source` "auto") also `kind` and `step` of each problem the bot found, `phases` (scenes and game.phase marks with their time and screenshot), `score`, `ended` (won, lost, timeout, stuck, broken, quit, aborted) with `endedWhy`, `endScreenshot`, `notes` and `auto` (seed, speed, bot, stuckSeconds); a session played with play.auto {closeUps:true} also lists under each picture (a phase, a mark, and `endCloseUps` for the end one) `closeUps`: [{entity, name, tags, rect:[x,y,w,h] in design pixels, picture (absolute path of the crop)}]), `replay` (the input file, absolute path) and `replayHow`. The result carries ONE picture ($image): the screenshot of mark `mark` (default 1) or, with `phase`, of that phase; a play.auto session without marks shows the picture taken when the run ended. Call again with mark 2, 3... or phase 1, 2... to see the others. `session` defaults to the latest (see play.sessions).

| Argument | Type | Required | Description |
|---|---|---|---|
| `session` | string | no | Session folder name from play.sessions. Default: the latest. |
| `mark` | integer | no | Which mark's screenshot to attach as the picture. Default 1 (when the session has marks). |
| `phase` | integer | no | Attach the screenshot of this phase (1-based, play.auto sessions) instead of a mark's. Cannot be combined with mark. |

## `play.sessions`

List the recent play sessions (recorded by the editor on Play .. Stop, or by play.auto), newest first.

Capabilities: read

Each session is a folder .factoria/sessions/<yyyymmdd-hhmmss>/ written when the user pressed Stop in the editor, or <yyyymmdd-hhmmss>-auto/ by play.auto (`source` "auto"; those rows also carry `ended` and `score`). Rows have a short summary: source, scene, duration, frame time p95/max, number of warnings/errors and the marks (the user's notes, or the problems the bot found). Call play.report {session} for the details and screenshots. Example: play.sessions {"max":5}

| Argument | Type | Required | Description |
|---|---|---|---|
| `max` | integer | no | How many sessions to list. Default 10. |

## `play.to_test` (modifies state)

Since 0.49.0.

Turn a recorded play session into a factoria:test file: each click, tap, key or action becomes a step that waits until the game is still and checks what the player sees.

Capabilities: read, writeProject

Plays a recorded session (play.sessions lists them; the editor's Play and play.auto write them) or an input replay file in a second headless engine and writes tests/<name>.test.js. At every click, tap, key press, action press or Back press it writes a step: a click or tap on an interactable widget becomes game.click("<widget id>") (the topmost widget under the pointer), a click on anything else becomes game.click({ x, y }) ("by position", counted in byPosition: it breaks when the layout moves), keys and actions become game.tapKey / game.keyDown / game.press. After each step the test calls game.settle (waits until nothing moved for 200 ms of engine time) and game.expectSeen with what the game showed: the scene, the error count, the widgets that are new or changed since the step before (id, text, value, visible, interactable) and the game.state keys you named in `keys`. Step 0 loads the scene and lists every widget. docs/DEBUGGING.md, "From a session to a test".

The test is a record of what the game did when it was written, not of what it should do: read it, drop what does not matter, and write it again with overwrite after a deliberate change. A step that could not be observed completely (a widget list ui.state could not finish, a key game.state does not have, a game that never settles) is never dropped and never passes: it stays in the test as a throw that names the step, what could not be observed and how to write it again, and is counted in `incomplete`. Holds longer than 2 frames keep the key down for as many frames; two inputs held at the same time are played one after the other; gamepad input, the clipboard and http answers are not turned into steps (`skipped` and nextSteps say so). The recorded inputs are played one after another, each followed by game.settle: the time between two inputs is NOT reproduced, so a bug that depends on how long the player waited may not reproduce. The first incomplete step stops the run (the steps so far and that throw are written; `stoppedAt` says where). A click on a Slider that is not near its centre is written by position, since game.click("id") clicks the centre. Scene props the player changed are not kept. The errors the game logged during the replay become game.expectErrors lines. A recording of more than 200 inputs is refused. Refuses to overwrite an existing file unless overwrite is true. Example: {"session":"20260131-142500","keys":["score"]}. Returns {path, steps (the inputs played), recordedInputs, stoppedAt (null, or the step where an incomplete one stopped the run), byId, byPosition, incomplete, nextSteps, scene, skipped}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `session` | string | no | Name of a recorded play session (the folder under .factoria/sessions/ that play.sessions lists). Give exactly one of session and input. |
| `input` | string | no | Project-relative input replay file ({"frames": {...}}, what input.record or factoria run --input uses). The test starts in the project's main scene. Give exactly one of session and input. Path the command reads. |
| `out` | string | no | Project-relative file to write; must end in .test.js. Default: tests/<session>.test.js (tests/<file name>.test.js for an input file). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `keys` | array | no | game.state keys to watch and to check after every step, such as "score" (a dotted name reaches inside one). Default: none; the test checks the scene, the widgets and the error count. |
| `overwrite` | boolean | no | Replace the file when it exists. Without it an existing file is an error, so a test you edited is never lost. Default false. |

## `play.tune` (modifies state)

Since 0.55.0.

Let bots tune a level: try values of numbers in your scenes and prefabs, play each combination with several seeds (play.auto) and report the win rate and time to win, and the values that fit your target.

Capabilities: read, state

Use it to find the enemy health, speed or timer that makes a level winnable about as often as you want. Each knob is {path: "<file>#/json/pointer", values: [..] or {min, max, steps}}: a field that already exists in a project file (a scene, prefab or settings JSON). Every combination of the values (at most 64, at most 300 runs: combinations x seeds) is played by play.auto with seeds 1..`seeds` for up to `seconds` GAME seconds, each in a child process. The knobs are changed in a temporary copy of the project in .factoria/tune/run-<n>/ (without exports, builds, .git and old sessions), which is removed at the end: the project is never modified.

Returns {combinations: [{index, values, runs, won, lost, timeouts, other, winRate, timeToWin (mean game seconds of the won runs, null without a win), score, fits, seeds}], fits, best: {index, fitsTarget, edits: [{file, pointer, value}]}, budgetReached, skippedCombinations, next, notes?, leftover?}. `target` is {winRate: [low, high], timeToWin?: [low, high]}: `best` is the fitting combination with the win rate nearest the middle of the range (the first one on a tie), or the closest one when none fits (fitsTarget false). Apply `edits` yourself. The game needs an end play.auto can see (the bot hook returns { end }, or game.phase(name, { ends }), docs/SCRIPTING.md "The bot"): when no run ends won or lost the command fails and says so. The result depends on the game and the seeds, never on the speed of the machine; `budgetSeconds` (default 1800, real time) is a safety net (it counts the copy of the project) that stops after the current seed, drops the combination it was in (counted in skippedCombinations) and reports the finished ones; `leftover` names a copy that could not be removed. Example: {"knobs":[{"path":"prefabs/boss.prefab.json#/components/Health/max","values":{"min":50,"max":200,"steps":4}}],"seeds":5,"seconds":120,"target":{"winRate":[0.6,0.8]}}. Details: docs/DEBUGGING.md, "Tune a level with bots".

| Argument | Type | Required | Description |
|---|---|---|---|
| `knobs` | array | yes | The numbers to tune. |
| `target` | object | yes | What a good level looks like. |
| `seeds` | integer | no | Each combination is played with seeds 1..seeds. Default 3. |
| `seconds` | number | no | Game seconds one run plays at most (play.auto's seconds). Default 60. |
| `scene` | string | no | Project-relative scene to start in (play.auto's scene; default the mainScene). |
| `speed` | integer | no | play.auto's speed: fixed steps per frame. |
| `bot` | string ["auto","hook","explorer"] | no | play.auto's bot. |
| `stuckSeconds` | number | no | play.auto's stuckSeconds. |
| `budgetSeconds` | number | no | Real seconds the whole tuning may take; a safety net that counts the copy; it stops after the current seed and reports the finished combinations. Default 1800. |

