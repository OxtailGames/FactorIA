# Navigation: paths over 3D ground, and over tile maps

(2D tile maps: see section 7, `nav.findTilePath`; everything before it is the 3D NavMesh.)

Characters that chase, patrol or walk to a tapped point need a route over the level: around walls, up ramps, never up a
step they cannot climb. The engine bakes one from the colliders you already have. No extra tool, no third-party library.

## 1. Set it up

Add a `NavMesh3D` to an entity (usually an empty `navmesh` entity) and size it to cover the walkable level:

```json
{"id":"navmesh","components":{"Transform":{"position":[0,5,0]},"NavMesh3D":{"size":[60,12,60],"agentRadius":0.35,"agentHeight":1.8,"stepHeight":0.4,"maxSlope":45}}}
```

The box is centred on the entity's world position (`size` is in meters; scale and rotation are ignored). It is baked from
the **static** 3D colliders inside it: a `Collider3D` with no `RigidBody3D`, or with a static one. Triggers, dynamic and
kinematic bodies, characters, disabled colliders (`enabled: false`) and colliders with `navObstacle` or `navWalkable` are left out of the bake. The bake runs by itself when the
scene loads and again whenever a static collider inside the box changes (`autoBake`, on by default); `nav.bake` does it on
demand.

| Field | Meaning |
|---|---|
| `size` | Bounds of the baked box, meters. Keep it as small as the level: the cost grows with `size.x * size.z / cellSize^2` (limit 4 million cells). |
| `cellSize` | Width of a grid cell (0.25 m). Smaller = finer paths through narrow gaps, slower bake. |
| `cellHeight` | Vertical resolution (0.05 m). |
| `agentRadius` | Walkable cells keep at least this far from walls and drops (0.3 m). |
| `agentHeight` | Ground with less free space above it is not walkable (1.8 m). |
| `stepHeight` | Neighbouring cells connect when their surfaces differ by at most this (0.4 m). |
| `maxSlope` | Surfaces steeper than this many degrees are not walkable (45). |
| `autoBake`, `enabled` | Rebake by itself / switch the mesh off. |
| `walkableCells`, `regions` | Read-only results of the last bake. |

How it works: a 2.5D grid. Every cell column holds the walkable surfaces in it (a bridge and the road under it are two).
A surface is kept when it is not steeper than `maxSlope`, has `agentHeight` of room above and is `agentRadius` from a wall
or a drop. Neighbours (8 directions, no cutting corners) connect when they differ by at most `stepHeight`. Paths keep
`agentRadius` from walls to within about half a cell.

## 2. Find a path

Scripts:

```js
import { Behaviour, nav, world } from "factoria";
export default class Guard extends Behaviour {
  onFixedUpdate(dt) {
    const p = nav.findPath(this.entity.position, world.find("player").position, { radius: 0.3 });
    if (!p.found) return;                 // p.reason / p.message / p.hint say why
    const next = p.points[1] ?? p.points[0];   // points[0] is where we stand; walk straight to the next corner
    // ... move towards `next` (physics.moveCharacter, or set the position)
  }
}
```

Commands (agents, tools): `nav.find_path {"from":[0,0,0],"to":[10,0,5],"radius":0.3}`, `nav.bake {"mesh":"navmesh"}` and
`nav.info`.

Result: `{found:true, points:[[x,y,z],...], links?, length, complete, from, to, mesh}`. The points are few corners on the ground
(A* with deterministic tie-breaking, then string pulling); walking straight from one to the next stays on walkable cells.
`from`/`to` are the feet of the agent.

A goal that cannot be reached (a walled-in room, an island, a passage a moving obstacle closes) is answered without
searching the whole map: the grid keeps the connected component of every walkable span (over steps, links, walkable bodies
and the current obstacles), and a query between two components fails at once. The labels are computed the first time a
search fails after a change, and again only when something changed since (an obstacle or walkable body moved, a link was
set); while they are out of date every query runs A* as usual. The result is the same either way, `closest` included.

When there is no route the result is `found:false` and teaches (it is a result, not an exception):

- `start_off_mesh` / `goal_off_mesh`: the point is not on walkable ground. A point within `snap` meters (default
  `agentRadius` + 2 cells) of walkable ground is moved onto it; otherwise `nearest` and `nearestDistance` say where the
  nearest walkable point is, and `message` says if the point is outside the box.
