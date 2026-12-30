Part of [EDITOR.md](../EDITOR.md): The Performance panel, the level generator, the review sheets and play sessions.

# Editor: review

## Panels > Performance
The **Performance** panel (**Panels > Performance**, or the quick open) shows where the time of a frame goes. It measures
the frames the game runs: a play session, and a single **Step**. Nothing is measured while you edit, and nothing is
measured while the panel is hidden or closed, unless **Record out of sight** is on or a play session records (that one
keeps its own numbers). While the game plays the panel takes the numbers ten times a second; stopped, it asks for no
frame.

The top of the panel is the last 600 frames as a graph, with two lines: the time of the engine's frame and, apart, what
the editor's own interface cost in the same turn of its loop (the text under the title says it too, and how much of that
is this panel). The editor's cost is not part of the game's figures. Where a headset is measured, a line marks its budget
(docs/XR.md). To look at a spike:

- The graph holds still while the pointer is on it. **Hold still** keeps it that way; press it again to follow the game.
- Click a frame, or drag over several (the arrow keys move from there, Shift widens the range). **Slowest frame** chooses
  the worst one. A table then puts the chosen frames beside the average of the whole graph: the frame, the editor's
  interface, each engine system and each script class, with the difference.
- **Compare with this** keeps what is chosen, so that the next choice is shown beside it instead of the average;
  **Stop comparing** lets it go.

Under it are the numbers of now: a line "Scripts over budget in N frames, worst X ms" once a frame's script time went
over `runtime.scriptFrameBudgetMs` (PERFORMANCE.md, "Script budgets"; the Console has the warning, category
`script.budget`, so a filter on `script` does not show it, that names the slowest callbacks), the GPU time (`n/a` with the
reason where the graphics backend has no timer queries, PERFORMANCE.md, "Finding what is slow"), input to present
(LATENCY.md), frame generation (FRAME_GENERATION.md) and memory (process, JavaScript heap, textures, audio, entities,
geometry caches). Numbers are smoothed over a few frames. Then one part at a time:

- **Systems and scripts**: the milliseconds of each engine system (physics, scriptsUpdate, render...) and a table of
  script behaviour classes sorted by milliseconds per frame, with the script path and calls per frame.
- **Threads**: a row per thread of the job pool (main, worker 1.., and `other` when a thread outside the pool ran jobs),
  with the milliseconds it spent in jobs per frame, how many jobs, its share of the frame and its slowest jobs by name
  (hover the row for the whole list). How many workers there are is `runtime.jobThreads` in factoria.json
  (PERFORMANCE.md, "Job threads").
- **Post-processing**: the passes of the screen effects of the last sampled frame (bloom, exposure, `post`...) with their
  GPU and CPU milliseconds and their total; a GPU column reads `unavailable` where the backend has no timer, and the
  effects folded into the `post` pass are not timed one by one.
