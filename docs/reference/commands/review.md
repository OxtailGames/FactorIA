[Back to the index](../README.md)

# Commands: review

## `review.build_to` (modifies state)

Since 0.50.0.

Build or change a scene towards a reference picture or video: a loop of review.fix_step, each step kept only if it wins a blind A/B, under a budget, until the differences stop falling.

Capabilities: read, writeProject, network, process, spend

Spends model calls and changes the project (docs/ai-guide/AI_GUIDE_RECIPES_PRODUCTION.md, "Compare with a reference"). The reference is a target for look and layout: nothing of it is copied into the game. A checkpoint "review.build_to start" is made first, then up to maxSteps times review.fix_step runs (each step has its own checkpoint and a blind A/B that keeps or restores it). Above limits.askAboveUsd, or with a price that is not known, and without `approved`, it returns {needsApproval, message, plan, next} and does nothing: show the plan to the user and pass approved:true only when they say yes.

Each step: review.compare measures, the artCritic words ONE fix, the artist applies it. After a step that was not kept the next one fixes the next biggest difference instead of the same one. The run stops when maxSteps are done (stoppedBecause max_steps), the budget is spent (budget), the total of the measured severities did not fall for 2 kept steps in a row or 3 steps in a row were not kept (plateau), nothing measurable is left to fix (nothing_to_fix), a step failed (step_failed, its error in `error`) or the run was cancelled (cancelled): the project is then the state after the last kept step, except when the restore of the step failed (error code restore_failed): the project then holds the artist's edit, the state after the last kept step is the step's checkpoint named in `error` and startCheckpoint undoes the run. What a failed or cancelled step spent counts in totalCostUsd and in the budget. The estimate (maxSteps x a step: the critic's wording, two judge answers and the artist's turns) above limits.maxCostUsd is an error. In the editor the user answers a card instead of `approved`. A run makes at most 1 + 2 x maxSteps checkpoints and the project keeps the newest 30, so maxSteps is at most 14: the start checkpoint is never evicted by its own run. A gameplay video reference gives layout, camera, HUD and motion through its brief. Arguments: reference (a project picture or .mpg video, or an authority name; as review.compare), scene, at (ONE moment in engine seconds, default 0), maxSteps (1..14, default 6), maxCostUsd (the most the whole run may spend; each step gets what is left; a step's two judge answers are not counted inside that step's own cap, but they count in totalCostUsd and in what the next steps get; the artist's last call can pass it, so the run can cost a little more; 0 or none: the project's limit, else only maxSteps bounds the run; a model whose price is not known counts as 0, so then only maxSteps does), maxTurns (the artist's per step, default 12), approved. Result: {steps:[{i, dimension, outcome, kept, totalBefore, totalAfter (the project's total after the step: the same as totalBefore when it was not kept), attemptedTotal, costUsd, picture, instruction, fixDir, checkpoint}], stoppedBecause, startCheckpoint, totalCostUsd, estimate:{usd, basis}, reference, start:{picture, differences, total}, final:{picture, differences, total}, dir (.factoria/review/build-NNNN/ with sheet.png: the reference and the game at the start and after each step, tiles numbered 0 = start, 1.. = steps, and build.json), warnings, nextSteps, $image}. totalBefore/After is the sum of the severities (0..1 each) review.compare measured; a dimension it could not measure counts nothing. TO UNDO THE WHOLE RUN: checkpoint.restore {"id": startCheckpoint} (it restores every project file except .factoria/). Progress is reported once per step. One run at a time per process. Not tested against a real model: what the critic words and the judge picks depend on it. Example: {"reference":"references/mood.png","maxSteps":4,"maxCostUsd":3}

| Argument | Type | Required | Description |
|---|---|---|---|
| `reference` | string | yes | The picture (PNG, JPG, BMP, TGA) or .mpg video of the project the game should look like, or one of look, palette, ui, motion, camera: the first style reference that rules it. Same as review.compare. |
| `scene` | string | no | Project path of the scene to build or change. Default: the project's mainScene. |
| `at` | number | no | The moment compared at every step, in engine seconds after the scene loads (a video reference gives its frame at the same moment). Default 0. |
| `maxSteps` | integer | no | Most review.fix_step rounds. Default 6. At most 14: a run makes at most 1 + 2 x maxSteps checkpoints and the project keeps the newest 30. |
| `maxCostUsd` | number | no | Most US dollars the critic and the artist may spend in the whole run; a step's two judge answers (vision calls) are not counted inside that step's own cap but count in totalCostUsd and in what the next steps get, and the artist's last call can pass it, so the run can cost a little more. Default: the project's limits.maxCostUsd, and without one only maxSteps bounds the run. |
| `maxTurns` | integer | no | Most turns of the artist's run in each step. Default 12. |
| `approved` | boolean | no | The USER said yes to this run, after a needsApproval answer showed them the plan and the estimate. Never set it unless the user approved this run in this conversation. In the editor the user answers a card and this is ignored. Default false. |

