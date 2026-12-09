# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.48](changelog/0.48.md), [0.47](changelog/0.47.md), [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

- **Timeline polish (M86).** `timeline.add_track {index}` and `timeline.remove_track` keep the names of the unnamed tracks they move
  (`pinnedNames`); `timeline.check` refuses a missing file with a did-you-mean and matches the scene's `Timeline.path` as the same
  file; `timeline.set_item`/`remove_item` index the sorted items of a hand-written file; `timeline.snap` finds key collisions by
  sorting, accepts null for `tracks`, `dryRun` and `extendDuration`, and caches the beat grid. Caption `words` are capped at 400 words
  and 4000 bytes. `audio.beats` refuses a `meter` that is not whole. A replay that reaches the 2 GB AVI limit keeps its frames and
  reports `videoCutAtFrame`; `video.check` clamps absurd session frame counts. `timeline.play {from}` into a song's music item starts the song that far in, and a song that failed to start is tried again at the next step. `audio.beats` decodes to one mono buffer (half the memory).
- **Timeline panel (M86).** View > Timeline edits a `*.timeline.json`: a ruler with a scrubbable playhead, one row per track (property keys,
  cards, fades, sounds, music, events, commands), drag to move keys and items, add and delete, an inspector for the selected key or item, and
  Check (`timeline.check`, a click selects the track it names). Every edit is a `timeline.*` command with undo; scrubbing poses the scene
  without marking it changed and shows cards and fades over the viewport. The ruler code is shared with the Animation panel. Play also sounds the sound items and the music (the mixer starts a music file from its beginning); events, commands, songs and animation items are not previewed.
- **Timeline documents (M86).** A `*.timeline.json` (`factoria.timeline/1`, `schemas/timeline.schema.json`, asset type `timeline`) puts
  property tracks (entity and camera moves), animation starts, text cards with per-word timing, fades, sounds, music, events for scripts and
  a few allowed commands on one clock, parsed with errors that name the JSON pointer and the fix. A new `Timeline` component names the file.
  `docs.read animation-timeline` describes the format.
- **Beats and bars of any music (M86).** `audio.beats {path, minBpm?, maxBpm?, meter?}` returns the beats and bar starts of a
  piece of music in seconds: exact from the data for a `.song.json`, estimated for a .wav, .ogg, .mp3 or .qoa file (onset
  strength, tempo by autocorrelation, beats by dynamic programming, bars by accent), with a `confidence` and a message for
  silence or music with no steady beat (`confidence` is the autocorrelation of the onset strength at the beat period: below 0.35, white noise
  included, there is no steady beat; clicks on a grid give 0.8 to 1). `detect_beats` takes rates from 8000 to 384000 Hz, reads NaN and
  infinite samples as silence, and `beatsPerBar` is the meter even when no beat is found. The engine library has `song_beat_times` and `detect_beats` (`fa/audio/analysis.h`).
  `docs.read animation-timeline` describes the format. The commands `timeline.create`, `timeline.set`, `timeline.add_track`,
  `timeline.set_track`, `timeline.remove_track`, `timeline.set_keys`, `timeline.remove_keys`, `timeline.move_keys`, `timeline.add_item`,
  `timeline.set_item`, `timeline.remove_item`, `timeline.restore` (undo) and `timeline.check` make, edit and check one: every edit is
  checked with the game's parser, written atomically and returns its undo, and `factoria validate` reports a broken `*.timeline.json`.
- **Cuts on the beat, captions word by word (M86).** `timeline.snap {path, to, music?, tracks?, what?, tolerance?, dryRun?}` moves the
  items, property keys and markers of a timeline onto the beats, bars, half beats or markers of its music (the grid of `audio.beats`),
  keeping durations, refusing what would end past the duration or overlap, with `dryRun` and an undo. A subtitle can reveal its words at
  their own times: `ui.caption(text, seconds, { words })` and `audio.play(path, { caption: { words } })`, like a Timeline card's `words`.
