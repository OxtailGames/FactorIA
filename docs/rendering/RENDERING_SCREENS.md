Part of [RENDERING.md](../RENDERING.md): the display screens (M80.3), the last pass of a frame. The low-resolution picture they are often used with is in [UPSCALING.md](../UPSCALING.md), "Low-resolution rendering".

# Rendering: display screens (M80.3)

A display screen shows the finished picture the way an old display would: a CRT with scanlines and a phosphor mask, an LCD with a pixel grid, a
composite video signal with colour bleed, a VHS tape with tracking bands and noise, or a text terminal that draws the picture as a grid of
characters. It is one pass at the very end of the frame, a setting of the
project (`render.screen` in `factoria.json`) that a script can change (`window.screen`). It changes only how the picture looks: no entity, no
simulation, no pointer position and no design coordinate changes.

```json
"render": { "screen": { "mode": "crt", "crt": { "scanlines": 0.6, "mask": "aperture", "maskStrength": 0.3,
                                                "curvature": 0.12, "bloom": 0.15, "persistence": 0, "vignette": 0.2 } } }
```

`mode` is `none` (the default), `crt`, `lcd`, `composite`, `vhs` or `text`. Only the object of the chosen mode is read; the others keep their values, so a
script can switch the mode and come back. In a script, `window.screen` reads the whole object (every key always present) and writes a partial one
(`window.screen = { mode: "vhs", vhs: { noise: 0.6 } }`): the keys left out keep their value. A wrong mode, key or number throws (and a wrong
`factoria.json` fails to load) with the JSON pointer, the valid values or range and a "did you mean", and changes nothing.

## The four display screens

Every number is 0 to 1.

| Mode | Key | Default | What it does |
|---|---|---|---|
| `crt` | `scanlines` | 0.5 | How dark the gap between two scanlines is. A bright pixel has a fatter beam, so the gap closes where the picture is bright. |
| | `mask` | `aperture` | The phosphor mask: `aperture` (vertical RGB stripes), `slot` (stripes broken into slots, offset row by row), `shadow` (RGB dots in a staggered triad) or `none`. |
| | `maskStrength` | 0.3 | How much the mask tints the pixels. |
| | `curvature` | 0.1 | How much the tube bulges. The picture is bent and the corners go black outside the tube. |
| | `bloom` | 0.15 | The glow of bright pixels. |
| | `persistence` | 0 | How much of the last frame's light is still there (phosphor afterglow: the brighter of the new picture and the faded old one). Capped at 0.95. |
| | `vignette` | 0.2 | Darkening of the corners. |
| `lcd` | `gridStrength` | 0.35 | How dark the gaps between the pixels are. |
| | `ghosting` | 0 | How much of the last frame's picture is still there (slow pixel response: the new picture mixed with the old). Capped at 0.95. |
| | `tint` | `[1, 1, 1]` | The colour of the backlight, `[r, g, b]` each 0 to 1 (a green-grey such as `[0.62, 0.75, 0.5]` for a handheld). |
| `composite` | `standard` | `ntsc` | `ntsc`: the phase of the colour carrier moves every frame (dot crawl). `pal`: it flips on every line, which cancels most of the crawl, and the colour of two lines is averaged. |
| | `artefacts` | 0.5 | Chroma bleed, dot crawl and colour fringing. |
| `vhs` | `tracking` | 0.3 | The tracking bands that roll up the picture, and the torn lines at the bottom. |
| | `noise` | 0.3 | Tape noise and dropouts. |
| | `chromaShift` | 0.4 | How far the colour is shifted off the picture. |
| | `wobble` | 0.3 | The horizontal jitter of the lines. |

The noise of the VHS (and the jitter of the lines) is deterministic: it is a hash of the pixel and of the frame number, with no clock and no random
number, so the same frame of the same game draws the same picture on every machine and in every capture.

## The text screen

`mode: "text"` draws the picture as a grid of glyphs: each cell of the grid shows one glyph of a font, picked by the brightness of the picture under
the cell (a charset from dark to light), in the colour of the cell, in one colour or in the nearest colour of a palette. Picture it as an ASCII-art
terminal: a lit 3D scene becomes light characters (`@#%`) where the sun hits and dots (`. :`) in the shade, on a black background, with the glyphs
of the font's own cell size across the whole picture.

