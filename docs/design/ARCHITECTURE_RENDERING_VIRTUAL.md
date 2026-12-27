# FactorIA architecture: virtual textures

What it is for a user: [ASSETS_VIRTUAL_TEXTURES.md](../assets/ASSETS_VIRTUAL_TEXTURES.md). The pieces:

| Piece | File |
|---|---|
| The page file (.fvt): geometry, directory, encoding, tile sets | `engine/core/src/virtual_texture_file.cpp` |
| The page cache: which pages are resident, LRU, the page table | `engine/render/src/virtual_texture.cpp` (CPU only) |
| Which textures are virtual, page files of a dev run, atlases, loads, uploads | `engine/render/src/assets_virtual.cpp` |
| The feedback pass and the binding of a draw | `engine/render/src/renderer_vt.cpp`, `renderer_draw.cpp` |
| Sampling | `engine/render/shaders/mesh_common.glsl`, block `fa_virtual` |

## Pages

128 x 128 texels of the picture with a border of 4 (136 x 136 stored). The mip chain ends at the first level that fits in
one page. The border covers a bilinear tap (half a texel) plus 4x anisotropy, whose level follows the short axis of the
footprint (2 more), and keeps the side a multiple of 4 for block compression. The shader clamps a tap inside the border
and shortens the derivatives it passes to the atlas to 4 texels, so no tap reads a neighbour's slot.

The file is a header, a note of what it was made from, a directory of (offset, length) and the pages: RGBA8 packed with
zstd (dev cache, exports without compression) or one small KTX2 file a page (compressed exports, transcoded to the
atlas's block format on the loading thread). Every size and offset is checked against the file before anything is
allocated (`fa_fuzz_vt`).

## The page table: where it is bound

The lit programs have no texture unit left. Nothing new is bound:

- the atlas is bound in the view of the map it stands for;
- the page tables are appended to the light data texture (`FA_LIGHT_TEX`, RGBA32F, 1024 wide), which every lit program
  already binds, in whole rows after the lights;
- one `vec4` a map in the fragment uniforms (`fa_vt[5]`) says where its table starts, the picture's size and the atlas's
  side; a height of 0 means the map is an ordinary texture.

A table is 8 header texels (first entry and pages across of each level) and one float a page, four a texel: 1 + slot x +
64 * slot y + 4096 * level of the finest resident page over it. A 32768 texture has 87,381 pages, so 22 rows (352 KB); an
8192 one 2 rows. The alternative, the table in the atlas's own mips, needs no upload of the light texture but ties the
table's size to the atlas's and wants a second sampler state for point reads; `texelFetch` from a texture already bound
needs neither.

Sampling is two `textureGrad` taps (the two levels around the footprint) mixed by hand: trilinear across pages whose
slots are unrelated. Derivatives are taken from the uv before the branch, so page borders do not disturb the level.

## Which pages: the feedback pass

The meshes of a view that have a virtual map are drawn again at 1/8 of the resolution each way (jittered by a Halton
sequence, so a still camera looks at other pixels each frame) with the debug-view program (view 4), which writes uv, the
level of the footprint and the set of maps. A compute pass copies the image to a storage buffer that is read back without
waiting, 1 to 3 frames late. Captures (screenshots) draw it at full resolution, wait, load and draw again until nothing
is missing; so do headless runs for the wait.

The free channel of the G-buffer has 8 bits, which cannot name a texture, a level and a page.

## The cache

`VirtualCache` knows textures as levels of pages and atlases as squares of slots. Each frame `plan()` hands out at most 16
loads (32 in flight), coarsest first, into free or least recently wanted slots. A page wanted in the last 8 frames is not
evicted, so a set that does not fit stays put and the coarser pages stand in; without that it would churn. The coarsest
page of each texture is asked for by the cache itself and pinned, up to half of its atlas (in the order the textures
came): past that a texture is drawn from its whole copy. A still frame allocates nothing: the request list, the
plan and the read-back buffer keep their capacity.

One atlas per pixel format, `sqrt(budget / 4 / page bytes)` slots a side, clamped to 4..30. The budget is texture
streaming's (platform and preset), used with streaming off too; what the atlases take comes off the streamed textures.
Uploads are at most 16 pages a frame (1.2 MB of RGBA8) through one staging buffer; reading and decompressing are on the
IO threads.

## The coarse copy

The texture object itself holds a whole copy (when paged, 1024 pixels at most, or 256 once the copies take a quarter of
the budget; 4096 where the device cannot page), so
everything that is not a mesh surface draw works unchanged: shadows and clipped shadows, ray tracing (hit shading reads
the bound bindless or material texture, which is this copy), probe and GI captures (deterministic: they never depend on
what happens to be resident), custom shaders that sample `fa_tex` and friends themselves, 2D.

## Pages from a callback

`AssetVirtual::add(geometry, format, provider)` makes a virtual texture whose pages a function makes on a job thread
instead of a file (a composed surface). It shares the atlases, the budget and the LRU; `generated(id)` gives what a draw
binds once its coarsest page is there.

## Cost

- Memory, 8 textures of 16384 x 16384: whole, 1.33 GB each uncompressed (10.7 GB in all) or 341 MB in BC7; paged, one
  atlas (67 MB, or 17 MB in BC7) and eight copies of 1024 (45 MB, or 11 MB).
- Main thread, a frame: reading a 240 x 135 feedback image (1080p) takes about 0.6 ms on an Apple M5; an upload batch
  copies 1.2 MB at most.
- The page tables of the textures a view draws go up with the light data texture each frame: 87 KB for a 16384 texture.

## Tests

`engine/core/tests/test_virtual_texture_file.cpp` (file, hostile input, determinism), `engine/render/tests/virtual_texture_tests.cpp`
(cache), `virtual_texture_render_tests.cpp` (pictures on a GPU), `tools/fuzz/targets/vt.cpp`.