## `review.cleanup` (modifies state)

Since 0.18.0.

Delete the candidate files a review pick moved away long ago, the folders of sheets that were never finished and the old fix-step and build folders.

Capabilities: read, writeProject

review.sheet runs it by itself after each new sheet; call it to see what it would do (dryRun) or to use other ages. Three things only: (1) the files review.pick MOVED to a sheet's drop folder are deleted `droppedDays` days after the pick (the clock against the pick's time in the manifest); the manifest entry becomes status "expired" ("gone" when the file was already moved back or removed) and the empty folder goes. Nothing else is ever deleted there: only the files named `<NN>_<name>` that the pick put in <dropDir>/<sheet id>/. (2) a sheet folder with no manifest.json (the process died between starting the sheet and writing it; review.list shows these as `orphans`) is removed once nothing in it changed for `orphanMinutes` minutes. (3) the folders .factoria/review/fix-NNNN (review.fix_step) and build-NNNN (review.build_to), with their before/after pictures and fix.json, are removed once nothing in them changed for `runFolderDays` days (30 by default; only a plain folder with exactly that name is taken).

A sheet nobody has answered, the files of the picked item and every chosen file are never touched. At most 200 sheets or run folders are changed per call (`more` says there are others: call again). A file that is open in another program is kept and tried again next time. Runs under the project's review lock; busy when another process holds it (nothing changed). Result: {droppedExpired: [{sheet, files}], orphansRemoved: [ids], runFoldersRemoved: [names], skipped: [{sheet, reason}], examined, more, dryRun, droppedDays, orphanMinutes, runFolderDays}. Example: review.cleanup {"dryRun":true}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `droppedDays` | integer | no | Delete a dropped candidate this many days after the pick. 0: keep them for ever. Default 7. |
| `orphanMinutes` | integer | no | Remove a sheet folder without a manifest once nothing in it changed for this many minutes. 0: leave them. Default 60. |
| `runFolderDays` | integer | no | Remove a fix-NNNN or build-NNNN folder (review.fix_step, review.build_to) once nothing in it changed for this many days. 0: keep them for ever. Default 30. |
| `dryRun` | boolean | no | Report what would be removed and remove nothing. Default false. |

## `review.compare` (modifies state)

Since 0.50.0.

Capture the game next to a reference picture or video and list the biggest differences: palette, value, saturation, silhouette and UI scale.

Capabilities: read, writeProject

Measures and shows; it changes nothing in the game. Captures the game headless after each moment of `at` and compares each capture with a reference picture, .mpg video frame or style authority: palette, value, saturation, silhouette and uiScale, each with both numbers, a severity, a summary and a fix hint, biggest first. The picture is a review sheet. Details: docs/assets/ASSETS_REVIEW.md, "Comparing with a reference: review.compare".