- **Checking a recording (M86).** `video.check {path, store?, intended?, maxFrames?, out?}` finds black and frozen stretches,
  text that is hard to read (low contrast, too small at the size a store shows the video, cut off) or outside a store's safe
  margins, and a soundtrack that is too loud, too quiet, clipping or silent, without anyone watching; each finding has its
  time, the measured value against its limit, the fix and a PNG of the picture with its rectangle drawn. An `.avi` (the
  `--record-video` recording) needs nothing; an `.mp4`, `.mov`, `.webm`, `.mkv` or `.m4v` goes through ffmpeg
  (`factoria setup ffmpeg`). `play.check {session?, store?, replay?}` runs the picture checks on a play session's
  screenshots, naming the mark each finding is in, and with `replay` also on a headless replay of its input. Only the
  `broadcast` store has the numbers of a published standard; the others are conventions, as the docs say.
  `docs.read animation-timeline` describes the format. A `Timeline` plays (M86): `autoplay`, `timeline.play`, `timeline.stop`, `timeline.seek`
  and `timeline.state` (and `timeline.*` in scripts) move properties, start animations, sounds and music, send events, call the allowed
  commands and draw cards and fades as an overlay of entities, once per fixed step. `factoria run --timeline FILE --record-video out.avi`
  records one, as long as the timeline unless `--frames` says otherwise. Cards with a style `background` get a box behind the text; the
  overlay entities are scene roots, so a Timeline on a moving entity does not move them. A seek or `from` into a music item starts its music
  as far in as the picture is (the audio library's `play_music` and `music_play` take a start second; a `.song.json` starts at that second, an `.ogg` seeks
  to it, other streamed formats decode up to it); the music is silenced while the timeline does not advance. A card's box is padded by the
  font size as drawn (the text size option included).
- **Pixel-art rules skill (M85).** The engine skill `pixel-art-rules` (with `checklist.md`) says in short, concrete rules what
  makes pixel art read well (silhouette and 1x, outlines, clusters, ramps with hue shifting, banding, pillow shading,
  dithering, hand anti-aliasing, animation timing) and which command checks each one. It is offered to the artist and,
  as the one skill of its kind, to the art critic. When the project's style says `pixelArt`, the art critic's prompt asks
  it to grade the checklist and to add a `pixelArt` object ({rule: {score, note}}) to its closing json; the saved review,
  `ai.reviews` and `Review` carry it, and an answer without it parses as before.
- **Kit check and a smaller atlas (M85).** `assets.check_set {folder | paths, style?}` compares the pictures of one kit
  (3 to 300) and names the ones that break its palette (colours no other picture uses, or off `style.palette`), its texel
  density or its scale against the kit's median, one finding with a fix each; it draws nothing.
  `assets.pack_atlas` now packs frames with identical pixels once (`dedupe`, default true): every name keeps its table
  entry and pivot pointing at the shared rect, and the result's `merged` counts them.
- `image.tileset.extract {image, tileSize, offset?, flips?, rotations?, tolerance?, crop?, columns?, out?, tilemap?}` (M85)
  splits a mock-up or level picture into its unique tiles and the tilemap that rebuilds it: the tiles go to a sheet PNG
  (with its `assets.json` entry), the grid carries the flip and turn flags of the Tilemap component (mirrored copies reuse a
  tile with `flips`, turned ones with `rotations`), `tolerance` joins tiles that differ by noise, and a picture that is not a
  whole number of tiles is an error naming the size that fits (or `crop`). The result reports the unique count, the reuse
  and how exactly the grid rebuilds the picture.
  `ai.reviews` and `Review` carry it (at most 16 rules, names up to 40 bytes, notes up to 400), the editor's review window shows its scores and the notes in a tooltip, and an answer without it parses as before.
