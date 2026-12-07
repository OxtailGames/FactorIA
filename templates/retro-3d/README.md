# {{PROJECT_NAME}}

A FactorIA 3D project with the look of an early 3D console: a 320x240 picture drawn in whole pixels, vertices that snap
to the pixel grid, textures that swim, hard texture pixels, 15-bit colour with a dither and linear draw-distance fog.
Build the game with an AI agent (read `AGENTS.md`) or yourself:

```bash
factoria validate
factoria run
factoria run --headless --frames 120 --screenshot-at 119
factoria test
```

- `scenes/main.scene.json` the scene: a camera, a sun and a few shapes (a crate, a pillar, a ball and a tower in the fog)
- `scripts/` behaviours, `tests/` headless tests (`*.test.js`), `tools/` project tools: empty for now
- `factoria.json` input actions `move_forward/back/left/right` (WASD, arrows), `move_up` (E, Space), `move_down` (Q, LeftShift)

Units are meters, +Y up, the camera looks toward -Z.

## What each setting does

The look is made of settings you can change one at a time (full explanation: `factoria docs read rendering-retro3d` and
`factoria docs read upscaling`, "Low-resolution rendering"; the recipe is in the AI guide, section 9.20.4).

| Setting | Where | In this project | What it does |
|---|---|---|---|
| `render.lowRes` | `factoria.json` | 320x240, `integer`, `nearest` | The game is drawn at 320x240 and scaled to the window by whole multiples (a black border when the window is not a multiple), with hard pixels. The UI is drawn into the same small picture. `filter: "sharpBilinear"` keeps hard pixels with a smooth edge; `scaling: "fit"` allows any ratio. |
| `retro3dVertexSnap` | scene `settings` | 240 | Vertices snap to a grid of 240 lines of the picture, so a slowly moving model wobbles. 0 is off. Set it to the height of `render.lowRes`. |
| `retro3dAffine` | scene `settings` | true | Textures are interpolated across the screen, not across the surface: they bend on a large polygon seen at an angle. More triangles hide it. |
| `retro3dFilter` | scene `settings` | `nearest` | Hard texture pixels. `linear` is smooth. |
| `retro3dColorDepth`, `retro3dColorDither` | scene `settings` | 5 bits, dither on | Each colour channel has 32 levels (15-bit colour); the dither breaks the bands of a gradient into a pattern. 0 is off. |
| `fogMode`, `fogStart`, `fogEnd`, `fogColor` | scene `settings` | linear, 8 to 40 m | Nothing is fogged before 8 m and everything is `fogColor` from 40 m. The sky is not fogged: keep `skyColor` and `horizonColor` close to `fogColor`. |

A `MeshRenderer` can override the first five for one mesh (`vertexSnap`, `affine`, `filter`, `colorDepth`, `colorDither`).

Costs: the five effects are plain arithmetic in the mesh shaders and are free when off. Low resolution makes the frame
cheaper, not dearer. Two meshes with different overrides are two draws.

## A screen over it

For a television look add a display screen (docs: `factoria docs read rendering-screens`), one line in `factoria.json`
inside `render`:

```json
"screen": { "mode": "crt" }
```

`lcd`, `composite` and `vhs` are the other screens. Each is a single pass at the end of the frame.

## Palette and art

A fixed palette is the `palette` effect of a `PostProcess` component on the camera (`"paletteEnabled": true,
"palette": "pc16"`, see the `retro-2d` template). The image tools (`image.palette.import`, the dither methods of
`image.to_pixel_art`, indexed PNG export, `style.maxColorsPerSprite`) make textures for the look: AI guide, section 9.20.4.
