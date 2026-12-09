# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.51](changelog/0.51.md), [0.50](changelog/0.50.md), [0.49](changelog/0.49.md), [0.48](changelog/0.48.md), [0.47](changelog/0.47.md), [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

- **Escalation to a stronger model and nested agents (M87).** `limits.escalateAfterFailures` (default 2, 0 = never) and
  `limits.maxEscalations` (default 1): a role that fails the same task twice in a row (error, `max_turns` or refusal) is run again on the
  next stronger model of the same provider (haiku < sonnet < opus; `gpt-5-nano` < `gpt-5-mini` < `gpt-5`; an unknown or the strongest model is
  not escalated, the log says why); the run's log, the sub-agent's report and `escalations` in the result name it. `limits.maxAgentDepth`
  (default 2) lets sub-agents delegate again up to that depth (before, only the orchestrator could); past it `agent_delegate` and `ai.run`
  answer `delegation_too_deep`. A CLI agent's `ai_run` carries its depth in `FACTORIA_AGENT_DEPTH` to the stdio `factoria mcp`; over the editor's HTTP endpoint the depth cannot travel, so there a CLI agent below depth 0 gets no `ai_run`, and `ai.run` refuses `role: "orchestrator"` below depth 0 (the variable stops a model looping, not a child that sets it on purpose). Escalation is on by default and can raise the cost (a stronger model costs more): set `limits.escalateAfterFailures` to 0 to turn it off. Only plain aliases (`sonnet`, with an optional `[1m]`) and `claude-<family>-<n>[-<n>]` names are escalated; dated, proxy and custom ids are not. Settings: ai.json, the project's AI settings and both schemas.
- **Project memory for the AI (M87).** The editor AI keeps facts, decisions and preferences about the project in
  `.factoria/ai/memory.json` (gitignored): the newest go into its system prompt as fenced data, grouped by kind and capped at 6 KB, and
  the commands `ai.memory`, `ai.memory_set` and `ai.memory_delete` read and change it (the agent may call them). Text inside
  `<private>...</private>` (any letter case) is never stored, nor proposed or accepted as a project fact, nor filed in a retrospective
  entry. A broken file is reported with its JSON pointer and set aside as `memory.json.broken` (never overwritten) by the next
  writing command; reading never moves it. An AI's `ai.memory_set` is always stored as `source: "ai"`, an edit without `links`
  keeps them, and deleting is recoverable (`ai.memory {deleted:true}`, `ai.memory_set {restore}`).
- **Memory window (M87).** AI > Memory... lists the project memory by kind with each entry's source and last-written time, searches it,
  edits an entry in place (it becomes `user`), adds one (the `<private>` part is cut out and said so), deletes after a question into a
  Recently removed list with Restore, follows links as chips, and runs Tidy as a preview on a worker thread before Apply. Undo covers
  the window's own edits, adds and deletes; the window follows a file an agent changed. Editor autotest section M7.
