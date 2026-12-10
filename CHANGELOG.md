# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.52](changelog/0.52.md), [0.51](changelog/0.51.md), [0.50](changelog/0.50.md), [0.49](changelog/0.49.md), [0.48](changelog/0.48.md), [0.47](changelog/0.47.md), [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

- **Model compare and view modes (M88).** `assets.compare_models {before, after, views?, modes?, size?}` draws a model and its LOD, simplified or compressed copy side by side from one camera (framed on both bounds, so sizes compare honestly) and returns triangles, vertices, materials, file bytes, bounds and the differences (bytes saved, triangle ratio, bounds delta); it reads `.glb`, `.gltf` and `.model.json` files. The software model view, and `model.preview`'s `mode`, gain `normals`, `uvDensity` and `overdraw`, with the colour scales of `render.debug_view` (docs/modeling/MODELING_GAME.md).
- **Optimisation report and per-platform budgets (M88).** `assets.optimize_report` reads the textures and glTF models of a project and says, per platform, what each costs on disk and in video memory, what to change (oversized, not a multiple of 4, uncompressed, duplicate textures; models over their triangle budget) with the command or import setting that does it and the bytes it saves. The new `budgets` key of factoria.json (`maxTextureSize`, `textureMemoryMB`, `meshMemoryMB`, `sceneMemoryMB`, `modelTriangles`; a number or one per platform) sets the limits, and `scene` estimates the GPU memory of a scene against a table of device classes (`measure: true` puts the measured texture memory beside it). The numbers are estimates and say so (docs/performance/PERFORMANCE_BUDGETS.md).
- **Volumetric fog conserves energy (M88).** The ray march weighed each stretch with the transmittance at its jittered sample, so a dense fog scattered less light than it took (a furnace background of 0.86 at density 0.1); each stretch now scatters the exact difference of the transmittance at its start and end, and the white furnace test returns the same light at every density.
- **glTF mesh compression and quantisation at load (M88).** Models stored with `EXT_meshopt_compression` or `KHR_meshopt_compression` (gltfpack's output) and `KHR_mesh_quantization` (normalised 8 and 16 bit positions, UVs and normals) now load everywhere a glTF is read: the renderer, mesh geometry, surfaces, skeletons and the importers. A damaged or oversized stream is refused with the file and the JSON pointer of the view, and the decoded size counts against `importLimits.maxDecompressedBytes`.
- **Model file check (M88).** `assets.validate_model {path}` reads a `.glb` or `.gltf` the way the importer does, but reports
  what is wrong instead of refusing it: accessors that leave their buffer, indices past the last vertex, NaN positions,
  normals that are not unit, joints and weights that do not fit the skin, missing UVs and tangents, degenerate and
  mirrored triangles, a wrong unit or up axis, unused data, and `EXT_meshopt_compression` views (opaque: an info finding).
  Each finding has a code, a severity, where (JSON pointers), and a hint with the fix. `assets.import` of a model
  adds the same findings as warnings and in `details.validate`.
- **Viewport debug views in the editor (M88).** View > Viewport view picks Lit or any of the renderer's debug views (depth, normals, overdraw, shading cost, texel density...) for the editor's viewport, with a corner label that names the view and notes the RGBA8 fallback's count limit. The view applies while editing, is Lit during Play and comes back on Stop, never reaches a screenshot, thumbnail or export, and is kept in the editor's layout file. The menu sets an editor-side choice (no command); an AI reaches captures with `render.debug_view`. The renderer's list of views is now one table: `debug_view_infos()`, `debug_view_name()` and `debug_view_from_name()` in `fa/render/renderer.h`.
- **Overdraw, cost and texel density views (M88).** `render.debug_view` takes `overdraw` (fragments per pixel, hidden ones
  included, on a heat map 1, 2, 4, 8+), `cost` (each fragment weighted by its shading work: 1 + the lights its light loop runs + its
  material's extra passes) and `uvDensity` (base colour texels per screen pixel against a target of 1, a checker where a mesh has no
  UVs). Each camera's meshes and world quads are drawn again into an image of their own, with a legend; on a GPU that cannot blend half
  floats the counts stop at 31, and the result's `counts` says so (C++: `Renderer::debug_view_precision`). See
  docs/rendering/RENDERING_PASSES.md, "Overdraw, cost and texel density".
- **Mesh compression and quantisation in the export (M88).** `factoria export` rewrites the glTF models it ships with the standard `EXT_meshopt_compression` (lossless, every platform) and `KHR_mesh_quantization` (int16 positions, octahedral normals, unorm16 UVs; android, ios and web by default). `export.meshes` `{quantize, compress}` (`auto`, `on`, `off`) and the `quantize` and `compress` import settings of a model in `assets.json` choose; skinned and morphed meshes keep float positions. The result reports `bytesBefore` and `bytesAfter` of each file, and the rewritten file is cached per platform. The encoder is `compress_glb` in `fa_scene`.
- **Export geometry report (M88).** Each model of an export report (`geometry.files`, the `Models:` text and the editor's Export window) now carries `loadMsBefore` and `loadMsAfter`, the median CPU time of decoding it with the engine's glTF reader before and after the rewrite, measured on the exporting machine and labelled so, with one line per model ("1.2 MB -> 410 KB (-66%), load 3.1 ms -> 1.4 ms on this machine") sorted by bytes saved. `assets.optimize_report` gets a `mesh_fix` finding for a model whose export would not compress (or, on phones and the web, quantise) it, naming the setting and an estimated saving.

## 0.53.0

AI that remembers and works safely beside others (M87): a project memory the assistant reads and writes, with a Memory window to see, edit, tidy and undo what it holds; a role that keeps failing is run again on a stronger model, and agents may start agents up to a depth limit; file and entity revisions so an edit made from a stale read is refused instead of overwriting; a lock per folder for chats that write there; `project.graph` says who uses an asset and what a move would break; and a check of how the game's menus look.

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