- `disconnected`: the two are in different walkable areas (a wall, a drop, a step above `stepHeight`, a slope above
  `maxSlope`, a gap narrower than `2 * agentRadius`), a moving obstacle blocks the way right now, a moving platform
  (`navWalkable`) is away, or the only link is one-way. Pass
  `{closest: true}` to walk to the reachable point nearest the goal instead (`complete:false`).

`radius` larger than the `agentRadius` the mesh was baked for is an **error** (not a result): a wider agent would be stuck
in cells that were only cleared for a thinner one. Bake for the bigger agent: add a second `NavMesh3D` (same size and
position) with the larger `agentRadius` and pass its id as `mesh`. With several meshes the query uses the first enabled one
that contains `from` and is wide enough.

### Many paths at once

A crowd, a flock of guards or an AI planner that needs dozens of routes in one frame asks for them in one call:
`nav.findPaths(queries, opts)` (command `nav.find_paths {"queries":[{"from":[0,0,0],"to":[10,0,5]},...],"radius":0.3}`).
Each query is `{from, to, radius?, snap?, closest?, mesh?}`; the options in `opts` (or at the top level of the command) are the
defaults of every query. The result has one entry per query **in the order you asked**, each exactly what `nav.findPath`
gives for that query, and it is the same whatever `runtime.jobThreads` is (inline included): with 8 or more queries the
searches run on the job threads (4 queries to a piece, a search never shares data with another), fewer run in order on the
calling thread, because a job costs more than a short search. A query that cannot be answered (no baked NavMesh3D, an unknown
`mesh`, a `radius` bigger than the mesh was baked for) fails the whole call with its number (`query 13 of 20`) before any search
runs; a wrong argument names its JSON pointer (`/queries/3/from`). At most 10000 queries per call.

`nav.findTilePaths(map, queries, opts)` (command `nav.find_tile_paths`) is the same for tile grids: one map, many `{from, to}`
cells; the map is converted once (a grid from `nav.createGrid` is used as it is) and the result is a list of what
`findTilePath` returns, in request order.

## 3. Moving obstacles

A gate, a crate or a door that moves must not be baked into the ground. Mark its collider `navObstacle: true`: it is left
out of the static bake and blocks the cells it covers (plus `agentRadius`) each time it moves. Only the cells it left and
entered are re-marked, so it is cheap per frame. A closed gate then gives `disconnected` and an open one a path.

## 4. Off-mesh links: jumps, climbs and drops

Walkable cells never join two places that are a gap, a wall or a high ledge apart. A `NavLink3D` does: put it on an entity
at the place where the jump or climb starts, and set `end` to the world position where it ends.

```json
{"id":"jump_gap","components":{"Transform":{"position":[-5,0,0]},"NavLink3D":{"end":[5,0,0],"bidirectional":true,"cost":2}}}
```

| Field | Meaning |
|---|---|
| (entity position) | Where the link starts, in world space. |
| `end` | Where it ends, in world space. |
| `bidirectional` | `true` (default): usable both ways. `false`: only from the entity to `end` (a drop, a jump you cannot climb back). |
| `cost` | Extra path length in meters on top of the straight distance. Raise it so paths prefer walking when that is not much longer. |

Both ends are moved onto the nearest walkable cell (within `agentRadius` + 2 cells horizontally, about `stepHeight` up and
`agentHeight` down); a link with an end off the mesh is ignored and `nav.info` lists it with `connected: false`. Links are
resolved again by themselves when the entity moves, `end` changes or the entity is deactivated, with no rebake. The areas
a link joins count as one in `regions`, even when the link is one-way.

`nav.findPath` may take a link, and the result says where: `links: [{point, entity}]` (absent when the path takes none).
`points[point]` is where the link starts and `points[point + 1]` where it ends; walk to the first, then jump, climb or
teleport to the second yourself (the path does not draw the jump), and keep following the path from there:

```js
const p = nav.findPath(this.entity.position, goal);
const link = p.links?.find((l) => l.point === 0);   // the next step is a link
if (link) this.startJump(p.points[1]);              // play the jump to points[1]
```

A path is never straightened across a link: the corners before and after it are kept.

## 5. Walkable moving bodies

