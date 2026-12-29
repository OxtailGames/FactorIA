# Assets: bringing files in

[Assets](../ASSETS.md) > Assets: bringing files in

## Import settings

### Textures

```json
{"defaults": {"texture": {"compression": "auto"}},
 "assets": {"assets/ui/play.png": {"import": {"atlas": "ui"}},
            "assets/hero.png": {"import": {"compression": "none"}}}}
```

| Setting | Values | Default | What it does |
|---|---|---|---|
| `compression` | `auto`, `none`, `uastc`, `etc1s` | `auto` | GPU compression `factoria export` applies. `auto` is `uastc` in Android, iOS and visionOS exports and `none` in desktop exports. |
| `atlas` | a group name, or `""` | `""` | `factoria export` packs every texture of the same group into one image. |

Both are import settings, so they follow the usual order: the texture's own `import`, then `defaults.texture`, then the
built-in value. A `compression` the export does not know is reported as an export warning and treated as `auto`.

**Compression.** The export turns a PNG into a KTX2 file (Basis Universal) with its whole mip chain, and the game
transcodes it at load time to a format the GPU samples directly, so it also stays small in video memory:

- `uastc`: near lossless, 1 byte per pixel in GPU memory (RGBA8 takes 4). Use it for everything, pixel art included.
- `etc1s`: much smaller files and the same GPU memory, with visible loss (banding, smeared edges). For big photographic
  backgrounds only, never for pixel art or UI.
- `none`: the PNG ships as it is.

The format is the first of ASTC 4x4, BC7, ETC2 that the GPU reports as sampleable, else RGBA8. In practice: ASTC on
phones, tablets and Apple Silicon Macs, BC7 on Windows and Linux desktop GPUs, ETC2 where a GLES3 device has nothing else
(every GLES3 device samples it; it keeps less colour detail, since a texel's red, green and blue share one brightness
offset). A texture never fails because of its format: when the GPU takes none of them, or
creating the compressed image fails, the engine transcodes to RGBA8, which is what the PNG would have been.
`FA_TEXTURE_FORMAT=astc|bc7|etc2|rgba8` forces one (for testing; a format the GPU does not sample falls through to the
next, and `rgba8` turns GPU compression off).

What to know:

- **Twin rule.** The export ships `assets/hero.png.ktx2` instead of `assets/hero.png`. Scenes, prefabs and scripts keep
  saying `assets/hero.png`: the engine loads the `.ktx2` next to that name when it exists (also in a project, so do not
  keep `.ktx2` files you did not export in `assets/`). `assets.json`'s `analysis` and `provenance` are not affected.
- **Disk versus video memory.** A KTX2 file holds every mip level at about 1 byte per pixel, so for tiny or flat-colour
  pixel art it can be larger on disk than the PNG (the 2d-platformer tileset: 1 KB as PNG, 6 KB as KTX2) while using 4 times
  less video memory (22 KB as RGBA8, 5.5 KB as BC7). Compression pays off for big textures; set `"compression": "none"`
  on small ones if you ship over a slow link.
- **Multiples of 4.** D3D11 and WebGPU only create a compressed texture whose width and height are multiples of 4, so a
  texture of any other size stays a PNG; the export says so in one warning that lists them. Atlas images are always sized
  to multiples of 4. Textures smaller than 4 pixels on a side stay PNG without a word.
