# AI guide: levels from your own pieces

Part of [AI guide](../AI_GUIDE.md): building a level out of the developer's own room, corridor and junction prefabs with `level.assemble`. For levels made of tiles see [generating tile levels](AI_GUIDE_TILEMAPS_GENERATE.md); for 3D scenes see recipe 9.9 in the AI guide.

#### Levels from your own pieces (level.assemble)

`level.assemble` joins prefabs the developer made (rooms, corridors, corners, T junctions, dead-end caps) into a level, 2D or 3D: it starts from a start piece, hangs a piece on every free opening whose type, size and facing fit, turns it, and refuses any placement that overlaps a piece already there. The same pieces, arguments and `seed` give the same level on every machine. It creates the pieces as entities; it does not make doors, keys or enemies: those are the game's (see "What the game places" below).

**Mark each prefab.** On the prefab's root entity put a `LevelPiece` (the box that rejects overlaps; `autoBounds: true` measures the entity's sprites and meshes instead, `false` uses `boundsMin` and `boundsMax`, in the prefab's own units) and, for every opening, a child entity with a `Transform` at the opening and a `Connector`: `type` (a name: openings join when the types are equal, or a pair of `match.compatibleTypes`), `size` (width of the opening) and `facing` (the direction that points OUT of the piece). A 2D piece lies in the x/y plane (x right, y up); a 3D piece in the x/z plane (forward is -Z), and turns about Y. The prefab's own root position and rotation do not matter: the placement replaces them; its scale is kept and counted in the box and the connectors.

```json
{"format": "factoria.prefab/1", "entity": {"id": "room", "components": {
  "Transform": {"position": [0, 0]},
  "LevelPiece": {"autoBounds": false, "boundsMin": [0, -4, 0], "boundsMax": [8, 4, 0], "tags": []}},
  "children": [
    {"id": "w", "components": {"Transform": {"position": [0, 0]}, "Connector": {"type": "door", "size": 2, "facing": [-1, 0, 0]}}},
    {"id": "e", "components": {"Transform": {"position": [8, 0]}, "Connector": {"type": "door", "size": 2, "facing": [1, 0, 0]}}}
  ]}}
```

A piece with no `Connector` cannot be joined to anything: the call fails and says so, naming the prefab. A cap is a piece with ONE connector and a `LevelPiece` tag (default `cap`): with `capOpen` it closes the openings the level leaves free.

**A 2D level.** One kit (a room that starts and ends the level, a hall, a corner, a T and a cap), six to ten pieces, one key door:

```json
{
  "pieces": [
    {"prefab": "prefabs/room.prefab.json", "start": true, "goal": true},
    {"prefab": "prefabs/hall.prefab.json", "weight": 4, "passage": true},
    {"prefab": "prefabs/corner.prefab.json", "weight": 2, "passage": true},
    {"prefab": "prefabs/tee.prefab.json", "weight": 2, "passage": true},
    {"prefab": "prefabs/cap.prefab.json", "weight": 0}
  ],
  "count": {"min": 6, "max": 10},
  "capOpen": true,
  "gates": {"keys": 1},
  "seed": 7
}
```

Call it with `factoria call level.assemble '<that JSON>'`, or from a script with `fa.call("level.assemble", {...})` (the same arguments).

**A 3D level.** The same call with boxes in the x/z plane and `dimensions: "3d"` (pieces turn about Y and their `rotation` is `[0, degrees, 0]`; a 2D level gives `[0, 0, degrees]`; `auto`, the default, picks 3D when a box has depth):

```json
{
  "pieces": [
    {"prefab": "prefabs/room3d.prefab.json", "start": true, "goal": true},
    {"prefab": "prefabs/hall3d.prefab.json", "weight": 3, "passage": true},
    {"prefab": "prefabs/cap3d.prefab.json", "weight": 0}
  ],
  "dimensions": "3d",
  "count": {"min": 5, "max": 8},
  "rotations": [0, 90, 180, 270],
  "capOpen": true,
  "seed": 11
}
```

**The arguments.**
- `pieces` (1..128): `prefab`, `name` (default the file name without `.prefab.json`; unique), `weight` (default 1; 0 = placed only to meet `minCount` or `required`), `minCount`, `maxCount` (0 = no limit), `unique`, `required`, `start` (at least one piece must be a start), `goal` (the farthest piece of a goal kind is the goal; none marked: any non-passage piece), `passage` (a corridor or junction: no key, ability or goal goes there).
- `count` `{min, max}` pieces to grow (caps not counted), `rotations` (whole degrees; default right angles), `anyAngle` (turn each piece by whatever aligns the facings, for diagonal corridors), `overlapMargin` (negative keeps a gap).
- `match` `{sizeTolerance, facingTolerance, compatibleTypes}`, `loops` `{chance, max, tolerance}` (rings where two open connectors coincide), `capOpen`, `capTag`, `maxOpenConnectors`.
- `gates` `{keys, consumableKeys, movement, abilities, sideBranchChance, maxStates}`: locks and keys, and abilities (a `jumpSpeed`, `dashDistance` or `addAirJumps` that a ledge or gap needs, or `opensLocks` for bombs and key cards), proved solvable: the level can be finished and no step leaves the player stuck.
- `seed` (default 0), `parent` (an entity id; the pieces go under it and their positions are relative to it), `dryRun` (compute and return the level, create nothing).
- `maxAttempts` (a level that breaks a requirement is thrown away and the next derived seed is tried) and `maxWork` (a count of candidates tested, not a time: the same limit on every machine) bound the work. A failure names the argument (`/count/max`, `/pieces/2/prefab`) and what to change.