The game is started headless (fixed steps, engine time), loaded at `scene` and captured after each moment of `at` (engine seconds after the scene loads); each capture is paired with the reference: a picture is used for every moment, a video (.mpg) gives the frame at the same `at`, and an authority name (look, palette, ui, motion, camera) picks the style reference (style.references in assets.json) that rules it. Each pair is measured on both pictures: palette (the dominant colours matched one by one in OKLab, and the reference colours the game lacks), value (median lightness and the 5th to 95th percentile range), saturation (median chroma and spread), silhouette (edge density and foreground coverage) and uiScale (the game's widgets from ui.state; the reference side is never guessed from pixels, so it is reported measured:false with the reason). `severity` is 0 to 1 (how each is scaled is in fa/tooling/image_compare.h); the list averages the measured pairs. The pictures are stored as a review sheet (.factoria/review/sheet-NNNN/); review.list, review.info and review.cleanup see it. `complete` is false when a moment could not be captured or a video frame was missing (`missing` says which): never read a missing pair as a match. Result: {id, dir, picture: {path, width, height}, reference: {path, kind, authority?, duration?}, scene, size, pairs: [{at, game, reference, differences}], differences: [{dimension, measured, game, reference, severity, summary, fix, details}], complete, missing?, warnings, nextSteps, $image}. Needs a graphics device (from the editor it runs in a child process). Errors name the argument by JSON pointer: an unknown reference (with the closest pictures, videos and authority names), an authority no style reference rules, a moment at or past the end of the video, a scene that does not exist. A script that fails while the game runs to a moment is named in `warnings` (the picture may be empty or half made). The moments of one call may add up to 900 game seconds; one that would go over is not simulated and is listed under `missing`. A cancelled request stops between steps and writes nothing. Example: review.compare {"reference":"references/mood.png","at":[0,3]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `reference` | string | yes | The picture (PNG, JPG, BMP, TGA) or .mpg video of the project to compare the game with, or one of look, palette, ui, motion, camera: the first style reference that rules that authority. Path the command reads. |
| `scene` | string | no | Project path of the scene to capture. Default: the project's mainScene. Path the command reads. |
| `at` | any | no | Engine seconds after the scene loads at which the game is captured: a number or a list of up to 8. A video reference gives the frame at the same time. Default [0]. |
| `size` | integer | no | The longer side, in pixels, the pictures are compared and shown at (default 256). Pictures of other sizes are resampled to it. |

## `review.fix_step` (modifies state)

Since 0.50.0.

One round of making the game closer to a reference: the art critic words a fix for the biggest measured difference, the artist applies it, and the change stays only if it wins a blind A/B.

Capabilities: read, writeProject, network, process, spend

Spends model calls and may change the project (docs/ai-guide/AI_GUIDE_RECIPES_PRODUCTION.md, "Compare with a reference"). 1) review.compare measures the game against `reference`. 2) The art critic (role artCritic, one vision call with the reference, the game picture and the numbers) words ONE concrete fix for the biggest measured difference, or for `dimension`. 3) A checkpoint is made, and the artist role (ai.run) carries the fix out. 4) review.compare measures again. 5) A blind A/B (the critic sees the reference and the two pictures unlabelled, in a hashed order, asked twice with the order swapped) decides: the change is KEPT only when both answers pick the new picture; a tie, a worse picture, a picture that cannot be captured, an artist that runs out of turns or budget, or a cancel RESTORES the checkpoint. The reference is a target for look and layout: nothing of it is copied into the game.