- **GIF in and out (M85).** `assets.export_gif {sheet, clip?, out?, palette?, loop?, scale?, align?, fps?, transparent?}`
  plays a clip of a sprite sheet out into an animated GIF: one colour table for the whole animation (`palette`
  `"global"`) or one per frame (`"perFrame"`), a pixel under 50% alpha transparent, each frame stored as the rectangle
  that changed, a whole-number `scale` (nearest-neighbour), `align` `"baseline"` to line the frames up on one baseline
  first, and the loop-seam check of `assets.preview_sheet` as a warning. `assets.import_gif {path, out?, name?, columns?,
  timing?}` (and `assets.import` of a `.gif`, which used to be refused) reads a GIF (disposal methods, local colour
  tables, transparency, interlacing) into one PNG sprite sheet with its `sheet` entry and a clip; frame delays that
  differ are kept by repeating the frames that show longer (`timing` `"exact"`) or averaged (`"average"`), and the
  original delays are in `details.frameDurationsMs`. The codec is `fa/core/gif.h` (`decode_gif`, `encode_gif`), with its
  own LZW; a malformed file is an error that names the byte it fails at, except where browsers show the picture anyway:
  a frame that reaches outside the canvas is clipped (only the part inside is decoded), and a truncated stream keeps the
  frames it has. Each of those is listed in `warnings` (`GifAnimation::warnings`, at most 16) and not an error. A picture
  larger than `maxImagePixels` is refused, whatever the canvas. A minimum code size of 1, below the 2 the format names, is
  also read.
- `assets.bake_directions {model, out, size, directions?, angle?, projection?, clips?, fps?, pixelSize?, palette?, knobs?, variants?, prefab?}`
  (M85) draws a 3D model (a `.model.json` with its knobs, or a `.glb` / `.gltf` with its animation clips) from 1, 2, 4, 8 or 16 compass
  directions into a sprite sheet, for 2D, top-down and isometric games. The model turns and the camera and the light stay, one zoom is
  fitted to every clip, direction and frame, `pixelSize` and `palette` give pixel art, and `variants` bakes a kit of knob values, one
  sheet each. The sheet entry gains `directions` and `baked {from, angle, projection, knobs}`, its clips are named `<clip>_<direction>`, and
  the recipe is recorded for `assets.regenerate`. `prefab: true | {kind?, collider?, out?}` also writes a prefab per sheet
  (`<sheet>.prefab.json`): a Sprite with the pivot at the ground point, a SpriteAnimator, a Collider2D from the model's footprint
  (the ground rectangle as is for `topdown`, foreshortened by `sin(angle)` for `isometric`, the body for `side`; `auto` picks a
  circle, capsule or box) and a ShadowCaster2D polygon traced from the baked silhouette; the recipe records it.