- **Memory consolidation (M87).** `ai.memory_consolidate {dryRun?, model?}` merges duplicate memory entries, drops facts that name a
  file or command that is gone and links entries about the same file, command or entity, with a reason for each; when an AI role can be
  reached a text model proposes more merges and links, checked against the memory (an invented id, one it was not shown, or removing a
  user's entry is ignored). What a merge replaces goes to the `deleted` list and can be restored; only entries of one source are merged,
  whole words only; the stale-fact check is skipped when the folder has no `factoria.json` or most cited files are missing. The five
  newest old files are kept (`memory.json.bak`, `.bak.1` ...). It runs by itself after the answer, every `memory.consolidateEveryRuns`
  finished AI runs (20; 0 = never), with the rules only unless `memory.consolidateWithModel` is true.
- **Who uses an asset (M87).** `project.graph` answers from the references between files: what a file uses and what uses it (with the JSON pointer or script line), the assets nothing reaches, and what a rename or a delete would leave pointing nowhere (a script's own relative imports and `./x` literals too, when a rename moves it to another folder; glTF uris, `.obj` `mtllib` and `.mtl` `map_*` lines count as references). The Project panel's delete question lists those references first, notes in `assets.json` under their own heading, and its scan runs in the background: closing the editor or switching project does not wait for it.
- **Menu look check (M87).** `ui.lint` loads each scene with UI and finds the generic look: a label with no `font`, a font or size outside
  the project's, three labels of one size and weight, a centred stack of identical buttons with no primary, text under the minimum
  contrast, uneven or off-unit spacing and colours outside the palette. Each finding has the entity, its rectangle, what was measured,
  what was expected and a fix. The project's `DESIGN.md` gets a `## UI` section the engine reads (fonts, type scale, spacing unit,
  button variants, palette, minimum contrast); new projects get a commented one, and a line of that section that does not parse (prose, a misspelt key) is a note with its line number and the key it looks like, not an error.
  `docs.read menus --heading "Checking a menu's look"` has the rules.
- **File revisions (M87).** `fs.read` returns a `revision` (the first 16 hex characters of the sha256 of the file's bytes as stored),
  and `fs.write`, `fs.edit` and `fs.delete` take an optional `expectedRevision`: when the file changed since, the call fails with
  `stale_revision` and the hint carries the file's current first 2 KB, so two chats do not overwrite each other. On `fs.write`,
  `expectedRevision: null` means create-only. Every `fs.write` and `fs.edit` returns the new `revision`. A file that exists but cannot be read fails with "Cannot read" instead of passing as missing, and the stale hint of a binary file gives its size and revision, not its bytes.
- **Entity revisions (M87).** `scene.get_entity` and `scene.list_entities` return a `revision` per entity, and `scene.set_component`, `scene.remove_component`, `scene.set_parent` and `scene.destroy` take an optional `expectedRevision`: when somebody else (another chat, the Inspector, a script) changed the entity since it was read, the call changes nothing and fails with `stale_revision`, whose hint carries the current component or entity. Without it nothing changes.
- **A lock per folder for chats that write there (M87).** A chat's run that writes a project file takes the lock of the file's folder until the run ends, is stopped or fails. Another chat's run that writes into a folder a live run holds is refused with an error (`folder_locked`) that names the chat, the folder and what to do; the holding chat's status line lists its folders, each with a Release button. What the person does in the editor never takes or hits a lock. `limits.folderLocks` (default `true`) in `ai.json` or the project's AI settings turns it off.
- **Polish of the M87 features (M87).** Escalation no longer counts an error of the network, the key or the rate limit (429, 401,
  5xx, a dropped connection) as a failure of the model's strength; an unreadable or negative `FACTORIA_AGENT_DEPTH` is reported in
  `ai.run`'s `warnings` instead of being read as 0 silently. Every change of `memory.json` takes a `memory.lock` next to it, so the
  editor and `factoria call` cannot overwrite each other, and a run whose count could not be saved says so in the chat. A move in
  `project.graph` lists a relative path only when it stops naming the same file from the new folder. `fs.write` refuses to replace a
  `factoria.json` it cannot read (the hidden storage secret could not be kept). A recursive `fs.delete` of a file locks its folder, not
  the file, and a sliced `game.step` or `project.test` that fails gives its folder locks back. Closing the Project panel while a Delete
  scan runs no longer waits for the scan. The Memory window marks a Tidy preview out of date when the entries change, not when a chat run only counts itself in the file (Apply is replaced by "run
  Tidy again"), its Undo refuses when the entry is gone or was changed since your step and says that a deleted entry's links did not
  come back, Refresh waits while Tidy runs, a file that cannot be read is not shown as "Nothing is remembered yet", and the top bar
  wraps in a narrow window.

## 0.52.0

Timelines (M86): a `*.timeline.json` document that puts camera and entity moves, animations, text cards with per-word timing, fades, sounds, music, script events and allowed commands on one clock; it plays in the game and records to video, and the editor's Timeline panel edits it with undo. `audio.beats` finds the beats and bars of any music, `timeline.snap` moves cuts onto them, and `video.check` and `play.check` find black or frozen stretches, unreadable text, unsafe margins and bad sound levels in a recording without anyone watching.

- **Timeline documents (M86).** A `*.timeline.json` (`factoria.timeline/1`, `schemas/timeline.schema.json`, asset type `timeline`) puts
  property tracks (entity and camera moves), animation starts, text cards with per-word timing, fades, sounds, music, events for scripts and
  a few allowed commands on one clock, parsed with errors that name the JSON pointer and the fix. A new `Timeline` component names the file.
  `docs.read animation-timeline` describes the format.
  The commands `timeline.create`, `timeline.set`, `timeline.add_track`,
  `timeline.set_track`, `timeline.remove_track`, `timeline.set_keys`, `timeline.remove_keys`, `timeline.move_keys`, `timeline.add_item`,
  `timeline.set_item`, `timeline.remove_item`, `timeline.restore` (undo) and `timeline.check` make, edit and check one: every edit is
  checked with the game's parser, written atomically and returns its undo, and `factoria validate` reports a broken `*.timeline.json`.
- **Timelines play (M86).** `autoplay`, `timeline.play`, `timeline.stop`, `timeline.seek`
  and `timeline.state` (and `timeline.*` in scripts) move properties, start animations, sounds and music, send events, call the allowed
  commands and draw cards and fades as an overlay of entities, once per fixed step. `factoria run --timeline FILE --record-video out.avi`
  records one, as long as the timeline unless `--frames` says otherwise. Cards with a style `background` get a box behind the text; the
  overlay entities are scene roots, so a Timeline on a moving entity does not move them. A seek or `from` into a music item starts its music
  as far in as the picture is (the audio library's `play_music` and `music_play` take a start second; a `.song.json` starts at that second, an `.ogg` seeks
  to it, other streamed formats decode up to it); the music is silenced while the timeline does not advance. A card's box is padded by the
  font size as drawn (the text size option included).
- **Timeline panel (M86).** View > Timeline edits a `*.timeline.json`: a ruler with a scrubbable playhead, one row per track (property keys,
  cards, fades, sounds, music, events, commands), drag to move keys and items, add and delete, an inspector for the selected key or item, and
  Check (`timeline.check`, a click selects the track it names). Every edit is a `timeline.*` command with undo; scrubbing poses the scene
  without marking it changed and shows cards and fades over the viewport. The ruler code is shared with the Animation panel. Play also sounds the sound items and the music (the mixer starts a music file from its beginning); events, commands, songs and animation items are not previewed.
- **Beats and bars of any music (M86).** `audio.beats {path, minBpm?, maxBpm?, meter?}` returns the beats and bar starts of a
  piece of music in seconds: exact from the data for a `.song.json`, estimated for a .wav, .ogg, .mp3 or .qoa file (onset
  strength, tempo by autocorrelation, beats by dynamic programming, bars by accent), with a `confidence` and a message for
  silence or music with no steady beat (`confidence` is the autocorrelation of the onset strength at the beat period: below 0.35, white noise
  included, there is no steady beat; clicks on a grid give 0.8 to 1). `detect_beats` takes rates from 8000 to 384000 Hz, reads NaN and
  infinite samples as silence, and `beatsPerBar` is the meter even when no beat is found. The engine library has `song_beat_times` and `detect_beats` (`fa/audio/analysis.h`).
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
- **Timeline polish (M86).** `timeline.add_track {index}` and `timeline.remove_track` keep the names of the unnamed tracks they move
  (`pinnedNames`); `timeline.check` refuses a missing file with a did-you-mean and matches the scene's `Timeline.path` as the same
  file; `timeline.set_item`/`remove_item` index the sorted items of a hand-written file; `timeline.snap` finds key collisions by
  sorting, accepts null for `tracks`, `dryRun` and `extendDuration`, and caches the beat grid. Caption `words` are capped at 400 words
  and 4000 bytes. `audio.beats` refuses a `meter` that is not whole. A replay that reaches the 2 GB AVI limit keeps its frames and
  reports `videoCutAtFrame`; `video.check` clamps absurd session frame counts. `timeline.play {from}` into a song's music item starts the song that far in, and a song that failed to start is tried again at the next step. `audio.beats` decodes to one mono buffer (half the memory).
