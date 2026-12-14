# Character kits

Part of [Animation](../ANIMATION.md): a character made of layers, in a `*.kit.json` file
(`schemas/kit.schema.json`, format `factoria.kit/1`).

A kit declares **slots** (body, hair, top, legs, hat, weapon...) and **items**, each one in a slot. Every item shares the
animation of the kit, so a hat, a shirt and a sword all follow the walk clip of the body. An item can offer named colour
**ramps** and can **hide** other slots (a helmet hides the hair). The same file is read by the game, by the `kit.*` commands
and by the editor, through `parse_kit` / `load_kit` in `fa/scene/character_kit.h`.

Status: the file format, its checks and the two rules below (`kit_resolve`, `kit_random`) exist. The runtime
component that dresses an entity from a kit, the commands and the editor's dress-up panel are in development: see "Commands" at the end.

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
(`<bone>_art`) while the item is worn. The items share the bones, so every clip of `anim2d.generate` plays on any dressing.

```json
{
  "format": "factoria.kit/1",
  "mode": "rig",
  "rig": "prefabs/hero.prefab.json",
  "slots": [
    {"id": "body", "order": 0, "required": true},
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

(`hides` of a slot the kit does not declare is an error, so a kit that uses `"hides": ["hair"]` also declares a `hair` slot.)

## Colour ramps

`ramps` of an item: name to a list of `"#rrggbb"` colours from dark to light (1 to 64). A character picks one ramp per slot by
name; the item's colours are recoloured to it by lightness.

## Rules

- **Hides.** A visible item hides the slots in its `hides`. An item that is itself hidden hides nothing, and the slots are
  visited from the front (highest `order`) to the back, so two items that hide each other leave the front one visible.
- **`kit_resolve(kit, appearance)`.** An appearance is `{items: slot -> item, ramps: slot -> ramp, seed}`. A required slot the
  appearance leaves empty takes its `default` (else its first item); the result lists the layers to draw, back to front, the
  hidden slots, and the entries of the appearance that the kit does not have (they are ignored, each with a "did you mean").
- **`kit_random(kit, seed)`.** A valid appearance from the seed with the engine's deterministic generator: required slots
  always get an item, optional slots about half of the time, never an item in a slot already hidden, and one of the item's
  ramps. The same kit and seed give the same character on every machine.

## Errors

Every problem is reported with the file, the JSON pointer and the fix: a duplicate slot or item id, an item in a slot that
does not exist (`/items/2/slot`, with a "did you mean"), a `hides` toward an unknown or its own slot, an unknown `mode`, a
required slot with no item, a bad colour. `parse_kit` lists them all.

## Commands (in development)

These three are registered and documented, and answer "not implemented yet" until their bodies land:

- `kit.check {path}`: the file, the pictures, and that every item has the grid and the clips of the kit.
- `kit.random {kit, seed?, count?}`: a random valid appearance.
- `kit.compose {kit, out, as?, items?, ramps?, random?, seed?, overwrite?}`: bake the chosen items into one sheet
  (`as: "sheet"`) or build a prefab that wears them (`as: "prefab"`).

The component that dresses an entity from a kit at runtime (kit, items, ramps, seed) and the editor's dress-up panel come after them.