**What comes back.** `pieces[]` (`index`, `kind`, `entity`, `position`, `rotation`, `bounds`, `parent`, `cap`), `connections[]` (the two joined connectors, `position`, `facing`, `loop`, and `lock` when gated), `open[]` (connectors left free), `items[]`, `start`, `goal`, `mainPath`, `proof`, `stats` and the `seed`, `attempt` and `attemptSeed` (a decimal string: the seed of the attempt that succeeded). Numbers are rounded.

**What the game places.** The engine only creates the pieces. A connection with `lock` is a doorway the game has to close: `lock.kind` is `"key"` (with `key` and `consumable`), `"ability"` (with `ability`) or `"movement"` (a ledge or gap that needs `needJumpHeight` or `needGap`); `lock.item` is the index in `items[]` of the pickup that opens it. Each item is `{piece, kind, key | ability}`: the game puts the pickup in that piece. For example:

```js
const level = fa.call("level.assemble", args);   // args as above; the call is synchronous in a script
for (const c of level.connections) {
  if (!c.lock) continue;
  fa.call("scene.spawn", { id: "door" + c.a.piece + "_" + c.b.piece, components: {
    Transform: { position: [c.position[0], c.position[1]] } } });   // your own door prefab here
}
for (const it of level.items) { /* spawn the key or ability pickup in level.pieces[it.piece] */ }
```

**From a script, over several frames.** `level.assemble(options)` in a script (the global `level`, or `import { level } from "factoria"`) takes the same arguments as the command, plus `preview` (and `parent` may be an Entity). It checks them and measures the prefabs at once (a mistake throws with its JSON pointer and hint, so call it at a loading point), then builds the level a little every frame and returns a handle: `promise` (resolves with what the command returns), `done`, `progress` (0..1), `pieces` (placed so far), `work`, `preview` (the level so far, `{pieces, connections, open}`, with `preview: true`), `result`, `error`, `hint` and `cancel()`. The entities are created in the frame that finishes it, none before. The same seed gives the same level and `stats.work` as the command, whatever the frame rate.

```js
const job = level.assemble({
  pieces: [
    {prefab: "prefabs/room.prefab.json", start: true, goal: true},
    {prefab: "prefabs/hall.prefab.json", weight: 4, passage: true},
    {prefab: "prefabs/corner.prefab.json", weight: 2, passage: true},
    {prefab: "prefabs/tee.prefab.json", weight: 2, passage: true},
    {prefab: "prefabs/cap.prefab.json", weight: 0}
  ],
  count: {min: 6, max: 10}, capOpen: true, gates: {keys: 1}, preview: true, seed: 7
});
// While it works (onUpdate): job.progress for a loading bar, job.preview to draw the level growing.
job.promise.then((built) => {
  for (const c of built.connections) {
    if (!c.lock) continue;
    fa.call("scene.spawn", { id: "door" + c.a.piece + "_" + c.b.piece, components: {
      Transform: { position: [c.position[0], c.position[1]] } } });   // your own door prefab here
  }
}, (err) => console.error(err.message));   // cancelled, no level in maxAttempts, scene unloaded...
```

An assembly belongs to the scene that started it: a scene load rejects the handle ("the scene was unloaded...") and creates nothing, and a handle whose script context is replaced is dropped. `cancel()` is safe to repeat. At most 8 run at once and they share the per-frame work (20000 units of work a frame without a window, a few ms with one). The handles of `tilemap.generate` and `level.assemble` run side by side.

**Step by step (the commands).** Without the script API (a tool, a loading screen of your own): `level.assemble_start` (same arguments, returns `{job, kinds, dimensions, seed}`: `kinds` is the number of piece kinds), then `level.assemble_step` `{job, work?, budgetMs?, preview?}` until `done` (`progress`, `work`, `pieces` placed so far; with `preview: true` the level so far), and `level.assemble_cancel` `{job}` (safe to repeat). Give `work` or `budgetMs`, never both. The last step returns the same `result` as `level.assemble` and creates the entities. The cut into steps never changes the level. The prefabs are measured by `level.assemble_start` and instantiated by the last step: a prefab file edited while a job is open is not measured again, so finish or cancel the job first. At most 8 jobs are open; a scene load drops them all.

**Limits.** At most 128 kinds, 256 pieces, 256 attempts; a failed call creates nothing (a piece that fails to instantiate undoes the whole level). If `level.assemble` says growth stopped short, add pieces with openings that fit (more connectors of the same type and size), raise `count`, or loosen `match`.
