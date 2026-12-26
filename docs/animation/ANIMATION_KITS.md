# Character kits

Part of [Animation](../ANIMATION.md): a character made of layers, in a `*.kit.json` file
(`schemas/kit.schema.json`, format `factoria.kit/1`).

A kit declares **slots** (body, hair, top, legs, hat, weapon...) and **items**, each one in a slot. Every item shares the
animation of the kit, so a hat, a shirt and a sword all follow the walk clip of the body. An item can offer named colour
**ramps** and can **hide** other slots (a helmet hides the hair). The same file is read by the game, by the `kit.*` commands
and by the editor, through `parse_kit` / `load_kit` in `fa/scene/character_kit.h`.

Status: the file format, its checks, the two rules below (`kit_resolve`, `kit_random`), the `CharacterAppearance` component
that dresses an entity from a `frames` or a `rig` kit at runtime (see "At runtime") and the commands `kit.random`, `kit.check`
and `kit.compose` (`frames` baked to a sheet; `frames` and `rig` baked to a prefab) exist; see "Commands" at the end. The
editor's dress-up window (Panels > Dress-up, [EDITOR_DRESSUP.md](../editor/EDITOR_DRESSUP.md)) exists too.

## The file

| Key | Meaning |
| --- | --- |
| `format` | Always `"factoria.kit/1"`. |
| `mode` | `"frames"` or `"rig"` (below). |
| `sheet` | Mode `frames` only, required: the base sprite sheet picture. Its `sheet` entry in `assets.json` has the grid and the clips. |
| `rig` | Mode `rig` only, required: the rig prefab written by `rig2d.create`. |
| `slots` | `[{id, order, required, default?, doc?}]`. `order`: lower is drawn first (behind), default the position in the list. `required`: a character always has an item there; `default` names it, else the first item of the slot. |
| `items` | `[{id, slot, hides?, ramps?, doc?, ...}]`. Ids are unique across the kit. `sheet` (frames) or `parts` (rig) are the item's art. |

Ids use letters, digits, `_`, `-` and `.`.

### Mode `frames`

The kit names a base sprite sheet; each item is a sprite sheet with the **same grid and the same clips**. At runtime one
sprite per slot is drawn, in slot order, all playing the same clip frame; `kit.compose` can also bake them into one sheet.

```json
{
  "format": "factoria.kit/1",
  "mode": "frames",
  "sheet": "assets/hero/body.png",
  "slots": [
    {"id": "body", "order": 0, "required": true},
    {"id": "top", "order": 2},
    {"id": "hair", "order": 3},
    {"id": "hat", "order": 4}
  ],
  "items": [
    {"id": "body_light", "slot": "body", "sheet": "assets/hero/body.png"},
    {"id": "shirt", "slot": "top", "sheet": "assets/hero/shirt.png",
     "ramps": {"red": ["#3b0d0d", "#8a1c1c", "#d44"], "blue": ["#0d1b3b", "#1c3f8a", "#4466dd"]}},
    {"id": "hair_short", "slot": "hair", "sheet": "assets/hero/hair_short.png",
     "ramps": {"brown": ["#2b1a10", "#6b4423", "#a8743a"], "black": ["#050505", "#1c1c1c", "#3a3a3a"]}},
    {"id": "helmet", "slot": "hat", "sheet": "assets/hero/helmet.png", "hides": ["hair"]}
  ]
}
```

### Mode `rig`

The kit names a rig2d prefab; each item gives a picture per bone (`<bone>` to picture), which replaces the art of that bone
(`<bone>_art`). The items share the bones, so every clip of `anim2d.generate` plays on any dressing. Layers stack: each visible
item that gives a picture to a bone adds a sprite `<bone>_art_<slotId>` as a sibling under that bone, ordered by the slot's
`order`; the prefab's own `<bone>_art` is hidden as soon as one visible layer gives a picture to that bone. `kit_resolve` lists
them in `bones` (bone to the pictures in drawing order), the one list the runtime and `kit.compose` read.