A rope-bridge plank, a seesaw, a lift or a moving platform is not static ground, but a character walks on it. Mark its
collider `navWalkable: true` (on a kinematic body, or a body held by a joint). It is left out of the static bake like
`navObstacle`, and instead:

- its **top surface** is added to the mesh as walkable cells wherever the body is now (surfaces steeper than `maxSlope`
  are not walkable);
- each time it moves, only the cells it left and entered are re-marked, and the erosion near them is redone, so a
  body that is at rest costs nothing and a moving one costs in proportion to the cells it touches;
- the cells join the ground and each other within `stepHeight`, and keep `agentRadius` from the edge of the body, so a
  plank must be about three cells wide (0.75 m with the defaults) to be walkable;
- the static ground under the body is blocked while it is there.

A platform that docks against two cliffs gives a path across; when it is away `nav.findPath` answers `disconnected`
(`message` mentions `navWalkable`). A lift, a bridge or a seesaw therefore needs no special code: query again when the
character may have to cross. `Collider3D.navWalkable` wins over `navObstacle` when both are set.

## 6. Checking the result

- `nav.info` lists each mesh with its bounds, bake state, stats, whether the colliders changed since the last bake
  (`staleSinceBake`, with `autoBake` off), its `links` (entity, ends, `connected`) and its `walkableBodies`.
- `nav.bake` returns `{mesh, cellsX, cellsZ, cells, spans, walkableCells, regions, obstacles, links, walkableBodies}`.
  There is no timing in it: two bakes of the same level give the same numbers, the same cells and the same paths on
  every run and machine. `regions` is the number of separate walkable areas (links count, walkable bodies do not, since
  they move); a level you expect to be connected with `regions` > 1 has a gap.
- Editor: **Window > Show navmesh** draws the walkable cells over the 3D viewport (green; red where a moving obstacle
  blocks; blue on a walkable moving body) and the off-mesh links as yellow lines (an arrowhead on a one-way one; grey when
  an end is off the mesh). Cells missing next to walls are the `agentRadius` margin.

## 7. Tile paths (2D grids)

`nav.findTilePath(map, from, to, opts)` is A* over the cells of a `Tilemap` (or of your own grid), for top-down and
platformer maps where the 3D NavMesh does not apply. It needs no bake: it reads the tiles at the moment of the call, so a
tile written with `entity.tilemap.setTile` is part of the next search. For a Tilemap of 1024 cells or more the engine keeps
the cost grid it built (the last few maps, 4 Mi cells in all) and updates only the cells written since the previous query,
so a query after a `setTile` does not read the whole map again; a write that does not go through `setTile` (a whole `tiles`
array, a copied Tilemap) makes the next query read the map again. The answer is the same either way.

```js
import { Behaviour, nav, world } from "factoria";
export default class Rat extends Behaviour {
  onStart() { this.ground = world.find("ground"); }
  chase(from, to) {                      // cells: { col, row } or [col, row], 0-based, row 0 = the TOP row
    const p = nav.findTilePath(this.ground, from, to, { diagonals: true, costs: { 7: 5, 9: Infinity } });
    if (!p.found) return null;           // p.reason / p.message / p.hint say why
    return p.points[1] ?? p.points[0];   // the world position of the next cell centre; points[0] is the start cell
  }
}
```

- `map`: an entity with a `Tilemap` (or its id), or a grid `{width, height, cost, origin?, cellSize?}`. For a grid, `cost` is
  a flat array of `width * height` numbers, row-major, row 0 = top: the cost of ENTERING that cell (1 = a normal step, 0 or more).
  `Infinity`, a negative number, `null` or `undefined` blocks it. Use a grid when the real map is not a Tilemap (the Tilemap
  is only the drawn copy of a map the game keeps in its own arrays).
- A Tilemap: tiles listed in `solidTiles` block, every other cell (empty ones too) costs 1. A tile with `tileShapes` (partial collision) is not read as a shape here: it blocks only if it is also in `solidTiles`, then as a whole cell. `opts.costs` changes that per tile
  index (flip flags ignored): `{7: 5}` makes tile 7 cost 5, `{9: Infinity}` blocks tile 9, `{3: 1}` makes a solid tile 3
  walkable, key `-1` is for empty cells. There is deliberately no per-cell JS callback (it would call the script engine for
  every cell and the `nav.find_tile_path` command could not take one): put the rules in `costs` or build the grid with them.
  For a changing rule, build the `cost` array yourself.