- **Failures keep the game working.** A texture the encoder cannot read or write stays a PNG and the export warns
  (in the export's warnings); nothing aborts. The icon of the platform is never converted.
- **Cache.** Encoding is slow (seconds for a large texture), so every result is cached in
  `<project>/.factoria/export-cache/<platform>/` under a hash of the pixels and the codec settings; a second export of an
  unchanged game encodes nothing. Files no export used any more are deleted from it. The folder is not shipped; it is safe
  to delete.
- Editor and `factoria run` always load your PNGs: only exports compress.

**Atlases.** Textures with the same `atlas` group are packed into `assets/atlases/<group>.png` (a second page,
`<group>-2.png`, when one does not fit). Fewer, bigger textures mean fewer draw calls: sprites of one group are drawn in
one batch. The original PNGs are dropped from the export and the shipped `assets.json` gets, for each one,
`"packed": {"atlas": "assets/atlases/ui.png", "rect": [x, y, w, h]}`; the engine draws the sprite from that rectangle, so
scenes and scripts still name `assets/ui/play.png` and the sprite keeps the size of the original picture.

- Packed textures keep 2 pixels of padding that repeats their edge pixels, so bilinear filtering and mipmaps do not bleed
  neighbours into each other. Pages are at most 2048x2048 pixels in Android and iOS exports (what every GLES3 device
  samples) and 4096x4096 on desktop; a texture too large for a page ships on its own, with a warning.
- A group name needs letters or digits (it names the file); two groups that would write the same file are reported.
- The atlas image is compressed like any texture, by its own entry in `assets.json` (`assets/atlases/ui.png`), not by
  the entries of the textures inside it: with the `auto` default it is UASTC on mobile and a PNG on desktop. Give the
  page an entry in `assets.json` to change that.
- Only textures drawn by `Sprite` (with or without `region`), `SpriteAnimator`, `ParticleEmitter` and UI widgets can be
  packed. A `Tilemap` tileset or a `MeshRenderer` texture in a group would draw the whole atlas, so `factoria validate`
  warns.

**An atlas while developing.** The export's groups are enough when your Sprites can keep naming the source PNGs: you
write `texture: "assets/ui/play.png"`, the editor and `factoria run` draw that file, and only the export packs. Pack an
atlas yourself when the game needs to pick frames by name from one texture while you work: a map of thousands of tiles and
buildings drawn from one texture (`factoria run` batches by texture, so one atlas is a few draw calls and many PNGs
are thousands), frames that a script chooses by name or by a table (a road mask, a ship's heading), or pictures that
are an atlas to begin with. `assets.pack_atlas` does it:

```
factoria call assets.pack_atlas '{"folder":"assets/src/frames","out":"assets/atlas.png","table":"data/atlas.json"}'
```

- Every image under `folder` (subfolders too) is a frame named by its path without the extension (`ship/0.png` is
  `ship/0`). They are packed tallest first into the smallest square page up to `maxSize` (default 2048; 4096 on
  desktop), each with `padding` pixels (default 2) of its own edge repeated around it, like the export's groups.
- The table is JSON: `{"texture": "assets/atlas.png", "size": [w, h], "frames": {"ship/0": {"rect": [x, y, w, h],
  "pivot": [px, py]}}}`. `rect` is in texture pixels from the top-left, exactly `Sprite.region`; `pivot` is
  `Sprite.pivot`. A script imports the table (`import atlas from "../data/atlas.json"`) and sets
  `Sprite: {texture: atlas.texture, region: atlas.frames[name].rect, pivot: atlas.frames[name].pivot}`.
- Pivots come from `<folder>/pivots.json` (`{"ship/0": [0.5, 0.2]}`); a frame without one is `[0.5, 0.5]`. Keys of an
  existing table that are not `texture`, `size` or `frames` stay, so your own data (a road mask table) can live in it.
- Packing again keeps every frame whose size did not change where it was: a new picture adds one line to the table and
  scenes that copied a rect keep drawing the same frame. The page grows (existing frames never move) when the new ones do
  not fit; a frame whose picture has another size, or that no longer fits, is placed again and reported in `moved`. Nothing is
  written when the result would be the same bytes.
- Frames with the same size and pixels are packed once (`dedupe`, default true): each name keeps its own table entry
  and pivot, all pointing at the shared `rect`, and the result's `merged` counts the frames left out of the page. Pass
  `"dedupe": false` to give every frame a place of its own.
- Pack again whenever the folder changes, and commit the PNG and the table. Sprites that name the atlas ship it as it
  is; do not also put those pictures in an `atlas` group.

### Models

`quantize` and `compress` (`auto`, `on` or `off`; `defaults.model` or the `import` of one `.glb` or `.gltf`) are read by
`factoria export` only: they choose what is done to the exported copy of the model, never to the file in the project
(docs/exporting/EXPORTING_CONTENTS.md, "Meshes"). They override `export.meshes` of `factoria.json`.

**Skin weights.** A vertex of a skinned model follows up to 8 joints: `JOINTS_0` / `WEIGHTS_0` and the second set
`JOINTS_1` / `WEIGHTS_1`, as floats or normalized bytes or shorts. With more (sets 2 and 3), the 8 heaviest are kept and
renormalised, a warning says how many vertices that changed, and `assets.validate_model` reports `too_many_influences`.
A mesh with no vertex past 4 joints is loaded and drawn as one with a single set. A mesh with 5 to 8 takes 32 bytes a
vertex instead of 20 and its skinning does about twice the work per vertex. The graphics preset's `maxSkinInfluences`
(4 in Low, else 8) draws the heaviest 4 of such a mesh, renormalised. `rig.skin` and `rig.bake` write 4 unless
`maxInfluences` says otherwise. To drop influences or unused joints of a file, or to see what its skin costs on each
platform, see [what a skin costs](ASSETS_SKIN.md) (`assets.optimize_skin`, the `skin` option of `assets.import`).

### Audio

Sounds are `.wav`, `.ogg`, `.mp3` and `.qoa` files. These settings go under `defaults.audio` (every sound) or under an
entry's `import` (one sound); the entry wins:

| Setting | Values | Default | What it does |
|---|---|---|---|
| `stream` | `auto`, `always`, `never` | `auto` | Decode the sound a little at a time while it plays instead of whole when it loads. |
| `normalize` | `true`, `false` | `false` | Play the sound at `targetLufs` so tracks and effects from different sources are equally loud. |
| `targetLufs` | -60 to 0 | `-16` | The loudness `normalize` aims at (integrated LUFS). Music and voice: -16. Effects: -18 to -12. |
| `loopStart`, `loopEnd` | seconds, 0 or more; `loopEnd` after `loopStart` | none | Where a looping sound wraps: from `loopEnd` playback jumps back to `loopStart`, so what comes before `loopStart` plays once. Without them the whole sound loops. A sound with loop points is decoded whole, never streamed. The `loop` step of an audio document writes them (docs/sound/SOUND_DOCUMENTS.md, "Audio documents"). |
| `convert` | `none`, `qoa` | `none` | Export setting: ship WAV files as QOA (about 5 times smaller, cheap to decode). |

```json
{
  "defaults": {"audio": {"normalize": true, "targetLufs": -16}},
  "assets": {
    "assets/music/theme.ogg": {"import": {"stream": "always"}},
    "assets/sfx/explosion.wav": {"import": {"convert": "qoa", "targetLufs": -12}}
  }
}
```

**Streaming.** A sound that is decoded whole costs 44.1 kHz stereo floats: a 3-minute track holds about 60 MB. A
streamed sound keeps only its encoded file, and every voice playing it decodes a few thousand frames at a time, so the
same track holds about 40 KB of decoded audio however long it is. `auto` streams the sounds longer than 10 seconds;
`always` and `never` decide by hand (`never` for a sound that must start with no decoding at all, `always` for a long
ambience). Looping restarts the decoder, pitch and fades work as for any other sound, and a streamed sound plays exactly
like the same sound decoded whole. It applies to `audio.play`, `audio.music`, `SceneSettings.music` and `AudioSource`.
`game.state` reports both under `audio`: `decodedBytes` (PCM held by loaded sounds, the buffers of the voices that stream and
the decoded music; `musicBytes` is the music alone, docs/MUSIC.md) and `streamedClips` (the loaded sounds that stream), so a
test can check that a long track really streams.

**Loudness.** FactorIA measures integrated loudness the way broadcasters do (ITU-R BS.1770-4 / EBU R128: K-weighted, in
400 ms blocks, gated at -70 LUFS and 10 LU below the average) and the sample peak in dBFS. A mono sound counts on both
sides, as it plays. With `normalize` on, the sound plays with the gain `targetLufs - measured loudness`, at most 24 dB
either way and never so high that its sample peak passes -1 dBFS (there is no limiter: a very quiet or very spiky sound
simply ends up quieter than the target). The gain applies on top of `volume` for `audio.play`, `audio.music`,
`SceneSettings.music` and `AudioSource`.

**The analysis cache.** The measurement lives in the sound's entry under `analysis` (`loudnessLufs`, `peakDb`,
`seconds`, plus `bytes` and `sha256` of the file it describes; do not edit it by hand). A record counts only while
`bytes` and `sha256` still describe the file, so editing a sound never leaves an old gain behind. Without a fresh record
the desktop engine measures the sound once when it loads it, keeps the value in memory and logs one line
(`measured 'assets/sfx/jump.wav': -21.3 LUFS ...`); that decodes the whole file, so for long tracks run the command
below once. Android and iOS never measure: a sound without a fresh record plays unchanged and a warning says so.

`assets.analyze_audio {"path": "assets/music/theme.ogg"}` measures one sound, or every sound of the project without
`path` (everything under `assets/` and every sound a scene or prefab names), stores the record with
`assets.json` and returns, for each file, `loudnessLufs`, `peakDb`, `seconds`, whether it `streams`, whether it
`normalize`s with the `gainDb` that gives, and `cached` when the record was still fresh. `factoria export` stores the
records of every shipped sound with `normalize` on, so an exported game never measures.

**Conversion to QOA.** With `convert: "qoa"` the export turns a WAV into a QOA file (a lossy format of 3.2 bits per
sample: about 5 times smaller than 16-bit WAV, and cheaper to decode than Ogg or MP3). Only WAV
files are converted; Ogg and MP3 are lossy already and ship as they are (a warning appears when an entry asks for it).
The converted file ships as the **twin** `<path>.qoa`, next to where the original would be: `assets/sfx/boom.wav` becomes
`assets/sfx/boom.wav.qoa`. Scenes and scripts keep naming `assets/sfx/boom.wav`: when that file is missing the engine
reads its twin, with the import settings of the original. The conversion is cached in
`.factoria/export-cache/<platform>/audio/` under the SHA-256 of the WAV, so only changed sounds are encoded again.
A WAV that QOA cannot hold (more than 8 channels) ships unchanged, with a warning in the export report. A `.qoa` file
also plays directly, and streams like any other long sound.

## Importing files

`assets.import` brings a file made elsewhere into the project and records where it came from. It reads files on this
machine (an absolute path, or a path relative to the project); to use something from the web, download it first and pass
the page it came from as `sourceUrl` so the credits keep it. The websites the AI looks at when it needs such a file
(and whether it may look anywhere else) are the user's choice: **Settings > AI > Assets** in the editor, `assetSources` in `ai.json`
([AI_PROVIDERS.md](../AI_PROVIDERS.md), "Asset sources").

```
assets.import {"source":"C:/art/hero.aseprite","license":"CC-BY 4.0","author":"Ana Lopez"}
assets.import {"source":"C:/art/crate.obj","path":"assets/models/crate/","license":"CC0"}
assets.import {"source":"C:/music/tune.mid","license":"CC0"}
```

A `.mid` or `.midi` becomes a song document (`assets/music/tune.song.json`), not a copy of the file: `music.import_midi` has the same import with its options
(`quantize`, `soundfont`) and docs/MUSIC.md, "MIDI", has the rules.

| Argument | Meaning |
|---|---|
| `source` | The file. Required. |
| `path` | Where it lands: a path under `assets/` that ends in the extension the result has (a `.aseprite` becomes `.png`), or a folder ending in `/`. Default: `assets/<name>.<ext>`, with sounds in `assets/audio/`, fonts in `assets/fonts/` and models in `assets/models/`. Spaces and punctuation in the name become `_`. |
| `license`, `author` | Recorded in the provenance. Pass them for anything you did not make: the credits and the store disclosures read `assets.json`. |
| `sourceUrl` | The page the file came from. It replaces the local path in `provenance.source`. |
| `ai` | `true` when an AI made it. Left out when you do not know. |
| `columns` | Aseprite and GIF only: cells per row of the sheet. |
| `name`, `timing` | GIF only: the name of the clip, and how frame delays that differ are kept (see GIF below). |
| `overwrite` | Replace files that already exist. Without it an existing file is an error that says so. |

The result lists the files written, the provenance recorded, importer details, warnings (what could not be carried over)
and next steps with the component settings to use. Each written file gets an `assets.json` entry with
`provenance: {origin: "imported", source, license, author, ai, date}`.

| Source | What lands in the project |
|---|---|
| `.png` `.jpg` `.tga` `.bmp` | Copied as they are (decoded once to check the engine can read it; the size is in `details`). |
| `.wav` `.ogg` `.mp3` | Copied into `assets/audio/`. |
| `.ttf` `.otf` | Copied into `assets/fonts/`. A game that shows Chinese, Japanese, Korean or Arabic ships such a font (see [TEXT.md](../TEXT.md)). |
| `.glb` `.gltf` | Copied into `assets/models/`, with the `.bin` buffers and images its `uri`s point at (the `.glb` carries its own data; only external files count), keeping their relative paths next to the model (`Textures/colormap.png` lands in `assets/models/Textures/`). Each copied file gets a provenance record. A missing buffer is an error, a missing image a warning. A file with the same name that is already there and identical is shared; a DIFFERENT image is kept, and the result warns (kits often ship different `colormap.png` files under one name), while a DIFFERENT buffer is an `exists` error (a model cannot load another one's geometry): import each kit into its own folder with `path` (`"assets/models/town/"`) or pass `overwrite`. `factoria validate` reports a model whose texture or buffer is missing. |
| `.aseprite` `.ase` | An image document (`<name>.image.json`) with the file's layers, cels, frames and tags, a cel PNG per layer and frame in `<name>.layers/`, and the sprite sheet baked from it with its `sheet` clips; `flat: true` makes only the PNG sheet (see Aseprite below). |
| `.gif` | An animated GIF becomes ONE PNG sprite sheet with its `sheet` entry and one clip (see GIF below). `assets.import_gif` is the same importer. |
| `.vox` | A voxel document (`<name>.voxel.json`, see MagicaVoxel below): the palette, the models placed by the scene, the layers and the animation frames. |
| `.psd` | A layered image document (`<name>.image.json`) with one PNG per layer in `<name>.layers/`, and the PNG baked from it (see PSD below). A file whose layers cannot be read imports its merged image as a PNG. |
| `.obj` (+ `.mtl`, textures) | A `.gltf` with its data embedded, plus the textures next to it. |
| `.fbx` | A `.glb` read by FactorIA itself, its textures next to it and, when it has cameras or lights, a `<name>.prefab.json` (see FBX below). |
| `.usd` `.usda` `.usdc` `.usdz` | A `.glb` read by FactorIA itself, with textures and a prefab as for `.fbx` ([USD files](ASSETS_USD.md), with their options). |
| `.abc` | An animated `.glb`, or a `.fageo` geometry cache when a mesh deforms ([Alembic files and geometry caches](ASSETS_GEOMETRY_CACHE.md), with its options). |
| `.vrm` (or a `.glb` with the VRM extension) | A character: a `.glb` in the engine's rest pose, its toon materials and a `.prefab.json` ([Ready-made characters](ASSETS_CHARACTERS.md)). |
| `.pmx` `.pmd` | A MikuMikuDance character: a `.glb`, its toon materials and a `.prefab.json` ([Ready-made characters](ASSETS_CHARACTERS.md), "MMD"). |
| `.vmd` | A MikuMikuDance motion: a `.anim.json` clip for the `model` you name, or a camera clip and its prefab (the same page). |
| `.mpg` `.mpeg` | Copied into `assets/video/` after the engine opened it (it must be MPEG-1 video; the size, length and frame rate are in `details`). |
| `.ies` | Copied into `assets/lights/` after it was parsed (an IES photometric file, LM-63, type C: vertical angles ascending within 0 to 180, one horizontal plane or a 0 to 90, 0 to 180 or 0 to 360 table, candela values of 0 or more with some light in them; a file the parser refuses is an error that names the line and the fix; the lamp's `name`, the number of `verticalAngles` and `horizontalAngles`, the `peakCandela` and, when the file gives it, the `lampLumens` are in `details`). Set `Light.ies` to it (docs/rendering/RENDERING_LIGHTING.md, "IES profiles"). The file only shapes the light: the renderer divides the table by its peak, so `Light.intensity` and `color` still set how bright it is. |
| `.cube` | Copied into `assets/luts/` after it was parsed (a 3D colour lookup table, 2 to 65 entries per side; a 1D table, a domain other than 0 to 1 or a wrong row count is an error with the line number; the size and title are in `details`). Set `PostProcess.colorGradingLut` to it (docs/rendering/RENDERING_POSTPROCESS.md, "Colour grading with a LUT"). |
| `.hdr` | Copied into `assets/hdri/` (kind `hdri`) after it was checked with the code the renderer loads it with: a Radiance panorama that is equirectangular (twice as wide as tall), at most 8192 x 4096 pixels (4096 x 2048 on WebAssembly), not cut short. A cube cross, a strip of faces or a light probe is an error that names the layout and how to convert it. A picture wider than 4096 is shrunk for the GPU when it is loaded. The sizes are in `details`. Set `SceneSettings.environmentMap` to it (docs/rendering/RENDERING_LIGHTING.md, "The environment map"). |
| `.exr` | Copied into `assets/hdri/` (kind `hdri`) after all of it was read. An equirectangular one is an environment map with the rules of `.hdr` (`details.environmentMap`); any other is a texture of linear values. `"layer"` writes one layer of the file alone. [Assets: OpenEXR pictures](ASSETS_EXR.md). |
| `.mp4` `.m4v` `.mov` `.webm` `.mkv` `.avi` | An `.mpg` in `assets/video/`, converted by ffmpeg (see "Video" below). |

Not supported (the error says what to do instead): `.blend` (export glTF from Blender), `.webp` `.psb`
(convert to PNG), `.svg` (`assets.rasterize_svg` makes the PNG), `.flac` `.m4a` `.aac` (convert to OGG or WAV), and SDF/MSDF font atlases.

### Radiance HDR (`.hdr`)

The engine has its own reader and writer of Radiance RGBE files (`fa/core/image_float.h`: `decode_hdr`, `load_hdr`,
`encode_hdr`, `save_hdr`, on the float image `ImageF`). HDR environment pictures and baked lightmaps use it; OpenEXR
([ASSETS_EXR.md](ASSETS_EXR.md)) is read in the same places. What the reader accepts:

- The `#?RADIANCE` / `#?RGBE` header, `FORMAT=32-bit_rle_rgbe` (or no `FORMAT`), `EXPOSURE` lines (recorded in
  `ImageF::exposure`, the pixels are not divided by it) and the size line `-Y <height> +X <width>`.
- Run-length rows (what HDRI tools normally write), flat rows and the old repeat marker.
- At most 16384 pixels per side and 1 GB of float pixels (8192 x 4096 RGB is 400 MB): a bigger header is refused before
  any pixel memory is asked for, with a hint to scale the picture down.
- Another orientation (`+Y`, `-X`...) and `FORMAT=32-bit_rle_xyze` are refused with an error that says how to re-export
  the file; OpenEXR is not read. A truncated or damaged file is an error that names the byte and row, never a crash.

The writer keeps each pixel as 8-bit mantissas with a shared exponent, so a value is exact to about 0.4% of the largest
channel of its pixel, which is the precision of the format.

A `.glb` compressed with `EXT_meshopt_compression` (gltfpack) or quantised with `KHR_mesh_quantization` imports and plays like a plain one: every
reader decodes it when it reads the file. What is checked and how it is read: [MODELING.md](../MODELING.md), "Compressed and quantised glTF files".

Models do not have to be files: a script can build a mesh at run time with `mesh.create` and keep it as a `.glb` with
`mesh.save` (a plain `assets/models/` file after that; docs/SCRIPTING.md, "Procedural meshes"). `factoria validate` rejects a
`mesh:N` id written in a scene or prefab, because the mesh exists only in the running game.

### GIF

`assets.import {"source":"C:/art/walk.gif"}` (or `assets.import_gif {"path":"C:/art/walk.gif","out":"assets/hero_walk.png","name":"walk"}`,
the same importer) reads an animated GIF with the engine's own decoder (`fa/core/gif.h`: disposal methods, local colour tables,
transparency, interlacing) and writes the frames as ONE PNG sprite sheet in a grid (`columns` per row, default
ceil(sqrt(frames))), with a `sheet` entry in `assets.json`: one clip, named `name` (default the file's name), that loops unless
the GIF has no loop extension. A GIF has a delay per frame and a sheet clip has one `fps`: when the delays are equal that is the
fps; otherwise `timing` `"exact"` (default) repeats a frame that shows longer (its delay divided by the greatest common
step of the delays, so one fps plays them as they were; at most 1024 cells, else it falls back to `"average"` and warns) and
`"average"` keeps every frame once at the average speed. A delay of 10 ms or less is read as 100 ms, as browsers show it. The
result lists the original delays in `details.frameDurationsMs`. A GIF repeated a number of times (not for ever) loops for
ever in the clip and the result warns. The way back is `assets.export_gif` ([Checking a sheet](ASSETS_REVIEW.md), "Playing a
clip out as a GIF"). A malformed or cut-short file is an error that names the file and the byte it fails at; the canvas and
the pixels of all the frames together are checked against `importLimits` before they are allocated.

### Aseprite

The file becomes an **image document** ([IMAGES.md](../IMAGES.md), "Frames and tags"): `<name>.image.json` with the layers
(visibility, opacity, blend mode: normal, multiply, screen, overlay, darken, lighten, color dodge, color burn, hard light,
soft light, difference, exclusion, hue, saturation, color, luminosity, add and subtract), the cels of every frame (a linked cel is
a `link`, a layer that does not change needs no cel), the frame durations and the tags with their direction and repeat count.
Each cel's picture is `<name>.layers/<layer>-<frame>.png`; groups are flattened into their layers. An indexed file keeps its
palette (an indexed document) when it has at most 81 distinct opaque colours; otherwise its layers are pixels layers and the
result says why. The sprite sheet is then BAKED from the document like any other image document: the frames in a grid, left to
right and top to bottom, `ceil(sqrt(cells))` columns wide by default (`columns` changes it), and the `sheet` entry in `assets.json`
records `columns, rows, frameWidth, frameHeight, frames` and one clip per tag (`name, firstFrame, lastFrame, fps, loop`).
A clip's `fps` is `1000 * frames / milliseconds` (the same for every frame when their durations match). A tag that plays in
reverse or ping-pong, repeats, or has frames of different durations gets extra cells at the end of the sheet that spell its
order out, so the clip plays as the file says with no `SpriteAnimator.mode`; `repeat: N` makes the clip non-looping. A file with
one frame and no tags is a document that bakes a plain PNG.

You then edit the animation with `image.pixel`, `image.draw`, `image.edit` and `image.paint` (`frame`) and `image.frame.*` /
`image.tag.*`; the PNG and its clips follow (and a change of the document makes the PNG stale, like any baked picture).
`flat: true` keeps the earlier import: one PNG sheet with the frames in order (no extra cells, no document); there a reverse or
ping-pong tag is a forward clip (set `SpriteAnimator.mode` to play it that way), a repeat count is ignored, and blend modes are
drawn as normal.

To play a clip, use the next steps of the result:

```json
{"Sprite": {"texture": "assets/hero.png"},
 "SpriteAnimator": {"columns": 4, "rows": 2, "firstFrame": 2, "lastFrame": 5, "fps": 12, "loop": true}}
```

Leave the Sprite's `region` and `size` empty: SpriteAnimator sets the region, and the frame size is the sprite size.

What is not carried over, with a warning each time: layers with the divide blend mode (drawn as normal), blend modes of a group, tilemap
layers, reference layers and layers with no pixels in any frame (left out), a tag that plays ping-pong in reverse (a document tag
plays ping-pong forward), and the z-index of cels. Slices and user data are ignored. A damaged file is an error that names
what is wrong ("frame 3 is cut short").
With `flat: true` the sheet has no extra cells: tags that play in reverse or ping-pong are forward clips, a repeat count is
ignored and blend modes other than normal are drawn as normal; each says so.

### MagicaVoxel

A MagicaVoxel `.vox` file (versions 150 and 200: MagicaVoxel 0.98 and 0.99) becomes a **voxel document** (`<name>.voxel.json`,
format `factoria.voxel/1`, read by `parse_voxel_doc`). There is no way back: the engine does not write `.vox`. A VoxelVolume shows it
with `"document": "assets/<name>.voxel.json"`; the document's `pivot` is MagicaVoxel's origin, in cells.

- **Axes.** MagicaVoxel is Z up and looks at a model from -Y; the engine grid is Y up with +Z towards the viewer. A voxel at
  MagicaVoxel `(x, y, z)` lands in the cell `(x, z, maxY - y)` (the origin is the bounds' corner): the model is turned a quarter
  about X, never mirrored, and its front still faces the viewer.
- **Palette.** The RGBA chunk is the palette; a file without one gets MagicaVoxel's default palette (`details.palette` says
  `"file"` or `"default"`). Colour index `i` of the file is palette entry `i` of the document, in the order MagicaVoxel shows it
  (the IMAP chunk). The palette's alpha comes with it.
  A document has 255 colours, so the voxels of colour index 0 and of the colour that IMAP shows as the 256th are left out, and
  the result warns with their number.
- **Materials.** A MATL chunk becomes the `metalness`, `roughness` and `emissive` of its palette entry (`_metal`, `_rough`, and
  `_emit` for an emissive type, each clamped to 0..1). Glass, density and the other properties are left out without a warning.
- **Placement.** Each model turns about its true centre and its cell `floor(size / 2)` sits at the node's `_t`: a model with
  an odd size turned in place (a mirror, a quarter turn) stays on its cells, and one with an even size swaps its cells inside the
  same footprint (a half turn of a model 2 cells wide swaps its two columns). This follows the format text and the code of
  the readers that are published; it has NOT been checked against files saved by MagicaVoxel itself, so a model with an
  even size that is turned may sit one cell away from where MagicaVoxel shows it. The scene's transform nodes
  (nTRN) give each model a position (`_t`) and an orientation (`_r`: all 24 rotations and the 24 mirrors; the byte lists the
  rows of the matrix, applied to a column vector), multiplied down the groups. All models share ONE grid,
  as big as their boxes together; where two overlap the later one wins. A file with several models and no scene graph puts them
  on top of each other, with a warning. A `_r` byte that is not one of the 48 is an error that names the node.
- **Layers.** MagicaVoxel layers (LAYR) are the document's layers, with their names (made unique) and visibility: a hidden layer
  is imported with `visible: false`, and the result warns. A node that is itself hidden (the eye icon in the scene) is left out,
  and the result warns with the count.
- **Frames.** The `_f` keyframes of the scene's transforms and shapes become frames of the document (frame 0 always exists).
  A frame is the scene exactly at its keyframe: MagicaVoxel's interpolation between keyframes is not carried, and every frame
  lasts the document's default 0.1 s. The result warns when there is more than one.
- **Limits.** A voxel count, a model, a node or a layer count above what `importLimits` allows is refused BEFORE memory is allocated
  (`maxDecompressedBytes`, `maxNodes`, `maxLayers`; the nodes are counted over all the frames together, so a group repeated by
  many keyframes is refused as a whole), as are more than 2^28 voxels placed in all (a model repeated by many nodes or frames), a document larger than 1024 cells a side or 16 Mi cells, more than 64
  layers and more than 256 frames. A scene whose models are further apart than that is an error ("span"); a scene that
  contains itself is an error that names the node. A cut-short or damaged file is an error that names the chunk and the byte,
  with the way to fix it.
- **Not carried over.** Cameras, notes, render settings, the objects' names and the rest of the material properties.

Import it again with `overwrite: true`; the path is under `assets/` unless `path` says otherwise, and it must end in
`.voxel.json`.

### PSD

A PSD (8 or 16 bit, RGB or grayscale) imports as a **layered image document** ([IMAGES.md](../IMAGES.md)): `assets/<name>.image.json`
with every layer as a `pixels` layer, one PNG per layer in `assets/<name>.layers/`, and `assets/<name>.png` baked from the document
(the path `assets.import` reports is that PNG, as before). Kept: layer names (the unicode name), position, opacity, visibility,
clipping, groups (as `group` layers) and these blend modes: normal, multiply, screen, overlay, darken, lighten, color dodge,
color burn, hard light, soft light, difference, exclusion, linear dodge (add), subtract, hue, saturation, color, luminosity. A layer
mask is baked into the layer's alpha (a disabled mask is ignored). Warned about and approximated: other blend modes (linear burn,
vivid and linear light...) and pass-through groups (image groups are isolated). Skipped with a warning: layers with no pixels
(adjustment layers, empty layers). Layer styles, vector masks, smart-object filters and the fill opacity are not read.

Edit the result with `image.layer.set`, `image.edit` and `image.paint`. If the layers cannot be read (a cut-short file, CMYK,
indexed or 32 bit colour) the merged image saved in the file becomes the PNG, with a warning that says why the layers were flattened
(for a damaged one: re-save it; for the mode: Image > Mode > RGB Color, 8 Bits/Channel). If that cannot be read either the error says
how to save it again (Maximize PSD Compatibility) or to export a PNG. Importing again needs `overwrite`, which replaces the document,
the layer PNGs and the PNG.

A PSD of a character drawn in named layers (head, upper arm, thigh...) becomes a 2D rig with one call:
`rig2d.create {image: "assets/<name>.image.json", out: ...}` ([ANIMATION_2D.md](../animation/ANIMATION_2D.md), "Rigging from parts").

### OBJ

Vertices, texture coordinates, normals and faces are imported (polygons are triangulated as a fan, which is right for
convex polygons; negative indices work). Objects and groups (`o`, `g`) become separate meshes, and a change of material
(`usemtl`) a separate primitive of the mesh. A face without normals is flat shaded; a face without texture coordinates
gets none. Materials come from the `.mtl` next to the OBJ: `Kd` (color), `d` / `Tr` (opacity) and `map_Kd` (the base
color texture, found next to the `.mtl` or the OBJ and copied next to the glTF; formats other than PNG and JPEG are
converted to PNG). The result has `details` with the vertex and triangle counts and the bounds (`boundsMin`, `boundsMax`,
`size`) in the OBJ's own units; OBJ has no unit and the engine reads 1 as 1 meter, so scale the entity if the model is not
that size. Points and lines are skipped, and a missing `.mtl` or texture leaves the material with its color only: each
is a warning, not an error. Smoothing groups and the other material maps (bump, specular) are ignored.

### FBX

FactorIA reads `.fbx` itself (binary and ASCII, versions 7.0 to 7.7): no other program is needed. An older, encrypted or
cut file is refused with its version, the byte or line, and how to export it again. **The reader has been tested with
files written by its own tests, not yet with files of the programs that export FBX**: check what came in with
`game.screenshot` and the result's `details` and `warnings`, and report a file that reads wrong.

```
assets.import {"source": "~/art/knight.fbx", "path": "assets/models/", "license": "CC0"}
```

What lands:

- **One `.glb`** with the node tree, meshes, materials, skeletons, blend shapes and animation. FBX pivots, offsets,
  pre and post rotation, rotation order, inherit type and geometric transforms are applied; the file's axes and unit
  become the engine's (+Y up, metres), and a left-handed file is converted without mirroring the model. `scale`
  multiplies the unit; `upAxis` and `frontAxis` (`"x"`, `"-x"`, `"y"`, `"-y"`, `"z"`, `"-z"`) replace what the file
  declares when that is wrong.
- **Meshes**: positions, normals (computed when the file has none: from its smoothing groups or hard edges, smooth
  when it has neither), two UV sets, vertex colors, one primitive per material. Polygons of any number of sides are
  triangulated, concave ones too; past 2048 corners, or past what one file may cost together, a polygon is filled as a
  fan and a warning says so.
- **Skins** from clusters and the bind pose. A vertex keeps its 8 strongest bones (the warning says how many had more);
  a skin over 512 joints or a mesh over 256 morph targets is imported whole and reported, because the renderer draws no more.
- **Blend shapes** become morph targets with their names; an in-between shape is a target of its own
  (`smile@50`), driven by the clip.
- **Animation**: each stack is a clip with its name (`Take`, `Take_2` when names repeat). Automatic tangents are worked
  out from the neighbouring keys. Cubic, linear and constant keys are kept when glTF can say the same; the others (rotations about several axes, weighted tangents, several layers)
  are sampled at the file's frame rate. Layers are added by their weight (additive) or replace what is under them
  (override). A visibility curve hides the meshes without a skin of its node and of the nodes below it. Curves of
  anything else (cameras, lights, material values) are not
  imported and are named in a warning.
- **Materials** to metallic-roughness: color, opacity, normal map, emission (above 1 kept), roughness and metalness,
  from the standard Phong/Lambert properties and the common PBR names. A shininess becomes a roughness. A height map
  connected as "bump" is reported, not imported: bake it to a normal map.
- **Textures** are copied next to the `.glb`, the same picture once: taken from inside the file, else looked up by the
  relative path, then by file name next to the `.fbx`, in `textures/` and in `<name>.fbm/`. A relative path is followed
  at most one folder above the `.fbx`'s own, and absolute paths of the machine that exported the file are never opened.
  A map that was not found leaves the material's numbers as they are. What was not found is listed in `details.missingTextures`; put it next to the `.fbx` and import
  again with `overwrite`.
- **Cameras and lights** (perspective or orthographic cameras; point, directional and spot lights): a model file cannot
  place them in a game, so `<name>.prefab.json` holds the model with them as children. Instantiate it; none of its
  cameras is the primary one. A camera or light that is animated, itself or a node above it, stays where it is at rest
  (a warning names it).

`skip` leaves parts out: `meshes`, `materials`, `skins`, `blendShapes`, `animations`, `cameras`, `lights`. Not imported,
each with a warning: constraints, NURBS and patches, external vertex caches and layered textures past their first layer;
hidden meshes are left out. Model files over `importLimits` are refused.

### Checking a model file: assets.validate_model

`assets.validate_model {path, ignore?, samples?}` reads a `.glb` or `.gltf` and reports what is wrong with it, even when
the importer would refuse it: accessors that leave their buffer, indices past the last vertex, NaN positions, normals
that are not unit, joints and weights that do not fit the skin, a missing `TEXCOORD`, degenerate or mirrored triangles, a
model in millimetres or Z-up, and data nothing uses. Each finding has a `code`, a `severity` (`error`, `warning`,
`info`), the places (JSON pointers in `samples`) and a `hint` with the fix. Data compressed with
`EXT_meshopt_compression` or `KHR_draco_mesh_compression` is not decoded: it is an `info` finding and the checks that need it
skip it. The element checks share a budget of 8 x `importLimits.maxVertices` elements; `truncated` says it ran out.
`assets.import` of a model runs it too: errors and warnings become warnings of the result, and `details.validate` has all
the findings.

### Video

The engine plays one video format on every platform: MPEG-1 video with MP2 sound in an `.mpg` file (decoded on the CPU by
pl_mpeg; the `Video` component, `docs.components`). `assets.import` of an `.mp4`, `.m4v`, `.mov`, `.webm`,
`.mkv` or `.avi` converts it with **ffmpeg**, which does not ship with FactorIA: `factoria setup ffmpeg` installs one, and
the importer also finds `FACTORIA_FFMPEG`, the `publish.ffmpeg` entry of `export.json`, or an `ffmpeg` in `PATH`. Without
one the error says so and names the command.

The conversion keeps the first video track and the first audio track (if any), scales a picture wider than 1280 pixels
down to 1280 (the decoder runs on the CPU), and encodes at a fixed quality (`-q:v 4`, a keyframe every 30 frames); a frame rate MPEG-1 does not allow (such as 15) is retried at 30. The result lands in `assets/video/<name>.mpg`
(or the `path` you give) with a provenance record like any import. `details` holds `width`, `height`, `fps`, `duration`,
`hasAudio` and `converter`; the warnings say when the file has no sound (it plays silently) or is over 20 MB (it ships in
the game: shorten it or lower its size). An `.mpg` you made yourself is only checked and copied, so
`ffmpeg -i in.mp4 -c:v mpeg1video -c:a mp2 -f mpeg out.mpg` also works by hand.

```json
{"Video": {"path": "assets/video/logo.mpg", "size": [1280, 720], "anchor": [0.5, 0.5], "pivot": [0.5, 0.5], "fit": "contain"}}
```

A video of a character also makes a sprite sheet: see "From a video to a sprite sheet" below (`image.sheet_from_video`).

A `Video` plays by itself (`autoplay`), follows the game clock and sends the game event `video.ended` when a video that
does not loop reaches its end; a studio intro that any button skips is in [MENUS.md](../MENUS.md).

### Effects drawn by the engine, baked: assets.bake_sheet

A glow made of three Shape2D with gradients, a burst of particles, a badge that pulses with a tween, an explosion a script
starts: drawn live they cost draw calls and CPU on every frame, and on a phone that adds up. `assets.bake_sheet` plays one
entity once, offline, and saves it as a sprite sheet; the game then draws ONE `Sprite` with a `SpriteAnimator`. It is
also the way to make animated art with the engine's own Shape2D (gradients, strokes, additive blending) instead of SVG.

```
assets.bake_sheet {"path":"assets/fx/burst.png","prefab":"prefabs/burst.prefab.json","frames":16,"fps":24,"warmup":0.5,"pivot":[0.5,0.5]}
assets.bake_sheet {"path":"assets/fx/boss.png","scene":"scenes/boss.scene.json","entity":"boss","fps":12,
  "clips":[{"name":"idle","frames":8},{"name":"die","call":"die","frames":24,"loop":false}]}
```

- **What is baked.** A prefab (`prefab`), or an entity of a scene with its children (`scene` + `entity`, the entity's id),
  alone in a private world, placed at the origin of the world whatever the scene says. Shape2D, Sprite, SpriteAnimator,
  Tint, tweens, ParticleEmitter and the entity's scripts run as in the game; nothing else is in the world (no lights: a `lit` sprite
  is drawn as in a world without lights). It needs a GPU: it draws offscreen with a transparent clear (Metal, Direct3D 11,
  OpenGL; a headless Linux needs Mesa's EGL). Without one the error is `no_gpu`.
- **Time.** The world is stepped at the project's fixed step with the world RNG seeded from `seed` (default 1), and a frame
  is captured every 1/`fps` seconds of simulated time (`fps` cannot exceed the fixed rate, 60 by default). Frame 0 is
  drawn after one step, so `onStart` has run, and after `warmup` seconds. The same prefab, seed and settings bake the
  same pixels on the same GPU; two different GPUs can differ by an edge pixel.
- **Clips.** `clips` is a list of `{name, call | event, args | data, frames, fps, loop, warmup}`. Each clip starts in a
  fresh world: `call` runs that method of the entity's behaviour (`this.explode(...args)`) after the warm-up, `event` sends
  a game event the scripts hear with `world.on`, `clip` plays a clip of the entity's Animator (see "Bake by clip name" below),
  and a clip with none of them just plays. Clips follow each other in the sheet and
  become the `clips` of its `sheet` entry (`firstFrame`, `lastFrame`, `fps`, `loop`). A method that does not exist is an
  error that names the prefab, suggests the nearest method and lists the behaviour's methods.
- **Bake by clip name.** A character built in parts (child Sprites, Bone2D bones, IK2D; docs/ANIMATION.md) is baked from the
  clips of its Animator, with no script: `clips: [{"name":"crawl","clip":"crawl"},{"name":"alert","clip":"alert"}]`. `clip` is a
  key of `Animator.clips` (a `*.anim.json` clip, or a glTF animation when the entity has a `model`). The clip plays from time 0
  with no cross-fade and the state machine is switched off, on the fixed clock, so the same clip gives the same frames every
  time. `frames` is the clip's duration times `fps`, rounded, when you do not give it (a clip that does not loop gets one more, so
  its last pose is shown; a looping clip ends one step short of its start), and `loop` is the clip's
  own when you do not give it; `fps` is the clip's `fps` or the command's. `clip` cannot be combined with `call` or `event`.
  An unknown clip is an error that lists the entity's clips with "did you mean"; an entity with no Animator says what to
  add. The recipe in the provenance keeps the `clips` as given, so `assets.regenerate` bakes the sheet again when a clip,
  a part or the prefab changes. Sky Hopper's crawler is made this way (`assets/crawler_sheet.png`).
- **Framing.** The scale is pixels per world unit (`scale`, default 1). The cell is the box that holds everything drawn in
  ANY frame, plus `margin` pixels (default 2), so a burst that grows is never cut, and the entity's origin is the same
  pixel in every frame: that pixel is the sheet's `pivot` (`[x, y]` from the TOP-LEFT of the frame). Give `pivot` to choose
  where the origin lands (a character's feet: `[0.5, 1]`, with room below the feet if the animation goes there). Give
  `frameWidth` and `frameHeight` for a fixed cell: without `scale` the animation is scaled to fit it; with `scale` it must
  fit, or the error says how big the cell has to be. `padding` (default 1) is the transparent border around each cell,
  recorded as `sheet.padding`. The bake draws on a canvas of up to 4096 pixels centred on the origin: an animation that reaches beyond it is cut, and a
  warning says so (lower `scale`).
- **Colour.** The colours are straight alpha (not premultiplied) and the edge pixels take the colour of the shape behind
  them, so a sprite scaled with filtering has no dark halo. An additive glow keeps its light: where it adds colour but no
  alpha, the brightest channel becomes the alpha. `background` puts a colour behind the frames (a sheet with a background is
  opaque); leave it out for a transparent sheet.
- **The result** is the sheet as an image, the layout (`frameWidth`, `frameHeight`, `columns`, `scale`, `pivot`), `warnings`
  (frames that are all identical: nothing moves; empty frames; a canvas that is too small) and `nextSteps`. `assets.json`
  gets the `sheet` entry and a provenance of origin `generated` with the prefab or scene as `source`; `ai` is true when that
  file or a texture it draws is recorded as AI-made (override with `ai`, and set `author` and `license`). The provenance
  holds the recipe (`provenance.recipe`): the arguments and the SHA-256 of the prefab or scene, its scripts, nested prefabs
  and textures, so `assets.regenerate` makes the sheet again after you edit the prefab and `factoria validate` says
  when it is stale.
- **Use it.** A `Sprite` with the texture and a `SpriteAnimator` with the columns, rows and fps from the result. The sheet's
  `pivot` counts from the top-left, but `Sprite.pivot` counts from the BOTTOM-LEFT (y up): to keep the baked origin where
  the entity was, set `Sprite.pivot` to `[x, 1 - y]`.
- **From the editor or MCP.** A process has one graphics device, so when this one already uses it (the editor, an MCP session
  with graphics) the bake runs in a child `factoria call` process of the same installation; from a terminal it just runs.
  `factoria call assets.bake_sheet` and a batch whose commands are all `perf.*`, `assets.bake_sheet` or `assets.bake_directions` start no graphics of
  their own.

### Sprite sheets: assets.slice_sheet

SpriteAnimator plays a uniform grid of frames. `assets.slice_sheet` makes an image fit that, in two ways:

- **A grid you know.** `{"path":"assets/walk.png","columns":4,"rows":2,"fps":12}` (or `frameWidth` / `frameHeight`
  instead of columns / rows; `frames` when the last row is partly empty). The grid is checked against the image: a
  width that `columns` does not divide is an error that lists the values that fit, and a warning names frames that are
  completely empty (a sign the grid is wrong). The image is not touched; the layout is recorded as the `sheet` entry
  in `assets.json`.
- **Frames of different sizes separated by transparent gutters**, as AI-generated and downloaded sheets often are:
  `{"path":"assets/walk_raw.png","auto":true,"frames":8,"align":"bottom"}`. Every group of touching pixels is a sprite
  (sprites whose boxes overlap count as one, so a floating spark stays with its character), sprites are ordered by rows
  then columns, and repacked into a uniform grid whose cell is the largest sprite, each one centred (`align: "bottom"`
  stands characters on the same ground line). The new PNG is `out` (default `<name>_sheet.png`; the source is kept and
  its provenance is copied, with a note). `frames` is the number of sprites you expect: a different count is an
  error that lists what was found with their positions. `columns` chooses how many frames go in a row of the new sheet.

`background: "auto"` first makes a solid background transparent, in either mode: the four corners must be the same
opaque color (JPEG noise is tolerated), the background that touches them is cleared, and the same color inside a sprite
stays. The result has the SpriteAnimator fields (`spriteAnimator`) and the Sprite `texture` to use. Aseprite files need
no slicing: `assets.import` reads their frames and tags.

A sheet whose frames wobble (feet on a different row in each frame, a body that drifts, a frame facing the other way, uneven
speed) is fixed after slicing with `image.sheet_fix` (see [IMAGES_FRAMES_TILES.md](../images/IMAGES_FRAMES_TILES.md), "Fixing a rough sheet").

### From a video to a sprite sheet: image.sheet_from_video

A video of a character walking (filmed, or made by a generator) becomes a looping sprite sheet in one call, with no
ffmpeg beyond the import: the command reads the `.mpg` that `assets.import` made (a path that is not an `.mpg` is an
error that says to import it first) and decodes it with the engine's own decoder, so the same frames come out on every
platform. `{"path":"assets/video/walk.mpg","fps":12,"background":"auto","clip":"walk"}`:

1. It samples frames at `fps` (default: the video's own, at most 60) between `from` and `to` seconds, and cuts `crop`
   `{x, y, w, h}` out of each (a crop outside the video is an error that gives the video's size). A frame that is the
   same picture as the last one kept is dropped (`sampled.duplicatesDropped`), and the clip's fps is scaled by the share
   kept, so it plays at the video's speed.
2. `background` keys one flat colour out of every frame: `"auto"` measures it from the borders of all the frames together
   (so it does not flicker; a border that is not flat is an error asking for the colour), or give `"#00ff00"`. It is
   tolerant of MPEG block noise (`tolerance`, as in `image.remove_background`). The default `"none"` keeps the picture
   opaque.
3. `loop` (default true) picks the part of the run that repeats best: the `start..end` (at least `minLoopFrames`) whose
   following frame looks most like frame `start`. Among the loops whose seam is about as good as the best one (within
   10% of it, or 0.0001), the shortest wins, so a walk filmed for four steps gives one step, with or without noise. The result reports
   `loop.start`, `end`, their times in the video and `seamError` (0 is a perfect seam), and warns when the seam is poor.
   `loop: false` keeps the whole run as a clip that does not repeat.
4. The frames are trimmed to the box they all share, laid out in a grid (`columns`, default near-square) and written as
   a PNG (`out`, default `<video name>_sheet.png` next to the video; an existing file is replaced) with a `sheet` entry
   and one clip (`clip`, default the video's name) in `assets.json`.

Limits, so a long or huge video fails at once and says what to lower: 256 sampled frames (`fps`, `from`, `to`), about
33 million pixels held while sampling (keying holds a second copy for a moment) (`crop`), and a sheet of at most 8192 px
a side. `dryRun` returns the sheet as `$image` and writes nothing. Look at the result with `assets.preview_sheet`;
`image.sheet_fix` steadies a sheet whose feet jitter or whose timing is off.

### Import limits

Every importer checks the size a file asks for BEFORE it allocates it, against a table of limits the project sets in
`factoria.json` `importLimits`. The table, how to raise or lower a limit, and what a refusal says are in
[Assets: import limits](ASSETS_IMPORT_LIMITS.md).

### Tiled and LDtk maps

A map made in Tiled or LDtk is not an asset file of the project but a level: `scene.import_map` writes it into a scene file and can
import it again after you edit it. See [Assets: importing Tiled and LDtk maps](ASSETS_IMPORT_MAPS.md).

## Checks

`factoria validate` (`project.validate`) reads the asset files, fast, from their headers, and reports warnings (a game
with warnings still runs and exports):

- **Texture size.** A texture over 4096 px on a side: many mobile GPUs cannot sample it. Over 2048 px when
  `factoria.json` `platforms` lists `android` or `ios`: low-end phones struggle. The hint says to scale it or cut it into
  tiles.
- **Alpha.** A texture drawn by a `Sprite` whose four corners are the same opaque color is probably a background that
  should be transparent: the hint gives the `assets.slice_sheet` call that clears it. A texture that is fully transparent
  draws nothing. A flat one-color image is left alone (a placeholder rectangle).
- **Recipes.** A made asset whose recipe inputs changed since it was made (stale), and a recipe whose input no longer exists
  (see "Recipes: make an asset again"); the hint holds the `assets.regenerate` call.
- **Image documents.** A `*.image.json` that does not load is an error with the JSON pointer and the fix; one never baked, or
  whose PNG `assets.json` does not record as its bake, is a warning with the `image.bake` call ([IMAGES.md](../IMAGES.md)).
- **Model documents.** A `*.model.json` that does not load is an error per issue, each with its JSON pointer and the fix;
  one never baked, or whose `.glb` `assets.json` does not record as its bake, is a warning with the `model.bake` call
  ([MODELING.md](../MODELING.md)).
- **Weight.** One shipped file over 20 MB, with a hint by kind (convert audio to OGG, compress a texture). The total of
  the shipped files against the limit of each store the game targets: Google Play's 500 MB for the base module of an app
  (`android`), and for `ios` 200 MB, above which an iPhone asks the player before downloading over cellular data, and 4 GB,
  the App Store's limit for an uncompressed app. The total is before the export's texture compression and audio
  conversion, so a game just over a limit may fit once exported (`factoria export` reports the real size).
- **Loudness.** Every sound under `assets/` and every sound a scene or prefab names: a warning when the sample peak
  reaches 0 dBFS (within 0.1 dB: probably clipped), when the integrated loudness is above -9 LUFS (very loud) or below
  -35 LUFS (very quiet, or nothing audible), and when the sound effects (sounds of 10 seconds or less) differ by more than
  12 LU in how loud they play. The levels are those of the sound as it plays: a sound whose effective import has `"normalize": true` (set in `defaults.audio` or on the sound) is judged with its gain applied (peak and LUFS after the gain), so a project that set it has no loudness warning left. The fix for most of them is `"normalize": true` in `defaults.audio`. `factoria validate`
  reuses the `analysis` records of `assets.json` while they are fresh and measures the other sounds on the spot; it
  never writes `assets.json` (run `assets.analyze_audio` to store the measurements, which makes validating fast).
  A sound that cannot be decoded is reported too.
- **Model files.** An error (not a warning) when a `.gltf` or `.glb` under `assets/` names a texture or a `.bin` buffer by a relative `uri` and the file is not there: the model would draw untextured or fail to load. The uri is resolved against the model's folder and the message names the project path it reaches (or says it climbs out of the project folder); the hint suggests the uri that works when the file exists in the project (too many leading `..`, or the same file name elsewhere under `assets/`). `assets.import` copies those files.
- **Videos.** An error when a `Video` names a file under `assets/` that is not there, or when an `.mpg` the project uses cannot be
  played (not an MPEG file, or a different codec such as H.264 inside): the hint has the ffmpeg command that converts it.
- **Atlas groups.** A texture in an `atlas` group used by a component that cannot draw from an atlas (a `Tilemap`
  tileset, a `MeshRenderer` texture): the exported game would show the whole atlas image there. Remove the texture from
  the group, or use a copy of it.
- **House style.** When `assets.json` `style` sets a rule (see "House style"), a Sprite texture that clearly breaks it (the
  `fail` verdict of `assets.check_art`): `Breaks the style rule '<rule>' ...`, with the numbers and the fix. Files in `style.ignore`
  are skipped; rules that are not set are never checked.

The shipped files are the ones the export includes ([EXPORTING.md](../EXPORTING.md), "What is shipped").

`factoria export` warns, in the warnings of its result, about textures it could not compress (and ships them as PNG),
textures whose size is not a multiple of 4, textures too large for an atlas page and atlas groups it could not write.
None of them stops the export.
