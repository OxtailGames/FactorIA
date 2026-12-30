# Virtual textures

A virtual texture is one very large picture on a mesh (a unique ground, a painted rock face, a character sheet, a scanned
wall) drawn with a fixed amount of video memory. The picture is cut into **pages** of 128 x 128 texels; only the pages the
camera sees are on the GPU, and at the mip level it sees them. A 32768 x 32768 texture costs the same video memory as an
8192 x 8192 one.

A page that is not there yet is never a hole: the shader reads the finest coarser page that is resident, and the coarsest
page of every virtual texture stays resident. When the fine page arrives, the picture gets sharper.

## Turning it on

Per texture, in `assets.json` (an entry's `import`, or `defaults.texture`):

| `virtual` | Meaning |
|---|---|
| `"auto"` (default) | Virtual when a side is over 8192 pixels, the other is 2048 or more, and only meshes use it (below). |
| `"on"` | Virtual whatever its size and its use. On the `1001` file of a tile set, it joins the tiles. |
| `"off"` | An ordinary texture. |

```json
{ "assets": { "assets/ground.png": { "import": { "virtual": "on" } } } }
```

Then use the texture as any other: `MeshRenderer.texture`, `normalMap`, a material's maps. There is nothing to place or to
size in the scene.

Sources: `.png`, `.jpg`, `.jpeg`, `.bmp`, `.tga`. A single file may hold up to 268435456 pixels (16384 x 16384):
`importLimits.maxVirtualTexturePixels` in `factoria.json`, a limit of its own, since a picture cut into pages is never one
GPU texture. Making its pages takes about 8 bytes of memory per pixel (2 GB for 16384 x 16384). A larger picture, up to
32768 on a side, needs that limit raised or a tile set, whose files are decoded one at a time.

## What "auto" pages

Only meshes read pages, so `"auto"` leaves alone every picture that something else reads too: it would be drawn from the
small coarse copy there. A picture counts as a mesh's when a `MeshRenderer` or `GeometryCache` of a scene or prefab names
it in `texture` or `normalMap`, or a model's own material does (`.gltf`, `.glb`, `.mtl`). It stays whole when a sprite, a
UI widget, a sky, a decal, a terrain, a script, a data file or a shader material's `textures` name it as well, and when
nothing names it (a script that builds the path). The development run and the export apply the same rule to the same
project files.

## Tile sets

Several files can be one picture: `name.1001.png`, `name.1002.png` and on. `1001` is the bottom left tile, the number
grows to the right up to ten columns (`1010`), and `1011` starts the row above. Every tile has the same size; one left out
is black. They are joined only when the import settings of the `1001` file itself say `"virtual": "on"` (not the
project's default): then name the `1001` file in the scene. Without it they are separate pictures, and the log says once
how to join them when a mesh draws the `1001` file. An export leaves out the joined tiles; one that something else names
ships too.

## The page file

The import cuts every mip level into pages and writes one `.fvt` file with a directory at the front, so that one page is
one read of a range. Each page is stored with a border of 4 texels of its neighbours (136 x 136): the picture repeats, a
bilinear tap reaches half a texel out of a page and 4x anisotropy, whose mip level follows the short axis of the
footprint, reaches 2 more, and 136 stays a multiple of the 4 x 4 blocks of the compressed formats. The same source and
settings give the same bytes.

- **While you develop** the engine makes the file in the background the first time the texture is drawn (into the cache
  folder, again when the source, or the rows and columns of a tile set, change). Until a job has read the coarse copy
  from it (also when the file is already there) the texture is flat grey, and a normal map is left out. If the pages
  cannot be made, the error says why and a single file that the GPU takes is drawn whole. These pages are RGBA8 packed
  with zstd. A value of `virtual` that is none of the three counts as `"auto"`, with a warning.
- **An export** ships the `.fvt` file in place of the picture. With texture compression on, every page is a small KTX2
  file of its own, transcoded to the block format of the device (BC7, ASTC) when it is read; a device reads only the
  pages it asks for, never the whole file ([EXPORTING_CONTENTS.md](../exporting/EXPORTING_CONTENTS.md)).

## Memory

The pages live in one **atlas** per pixel format, a square of at most 30 x 30 pages (4080 x 4080 texels: about 64 MB
uncompressed, 16 MB in BC7). Its size comes out of the texture budget: a quarter of
`render.textureStreaming.budgetMB` (or the mobile or web one, and never more than the quality preset's cap) per atlas,
with streaming on or off. With streaming on, the streamed textures get what the atlases leave. A smaller budget or preset
set while the game runs shrinks the atlases, and their pages are read again.

Beside its pages each virtual texture keeps a **coarse copy** as an ordinary texture: at most 1024 x 1024 pixels, and at
most 256 x 256 for the textures loaded once those copies fill a quarter of the budget. That copy is what shadows, rays,
probes and every use that is not a mesh's surface read. Atlases and copies count in `textureMB`.

The coarsest page of a virtual texture stays resident, up to half of an atlas's slots; with more virtual textures than
that, the ones loaded last are drawn from their coarse copy. The atlases hold their size with any number of textures;
the coarse copies do not: each one past the first quarter of the budget still takes about 350 KB, and one already loaded
keeps its size when the budget shrinks.

A still camera stops loading: the pages it needs are resident and `uploads` in `render.stats` stops growing. When a view
needs more pages than the atlas holds, what is resident stays and the rest is shown from coarser pages (`missing` above
0); give it a larger `budgetMB`, or less detail.

## What reads pages and what reads the coarse copy

| Reads pages | Reads the coarse copy |
|---|---|
| The maps of a mesh's standard and lit materials: base colour, normal, metallic-roughness, occlusion, emissive | Shadows and clipped shadows |
| Material graphs and project shaders that take their maps from the material inputs | Ray traced effects and the path tracer |
| | Light probe and global illumination captures |
| | Custom shaders that sample `fa_tex` and the other map samplers themselves |
| | 2D sprites, tilemaps, UI, particles, decals, terrain |

So a shadow of an alpha clipped leaf cut out of a virtual texture, and what a mirror ray hits, show the picture at the
size of the coarse copy.

## Devices that cannot page

Paging needs compute shaders and reading the GPU back without waiting (`render.supports` row `virtualTextures`). OpenGL ES
3 and WebGL 2 have neither: there the texture is one ordinary copy of at most 4096 x 4096 pixels (less where the GPU
takes less), in RGBA8. An export for those platforms still ships the whole page file. With texture streaming on, a
colour map loads its smallest levels only and reads finer ones from the page file as the view needs them, under the
streaming budget, unless its import says `"streaming": "never"`; normal and other data maps keep the whole copy.

## Looking at it

- `render.stats` has `virtualTextures`: `resident`, `wanted`, `missing`, `loading`, `capacity` (pages), `uploads`,
  `evictions`, `atlasMB`, `coarseMB`, `failed`, `feedbackReads` (images read back to learn which pages the view needs:
  one a frame while something moves or is missing, one every four frames of a still view).
- `render.debug_view {"view":"virtualPages"}` colours each mesh's base colour by the mip level it is read at, with black
  lines between pages. A page that is still coarse shows the colour of its coarser level.
- `assets.preload` with `area` reads the pages of a part of a virtual texture before the camera gets there:

```
assets.preload {"paths":["assets/ground.png"],"area":[0.25,0.25,0.5,0.5],"level":0}
```

`area` is `[u0, v0, u1, v1]` in texture coordinates; `level` is a mip level (0 = full size). Without `level`, the finest
one at which the area is at most 256 pages is read. One request loads at most 256 pages: a finer level than fits that is
raised to the first that does. An area of a texture whose page file is not made yet is listed in `areaWaits` of the
result: it is read if the pages arrive within 1800 frames.
