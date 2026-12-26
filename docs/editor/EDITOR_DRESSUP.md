Part of [EDITOR.md](../EDITOR.md): The Dress-up window: dressing an entity from a character kit.

# Editor: Dress-up window

## Dress-up window

Panels > Dress-up opens a window (it floats; drag it to dock it) that dresses the selected entity's `CharacterAppearance` from its character
kit ([ANIMATION_KITS.md](../animation/ANIMATION_KITS.md)). It is the editor's face of the component and of `kit.compose`: every change is a
`scene.set_component` on the component with one undo step, and the viewport is the preview, because the engine dresses the entity in the
edit view (the layers appear as soon as the component changes; they are never saved and never listed in the Hierarchy). The window does not
draw a picture of each item: that would need a texture per item and the sheet's grid, and the viewport already shows the result.

**An entity with no `CharacterAppearance`.** The window says so and offers the `*.kit.json` files of the Project panel's list (or a path you
type) and **Dress this entity**, which adds the component with that kit as one undo step. The entity also needs a `Sprite` with the kit's
base sheet and a `SpriteAnimator` that plays its clips; the window does not add them.

**An entity with one.** The header shows the kit; **Dressed** is the component's `enabled` (off: the layers go away and the entity's own
Sprite draws again). Below it:

- **Random** gives the character that `kit_random` makes from the next seed (the component's `seed` plus one; 1 the first time). It writes
  `items`, `ramps` and `seed` as one undo step. The same seed makes the same character on every machine; there is no `rand()`.
- **Slots**, one row per slot of the kit in the kit's order. The **Item** list holds the slot's items and `none`, except for a required slot
  (marked `*`), which always wears an item and has no `none`; a slot nobody chose wears the slot's `default` or the kit's first item, as the
  engine does. The **Ramp** list shows the ramps of the item worn (`as drawn` clears the choice); changing the item keeps the ramp only if
  the new item offers a ramp of the same name. A slot that another item covers (its `hides` list; a helmet hides the hair) is greyed out and
  says `hidden by <slot>`: it keeps its item, so taking the helmet off brings the hair back.
- **Problems**, in red, what `kit_resolve` reports for the character (for example a ramp chosen on a slot that is hidden or empty).
- If the kit does not load (a missing or wrong file), the window shows the error and its hint instead of the rows. A **rig kit** lists the
  same rows.

Choosing an item or a ramp writes the whole `items` and `ramps` lists and sets `seed` to 0, so a component that held only a seed becomes
the explicit list of the character it showed, with your change.

**Bake.** Writes the character as it is now with `kit.compose`: **sheet** (one sprite sheet with the layers drawn into the kit's base
sheet, same grid and clips) or **prefab** (the character baked into a prefab: its art written
to files, so the prefab does not need the kit at runtime; `frames` and `rig` kits both bake to one). The file name is proposed from the kit (`assets/<kit
name>_dressed.png`, `prefabs/<name>.prefab.json`); **replace the file if it exists** passes `overwrite: true`, otherwise an existing file is
left alone and the window says so. Bake is refused while the game plays. It is one undo step of its own (`$kit`): **Undo** runs the
`kit.restore` call `kit.compose` returned, which deletes the file (or puts back the one it replaced), and **Redo** writes it again. Where
`kit.compose` refuses a bake (a sheet from a rig kit, parts of different sizes on one bone) its own message and hint are shown.

Ctrl+Z on the other edits works as everywhere; the autotest section `D4` ([EDITOR_TESTING.md](EDITOR_TESTING.md)) clicks through an item
change, a helmet, Random, Dress this entity and its undo, Bake (a sheet and a prefab) and their undo with a small kit, and
puts the project back as it found it.