```json
{
  "format": "factoria.kit/1",
  "mode": "rig",
  "rig": "prefabs/hero.prefab.json",
  "slots": [
    {"id": "body", "order": 0, "required": true},
    {"id": "hair", "order": 3},
    {"id": "hat", "order": 4}
  ],
  "items": [
    {"id": "body_base", "slot": "body",
     "parts": {"torso": "assets/hero/torso.png", "head": "assets/hero/head.png", "arm_upper_l": "assets/hero/arm.png"}},
    {"id": "helmet", "slot": "hat", "parts": {"head": "assets/hero/helmet_head.png"},
     "ramps": {"steel": ["#222a33", "#667788", "#c8d4e0"]}, "hides": ["hair"]}
  ]
}
```

(A `hides` toward a slot the kit does not declare is an error, which is why this kit declares `hair`.)

## Colour ramps

`ramps` of an item: name to a list of `"#rrggbb"` colours from dark to light (1 to 64). A character picks one ramp per slot by
name. The recolour (`kit_ramp_color`, the same in the game and in `kit.compose`) works pixel by pixel: a pixel with alpha 0 is
left alone; for the others the OKLab lightness L (0 to 1) of the pixel's sRGB colour picks the ramp colour at index
`round(L * (n - 1))`, clamped to 0 to n-1, with no blending between colours; the alpha is kept. So black gives the first
colour, white the last, and a ramp of one colour paints the whole item with it. The art of a recolourable item is drawn in
greys, or in the tones of one ramp, so its shading survives the change.

## Rules

- **Hides.** An item is hidden when a visible item hides its slot; a hidden item hides nothing, in front or behind (a cloak
  behind a hat that hides the hat also frees the hair the hat would have hidden). When items hide each other in a cycle, the
  slot with the highest `order` among the cycle's slots stays visible and the rest follows from it (what it hides is hidden; a slot
  that only the cycle covers is never the winner, it follows its coverers); an equal `order` goes to the slot first in `slots`, so
  the answer never depends on slot names or on any hash or map order. The winner stays visible even when another item that
  ends up visible also covers it (an odd cycle, A hides B, B hides C, C hides A, has no consistent answer). Equal `order` are drawn
  in file order.
- **`kit_resolve(kit, appearance)`.** An appearance is `{items: slot -> item, ramps: slot -> ramp, seed}`. A required slot the
  appearance leaves empty takes its `default` (else its first item); the result lists the layers to draw, back to front, the
  hidden slots, the pictures per bone, and the entries of the appearance that the kit does not have (also a ramp of a slot that is empty or hidden) (they are ignored, each with a "did you mean").
- **`kit_random(kit, seed)`.** A valid appearance from the seed with the engine's deterministic generator: required slots
  get an item, optional slots about half of the time, the slots that a visible item hides are emptied (so a required slot can stay empty), and one of the item's
  ramps. The same kit and seed give the same character on every machine.

## Errors

Every problem is reported with the file, the JSON pointer and the fix: a duplicate slot or item id, an item in a slot that
does not exist (`/items/2/slot`, with a "did you mean"), a `hides` toward an unknown or its own slot, an unknown `mode`, a
required slot with no item, a bad colour. `parse_kit` lists them all.

## At runtime

The component `CharacterAppearance` dresses an entity from a kit of mode `frames` or `rig` (see the bullet "Mode `rig`"). Mode `frames`: put on ONE entity: a `Sprite` with the kit's
base sheet (the picture the kit's grid and clips are made for), a `SpriteAnimator` that plays the clips, and a
`CharacterAppearance {kit, items, ramps, seed, enabled}`. From then on the entity wears one child entity per visible slot, named
after the slot id (`body`, `hair`), each with a `Sprite` of the item's sheet, drawn from the slot with the lowest `order` to the
highest. The entity's own `Sprite` is only the driver of the animator: while it is dressed it is not drawn (the layers are).

- **Which items.** `items` is an object slot to item id, `ramps` an object slot to ramp name, as in `kit_resolve`: a required
  slot left out takes its default, an item that hides a slot hides its layer. When `items` is empty and `seed` is not 0 the
  appearance is `kit_random(kit, seed)` (the entries of `ramps` are put on top of it): the same seed gives the same character on
  every machine. `enabled: false` takes the layers away and the entity draws its own `Sprite` again.
- **Changing equipment from a script.** Assign the whole object: `entity.get("CharacterAppearance").items = {hair: "hair_long", hat: ""};`
  (an empty id or a missing slot leaves it empty; a helmet that hides the hair makes the hair layer go away, and taking the
  helmet off brings it back). Only the layers that change are rebuilt, in the next fixed step. `items` and `ramps` are
  reflected as objects: write a new object, do not edit a key in place.
- **Sync.** Every layer takes the clip, the time and the frame of the entity's `SpriteAnimator`, also a layer that appears in
  the middle of a clip (an item put on while walking shows the frame the others show). The system runs right after
  `update_sprite_animators`, so the layers never lag a step behind. The items' sheets must have the grid of the base sheet (`kit.check`, when it
  lands, verifies it).
