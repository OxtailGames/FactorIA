# Headsets (XR)

The engine finds the OpenXR runtime of the machine, runs a headset session in the game's loop, moves the scene's
camera with the player's head, draws the picture of each eye, reads the controllers, the hands and the eyes and, in a
game window on Windows or Linux or in an [Android headset](#android-headsets), hands the pictures to the headset. A web
export does the same in a browser's headset ("On the web"), and a visionOS export over the system's compositor
([Exporting](EXPORTING.md#apple-vision-pro)). Everything below has been run only against the simulated
runtime and the fake browser of the engine's tests: never against a real runtime, and not yet verified on a headset.

## First steps

The player stands at an entity with `XROrigin`; a camera below it is the player's head:

```json
{"format": "factoria.scene/1", "entities": [
  {"id": "player", "components": {"Transform": {}, "XROrigin": {}}, "children": [
    {"id": "head", "components": {"Transform": {}, "Camera": {"projection": "perspective"}}}]},
  {"id": "cube", "components": {"Transform": {"position": [0, 1.2, -2]}, "MeshRenderer": {"mesh": "cube"}}}
]}
```

and `factoria.json` says when the headset starts:

```json
"xr": {"start": "auto", "pauseUnfocused": true}
```

| `start` | What the game does |
|---|---|
| `"off"` (default) | nothing: no library is opened and nothing is allocated. `xr.start {}` starts it later |
| `"auto"` | starts when a runtime with a headset answers; otherwise it is the flat game |
| `"required"` | without a headset the game ends with exit code 1 and the reason in the log; the exported player on Windows, started without a console, also shows it in a message box, and the web player on the page |

`"auto"` and `"required"` act when the game has a window, not in the editor or a headless run: there `xr.start` or
`xr.simulate` turn a headset on.

Metres are the unit: 1 unit of the scene is 1 metre of the player's room. To move, turn or walk the player, move the
`XROrigin` entity; to make a giant or an ant, give it the same scale in x, y and z. Do not move the head camera: the
engine writes the headset's pose into its `Transform` at every step, so scripts, sounds and gameplay read where the
player is looking from `position` and `rotation` as from any entity.

A real headset's picture is drawn from where the head is in that frame, which is a few milliseconds newer than the
camera's `Transform`. What hangs from the camera and the entities with `XRTracked` or `XRHand` are drawn at that same
moment, so they do not trail the view; scripts and sounds read the `Transform` of the step. Writing to the camera or
shaking it does not move what the player sees.

```js
import { game, world } from "factoria";
game.on("xrState", ({ state, previous, closed }) => { /* "focused", "visible", "waiting", "lost", "off" ... */ });
game.on("xrRecentred", () => {});
const head = world.find("head").worldPosition;
```

While the headset is on and its state is not `focused` (its menu is over the game, the player took it off) the game's
time stops, as with `time.scale = 0`; `"pauseUnfocused": false` lets it go on. A session that is `lost` or in `error`
does not hold the time: it is closed after the game has heard of it (`lost`, then `off`), and `xr.start {}` starts
another. `xr.recenter {}` makes where the player stands and looks the centre.

`XROrigin` also says which centre the runtime is asked for (`space`: `floor`, `stage` or `local` for a seated game),
the height of the head over a runtime that knows no floor (`heightWithoutFloor`) and, for the eyes, other clip planes
than the camera's (`nearClip`, `farClip`), and what the eyes show of the interface and of the screen effects (below).
The command
`docs.components {"name": "XROrigin"}` lists every field. A scene with a second `XROrigin`, one with no camera below it, an orthographic head
camera or an uneven scale says so when it loads and in `factoria validate`.

## Two eyes

While a headset (or `xr.simulate`) is on and the scene has an `XROrigin` with a perspective camera below it, the game is
drawn once for each eye, and the window shows the left eye, cut to the window's shape, with the screen-space UI over it.
`game.screenshot {"eye": "left" | "right" | "both"}` takes the eyes' pictures (`.png`; an `.exr` is the head camera's
own flat view, and so is `render.pathtrace`). What one eye needs and the other does not is drawn for both: they have
the same shadows, levels of detail and exposure.

Not on the eyes:

- The screen-space UI and HUD, unless `XROrigin.uiDistance` is above 0: then they are on a flat panel that many metres
  in front of the origin, 1.2 times as wide as it is far. It stays there when the head turns ("The panel" below). UI that stands somewhere
  in the room, and that hands can point at and touch, is a `WorldCanvas` ([UI_WORLD.md](UI_WORLD.md)). A focused
  `TextField` opens the engine's own keyboard there ([UI_WORLD.md](UI_WORLD.md), "Virtual keyboard").
  `ui.check_layout` and `factoria validate` report text and targets too small to read or hit ("Layout checks" there).
- Depth of field, motion blur, film grain, vignette, chromatic aberration, lens distortion, radial blur and sun shafts,
  because the two pictures would not agree. `XROrigin.screenEffects: true` draws them anyway.
- Ray tracing and path tracing, occlusion culling (hierarchical, `Occluder`, portals and areas), upscalers, the display
  screen of `render.screen` and dynamic resolution.
- The other cameras of the scene: only the player's head is drawn, so there is no split screen.

The editor's view of a scene stays the camera's until you press Play.

### The panel

Drawn into the eyes, the `uiDistance` panel is sampled twice: into the eye's picture and again by the headset's
compositor, which blurs small text. `XROrigin.uiLayer: "auto"` (the default) hands it to the OpenXR runtime as a layer
of its own, a quad, which the headset samples once; `"off"` always draws it in the eyes. The layer has the place and
size of the panel in the eyes, and it is over the whole scene: nothing in the world covers the panel either way, and no
screen effect of the eyes changes it.

The alpha of the layer is premultiplied, in linear light: the compositor mixes a translucent part with the scene after
decoding both from sRGB, while the panel drawn in the eyes, like the window, mixes the stored values. Opaque parts look
the same; a translucent one does not: a 50% black background dims the scene less in the layer.

The panel is drawn in the eyes instead, and `xr.info` `uiLayer` says `"drawn": "eyes"` and why, when:

- `uiLayer` is `off`;
- the headset is simulated (`xr.simulate`), or the session takes no images from the engine: there is no compositor;
- an item of the panel reads what is behind it (blend `multiply`, or a 2D effect), which a layer of its own cannot;
- the image of the layer cannot be made, by the engine or by the runtime (a runtime's refusal is remembered until XR
  is restarted).

In a session that sends the layer, `game.screenshot {"eye"}` does not have the panel: it takes the eyes' pictures, and
the panel is not in them. The window shows the screen-space UI over the left eye as ever.

### Depth

With the depth of each eye the headset's compositor can correct a picture that arrives late for the distance of what it
shows, not only for the turn of the head. `"xr": {"depthLayer"}` in `factoria.json` chooses when it gets it, where the
runtime has `XR_KHR_composition_layer_depth`:

- `"auto"` (the default) sends it when the frame draws a depth anyway: for an effect that reads it (ambient occlusion,
  fog, temporal antialiasing and the others of "One pass or two"), deferred shading and the like. It adds two
  full-screen passes for each eye and no geometry pass.
- `"prepass"` draws the depth of the opaque meshes before each eye when nothing else does, with MSAA too: the meshes are
  drawn once more, and the eyes take two passes.
- `"off"` sends none.

In a mixed immersive space of Apple Vision Pro the system places the picture over the room by its depth, so there
`"auto"` draws the depth as `"prepass"` does. What shows the room is the picture's coverage, as everywhere
([XR_MIXED_REALITY.md](XR_MIXED_REALITY.md)), whatever the depth.

What that depth does not hold (translucent materials, sprites, particles, text, the sky, a custom material
that keeps out of the depth prepass) writes none: those pixels carry the depth of the opaque mesh behind them, or of the
far clip plane where there is none. The `uiDistance` panel drawn into the eyes is the exception: where its items cover
more than faintly, the depth is that of the panel. `xr.info` `depthLayer` says `sent` and, when no depth
reaches the headset, `why`; `render.supports` `xrDepthLayer` says whether the backend can. Without the extension in the
runtime nothing is made or drawn for it.

### One pass or two

`"xr": {"stereo"}` in `factoria.json` chooses how the two eyes are drawn:

- `"auto"` (the default) draws both in one pass wherever it can: the meshes of both eyes go in the same draw calls, so
  the CPU has less to record. It does not make the GPU faster: a game whose frame time the GPU sets can compare the two.
- `"onePass"` asks for the same.
- `"twoPass"` draws each eye on its own.

OpenGL, OpenGL ES and WebGL2 always draw two passes. So does a picture that needs something one pass cannot do yet,
among them:

- an effect that reads the depth of the scene: ambient occlusion, screen-space reflections, temporal antialiasing,
  motion blur, depth of field, the `PostProcess` fog, outline and sun shafts, a custom post pass that reads it, contact
  shadows, subsurface scattering and volumetric fog;
- `Water`, an eye under water, and glass that reads what is behind it;
- `Water2D` and the other 2D draws that read the picture (`fa_scene_color`), and a sprite outline;
- a render debug view, or a camera that does not clear the whole picture.

`xr.info` and the frame statistics (`game.render_stats`) say which way is in use (`stereoPasses`) and why
(`stereoWhy`, which names the reason when the list above is not enough). `render.supports
{"feature": "singlePassStereo"}` says whether this backend can. A custom material needs no change; in its `vertex()`
use `fa_instance_index`, not `gl_InstanceIndex`, which counts two instances per object in one pass.

### Antialiasing in the headset

`"xr": {"msaa": 4}` draws the eyes with multisample antialiasing (1, 2 or 4; 1, the default, is off), which is how a
headset's GPU smooths edges cheaply. The window's picture without a headset does not change. With 2 or 4 samples the
`PostProcess` effects that read the depth of the scene are not drawn in the eyes, and the log says which once: ambient
occlusion, screen-space reflections, fog, outline, sun shafts, depth of field, motion blur and temporal antialiasing.
Everything else is drawn as ever, `SceneSettings.fogDensity` and bloom too, and what needs two passes without MSAA
still does (water, glass, contact shadows, subsurface scattering, volumetric fog). A GPU that cannot multisample the
scene draws with 1.

### Speed in a headset

A headset shows each eye many times a second on a small processor, and a late frame is felt. These keys of
`"xr"` in `factoria.json` are all optional, and none is set unless the game sets it:

| Key | What it does |
|---|---|
| `msaa` | 1 (default), 2 or 4 samples, as above |
| `renderScale` | 0.5 to 1.5, default 1: the eyes' images against the size the headset recommends, never above the size it takes. Under 1 saves GPU time |
| `refreshRate` | 30 to 240 Hz, or `"auto"` (default, also 0) for the headset's own. Asked through `XR_FB_display_refresh_rate` |
| `foveation` | `off` (default), `low`, `medium`, `high` or `dynamic`: see "Foveation" below |
| `depthLayer` | `auto` (default), `prepass` or `off`: see "Depth" above |
| `cpuLevel`, `gpuLevel` | `powerSavings`, `sustainedLow`, `sustainedHigh` or `boost`: a hint of how much clock the game needs, through `XR_EXT_performance_settings` |

For a headset with a phone's processor start with `"msaa": 4, "cpuLevel": "sustainedHigh", "gpuLevel":
"sustainedHigh"` and no `PostProcess` effects; lower `renderScale` if frames are still late. A `--headset` export
proposes this in a warning when `msaa` is not written, and changes nothing by itself. A rate the display has not, or a
runtime without one of the two extensions, is a warning in the log and `performanceProblem` in `xr.info`; the game goes
on. The simulated headset keeps its own size and rate.

### Foveation

A headset's lenses blur the edges of each eye's picture, so those pixels need not all be shaded. `"foveation"` shades
them in blocks: `low` keeps the middle whole and shades the outer part 2 by 1 and 2 by 2; `medium` starts sooner and
goes to 4 by 4 at the far edge (2 by 2 on a GPU that stops there); `high` sooner still. `dynamic` starts at `low` and
moves between off and `high` with the GPU's load: coarser while a frame takes more than 85% of the display's period,
finer again after a while under 60% (where the GPU cannot be timed, coarser at a missed frame).

The way is variable rate shading with a rate image, on **Vulkan** (`VK_KHR_fragment_shading_rate`) and **Direct3D 12**
(variable rate shading tier 2) GPUs that have it. Direct3D 11, Metal, OpenGL and WebGPU have no way in this engine and
shade every pixel. A runtime's own foveated images (`XR_FB_foveation`) are not used: the eyes are drawn into images of
the engine and copied into the runtime's, so that would save nothing. `xr.info` `foveation` says which way is on, at
what level and, when none is, why; `render.supports` `xrFoveation` says it before a headset is there.

With `"eyeGaze": true` and a headset that follows the eyes, the whole-rate part is where the player looks; otherwise it
is straight ahead of each lens. It changes only when the look crosses to another tile of the rate image.

Only the passes that shade the eyes' 3D scene are coarser: the sky, meshes, terrain, water, glass and particles.
Shadow maps, the depth and normal pass, ambient occlusion, reflections, temporal antialiasing and the rest of the post
effects, the origin's UI panel and the copy into the headset's images are done at every pixel, so no effect that reads
neighbouring pixels sees the blocks' borders in its own result.

### Frame timing

With a session `xr.info` `timing` says `frames` drawn, `missedFrames` (refreshes of the display that had no new frame,
each counted once), `periodMs` and `budgetMs` (the display's period), `waitMs` (spent waiting for the headset), `cpuMs`
(from that wait to the frame handed back) and `gpuMs` where the GPU can be timed. The times are smoothed. While the
profiler records (`perf.profile`, `docs/PERFORMANCE.md`), the wait is the zone `headset:wait` and a frame over the
period is the over-budget entry `headset.frame`. The editor's **View > Profiler** draws a line at the period across its
frame graph.

`latencyMs` is the age the head's pose has when the frame is seen: from the moment the frame's poses were read to the
display time the runtime predicts for that frame. It is the figure the runtime's own late correction has to cover, not a
measurement of the light leaving the screen. It needs the runtime to say what time it is in its own clock
(`XR_KHR_convert_timespec_time`, on Windows `XR_KHR_win32_convert_performance_counter_time`); without that, and in a
simulated headset, it is `"unknown"`.

With the dynamic resolution on (`render.dynamic_resolution`) a headset's budget replaces the window's target: 85% of
the display's period where the GPU is timed (the rest is the runtime's), the period itself where only the time between
frames is known. Only the eyes' scene is drawn smaller: the headset's images keep their size.

The simulation keeps its own rate (`fixedHz`, 60 by default). While a headset is on, what moves is drawn between the
last two steps even without `"render": {"interpolation": true}`, so that a display at 72, 90 or 120 Hz does not see
some steps twice and others once (an `Interpolation` component set to `off` still opts an entity out). The head and the
hands are drawn from the frame's own pose.

## Controllers and hands

Grabbing, throwing, sockets, levers and buttons, teleport and the other ways of moving are components of their own:
[XR_INTERACTION.md](XR_INTERACTION.md).

### Actions

The headset's controls are bindings of the engine's input, like keys and pad buttons: `input.actions` of
`factoria.json`, `input.rebind`, `game.input` in tests. A game made for a keyboard or a pad plays in a headset by adding
names to its actions:

```json
"input": {"actions": {
  "jump": ["Space", "GamepadA", "XRRightPrimary"],
  "fire": ["MouseLeft", "GamepadRightTrigger", "XRRightTrigger"],
  "move_left": ["A", "GamepadLeftStickLeft", "XRLeftStickLeft"]
}}
```

Every name is `XRLeft...` or `XRRight...` followed by the control, and says where it is, not what a maker prints on it:

| Control | Value | Note |
|---|---|---|
| `Trigger`, `Grip` | 0..1 | past the deadzone, rescaled |
| `StickLeft`, `StickRight`, `StickUp`, `StickDown` | 0..1 | thumbstick, radial deadzone |
| `PadLeft`, `PadRight`, `PadUp`, `PadDown` | 0..1 | trackpad |
| `Primary`, `Secondary` | 0 or 1 | the lower and upper face buttons: A and B on the right, X and Y on the left |
| `StickClick`, `PadClick`, `Menu` | 0 or 1 | |
| `TriggerTouch`, `StickTouch`, `PadTouch`, `PrimaryTouch`, `SecondaryTouch`, `ThumbrestTouch` | 0 or 1 | a finger resting |

A control the controller does not have reads 0. For local players (`input.player(i)`) the headset belongs to player 0,
in the `"pad"` family of its bindings, and rebinding that family replaces pad and headset names together. Chords (`"Ctrl+..."`)
do not take headset names. An action is released, with its `released`, when the headset's session loses the focus or a
controller sleeps or is lost; nothing stays held.

The engine suggests bindings to the runtime for these interaction profiles, and `xr.info` says which one each hand has:

| Profile | What it lacks |
|---|---|
| Oculus Touch, Meta Touch Plus and Touch Pro (the last two when the runtime offers their extensions) | trackpad; `Menu` on the right |
| Valve Index | `Menu` |
| HTC Vive | stick, face buttons, touches but the trackpad's; `Grip` is 0 or 1 |
| Windows Mixed Reality | face buttons, touches but the trackpad's; `Grip` is 0 or 1 |
| Khronos simple controller | everything but `Trigger` (0 or 1) and `Menu` |

A controller of another make works when the runtime maps one of these onto it.

### Poses in the scene

A pose is not a binding. `XRTracked` keeps an entity at a hand or at the gaze, and `XRHand` shows the hand itself; both
go below the `XROrigin`:

```json
{"id": "player", "components": {"Transform": {}, "XROrigin": {}}, "children": [
  {"id": "head", "components": {"Transform": {}, "Camera": {"projection": "perspective"}}},
  {"id": "wand", "components": {"Transform": {}, "XRTracked": {"track": "rightHand", "pose": "aim"},
                                "MeshRenderer": {"mesh": "cube"}}},
  {"id": "leftHand", "components": {"Transform": {}, "XRHand": {"hand": "left"}}},
  {"id": "rightHand", "components": {"Transform": {}, "XRHand": {"hand": "right"}}}
]}
```

- `XRTracked` `track` is `leftHand`, `rightHand` or `gaze`; `pose` is `grip` (where the hand holds: a tool, a controller
  model), `aim` (the pointing ray, along -Z), `palm` or `poke` (the tip of the index finger). `whenLost` keeps the
  entity where it was (`hold`, default) or makes it inactive until the pose is back (`hide`, the default of `XRHand`).
  The engine switches on only what it switched off: an entity the game makes inactive stays inactive, tracked or not.
  A session that ends loses every pose, once. No file keeps any of this: `scene.save` and prefabs write an entity that
  a lost pose switched off as active.
- The engine writes `position` and `rotation`, never scale, at every step before scripts run, so physics and scripts
  read them; don't move these entities yourself. Drawing uses the newest pose of the frame, without writing the World.
- `XRHand` with no `Animator` draws a hand of capsules that the engine builds, in the entity's `MeshRenderer` (give it
  one to choose the material). With an `Animator` whose model is a skinned hand, the bones follow the 26 tracked joints:
  the engine reads the usual names of the fingers and joints, and `bones` maps the ones it does not know. It brings no
  hand model. With `controllers` (default) a hand is also shown around a held controller, closing with the trigger and
  grip. The capsules are never saved: a file gets the entity's own `MeshRenderer`, or none.

### Scripts

```js
import { game, input } from "factoria";
const hand = game.xr.hand("right");            // source, grip, aim, palm, poke, trigger, gripValue, stick, pinch, grab...
if (hand.grip) spawnAt(hand.grip.position, hand.grip.velocity);   // world space; throwing needs the velocity
const tip = game.xr.joint("right", "indexTip"); // null without a tracked hand; game.xr.jointNames lists them
const looking = game.xr.gaze;                   // null while unknown
input.rumble("right", 0.6, 0.1);                // amplitude 0..1, seconds, optional frequency in Hz
```

`game.xr.head` and `game.xr.state` say what the step knows of the headset. `input.stopRumble("right")` stops a
vibration, `game.xr.haptic(side, amplitude, seconds, frequency?)` is the same as `input.rumble` with a hand. A
vibration stops when the game pauses itself, changes scene or quits, and nothing vibrates while the session has no
focus. In a test `game.haptics()` lists the requests.

### Bare hands

When the runtime offers hand tracking (`XR_EXT_hand_tracking`) and a hand holds no controller, the hand is the input
(`source` is `"hand"`): pinching thumb and index is the trigger, closing the fist is the grip, and the aim ray and poke
point are made from the joints when the runtime gives none. So a game made for controllers can be played with hands.
Joints a runtime estimates from a held controller leave the controller the input. A runtime with
`XR_EXT_hand_tracking_data_source` says which joints are those; without it, a controller that offers only the Khronos
simple profile cannot be told from a bare hand the runtime invented that profile for, so the pinch replaces its select.
A gesture starts and ends at different distances (a pinch starts with the tips 2 cm apart and ends near 3 cm), so
trembling tracking presses once; a relaxed hand's trigger and grip are 0, and they are 0.5 or more only while it holds.
`"xr": {"handsAsControllers": false}` turns the pinch and fist off; the joints and `game.xr.hand(side).pinch` and `grab`
still say what the hand does.

### Apple Vision Pro: hands and look and pinch

- The joints of the hands come from the system once the player allows hand tracking, asked when a session starts in a
  game with `handsAsControllers` (the default) or with a `XRHand` in the scene that starts it. An export writes the text
  that permission needs for those games and for one whose scripts name `XRHand` or call `game.xr.hand(side)`. The joints' radii
  are the engine's estimate. Refused, there are no joints and look and pinch still works; `xr.info` `inputProblem` says so.
- The press is the system's pinch, never the joints: `trigger` is 1 while the system says the fingers are pinched, so
  one pinch is taken once. It needs no permission. The fist is still the grip, from the joints.
- Where the eyes look is never told to the app. A ray comes with a pinch: `aim` starts where the eyes looked when the
  fingers met, moves as far as the hand moves, and goes with the pinch. So **there is no hover** before a press, on
  panels or on things (`xr.info` `"hover": false`); a pinch the system cancels clicks nothing. A pinch each hand, so two
  at once are two pointers.
- A spatial controller (visionOS 26) is a controller as on any headset, with its own ray and haptics; the player is
  asked when the first one is connected.

The engine compiles this for device and simulator; it has never run on either.

### Gaze

Where the eyes look is personal data and many stores and Android ask the player for permission, so the engine asks for
it only when `factoria.json` says `"xr": {"eyeGaze": true}`. It is a pose (`XRTracked` `gaze`, `game.xr.gaze`) that may
be unknown; `xr.info` says when it is refused and why. The gaze is never written to a recording.
An entity with `XRTracked` `gaze` does keep the direction in its `Transform`, so `scene.save`, `world.get`, a prefab and,
if it is `Networked`, the session carry it out of the game: don't save or replicate such an entity without the player's
consent.

## Multiplayer

The headset, its hands and its gaze are input of the player's own machine, like the keyboard. Give each player a rig
(`XROrigin` and `Networked` on its root) with `net.setOwner`: a machine's head, hands and actions drive only its own,
and another player's rig is never the active one. In a `replicate` session the owner's machine says where its rig, head
and hands are, the server checks it and the others see it, with nothing to script. Fingers, buttons and triggers are not
sent: send what the others should see (the grip, a gesture) as script fields and animate the avatar's hands from them.
How to set it up, what the server checks, what it costs and passing things between players: docs/XR_INTERACTION.md,
"Over the network".

A `rollback` or `lockstep` match cannot have a headset: every machine runs every step from the players' inputs alone,
and heads and hands are not among them. While a headset session is on, real or simulated, `net.host` of such a match is
refused and a client that joins one leaves with the reason; while the engine is in one, `xr.start` and `xr.simulate` are
refused. A scene with an `XROrigin` plays in a match on a screen, where nothing writes the rig.

## Testing without a headset

`xr.simulate` is a headset made of commands (from the CLI, MCP, the editor, or a test with `fa.call`). From then on the
game runs as with a real one.

```
xr.simulate {"position": [0, 1.7, 0], "lookAt": [0, 1, -2]}
xr.simulate {"path": [{"step": 60, "position": [1, 1.7, 0]}, {"step": 120, "rotation": [0, 90, 0]}]}
xr.simulate {"state": "visible"}
xr.stop {}
```

`position` and `rotation` are relative to the `XROrigin`; a `path` walks the head over fixed steps counted from the
call and is read once per frame (at its last step), so in a window the pose each step gets depends on the frame rate;
headless and in tests every step is a frame. `state` is `focused`, `visible`, `asleep`, `lost` or `quit`. `room`, `floor`, `eyeDistance`, `fov`, `size` and
`refreshRate` set the rest (`factoria docs commands`, `xr.simulate`). Take a picture of both eyes, with the difference
between them that gives depth, after a step:

```
xr.simulate {"position": [0, 1.7, 0], "size": [800, 800]}
game.step {"frames": 2}
game.screenshot {"eye": "both"}
```

In Play, while the simulated headset is on and
focused, the right mouse button looks, `W A S D` walk inside the room and `Q E` crouch and rise. Holding `Z` (left hand)
or `C` (right hand) the mouse moves that hand, the wheel takes it nearer or further and the left and right mouse buttons
are its trigger and grip.

Controllers and bare hands are part of the same call, and a `path` moves them:

```
xr.simulate {"hands": {"right": {"position": [0.2, 1.3, -0.4], "trigger": 1, "buttons": ["primary"]},
                       "left": {"source": "hand", "gesture": "pinch"}}}
xr.simulate {"path": [{"step": 30, "hands": {"right": {"position": [0.2, 1.5, -0.6]}}}]}
xr.simulate {"gaze": {"lookAt": [0, 1, -2]}}
```

A hand's `position` and `rotation` are those of its grip pose as OpenXR defines it, with a controller and bare alike: at
`[0, 0, 0]` the palm faces inwards, the thumb points forward and the fingers down. A simulated hand points along its
rotation unless `aim` says otherwise.

## Recordings, replays and rewind

The pose of the head is an input of the game, like a key, and so are the controls, poses, velocities and joints of the
hands. `input.record` writes them (a hand only when it changes, its joints to a tenth of a millimetre; a recording with
two hands in it takes about 560 bytes a frame), `factoria run --input` plays them with no headset and no runtime, and `play.restore` goes
back through them. The gaze is the exception: it is never written to a file, so a replay reads it as unknown, and a
game whose state depends on where the player looks does not replay the same. A rewind does keep the gaze, which stays in
memory.

A test made from a session with `play.to_test`
does not replay headset input yet (it says so): in a test, move the head with `fa.call("xr.simulate", {...})`, which
`factoria test` takes off again between tests.

In a replay no command touches a headset or a runtime: `xr.start` succeeds if the recording has one and fails as it
did without one, `xr.info` answers `{headset, replay: true, state}`, and `xr.stop`, `xr.recenter` and `xr.simulate`
change nothing.

## Mixed reality

`XROrigin.background` `"passthrough"` shows the player's surroundings behind the scene, and `RealSurface` opens holes
onto them or shows the scene's shadows on the real floor: [XR_MIXED_REALITY.md](XR_MIXED_REALITY.md).

## Is there a headset?

```bash
factoria call --no-graphics xr.info
```

`xr.info` (also through MCP) opens the active runtime, asks it and closes it again. While a session of the program is
running it answers from that session, because a runtime takes one at a time. Some runtimes start their own software
when a program opens them.

| Member | What it says |
|---|---|
| `installed` | a runtime registered itself on this machine |
| `source`, `manifest`, `library` | where the runtime was found |
| `runtime`, `apiVersion`, `extensions` | its name and version, the OpenXR version of the instance, what it offers |
| `headset`, `system` | whether it sees a head mounted display, and which |
| `views`, `blendModes` | the size of the image it wants for each eye |
| `spaces`, `bounds` | the reference spaces and the play area in metres (from a running session, or a runtime with headless sessions) |
| `refreshRate`, `refreshRates` | from a running session of a runtime that tells them: the display's rate and those it offers, in Hz |
| `performanceProblem` | what of `refreshRate`, `cpuLevel` and `gpuLevel` the headset did not take, and why |
| `foveation` | with a session or `xr.simulate`: `setting`, `method` (`shadingRate` or `none`), `level` 0 to 3, `eyeTracked`, `why` |
| `tested` | that the engine has only met its simulated runtime: not yet verified on a headset |
| `uiLayer` | with an `XROrigin`: `setting`, `drawn` (where the last picture put the panel) and `why` it is not a layer: see "The panel" |
| `depthLayer` | `setting`, `sent`, and `why` no depth reaches the headset: see "Depth" |
| `images` | while a session draws into the headset: `api`, `gpu`, `format`, `width`, `height` of each eye's image and their `count` |
| `problem` | `message` and `hint`: why a runtime that is installed cannot be used |

## Which runtime is used

The engine reads the runtime's manifest itself; it ships no OpenXR loader, and it loads no API layers.

| System | Where it looks, in this order |
|---|---|
| Windows | `XR_RUNTIME_JSON`, then the registry value `ActiveRuntime` of `HKLM\SOFTWARE\Khronos\OpenXR\1` |
| Linux | `XR_RUNTIME_JSON`, then `openxr/1/active_runtime.<arch>.json` or `active_runtime.json` in `$XDG_CONFIG_HOME` (`~/.config`), `$XDG_CONFIG_DIRS` (`/etc/xdg`) and `/etc` |
| Android | `XR_RUNTIME_JSON`, then the runtime broker (the content providers `org.khronos.openxr.runtime_broker` and `org.khronos.openxr.system_runtime_broker`), then `etc/openxr/1` of `/product`, `/odm`, `/oem`, `/vendor` and `/system` |
| macOS | `XR_RUNTIME_JSON` only |

A program that runs with raised rights (setuid, or an elevated process on Windows) ignores the environment variables,
because they name code to load.

## What works where

`simulated` means built and tested against the simulated runtime only, `fake browser` against the browser objects the
tests make. `not run` means built for that system and never run on it. `not built` means it does not exist.

| Function | Windows | Linux | macOS | Android headsets | Web | visionOS |
|---|---|---|---|---|---|---|
| Find the runtime (`xr.info`) | simulated | simulated | simulated (`XR_RUNTIME_JSON` only; no maker ships a headset runtime for macOS) | not run (broker answers tested as data) | fake browser | not run (always the system's own) |
| Session states, loss and restart | simulated | simulated | simulated | not run | fake browser | fake compositor |
| Head and eye poses | simulated | simulated | simulated | not run | fake browser | fake compositor |
| `XROrigin`, the camera that follows the head | simulated | simulated | simulated | not run | fake browser | fake compositor |
| `xr.simulate` | built | built | built | not run | not run | not run |
| A picture for each eye (window, `game.screenshot`) | not run | not run | simulated | not run | not run | not run |
| Images in the headset | simulated (Direct3D 11; Direct3D 12, Vulkan and OpenGL not run) | simulated (Vulkan; OpenGL not run) | not built | not run (Vulkan, OpenGL ES) | not run | not run (compiled for device and simulator) |
| Controllers, hands, gaze, haptics | simulated | simulated | simulated | not run | fake browser (no gaze) | fake ARKit and pinches (no gaze to read); not run |

visionOS is the Apple Vision Pro app of `factoria export --platform visionos`
([Exporting](EXPORTING.md#apple-vision-pro)): its session is made of the system's compositor, not of an OpenXR runtime.
It has been compiled and linked, and never run on a device or in a simulator.

## On the web

A web export plays in a browser's headset (WebXR) with the same commands, events, components and `xr.info` as above: no
line of the game asks where it runs. It has been run against a fake of the browser's WebXR objects, never in a headset
browser (the list below).

A browser enters a headset only from a click. With `"xr": {"start": "auto"}`, or after `xr.start {}`, the page shows an
"Enter VR" button, unless `xr.start` comes from a click of the player (a button of the game's own interface), which
enters at once. While the page waits for the click, `xr.info` says the state is `off`, the game hears of no headset and
`xr.stop {}` takes the button away. When the player leaves the session from the headset's menu, a game with `start`
`"auto"` or `"required"` shows the button again. `"required"` ends the game only when the browser has already said at
launch that it has no headset; otherwise it does what `"auto"` does.

`export.web.xr` in `factoria.json` sets the page's part (all of it optional):

```json
"export": {"web": {"xr": {"mode": "vr", "framebufferScale": 1, "foveation": 0.5,
  "button": {"text": "Play in VR", "key": "ui.enterVr", "color": "#ffffff", "background": "#000000c0",
             "position": "center"}}}}
```

`key` is a key of the project's translations and follows the game's language; `text` shows when there is none.
`framebufferScale` (0.25 to 2) trades sharpness for speed and `foveation` (0 to 1) takes resolution from the edges of
each eye where the browser can. `"mode": "ar"` asks for an augmented session, where a scene with
`XROrigin.background` `"passthrough"` shows the player's surroundings ([XR_MIXED_REALITY.md](XR_MIXED_REALITY.md)).

No button appears where there is no headset, and `xr.start` fails saying why:

| The reason | What to do |
|---|---|
| the page is not a secure context | serve it over `https`, or open it from `http://localhost` while you develop |
| the browser has no WebXR | a headset's own browser, Chrome or Edge |
| the frame the page is in does not allow the headset | `<iframe allow="xr-spatial-tracking; fullscreen">`, and no `Permissions-Policy` of the server that forbids it |
| no immersive session on the device | connect the headset before the page loads, then reload |

While a session runs, the headset gives the game its frames, and the window's stop. A headset taken off or a system
menu over the game is `visible` or `waiting`, so `pauseUnfocused` holds the time; if the headset stops giving frames
altogether, the page's own take over after a quarter of a second. The eyes are drawn in two passes.

Controllers follow the browser's `xr-standard` mapping: trigger, squeeze (`grip`), touchpad, stick, the two face buttons
(`primary`, `secondary`) and thumbrest; the browser keeps the menu button, and vibration ignores the frequency. Bare
hands are asked for when `handsAsControllers` is on (the default) or the scene has an `XRHand` when the session starts.
The browser gives 25 joints: the engine's `palm` is made up, half way along the middle finger's first bone. A pinch of a
system that has only a gaze or a passing pointer is an aim that lives while pinched, with the trigger pulled. There is no
eye gaze in a browser.

The game asks for a graphics context that can go to the headset when `start` is not `"off"` or `export.web.xr` is there;
a game that only calls `xr.start` from a script should have `"export": {"web": {"xr": {}}}`. A graphics context lost on
the way to the headset leaves the session `lost`, and only reloading the page brings it back. A playable ad has no XR.

Not yet verified on a headset (only the fake browser):

- that the eyes' pictures reach the headset, the right way up, with the right depth and scale;
- the controllers' buttons, sticks, poses and vibration, and the hands' joints, on real devices;
- the headset's frame rate driving the game, and the pause when it is taken off;
- the floor's height and the play area of `bounded-floor`;
- phones and headsets whose move to the XR graphics adapter loses the context.

## Images in the headset

A game window that draws with Direct3D 11, Direct3D 12, Vulkan or desktop OpenGL shows the eyes in the headset; the
window keeps the left eye and does not wait for the monitor. An Android app on a headset does the same with Vulkan, or
with OpenGL ES where Vulkan cannot start, and draws nothing on a flat window while the headset draws. Nothing is
configured: the engine takes the format the runtime asks for, and its image size times `renderScale`.

On a machine with two GPUs the game has to draw with the one the headset is plugged into. `"xr": {"start": "auto"}` (or
`"required"`) chooses it before the graphics device is made. `xr.start` on a game that is already running cannot move
it: the error names both GPUs. If a Direct3D 12 or Vulkan device cannot be made for the headset, an `"auto"` game runs
without it and a warning says why.

The editor, a run with no window and macOS send no images. A session there needs a runtime with the `XR_MND_headless`
extension. `xr.info` answers on any runtime.

The player of playable ads has no XR (the feature `XR` of the feature profiles).

## Android headsets

Quest, Pico and Android XR headsets run the game as an Android app. **Not yet verified on a headset**: all of this was
written from the public specifications and shop pages, and has been compiled and tried only as data and against the
simulated runtime. If you have one of these headsets, what happens on it is what the engine needs to hear.

### From the project to the headset

1. In `factoria.json` set `"xr": {"start": "auto"}`, the [speed settings](#speed-in-a-headset), and XR names in
   `input.actions` ([Actions](#actions)). `"eyeGaze": true` only if the game uses where the eyes look.
2. Turn on the headset's developer mode, as its maker describes. Connect it by USB, accept the debugging question inside
   the headset, and check that `adb devices` lists it (`adb` comes with the Android tools of `factoria setup android`).
3. Export, naming the headset: `factoria export --platform android --headset quest` (or `pico`, `androidxr`), or set
   `export.android.headset`. The manifest, the SDK levels and the shop's warnings are in
   [Exporting](EXPORTING.md#android-headsets).
4. Install and watch the log. The export prints both commands with their full paths:

   ```bash
   adb install -r build/export/<game>-android-quest/<game>-quest-debug.apk
   adb logcat -s factoria
   ```

5. Open the game from the headset's list of installed apps.
6. A game that uses bare hands or the eyes asks the player's permission where the headset needs it. If it was allowed
   after the game had started and hands or gaze do not answer, close the game and open it again.

What happens inside: the app asks the headset's runtime broker for the runtime, draws with Vulkan (OpenGL ES where
Vulkan cannot start), and paces its frames by the headset instead of the screen. The same game exported without
`--headset` is the phone app it was: each export has its own folder, and both have the same application id and version
code ([Exporting](EXPORTING.md#android-headsets)).

### Sending what happened

Keep the log (`adb logcat -d -s factoria > headset.txt`), note the headset's model and system version, and from the
game's folder file and send a report (`factoria feedback share` shows what it sends before it sends it):

```bash
factoria feedback add --category platform --severity major --title "Quest 3: black eyes after start" \
  --missing "What you did, what you saw, the model, the system version and the lines of the log" \
  --workaround "none"
factoria feedback share
```

A report that everything works is as useful as one of a problem.

How it works inside, for people changing the engine: `docs/design/XR.md` (repository only, not in the binary).
