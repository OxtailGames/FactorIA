# Assets: importing Tiled and LDtk maps

[Assets](../ASSETS.md) > [Assets: bringing files in](ASSETS_IMPORT.md) > Assets: importing Tiled and LDtk maps

`scene.import_map` turns a map made in [Tiled](https://www.mapeditor.org) (`.tmx`, `.tmj`, with their `.tsx`, `.tsj` and
`.tx` files) or [LDtk](https://ldtk.io) (`.ldtk`, with external levels) into entities of a scene FILE. Like
`scene.import_ascii` with `path`, it never touches the running world: it loads the scene file into a scratch world, edits
it and saves it canonically (prefab references kept), so it is safe from a one-shot `factoria call`. Importing an edited map
again keeps what you changed in the engine (see "Importing again").

```
factoria call scene.import_map '{"file":"maps/level1.tmj","scene":"scenes/level1.scene.json",
  "mapping":{"Coin":{"prefab":"prefabs/coin.prefab.json"},"Wall":{"collider":true},"Debug":{"skip":true}}}'
```

Arguments: `file` (the map), `scene` (the scene file to write; created when missing), `level` (LDtk: the level name or iid; a
project with several levels needs it), `into` (id and name of the parent entity; default: the map's name), `mapping` (what
objects become), `rootDir` (the folder the map's tilesets and templates may live under; default the whole project),
`force` (re-import only; an entry that matches no layer name or entity id is reported in `warnings`) and `dryRun`. The result lists every entity (`entities`: id, key, action), the `warnings`
(each with the map file and the place in it), `kept`, `removed`, `deletedInEngine`, `untranslatedRules`, `checkIssues`,
`unplacedProperties` and `notes`.

## What becomes what

| In the map | In the scene |
| --- | --- |
| the map | a parent entity named after the map (or `into`; its id is the name in lowercase ASCII) |
| a tile, IntGrid or auto layer | a child entity with a `Tilemap`, in draw order (`layer` counts up from -10) |
| a layer that uses several tilesets | one `Tilemap` entity per tileset it uses ("Ground (tiles)", "Ground (props)"); a note says so |
| an object layer | a group entity at the layer's offset, with one child per object |
| layer opacity and tint | `Tilemap.color` (tint, alpha times opacity) |
| layer offset | the entity's position (+Y up; row 0 of the grid is the top row) |
| layer parallax | a `Parallax` component |
| a hidden layer or object | an inactive entity |
| a tileset | `tileset` (project-relative image), `tileSize`, `columns`, `margin`, `spacing` |
| flipped tiles | the engine's flip bits in `tiles` |
| tile animations | `tileAnimations` |
| tile collision (Tiled) | a whole-tile rectangle goes to `solidTiles`; other rectangles, polygons and ellipses (as 16-point polygons) to `tileShapes`. Points and polylines are skipped with a warning |
| an isometric Tiled map | `projection: "isometric"` with `groundHeight` and `groundOffset` |
| an LDtk IntGrid layer | `logic`, and `rules.values` named after the values |
| an LDtk auto layer | the tiles LDtk computed (`tiles`) and its rules as `rules` of the IntGrid layer's Tilemap, aimed at the auto layer's Tilemap (`target`) |
| image layers | not imported (a warning) |

Staggered and hexagonal maps are refused: the engine draws orthogonal and isometric maps. The tileset image must be inside
the project; when it is not, the error says to copy it in and point the tileset at the copy. A tileset that is a
collection of separate pictures cannot be drawn by a Tilemap: its cells are skipped with a warning. A map may hold at most
4,194,304 tile cells (all Tilemaps of one import together); a bigger one is refused before anything is written.

### LDtk rules

A rule becomes a rule of `Tilemap.rules` when it is a single-tile rule with a pattern the engine knows (value, `*`, `!value`,
"anything", "empty"), with chance, flips, `stop`, `every` and `everyOffset`. A rule that has no equivalent is not
written and is listed in `untranslatedRules` with the reason: stamps, checker patterns, Perlin noise, random or fixed tile
offsets, out-of-bounds values other than empty, rules or groups switched off in LDtk, and any rule the rule parser refuses.
The imported rules are then checked with `check_tile_rules` and its issues come back in `checkIssues`. LDtk's own result
stays in `tiles`, so the map looks as in LDtk until you run `apply_tile_rules`.

## Objects: `mapping`

```
"mapping": { "<type, name or *>": { "prefab": "...", "components": { "Comp": {fields} }, "collider": true, "skip": true } }
```

The key is tried against the object's type (the Tiled class, the LDtk entity identifier), then its name, then `"*"`.

- `prefab`: the object is written as an instance of the prefab (a prefab reference, not a copy); `components` are the
  overrides. The position and rotation always come from the map.
- `components`: added to the entity (merged with the Transform).
- `skip`: the object is not imported (counted in `counts.skippedObjects`).
- `collider: true`: adds a static `RigidBody2D` and a `Collider2D` from the shape. Rectangle: a box; an ellipse that is a circle: a
  circle; anything else: its bounding box, with a warning. A point has no collider. A collider is never added unless the
  mapping asks for it, because the map says nothing about gameplay.
- An object with no mapping becomes a plain entity with a Transform and its type as a tag.

Positions: the map's Y axis points down, the engine's up, so Y is negated. A Tiled rectangle, ellipse or text object stands at
its centre (a turned one is turned about its corner first); a point, polygon or polyline at its origin; a tile object
(the picture is not imported) at its centre; an LDtk entity at its pivot. In an isometric Tiled map the pixel position is
converted the way Tiled does (no rotation, no collider).

Custom properties go to fields of the mapped components (and of the prefab's own components) whose name matches ignoring case,
spaces and underscores ("Max HP", `max_hp` and `maxHp` agree). A value the field cannot hold, a property with no matching field,
an object reference, a class or array property and the text of a text object are listed in `unplacedProperties` with a
did-you-mean, because the engine has no generic key/value component.

## Importing again

`<scene without .scene.json>.import.json` is written next to the scene. For each imported entity (by a stable key: the layer id,
the LDtk entity iid, the Tiled object id) and each of its fields it holds a hash of what the import wrote. Importing again,
field by field:

| The field... | Result |
| --- | --- |
| is as the import wrote it, and the map did not change it | nothing |
| is as the import wrote it, and the map changed it | updated |
| was changed in the engine | kept, listed in `kept` (also when the map changed it too) |
| is in a component the map brings now (a parallax, a collider) and the entity does not have it | the component is added |
| is in a component you added in the engine, which the import never wrote | kept, listed in `kept` |
| is in a component the import wrote and the map no longer brings (a parallax that went back to 1, a collider the mapping dropped) | the component is removed when it is as the import wrote it (`removed`); changed in the engine, it is kept (`kept`) and `force` removes it |
| is one the import wrote and you removed in the engine | stays removed, listed in `kept` (never added again) |
| of an entity you deleted in the engine | the entity stays deleted, listed in `deletedInEngine` |
| of an entity you added in the engine | untouched |
| of an entity that left the map, unchanged | the entity is removed (`removed`) |
| of an entity that left the map, changed or with children added in the engine | kept and listed; the import no longer touches it |

A tile grid (`tiles`, `logic`, width and height) is ONE field: a layer you painted by hand is kept whole, and the `kept` entry
says to pass `force: ["<layer name>"]` to replace it with the map's version. `force` is a list of layer names, entity ids, keys, names or
`"*"`: what it matches is overwritten with the map's value, and an entity deleted in the engine is created again. A layer name
matches that layer's Tilemap (and the group of an object layer), not the objects inside an object layer: force an object by its id.
Forcing an entity whose prefab changed replaces it, which deletes the children added to it in the engine; the `notes` list them
(a `dryRun` shows the same notes first). Without a
record (a deleted `.import.json`) every field that differs counts as changed in the engine, so nothing is lost. A record whose
scene file no longer exists is ignored (with a warning) and replaced: the scene is made again from the map. `dryRun`
returns exactly what a real call would report and writes nothing; it does not need `writeProject`.

The lock file is read and written without a file lock, like the rest of `scene.import_ascii`'s file mode: two imports into
the same scene at the same moment are not serialized.

## Limits

No tile object pictures, image layers, Tiled text styling, wang sets or LDtk world layout (a level is imported at the origin; the
levels' `worldX` and `worldY` are not applied). Property types beyond the simple ones are listed as unplaced. A mapped
prefab that changes between two imports is kept as it was (`kept`) unless forced.