- **Network**: there only while there is a multiplayer session, one just ended, or a device is linked with
  `project.live` (chosen under **Measure**). Bytes per second in and out, a row for each peer (round trip, loss, what its
  values cost, its path), the prediction corrections or rollbacks per second, and a table of what each entity, or on the
  server each field, costs. A click on an entity selects it in the Hierarchy. Rates are the average of the last two
  seconds, read twice a second from `net.info` and `net.stats`
  ([../MULTIPLAYER.md](../MULTIPLAYER.md#finding-out-what-goes-wrong)). `net.stats` is asked only while this tab is open
  (with another one, `net.info` alone says whether there is a session), so the traffic shown starts when you open it.

## Level generator
The Inspector's **Level generator** section makes a new level from a small one you drew (the command `tilemap.generate`,
AI_GUIDE.md section 9.8). It is on the level's row of the Hierarchy and on an entity with a Tilemap, folded until you open it;
**Panels > Level generator** (and the quick open) goes to it. It shows the level as a plan of coloured cells, one colour per tile (brighter for the tiles the sample marks as solid, a yellow dot where
a prefab such as a coin or an enemy would be placed; hover a cell for its glyph and tile). Nothing in the scene changes until
you keep a level.

1. **Sample.** Select an entity with a Tilemap (Hierarchy or Viewport) and press **Use the selected Tilemap**, or type the
   project-relative path of a level file (`{"rows": [...], "legend": {...}}`, the format of `scene.import_ascii`; a legend with
   prefabs brings spawn points, coins and enemies into the generated level). The level is made only of the patterns of the sample.
2. **Level.** Its size in cells and a **Seed**. **Previous seed**, **Next seed** and **Random seed** (a far seed, the same chain
   every time) generate at once (so does a new number confirmed in the Seed box: typed and Enter, stepped with the arrow keys or dragged; typing alone does not start a generation); the numbers under the buttons say how many attempts and dead ends the seed took, and the
   seeds you tried are buttons (an x marks a seed that made no level) so you can come back to one. The same sample, options and
   seed give the same level on every computer. Model, window `n`, `symmetry` and "wraps around its edges" are the arguments of
   the command; **More options (JSON)** takes the rest (`constraints`, `reachability`, `maxAttempts`...), merged over them. It cannot
   override what the section owns (`sample`, `size`, `seed`, `model`, `n`, `symmetry`, `periodic`): the section refuses such a key and says which field to use.
3. **Keep.** **Keep in the scene** builds the shown level in the open scene with `scene.import_ascii`, as the entity named in
   **Entity id** (to the right of the sample when the sample is an entity; the sample's tileset, tile size and solid tiles are
   copied) and one entity for every spawn point, coin or enemy of the sample: one undo step, and keeping again replaces the
   entity and its objects. It needs the editor in edit mode (a button that is greyed out says why when you hover it). **Save level file** writes the rows and legend as a level file instead
   (`levels/generated.json`, one row per line): `factoria call scene.import_ascii @levels/generated.json` builds it, `scene.ascii_edit`
   edits it by hand, and it can be the sample of the next generation. Save never replaces a file without asking: when the path
   already exists (a scene, `factoria.json`, `assets.json`, the sample itself...) a **Replace level file?** question offers Replace or
   Cancel, and only Replace overwrites it; the Project panel lists a newly written file at once.

**Sheet of seeds** (under the seed buttons, with how many: 2 to 16, 6 by default) makes the levels of the shown seed and the next ones
with the same options as one numbered review sheet and opens it in the assistant's panel ("Review sheets" below): pick the one you like and the section
takes that seed, sample, size and options and generates it. The sheet is made by `review.sheet` in a child `factoria` process, so the
editor keeps drawing (Cancel stops it and no sheet is made); a sample entity needs the scene saved first (the child reads the project
as it is on disk), and the sheet draws levels up to 1024 cells a side.

A generation runs in pieces of about 2 ms of each frame, so the editor and the viewport keep drawing; **Cancel** stops it. It also
stops when the section is not on screen any more (folded, the Inspector closed or behind another tab, a selection the section does
not belong to) and when you pick another sample, and loading another scene ends it quietly with a grey note instead of an error (a job belongs to the scene that started it; the last good level stays). A mistake (a
size out of range, extra options that are not JSON, a sample that cannot be found, a level the sample cannot make) is shown in red
with how to fix it, and the last good level stays on screen. The section calls the same commands as the Console
(`tilemap.generate_start` / `generate_step` / `generate_cancel`, `scene.import_ascii`, `fs.write`), so what it shows is what a script
or the AI gets for the same arguments.

**Autotest.** Section R3 of `fa_editor_autotest` imports a small level, selects it, presses Use the selected Tilemap and Generate, steps
the seed with Next and Previous seed (the first level comes back row by row), Keep (the Tilemap entity has the right size, tile size
and solid tiles, one undo step), Save level file (the file parses; saving again over it opens the Replace question, Cancel leaves the file,
Replace overwrites it) and Ctrl+Z. It is in the first shard. `fa_test_editor` covers the
model (`tools/editor/src/level_gen_model.*`) against a headless engine.

## Review sheets

AI > Review... shows the review sheets of the project (`.factoria/review/`) in the **AI Assistant** panel, in place of the
conversation (**Back**, or AI > Review... again, returns to it): N candidates (pictures, scenes, prefabs, levels, vector art,
effects) drawn as ONE picture with numbered thumbnails by `review.sheet` (AI_GUIDE.md section 9.32), answered with one number.
The AI makes them when you have to choose; the editor offers each new one (from `review.sheet`, or a sheet of candidates from
`assets.generate_image` with a `count`) in a toast with an **Open in Review** button and never takes the focus away from what you are
doing.

**In the conversation.** A sheet that a chat's run made also appears in that chat as a block with its numbered thumbnails and an
**Open sheet** button. A click on a thumbnail, or its number (**1** to **9**) while the keyboard is in the block, opens the sheet
and asks before it picks that number (a sheet already answered, or superseded, opens with the number selected and asks nothing).
The block stays with the chat across restarts.

- **The list** (on top) has the sheets still waiting for an answer first, then the answered ones, newest first in each group (the 200
  most recent). **Refresh** reads the folder again; the list also follows every `review.*` command the editor runs.
- **Sheet** shows one sheet big: fitted to the panel, or zoomed with **Zoom out**, **Zoom in** and **100%** and scrolled. Click a
  thumbnail (or press its number, **1** to **9**; the **arrows** move over the grid) to select it; hover it for its label and facts.
  **Enter**, a second click on the selected thumbnail or **Pick #n...** asks first: the confirmation lists every file the pick MOVES to the drop folder (`.factoria/review/dropped/<sheet>/`:
  the other items marked as candidates; nothing is deleted then, `review.cleanup` deletes them days later and moving one back undoes
  it), takes an optional note (at most 500 bytes, kept with the choice), and **Keep the other files where they are** records the choice
  only (`review.pick` with `drop: false`).
  **Pick** (or Enter again: the keyboard starts on that button) runs the command itself in a child `factoria` (`factoria call --project ...`, the same command the
  Console and the AI call), so the editor keeps drawing while the files move, and then shows what happened: the files moved and any
  warning. When a file of the sheet is open in another program (or another program is changing the sheets), nothing is picked and the
  panel says to close it and try again. A pick is final: an answered sheet is read-only, with its number outlined in green. What is
  picked is the sheet, number and note shown when you confirm, even if you look at another sheet meanwhile; a pick waits a moment
  while the panel is still reading pictures of that sheet. Closing the editor or opening another project waits up to 15 seconds for
  a running pick (it normally takes about a second), then stops it; a stopped pick may leave the sheet unanswered, and
  `review.info` says where it stands.