- `image.palette.generate {hues | count, steps?, hueShift?, saturation?, value?, name?, out?, format?}` (M85) builds a palette of colour ramps by parameters: shades evenly spaced in OKLab lightness, the hue turning toward the light's warm side, every colour inside sRGB. It warns about neighbouring shades too close to read apart and colours that collide, and saves a `.hex` or `.gpl` file that `image.palette.import` and every palette argument read. docs/images/IMAGES_PIXEL_ART.md, "Dither methods, palettes and colour limits".
- **A baked PNG carries its recipe (M85).** The makers of a PNG (`assets.bake_sheet`, `assets.slice_sheet`, `assets.pack_atlas`, `assets.animate_svg`, `assets.rasterize_svg`, `assets.generate_texture`, `assets.draw_icon`, `assets.draw_capsules`, `image.bake`, `vector.to_rig`) write their recipe into the file as an iTXt chunk (`factoria.recipe`; core `png_text_set` / `png_text_get`). `assets.inspect {path}` reads it (`recipe`, `command`, `args`, `matchesAssetsJson`, size and sheet info), and `assets.regenerate {path}` uses it when assets.json has no entry for the file, and only for the makers whose written files can be listed from the arguments (bake_sheet, slice_sheet, rasterize_svg, generate_texture, pack_atlas, animate_svg without `prefab` or `layers`, draw_icon, image.bake), when the file asked for is one of them, no other one exists and every path is inside the project (else `unsafe_recipe`); capsules and rigs are shown by `assets.inspect` and run by hand. The bytes of a PNG change (the recipe holds the path it was made at), so the first run of a maker after updating rewrites an existing picture once (`pack_atlas` says `written: true`, `regenerate` "bytes changed (same pixels)").
- The sheets of `assets.bake_directions` and `image.tileset.extract` carry their recipe too, so `assets.regenerate` makes them again from the picture alone (an existing tilemap file is replaced only when it has the `extractedBy` mark that `image.tileset.extract` writes in it; the result's `tilemap` no longer has that key). A recipe taken from a picture drops its `ai`, `author` and `license` with a warning. `assets.check_set` reports a folder file it cannot read instead of failing the whole check, and `image.tileset.extract` caps its work and memory with counts of pixels and bytes.
- `play.best_window {session, seconds?, frames?}` (M84) finds the most eventful stretch of a recorded play session: it
  replays the session headless, scores every second (inputs, entities spawned, destroyed and moved, state and widget
  changes, screen change, marks) with weights named in the result, and returns the best window as a grid of frames saved
  in the session folder. Without a graphics device the picture is left out and the result says so.
- A style reference says what it rules (M84): `style.references` entries are a path or `{path, authority, note}`, with
  `authority` a list of `look`, `palette`, `ui`, `motion` and `camera`; a video (`.mpg`) is a valid reference.
  `style.add_reference` adds or updates one (paths are compared without regard to case; a path listed twice in
  `style.references` is a problem of assets.json, with its JSON pointer). Only `.mpg` is accepted for a video
  reference. `assets.review` and the image generators send only the references that rule `look` or `palette`;
  `assets.review` and the generators' `warnings` say which they left out.
- **`model.compare_reference` (M84).** `model.compare_reference {path, image, view?, regions?, knobs?, out?, overwrite?}` draws a model document from the side a reference picture was drawn from (`front`, `back`, `left`, `right`, `three_quarter`, `top` or `{yaw, pitch, orthographic}`; no camera estimation), reads the reference's silhouette (its alpha channel, or the colour of its border) and measures how they match, never as one score: the overlap of the silhouettes (`overlap`, `modelOnly`, `referenceOnly`), the distance between the two outlines as a fraction of the height (`meanDistance`, `maxDistance`) and, per band of the height (head, upper, lower, feet, or your own `regions`), the overlap and the angle between the outlines. A blank reference, a shape that covers 99% of the picture or a model that renders nothing is `complete: false` with the reason (a picture is read by its alpha only when 1% or more of it is transparent; a border that is not a flat colour says to leave a margin); an outline angle that could not be measured is left out with `angleMeasured: false`. The difference picture shows model-only, reference-only and shared pixels in three colours. docs/modeling/MODELING_GAME.md, "Compare with a reference picture".
- `review.compare {reference, scene?, at?, size?}` captures the game headless at the given engine seconds next to a reference (a project picture, an `.mpg` video frame at the same moment, or the style reference that rules an authority) and lists the biggest differences per dimension (palette with the colours the game lacks, value, saturation, silhouette, UI scale), each with both numbers, a severity, a summary and a fix hint, plus a game | reference picture stored as a review sheet. A script that fails while the game runs is named in `warnings`; the moments of one call may add up to 900 game seconds (one over that is listed in `missing`); a cancelled request stops between steps; a moment at or past the end of a video is refused. It measures and shows only; `compare_images` (`fa/tooling/image_compare.h`) is the C++ API.
- `play.auto {closeUps: true}` adds, next to each picture it takes, a crop of every character on screen (the player, entities tagged `enemy`, `character` or `npc`, and `CharacterController3D` entities; at most 8 per picture, 160 per run) at a readable 256 px, listed as `closeUps` of the phase, problem or end picture and by `play.report`, so the art critic sees the characters and not a speck.
- `style.reference_brief {path?, frames?, overwrite?}` (M84): measures a style reference into `.factoria/references/<name>-<hash>/`:
  a contact sheet (a video's frames sampled evenly, with their times), the palette, the value range, the cut rhythm of a
  video (count, per minute, median shot) and a short summary written from the numbers. The artist and art critic prompts
  list each reference with its authority and that summary, or say how to make it.
- **The Model panel compares with a reference (M84).** **Compare with reference...** picks a picture of the project and a view, runs `model.compare_reference` in a child `factoria` (cancellable, the window never waits) and lists the overlap, the outline distances and each band of the height, each with a tooltip saying what it means, next to the difference picture and its three-colour legend. The pick is kept per document while the editor runs; a result says when the model has changed since.
- `review.fix_step {reference, scene?, at?, dimension?, maxTurns?, maxCostUsd?}` does one turn of the compare loop: it measures with `review.compare`, the artCritic words one fix for the biggest difference (or `dimension`), the artist role applies it behind a checkpoint, the game is captured again and the change stays only when it wins a blind A/B (`blind_ab`: both orders asked, the critic never told which picture is the earlier) against the earlier picture; otherwise the checkpoint is restored. The result records both pictures, the judge's answers and the cost. A failed `ai.run` now carries its `costUsd`, `turns` and `finalText` in the error's `data`.
- `review.build_to {reference, scene?, at?, maxSteps?, maxCostUsd?, maxTurns?, approved?}` builds or changes a scene towards a reference (a gameplay video gives layout, camera, HUD and motion through its brief) by looping `review.fix_step` behind a start checkpoint (`startCheckpoint` undoes the whole run), at most 14 steps (a run makes at most 1 + 2 x `maxSteps` checkpoints and the project keeps 30). It stops at `maxSteps`, when its cost budget is spent, at a plateau (the total of the measured severities did not fall for 2 kept steps, or 3 steps in a row were not kept), when nothing is left to fix, when a step fails or on cancel, and saves the steps' contact sheet and `build.json` in `.factoria/review/build-NNNN/`. It estimates its cost first: above `limits.askAboveUsd` (or with a model whose price is not known) it returns the same `needsApproval` answer as the paid asset commands and does nothing until the user says yes (`approved:true`, or the editor's card); an estimate above `limits.maxCostUsd` is an error. `ask_to_spend` (fa/ai/asset_cost.h) is that question for model calls.

## 0.49.0

Tests that read like a play session (M83): `play.to_test` turns a recorded session into a `factoria:test` file that replays it headless, with one step per input, a `game.settle` after each and the state it reached checked with `game.expectSeen`; it stops at the first step that never settles and names it. `game.settle` waits until the game is still (no tweens, no changing state) instead of a guessed frame count, `game.observe` captures what a step saw with a picture when it fails, `ui.state {within}` lists one widget and the widgets under it, and `ui.state` and `game.state` say whether the list is `complete`.

- **A session becomes a test (M83).** `play.to_test {session | input, out?, keys?, overwrite?}` (MCP `play_to_test`) replays a recorded session headless and writes a `factoria:test` file: one step per click, tap, key or action press (`game.click("<id>")` when a widget was hit, by position otherwise), each followed by `game.settle` and a `game.expectSeen` of the scene, the errors, the widgets that changed and the `game.state` keys asked for. A step that could not be observed completely stays in the test as a `throw` that names the step and how to fix it, and is counted in `incomplete`; the run stops there (`stoppedAt`), honours cancellation, writes `game.expectErrors` for errors the replay logged, and says that the time between inputs is not reproduced. docs/DEBUGGING.md, "From a session to a test".
- **`game.settle`, `game.observe`, `game.expectSeen` (M83).** Tests wait until the game is still instead of guessing a frame count (`game.settle({ timeoutMs })` counts engine time and names what kept moving on a timeout), read what the game shows (`game.observe`: widgets, chosen `game.state` keys, errors, with `complete` / `missing`) and assert it (`game.expectSeen`, only the fields given, a screenshot saved on failure). A tween that repeats forever does not hold settle back.
- `ui.state {within}` lists only one widget and the widgets under it; `ui.state` and `game.state` results gain `complete` (false when something was cut or could not be listed, so a test never reads it as "not there").
- `game.state {entities}` with an item that is not a string is an error naming `/entities/<i>` (it was skipped); `ui.state {within}` in a scene with no widgets says so; `ui.state`'s `complete` is always true today; `game.settle` ignores a finite tween while the game is paused.
