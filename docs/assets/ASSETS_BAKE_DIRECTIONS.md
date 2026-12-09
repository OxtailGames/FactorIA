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
| `prefab` | `true` or `{kind?, collider?, out?}`: also write a prefab per sheet (see "Prefabs for top-down and isometric games"). |
| `knobs`, `variants` | For a model document: the knob values, and a kit of up to 24 `{name, knobs}` variants, one sheet each (the variant's knobs go over `knobs`). A glTF has neither: `knobs` or `variants` with a `.glb` / `.gltf` is an error (`/knobs`, `/variants`), and so is `clips` with a `.model.json` (`/clips`: a model document has no animation clips). |

**Limits.** All of them are counts of work, checked before the GPU is asked, and each error names the field to change:

| Limit | Value | Error pointer |
|---|---|---|
| Cells (frames x directions) of one sheet | 1024 | `/clips`, `/directions` (or lower `fps`) |
| Cells of one call (all variants) | 4096 | `/variants` |
| A side of a sheet | 16384 pixels (and 64 million pixels in all) | `/size` |
| `size` x `pixelSize` (the picture drawn per cell) | 2048 | `/pixelSize` |
| Pictures one variant keeps while it draws | 512 MB (cells x drawn pixels x 4) | `/size` |
| Pixels drawn by a call: cells of every variant x drawn width x drawn height | 512 million (2^29) | `/size` |

The camera is fitted in up to six measuring passes and one drawing pass, each of which draws every cell, so the last limit bounds the
time of a call (a 2048 x 2048 drawing takes at most 128 cells). A bake that holds the graphics device runs in a child process that is
stopped after 900 seconds; the limits keep a call far from it.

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
that draws nothing, a model that touches the edge of the cell, a clip whose loop shows a seam. The clips of a glTF are drawn as the file animates them and the sheet marks every clip `loop: true`: a clip that is not a cycle (an attack, a death) gets the seam warning, and the fix is in the model (make its last pose lead into its first) or to play it once (`SpriteAnimator.mode` `"once"`). It has a `$image` of the first sheet
and `nextSteps` to play it. The recipe is recorded, so `assets.regenerate` makes the same bytes again after the model changes.

Like `assets.bake_sheet`, it needs a GPU (a headless Linux needs Mesa's llvmpipe; without one the error code is `no_gpu`) and runs in a
child `factoria call` process when the process already holds the graphics device (the editor, an MCP session with graphics).

### Prefabs for top-down and isometric games

`prefab: true` (or `{kind, collider, out}`) writes, next to every sheet, `<sheet without .png>.prefab.json` (`factoria.prefab/1`): one
entity ready to place with `scene.spawn {"prefab": "assets/sprites/tower.prefab.json"}` or a scene entry `{"prefab": ...}`. With
`variants` each sheet has its own prefab. `out` names the prefab (ending in `.prefab.json`; with `variants` it becomes
`<out without .prefab.json>_<variant name>.prefab.json`). The prefab is part of the sheet's recipe, so `assets.regenerate` of the
sheet writes it again; `overwrite: true` (which regenerate passes) replaces the prefab too, and with it any change made to it by hand.

| What the entity has | How it is made |
|---|---|
| `Sprite` | The sheet, `size` = one cell, `pivot` = the model's ground point (the sheet's `pivot` flipped to count from the bottom-left), `layer` 0, `pixelArt` as baked. Sprites of one layer sort by `position.y` (lower on top): the entity stands on the middle of its footprint, so a character in front of a building (lower `y`) is drawn over it and one behind it is drawn under. |
| `SpriteAnimator` | `clip` = the first clip of the sheet (`idle_s` for a still model). |
| `Collider2D` | The model's footprint (below). It is a static collider: add a `RigidBody2D` for a body that moves. |
| `ShadowCaster2D` | A `polygon` of up to 20 points traced from the baked silhouette (the first clip's first frame, from every direction together), in local units from the pivot, so a `Light2D` with `castShadows` throws the shadow of the building. |

**Kind.** `kind` says how the camera sees the ground and defaults from `angle`: 60 degrees or more is `topdown`, 20 to 60 `isometric`,
less `side`.

- `topdown`: the collider is the ground rectangle of the model's box as it is drawn (x extent by z extent).
- `isometric`: the same rectangle with its depth foreshortened by `sin(angle)`, as the camera sees the ground (a 2 x 1 slab at 30 degrees is 4 : 1). A camera so low that the foreshortened depth is under 0.2% of the model's largest side (an `angle` near 0 with `kind: "isometric"`) has no footprint and is an error before anything is drawn; raise `angle` or pick another `kind`.
- `side`: the body of the model, width by height, standing on the pivot (`offset.y` = half the height). For a platformer.

**Collider.** `collider` is `auto` (default), `box`, `circle`, `capsule` or `none` (no collider; `polygon` does not exist: `Collider2D`
has no polygon shape). `auto` picks a `circle` for a round, near-square footprint (the model's vertices lie on the ellipse of its box,
as a cylinder's do, and its sides differ by less than a quarter), a `capsule` for a long round one that is deeper than wide (a
`Collider2D` capsule stands upright), and a `box` otherwise (always in `side`). A circle takes the shorter side of the footprint as its
diameter; in an `isometric` picture the ground is an ellipse on screen, so `auto` never picks a circle there (a `box`, or a `capsule` for a long deep model), and an explicit `circle` gets a warning (it is narrower than the model). The collider is measured with the model facing `s`: it does not turn with the directions. Sizes are in world units: texture
pixels, or pixels divided by the style's `texelsPerUnit` when the project's `style` sets one. A model with no width or no depth fails
before anything is drawn (`/prefab`, "footprint"); `collider: "none"` skips the check.

**Facing.** The prefab starts on one clip. A game picks the clip of the way a character faces by name, `<clip>_<direction>`: with 8
directions a character walking to the north-east plays `walk_ne` (`entity.spriteAnimator.play("walk_ne")`, or set `SpriteAnimator.clip`).
The directions go clockwise from the camera-facing one, `360 / directions` degrees apart: for 8, `s` 0, `se` 45, `e` 90... as listed under
`directions` above (`s` faces the camera, `e` the right of the picture, `n` away from it, `w` the left). A script rounds the heading of
the character to the nearest of them.

```
assets.bake_directions {"model":"assets/models/tower.model.json","out":"assets/sprites/tower.png","directions":1,"angle":30,"size":96,"prefab":true}
assets.bake_directions {"model":"assets/models/knight.glb","out":"assets/sprites/knight.png","directions":8,"angle":60,"size":48,"prefab":{"collider":"circle"}}
```

The result lists the prefab as `prefab` in the sheet's entry. A perspective picture is measured at the ground point, which a warning says.