- **Recolour.** A layer with a ramp is recoloured on the CPU, pixel by pixel, with the same `kit_ramp_color` that `kit.compose`
  uses. The result is a texture made once per (picture, ramp, file time) and shared by every entity that wears that item with
  that ramp. The engine keeps up to 64 such textures; past that, the ones no layer shows are freed, the least recently used first
  (a texture a layer shows is never freed). A picture wider or taller than 4096 pixels is not recoloured (it is drawn as it is, with a
  message). A recolour is made in the frame that needs it, on the main thread: a scene that dresses many characters with new
  ramps in one frame pays all of those decodes there, so dress the crowd while loading (or spread it over a few frames). With no renderer (headless runs, tests) the layers and their order
  exist, only the recoloured texture is missing: the layer shows the picture as drawn.
- **The layers are the engine's, not the project's.** They are children of the entity that scripts can see and move, but they are
  never saved, never in a scene diff or a prefab, and the editor does not show them in the hierarchy or let you pick them. Do not
  add components to them: they are rebuilt. Every layer sits at the owner's position (local 0); the renderer draws the layers
  of one character as a block, from the slot with the lowest `order` to the highest, at the place the owner has in the y sort
  (`Sprite.layer`, then `position.y`): two characters never interleave their layers, and rotating or mirroring the entity does
  not change the order. A layer carries a sort block (a number above 0): at the same `layer` and the same y, a sprite with a block
  is drawn AFTER every sprite without one (a shadow or a prop with no block and the same `layer` and y goes behind the layers, not
  between them); give such a sprite another `layer` or y to put it in front. A layer's entity id is `<owner id>_<slot>`; when a layer is made again (an item taken off and put on) the id
  may carry a suffix (`hero_hair_2`) because the earlier one is still being removed: find a layer by its name (the slot), not by its id.
  A `Tint` or `Flash` on the entity or an ancestor reaches every layer; `SpriteFx` on the entity's own `Sprite` does not (it is not
  drawn): put the effect on the layers or use `Tint`/`Flash`.
- **What the layers copy from the entity's `Sprite`.** The frame (region, pivot), `size`, `color`, `flipX`, `flipY`, `layer`, `space`,
  `pixelArt`, `blend`, `anchor`, `safeArea`, `lit`, `lightLayers`, and the look: `material`, `materialParams`, `emissive`,
  `emissiveIntensity`, `rimColor`, `rimIntensity`, `rimWidth`, `normalFrom` and `normalStrength`. Not copied: `normalMap`,
  `heightMap` and `emissiveMap`, pictures laid out like the BASE sheet that do not fit the sheet of an item (with `normalFrom:
  "sprite"` each layer's own picture makes its normals, except a layer that shows a RECOLOURED picture: it is a run-time texture with no
  file, so its normals stay flat; `normalFrom: "height"` makes none for any layer, because `heightMap` is not copied).
