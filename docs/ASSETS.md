# Assets: generate, import and ship

Art, sounds, music, voices and models get into a FactorIA game three ways, and every one of them is a command an AI can
call (MCP tool, `factoria call`, editor console):

1. **Generate** them with an asset provider (`assets.generate_image`, ...), configured like the LLM providers
   ([AI_PROVIDERS.md](AI_PROVIDERS.md)).
2. **Import** files made elsewhere (`assets.import`): Aseprite, PSD, OBJ, FBX, animated GIF (`assets.import_gif`;
   `assets.export_gif` plays a sheet clip back out as a GIF)...
3. **Write** them directly (`fs.write`), for files the engine already reads (PNG, JPG, WAV, OGG, MP3, glTF, TTF).
4. **Make** them offline, with no provider and no key: `assets.generate_texture` (materials), `assets.rasterize_svg`
   (pictures written as SVG), `assets.animate_svg` (animations written as code, baked into a sprite sheet),
   `assets.bake_sheet` (an entity the engine draws, baked into a sprite sheet), `assets.bake_directions` (a 3D model drawn from
   1 to 16 directions), `assets.bake_stack` (a voxel document or model as the slices of a SpriteStack), `assets.synth_sound`,
   `assets.generate_loop`, `assets.draw_icon`. Pictures made of layers (a gradient, a texture, an SVG, text and a
   provider's picture, with blend modes and masks) are written as a `*.image.json` document and baked to a PNG:
   [IMAGES.md](IMAGES.md).
   A 3D model (primitives, groups and transforms, with named parts and materials) is written as a `*.model.json`
   document and baked to a `.glb`: [MODELING.md](MODELING.md).

Whatever the way, `assets.json` at the project root records where each asset came from (provenance) and how the engine
and `factoria export` treat it (import settings).

## Pages

- [Assets: making them without a provider](assets/ASSETS_GENERATE.md): House style, sprite sheets, sounds, materials and SVG pictures.
- [Assets: animations written as code](assets/ASSETS_ANIMATE_SVG.md): assets.animate_svg: SVG animations baked into sprite sheets.
- [Assets: a 3D model as a sprite sheet](assets/ASSETS_BAKE_DIRECTIONS.md): assets.bake_directions: a model drawn from 1 to 16 directions into sprite sheets.
- [Assets: a voxel model as a sprite stack](assets/ASSETS_BAKE_STACK.md): assets.bake_stack: a voxel document or a model turned into the slice sheet of a SpriteStack.
- [Assets: checking, choosing and store art](assets/ASSETS_REVIEW.md): Sheets, contact sheets, candidates, art checks, reviews, the icon and store capsules.
- [Assets: procedural sprites](assets/ASSETS_SPRITES.md): sprite.generate: creatures, fish, ships, plants and faces drawn from a seed, variants on a review sheet, and `creature_parts` (a folder of pictures, one per bone of a 2D rig).
- [Assets: what a skin costs](assets/ASSETS_SKIN.md): joints, influences, vertices, morphs and skins against the budgets of desktop, mobile and web, and assets.optimize_skin.
- [Assets: OpenEXR pictures (.exr)](assets/ASSETS_EXR.md): what is read and written: HDRI skies and textures from .exr, .exr screenshots, renders and baked pages.
- [Assets: ready-made characters](assets/ASSETS_CHARACTERS.md): `.vrm`, `.pmx` and `.pmd` characters and `.vmd` motions: rest pose and retargeting, expressions, spring bones, toon materials and the licence.
- [Assets: bringing files in](assets/ASSETS_IMPORT.md): Import settings, importing files and the checks.
- [Texture streaming by mip level](assets/ASSETS_STREAMING.md): a memory budget for textures, levels loaded as the screen needs them, the textureStreaming setting.
- [Virtual textures](assets/ASSETS_VIRTUAL_TEXTURES.md): pictures up to 32768 pixels, or a set of tiles, drawn page by page within a fixed memory.
- [Mesh clusters](assets/ASSETS_MESH_CLUSTERS.md): dense static models cut into clusters at every level of detail (`.fclu`); nothing draws them yet.
- [Displacement maps](assets/ASSETS_DISPLACEMENT.md): a height picture that builds real geometry on a static mesh.
- [Assets: Alembic files and geometry caches](assets/ASSETS_GEOMETRY_CACHE.md): `.abc` imported as an animated model or a `.fageo` cache.
- [Assets: USD files](assets/ASSETS_USD.md): `.usd`, `.usda`, `.usdc` and `.usdz` imported as a model: composition, variants and what is read.
- [Assets: importing Tiled and LDtk maps](assets/ASSETS_IMPORT_MAPS.md): scene.import_map: maps into scene files, objects to prefabs, LDtk rules, importing again without losing engine edits.
- [Assets: import limits](assets/ASSETS_IMPORT_LIMITS.md): The size limits every importer checks before it allocates (`importLimits`).

## assets.json

The file is optional; the assets.* commands create and update it. Schema: `schemas/assets.schema.json`
(`factoria validate` checks it and warns about entries whose file no longer exists).

```json
{
  "format": "factoria.assets/1",
  "style": {"prompt": "16-bit pixel art, black outline", "palette": ["#1a1c2c", "#5d275d", "#b13e53", "#ef7d57"]},
  "defaults": {"texture": {"compression": "auto"}, "audio": {"normalize": true, "targetLufs": -16}},
  "assets": {
    "assets/hero.png": {
      "import": {"atlas": "characters"},
      "provenance": {"origin": "generated", "ai": true, "provider": "openai", "model": "gpt-image-1",
                     "prompt": "a knight, side view", "license": "...", "date": "2026-10-16"}
    },
    "assets/music/theme.ogg": {"import": {"stream": "always"}}
  }
}
```

- `assets` is keyed by the project-relative path. An entry has `import` (settings that override `defaults`),
  `provenance`, `sheet` (sprite-sheet layout) and `analysis` (measurements the tools cache; do not edit).
- `defaults` holds import settings per kind (`texture`, `audio`); each setting is listed below with its default.
- `style` is the house style: how images are generated and the rules art is measured against (see "House style").
- Exports ship the import settings and leave `provenance` and `style` at home.

## Who uses an asset

`project.graph` reads the project and answers from the references between its files; it changes nothing.

- `{"path": "assets/hero.png"}`: `uses` (the files this one names) and `usedBy` (the files that name it). Each entry has the
  other file, a `kind` and where the reference is: a JSON `pointer` inside a scene, prefab or other document, or a `line` of a
  script. A reference to a file that is not there has `missing: true`.
- `{"unused": true}`: assets, scenes, prefabs, timelines, songs and locale tables that no root reaches. The roots are
  `factoria.json` and everything it names (the start scene, icons, fonts, `locales/<language>.json` of each language), every
  script (`*.js`: scripts load files by name and run as tools, tests and plugins) and everything under `store/`. Files under
  `tools/`, `tests/`, `plugins/` and `docs/` are never listed. A file a script loads through a name it builds at run time
  (`"assets/enemy_" + n + ".png"`) looks unused: read the list before deleting.
- `{"rename": {"from": "assets/a.png", "to": "assets/b.png"}}` and `{"delete": "assets/a.png"}` (a file or a folder): `breaks`,
  every reference that would point nowhere afterwards, with its file and pointer or line. A rename also lists `fixes` (broken
  references that already name `to`) and `toExists`. Renaming a script (or a folder with scripts) to another folder also lists,
  with kind `outgoing`, the script's own relative imports (`./lib/x.js`) and `"./x"` literals that stop reaching their file
  (`names` is that file); a relative path that still names the same file from the new folder is not listed. `assets.move`
  (below) moves the file and rewrites these references (`fixedByCommand` is `true`).
- With no argument it gives the totals and the `caseMismatches`.

What counts as a reference: the asset fields of components (`Sprite.texture`, `Script.path`, `MeshRenderer.material`...), the
`prefab` of an instance, script `import`s and string literals that are project paths, and every string of another JSON
document that is a project path (materials, timelines, songs, locale tables, `factoria.json`), the `uri` of each buffer and
image of a `.gltf` (`buffer`, `image`), the `mtllib` of an `.obj` and the `map_*` textures of an `.mtl` (`mtllib`, `map`). A
JSON file over 4 MiB is read as text for its quoted strings (no document tree), and one over 32 MiB is skipped. `assets.json` entries are
listed with `kind: "manifest"` and `weak: true`: they describe a file but do not keep it alive, so they never stop an asset
from being `unused`. Paths are project-relative and compared case-sensitively; a reference that matches a file only when
case is ignored (`assets/Bg.png` for `assets/bg.png`) is reported with `caseOnly: true`: it works on Windows and macOS and
fails on Linux. The editor's Project panel uses the same answer: right-click > Delete... lists up to ten references that
would break ("and N more"); the lines that only come from `assets.json` are listed under their own heading, "assets.json also
lists it". The scan runs on its own thread and is cancelled, not waited for, when the dialog closes, the project changes or the
editor exits.

## Renaming and moving files: assets.move

Renaming a file outside the engine breaks whatever names it. `assets.move` renames or moves it and rewrites those names:

```
assets.move {"from": "assets/hero.png", "to": "assets/characters/hero.png", "dryRun": true}
assets.move {"from": ["assets/a.wav", "assets/b.wav"], "to": "assets/sfx"}
assets.move {"from": "prefabs/enemies", "to": "prefabs/foes"}
```

- **`from` and `to`.** A file or folder, or a list (at most 1000). `to` is the new path, or a folder that exists to move into
  (`""` is the project root); a list takes one new path for each source, or one existing folder. A new folder on the way is
  created. A rename that only changes the case works, also where the file system ignores case.
- **What goes along.** The sidecar files (`hero.png.import.json` and the rest), the `assets.json` entries, and what a model
  can only read from beside it (the buffers and pictures of a `.gltf`, the materials of an `.obj`).
- **What is rewritten.** The references `project.graph` finds, and nothing else: the paths are replaced where they are
  written, so the rest of each file keeps its bytes. In scripts that is imports and string literals that are the path. Names
  the engine reads by convention follow too: a table's or a dialogue's name in code and the voice files of a dialogue.
- **The answer.** `moved` (each rename), `rewritten` (each file, with how many references), `scripts` (the scripts among
  them), `filesRewritten`, `references` and `notRewritten` with `notRewrittenTotal`: mentions it could not rewrite (a path
  built in code, a comment), with file, line and why. Check those. Mentions are looked for with at most 200 search texts
  (the old paths and names): a move too big for that says in `note` how many renamed paths were searched for. After a real
  move, `files` (what was touched) and `undo`
  (the call that takes it back). `dryRun: true` answers the same without `files` and `undo`, and writes nothing.
- **All or nothing.** Every new content is written next to its file first, then renamed. A failure puts back what was
  changed and says so. A file another program holds open stops the move and is named, and so does one that was saved, or a
  name that appeared, while the move was writing. This does not cover the program being killed (or the computer stopping)
  in the middle of the writes: some files may then be renamed or rewritten and others not, with `.fa-tmp` files beside
  them. Restore the project from version control (or a backup).
- **Not scanned.** Folders reached through a symlink are not read: what names a moved file from inside one keeps the old
  path.
- **Undo** (`undo` in the answer) also rewrites what has named the new paths since the move.
- **Refused, with the way out:** `from` missing (with "did you mean"), a destination that exists (nothing is overwritten),
  two files that would get one name (ignoring case), a file with more than 200,000 references,
  another extension than the file had, a path outside the project or in `build/`, `exports/` or `node_modules/`, the files
  and folders the engine finds by their name (`factoria.json`, `assets.json`, `scenes/`...), the table of a language, and a
  Play session that is running. In the editor also: unsaved changes in a document it would rewrite and, for a move a
  chat asks for, a folder another chat has locked.

In the editor the same move is F2 or "Rename" and drag and drop in the Project panel (docs/editor/EDITOR_PANELS.md), and it
is one Undo step.

## Generating assets

An asset provider makes the file; the command writes it under `assets/` and records its provenance in `assets.json`.
Providers are configured once, in the user-level `ai.json` ([AI_PROVIDERS.md](AI_PROVIDERS.md), "Asset providers"): the
`assets` section says which provider makes each kind of asset.

```json
{"assets": {"image": {"provider": "openai"}, "sound": {"provider": "elevenlabs"}, "model3d": {"provider": "meshy"}}}
```

There is no default provider: generation costs money, so a kind that is not configured is an error that shows the JSON to
add. To try the whole flow offline and for free use the `fake` provider (`{"provider": "fake"}` in `ai.json`, or
`provider: "fake"` in a call). It makes small deterministic placeholders and is the provider tests should use.

| Command | Makes | Arguments |
|---|---|---|
| `assets.generate_image` | a PNG | `prompt`, `path`, `width` and `height` (default 512), `transparent`, `references`, `style` |
| `assets.generate_sprite_sheet` | a PNG grid of animation frames | `prompt`, `path`, `frames`, `columns`, `frameWidth`, `frameHeight`, `fps`, `transparent` (default true), `references`, `style` |
| `assets.generate_sound` | a sound effect | `prompt`, `path`, `seconds` |
| `assets.generate_music` | an instrumental music track | `prompt`, `path`, `seconds` |
| `assets.generate_voice` | speech | `text`, `path`, `voice` |
| `assets.generate_model` | a 3D model | `prompt`, `path` |

Every one also takes `provider` and `model` (use another one for this call), `seed` (providers that take none ignore it with
a warning), `overwrite` and `author` (the credit in the provenance; default `factoria`) and `approved` (see "What it costs").

**What it costs.** These calls bill money. Before the provider is called the command estimates the price from the provider's
`assetPricing` ([AI_PROVIDERS.md](ai-providers/AI_PROVIDERS_AGENT.md#asset-providers)), refuses a call that would pass `limits.maxAssetCostUsd`
(`perRun`, `perDay`) and, above `limits.askAboveUsd` (default $0.50, counting the small calls since the user last said yes that
were not asked about), does not make it: in the editor the user answers a card
under the chat (Approve, Approve all for this run, Cancel); over MCP or the CLI the command returns
`{"needsApproval": true, "plan": {...}}` with what, how many, the provider and the estimate (in the editor `approved` is ignored: only the
user's click on the card counts). **Ask the user, and only after
they say yes call again with the same arguments and `approved: true`. Never set `approved: true` yourself and never raise a
limit.** The result carries `estimatedCostUsd` (an estimate, not an invoice; 0 for `fake` and local programs, `null` when the
price is unknown), `costIsEstimate: true` and `cost` (the basis, what the run and the day have spent). Details and the price
table (looked up 2026-11-06, several figures unverified): [AI_COSTS.md](AI_COSTS.md#asset-generation).

- `path` is project-relative and under `assets/`. Its extension has to be the one the provider makes: `.png` for images;
  `.mp3` for OpenAI speech and ElevenLabs; `.wav` for `fake` and `asset-command` audio; `.glb` for Meshy and
  `asset-command` models, `.gltf` for the `fake` cube. A wrong one is an error that names the right path, raised before
  anything is paid for.
- A path that exists is an error unless `overwrite` is true. The old file is not kept (use git).
- Images are resized to exactly `width` x `height`; providers draw at their own sizes.
- `assets.generate_image` and `assets.generate_sprite_sheet` return the picture itself (like `game.screenshot`), so an AI
  can look at it, and ask again with a better prompt and `overwrite: true`. Keep the `prompt` of what worked: the same
  prompt gives the same picture on `fake` and `asset-command`; real providers vary on every call.
- The result carries the `provenance` record that was written. Nothing is written when the provider fails.
- `seed` goes to providers that take one (`fake`, `asset-command` with `{seed}` in its `argv`). Others ignore it, and the
  result says so in `warnings`.
- Generated files are the game's files: commit them. The import settings of assets.json (compression, atlases, streaming)
  apply to them on export like to any other file.

## Recipes: make an asset again

The offline makers (`assets.rasterize_svg`, `assets.draw_icon`, `assets.draw_capsules`, `assets.generate_texture`,
`assets.synth_sound`, `assets.generate_loop`, `music.preview`, `music.render`, `assets.pack_atlas`, `assets.slice_sheet` and `image.bake`, which draws a
layered `*.image.json`, see [IMAGES.md](IMAGES.md), and `model.bake`, which builds a `*.model.json` into a `.glb`, see
[MODELING.md](MODELING.md)) write a `recipe` inside the
asset's `provenance`:

```json
"assets/art/coin.png": {"provenance": {"origin": "generated", "ai": true, "recipe": {
  "command": "assets.rasterize_svg",
  "args": {"path": "assets/art/coin.png", "source": "assets/art/coin.svg", "width": 128, "style": "paper", "seed": 0},
  "inputs": [{"path": "assets/art/coin.svg", "sha256": "9f2c..."}]}}}
```

`args` are the arguments that give the same bytes again: paths normalised and relative to the project, the seed written out
even when you left it at its default, a font named as the engine resolved it. `inputs` are the project files the command
read, each with the sha256 it had. Files that are only given inline (`svg` text, a built-in font) are inside `args`.
A recipe may also carry `context`: a setting that is not a file but changes the bytes. `music.preview` and `music.render` write
`context.styleMusicLufs` (the style guide's music loudness, or null) when the song's master loudness follows the style, and the asset is
stale when `style.audio.loudnessLufs.music` changes. `music.render` makes a group (the whole song and its stems) with one recipe; regenerating any
of them renders the group once (docs/MUSIC.md, "Rendering a song for a game").

The recipe also travels inside the picture. The makers of a PNG (`assets.bake_sheet`, `assets.slice_sheet` with `out`,
`assets.pack_atlas`, `assets.animate_svg`, `assets.rasterize_svg`, `assets.generate_texture`, `assets.draw_icon`,
`assets.draw_capsules`, `assets.bake_directions`, `assets.bake_stack`, `image.bake`, `image.tileset.extract`,
`image.make_seamless`, `image.synthesize`, `sprite.generate`, `kit.compose` and `vector.to_rig`) write the same JSON as the `recipe` above into the file as an
`iTXt` text chunk with the key `factoria.recipe`, right after the PNG header, so a sheet copied to another project (or whose
`assets.json` entry was lost) still says how it was made. The pixels do not change and every PNG reader
ignores the chunk, but the bytes do: the chunk holds the recipe, which holds the `path` the picture was made at, so the same
picture made at two paths differs in bytes (compare pixels, or hashes of the decoded image, not the files). A picture made
before M85 has no chunk; the first run of its maker after updating rewrites it once (`assets.pack_atlas` answers
`written: true`, `assets.regenerate` says "bytes changed (same pixels)"), and the next runs leave it as it is.

- `assets.inspect {"path": "assets/fx/boom.png"}` (read-only) reads that chunk and returns `recipe`, `command` and `args`,
  `recipeSource` (`"png"`, `"assets.json"` when the picture has no chunk and only the entry has a recipe, or null),
  `matchesAssetsJson` (true when assets.json records the same recipe; false when it differs or the picture has no chunk,
  which `hasRecipeChunk` tells apart; null when assets.json has no recipe for the file), the picture's `size` and `bytes`
  and, from the entry, its `sheet`, `frames` and clip names. A PNG with no chunk is not an error: the result says so.
- `assets.regenerate {"path": ...}` runs the recipe from the picture when assets.json has no recipe for that file (a
  baked PNG copied from another project): the recipe's inputs must exist in this project (else `missing_input` names
  them), the result carries a warning that the recipe came from the file, and the maker writes the assets.json entry
  again. `all` and `stale` look at assets.json only. A chunk is a note inside a file that may come from anywhere, so it is
  trusted far less than a recipe in assets.json, and `assets.regenerate` refuses it with `unsafe_recipe` (the error names the
  JSON pointer into the recipe) unless all of this holds:
  - its command is one of `assets.bake_sheet`, `assets.slice_sheet`, `assets.rasterize_svg`, `assets.generate_texture`,
    `assets.pack_atlas`, `assets.animate_svg`, `assets.draw_icon`, `assets.bake_directions`, `assets.bake_stack`, `image.bake`,
    `image.tileset.extract`, `image.make_seamless`, `image.synthesize`, `sprite.generate` or `kit.compose` (`as: "sheet"`; with `as: "prefab"` it writes a prefab and
    pictures that one picture does not name, so use the recipe in assets.json). `assets.draw_capsules` and `vector.to_rig`
    write the chunk too and `assets.inspect` shows it, but their output names are not settled by the arguments of one
    picture (every `store/capsules/**` name, a rig's prefab and parts), so regenerate says to run them yourself with the
    arguments it prints;
  - it carries only arguments that command has; `assets.animate_svg` may not carry `prefab` or `layers`, which write more files.
    Its `ai`, `author` and `license` are dropped (the result says so): who made a file, whether an AI did and under which license
    are recorded by the project (`assets.set_provenance`), never taken from a picture;
  - the files that maker writes, worked out from the arguments with the maker's own defaults, include the file you asked for
    (`path`; `out`, which `assets.slice_sheet` must name; `out` and the `table` beside it, `.json`, for `assets.pack_atlas`;
    the picture and its `_n.png` map when `normalMap` is true for `assets.generate_texture`; the icon and its foreground, given
    or the default one, for `assets.draw_icon`; every sheet of a bake, one per variant, and the `.prefab.json` beside it, for
    `assets.bake_directions`; `out` for `image.synthesize`, and for `image.make_seamless` `out` or else `<path>-seamless.png`; the sheet, its `_n.png` map when `normals` is true and the `.prefab.json` for `assets.bake_stack`; the picture the document names for `image.bake`; the sheet `out` and the `tilemap` file for
    `image.tileset.extract`, where an existing tilemap is accepted only when it carries this command's own `extractedBy` mark,
    which stays in the file when you edit it by hand), every one of them is under `assets/` (for `image.bake`, the output its project document names), and every other file of that
    list does not exist yet;
  - every file it names, in `args` and in `inputs`, is inside the project (no `..`, no absolute path).

  It is never used for a file whose assets.json entry has a provenance record: an imported or provider-made picture keeps
  `not_regenerable`, and one made by hand `no_recipe`. Read the chunk with `assets.inspect` before regenerating a picture
  you did not make. `assets.inspect` reads PNGs up to 1 GiB.

- `assets.regenerate {"path": "assets/art/coin.png"}` runs the recipe again through the command registry with
  `overwrite: true` and reports per file `pixels changed`, `bytes changed (same pixels)`, `unchanged` or `created`, the
  size, and for sheets the layout before and after. `{"all": true}` does every asset with a recipe, `{"stale": true}` only
  those whose `inputs` no longer match (you edited the SVG), and `dryRun: true` lists what would run and changes nothing.
  An asset that `{"stale": true}` leaves alone is listed in `skipped` with `reason: "up to date..."` and `compared`: the
  inputs it hashed now (`{path, sha256}`, the same hash the recipe recorded) and the style-guide values it compared, so
  an "up to date" answer shows what it looked at: only the files in the recipe's `inputs`, not any file the command could read.
  `compared` lists at most 8 entries and `comparedCount` is how many there are in all. An asset whose inputs no longer exist is
  in `failed` with code `missing_input`, `missingInputs` (the first 8 paths) and `missingCount`.
  `assets.check_mix` takes the loop points of a sound from assets.json `import.loopStart`/`loopEnd` first (a `loopEnd` past the
  end of the file is the end) and from a WAV's `smpl` chunk only as a fallback; the engine plays only the assets.json points.
  There is no list of commands: any `assets.*` command that records a recipe works, and so do `anim3d.generate` and
  `anim3d.retarget` (a clip's inputs are its rig, plus the source clip and the source rig for a retarget: a re-fit of the rig
  makes the clips stale). An edit of a clip (`anim3d.set_keys` and the other editing commands) removes its recipe, so
  regenerate never overwrites a hand edit; the record says so in its notes. `assets.set_provenance` takes the kind `anim3d`.
  `assets.regenerate` of an `assets.animate_svg` sheet runs the command again, and the command deletes the sheets of the same
  `path` that an earlier bake made with other layers (`_back`, `_front`, `_light`) when assets.json records them as its own
  (a recipe of `assets.animate_svg` for that `path`), with their entries; the warnings name each file removed. A file of that
  name that assets.json does not record as this effect's stays.
- An asset that reads another (a sheet sliced from a picture made from an SVG) is made after it, and `stale` looks again at
  its inputs when its turn comes, so the whole chain follows one edit. Several files made by one call (an icon and its
  foreground, a texture and its normal map, the capsules of a store) are made once. What a person recorded (license, author,
  notes) is kept; the recipe and the date are new.
- Provider-made assets (`assets.generate_image` and the other providers) have no recipe: they would cost money and give a
  different result. `assets.regenerate` on one is an error that says so.
- `assets.convert_audio` and the copy `assets.slice_sheet` writes with `out` do not inherit the recipe of their source: they
  describe another file. A sheet cut in place (no `out`) replaces its own source, so its recipe is removed (the source no
  longer exists to be read); a sheet cut with `out` from a source that has a provenance record records `assets.slice_sheet` with the source as input (a source with none gives a warning instead). `assets.pack_atlas`
  records the frames and `pivots.json` as inputs: a frame added to the folder later is not seen as a change, list it in
  `frames` and run the command again. `assets.set_provenance` keeps an existing recipe.
- `factoria validate` warns about a stale asset (`assets.json` pointer `/assets/<path>/provenance/recipe`, with the exact
  `factoria call assets.regenerate '{"path":"..."}'` in the hint) and about an input that no longer exists or cannot be
  read (restore it, or run the maker again with the new path).
- In the editor, the Project panel marks a stale made asset with the word "stale" on its tile ("no source" when an input is gone), has a
  Regenerate button (the selected asset, else every stale one) and a Regenerate item in the right-click menu; when a
  source of a made asset is saved a banner offers Regenerate or Not now.

## Provenance and store disclosure

Every generated asset gets a `provenance` record in assets.json:

```json
"assets/hero.png": {"provenance": {
  "origin": "generated", "ai": true, "kind": "image", "provider": "openai", "model": "gpt-image-1",
  "prompt": "a knight, side view\n\nStyle: 16-bit pixel art", "references": ["assets/style/hero.png"],
  "license": "Output of the OpenAI API. Rights are set by OpenAI's terms: https://openai.com/policies/terms-of-use",
  "author": "factoria", "date": "2026-10-16"}}
```

`origin` is `generated` (an asset provider made it), `imported` (a file brought in) or `original` (made by hand); `ai` says
whether AI made the content; `kind` tells sound effects, music and voice apart; `license` is the provider's `license`
field in `ai.json`, or a note saying where its terms are (check them: commercial use often depends on your plan).

Four optional fields describe an asset for search and credits (an old record without them stays valid):

- `caption`: a short plain-text description of what the asset shows or sounds like ("a knight in blue armour, side
  view"), up to 1000 characters; `assets.search` matches it (see "Finding an asset: assets.search"). An asset made by
  `assets.generate_*` gets one from its prompt (the first paragraph, up to 160 characters).
- `tags`: up to 32 words (1 to 40 characters each) someone would search the asset by (`["forest", "low-poly"]`);
  `assets.search` matches them, second in weight after the file name. `assets.set_provenance` takes them.
- `licenseId`: the licence as an SPDX identifier, so tools can read it; `license` stays the free text for terms an
  identifier cannot say. Known ids: `CC0-1.0`, `CC-BY-3.0`, `CC-BY-4.0`, `CC-BY-SA-3.0`, `CC-BY-SA-4.0`,
  `CC-BY-NC-4.0`, `CC-BY-NC-SA-4.0`, `CC-BY-ND-4.0`, `OFL-1.1`, `MIT`, `Apache-2.0`, `BSD-2-Clause`, `BSD-3-Clause`,
  `Zlib`, `Unlicense`, `GPL-3.0-only`, `LGPL-3.0-only`; any other licence is `LicenseRef-<name>` (letters, digits,
  `.` and `-`), `LicenseRef-Proprietary` for a purchased asset. A near miss is an error with the id it probably means
  (`CC-BY-4` -> `CC-BY-4.0`). Per id the engine knows whether it needs attribution, allows commercial use, is
  share-alike or forbids derivatives (`fa/tooling/licenses.h`); a `LicenseRef-*` has no known terms.
- `attribution`: the credit line the licence asks for, as it should read in the credits.

`assets.check_licenses` lists what is wrong with the licence of each asset (no licence, free text instead of an id, a
non-commercial licence in a game that is sold, a credit the licence asks for with nobody to credit, share-alike and
no-derivatives notes), each with the `assets.set_provenance` call that fixes it, and `project.credits` turns the records
into the credit lines (`data/credits.json`, which the menu kit's credits screen shows). `factoria export` runs the check
(`export.licenseCheck`); see [Exporting](EXPORTING.md#asset-source-and-licence-check).

**Embedded source.** A file can also carry its provenance inside itself, as `{"factoria": "assetSource/1",
"provenance": {...}, "recipe": {...}}` (`recipe` optional; `fa/tooling/asset_source.h`), so it keeps its prompt, author,
licence, AI model and recipe when it is copied out of the project. Where it lives, per format:

| Format | Where the source is | Other metadata |
|---|---|---|
| PNG | a text chunk (`iTXt`) named `factoria.source`, next to the `factoria.recipe` chunk of a baked picture | every other chunk stays |
| WAV | a `LIST`/`INFO` chunk at the end of the file with one private sub-chunk, `FSRC` (the JSON, NUL-ended, padded to an even size) | other tools' `LIST`/`INFO` chunks (`ICMT`, `INAM`...) are not touched; the RIFF size is updated |
| Ogg Vorbis (`.ogg`) | the comment `FACTORIA_SOURCE=<json>` in the comment header (the second packet), found whatever the case of its key | other comments stay |
| glTF (`.gltf`) | `asset.extras.factoria` in the JSON | other `asset.extras` keys stay |
| GLB (`.glb`) | `asset.extras.factoria` in the JSON chunk, padded with spaces to a multiple of 4 bytes, its length and the file length updated | the BIN chunk and any other chunk are copied as they are |

Ogg Opus, MP3, FLAC and every other format cannot carry it yet: a file of those formats keeps its record in `assets.json`
only (an Ogg Opus file made by a maker or a provider reports it as a warning, see below). Each format has write, read and strip. Strip gives back the file as it was without the
source, byte for byte, for a PNG, a WAV, a glTF/GLB that was written by the engine (or any compact or indented JSON) and
an Ogg Vorbis made by the engine's encoder. An Ogg Vorbis from another encoder (libvorbis, ffmpeg) is rewritten with the
engine's header layout, since the comment packet changes size and the header pages are cut again: its pages after the
headers are copied as they are (their sequence numbers and checksums are updated), and it decodes to the same samples,
but a strip does not give back the exact bytes of its header pages. Bytes that are not a whole file of the format
(a cut-off WAV, a header that says another size, a page with a wrong checksum, a JSON chunk that does not parse) are
refused with an error that says what is wrong, and the file is not changed.

The generators write it right after the file, from the same record they write to `assets.json`: the AI providers
(`assets.generate_image`, `generate_sound`, `generate_music`, `generate_voice`, `generate_model`, `generate_sprite_sheet`
and the direction sheets), the sound makers (`assets.synth_sound`, `assets.generate_loop`, `assets.convert_audio`,
`sfx.render`, `music.render`, `audio.bake`), `model.bake` and `rig.bake` (the baked `.glb`; the LOD files, prefabs and texture
layers a bake also writes are not marked) and the picture makers (`assets.generate_texture`, `assets.rasterize_svg`,
`assets.draw_icon`, `assets.draw_capsules`, `assets.pack_atlas`, `assets.bake_sheet`, `assets.bake_directions`, `assets.bake_stack`,
`assets.animate_svg`, `assets.slice_sheet`, `image.bake`, `image.tileset.extract`, `image.make_seamless`,
`image.synthesize`, `sprite.generate`, `kit.compose`, `vector.to_rig`). Writing the source is
best effort, and it says when it fails: a file the format code cannot take (an Ogg Opus file, a damaged one) stays as the
maker wrote it, `assets.json` has the record, and the command's result has a `warnings` entry, `"<path> does not carry its
source: <why>; assets.json has the record."`. The embedded `provenance` has no `date`, `recipe` or `extras` (the date stays in
`assets.json`; the recipe is a separate member of the source), so baking the same thing again on another day gives the same bytes; the
recipe holds the path, so the same recipe written to another path gives a different file (the sound, mesh or picture inside
is the same). When both exist, a field written in `assets.json` wins over the embedded one.

**Import reads it back.** `assets.import` of a PNG, WAV, Ogg Vorbis, glTF or GLB that carries a source (a file another
FactorIA project made, or one you copied out of a game) merges it into the record in `assets.json`: what you pass
(`license`, `author`, `ai`, `sourceUrl`) wins, the file fills in the rest (caption, tags, kind...), and the import's own
defaults (today's date, where it came from) cover what is still missing. The result's `embeddedSource` lists, per file,
the fields that came from the file. What the file says about itself is the claim of whoever made it, **not verified**, so
three things never override you: the licence (a `license` you pass replaces the file's `license`, `licenseId` and
`attribution` as a whole; an `author` you pass replaces its `attribution`), the origin (it stays `imported`; a file that
claims `original` or `generated` is shown in `embeddedSource.claimed.origin`, and an import never skips the missing-licence
warning because of it) and the generation fields (prompt, model, provider, seed, references are copied only when the origin
is `generated`, which `assets.set_provenance` takes from you). `embeddedSource.claimed.notCopied` lists what was left out. The file's recipe is not recorded: its paths and
inputs belong to the project that made it, and `assets.regenerate` would run it here. A source that cannot be read (it is
not JSON, it says another format version) gives a warning that says what is wrong, and the file is imported without it.
`assets.set_provenance` does the same for a file that was copied in by hand: what its arguments say wins (the same rules), the
source the file carries fills in the rest, and `embeddedSource` names those fields. A file that cannot carry a source, or
carries none, is not read in full: its structure is looked at first, and one over 1 GiB that may carry a source gives a
warning.

**Export strips it.** A shipped game does not carry its prompts, authors or licence notes inside its files: `factoria
export` removes the embedded source from every PNG, WAV, Ogg Vorbis, glTF and GLB it ships (converted, re-encoded or copied
as they are) unless `export.keepAssetSource` is true. The export report says how many files were stripped
(`assetSourceStripped`); the project's own files are not touched. See
[Exporting](EXPORTING.md#asset-source-and-licence-check).

- `assets.provenance {"path": "assets/hero.png"}` shows one record; without `path` it lists all of them, how many are AI-made
  and the art, sound and model files under `assets/` that have no record yet.
- `assets.set_provenance` writes the record of a file the generate commands did not make: `{"path":
  "assets/music/theme.ogg", "origin": "imported", "ai": false, "license": "CC0", "licenseId": "CC0-1.0", "source": "https://example.com/theme",
  "author": "A. Composer"}` (also `caption` and `attribution`). Use `ai: true` for a file made with AI elsewhere (a Suno track, a Midjourney picture). It
  replaces the whole record.
- The importers (`assets.import`) record their files the same way.

**Store disclosure.** Steam asks whether a game has AI-generated content, which part was made before release
("pre-generated") and which is made while the game runs ("live-generated"), and wants a description of both. Other stores
and platforms ask similar questions. `assets.disclosure` answers them from the records as Markdown: pre-generated content
by category (art and images, sound effects, music, voice, 3D models) with counts, providers and models; "live-generated:
none" (the engine generates nothing at run time; say so differently only if your own scripts call an AI service); the
terms recorded for each provider; and the art, sound and model files that have no record, which the answer cannot cover
until you record them with `assets.set_provenance`. `factoria export` writes the same text as `AI_CONTENT_DISCLOSURE.md` at
the top of the export folder whenever any asset has `ai: true`, and says so in `nextSteps`. It is for you to read and
paste into the store form, not part of the game; the store's current form is what counts.

The shipped `assets.json` does not carry provenance (exports keep the import settings only).

## Finding an asset: assets.search

`assets.search {query, kind?, limit?}` finds an asset by what it shows or sounds like: `"a red potion"`, `"footstep on
gravel"`, `"a tree with no leaves"`, `"short loud sound"`, `"a 2 second explosion"`. It is read-only and offline (no
network, no model): the words of the query are matched against text and against features measured on the files
themselves, and the answer is the best matches first, each with `why` (the field, the word of the asset and the word of
the query that found it, with the points it added). The same project and query always give the same order (ties by path).

- **Text it reads**: the file name and the folders of the path, the `kind`, and in `assets.json` the `provenance` `tags`,
  `caption`, `prompt` and the other text of the record (`notes`, `author`, `provider`, `model`, `origin`, the name of the `source`). Words split at `_`, `-`, camelCase
  and digits (`FootstepGravel_01` is `footstep gravel 01`). Plurals and a table of near words are understood
  (`potion` finds `elixir`, `footstep` finds `step`), a word of 4 or more letters also matches a longer word that starts
  with it. Stop words ("a", "the", "of", "with"...) are dropped. `no`, `not` and `without` before a word say the asset must
  not have it (`"tree with no leaves"`): such an asset keeps a quarter of its score and shows `excluded` in `why`.
- **Features measured from the file** (the colour, size and length words are what the query's colour, "big", "short"
  words match):
  - a picture: its dominant colours named from a fixed table (`red`, `dark green`, `light grey`...; the nearest in OKLab,
    a colour counts by its share of the pixels, at least 0.3 of its weight), its shape and size (`small` up to 64 px a
    side, `large` from 1024, `wide`, `tall`, `square`), `transparent` when a fifth of the pixels are clear or partly clear
    (else `opaque`), and `pixel` (at most 256 px a side, 2 to 48 colours, no partial transparency) or `smooth` (more than
    256 colours);
  - a sound: its length (`short` under 1 s, `long` from 8 s, and a number: `"2 seconds"`, `"1.5s"` matches a sound within
    20%), its loudness (`loud` from -14 LUFS, `quiet` to -30 LUFS, `silent`) and its timbre from the first 10 s (`bright` with a
    spectral centroid from 3000 Hz, `dark` to 600 Hz, `noisy` for a flat spectrum, `tonal` for a peaky one);
  - a model (`.glb`, `.gltf` with the data inside the file): its size (`small` under 1 m, `large` from 10 m, `tall`,
    `wide`), its parts (node names) and its materials.
    A `.gltf` that points at an outside `.bin` is listed by its text only.
- **Weights** (points per matching query word, times the match quality: exact 1, near word 0.7, prefix 0.5): name 10,
  tags 8, caption 6, colour 6 (times the colour's share), a length in numbers 6, material 5, path 4, `short`/`long` 4, part 4,
  prompt 3, kind 3, size 3, transparency 3, style (`pixel`, `smooth`) 3, loudness 3, timbre 3, other text 2. The score is the sum times
  `0.5 + 0.5 * coverage`, where `coverage` is the share of the query's words that found something; it is rounded to 2
  decimals.
- **`kind`** narrows the search: `texture` (also `image`, `picture`, `sprite`), `audio` (`sound`, `sfx`, `music`), `model`
  (`mesh`, `3d`), `font`, `video`, `hdri`. A kind word inside the query ("a red sprite") only scores the kind (3
  points), it does not filter. `limit` is 1 to 200 (default 20).
  `.qoa` and `.ktx2` twins of a `.wav` or a `.png` are not listed twice, and hidden folders are skipped.
- **The index** is cached in `.factoria/assets-search.json` (format `factoria.assets-search/1`), one entry per file keyed
  by its size, times and identity: a second search opens no asset file, and a changed file is the only one measured
  again. `index` in the answer says how many files were `reused`, `computed` and `filesRead`. A missing, old or damaged
  cache is rebuilt, never an error; a cache that cannot be written (another program holds it open, a read-only folder)
  is a `cacheNote`, and the search still answers. The cache is a generated file: keep it out of version control
  (`.factoria/` is already ignored by the new-project `.gitignore`).
- **Caps** (counts, never time, so the answer does not depend on the machine): 20000 files looked at (`truncated` says
  more exist), a query of at most 500 characters and 12 words, at most 1500 files measured per call (`index.pending`
  counts the rest: search again and they are measured), a file over 64 MB or a picture over 16 megapixels is listed by
  its text only, sounds are measured on their first 10 seconds.

The Project panel's **Meaning** checkbox runs the same search from the editor (docs/editor/EDITOR_PANELS.md, "Project
panel"). The result carries the project's own text (captions and prompts), so for an AI session it is project content
like `design.review` and `assets.list` results.
