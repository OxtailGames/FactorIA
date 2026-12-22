# Assets: OpenEXR pictures (.exr)

[Assets](../ASSETS.md) > Assets: OpenEXR pictures (.exr)

An `.exr` holds floating point pictures: light that goes past white, not 8-bit colour. The engine reads and writes it with
its own code (`fa/core/image_exr.h`: `exr_info`, `decode_exr`, `load_exr`, `encode_exr`, `save_exr`).

## Where an .exr is used

- **HDRI sky and lighting.** `SceneSettings.environmentMap` takes an equirectangular `.exr` wherever it takes a `.hdr`,
  with the same size and layout rules ([Lighting, "The environment map"](../rendering/RENDERING_LIGHTING.md#the-environment-map-m73-p3a-2)).
  The same pixels give the same light in either format.
- **Textures.** A picture the renderer draws may be an `.exr`: the `texture` of a `MeshRenderer`, a material, a `Sprite`,
  a particle emitter or a UI box, a UI icon, a tilemap's tileset. It is read as linear light into a half-float texture,
  so values above 1 stay above 1 in it (a gamma scene shows it clamped at white). The asset pickers and `assets.list`
  count every `.exr` as `hdri`, so type the path of one you use as a texture. A device that cannot make a half-float
  texture reports it in the log. For an image that is only colour between 0 and 1, a PNG is smaller.
- **Lightmap and probe pages.** `lightmap.bake` and `probe.bake` write `.exr` pages with `"format": "exr"` (default `hdr`).
  The engine reads either.
- **Import.** `assets.import {"source": "C:/art/sky.exr"}` copies the file into `assets/hdri/` after reading all of it;
  `details` has its size, pixel type, compression and layers. `"layer": "diffuse"` writes that layer alone as a plain
  `.exr` (half when the source is half, else float).
- **Not where the pixels are needed as 8-bit colour.** Decals, the outline taken from a picture's alpha (2D shadow
  contours and bone meshes), the palette image of pixel-mode particles (`style.palette`) and the recoloured sheets of a
  character's appearance refuse an `.exr` and say so. The tools that edit, compose or check pictures (atlases, sheets,
  the art checks) work on 8-bit colour too: they refuse one or leave it unchecked. Save a PNG for these.

## What is read

- Scanline and tiled files; of a mip-mapped or rip-mapped file, the full-size level. Single-part, and multi-part files (one
  flat part: the first, or the one `layer` names).
- Half, float and uint channels; compression none, RLE, ZIPS, ZIP, PIZ and PXR24. B44, B44A, DWAA, DWAB and deep data are
  refused with an error that names them: save the picture again with one of the others.
- The channels `R`, `G`, `B` (and `A`), or `Y` (grey), without a layer name; when there are none, the only layer with
  colour, or the channel of a file that has only one. `layer` picks a layer by name (`diffuse` reads `diffuse.R`...), or
  one channel (`depth.Z`) as grey. A layer is read as a vector (`X`, `Y`, `Z` as red, green, blue) only when all three
  are there, and a layer with a single channel reads as grey. Subsampled channels and luminance-chroma (`RY`, `BY`) files
  are refused.
- The picture is the **display window**. Pixels of the data window outside it are cut off; pixels of the display window
  with no data are 0 (transparent when there is alpha).
- Values are linear light in Rec.709 primaries: a file that states other chromaticities is converted. NaN reads as 0 and
  an infinity as 1e30.
- An `.exr` stores colour multiplied by alpha. A texture read with alpha divides it back (straight alpha, like a PNG); a
  lighting or page read drops the alpha and keeps the stored colour (the picture over black).
- A wrong or missing chunk offset table (a file cut while it was written) is rebuilt from the chunks. A picture is at most
  16384 pixels a side and 1 GB of float pixels, checked from the header before memory is taken.

## What is written

Scanline files, RGB or RGBA, ZIP compressed (`encode_exr` also writes ZIPS, RLE or none, and float instead of half). The
same pixels give the same bytes. Half floats keep about 3 significant digits and reach 65504: a larger value or an
infinity is written as 65504, NaN as 0, negative values are kept.

### Screenshots and renders

```
game.screenshot {"path": "shots/frame.exr"}
render.pathtrace {"samples": 256, "path": "shots/reference.exr"}
```

The extension of `path` picks the format (`"format": "exr"` or `"png"` says it too; a contradiction is an error). A game
test does the same with `game.screenshot("shots/frame.exr")`, and so does `factoria run --screenshot-pattern` with a name ending
in `.exr`.

An `.exr` picture holds the **scene's linear light before exposure, tone mapping, colour grading and the interface**: what
the camera drew, in Rec.709, not what the screen shows. It needs:

- `SceneSettings.colorSpace` `"linear"`
  (`scene.set_component {"component": "SceneSettings", "fields": {"colorSpace": "linear"}}`): a gamma scene has no linear
  light to give.
- Float render targets. WebGL 2 and OpenGL ES 3 need `EXT_color_buffer_float` or `EXT_color_buffer_half_float`; without
  them the frame is 8 bits and there is nothing above 1 to save.
- A `path`: it cannot be shown inline. `keep`, `frames` (filmstrip), `simulate` and `forceTouch` are for PNG pictures.

The result has `peak`, the brightest value in the file (above 1 = brighter than white). `region` and `zoom` work as for a
PNG.