- **Mode `rig`.** Put `CharacterAppearance {kit, items, ramps, seed, enabled}` on the ROOT of an instance of the kit's rig prefab
  (the entity `rig2d.create` makes; it needs no `Sprite` and no `SpriteAnimator`). The system looks for the `Bone2D` entities under
  it by name and, for every bone of `KitResolved::bones` and every picture of that bone, makes a transient child `Sprite` named
  `<bone>_art_<slotId>` (id `<owner id>_<bone>_art_<slotId>`) under THAT bone, in the order of the slots. Each layer has the
  local transform, `size`, `pivot`, `layer`, `region`, `color`, flips, `blend`, `pixelArt`, `lit`, `lightLayers`, `slice`, `skew`
  and the look (`material`, `materialParams`, `emissive*`, `rim*`, `normalFrom`, `normalStrength`) of the prefab's own
  `<bone>_art`, copied again every step (`normalFrom: "sprite"` makes no normals for a layer that shows a recoloured picture, a run-time
  texture with no file: it stays flat; an un-recoloured layer shows the file and has them), plus the picture of the part (recoloured by the slot's ramp, with the same shared cache
  and limits as above). So **draw each part on the same canvas as the rig's own part**: the layer is drawn in that box, with that
  pivot. Because the layers are children of the bone, clips, `IK2D`, `SpringBones2D` and `Puppet2D` move them and a `Tint` or
  `Flash` above reaches them; nothing is copied through the owner. A `ShadowCaster2D` is not copied either: a `SpriteAlpha`
  caster on a `<bone>_art` that layers replace casts no 2D GI shadow (its art is not drawn), so put the caster on the layers'
  owner as a `Box` or `Polygon` shape if the dressed character must cast one.
  - **The prefab's art.** While at least one visible layer gives a picture to a bone, the prefab's `<bone>_art` of that bone is
    not drawn (a helmet that gives `head` a picture replaces the bare head; take the helmet off and the hair, or the bare art,
    is back). Its `Sprite` is not edited, so the saved scene and the prefab instance stay as they were, and the art is drawn
    again as soon as no layer gives its bone a picture, or the component is removed or `enabled` is false. A `SpriteFx` on the
    prefab's `<bone>_art` is NOT carried to the layers.
  - **Skinned rigs.** A `SpriteSkin` on the prefab's `<bone>_art` (the `rig2d.create` default) is carried to every layer under that
    bone: the same `bones`, `weights`, `outline`, `outlineDetail` and bind pose, and the mesh of the art's `Sprite` (`meshColumns`,
    `meshRows`, `vertexOffsets`, `vertexColors`), copied again every step. The layer hangs from the same bone and has the art's
    transform, so it deforms exactly as the art does when a bone turns. A layer gets the skin only while the art's skin is bound
    (it has a bind pose: the engine binds it when the scene loads); until then the layer is drawn undeformed, so it is never bound to
    a pose a clip has already moved. With `outline: true` the outline is traced from the alpha of the part's picture file, also when
    the layer shows a recoloured copy of it (a recolour keeps the alpha), so the cells kept are those of the part's picture, not of the art's. When the art
    loses its skin, its layers lose it too.
  - **Draw order.** A layer has the same `layer` and the same place in the y sort as the `<bone>_art` it replaces. Where two
    sprites are exactly tied there (two layers of one bone, or two characters standing on the same y), the layers of one character
    stay together and go in the order of their slots (the renderer's sort block, as in mode `frames`), so rotating or mirroring
    the character never changes it.
  - **Problems.** A bone the kit names that the entity does not have is said once ("did you mean"), the rest is dressed, and it is
    looked for again when the number of entities under the owner changes (counted every 8 frames, a walk over the owner's whole subtree:
    a kit that names a bone the rig never has pays that walk every 8 frames for as long as it lives, so fix the bone's name), and in
    any case every 60 frames (a prefab that is still filling gets its layers when its bones exist). A bone without a
    `<bone>_art` child that has a `Sprite` is said once and draws nothing.
  - **Saving.** The layers are children of the prefab's own bones but transient: never in `scene.save`, a snapshot or a
    prefab instance's differences, and not shown in the Hierarchy.
- **Problems are said once.** A kit that does not load, an item or ramp the kit does not have and, in mode `rig`, a bone the entity
  lacks are logged once per entity, with the file, what is wrong and a "did you mean". A kit that does not load leaves the entity
  drawing its own `Sprite`; a wrong entry of `items` is ignored and the rest of the character is dressed.
- **Reload.** The kit file and the recoloured pictures are checked for changes once per frame (hot reload), each file once per frame
  however many characters wear it: edit the file and the character is rebuilt (an item that now names another sheet, or a ramp with
  other colours, gets its layer made again). A picture that could not be recoloured is tried again when its file changes, and the
  message is said again if it fails again.

## Commands

All paths are project-relative. A wrong argument is an error with its JSON pointer and the fix.

### `kit.random {kit, seed?, count?}`

Read-only. The appearance `kit_random` makes from the seed, and the layers it draws (back to front):

```text
{"kit": "assets/kits/hero.kit.json", "seed": 7}
```

```text
{"kit": "assets/kits/hero.kit.json", "seed": 7,
 "appearance": {"items": {"body": "body_light", "top": "shirt"}, "ramps": {"top": "red"}, "seed": 7},
 "layers": [{"slot": "body", "item": "body_light", "ramp": ""}, {"slot": "top", "item": "shirt", "ramp": "red"}]}
```

With `count` (1 to 64) the answer has `appearances`, one per seed (`seed`, `seed+1`...). The same kit and seed give the same
answer on every machine.

### `kit.check {path}`

Read-only. Lists every problem of the kit with the JSON pointer of the item and what to do, and the warnings. `ok` is true when
there is no problem (a warning does not change it). `project.validate` runs the same check on every `*.kit.json` of the project,
so the problems come out with the rest.

- The file itself: the parser's errors (an unknown slot or item, a bad `hides`, a bad colour).
- Mode `frames`: the base `sheet` and the picture of every item must exist and have a `sheet` entry in `assets.json`; every item
  must have the grid of the base sheet (columns, rows, cell size, padding), at least its frames, and every clip of the base
  sheet with the same frames. The problem names the item, the clip and the frames: `Item 'shirt': 'assets/hero/shirt.png' has no
  clip 'walk' (frames 2-3 of the base sheet).` (`/items/1/sheet`).
- Mode `rig`: the `rig` prefab must exist, every key of `parts` must be a bone of it (`/items/0/parts/hed`: "not a bone", with a
  "did you mean") and every picture must exist. Two items of different slots that dress the same bone must have pictures of
  the same size (`kit.compose` stacks them in one picture).
- Warning: an item with `ramps` whose art is neither grey nor in the colours of one of its ramps. The recolour looks at the
  lightness only, so such art comes out in odd colours. Draw recolourable items in greys, or in the tones of one ramp.

```text
{"path": "assets/kits/hero.kit.json"}
```

```text
{"path": "assets/kits/hero.kit.json", "mode": "frames", "ok": false, "slots": 4, "items": 4, "warnings": [],
 "problems": [{"pointer": "/items/1/sheet",
               "message": "Item 'shirt': 'assets/hero/shirt.png' has no clip 'walk' (frames 2-3 of the base sheet).",
               "hint": "Add the clip to the `sheet` entry of the item in assets.json, with the same frames."}]}
```

### `kit.compose {kit, out, as?, items?, ramps?, random?, seed?, overwrite?}`

Bakes a kit of mode `frames` into one sprite sheet (`as: "sheet"`, the default). The appearance is `items` (slot to item;
`""` leaves the slot empty) and `ramps` (slot to ramp name), or, with `random: true`, `kit_random(seed)` with `items` and `ramps`
applied on top. A required slot left out takes its default and `hides` applies, as in `kit_resolve`. Each visible item is
recoloured by its ramp (`kit_ramp_color`, the same colours as the live character), then the layers are stacked in slot order
with alpha-over in sRGB, frame by frame (every item has the size and grid of the base sheet, so the whole picture is stacked at
once). The alpha-over is integer arithmetic; the recolour goes through OKLab in floating point and its ramp index is rounded, so the bytes can differ between machines only on a pixel exactly on the boundary between two ramp steps.

```text
{"kit": "assets/kits/hero.kit.json", "items": {"top": "shirt", "hair": "hair_short"},
 "ramps": {"top": "red", "hair": "brown"}, "out": "assets/hero_red.png"}
```

It writes the PNG `out` and the `sheet` entry of `out` in `assets.json`: the base sheet's grid and clips, copied, so the result
plays with the same `SpriteAnimator` clips. The entry has a provenance (`kind: "kit"`, `origin: "original"`; `ai` is true when
any picture it was made of is AI-made) and a recipe (the kit, the resolved appearance with every slot and ramp, the seed, and the
pictures it read), so `assets.regenerate` remakes the sheet after the kit or its pictures change. The answer has `layers`
(what was drawn), `hidden`, `appearance`, `sheet` and `undo`: a `kit.restore` call that puts back the old picture and entry, or
deletes the new ones (a picture over 8 MiB is not replaced: the undo carries it, and the files one call replaces may hold 32 MiB
together: more is "too big to keep for an undo"). An existing `out` needs `overwrite: true`. A sheet under `assets/` also carries its
recipe inside the PNG, so `assets.regenerate` can remake it from the file alone when its `assets.json` entry is lost (a prefab and
its pictures only through the recipe in `assets.json`).

#### `as: "prefab"`: bake a prefab

`as: "prefab"` BAKES the dressing into files: the prefab does not need the kit at runtime. For a character that changes its
clothes while the game plays, put a `CharacterAppearance` on an entity instead. `out` is the prefab (`*.prefab.json`); the
pictures go next to it, named after it (`<out without .prefab.json>`).

- Mode `frames`: the baked sheet is `<out without .prefab.json>.png` (with the `sheet` entry of `as: "sheet"`: the grid and the
  clips of the base sheet). The prefab's root has a `Sprite` on that sheet and a `SpriteAnimator` on the first clip of the base
  sheet (`columns`, `rows`, `clip`); every clip of the sheet plays.
- Mode `rig`: a copy of the kit's `rig` prefab. For every bone of `bones` (the bones that have a visible layer) the pictures of
  that bone are recoloured, stacked with alpha-over in drawing order into ONE picture, `<out without .prefab.json>_parts/<bone>.png`,
  and that picture is the `texture` of the copy's `<bone>_art` (its size, pivot, layer and the rest of its `Sprite` stay). Bones
  without a layer keep their art. The pictures of one bone must have the same size (they share the sprite's size and pivot, as
  the live layers do): a bone whose pictures differ is an error with the JSON pointer of the item (`/items/1/parts/head`), and
  `kit.check` reports it first. A rig kit has no sheet: `as: "sheet"` is an error (`use as: "prefab"`).
- Every file written (the prefab, the sheet or the pictures) has an `assets.json` entry with the SAME recipe, so
  `assets.regenerate` of any of them remakes all of them with the same bytes. The answer lists them in `written`, and `undo` is
  one `kit.restore` with `files` that puts every file and entry back (or deletes the new ones). `out` (and every file the call
  writes) must not be ANY picture of the kit, even one this dressing does not read, or its rig prefab, however the path is
  written (`./assets/x.png`, `assets//x.png`, `assets\x.png`). If the baked sheet next to the prefab (frames) or a picture of
  `<out>_parts/` already exists, the call needs `overwrite: true` (the error names it) or another `out`.
- Rig bones become file names: two bones that differ only in upper and lower case (`Arm`, `arm`) are refused (the same file on
  Windows and macOS), as are the names Windows reserves (`con`, `prn`, `aux`, `nul`, `com1`-`com9`, `lpt1`-`lpt9`, with or
  without an extension) and a name that ends in a dot; rename the bone in the rig prefab and in the kit.
- Baking again over the same `out` with a dressing that leaves a bone out does not delete that bone's old picture in
  `<out>_parts/`: the answer has a `warnings` entry naming such pictures (up to 8). They keep the recipe of the earlier call, so
  `assets.regenerate` on one of them would dress the old appearance again: delete them, or bake to another `out`.

### `kit.restore {path, png, entry}`

The undo of `kit.compose`; use the `undo` it returned as it is. `png` is the base64 of the old picture (null deletes the file)
and `entry` the old `assets.json` entry (null removes it). For `as: "prefab"` the undo has `files` instead: `[{path, data, entry}]`
(`data` is the base64 of the old file, null deletes it), all put back together. It returns its own `undo`, which redoes the change.

The editor's Dress-up window calls `kit.compose` and keeps its `undo` as one undo step.
