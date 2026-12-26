[Back to the index](../README.md)

# Commands: xr

## `xr.anchor` (modifies state)

Since 0.82.0.

The game's anchors: list them, or create, save, load and remove one.

Capabilities: read, state

The same as game.xr.anchors in a script (docs/XR_MIXED_REALITY.md, "Anchors"): an anchor is a place of the real room the headset keeps track of, under a name of the game's. `do`: "list" (default), "create" (name, position, rotation), "save" (name), "load" (name), "remove" (name). A request takes effect with the next frames: list again to see it. It needs a session (xr.simulate {} in a test). Answers {anchors: [{name, state, position, rotation, saved, error, entity}], saved: [names in the save data]}. Example: xr.anchor {"do": "create", "name": "poster", "position": [0, 1.5, -2]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `do` | string | no | list, create, save, load or remove. |
| `name` | string | no | The anchor's name, 1 to 64 bytes. |
| `position` | array | no | create: [x, y, z] in the world. |
| `rotation` | array | no | create: [pitch, yaw, roll] degrees. |

## `xr.info`

Since 0.82.0.

Whether a headset runtime (OpenXR) is installed, what it and the headset offer, and the game's session.

Capabilities: read

Returns {installed, headset, state, tested, source, manifest, library, runtime: {name, version}, apiVersion, extensions, system: {name, vendorId, orientationTracking, positionTracking}, views: {count, width, height, maxWidth, maxHeight}, blendMode, blendModes, spaces, originSpace, floorOrigin, bounds: {width, depth}, images: {api, gpu, format, width, height, count}, problem: {message, hint}, origin, camera}; a member is absent when it is not known. `installed` false: no runtime. `origin` and `camera` are the scene's XROrigin and the entity that follows the head. With a session or xr.simulate on it also has {simulated, recentred, head: {position, rotation, tracked}, hands: {left, right: {source: "none"|"controller"|"hand", profile, position, tracked}}, eyeGaze (the eyes are followed: factoria.json asks and the headset, or the simulated one, grants it)}, and a real session {handTracking, hover (false: a bare hand points only while it pinches, as on visionOS), eyeGazeProblem, inputProblem, refreshRate and refreshRates (Hz, when the runtime tells them), performanceProblem (what of factoria.json's refreshRate, cpuLevel and gpuLevel the headset did not take)}, and permissions {room, anchors} once the game uses them. Example: xr.info {}

Without a session it opens the runtime, asks and closes it again (some runtimes start their own software when opened). `spaces` and `bounds` (the play area, metres) need a session. Discovery reads XR_RUNTIME_JSON, else the Windows registry, the Linux XDG folders or Android's system folders; macOS has none. With the simulated headset the runtime is not opened and it answers {headset: true, simulated: true, state, views, refreshRate, eyeDistance, ...}. In a replay (and while play.restore runs steps again) it answers {headset, replay: true, state} of the recording and asks no runtime; xr.start then succeeds only if the recording has a headset, and xr.stop, xr.recenter and xr.simulate change nothing. `stereo` (with a headset on): the last picture was drawn in two eyes; game.screenshot {"eye"} shows them. `stereoPasses` then says whether both were drawn in one pass ("onePass") or one after the other ("twoPass") and `stereoWhy` why (factoria.json "xr": {"stereo"}). `foveation`: {setting, method: "shadingRate" or "none", level 0-3, eyeTracked, why}. `uiLayer` (a scene with a XROrigin): {setting, drawn: "layer", "eyes" or "none", why}. `depthLayer`: {setting, sent (the last picture reached the headset with its depth), why}. `timing` (a real session): {frames, missedFrames, periodMs, budgetMs, waitMs, cpuMs, gpuMs, latencyMs: from the poses read to the frame seen, or "unknown"}. `images` (a real session that draws into the headset): the graphics API, the GPU, the format and size of each eye's images and how many there are; absent in the editor, in a run with no window, on Metal, the web and OpenGL ES outside Android. A real session has been tried only with the simulated runtime of its tests: not yet verified on a headset (`factoria feedback` sends what you see on one). `passthrough` (with a headset on): {available (it can show the real world), on (the eyes' pictures are see-through now), method: "alphaBlend"|"additive"|"layer"|"simulated", realWorld (the simulated one)}. `environmentDepth` {available (it measures the surroundings), on (real things hide virtual ones now), handsCanBeLeftOut (XROrigin.realOcclusionHands: false can be followed), size [width, height] of what it measures}. `lightEstimation` {available, on; while on: weight (0 to 1, how much of the estimate is shown), ambient [r, g, b], direction (to the main light), color}. See docs/XR.md and docs/XR_MIXED_REALITY.md.

## `xr.recenter` (modifies state)

Since 0.82.0.

Make where the player stands and looks the centre.

Capabilities: read, state

Returns {recentred}: false without a session. At the next frame the head's place on the floor becomes the XROrigin's and the way it looks its forward; height and tilt stay as they are. game.on("xrRecentred") hears it. Example: xr.recenter {}

## `xr.simulate` (modifies state)

Since 0.82.0.

A headset without a headset: put its head somewhere, walk it, change its state.

Capabilities: read, state

Starts the simulated headset, or changes what the call names of it; the game then runs as with a real one (XROrigin, poses in replays, xrState). {position: [x, y, z] metres from the origin (start: 0, 1.7, 0), rotation: [pitch, yaw, roll] degrees or lookAt: [x, y, z], state: "focused"|"visible"|"asleep"|"lost"|"quit", path: [{step, position?, rotation?}]}. A path moves the head over fixed steps counted from the call, and is read once per frame (at its last step): in a window the pose each step gets depends on the frame rate, headless and in tests every step is a frame. Examples: xr.simulate {"lookAt": [0, 1, -2]}; xr.simulate {"path": [{"step": 60, "position": [1, 1.7, 0], "rotation": [0, 90, 0]}]}; xr.simulate {"hands": {"right": {"position": [0.2, 1.3, -0.4], "trigger": 1}, "left": {"gesture": "pinch"}}}

Also: room {width, depth} metres of the marked play area (0: none), floor (false: a runtime with no floor), eyeDistance (0.063 m), fov {left, right, up, down} degrees (45), size [width, height] of one eye's image (1024), refreshRate (90), controls (default true: in Play the right mouse button looks, W A S D walk inside the room and Q E crouch and rise; holding Z (left hand) or C (right) the mouse moves that hand, the wheel takes it further or nearer and the left and right buttons are its trigger and grip; only while no path runs and the state is focused). hands {left, right: {source: "controller" (default)|"hand"|"none", position and rotation of the grip, aim: {position, rotation} (default: the grip's), trigger, grip (0 to 1), stick and pad [x, y], buttons ["primary", "secondary", "menu", "stickClick", "triggerTouch"...], gesture "open"|"pinch"|"fist"|"point" and amount (0 to 1) of a bare hand, tracked}; false takes a hand away. A path key may have `hands` too: places and amounts move between keys, buttons and gestures change at them. gaze {rotation} or {lookAt}, false: none (factoria.json "xr": {"eyeGaze": true}). realWorld: what the simulated headset has behind the scene in the window (XROrigin.background "passthrough" and RealSurface; game.screenshot {"eye"} keeps the alpha): "pattern" (default), a colour ("#406080"), the project path of a picture, or "none": a headset that cannot show the real world. room: what the headset knows of the real room (docs/XR_MIXED_REALITY.md, "The room"): a preset, a .json file of the project with {pieces}, {pieces: [{id, label, position, rotation, size, polygon, mesh}]}, {set: [pieces], remove: [ids]} to change it, or "none". anchors: the headset corrects the game's anchors: {move: {name: {position, rotation}}, lose: [names], find: [names], missing: [names it cannot load]} (game.xr.anchors). depth: how far the real things are, for XROrigin.realOcclusion: {meters (all of the picture, 0: not measured), boxes: [{at: [left, top, right, bottom] in 0..1 of the picture, meters}], size [width, height] (128), offset [x, y, z] of its cameras from the eyes}; false: none. light: what the room is lit with, for XROrigin.lightEstimation: {ambient [r, g, b] (linear, 0.2), direction [x, y, z] to the main light (none without it), color [r, g, b], intensity}; false: none. permissions {room, anchors}: what the player answers: granted (the start), refused, asking or unavailable. The pose takes effect at the next frame. A scene whose XROrigin.space is "local" starts at 0, 0, 0 with no floor. It answers what xr.info answers. Stop it with xr.stop. Refused while a real session runs.