- 4-way by default. `diagonals: true` allows 8-way: a diagonal step costs sqrt(2) times the cell it enters and never cuts a
  corner: both cells it passes between (the two orthogonal neighbours) must be open.
- The start cell is always allowed. A blocked goal answers `goal_blocked` unless `allowBlockedGoal: true` (the path then
  ends ON it, entering at cost 1: chase something that stands on a wall) or `closest: true`.
- `closest: true`: when the goal cannot be reached, the result is the path to the reachable cell nearest the goal (straight
  distance), `found: true, complete: false` (a path of just the start cell when the start is already the nearest).
- `maxNodes` (default 100000) bounds the cells the search expands; past it the result is `too_far`.
- Result: `{found, complete, cells: [{col, row}], points: [Vec2], cost, length}`. `cells` are the path including start and end.
  `points` are the cell centres in the WORLD (the Tilemap entity's position, rotation and scale applied; the map's top-left
  corner is the entity's position, +Y up, as in the Tilemap docs; on an `isometric` Tilemap they are the centres of the diamonds,
  `tilemap.cellToWorld`). For a grid, a centre is `origin + ((col + 0.5) * cellW,
  -(row + 0.5) * cellH)` with `origin` default (0, 0) and `cellSize` default 1. `cost` sums the entering costs; `length` is
  the distance along the cell centres in the map's own units (`tileSize` for a Tilemap, `cellSize` for a grid, before the entity's
  scale). On an isometric Tilemap the cells are diamonds, so the length is the straight distance between the centres of the cells
  (a step down a column is `sqrt(tileSize.x^2/4 + groundHeight^2/4)`), and the search still moves between the four neighbours
  of a cell (or eight with `diagonals`).
- No route is a result, not an exception: `found: false` with `reason` (`start_off_map`, `goal_off_map`, `goal_blocked`,
  `blocked`, `too_far`), `message` and `hint`. A map that is not a Tilemap or a grid, or a malformed cell, throws.
