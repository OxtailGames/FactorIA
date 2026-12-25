# Mixed reality: the real world in a headset

A game in a headset can show the player's surroundings behind and inside its scene, and know what is in the room. Everything here has been tested only
with the simulated runtime of the engine's tests and with `xr.simulate`: no headset and no headset browser has run it.
Headsets in general: [XR.md](XR.md). How it is built: design/XR.md, "Seeing through" (repository only,
not in the binary).

## Passthrough

```json
{"id": "player", "components": {"Transform": {}, "XROrigin": {"background": "passthrough"}}}
```

`XROrigin.background` is `"scene"` (the default) or `"passthrough"`. With `"passthrough"` the sky and the scene's
background are not drawn: what no mesh, particle or other thing covers is the real world. Glass, particles, fog, bloom,
tonemapping and multisample antialiasing keep their coverage, so they blend with the real world as they would with a background. A
glow (bloom, an additive particle) over empty space shows over the real world as light. A colour grade that lifts black
veils the real world the same way, and auto exposure counts what nothing covers as black.

Glass (`MeshRenderer.transmission`) and `Water` refract the scene behind them; where nothing of the scene is behind,
the real world shows through them, unbent and untinted, and only their reflections and their own colour cover it. With
ray traced translucency on, an eye that sees the real world refracts on screen instead. A `Water` with nothing under it
is as deep as it gets and covers the real world; over a real floor give it a `RealSurface` to be shallow on.

The eyes need a picture with an alpha. A GPU that cannot render to RGBA16F draws a linear scene in 8 bits while the
real world shows, instead of its usual format without alpha.

Eyes that see the real world are not drawn with temporal antialiasing (`PostProcess.temporalAAEnabled`): its history
would resolve the colour but not the coverage, and edges would fringe. Use `"xr": {"msaa"}` there.

A multiplicative material or particle has nothing to multiply where only the real world is: it has no effect there.

### A hole, and shadows on the real floor

`RealSurface` on an entity with a `MeshRenderer` says that the mesh is not there to be seen:

| `show` | What the eyes get where the mesh is |
|---|---|
| `"hole"` (default) | the real world, hiding the scene behind it: a portal, a window onto the room, the player's desk |
| `"shadows"` | the real world, darkened where the directional light's shadows fall: a floor under virtual furniture |

`shadowStrength` (0 to 1, default 0.6) is how dark a full shadow is. Shadows need a directional `Light` with
`castShadows`. A `RealSurface` opens the real world even with the background `"scene"`. Terrain, impostors and skinned
meshes ignore it.

### Where the headset cannot show the real world

The game is drawn as if nothing had been asked: the sky is there and a `RealSurface` is the ordinary mesh it is, so give
it a material that reads well then.
`xr.info` also says whether it is on and how (`method`: the runtime's alpha blending, its passthrough layer, or the
additive display of clear glasses).

| System | How the real world is shown | Tried |
|---|---|---|
| Windows, Linux (OpenXR) | the runtime's `ALPHA_BLEND` mode, else `XR_FB_passthrough`, else `ADDITIVE` on clear glasses | simulated runtime only |
| Android headsets (OpenXR) | the same | simulated runtime only |
| Web | an `immersive-ar` session: `"export": {"web": {"xr": {"mode": "ar"}}}` | fake browser only |
| macOS | no headset runtime; `xr.simulate` | |
| Apple Vision Pro | a mixed immersive space (`export.visionos.immersion` `"mixed"`): the system composites the picture over the room by what it covers. In `"full"` there is none | compiled, never run |

A Quest export declares Meta's passthrough feature as not required, so the headset lets the game ask for it.

An additive display (see-through glass) cannot darken: black is transparent there and shadows do not show.

### Testing without a headset

`xr.simulate {"realWorld": ...}` says what the simulated headset has around it: `"pattern"` (default: squares of two
colours), a colour (`"#406080"`), the project path of a picture, or `"none"` for a headset that cannot show the real
world. A picture that is not in the project is refused. The window shows the left eye over it; `game.screenshot {"eye": "left"}` keeps the alpha, with the colour
premultiplied, so a test can check which pixels the scene covers.

## Real things in front of virtual ones

Where the device measures how far its surroundings are, a real table, person or door frame that is nearer than a
virtual thing hides it, pixel by pixel:

```json
{"id": "player", "components": {"Transform": {}, "XROrigin": {"background": "passthrough"}}}
```

with `"xr": {"depth": true}` in `factoria.json`, which asks a headset or browser for the depth. It is on by default in
mixed reality (`XROrigin.realOcclusion`; `false` turns it off) and does nothing over a `"scene"` background.

- What is hidden: everything in the world, glass, particles and sprites included, in colour and in coverage, so the
  real thing shows in its place. What is not part of the world stays: screen-space UI, the HUD and debug lines. A camera
  that is not an eye (a `CameraView`, a render target) sees the scene whole.
- The edge is soft, over the width of one measured sample. Glass, particles and sprites have no soft edge: they are cut
  along the outer side of it. Where nothing was measured, nothing is hidden.
- A real thing must be 3 cm and 1.5 % of its distance nearer than a virtual one, so that what stands on a real table
  is not eaten by the noise of the measure.
- The depth is measured from its own place with its own angles; each pixel of an eye looks up where it falls there.
- The player's own hands hide things too. `XROrigin.realOcclusionHands: false` cuts them out of the measured depth, for
  a game that draws hands or tools in their place. Not every device can: a browser's depth and the simulated one are cut
  by the engine, a headset's only where its runtime cuts them (`xr.info` `environmentDepth.handsCanBeLeftOut`); elsewhere
  the hands go on hiding.
- Without a depth (the device has none, the player said no, or `"depth"` is off) only the `RealSurface`s of the scene
  hide things, the room's among them ("The room", below).

| Where the game runs | The depth |
|---|---|
| OpenXR headset with `XR_META_environment_depth`, on Vulkan, OpenGL or OpenGL ES | the headset's |
| The same on Direct3D 11 or 12 | not read: the room's surfaces hide instead |
| OpenXR headset without that extension (Android XR's own depth included) | not read |
| Headset browser with WebXR depth sensing, where it gives the depth to the CPU | the browser's; one that gives it only to the GPU is not read |
| Apple Vision Pro | none: how the player's own hands show over the picture is the system's, and the room's surfaces hide |
| No headset (`xr.simulate`) | what you say |

All of this is tested only with the simulated runtime, a fake browser and images the tests make themselves: no headset's
or browser's depth has been seen. On Quest the depth is behind the permission of the room ("Permissions", below).
`xr.info` says `environmentDepth` `{available, on, handsCanBeLeftOut, size}`, and `render.supports` has the row `environmentDepth`.

```json
{"depth": {"meters": 3, "boxes": [{"at": [0, 0.5, 1, 1], "meters": 1}]}}
```

is `xr.simulate` measuring a wall 3 m away and something 1 m away over the lower half of the picture. `offset` moves the
cameras of the depth from the eyes, `size` is its resolution, `false` takes it away.

## The room's light

`XROrigin.lightEstimation: true` lights the virtual things as the player's room is lit, where that is estimated:

- the estimate's ambient colour takes the place of `SceneSettings.ambientLight`;
- its main direction, colour and strength take the place of the scene's directional light that casts the shadows (else
  its brightest one, and a scene with none gets one that casts no shadow), so the shadows turn with it. The other
  lights stay;
- where the room has no direction brighter than the rest, that light goes dark and the ambient colour lights alone;
- changes come in smoothly, two thirds of the way in 0.4 s. When the estimate is lost or the option is off, the scene's
  own light comes back the same way.

It is a way of drawing the eyes' pictures: nothing of the scene changes, a script reads the scene's own values, and
cameras that are not eyes are lit by the scene. It needs `"background": "passthrough"`. The estimate is one colour of
ambient light, not light from each side.

| Where the game runs | The estimate |
|---|---|
| Headset browser with WebXR light estimation (`factoria.json "xr": {"light": true}`) | the browser's |
| OpenXR headset | none: the scene's own light |
| Apple Vision Pro (`"xr": {"light": true}`) | ARKit's environment light, read from the cube map it gives; never run |
| No headset (`xr.simulate`) | what you say |

Tested only with the simulated runtime and a fake browser. `xr.info` says `lightEstimation` `{available, on}`, with the
values in use while on, and `render.supports` has the row `lightEstimation`.