Arguments: reference (a project picture or .mpg video, or an authority name; same as review.compare), scene, at (ONE moment in engine seconds, default 0), dimension (palette, value, saturation, silhouette or uiScale; default: the biggest measured severity; one review.compare could not measure is refused), maxTurns (the artist's, default 12), maxCostUsd (the most the critic's wording and the artist's run may cost together; the two judge calls (vision calls with three pictures each) come on top and are not counted, and the artist's last call can pass it too, because a call is only checked once it has been made; 0 or none: the project's limits). Result: {outcome (kept, tie, worse, budget, artist_failed, after_failed, nothing_to_fix), kept, restored, dimension, instruction, reference, before and after ({compareId, picture, referencePicture, differences}), judge ({winner: before|after|tie, answers, why, costUsd}), artist ({stopReason, turns, costUsd, finalText}), checkpoint, safetyCheckpoint, dir, costUsd, turns, warnings, nextSteps, $image}. `dir` (.factoria/review/fix-NNNN/) holds before.png, after.png and fix.json; what restore puts back is every project file except .factoria/, so those pictures stay. An error after money was spent (cancelled, judge_failed, review_failed, restore_failed) carries data {costUsd, checkpoint}; restore_failed means the artist's edit is still in the project and `checkpoint` holds the state before it (the project keeps only the newest 30 checkpoints, so after many other checkpoints it may have been pruned: then the project's own history or version control is the way back). One step at a time per process. Not tested against a real model: the critic's and judge's answers depend on it. Example: {"reference":"references/mood.png","dimension":"value"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `reference` | string | yes | The picture (PNG, JPG, BMP, TGA) or .mpg video of the project the game should look like, or one of look, palette, ui, motion, camera: the first style reference that rules it. Same as review.compare. |
| `scene` | string | no | Project path of the scene to capture. Default: the project's mainScene. |
| `at` | number | no | The moment compared, in engine seconds after the scene loads (a video reference gives its frame at the same moment). Default 0. |
| `dimension` | string ["palette","value","saturation","silhouette","uiScale"] | no | The difference to fix. Default: the measured one with the biggest severity. |
| `maxTurns` | integer | no | Most turns of the artist's run. Default 12. |
| `maxCostUsd` | number | no | Most US dollars the critic's fix and the artist's run may cost together (the artist gets what the critic left). The two judge calls are not counted, and the artist's last call can pass it. Default: the project's limit. |

## `review.info`

Since 0.18.0.

The manifest of one review sheet (items, facts, the choice) and its picture.

Capabilities: read

Result: the manifest of the sheet (format factoria.review/1: id, label, createdAt, columns, rows, thumbSize, picture, dropDir, items [{n, type, label, source, candidate, ok, info, numbers, thumb, cell, picture, spec}], picked ({n, label, at, atUnix, who, note, drop, dropped [{n, label, from, to, status: moved | expired | gone}], spec}), meta, warnings) plus `dir` and the picture as `$image`. `picked` is null until review.pick answers it. Example: review.info {"sheet":"sheet-0002"}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `sheet` | any | no | The sheet: its id ("sheet-0003"), its number (3 or "3") or "latest" (default). |

## `review.list`

Since 0.18.0.

List the review sheets of the project, newest first, with what was picked.

Capabilities: read

Reads .factoria/review/. Result: {total, sheets: [{id, label, createdAt, count, picked (the number, or null while unanswered), pickedLabel, picture, meta, dir}], unreadable?, orphans?}. `orphans` are sheet folders with no manifest: a sheet being made right now, or one whose process died (review.cleanup removes the old ones). Use it to find a sheet that is still waiting for an answer (picked null) or to see what was chosen before. Example: review.list {"limit":5}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `limit` | integer | no | The most sheets to list, newest first. Default 20. |

## `review.pick` (modifies state)

Since 0.18.0.

Record which numbered thumbnail of a review sheet the person chose, and move the other candidates' files away (the pick itself deletes nothing; review.cleanup deletes the dropped files after 7 days, or never with droppedDays 0).

Capabilities: read, writeProject

Call it with the number THE PERSON gave you for a sheet that review.sheet made; never pick for them (over MCP and the CLI nothing asks them, so the number must be theirs: show the sheet, ask, wait). The choice is written into the sheet's manifest (who, when, the note and the exact spec of the item: a level's seed and arguments) and is final: a sheet is picked once. With `drop` (default true) the files of every OTHER item marked `candidate` are MOVED to <dropDir>/<sheet id>/<NN>_<file name> (default .factoria/review/dropped/): the pick deletes nothing (review.cleanup deletes the dropped files after

7 days; droppedDays 0 keeps them), the result and the manifest list each move (from, to) and moving the file back undoes it. What dropping means per item type: image, vector, scene, prefab, vfx and model items marked candidate: their file moves; the picked model item is baked (model.bake with its knobs, so the recipe records them; `step.baked`) in the same all-or-nothing change; items not marked candidate and level items (no file): only recorded. The picked item's file stays where it is. A candidate that shares its file with the picked item, or was already gone, is left alone and reported in `warnings`; assets.json is not edited (it warns when it still lists a moved file). Every file is checked again before the first one moves (the manifest is a file anyone can edit): it must be inside the project and of the kind its type needs, never factoria.json, assets.json, anything under .factoria/, a version-control folder, the main scene or a scene another item plays an effect in; the drop folder must be one review.sheet would accept; otherwise nothing is moved and the error says why. All or nothing: if a move fails (a file open in another program) the moves already made are put back and the manifest is not changed. The manifest is changed under the project's review lock, so the editor, the CLI and an agent may use sheets at once. A crash between the moves and the manifest write (a power cut) leaves the moved files in the drop folder with the sheet still unanswered: pick again (the files that are gone are reported, not an error), or move them back by hand from <dropDir>/<id>/. Errors: not_found (no such sheet), invalid_argument (a number not on the sheet, the item failed to render, or a sheet of asset candidates, which assets.pick answers), already_picked, exists (a leftover in the drop folder), busy (another process holds the lock, or a file to move is open in another program). Result: {sheet, n, label, type, source, spec, drop, dropped: [{n, label, from, to, status}], who, at, meta (the object review.sheet was given), warnings, nextSteps}. Example: review.pick {"sheet":"latest","n":3}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `sheet` | any | no | The sheet: its id ("sheet-0003"), its number (3 or "3") or "latest" (default), the newest finished sheet. |
| `n` | integer | yes | The number printed on the thumbnail the person chose. It must come from them. |
| `drop` | boolean | no | Move the files of the other candidates to the sheet's drop folder. false: only record the choice and touch no file. Default true. |
| `note` | string | no | Why it was chosen, in the person's words (at most 500 characters); kept in the manifest. |

## `review.sheet` (modifies state)

Since 0.18.0.

Show N candidates as ONE picture with big numbers (images, scenes, prefabs, level seeds, vector art, effects, model variants) so a person can answer with one number.

Capabilities: read, writeProject

Make the candidates, call review.sheet, show the picture to the person, ask for ONE number, then review.pick. Do not choose for them and do not show candidates one by one. Each item is an object with exactly one of image (a PNG/JPG/BMP/TGA), scene, prefab, level (the arguments of tilemap.generate, with `seeds` next to it for one thumbnail per seed), vector (an .svg), vfx (a .vfx.json) or model (a .model.json, with optional `knobs` over its defaults), plus an optional label and candidate. Every thumbnail carries its number (1..N, in the item order), its label and one line of facts: an image its size, colors and how much is clear; a scene its entity count; a prefab its entities and size; a level its size, seed and tries; vector art its size, shapes and colors (counted from the file's text); an effect its peak particles and length; a model its knob values, triangles and size. Only files marked `candidate: true` are ever moved by review.pick; a file not marked is never touched.

How each is drawn: images and vector art on the CPU as they are; a level on the CPU, one square per cell (letters on the squares when they are big enough); a scene is started and captured by the engine's renderer (`steps` frames in); a prefab is spawned on a plain stage and framed (2D from its visuals, 3D turned three quarters under a studio light); an effect is the MIDDLE picture of vfx.filmstrip (the label in its corner is its time), over a dark stage or your `stage` scene; a model is drawn like model.preview (software, no GPU) with its knobs. Scenes, prefabs and effects need a graphics device like assets.preview_in_scene; without one the whole command fails with no_gpu before anything is written (images, vector art and levels need none). An item that cannot be drawn (a corrupt image, a level the solver could not make) is a red tile that review.pick refuses; if none can be drawn nothing is written; a wrong argument of a level fails the command with its JSON pointer. A level is generated with the project's engine (graphics off), at most 1024 cells a side, with `maxWork`20000000 unless you set it, so the same arguments and seed give the same thumbnail on every machine; tilemap.generate's `maxSeconds` is NOT fixed here (its default of 1800 CPU seconds is only a safety net far above what a thumbnail takes), so the work cap decides, never the speed of the machine. The level's `sample` takes the forms of tilemap.generate: ASCII rows as an array of strings (with `legend` next to it), an object {rows, legend?}, one string with line breaks, a project path of a .json rows file, or the id or name of an ENTITY WITH A TILEMAP. Only the entity form needs a scene to look the entity up in: it is the project's main scene (factoria.json mainScene), or the scene you name with `sampleScene` on the item; the thumbnails never change that scene. Without a main scene and without `sampleScene` an entity sample is an error with its JSON pointer. At most 48 items (after `seeds` are expanded; 4 to 9 is what a person judges well) and a sheet of at most 8192 px a side; the thumbnail size and the columns are chosen from the item count unless you give them. The sheet is stored under .factoria/review/<id>/ (sheet.png, manifest.json, thumbs/NN.png): the manifest records the items with their labels, facts and the exact arguments of each (a level's seed), when it was made, and later who picked what. The picture comes back as `$image` (a file in the project, not a temporary one). Mark `candidate: true` on the items whose FILES you made only for this choice (variants of an image, scene, prefab, vector art or effect): review.pick then MOVES the ones that were not chosen to .factoria/review/dropped/<id>/ (or `dropDir`); the pick never deletes them (review.cleanup does, 7 days later; `droppedDays` 0 keeps them). A file that is not marked is never touched. Levels are not files: picking one only records its seed. A candidate must be a file of the project of the kind its type needs (.scene.json, .prefab.json, .vfx.json, .svg, a picture), never factoria.json, assets.json, anything under .factoria/ or a version-control folder, the main scene, or a scene another item uses as its `stage`; no other item may show a candidate's file; paths are compared after normalizing (./, backslashes, upper case), and review.pick checks all of it again before it moves anything. `meta` is your own small object (e.g. {"slot":"hero"}, at most 4096 bytes as JSON), stored with the sheet and returned untouched by review.pick, review.info and review.list. After the sheet is made, files review.pick dropped more than 7 days ago and sheet folders abandoned (no manifest) for more than 60 minutes are cleaned up (review.cleanup says what; the sheets that were not answered and the chosen files are never touched). Result: {sheet, dir, manifest, picture: {path, width, height}, columns, rows, thumbSize, count, items: [{n, type, label, info, ok, source, candidate}], meta, warnings, housekeeping?, nextSteps, $image}. Example: review.sheet {"label":"Which hero?","items":[{"image":"assets/hero_a.png","candidate":true},{"image":"assets/hero_b.png","candidate":true}]} or {"items":[{"level":{"sample":["#..#","#..#"],"legend":{"#":0,".":1},"size":[40,24]},"seeds":[1,2,3,4]}]}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `items` | array | yes | What to show, in order: the first is number 1. |
| `label` | string | no | The question or title printed at the top of the sheet, e.g. "Which hero?" (at most 120 characters). |
| `columns` | integer | no | Thumbnails per row. Default: nearly square. |
| `thumbSize` | integer | no | Pixels of the square each thumbnail is fitted into. Default: chosen from the number of items so the sheet is about 1800 px wide. |
| `candidates` | boolean | no | Treat every file item (not levels) as a candidate unless it says `candidate: false`: the files of the items that are not picked are moved away. Default false. |
| `dropDir` | string | no | Project folder below .factoria/ that review.pick moves unpicked candidates into (a sub-folder per sheet). Not .factoria/tmp, not .factoria/review itself or another sheet's folder. Default .factoria/review/dropped. |
| `meta` | object | no | Your own small object (e.g. {"slot":"hero"}, at most 4096 bytes as JSON), stored with the sheet and returned by review.pick, review.info and review.list. Default {}. |

## `video.check` (modifies state)

Not released yet (on main after 0.49.0).

Check a recording without watching it: black and frozen stretches, text that is hard to read or outside a store's safe margins, a soundtrack too loud, too quiet, clipping or silent.

Capabilities: read, state

Reads an .avi (a `factoria run --headless --record-video x.avi` recording, which needs nothing) or an .mp4, .mov, .webm, .mkv or .m4v (turned into a temporary .avi by ffmpeg, `factoria setup ffmpeg` installs one) and returns findings, each with its time, the picture that shows it (a PNG with the problem's rectangle drawn, under .factoria/video-check/<name>/ or `out`), the measured value against its limit and the fix. `store` picks the margins, the size the video is seen at and the loudness target. Example: {"path":"trailer.avi","store":"steam","intended":[{"t0":0,"t1":1}]}. Heuristics, not verdicts: docs/DEBUGGING.md, "Checking a recording".

Findings: black, frozen, low_contrast, text_too_small, text_cut_off, outside_title_safe, outside_action_safe, loudness_high, loudness_low, true_peak, clipping, silence. Stores: youtube, steam, app_store, google_play, tiktok, vertical, broadcast; only broadcast has the numbers of a published standard (the broadcast safe areas, action 93 % and titles 90 %, and EBU R128 loudness, -23 LUFS), the others are conventions for the player overlays and a store's own page is the last word. The text detector finds text-LIKE areas, so a busy HUD can be taken for text. `intended` lists the stretches that are meant to be black or still (fades, holds): nothing is reported inside them. The work is bounded by counts: at most maxFrames pictures are analysed (the step grows for a long video), 24 are searched for text, and at most 20 findings of one kind are listed (`notes` says how many more there were). The sound is checked up to its first 300 seconds. A video that is not an .avi is read by ffmpeg at up to 10 pictures a second (never more than maxFrames), scaled to at most 1280 px wide; the copy lives under .factoria/tmp and is deleted afterwards, and it needs the `process` capability. `out` is a project folder for the pictures (needs writeProject; it is not emptied); without it the folder of the same name from an earlier check is emptied first. Returns {path, store, verdict (clean or problems), findingCount, counts (per kind), findings: [{kind, t0, t1, frame, rect, value, limit, message, fix, picture}], integratedLufs, truePeakDb, duration, frames, framesAnalysed, sampleStep, notes, folder, $image (the first finding's picture)}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The recording: an .avi, .mp4, .mov, .webm, .mkv or .m4v, relative to the project or absolute. Path the command reads. |
| `store` | string | no | Where the video goes: youtube, steam, app_store, google_play, tiktok, vertical or broadcast. Default "youtube". |
| `intended` | array | no | Stretches (seconds) that are meant to be black or still: fades, cuts to black, holds. Nothing is reported inside them. |
| `maxFrames` | integer | no | At most this many pictures are analysed; a longer video is sampled. Default 3000. |
| `out` | string | no | Project folder for the finding pictures (needs writeProject, never inside .git or .factoria). Default .factoria/video-check/<name of the file>/. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |

