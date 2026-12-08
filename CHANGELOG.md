# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

- **Model panel knobs and variants (M81).** The Model panel lists the document's knobs (a slider, drag field, switch, combo or colour per knob, with its doc string as the tooltip): dragging a slider moves the viewport and letting go writes the knob's default as one `model.edit` (op `knob`) and one undo step; **+ Knob** adds one and **remove** takes an unused one out (`remove_knob`). A parameter that a knob drives shows the knob's value with **Unbind** (writes the value as a plain number, one undo step), and **bind** on a parameter points it (or one entry of a vector) at a knob with an optional scale and offset (op `bind`). **Variants...** runs `model.variants` then `review.sheet` in a child process and opens the variants in the Review window. Autotest section M6.
- **Guides for cleaner art (M81).** The AI guide has a recipe, 9.23.1, with the order to follow for a rough source (check_art and its fix, pixel grid and `pixelSize: "auto"`, sheets from video and `image.sheet_fix`, directions with their drift numbers and redo, tracing, model variants); the make-art skill and the retro-2d template point to it.
- **Project panel art actions (M81).** Right-click a video for **Make sprite sheet...**, a PNG for **Fix sheet...** and **Trace to vector...** (the SVG opens in the Vector panel). Each is a popup with the command's main options, **Preview** (a dry run that writes nothing) and a button that runs it in a child process, so the editor never waits; a failure shows the command's own message and hint.
- **Image panel art tools and Art check (M81).** An Art tools section in the Image panel runs Detect pixel grid (with Snap to grid), To pixel art (auto), Clean edges and Remove background on the selected layer, each as one undo step, and the inspector shows the doc string of the `cleanEdges` and `removeBackground` effect fields. A new Art check window (the panel's Check art button, or the Project panel's right-click menu on a texture) lists every `assets.check_art` rule and has a button for each rule that carries a fix.

## 0.46.0

Retro looks done right (M80): a game can draw at a fixed console-like resolution scaled by whole pixels (`render.lowRes`), limit the finished picture to a palette with ordered dithering, show it through a CRT, LCD, composite, VHS or text screen (`render.screen`), and give 3D scenes the vertex snapping, affine textures, low colour depth and linear fog of early consoles. Everything is off by default and costs nothing when off. Two templates (`retro-2d`, `retro-3d`) start from these looks, the menu kit has a Retro display page for players, the editor's Graphics window and `project.graphics` set them, and the image tools gained more dither methods, palette files and indexed PNG export.

- **Retro templates and settings (M80.4).** `factoria new --template retro-2d` (320x240 whole-pixel low resolution, a 16-colour palette with dither, a
  CRT screen one line away) and `retro-3d` (320x240, vertex snapping, affine textures, nearest filtering, colour depth 5, linear fog) start from a
  retro look; each README says which setting makes which part of it. The menu kit has a sixth graphics page, Retro display, where the player picks the
  screen mode, the scanline and curvature strength, the low-resolution scaling and pixel filter and can turn the game's palette off; each control
  shows only when `renderer.supports` says the renderer can draw it. `project.graphics` and the editor's Graphics window (groups Low resolution and
  Display screen) read and write `render.lowRes` and `render.screen`. The AI guide has a Retro looks section.
- **A recording keeps one frame size.** `--record-video` keeps the size of its first frame: if `window.lowRes` or `window.screen` changes the
  picture's size mid-recording, the video stops there with a message, the frames already recorded are kept in a finished file and the run goes on to
  its end (exit code 2).

- **Palette and dither as a post effect (M80.2, runtime).** `PostProcess.paletteEnabled` limits the finished picture to a palette: a built-in
  name (`1bit`, `handheld4`, `grey4`, `grey8`, `pc16`, `rgb332`, `websafe216`) or a project `.pal`, `.gpl`, `.hex` or `.png` file in `palette`, with the
  nearest colour chosen in OKLab. `paletteDither` (`none`, `bayer2` .. `bayer16`, `clusteredDot`, `blueNoise`), `paletteDitherStrength` and
  `paletteDitherScale` spread the colours that are not in the palette over neighbouring pixels. It runs in the final pass after the grain and before
  the colour filter, and the one-step banding noise is off while it is on. Error-diffusion names (`floydSteinberg`...) are refused with a message that
  points to `image.dither`. A volume switches the palette name at half influence and fades the dither. The looks `1bit` and `handheld4` apply it in one
  command. Off it costs nothing; on, a 1 MB table is made when first used and released after about 120 drawn frames. `render.supports` row `palette`,
  custom post position `before:palette`; docs/rendering/RENDERING_POSTPROCESS.md, "The palette".

- **Display screens (M80.3).** `render.screen` in `factoria.json` and `window.screen` show the finished picture the way a CRT (scanlines, a phosphor
  mask, curvature, bloom, afterglow, vignette), an LCD (a pixel grid, ghosting, a backlight tint), a composite signal (NTSC or PAL colour bleed and dot
  crawl) or a VHS tape (tracking bands, noise, colour shift, line wobble) would. It is one pass at the end of the frame, after the HUD and before the
  accessibility colour filter; with `render.lowRes` on the pattern follows the pixels of the low-resolution picture. `none` (the default) draws no
  pass and makes no image, so off draws what earlier versions draw. The curvature bends the drawing, not the pointer. `render.supports` has the rows
  `screen.crt`, `screen.lcd`, `screen.composite` and `screen.vhs`. See docs/rendering/RENDERING_SCREENS.md.
- **Text screen (M80.3).** `render.screen.mode` `"text"` (and `window.screen = { mode: "text", text: {...} }`) draws the picture as a grid of glyphs of a
  font: a downsample pass makes one texel per cell (mean colour, brightness, edge direction) and the screen pass draws the glyph of a `charset` (dark to
  light) that the brightness picks, in the colour of the cell (`colors` `cell`), in one colour (`mono`) or in the nearest colour of a palette
  (`palette`), on black or on a dimmed cell colour (`background`); `edges` draws `| / - \` along strong edges. `font` is `builtin:pixel`, the built-in
  font or a project font, `cellWidth` and `cellHeight` default to the font's cell. The glyph atlas and the cells image exist only while the mode is
  on. `render.supports` has the row `screen.text`. Also: if the screen's images cannot be made the picture is still drawn with the accessibility colour
  filter, and a failed image for the persistence of a CRT or LCD only drops the persistence. See docs/rendering/RENDERING_SCREENS.md.
- **Low-resolution rendering (M80.1).** `render.lowRes` in `factoria.json` and `window.lowRes` draw the game at a fixed console-like size
  (320x240, 256x224, 160x144...) and scale it to the window by whole pixels (`integer`), by aspect (`fit`) or to fill (`stretch`), with a
  `nearest`, `sharpBilinear` (hard pixels, smooth one-pixel edges at any scale) or `linear` filter, an optional `pixelAspect` (8/7 for a 256x224
  console) and the HUD drawn into the low picture or over it at the design size (`hud`). It wins over `window.renderScale`, the dynamic
  resolution and the upscalers while it is on, changes no design coordinate or pointer position, and off draws what earlier versions draw.
  With `hud` `native` and a letterboxed picture, the world's pointer queries (`camera.at`, `screenToWorld`, `screenRay`, `render.pick`, world-space
  Interactables) follow the picture inside the bars; over a bar they hit nothing, and a press already in progress keeps its drag.
  `render.supports` has a `lowRes` row. See docs/UPSCALING.md, "Low-resolution rendering".

- **More dither methods, palette files and indexed PNGs in the image tools.** Every place that takes a dither accepts
  `bayer16`, `clusteredDot`, `blueNoise`, `sierra`, `sierraLite`, `burkes`, `jarvis` and `stucki` next to the old ones (an
  unknown name suggests the closest). A palette can be a built-in name (`pc16`, `handheld4`, `grey4`, ...), and
  `image.palette.list` / `image.palette.import` read `.pal` (JASC and RIFF), `.gpl`, `.hex` and pictures.
  `image.export {indexed: true}` writes an indexed PNG (the document's palette order, or `palette`, or the picture's own
  colours; `tRNS` for transparency). The style rule `maxColorsPerSprite` reports pictures over a colour limit, and the
  `quantize` adjustment's `maxColors` reduces them.
- **Retro 3D look (M80.4, runtime).** Per `MeshRenderer` (`vertexSnap`, `affine`, `filter`, `colorDepth`, `colorDither`; inherit by default) and for the
  whole game in `SceneSettings` (`retro3dVertexSnap`, `retro3dAffine`, `retro3dFilter`, `retro3dColorDepth`, `retro3dColorDither`): vertex snapping to a
  grid of screen pixels, affine texture mapping, nearest texture filtering, a low colour depth with an optional 4x4 ordered dither. `SceneSettings.fogMode`
  `linear` with `fogStart` and `fogEnd` is the draw-distance fog of early 3D consoles. All off by default and free when off: a scene that sets none
  is drawn as before. `renderer.supports` row `retro3d`; docs/rendering/RENDERING_RETRO3D.md. The mesh template changed, so the twins of the
  renderer's fixture materials were regenerated.