| Argument | Type | Required | Description |
|---|---|---|---|
| `position` | array | no | [x, y, z] metres from the origin. |
| `rotation` | array | no | [pitch, yaw, roll] degrees. |
| `lookAt` | array | no | A point to look at, from the origin. |
| `room` | any | no | The real room: "livingRoom", "office", "hall", a .json file, "none", {pieces}, {set, remove}; {width, depth} is the play area. |
| `anchors` | object | no | {move: {name: {position, rotation}}, lose, find, missing: [names]}. |
| `permissions` | object | no | {room, anchors}: granted (the start), refused, asking or unavailable. |
| `floor` | boolean | no | false: the runtime has no floor. |
| `eyeDistance` | number | no | Metres between the eyes. |
| `realWorld` | string | no | pattern, a colour, the path of a picture or none. |
| `fov` | object | no | {left, right, up, down} degrees of each eye. |
| `size` | array | no | [width, height] of one eye's image. |
| `refreshRate` | number | no | Frames per second of the display. |
| `state` | string | no | focused, visible, asleep, lost or quit. |
| `path` | array | no | [{step, position?, rotation?, hands?}] |
| `hands` | object | no | {left, right} controllers or bare hands. |
| `gaze` | any | no | {rotation} or {lookAt} of the eyes; false: none. |
| `depth` | any | no | {meters, boxes: [{at, meters}], size, offset} of the measured surroundings; false: none. |
| `light` | any | no | {ambient, direction, color, intensity} of the room's light; false: none. |
| `controls` | boolean | no | The keyboard and mouse move the head. |

## `xr.start` (modifies state)

Since 0.82.0.

Start a session with the machine's headset.

Capabilities: read, state

Returns what xr.info returns. The game's frames then follow the headset's, its pose reaches the XROrigin's camera every step and game.on("xrState") hears the state. Fails, and changes nothing, when there is no runtime, no headset or the runtime cannot make the session. With xr.simulate on it succeeds and keeps the simulated headset, so a game's own start button can be tried without one. A game may also start at launch: factoria.json "xr": {"start": "auto"}. A game window that draws with Direct3D 11, Direct3D 12, Vulkan or desktop OpenGL gives the session its pictures (xr.info `images`); it fails when the headset is on another GPU than the game draws with, which "start": "auto" avoids by asking before the graphics device is made. Any other session (the editor's, a run with no window) draws nothing into the headset and needs a runtime with headless sessions (XR_MND_headless). In a web export the browser enters only from a click: unless the call comes from one, the page shows its "Enter VR" button and the state stays "off" until it is pressed. Example: xr.start {}

## `xr.stop` (modifies state)

Since 0.82.0.

End the headset session (real or simulated).

Capabilities: read, state

Returns {stopping}: false when there was none. The next frames take the game back to the screen; the head camera stays at its last pose. Example: xr.stop {}