- **Compare** puts two numbers side by side, large, with their labels and facts; **The candidates' own pictures** shows the image files
  themselves (sharper than the thumbnails; other items show their thumbnail; while a pick waits or runs, which may move those files,
  it reads none of them: a picture it already has stays, the others show their thumbnail), and each side has its own Pick button.
- **History** lists the answered sheets, newest pick first: who picked which number and when, the note, and every dropped file with
  its status (`moved`: still in the drop folder; `expired`: deleted by `review.cleanup`; `gone`: moved back or deleted by hand).
  **Open** shows that sheet read-only.

A sheet of **asset candidates** (`meta.kind` `"assetCandidates"`, made by `assets.generate_image` with a `count`) shows the asset slot
it is for, and its pick runs `assets.pick` with that slot in the child `factoria`, which puts the picked file in place and records it
in `assets.json`; the editor then reloads that file, so the scene shows the new picture. Only the newest sheet of candidates of a slot
(the highest sheet number) can be picked: an older one waiting for an answer is marked *superseded* in the list and is read-only,
naming the newer sheet, and if a newer sheet appears while you pick, the panel says the pick was refused as superseded and which
sheet to open. When the `factoria` tool has no `assets.pick`, the panel says so and picks nothing: it never records the choice with
`review.pick` instead. A sheet of **level seeds** (the Level generator's Sheet
of seeds) brings the picked seed back to the Level generator.

