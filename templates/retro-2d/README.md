# {{PROJECT_NAME}}

A FactorIA 2D project with a console-like look: the game is drawn at 320x240 and scaled to the window by whole pixels
(hard pixel edges), every colour of the picture is snapped to the 16 colours of a PC palette, and the sprites are pixel
art. A CRT screen is one line away. Build the game with an AI agent (read `AGENTS.md`) or yourself:

```bash
factoria validate
factoria run                                   # window
factoria run --headless --frames 120 --screenshot-at 119
factoria test
```

- `scenes/main.scene.json` the scene: a camera with the palette, hills, a ground and a 16x16 hero placeholder
- `scripts/` behaviours, `tests/` headless tests (`*.test.js`), `tools/` project tools: empty for now
- `factoria.json` input actions `move_left/right/up/down` (WASD, arrows) and `action` (Space, mouse, touch)

World units are low-resolution pixels: the camera has `orthoSize` 120 (the visible height is 240 units), so a 16x16
sprite is 16 pixels of the 320x240 picture. The window is 960x720 (3 times that); `display.width` and `display.height`
are the design size (the window and the UI), the picture is always 320x240.

## What each setting does

The recipe is in the AI guide, section 9.20.4; the full explanation in `factoria docs read upscaling` ("Low-resolution
rendering") and `factoria docs read rendering-postprocess` ("The palette").

| Setting | Where | In this project | What it does |
|---|---|---|---|
| `render.lowRes` | `factoria.json` | 320x240, `integer`, `nearest` | The game is drawn at 320x240 and scaled by whole multiples (a black border when the window is not a multiple of 320x240), with hard pixels. The UI is drawn into the same small picture. `filter: "sharpBilinear"` keeps hard pixels with a smooth edge; `scaling: "fit"` allows any ratio; `pixelAspect` 1.1428 is the pixel of a 256x224 console. |
| `display.pixelArt` and `Sprite.pixelArt` | `factoria.json`, sprites | true | Nearest-neighbour filtering of the textures, so a pixel-art sprite stays crisp. |
| `paletteEnabled`, `palette` | `PostProcess` on the camera | `pc16` | Every colour of the finished picture becomes the nearest colour of the palette. Built-in names: `1bit`, `handheld4`, `grey4`, `grey8`, `pc16`, `rgb332`, `websafe216`, or a project file (`.pal`, `.gpl`, `.hex`, `.png`). Set `paletteEnabled` to false to see the picture without it. |
| `paletteDither`, `paletteDitherStrength`, `paletteDitherScale` | `PostProcess` | `bayer4`, 0.5, 1 | A fixed pattern that makes a gradient out of palette colours (`none` for flat bands, `bayer2` to `bayer16`, `clusteredDot`, `blueNoise`). A scale of 1 is one pattern cell per pixel of the low-resolution picture. |
| `render.screen` | `factoria.json` | `none` | The display screen drawn over the picture, see below. |

Costs: the low resolution makes the frame cheaper (one small picture and one pass to scale it); the palette is one lookup
in the final pass; a screen is one more pass at the window's size.

## A CRT over it

Change one line in `factoria.json`, `render.screen`:

```json
"screen": { "mode": "crt" }
```

`"screen": { "mode": "none" }` is the line this project starts with. The editor's Graphics window (Panels > Graphics) and
`project.graphics` write only the keys that differ from the default, so after a Save with the screen on `none` that line is
gone: add it back by choosing the mode in the Graphics window's Display screen group (`render.screen`), or with
`factoria call project.graphics '{"screen":{"mode":"crt"}}'`, or by typing the line again.

The other screens are `lcd`, `composite` and `vhs`; `crt` also takes `scanlines`, `curvature` and more (`factoria docs read
rendering-screens`). Its scanlines and pixel grid follow the pixels of the 320x240 picture. A game can offer the player the
choice: the menu kit (`project.add_menu_kit`) has a retro page in its graphics options.

## Pixel-art sprites

The hero is a solid-colour placeholder. Draw or generate a 16x16 PNG into `assets/`, set `Sprite.texture` to it and remove
the `color` (or keep it as a tint), keeping `size` at the picture's size in pixels. Make art for the palette: the image tools
(`image.palette.list`, `image.palette.import`, the dither methods of `image.to_pixel_art`, indexed PNG export and
`style.maxColorsPerSprite` in `assets.json`) are described in the AI guide, section 9.20.4.

A picture that did not come out clean (a generated or scaled-up image, a rough sheet) has tools for that: `assets.check_art` lists what is
wrong and offers a fix for the edge halo (`image.clean_edges`); `image.to_pixel_art` (into a layer of an image document) with `pixelSize: "auto"` finds the pixel grid of a scaled
picture; `image.sheet_fix` lines up the frames of a sheet; `assets.directions_from_image` makes 4 or 8 directions from one illustration.
