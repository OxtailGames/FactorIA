# Assets: a 3D model as a sprite sheet

[Assets](../ASSETS.md) > Assets: a 3D model as a sprite sheet

### 3D to 2D: assets.bake_directions

A 2D, top-down or isometric game can use a 3D model as its art: `assets.bake_directions` draws the model with the engine's own
renderer (its real materials, one directional light) from 1, 2, 4, 8 or 16 compass directions and writes a sprite sheet, with its
`sheet` entry, provenance and recipe in `assets.json`. A `.model.json` bakes one still frame per direction; a `.glb` or `.gltf`
bakes every animation clip (or the ones `clips` names) from every direction.

```
assets.bake_directions {"model":"assets/models/knight.glb","out":"assets/sprites/knight.png","directions":8,"angle":30,"size":64}
assets.bake_directions {"model":"assets/models/crate.model.json","out":"assets/sprites/crate.png","directions":4,"size":32,"pixelSize":4,"palette":"pc16",
  "variants":[{"name":"small","knobs":{"width":0.6}},{"name":"big","knobs":{"width":1.4}}]}
```

| Field | Meaning |
|---|---|
| `model` | The model, project-relative: `.model.json`, `.glb` or `.gltf`. Required. |
| `out` | The PNG sheet, under `assets/`. With `variants` each sheet is `<out without .png>_<variant name>.png`. Required. |
| `size` | Pixels on a side of one cell (a square), 4 to 1024. Required. |
| `directions` | 1, 2, 4, 8 (default) or 16. 1 = `s`; 2 = `e`, `w`; 4 = `s`, `e`, `n`, `w`; 8 = `s`, `se`, `e`, `ne`, `n`, `nw`, `w`, `sw`; 16 = `s`, `sse`, `se`, `ese`, `e`, `ene`, `ne`, `nne`, `n`, `nnw`, `nw`, `wnw`, `w`, `wsw`, `sw`, `ssw`. |
| `angle` | The camera's elevation in degrees: 0 = side view, 30 (default) = a typical 2D RPG, 45 = isometric-like, 90 = straight down. |
| `projection` | `orthographic` (default: parallel lines stay parallel, as isometric art does) or `perspective`. |
| `clips`, `fps` | The clips of a glTF to bake (default: all of them; `[]` = one still frame) and the frames per second (default 12, at most the project's `physics.fixedHz`). A clip takes its duration x `fps` frames. A model with no clips bakes one still frame named `idle`. |
| `pixelSize` | Pixel-art mode: the model is drawn at `size` x `pixelSize`, reduced to the cell by area and given hard edges (alpha 0 or 255), so one texel is one pixel of the sprite. `size` x `pixelSize` is at most 2048. |
| `palette` | Limits the colours: a built-in name (`pc16`, `grey8`...), a project palette file or `"style"` (the palette of the `style` in `assets.json`). |
| `knobs`, `variants` | For a model document: the knob values, and a kit of up to 24 `{name, knobs}` variants, one sheet each (the variant's knobs go over `knobs`). A glTF has neither. |

How the picture is made:

- **The model turns, the camera stays.** The directional light comes from the style guide's `lightDirection` (default: upper left)
  and stays on that side of the picture in every direction, as in a real 2D game. Direction `s` shows the side of the model that
  faces +Z to the camera, `e` turns that side to the right of the picture, `n` away from the camera and `w` to the left.
- **One zoom for the whole sheet.** A first pass measures everything the variant draws (every clip, direction and frame), the
  camera zoom and look-at point are fitted to it, and a second pass draws the pixels that are kept: the sprite keeps its size while it
  turns, and the ground point of the model is the same pixel in every cell. A swinging limb makes the model smaller in the cell:
  bake a clip at a larger `size` or leave it out when that is not wanted.
- **Names.** Every (clip, direction) is a clip of the sheet entry named `<clip>_<direction>` (`walk_ne`, `idle_s`), and the entry gains
  `directions` (the compass names, in order) and `baked` (`{from, angle, projection, knobs}`: what the sheet was made from; `knobs` holds
  every knob of the document as it was drawn). Play one with `SpriteAnimator.clip` or `entity.spriteAnimator.play`.
- **Pivot.** The sheet's `pivot` is the ground point of the model, counted from the top-left corner of the cell; `Sprite.pivot` counts
  from the bottom-left, so set it to `[x, 1 - y]` to put the entity's position at the model's feet.

The result lists `sheets` (`{path, clips, directions, cell: {w, h}, pivot, frames}` and the `variant` name) and `warnings`: a direction
that draws nothing, a model that touches the edge of the cell, a clip whose loop shows a seam. It has a `$image` of the first sheet
and `nextSteps` to play it. The recipe is recorded, so `assets.regenerate` makes the same bytes again after the model changes.

Like `assets.bake_sheet`, it needs a GPU (a headless Linux needs Mesa's llvmpipe; without one the error code is `no_gpu`) and runs in a
child `factoria call` process when the process already holds the graphics device (the editor, an MCP session with graphics).
