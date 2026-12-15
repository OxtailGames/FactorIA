# Assets: procedural sprites

[Assets](../ASSETS.md) > Assets: procedural sprites

`sprite.generate` draws a small pixel-art picture from a seed with the engine's own generators: no provider, no network, no
outside art. Use it for placeholder or final sprites of creatures, fish, ships, plants and faces, and for a set of variants a
person picks from. `sprite.generators` lists the kinds and the parameters of each (name, type, range or values, default and what it
does); pass any of them in `params`, and the rest take their default.

```json
{"kind": "creature", "seed": 7, "out": "assets/sprites/slime.png", "params": {"size": 16, "colors": 2}}
```

## The kinds

- `creature`: noise from the seed fills half of the picture and is mirrored (`symmetry` vertical, horizontal, both or none); stray
  islands and one-pixel spurs are removed, the second and third colours are patches, `eyes` adds eyes, then the picture is shaded
  from the upper left and outlined.
- `fish`: a body with a tail (`forked`, `round`, `pointed` or `auto`), dorsal and ventral fins, stripes, a lighter belly and an eye.
- `ship`: a spaceship seen from above, mirrored: a hull from seeded widths, swept wings, a cockpit, engine nozzles and flames.
- `plant`: a small L-system. A trunk forks at every node into shorter, slightly turned children (`depth`, `branching`, `spread`);
  leaves and flowers sit at the tips.
- `face`: a head seen from the front with skin tone, hair, eyes, brows, a nose and a mouth (`mood`).

Every kind has `shades` (3 to 5 steps per colour ramp), `outline` and `shade` switches, and most have a `hue` (`-1` takes it from the
seed). The colours come from generated ramps (`generate_ramps` in palette_ramps.h), so a picture has few, well-spaced colours; the
answer lists as `palette` the colours the picture uses. `colors` is 1 or 2 ramps (creature, fish, ship): with 1, the patches, fins or wings are another step of the same ramp. `scale` (1 to 8) enlarges the finished picture by whole pixels; the written picture may not pass
1024 pixels on a side.

- `creature_parts`: not a picture but a SET, one picture per bone of a 2D rig template (see "A creature in parts" below).

## Same seed, same bytes

The drawing is whole-number work from `fa::Rng` seeded by `seed` mixed with the kind, so the same kind, params and seed write the same
PNG bytes on every platform. The one float step is the colour ramps (OKLab), which are rounded to bytes. The call records a recipe in
assets.json with the seed written out, and the same recipe is stored inside the PNG (`factoria.recipe`; a copy of the picture in another project, or a project whose assets.json forgot it, still makes it again), so `assets.regenerate {"path": "assets/sprites/slime.png"}`
draws it again. The recipe also records `generatorVersion`, the version of the kind's algorithm: a call that passes an older one gets a warning that the picture will not be the same. Whoever changes what a kind draws for the same params and seed must raise `SpriteFamily::version` (the golden test in sprite_generate_test.cpp fails until the new values are put in). Another `seed` draws another picture; an argument out of range or a `params` key that does not exist is an error with its
JSON pointer (`/params/size`) and the range or the closest name.

The provenance is `origin: "original"`, `ai: false` and `kind: "sprite"` (listed with the art in the AI disclosure), license CC0-1.0.

## Variants

`count` from 2 to 16 (or `seeds`, a list of 2 to 16 seeds; do not give both `seed` and `seeds`, and a `count` that differs from the
length of `seeds` is refused before anything is drawn) writes the variants next to `out` as `slime.candidate-1.png`, `slime.candidate-2.png`...
and makes a review sheet of them (`candidate: true`, each labelled with its seed). With `count`, the seeds are `seed`, `seed + 1`,
`seed + 2`... Show the sheet (`$image` of the answer) to the person and ask for ONE number, then
`assets.pick {"slot": "assets/sprites/slime.png", "n": 3}` keeps that variant as `out`, with a recipe that draws the same picture, and moves the
others to `.factoria/assets/candidates/<sheet>/`. (`dropDir` is fixed; it is not an argument.) Until then the variants are files under
assets/: pick before exporting. Variants have no undo. With `overwrite: true` the candidate files of the same names (`slime.candidate-1.png`...) are overwritten by the new variants, with no undo; nothing is deleted before the write, and the variants already written are deleted only when a write fails. `assets.regenerate` leaves a pending variant alone (its recipe draws the slot): pick first, then regenerate the slot. If a write fails part way, the variants already written are deleted and the error says so (or names the ones that could not be deleted).

