Part of [RENDERING.md](../RENDERING.md): the display screens (M80.3), the last pass of a frame. The low-resolution picture they are often used with is in [UPSCALING.md](../UPSCALING.md), "Low-resolution rendering".

# Rendering: display screens (M80.3)

A display screen shows the finished picture the way an old display would: a CRT with scanlines and a phosphor mask, an LCD with a pixel grid, a
composite video signal with colour bleed, a VHS tape with tracking bands and noise. It is one pass at the very end of the frame, a setting of the
project (`render.screen` in `factoria.json`) that a script can change (`window.screen`). It changes only how the picture looks: no entity, no
simulation, no pointer position and no design coordinate changes.

```json
"render": { "screen": { "mode": "crt", "crt": { "scanlines": 0.6, "mask": "aperture", "maskStrength": 0.3,
                                                "curvature": 0.12, "bloom": 0.15, "persistence": 0, "vignette": 0.2 } } }
```

`mode` is `none` (the default), `crt`, `lcd`, `composite` or `vhs`. Only the object of the chosen mode is read; the other three keep their values, so a
script can switch the mode and come back. In a script, `window.screen` reads the whole object (every key always present) and writes a partial one
(`window.screen = { mode: "vhs", vhs: { noise: 0.6 } }`): the keys left out keep their value. A wrong mode, key or number throws (and a wrong
`factoria.json` fails to load) with the JSON pointer, the valid values or range and a "did you mean", and changes nothing.

## The four screens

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
| `composite` | 1 | the output size | seven for the colour, a few for the luma |
| `vhs` | 1 | the output size | the composite's, and more inside a tracking band |

The history images exist only while a mode that uses them is on and its persistence is above 0; set `mode` to `none` (or the value to 0) and they are
freed. The output-size image is made for a frame that has a screen and freed when the mode is `none`.

A screen is **off** while the game is drawn at a scale held as a size (`--render-scale`, a video at a scale, a `game.screenshot` with `scale`): that
picture is a number of pixels of the design, and the screen comes back after it.

## Support

`render.supports` has four rows: `screen.crt`, `screen.lcd`, `screen.composite` and `screen.vhs`. All four are drawn with arithmetic on a texture
(no float render target, no compute), so they are `supported` on every GPU backend. A driver that refuses the screen's shader, or a window too
big for the pass's image, gets one error in the log that says what failed and how to turn the screen off (`render.screen.mode` `none`); the
picture is shown without the screen until the next `window.screen` change.

## Notes for other features

- Frame generation (M78) is given the picture before the screen. This page makes no promise about what a generated frame looks like with a
  screen on.
- The `retro` look of the post-processing presets ([RENDERING_POSTPROCESS.md](RENDERING_POSTPROCESS.md)) does not turn a screen on: a display screen is
  a project setting, not an effect of a camera. A game that wants the CRT sets both.