Pictures are read and decoded off the UI thread (one upload to the GPU per frame), shrunk on upload (a sheet to 4096 pixels a side,
a candidate's own picture to 2048, a thumbnail to 512) and freed when the view stops drawing them; a picture larger than
8192 x 8192 pixels is refused from its header before it is decoded (PNG, JPG, BMP, TGA...), and a picture file other than a PNG over
32 MB is not read.

**Autotest.** Section R4 of `fa_editor_autotest` makes a sheet of four pictures through the queued command path (the toast appears and
the view does not open by itself), sees it as a block in the conversation and picks from there with a key (then Escape), opens it from
the toast and from AI > Review..., selects with 3 and the arrows, compares 1 and 2,
picks with Enter and the confirmation in a child `factoria` (the manifest records number 3, the other three files are in the drop folder), checks History
and opens the answered sheet read-only, then makes a Sheet of seeds from the Level generator in a child `factoria` and picks one,
which sets that seed. Last, `assets.generate_image` with `count` 2 and the offline `fake` provider makes a sheet of candidates for a
slot through an AI run's command registry, as an AI calls it (its toast names the slot), and the view picks number 2 with `assets.pick` in a child
`factoria`: the slot's file is the second candidate's picture and `assets.json` records it. `fa_test_editor` covers the model, the reader and the child job (`tools/editor/tests/review_tests.cpp`).

## Play sessions

Every Play .. Stop is recorded, so the AI can see what you saw. Nothing to switch on.

- **While you play**: the editor records (with the engine's `input.record` recorder, docs/DEBUGGING.md "Recording and replaying input") the input it feeds the game, the frame times, and the warnings and errors that are logged.
- **F9 marks a problem** (the status line shows "F9 marks a problem" while the game runs). The game pauses on that frame, a screenshot is taken
  and a small window asks for a one-line note. **Enter** saves the mark and the game continues; **Esc** discards it.
- **On Stop** the session is written to `.factoria/sessions/<yyyymmdd-hhmmss>/`:
  `session.json` (scene, duration, frames, frame time avg/p95/max and frames over 16.7 / 33 ms, the 10 slowest frames with entity count and
  render stats, warnings/errors, marks), `input.json` (the input in the replay format of `factoria run --headless --input`) and
  `mark-<n>.png`. Frame numbers are the same in all of them. `input.json` also keeps each frame's time and fixed-step count (`timing`), so the
  headless replay runs the very same frames: it is exact even when the editor ran slower or faster than the fixed rate. Mouse wheel and typed
  text are not recorded.
- **Tell the AI**: after Stop, if the session has marks or errors, the AI Assistant panel shows a line with an **Attach** button. The
  **Attach last play session** button next to **Attach image...** does the same at any time: it adds a short summary (performance, errors, your
  notes) to the message and the mark screenshots as pictures.
- **Let the AI play**: **Play > Let the AI Play** (or the button of the same name in the **Reports** panel, **Play > Play Sessions...**)
  runs `play.auto` ([DEBUGGING.md](../DEBUGGING.md#let-the-game-play-itself)) on the project as saved on disk: a bot plays it from the start,
  faster than real time, and finds what is stuck or broken. The panel has the game seconds the bot may play (5 to 600, 60 by default)
  and a box for the pictures. The bot runs in a `factoria` process of its own (the editor keeps the GPU), so the editor never waits: the
  panel shows the time elapsed and the last line the bot printed, and **Cancel** stops it (a cancelled run writes no session). It needs
  the `factoria` program next to the editor, or the one `FA_FACTORIA_EXE` names; if it is not found the panel says so and nothing runs.
  The menu item is disabled while the game plays or a run is going. When the run ends a toast says how it ended (won, lost, timeout,
  stuck, broken...) and how many problems it marked, and **Open report** selects the session in the panel.
  A run of an AI that works in the editor (the AI panel calls `play.auto`) is the same child process, started from the AI's own thread:
  the editor never waits for it either, and the AI panel's **Stop** kills it (a cancelled run writes no session); the Reports panel lists its
  session when it ends. While a run goes its pictures are in `.factoria/cache/play-auto-<process id>-<n>/` and move into
  `.factoria/sessions/<name>/` only when the run ends, so a cancelled run leaves no half-written session folder (a run that is killed
  leaves only its `play-auto-*` folder in the cache, which the next run deletes). A run keeps the newest 30 sessions of `play.auto`
  (`-auto` in the name) and, once its own session is written, deletes the older ones, so playing again and again does not fill the
  disk; the sessions you recorded with Play .. Stop are never deleted. A project folder with accents works; on Windows a folder with
  characters outside the system's code page (the ANSI code page of the PC's language) cannot be handed to the child process yet, and
  the run fails with an error instead of playing.
- **The Reports panel** (docked at the bottom; **Play > Play Sessions...**) has two tabs, **Play sessions** and **AI reviews**
  ([EDITOR_ASSISTANT.md](EDITOR_ASSISTANT.md#ai-assistant)). **Play sessions** lists the sessions of `.factoria/sessions/`,
  newest first; a session the AI's bot played is marked **AI** and shows how it ended, one you recorded is not. Choose a row for its
  report (how it ended, score, phases, performance, marks and notes, and their pictures). The list and the report are read in the
  background, when the panel comes into sight, when a session is written (Stop, or the end of a run) and with **Refresh**.
  - **Open in the scene** opens the scene the session was played in; under a mark that names an entity it also selects it.
  - **Attach to the AI chat** puts that session into your message, a run of the bot or not; **Copy replay command** (runs of the bot)
    copies the command that plays the bot's input again.
  - **Compare with this** keeps the session; the next one you choose is shown beside it, number by number.
  - **Delete...** (or the Delete key on the row) asks first, then removes the session folder and its pictures.
- **Attach last play session** (AI panel) picks the last session YOU played. A session of the AI's bot is attached only when you have
  none of your own, and then the editor says so (a toast, and a note in the message: "This is a session the AI's bot played with
  play.auto, not one the user played."), so the AI does not take its own bot's run for what you saw.
- **For AIs and tools**: `play.sessions` lists the recent sessions, `play.report` returns one (the latest by default) with the replay path and a `profile` section: where the time went over the session (per engine system, per script behaviour class, GPU, memory; PERFORMANCE.md).
  The report says how to replay it: `factoria run --headless --frames <n> --input .factoria/sessions/<name>/input.json`.
- **Sessions played by the bot**: `play.auto` ([DEBUGGING.md](../DEBUGGING.md#let-the-game-play-itself)) writes the same folder with `"source": "auto"`
  (phases, score, how it ended, the problems it found as marks). `play.report` and `play.sessions` read both kinds.

## Going back while you play

While the game plays or is paused in the editor, the toolbar has a time bar ([REWIND.md](../REWIND.md) says
what the engine keeps and what goes back). When Play fills the window, the bar is under Pause and Stop while the game is
paused. A narrow window shows one button that opens the list of **Moments** with the bar in it.

- **Keep this moment** keeps the game as it is now, named `moment 1`, `moment 2`...
- **The bar** goes from the oldest step still kept (left) to the newest (right). Dragging it pauses the game and shows that
  step; the text beside it says how far back it is (`now`, `-3.2 s`). Drag back to the right end to see the newest moment
  again, edits and all. **Play** (or **Step**) from an older moment goes on from there, and what came after it is gone.
- **Marks** on the bar are the moments kept by name. A click goes there; a right click offers **Go**, **Rename** and
  **Forget** (which asks again). A moment older than the bar reaches sits at its left end and can still be visited. A
  moment kept before you went back and played on differently is not drawn on the bar: **Moments** lists it as
  `another run of events`, and it can still be visited.
- **Moments** lists them with the same buttons, how far back the bar reaches, the memory it takes and the settings below.
- **F8** (Play > Step back) pauses and shows the step before. (Not Shift+F10: the editor's interface opens context menus
  with it.)

When the window has no room for the bar, one **Time bar** button opens all of it.

A moment kept at the very step the game is on is a moment too: after an edit made on that step, going to its mark
shows the game without the edit, and the right end of the bar (drag it there, or press and let go) brings the newest
moment back.

**What is kept.** The editor keeps the last 10 seconds in at most 128 MB while you play, also in a project with no
`runtime.rewind`. Turn it off with **Play > Keep the past while playing**; **Seconds** and **Memory limit (MB)** are under
**Moments**. These are preferences of this editor (saved with its window layout): they apply only to the game you are
playing in it, nothing is written into `factoria.json` and an exported game keeps nothing because of them. A project with
its own `runtime.rewind` decides its seconds and memory, and keeps the past also with **Keep the past while playing**
off. Turning it off while looking at an older moment first brings the newest one back. The memory limit is the bar's:
moments kept by name take memory of their own, which **Moments** shows apart.

When there is nothing to drag, one line in place of the bar says why (the past is not kept, a network session, a scene
loading...) and the game goes on. If a moment cannot be restored, a message says why and the game stays as it was.

A hot reload of a script or a tool drops the past and the moments kept by name, which are of the old code. A game that
was being looked at in its past goes on from the moment shown, and a message says so.

**After a jump.** Entities that do not exist at the moment shown are deselected (except those that were selected when
**Play** was pressed, which **Stop** gives back with the scene). Edits made while the game runs are lost on
**Stop**, as always. An older moment does not show the edits made after it; the newest moment still has them until you
play from an older one. Edits made while looking at an older moment last only if you play from that moment: going to
another one drops them, and the editor says so. The Console gets one line per jump; the steps played again to get there
log nothing and are not profiled. A jump ends the recording of input of the play session ([Play sessions](#play-sessions)):
`input.json` holds what was played until the first one, `session.json` says where it ends (`inputEnds`), and a problem
marked (**F9**) after that frame is shown as not replayable (`"replayable": false`). Dragging does at most one restore per editor frame, always to the
newest position of the mouse.