```json
"render": { "screen": { "mode": "text", "text": { "font": "builtin:pixel", "charset": " .:-=+*#%@", "edges": true,
                                                  "colors": "cell", "background": "black" } } }
```

| Key | Default | What it does |
|---|---|---|
| `font` | `builtin:pixel` | `builtin:pixel` (the 8x8 pixel font), `""` (the built-in DejaVu Sans) or a font asset of the project (`.ttf` / `.otf`). The atlas is rasterised from it (the font is read once for all the glyphs) while the mode is on. A font that cannot be read fails with the font named and its hint: the log says so once and the picture is shown without the screen until the next `set_screen`. |
| `cellWidth`, `cellHeight` | 0 | The size of a cell in output pixels, 4 to 64. 0 takes the font's own cell (8x8 for the pixel font, 8x16 for the others). The glyphs are rasterised at the height of the cell (shrunk if the font's ascent and descent do not fit) and centred in it. |
| `charset` | `" .:-=+*#%@"` | The glyphs from dark to light, UTF-8, 1 to 128 of them. The brightness (Rec. 709 luma of the cell's mean colour) picks the glyph by whole steps: the first glyph is the darkest cell. More than 128 glyphs or none fails with the count. |
| `edges` | false | Where the picture has a strong edge (the Sobel gradient of the cell's brightness above 0.25) the cell draws `\|`, `/`, `-` or `\` along the edge instead of the brightness glyph. The four glyphs are added to the atlas. |
| `colors` | `cell` | `cell`: the mean colour of the picture under the cell. `mono`: `foreground` for every glyph. `palette`: the nearest colour of the palette `palette` names (a built-in palette such as `pc16` or `handheld4`, or a `.pal`/`.gpl`/`.hex`/`.png` file of the project). |
| `foreground` | `[1, 1, 1]` | `colors: "mono"`: the colour of every glyph, each 0 to 1. |
| `palette` | `""` | `colors: "palette"`: the palette (see the palette effect, RENDERING_POSTPROCESS.md, "The palette"; `""` takes its default). A name that is no palette is one message in the log, naming `render.screen.text.palette`, and the glyphs take the cell colour. |
| `background` | `black` | `black`, or `cell`: the cell's own mean colour at 30 % behind the glyph. |

The grid is laid on the whole design-size picture, one cell after the other from the top-left; the last column and row are cut by the edge, and a
picture smaller than one cell shows a single cell. With `render.lowRes` on, the grid still covers the whole design-size
image (the cells are the size you give, not scaled with the low-resolution picture, and the bars around the picture are cells of the background). The mean of a cell is
computed on the GPU in floating point, so a cell whose brightness sits within rounding of the border between two glyphs can show the next glyph on another GPU or
driver; the picture is otherwise the same everywhere.

The accessibility colour filter works on the characters' colours, once, like every screen. One mode is on at a time: the text screen has no scanlines,
curvature or colour bleed of its own.

## Where the pattern lines up

- Without `render.lowRes`, the pattern follows the **output pixels**: a CRT scanline is two rows, an LCD pixel three.
- With `render.lowRes` on, the pattern follows the **pixels of the low-resolution picture**: one scanline per row of the 320x240 (or 160x144...)
  picture, one LCD cell per pixel, however the picture is scaled to the window. The picture is placed as `render.lowRes.scaling` says, and the
  bars around it stay black. The screen is the last thing drawn, so it covers the HUD too, whichever `lowRes.hud` is.
- A low-resolution picture that covers fewer than four output rows per source row would leave a scanline no room for its shape. The pass then
  draws into an image that is a whole number (2 to 8, at most 4096 pixels a side) times the design size, and the window shows it scaled down. A
  capture (`game.screenshot`, a video) is that bigger image: its size is the design size times that number, not the design
  size, while a screen is on with a small low-resolution picture. Everything else about a capture is as before.

## Where it runs in the frame

The screen is the last picture-making pass: after the scene, the post-processing stack and the screen-space items (HUD and UI), and **before the
accessibility colour filter**, which is moved into the same pass (a colour-blind player still gets the filter on top of the CRT, and no pass
runs twice). The history of a persistence or ghosting screen is a separate pass before it, at the size of the picture. The order of the passes is in ARCHITECTURE_POSTPROCESS.md (repository only, not in the binary).

The picture the screen draws is within white: a scene above white (HDR) has already been tone mapped by the stack, and whatever the scene was, the
window and the captures get display values.

The curvature bends only what is **drawn**. The input mapping is not bent: a pointer position still maps to the design coordinate it would
without the screen, so a click on the visible edge of a bulging tube lands where it would on a flat picture. Keep clickable things away from the
corners when you use a strong `curvature`.

## What it costs

| Mode | Passes | Images | Reads of the picture a pixel |
|---|---|---|---|
| `none` | 0 | none | none. No pass is declared and nothing is allocated. |
| `crt` | 1 | the output size | a few (the bloom and the beam read the neighbours) |
| `crt` with `persistence` above 0 | 2 | the output size, and two of the size of the picture | the above, and the history pass reads two |
| `lcd` | 1 | the output size | one |
| `lcd` with `ghosting` above 0 | 2 | the output size, and two of the size of the picture | one, and the history pass reads two |
| `composite` | 1 | the output size | about 10 (7 for the colour, 3 for the luma and the dot crawl); about 17 in PAL, which averages two lines of colour |
| `vhs` | 1 | the output size | about 17 (the colour twice for the shift, the luma and its neighbours); a few more are not read inside a tracking band, it only blends them |
| `text` | 2 (`screen-cells`, then `screen`) | the output size, one texel per cell (RGBA8) and the glyph atlas (at most 2048 texels a side, RGBA8) | the cell pass reads the cell's pixels (64 reads a cell at most, about one a pixel for 8x8 cells); the glyph pass fetches 2 texels a pixel (10 with `edges`) |

The atlas and the cells image of the text screen are made when `text` is the mode and freed when it changes. The atlas does not depend on the size of the picture: a window resize, a `render.lowRes` change or a dynamic-resolution step keeps it (only the
cells image, which follows the size, is made again after a resize or a `render.lowRes` change; a dynamic-resolution step keeps the cells image and the screen's image too, since both
follow the design size, and frees only the history images, which hold the picture at the render size), and it is made again only when the font, the cell size, the charset or `edges` change; a 1920x1080 picture of 8x8 cells is 240x135 texels, 130 KB, and a 2048x2048 atlas is 16 MB at most.
The history images exist only while a mode that uses them is on and its persistence is above 0; set `mode` to `none` (or the value to 0) and they are
freed. The output-size image is made for a frame that has a screen and freed when the mode is `none`.

A screen is **off** only while the game is drawn at a scale other than 1 that is held as a size (`--render-scale`, a video at a scale, a `game.screenshot` with `scale`): that
picture is a number of pixels of the design, and the screen comes back after it. The player's `window.renderScale`, the scale an upscaler's quality asks for and the steps of the dynamic
resolution do not turn it off: the screen is drawn over the picture at the design size (the image it draws into does not depend on the render scale, so a dynamic step keeps it).

When the screen's images cannot be made for a frame (a window resized to a size the GPU refuses, after the frame was planned), that frame is shown without the screen but still goes through the colour
filter, as a frame with the screen off does; the next frames are drawn without the screen until the next `window.screen` change.

## Support

`render.supports` has five rows: `screen.crt`, `screen.lcd`, `screen.composite`, `screen.vhs` and `screen.text`. All five are drawn with arithmetic on a texture
(no float render target, no compute), so they are `supported` on every GPU backend. A driver that refuses the screen's shader, a font that cannot be rasterised (the error names `render.screen.text.font` or
`render.screen.text.charset`), or a window too big for the pass's image, gets one error in the log that says what failed and how to turn the screen off (`render.screen.mode` `none`); the
picture is shown without the screen until the next `window.screen` change.

## Notes for other features

- Frame generation (M78) is given the picture before the screen. This page makes no promise about what a generated frame looks like with a
  screen on.
- The `retro` look of the post-processing presets ([RENDERING_POSTPROCESS.md](RENDERING_POSTPROCESS.md)) does not turn a screen on: a display screen is
  a project setting, not an effect of a camera. A game that wants the CRT sets both.
