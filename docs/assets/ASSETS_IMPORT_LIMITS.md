# Assets: import limits

[Assets](../ASSETS.md) > [Assets: bringing files in](ASSETS_IMPORT.md) > Assets: import limits

Every importer checks the size a file asks for BEFORE it allocates it: a few bytes of a damaged or hostile file can claim a
60000 x 60000 picture, millions of glTF nodes or a 40 GB deflate stream. All the limits live in one table, with defaults far above
any real asset, and the project sets them in `factoria.json`:

```json
{"importLimits": {"maxImagePixels": 268435456, "maxNodes": 500000}}
```

Leave a key out to keep its default. Two old bounds are stricter than before: a PSD layer was limited to 200 M pixels and is now
limited to `maxImagePixels` (2^27, 134 M), and a PSD canvas was limited to 30000 pixels per side and is now limited to 32768 per
side and `maxImagePixels` in all; a project with PSD files over that raises `maxImagePixels`. The keys, what each measures and its default:

- `maxImageSide` (32768): the longest side of one picture, in pixels (an image, a KTX2 texture, a PSD or Aseprite canvas, a PSD
  layer, the frame of a video).
- `maxImagePixels` (134217728): width x height of one picture or layer; an RGBA8 copy takes 4 bytes of each (512 MB at the default). An
  Aseprite file's frames become one sprite sheet, so their pixels together count as one picture. A project with pictures over
  this raises BOTH `maxImagePixels` and `maxDecompressedBytes` (below): the bytes a picture unpacks to are checked against the second.
- `maxVirtualTexturePixels` (268435456): width x height of a picture that is cut into pages as a
  [virtual texture](ASSETS_VIRTUAL_TEXTURES.md), or of one tile of a set. It stands in for `maxImagePixels` for those
  (the larger of the two applies) and raises what they may unpack to with it.
- `maxLayers` (4096): the layers of a PSD or Aseprite file and the frames of an Aseprite file.
- `maxNodes` (200000): each of the counts of a glTF or GLB file (nodes, meshes, materials, images, skins, animations, textures,
  samplers, scenes, cameras, accessors, buffers and bufferViews), the objects of an OBJ file, and the
  elements of an SVG file (`vector.*`) or the shapes and paths an SVG draws (`assets.rasterize_svg`).
- `maxVertices` (50000000): the `count` of each glTF accessor (a sparse one too) and the vertices the mesh nodes of a glTF place
  in all, of an OBJ file (its `v` lines, its
  `vn` lines, its `vt` lines and the corners of its faces, each counted on its own, not added together) and the path points of an SVG.