```json
{"light": {"ambient": [0.3, 0.25, 0.2], "direction": [1, 1, 0], "color": [1, 0.8, 0.6], "intensity": 1.5}}
```

is `xr.simulate` giving a warm lamp on the right: linear colours, `direction` points to the light, `false` takes it
away.

## The room

A headset that knows the player's room tells the game what is in it: the floor, the walls, a table. The game asks for it
with `RealRoom` on the `XROrigin`, and each piece becomes an entity under the origin, in place in the world:

```json
{"id": "player", "components": {"Transform": {}, "XROrigin": {"background": "passthrough"}, "RealRoom": {}}}
```

Set `"xr": {"room": true}` in `factoria.json` for a game that uses the room: a browser is asked for it only then.
A headset is asked when the game first uses the room, not at the start of the game: an enabled `RealRoom`,
`game.xr.room()` or a listener of a `room*` event. The simulated headset (`xr.simulate`) does the same.

| Where the game runs | What the room holds |
|---|---|
| OpenXR headset with `XR_EXT_plane_detection` | floor, ceiling, walls and table tops (a "platform" is a `table`), with their outlines; asked again about once a second |
| Headset browser with WebXR plane or mesh detection | planes and scanned meshes, with the labels the browser gives |
| Apple Vision Pro (`"xr": {"room": true}`) | ARKit's planes, with its classification as labels, and scanned meshes; never run |
| `XR_FB_scene`, `XR_EXT_spatial_*` only, or no detection at all | nothing: `game.xr.room()` stays empty |
| No headset (`xr.simulate`) | what you say, below |

These sources are tested only with the simulated runtime and a simulated browser, not on a headset.

**A Quest headset**: the room the player sets up there is described through `XR_FB_scene`, and the engine does not read
it that way yet. It reads a room only through `XR_EXT_plane_detection`; whether a Quest offers that extension has not been
checked on a headset. Where it does not, a Quest game has no room: `"room"` is `"unavailable"`, the player is not asked,
and the permission the export declares for it goes unused.

A piece has an id, a label (`floor`, `ceiling`, `wall`, `table`, `seat`, `bed`, `storage`, `door`, `window`, `screen`,
`lamp`, `plant`, `art`, `mesh` for scanned triangles, `unknown`), a pose whose local +Y is the normal of its surface, a
size and either an outline or a mesh.

### What each piece gets

| `RealRoom` field | Default | What it does |
|---|---|---|
| `colliders` | true | a `Collider3D`: a box under the surface (floors, tables, walls), a box down to the floor (`seat`, `bed`, `storage`), a mesh collider for an outline that is not a rectangle and for a scanned mesh |
| `occluders` | true | while the eyes see the real world, the piece hides what is behind it (`RealSurface`), and floors, tables, seats, beds, storage and meshes receive shadows. Over a virtual background nothing is drawn |
| `navigation` | false | a `NavMesh3D` over the whole room, baked again when the room changes |
| `prefabs` | `{}` | `{"table": "prefabs/table.prefab.json", "*": ...}`: an entity of that prefab at the piece's pose, instead of the default collider and occluder. `"*"` is for the labels not listed |

The entity is called after its label, its id is `room-` and the piece's id, and it has a `RealPiece` component: the
piece's id, label, size and outline. It keeps being the same entity while the headset follows the same thing: a table
that turns out to be larger is that entity, changed. Changes of less than a centimetre or a degree are tracking noise and
change nothing. These entities are the headset's: scene saves, save games and the network leave them out.

`RealPiece` and `RealRoom` are components like any other, so a script can find the pieces with them. Scripts hear of the
room too:

```js
game.on("roomAdded", (piece) => {
    if (piece.label === "table") world.spawnPrefab("prefabs/chessboard.prefab.json", { position: piece.position });
});
```

`roomChanged` and `roomRemoved` are the other two (`piece.entity` is null when the game has no `RealRoom` or the piece is
gone). `game.xr.room()` lists the pieces with their place in the world, and is null when nothing is known of the room.
A session that ends or is lost takes the room with it.

### Recordings, replays and rewind

The room is input, like the head: a recording (`game.record`, `input.record`) holds what changed of it at each frame and
plays with the same result with no headset, and `play.restore` puts back the room of that moment until the next live
frame brings the headset's. So **a recording of a game played with a room holds its geometry**: where the walls and the
furniture are. A scene save and a save game hold none of it, the engine writes none of it to logs, reports or network
messages, and a leaderboard's replay proof is refused for a run that holds a room or anchors (submit with
`{ proof: "limits" }`), so neither is sent.

### A room for the tests

`xr.simulate {"room": ...}` is the simulated headset's room: `"livingRoom"`, `"office"` or `"hall"` (made by hand),
`"none"`, the path of a `.json` file of the project, `{"pieces": [...]}`, or a change of the current one:

```json
{"room": {"set": [{"id": "table", "label": "table", "position": [0, 0.75, -1], "size": [1.2, 0.75, 0.8]}],
          "remove": ["sofa"]}}
```

A piece is `{"id", "label", "position", "rotation", "size", "polygon", "mesh"}`: `size` is width, height and depth,
`polygon` the outline as `[x, z]` pairs around the position, `mesh` `{"vertices": [x, y, z, ...], "indices": [...]}`.
A room holds at most 256 pieces and 262144 mesh vertices.

## Anchors

An anchor is a place of the real room that the headset keeps track of, under a name the game gives it. What stands on an
anchor stays on the same spot of the room when the headset corrects itself, and the headset can keep it for the next time
the game runs.

```json
"xr": {"anchors": true}
```

```js
game.xr.anchors.create("poster", { position: [0, 1.5, -2], rotation: [0, 0, 0] });  // world, degrees
game.on("anchorFound", (a) => game.xr.anchors.save(a.name));                        // keep it for later runs
// next run:
if (!game.xr.anchors.load("poster")) { /* nothing was ever saved under that name */ }
game.on("anchorNotFound", (a) => { /* another room: place it again, or leave it out */ });
```

A request takes effect with the next frames; the answer is an event (and `game.xr.anchors.get(name)`):

| Call | Answer |
|---|---|
| `create(name, {position, rotation?})` | `anchorFound`; an anchor of that name moves there. `anchorFailed` for a new name when there are 64 already |
| `save(name)` | `anchorSaved`, or `anchorFailed` when it is not tracked |
| `load(name)` | returns false when the save data has no such anchor; else `anchorFound` or `anchorNotFound` |
| `remove(name)` | `anchorRemoved`, also when there is no anchor of that name here; the headset and the save data forget it |

Each request is answered, also one that changes nothing: saving again an anchor that has not moved, loading one that is
here already, the same failure a second time. Requests of one kind about one anchor made in the same frame may be
answered once. A `create` or `load` of a name while the headset has not yet answered an earlier one of it replaces that
anchor and abandons what was pending on it: the earlier request gets no answer.

`anchorLost` says the headset does not see where it is (the pose stays the last one), and `anchorFailed` carries `error`.
Events give `{name, entity, error}`; `get(name)` and `list()` give `{name, state, position, rotation, saved, error,
entity}` with the pose in the world and `state` one of `pending`, `tracked`, `lost`, `notFound`, `failed`; `saved()`
lists the names the save data holds. There are at most 64 anchors, names are 1 to 64 bytes.

An entity with `RealAnchor {anchor: "poster"}` takes the anchor's position and rotation while it is tracked and keeps
them while it is not; `RealAnchor.state` says which (`none` while there is no anchor of that name). A `Rigidbody` that is
dynamic moves it as physics says, so give a static or kinematic one, or a child.

The command `xr.anchor {"do": "create"|"save"|"load"|"remove"|"list"}` does the same from outside a script.

The save data holds, under the storage key "xr.anchors", each saved name and what the headset calls that anchor. A new
session starts with no anchors: the game loads the ones it wants. Calling `create`, `save`, `load` (of a saved name) or
`remove` with no headset session is an error, and changes nothing in the save data.

What keeps them:

| Where | Anchors |
|---|---|
| A browser (WebXR) | with its anchors module; keeping them for later runs needs its persistent anchors, which headset browsers have. Without either, the request fails with `anchorFailed` |
| A headset with OpenXR's `XR_FB_spatial_entity`, its storage and its query (Quest) | kept by the headset, also for later runs. Elsewhere the request fails with `anchorFailed` |
| Apple Vision Pro | ARKit's world anchors, kept by the system also for later runs; one not saved is removed when the session ends (if the app is killed first, it stays in the headset and no game can reach it). ARKit does not say that an anchor belongs to another room: one it has not placed 10 s after `load` is `anchorNotFound`, and `anchorFound` follows if it places it later. Never run |
| Simulated headset | all of the above |

Only the simulated headset, a browser made in a test and an OpenXR runtime made for the tests have run this: no real
headset or browser has.

In a test the simulated headset keeps them: it places what it saved at the same spot of its own space, and
`xr.simulate {"anchors": ...}` plays what a real one does later:

```json
{"anchors": {"move": {"poster": {"position": [0.02, 1.5, -2]}}, "lose": ["poster"], "missing": ["lamp"]}}
```

`move` corrects an anchor (in the headset's space), `lose` and `find` take and give back its tracking, and `missing`
names what it cannot load (the player is somewhere else).

## Permissions

The room and the anchors are the player's to give. A game asks for each when it first uses it, not before: the room at
the first enabled `RealRoom`, `game.xr.room()` or `room*` listener, anchors at the first `create`, `load`, `save` or
`remove`. The system's and the
browser's dialogs take no text of the game's, so a game says why in its own UI, in the player's language, and uses the
feature after:

```js
import { Behaviour, game, i18n, ui } from "factoria";
export default class AskForRoom extends Behaviour {
    onStart() {
        ui.caption(i18n.t("permission.room"), 6);  // "We put the game on your table, so we look for it."
        this.after(6, () => this.world.find("player").add("RealRoom"));
        game.on("xrPermission", ({ feature, state }) => {
            if (state === "refused" || state === "unavailable") this.playWithoutTheRoom();
        });
    }
    playWithoutTheRoom() {}
}
```

`game.xr.permission("room")` (or `"anchors"`) says where it stands, and `game.on("xrPermission")` says each change:

| `state` | Meaning |
|---|---|
| `"notAsked"` | the game has not used the feature, or there is no session |
| `"asking"` | the player is being asked; anchor requests wait for the answer |
| `"granted"` | it works |
| `"refused"` | the player or the system said no |
| `"unavailable"` | this headset or browser does not have it |

Refused or unavailable, the feature is off and nothing else happens: `game.xr.room()` is null and no entity of the room
exists, and a request about anchors answers `anchorFailed` with the reason in `error`. A permission given later, in the
system's settings, turns the feature on. `xr.info` lists the states under `permissions`.

| Where | How the player is asked |
|---|---|
| Quest | anchors are granted at install. The room has a dialog (`com.oculus.permission.USE_SCENE`) only where the headset offers a way the engine reads it (above) |
| Android XR | a dialog (`android.permission.SCENE_UNDERSTANDING_COARSE`) for both |
| A headset browser | when the session starts, for what the `xr` settings of `factoria.json` turn on; a "no" is `"unavailable"` |
| Desktop OpenXR | the runtime asks by itself, if it asks at all |
| Apple Vision Pro | the system's dialog for surroundings, at first use. The export writes its text only for `"xr": {"room"}`, `{"anchors"}` or `{"light"}`: without the setting the answer is `"unavailable"` |
| Simulated headset | `xr.simulate {"permissions": {"room": "refused", "anchors": "asking"}}`; `"granted"` at the start |

An Android headset gives no answer to the engine when its dialog closes: `"refused"` is reported when the system says it
has a refusal on record, or after a minute without a yes. An export declares these permissions when `factoria.json` has
`"xr": {"room": true}` or `{"anchors": true}` (on Quest `{"depth": true}` declares the room's too, and the player is
asked when the depth is first wanted); without the setting the app cannot ask. None of the dialogs has been seen
on a headset.

## What recordings and saves contain

A recording of a game with anchors holds, at each change, their names and poses and what the headset calls the saved
ones, and plays with no headset; a rewind puts back that moment's. It holds what the player answered to the permissions
too. A save holds only the names and what the headset calls them (the simulated headset's names include the place). None
of it goes into logs, reports or network messages by the engine's own doing, and a leaderboard's replay proof refuses a
recording that holds anchors or the room.

The room is above, "Recordings, replays and rewind". Neither a recording nor a save holds the depth or the estimated
light. The picture of the real world never
reaches the game: the headset or the browser composes it after the game's frame, so
no screenshot, recording, replay, save or network message holds it.