## Undo

A single picture's answer carries `undo`: a call of `sprite.restore {path, png, provenance}` that puts the previous file back (its bytes as
base64, or `null` to delete a file that did not exist) and the previous provenance. A file you replace with `overwrite: true` must be at most
4 MiB, because it travels in the undo. `sprite.restore` returns its own `undo`, so it can be undone too.

## A creature in parts

`kind: "creature_parts"` draws a creature as separate parts for a 2D rig. `out` is a FOLDER under assets/, and it gets one PNG per
bone of the template in `params.template` (`humanoid_side`, `humanoid_front`, `quadruped`, `bird` or `chain`; `rig2d.templates` lists
the bones), named after the bone, side included (`head.png`, `leg_upper_l.png`, `leg_upper_r.png`...), so `rig2d.create` takes each one without a mapping. Each part is a
tapered capsule drawn at rest, a little longer than its bone, so it overlaps the neighbours and no joint shows a hole; the pictures
carry no pivot, so `rig2d.create` finds each joint in the overlap (`jointFrom` of the answer). Limbs, tails, wings, hair, capes and ears
take the second colour, the far limbs of a side view are darker, and the head has its eye or eyes (`eyes`). `size` (32 to 128) is the
height of the creature in pixels, `bulk` (60 to 140) how thick the parts are.

```json
{"kind": "creature_parts", "seed": 3, "out": "assets/creatures/beetle", "params": {"template": "quadruped", "size": 64}}
```

The chain to a creature that walks, which the answer's `nextSteps` spells out with the real paths:

1. `rig2d.create {"image": "assets/creatures/beetle", "template": "quadruped", "out": "prefabs/beetle.prefab.json", "pixelArt": true}`:
   `unmatched` is empty. Keep the folder to these pictures: `rig2d.create` reads every PNG of it as a part.
2. `anim2d.generate {"rig": "prefabs/beetle.prefab.json", "kind": "walk", "out": "anim/beetle_walk.anim.json"}`. (`anim2d.generate`
   has no kind for the `chain` template: pose it with `anim.set_keys`.)

The command makes ONE creature per call: `count` and `seeds` are refused (call once per seed with a different `out`), and it does not run
`rig2d.create` or `anim2d.generate` itself. The recipe holds the folder, so `assets.regenerate` of ANY one of the pictures draws the whole
set again with the same bytes (the recipe names the folder, and the files of the set follow from its template). If one of the files already exists, the
call fails unless `overwrite: true` is given; then the answer's `undo` is a `sprite.restore {files: [{path, png, provenance}, ...]}`
that puts every file back (or deletes the ones that did not exist). If a write fails part way, the files already written are put back
before the error (the error names any file it could not put back). Each file that is replaced must be at most 4 MiB. When the
undo of a NEW set deletes its files, the folder goes too if nothing else is in it. In general, `sprite.restore` with `files` removes the folder of every file it deletes when that leaves the folder empty (never `assets/` itself), whether the call is an undo or not; a set that fails part way does the same while it puts its files back. If `sprite.restore` with `files` fails on one
file, the error names the files it had already put back.

## Adding a kind

A kind is a `SpriteFamily` (sprite_gen_internal.h in tools/common/src): an id, a doc string, its parameter table and two functions, one that
makes the picture and one that says its size. A kind of parts (`creature_parts`) leaves `make` empty and gives `makeParts` (the named
pictures) and `partNames` (their names, which the recipe needs to list the files); `sprite.generators` says `"output": "folder"` for it. Adding it takes one line in `sprite_families()` in sprite_gen_core.cpp; `sprite.generate` and
`sprite.generators` read only that table.
