Part of [EDITOR.md](../EDITOR.md): Dress-up: dressing an entity from a character kit.

# Editor: Dress-up

## Dress-up section

**Dress-up** is a section of the Inspector, shown for an entity with a `CharacterAppearance`; it dresses it from its character
kit ([ANIMATION_KITS.md](../animation/ANIMATION_KITS.md)). Panels > Dress-up (and the command palette) shows the Inspector and goes to
the section, also for a selected entity that wears nothing yet. It is the editor's face of the component and of `kit.compose`: every change
is a `scene.set_component` on the component with one undo step, and the viewport is the preview, because the engine dresses the entity in
the edit view (the layers appear as soon as the component changes; they are never saved and never listed in the Hierarchy).

**An entity with no `CharacterAppearance`.** The section says so and offers the `*.kit.json` files of the project (or a path you
type) and **Dress this entity**, which adds the component with that kit as one undo step. The entity also needs a `Sprite` with the kit's
base sheet and a `SpriteAnimator` that plays its clips; the section does not add them.

**An entity with one.** The section shows the kit; **Dressed** is the component's `enabled` (off: the layers go away and the entity's own
Sprite draws again). Below it:

- **Random** gives the character that `kit_random` makes from the next seed (the component's `seed` plus one; 1 the first time). It writes
  `items`, `ramps` and `seed` as one undo step. The same seed makes the same character on every machine; there is no `rand()`.
- **Slots**, one row per slot of the kit in the kit's order, with the picture and name of what it wears. A required slot is marked `*`. A
  slot that another item covers (its `hides` list; a helmet hides the hair) says `hidden by <slot>`: it keeps its item, so taking the
  helmet off brings the hair back. Click a row to choose the slot.
- **Pieces** of the chosen slot, a grid with a picture of each (the first frame of its sheet; in a rig kit the picture of its first bone)
  and `none`, except for a required slot, which always wears an item. A slot nobody chose wears the slot's `default` or the kit's first
  item, as the engine does. A click, or the arrows, wears a piece (a key held down is one undo step). The pictures are read on a thread.
- **Ramp**, the colour ramps of the piece worn (`as drawn` clears the choice); changing the piece keeps the ramp only if the new piece offers
  a ramp of the same name.
- **Problems**, in red, what `kit_resolve` reports for the character (for example a ramp chosen on a slot that is hidden or empty).
- If the kit does not load (a missing or wrong file), the section shows the error and its hint instead of the slots. A **rig kit** lists the
  same slots.

Choosing a piece or a ramp writes the whole `items` and `ramps` lists and sets `seed` to 0, so a component that held only a seed becomes
the explicit list of the character it showed, with your change.

**Bake.** Writes the character as it is now with `kit.compose`: **sheet** (one sprite sheet with the layers drawn into the kit's base
sheet, same grid and clips) or **prefab** (the character baked into a prefab: its art written
to files, so the prefab does not need the kit at runtime; `frames` and `rig` kits both bake to one). The file name is proposed from the
kit (`assets/<kit name>_dressed.png`, `prefabs/<name>.prefab.json`); **replace the file if it exists** passes `overwrite: true`, otherwise
an existing file is left alone and the section says so. An AI cannot turn that on nor press Bake while it is on: replacing is the person's.
The bake runs on a thread, with **Cancel**; if the character changes meanwhile (or you cancel) what it wrote is taken back and it leaves no
undo step. Undo waits until it ends. A project whose hooks watch `kit.compose` bakes on the editor's thread, so the hooks run.
Bake is refused while the game plays. It is one undo step of its own (`$kit`): **Undo** runs the `kit.restore` call `kit.compose` returned,
which deletes the file (or puts back the one it replaced), and **Redo** writes it again. Where `kit.compose` refuses a bake (a sheet from a
rig kit, parts of different sizes on one bone) its own message and hint are shown.

Ctrl+Z on the other edits works as everywhere; the autotest section `D4` ([EDITOR_TESTING.md](EDITOR_TESTING.md)) clicks through a piece
change, a helmet, Random, Dress this entity and its undo, Bake (a sheet and a prefab) a bake dropped because the character changed, and their undo with a small kit,
and puts the project back as it found it.