- Deterministic: the open list breaks ties by (f, h, cell index), so the same map and query give the same path on every run. The costs are summed in fixed point (units of 2^-20, a diagonal step rounded once), not in floats: two routes of equal cost are told apart the same way on every compiler and CPU, and `cost` is that sum converted back (so 0.1 entered ten times reports 1.000004, within the rounding of one unit per step).
- Costs and `Infinity`: scripts and the command turn `Infinity`, a negative number, `null` and NaN into a blocked cell before the search. Engine code that fills a `NavTileGrid` itself (the level generator's reachability check does) can pass a cost of +infinity: that cell is not blocked, it can be entered at an infinite price, so a finite way round is always preferred and a path that has to cross it reports the cost infinity. A single cost above 2^30 counts as 2^30 and sums saturate, so no length of map overflows.
- `nav.tileVersion(tilemap)` is a counter that goes up whenever the tiles of that Tilemap change, to tell that a path you
  kept is stale: `setTile` / `tilemap.set_tile`, autotile painting (`paintTerrain`, `eraseTerrain`, `retile` / `tilemap.paint_terrain`,
  `tilemap.retile`, which also re-tile the cells around the painted ones), and any write that replaces `tiles` (a script assigning `tilemap.tiles`,
  `scene.set_component`, an editor edit). A call hashes the tiles once, so ask when you need a decision,
  not for every cell; the count starts at 0 on every scene load. For your own grid, keep your own counter.

### Reusable grids and flow fields

Every `nav.findTilePath` call with a `{width, height, cost}` array converts the whole array and sweeps it for its cheapest
cell, so a short route costs as much as the size of the map. A script that asks hundreds of times on one map keeps the grid
natively instead:

```js
import { nav } from "factoria";
const grid = nav.createGrid({ width: 60, height: 60, cost: roads.map((r) => (r ? 1 : Infinity)) });
grid.setCost(3, 4, 1);                              // a road was built: one cell changes, nothing is converted again
const p = nav.findTilePath(grid, [0, 0], [9, 4]);   // the same result as with the array, without the conversion
const field = nav.flowField(grid, [{ col: 9, row: 4 }, [20, 7]]);   // one search for every walker heading there
const next = field.stepToward(col, row);            // { col, row } of the next cell, or null: O(1)
```

- `nav.createGrid({ width, height, cost?, origin?, cellSize? })`: `cost` as for the array form (default: every cell costs 1).
  The grid lives in the engine and is freed when the script drops it (garbage collection); there is nothing to release. `grid.width`, `grid.height`,
  `grid.version` (counts changes), `grid.setCost(col, row, cost)`, `grid.getCost(col, row)` (Infinity when blocked),
  `grid.setCosts(array)` (all at once) and `grid.findPath(from, to, opts)` (= `nav.findTilePath(grid, ...)`). A cell outside
  the grid throws. Infinity, a negative number or null blocks a cell.
- `nav.findTilePath(grid, from, to, opts)` takes the grid as the first argument, with the options and the result of the
  array form (`diagonals`, `closest`, `maxNodes`, ...; `costs` is for Tilemaps only). It gives exactly the cells the array
  form gives for the same costs. The array form stays as it was.
- `nav.flowField(grid, goals, { diagonals })`: `goals` is a cell or a list of cells. The field is the cost of the cheapest
  route from every cell to the nearest goal, with the rules of `findTilePath` (entering a cell costs its cost; with
  `diagonals` a diagonal costs sqrt(2) times that and never cuts a corner). A blocked goal cell is entered at cost 1, like
  `allowBlockedGoal`. Nothing is searched until the first question; the search is one pass over the grid.
  - `field.stepToward(col, row)` is the neighbour to walk to: `{ col, row }`, or `null` at a goal, where no goal can be
    reached, or outside the grid. Among equally cheap neighbours it picks east, south, west, north, then the diagonals.
  - `field.distance(col, row)` is the cost to the nearest goal (0 at a goal), Infinity where none can be reached.
  - `field.pathFrom(col, row)` is the whole way, the cell and the goal included (what repeated `stepToward` gives); empty when
    no goal can be reached.
  - A field reads the grid it was made on. When `setCost` has changed the grid since, the next question rebuilds the field
    from its goals (`field.rebuilds` counts the searches), so a field kept across road changes is always right, and costs one
    pass over the grid after each change.
- Use the array form for a one-off question, `nav.findTilePath(grid, ...)` for many different starts and goals on one map, and a
  flow field when many walkers head for the same few goals: it is one search however many walkers there are, and every step
  after that is a lookup. PERFORMANCE.md ("Path finding on tile maps") has the measured costs.
- A Tilemap is not copied into a grid (its tiles change under `setTile`): pass the Tilemap to `findTilePath`, or build the
  `cost` array from the tiles you care about.

Command: `nav.flow_field {"grid":{...},"goals":[[9,4]],"from":[0,0]}` (or `"tilemap"`) is the stateless form of a flow field:
it returns `distance` for every cell (row-major, `null` where no goal can be reached) and, with `from`, `reachable`, `cost`,
`next` and `path`. Commands keep nothing between calls, so a grid kept natively is for scripts.

Command (agents, tools): `nav.find_tile_path {"tilemap":"ground","from":[0,1],"to":[3,1],"diagonals":true,"costs":{"7":5,"9":null}}`
or `{"grid":{"width":3,"height":2,"cost":[1,1,null,1,1,1]},"from":[0,0],"to":[2,1]}`; the result is the same object with
`cells` as `[col, row]` pairs and `points` as `[x, y]`, and `null` (not `Infinity`) blocks.

## 8. Limits of the 3D NavMesh

- The bake sees colliders, not meshes: a floor without a `Collider3D` is not ground. Triangle-mesh colliders work
  (static only), including multi-level ones.
- Dynamic bodies (crates you push) are not in the bake: use `navObstacle` for the ones that matter.
- A link is a straight hop between two cells; the path does not animate it, and a link end on a walkable moving body is
  not supported (ends are found on the baked ground).
- A walkable body has no ceiling check (a platform under a low roof is walkable), and a `navObstacle` that sits on one is
  blocked only after the obstacle itself moves.
- Characters are not steered around each other; `nav.findPath` is a route, avoiding other agents is up to the game.
- The API is independent of the grid: a polygon mesh can replace it later without changing scripts.

## 9. Crowds

A `Crowd` component describes thousands of walkers that share one skinned model: the `model`, the `clips` they play (`idle`, `walk`,
`run`), how many to start with (`count`, at most 100000, inside `spawnArea`), where they walk (`goal` or the list `goals`), the area
of their grid (`bounds`, `cellSize`), their speed, size and avoidance (`speed`, `maxSpeed`, `radius`, `avoidance`, `neighbourRadius`,
`maxNeighbours`) and a `seed` and `tint` for variety. The agents are not entities and are not saved with the scene: only this
configuration is. The crowd system moves them every fixed step (it needs the 3D mesh feature: the small player profile has none and
does not move crowds), the renderer draws them (docs/animation/ANIMATION_3D.md, "Many characters of one model").

```json
{ "id": "plaza", "components": {
    "Transform": { "position": [0, 0, 0] },
    "Crowd": { "model": "models/citizen.glb", "clips": { "idle": "Idle", "walk": "Walk", "run": "Run" },
               "count": 2000, "spawnArea": { "min": [-40, 0, -40], "max": [-20, 0, 40] },
               "goals": [[35, 0, -30], [35, 0, 30]],
               "bounds": { "min": [-50, 0, -50], "max": [50, 0, 50] }, "cellSize": 0.5, "seed": 42, "tint": 0.5 } } }
```

### What a step does

1. **Spawn.** The first step starts the crowd: `count` agents (at most the preset's `maxCrowdAgents`, one warning when fewer fit), each at a
   random place of `spawnArea` (one that a static collider covers is drawn again, up to 8 times; the last try is kept, so a
   `spawnArea` that is all wall spawns agents inside it, and they walk out), with its own animation phase, its own walking speed (0.9 to 1.1 times
   `speed`), its own facing and, with `tint` above 0, its own colour. The random numbers come from `world.rng()` (one draw per spawn)
   mixed with `seed` and the agent's index, so the same scene run twice gives the same agents. An empty `spawnArea` is x and z within 5 m of
   the entity; an empty `bounds` is the spawn area grown by 20 m on x and z. The agents walk on one plane, y = the lowest y of
   `spawnArea` (or the entity's y), and are not pushed by gravity or steps.
2. **Grid.** A navigation grid covers `bounds` in cells of `cellSize` (at most 1048576 cells: a larger area gets wider cells and one
   warning). A cell is blocked when its centre is within `radius` of a **static** collider: a box, sphere or capsule that is enabled, not a
   trigger, not `navWalkable`, with no `RigidBody3D` (or a Static one) and no `CharacterController3D`, whose top is more than 0.3 m above the
   walking plane and whose bottom is less than 2 m above it. Boxes turned about the vertical axis are exact; a tilted box blocks its
   bounding rectangle. **Convex and mesh colliders and heightfields are not obstacles** (one warning names the first): put a box collider on
   the walls of a building. The grid is built again when a static collider or
   a geometry field changes, never otherwise. One flow field per goal (`goal`, or each of up to 32 `goals`, as many as the cells
   of flow fields, 16 Mi cells in all, allow) says, from each cell, which neighbour is the next step to the goal; agent number i walks to goal `i % goals`. A goal
   outside the grid is its nearest cell; a goal the agents cannot reach leaves them where they are.
3. **Steering.** Each agent aims at the middle of the next two cells of its flow field (the exact goal at the end), at its own walking
   speed, slowing down near the goal. `AvoidanceSolver` (`fa/physics/avoidance.h`) changes that velocity by the others near it: every agent
   within `neighbourRadius`, the nearest `maxNeighbours` of them (ties by index), pushes it away while they overlap, and pushes it aside
   when the two would pass closer than their radii within two seconds (it steps to its own left when they meet head on). `avoidance`
   (0 to 1) is how much of that push is added to the preferred velocity: 0 makes the agents ignore each other. The velocity then changes by at
   most 8 m/s per second, the agent moves, slides along a wall (never into a blocked cell) and stays inside `bounds`, and overlapping agents
   are pushed apart once more. The method is a deterministic separation plus closest-approach prediction, not ORCA: it has no linear
   programme whose result depends on float rounding, so an arm64 and an x86 build agree.
4. **Presentation.** The facing turns toward the velocity (at most 12 rad/s). The clip is `idle` below a tenth of `speed`, `run` above the
   middle of `speed` and `maxSpeed`, `walk` between; the phase (0 to 1 of the clip) advances at the rate the speed asks for, using the length of
   the clips that the model has (one second when it cannot be read: one warning).
   An agent that wants to move and has not for two seconds is *stuck*; one that is stuck within four arrival radii of its goal counts as arrived.

An agent that reaches its goal (within half of the larger of `cellSize` and twice its `radius`) stops; one pushed past three times that distance walks back. The speed of the walk (`speed`, 1.4 m/s) and of the run
(`maxSpeed`, 3 m/s) are the ones of the clips. A step longer than 0.1 s of game time counts as 0.1 s, so a stall never throws the agents.

### Tiers: how an agent is drawn

The system tells the renderer how to draw each agent from its distance to the first rendering camera (a perspective camera; with none, or an
orthographic one, every agent is `full`) and the graphics preset (`QualityLimits`, docs/performance/PERFORMANCE_BUDGETS.md, "Crowds and
animation rates"):

| tier | when | drawn as |
|------|------|----------|
| `full` (0) | closer than `animationFullRateDistance` | its own skinned pose |
| `baked` (1) | closer than `animatedImpostorDistance` (or the Crowd has no `impostor`) | a frame of a baked clip |
| `impostor` (2) | farther | a card of the animated impostor atlas |
| `culled` (3) | outside the view cone (widened by 2 m for the agent's size) or past the camera's far plane | not drawn |

When all the crowds together have more drawn agents than `maxCrowdAgents`, the farthest are culled. `Crowd.count`, `crowd.spawn` and the number
of agents of one crowd stop at `maxCrowdAgents` too. The tier is presentation: it is not in the state hash, so a replay on another preset
moves the same agents as long as `Crowd.count` fits the caps of both presets; with a lower `maxCrowdAgents` fewer agents spawn and the
crowd moves differently. `crowd.budget` says what a scene's crowds cost on each preset.

### Commands and scripts

| command | what it does |
|---------|--------------|
| `crowd.spawn {entity, count?, area?}` | add agents (at the spawn area, or the box `area`); result `{spawned, total, capped, cap}` |
| `crowd.clear {entity}` | remove every agent (they are not spawned again until `count` changes) |
| `crowd.set_goal {entity, goal \| goals, run?}` | send the crowd somewhere (writes `Crowd.goal`/`goals`); `run: true` runs at `maxSpeed` |
| `crowd.info {entity}` | agents per tier, mean speed, stuck agents, goals and the grid `{columns, rows, cellSize, blocked}` |

A script calls them through the command bridge, the same for every crowd command:

```js
// An alarm: everybody runs to the exit at the east end.
fa.call("crowd.set_goal", { entity: "plaza", goal: [60, 0, 0], run: true });
const info = fa.call("crowd.info", { entity: "plaza" });
console.log("agents " + info.agents + ", stuck " + info.stuck);
```

`crowd.info` is the way to read the crowd from a script; a script cannot hand the crowd its own grid in this version (the grid comes from the
static colliders). Changing `Crowd.count` in the inspector or with `scene.set_component` while the game runs removes the agents and spawns the
new number.

### Determinism, saving and limits

- Agents are in `game.state_hash` (position, velocity, facing, phase, clip, tint, walking speed, stuck time and arrival of each, in slot
  order). A copy of the Crowd struct made in C++ keeps its agents with those; what it loses is the grid and flow fields (rebuilt from the scene), the
  `run` of `crowd.set_goal` (the copy walks) and the count of spawn calls. An entity duplicated in the editor or a prefab instanced goes
  through JSON, which holds the configuration only (the agents are not serialized), so that copy starts its own crowd from `count`. The same scene, steps and inputs
  give the same hash on every platform: the work order is fixed (crowds by entity, agents by index, neighbours by distance then index), the
  trigonometry is `fa::det`, and the build does not fuse multiply-adds.
- The agents are not saved. A scene that loads (also `scene.reload`) starts its crowds again from `count`,
  `seed` and `world.rng()`: two loads of the same scene give the same agents, not the positions the first run had reached.
- Costs: the work per agent is a count of the agents in the nine avoidance cells around it (a cell is `neighbourRadius` wide), never all
  pairs. Every step the system walks the static colliders to notice a change; the grid itself is rebuilt only when one changed.
- Not in this version: slopes and stairs (the plane is flat), convex and mesh colliders as obstacles, avoidance between agents of different
  crowds (each crowd avoids itself), a navigation grid handed in by a script.