- `maxDecompressedBytes` (1073741824): the bytes one compressed stream, or one picture, may expand to: a PSD channel, an Aseprite
  cel, any stream `zlib_decompress` inflates (PSD channels; a script or tool that calls it passes its own limits; a save file passes its own fixed limits) and
  a picture after it is decoded. For a picture the bytes it holds are counted from its header before any pixel exists (a PNG, JPEG
  or other picture the engine decodes, whose deflate stream is therefore bounded by the picture's size): width x height x the larger of 4
  (the RGBA8 copy the engine converts it to) and its own channels at their depth, so a 16-bit RGBA picture counts 8 bytes a pixel
  and a KTX2 texture the sum of its mip levels. At the default that is 268 M RGBA8 pixels, twice `maxImagePixels`; a project
  that raises `maxImagePixels` or `maxImageSide` past it raises `maxDecompressedBytes` with it, or the picture is refused by this
  one. The size a stream declares is checked first; one that claims more than 1032 times its own length (the most a deflate stream
  can expand) is refused whatever this says. The inflater itself stops at the limit, so a stream that expands past what it said, or
  one that said nothing, is refused when it reaches the limit, not after allocating it. The layers of one PSD file are also bounded
  together: their pixels as RGBA8 (4 bytes each) may not add up to more than this (1 GB: 268 M pixels at the default), because
  each layer is decoded to a picture of its own and the file asks for all of them at once. A PSD over it is not refused: the
  merged image is imported and the warning names `importLimits.maxDecompressedBytes` and the layer where the budget ran out;
  raise it to import the layers. The cels of one Aseprite file are counted by the bytes they are stored in (an indexed file: 1 byte
  per pixel; RGBA: 4; grayscale: 2), and the whole file must fit this, because all its cels are decoded at once.
  If the computer runs out of memory before the limit, the error says so and suggests LOWERING this setting.
- `maxFileBytes` (536870912): the bytes of a source file `assets.import` reads, of an SVG source (`assets.rasterize_svg`, `vector.*`,
  `assets.animate`, the SVG layers of image documents: checked before it is parsed), of a glTF (and the
  `byteLength` each of its buffers declares, with every `byteOffset` and `byteStride`), and of an OBJ file's `.mtl` and the
  textures it names. The images next to a glTF are bounded when they are decoded, by `maxImageSide` and `maxImagePixels`.

A file over a limit is refused, nothing is written, and the error says which: for example
`tiles.png: 40000 x 30000 pixels (1.2 G) is over the import limit maxImagePixels = 134217728 (width x height of one picture or layer, in pixels, 134.2 M).`
with the hint `Raise "importLimits.maxImagePixels" in factoria.json if the file is meant to be this large, or make the file smaller.`
A value that is not a whole number, or a key that is not in the list, is an error that names its place in `factoria.json`
(`factoria.json#/importLimits/maxLayer`) and the nearest key. Lowering a limit is a way to refuse hostile files sooner.

The table is the project's everywhere a picture, model, heightmap or vector drawing of it is decoded:

- `assets.import` (pictures, PSD, Aseprite, glTF/GLB, OBJ with its `.mtl` and textures, SVG, heightmaps);
- the tools that read the project's pictures: `project.validate`, `assets.check_art`, `assets.pack_atlas`,
  `assets.contact_sheet`, `assets.slice_sheet`, `assets.draw_capsules`, `assets.preview_sheet`, `assets.regenerate`,
  `assets.review_sheet`, the image documents (`image.*`, tile and frame commands, the rendering of a document's pixel
  layers and SVG layers), `vector.*` and `assets.rasterize_svg`, `assets.animate`, the export's texture conversion, the
  icons, the model texture bake and impostors, the model import;
- the AI tools that read a picture (the reviews, the image providers' replies written to the project);
- the editor's panels that load a project picture (the viewport's textures, the platform icons, the animation preview), through
  the open project's table;
- the terrain commands (`terrain3d.*`: the World's table), and the engine itself when the game runs (textures and glTF
  models, terrain heightmaps, holes and splat maps and layer pictures, the window icon). A game reads `importLimits` of its
  own `factoria.json` at start and again at the next scene load after the file changed (nothing watches the file while a scene
  runs). There is one table, so a file the importer accepts is read by the game.
- the tools that read models or videos: `project.validate`, `anim3d.*`, `assets.contact_sheet`, `assets.preview_in_scene`,
  `model.import_clean`, `model.bake` and `assets.import` of a video use the project's `importLimits` too.

A glTF or GLB is checked before it is parsed (`gltf_check_limits`): the file size against `maxFileBytes`; the counts
listed under `maxNodes`; each `byteLength`, `byteOffset` and `byteStride` against `maxFileBytes`; each accessor `count` (and its
sparse count) and the total vertices placed by all the mesh nodes against `maxVertices`; the sum of the buffers against
`maxDecompressedBytes`. A count, offset or size that is not a non-negative integer (`5000.0`, `5000.5`, `-1`) is refused,
with its JSON pointer. The models the engine loads when the game runs (mesh geometry, surface, skeleton, physics shapes,
animation, particles, occlusion, the model `mesh` node) use the World's or the renderer's table. Each cache keeps the limits its
entry was read under, so a change of the table takes effect without a restart: a model read under generous limits is read again
(and refused) after they are lowered, and one that was refused loads after they are raised. The renderer's own loaded meshes and
textures are the exception: they stay on the GPU when a limit is lowered (see below). Collider shapes, an Animator's skeleton,
a particle emitter's mesh and the occluders notice the change on their next step; a collider or skeleton that was refused
stays refused only while the limits stay as they were. The `bones2d` sprite outlines and the script's
`render.textureFromPNG` use the project's table too. There is no OBJ loader in the engine, only the importer reads OBJ.

A PSD layer record is checked once, in 64 bits, before its channels; a layer whose stream breaks the ratio of 1032 (the
deflate bound, which is not one of this table's limits) makes the importer fall back to the merged image of the file, with a
warning, like any layer that cannot be read; a layer over `maxImagePixels`, `maxImageSide` or `maxDecompressedBytes` is
refused. The names of the layers and files are put in the error only when there is one.

Not part of this table, with fixed bounds of their own: the `.hdr` and `.exr` readers (their own constants; an `.exr`
import or texture also keeps to `maxImageSide`, `maxImagePixels` and `maxDecompressedBytes`), the `.cube` and `.ies`
readers, MIDI, SoundFont and font files (out of scope: they are not project picture, model or terrain imports), and the save
files of a game (`storage.*`: a fixed bound, the default 1 GiB, so that lowering `importLimits` for art never makes a player's
saves unreadable; its error names the key and suggests `storage.remove` or restoring a backup). The readers that decode something without a project in reach
(the fuzz targets, the replies of an AI provider's edit, the editor's clipboard pictures) keep the defaults. Not counted
either: the sizes a GPU or an option fixes, such as the 16384-pixel side of a repacked sprite sheet, the `size` of an SVG
rasterization and the width videos are scaled to.

A video (`Video` component, `.mpg`) is checked when the game opens it: the width and height in its header go through
`maxImageSide` and `maxImagePixels`, before any frame buffer exists. The `Video` component of a game takes the World's table. A video
over a limit does not play, and the log says once, in the "video" category, which limit and the setting that raises it
(`importLimits.maxImageSide` in `factoria.json`).

A texture or model the renderer refused because of a limit shows the missing-texture checker and keeps its failure. When the
renderer's table changes (`Renderer::set_import_limits`, called when the project's `factoria.json` is read again), the next frame
that asks for it reads it again with the new table: raised enough, it loads in place (the pointers things hold stay valid), and
under the same table it is refused again with one new error. A texture or model that already loaded is not taken back when a limit is
lowered: it stays on the GPU until its file reloads or the game restarts. A texture packed into an atlas (`assets.json` `packed`) follows its atlas: when the atlas was
refused by a limit, the pictures packed into it are refused too and load again, with the atlas, after the limit is raised. A refusal
that has nothing to do with limits (a missing or damaged file) is not tried again by a change of the table, only by a reload of the file.
