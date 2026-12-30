[Back to the index](../README.md)

# Components: XR

## RealAnchor

Since 0.82.0.

Puts the entity where an anchor is (game.xr.anchors.create or load): it takes the anchor's position and rotation while the headset tracks it, so it stays on the same spot of the real room when the headset corrects itself, and keeps its last pose while it does not. docs/XR_MIXED_REALITY.md, "Anchors".

| Field | Type | Default | Description |
|---|---|---|---|
| `anchor` | string | `""` | The anchor's name, as given to game.xr.anchors. |
| `state` | string | `"none"` | Written by the engine: none (no anchor of that name), pending, tracked, lost, notFound or failed. Read-only. |

## RealPiece

Since 0.82.0.

Written by the engine on the entity of one piece of the player's room (RealRoom): read it, do not set it.

| Field | Type | Default | Description |
|---|---|---|---|
| `piece` | string | `""` | The piece's id: the same while the device follows the same thing. Read-only. |
| `label` | string | `""` | What it is: floor, wall, table, ... (RealRoom.prefabs lists them). Read-only. |
| `size` | vec3 | `[0.0,0.0,0.0]` | Metres: x width and z depth of the surface, y how far the thing goes below it (0: not known). Read-only. |
| `polygon` | json | `[]` | The outline of the surface, [[x, z], ...] in the entity's local space; empty for a scanned mesh. Read-only. |
| `version` | int | `0` | Grows each time the device changes the piece. Read-only. |
| `made` | string | `""` | What RealRoom asked for when the entity was made: the prefab's path, or "default" followed by +colliders and +occluders. Read-only. |

## RealRoom

Since 0.82.0.

On the XROrigin: makes an entity under the origin for every piece of the player's real room (floor, walls, table, ...; a headset that knows the room, or xr.simulate {room}), moves it when the device corrects itself and destroys it when the piece is gone. Scripts hear roomAdded, roomChanged and roomRemoved. The entities are not saved with the scene. docs/XR_MIXED_REALITY.md, "The room".

| Field | Type | Default | Description |
|---|---|---|---|
| `enabled` | bool | `true` | false: no entities of the room (those there are destroyed). |
| `prefabs` | json | `{}` | The prefab to make for a piece, by its label: {"table": "prefabs/table.prefab.json", "*": "..."}. Labels: unknown, floor, ceiling, wall, table, seat, bed, storage, door, window, screen, lamp, plant, art, mesh; "*" is every label not named. A label with no prefab gets the engine's entity (colliders, occluders below). The prefab's root takes the piece's position and rotation; it can read the size in its RealPiece. |
| `colliders` | bool | `true` | The engine's entities have a static Collider3D. |
| `occluders` | bool | `true` | The engine's entities hide what is behind them when the background is the real world (a RealSurface: the floor, tables and seats also take shadows). |
| `navigation` | bool | `false` | Keeps a NavMesh3D under the origin that covers the room, baked from the static colliders. |

## RealSurface

Since 0.82.0.

Shows the real world where this entity's mesh is, for a headset that can see through (or xr.simulate): the mesh of its MeshRenderer is used as a shape only, its material is not seen. What is in front of it is drawn as usual and what is behind it is hidden, so it is a window out of a virtual room (show hole), or stands for a real table that hides what goes under it. show shadows lets the real floor through and darkens it where the scene's directional light is blocked. While nothing can see through, the mesh draws as usual. Set MeshRenderer.castShadows false on a surface that stands for a real one. docs/XR_MIXED_REALITY.md.

| Field | Type | Default | Description |
|---|---|---|---|
| `show` | enum: hole \| shadows | `"hole"` | hole: the real world, as it is. shadows: the real world, darkened where virtual things cast a shadow on this surface (needs a directional light with castShadows). |
| `shadowStrength` | float | `0.6` | show shadows: how dark a full shadow makes the real world, 0 (nothing) to 1 (black). Range 0.0..1.0. |
| `onlyInPassthrough` | bool | `false` | Drawn only while the XROrigin's background is the real world (passthrough) and something can see through; at any other time the mesh is not drawn at all. The surfaces of a RealRoom have it on. |

## XRGrabbable

Since 0.82.0.

A thing that XRGrabber hands can take. With a dynamic RigidBody3D it is pulled by a limited force, stops at walls and is thrown on release; without one it follows the hand exactly. docs/XR_INTERACTION.md.

| Field | Type | Default | Description |
|---|---|---|---|
| `enabled` | bool | `true` | False = it cannot be taken. |
| `mode` | enum: auto \| physics \| kinematic \| climb | `"auto"` | auto = physics with a dynamic body, else kinematic. climb = it does not move: holding it moves the player (a hold on a wall, a ladder rung). |
| `nearGrab` | bool | `true` | Can be taken by hand (within the grabber's radius). |
| `farGrab` | bool | `true` | Can be taken with the far ray. |
| `attach` | bool | `false` | True = it sits in the hand at the attach point below (a tool, a weapon); false = as it was taken. |
| `attachPosition` | vec3 | `[0.0,0.0,0.0]` | The point of this thing that goes to the hand, in its own space (right hand, and the left one unless leftAttach). |
| `attachRotation` | vec3 | `[0.0,0.0,0.0]` | How the hand is turned at that point, in this thing's space, degrees. |
| `leftAttach` | bool | `false` | True = the left hand uses the two fields below; false = the right hand's, mirrored in X. |
| `leftAttachPosition` | vec3 | `[0.0,0.0,0.0]` | attachPosition for the left hand. |
| `leftAttachRotation` | vec3 | `[0.0,0.0,0.0]` | attachRotation for the left hand. |
| `secondHand` | enum: handOver \| steer \| scale \| none | `"handOver"` | What a second hand does: takes it over, steers it (rifle, bat, wheel: the first hand holds, the line between the hands turns it), scales it by the distance of the hands, or nothing. |
| `minScale` | float | `0.25` | Smallest scale two hands can give, times the scale it had before they first scaled it. Range 0.01..1000.0. |
| `maxScale` | float | `4.0` | Largest scale two hands can give, times the scale it had before they first scaled it. Range 0.01..1000.0. |
| `throwScale` | float | `1.0` | Speed of a throw of this thing, times the grabber's. Range 0.0..10.0. |
| `highlight` | bool | `true` | Draw it lighter while a hand could take it. |
| `originalScale` | float | `0.0` | Transform.scale.x before two hands first scaled it, which minScale and maxScale are times (0 = never). Read-only. |

## XRGrabber

Since 0.82.0.

Lets this entity grab XRGrabbable and XRMechanism things: on a hand of the headset (an XRTracked or XRHand child of the XROrigin) or, in a flat game, on a camera or player with a mouse or forward ray. docs/XR_INTERACTION.md.

| Field | Type | Default | Description |
|---|---|---|---|
| `enabled` | bool | `true` | False = it grabs nothing and lets go of what it holds. |
| `hand` | enum: auto \| left \| right \| none | `"auto"` | The headset hand that drives it. auto = the hand of the XRTracked or XRHand on this entity or above it; none = no headset hand (the entity's own pose and `action` or the left mouse button). |
| `action` | string | `""` | Input action that grabs (input.actions). Empty = the controller's grip button, or a pinch or fist of a bare hand; without a headset hand, the left mouse button. |
| `pointer` | enum: auto \| aim \| mouse \| forward | `"auto"` | Where the far ray goes: the hand's aim, the mouse through the camera, or this entity's forward (-Z). auto = aim with a headset hand, else mouse. |
| `toggle` | bool | `false` | True = one press takes and the next lets go (nothing has to be held down). False = holds while down. |
| `radius` | float | `0.12` | Reach of a near grab around the hand, metres. Range 0.0..5.0. |
| `distance` | float | `3.0` | Length of the far ray, metres. 0 = near grabs only. Range 0.0..1000.0. |
| `angle` | float | `6.0` | Half angle of the far ray's cone, degrees: how exactly one must point. Range 0.0..45.0. |
| `farGrab` | enum: pull \| hold | `"pull"` | What a far grab does: pull the thing to the hand, or hold it where it is and move it from there. |
| `strength` | float | `800.0` | Force of the hand on a body it holds, newtons (never more than 8 g of acceleration): a heavy body lags, one too heavy is not lifted and barely changes its motion when thrown. Range 0.0..100000.0. |
| `torque` | float | `60.0` | Torque of the hand on a body it holds, newton metres. Range 0.0..100000.0. |
| `throwScale` | float | `1.0` | Speed of a throw, times the hand's speed. 0 = drops. Range 0.0..10.0. |
| `breakDistance` | float | `0.8` | A held body that stays this far from where it should be (stuck behind a wall) is let go, metres. 0 = never. Range 0.0..100.0. |
| `haptics` | float | `0.3` | Strength of the buzz on grab and hover (0 = none). Range 0.0..1.0. |
| `held` | entity |  | The thing it holds now (empty = nothing). Set `give` or `drop` to change it. Read-only. |
| `heldPosition` | vec3 | `[0.0,0.0,0.0]` | Where the held thing is in the hand's frame, metres. Read-only. |
| `heldRotation` | vec3 | `[0.0,0.0,0.0]` | How the held thing is turned in the hand's frame, degrees. Read-only. |
| `memory` | arrayF32 | `[]` | Working numbers of the hold, kept for snapshots and saves. Read-only. |
| `released` | entity |  | A thing just let go that still overlaps the player's body: the two pass through each other until they part. Read-only. |
| `give` | entity |  | Write an entity here to put it in this grabber at the next step. |
| `drop` | bool | `false` | Write true to let go at the next step (no throw). |
| `hovered` | entity |  | What a grab now would take. Read-only. Runtime-only (not saved). |

## XRHand

Since 0.82.0.

Shows a hand of the headset's player: give it to a child of the XROrigin, one for each hand. With an Animator whose model is a skinned hand, its bones follow the 26 tracked joints (told apart by their names, or by `bones`); the model keeps its own size. Without an Animator the engine draws a hand of capsules it builds itself, in the entity's MeshRenderer (added if missing; give it one to choose colour and material). The entity is moved to the wrist every simulation step, and drawn at the newest pose of the frame. docs/XR.md, "Controllers and hands".

| Field | Type | Default | Description |
|---|---|---|---|
| `hand` | enum: left \| right | `"right"` | Which hand this is. |
| `whenLost` | enum: hold \| hide | `"hide"` | While the hand is not known: hide (inactive until it is back; an entity the game made inactive stays so) or hold (it stays where it was). |
| `controllers` | bool | `true` | Also show a hand while a controller is held: around the grip, closing with the trigger and the grip. Off: only a hand the headset itself sees (a game that draws its own controller models). |
| `bones` | json | `{}` | For a model whose bone names the engine does not know: an object from joint name (palm, wrist, thumbMetacarpal, thumbProximal, thumbDistal, thumbTip, and Metacarpal, Proximal, Intermediate, Distal, Tip of index, middle, ring, little) to the name of the model's bone. Only the ones that differ. |

## XRLocomotion

Since 0.82.0.

Moving the player, on the XROrigin entity: teleport, smooth movement, snap or smooth turn, climbing and the comfort vignette. With a CharacterController3D on the same entity the player collides: the capsule follows the head. The defaults are the comfortable ones. docs/XR_INTERACTION.md.

| Field | Type | Default | Description |
|---|---|---|---|
| `enabled` | bool | `true` | False = nothing moves the origin. |
| `move` | enum: none \| smooth | `"none"` | Smooth movement with the stick of moveHand. none = off (the comfortable choice). |
| `direction` | enum: head \| hand | `"head"` | Forward is where this points. |
| `moveHand` | enum: left \| right | `"left"` | Whose stick moves. |
| `speed` | float | `2.0` | Metres per second of smooth movement. Range 0.0..100.0. |
| `teleport` | bool | `true` | Teleport: push the stick of teleportHand forward to aim an arc, let go to move there. |
| `teleportHand` | enum: left \| right | `"right"` | Whose stick teleports. |
| `arcSpeed` | float | `7.0` | Launch speed of the arc, m/s: how far it reaches. Range 1.0..100.0. |
| `maxSlope` | float | `30.0` | Steepest ground one can land on, degrees. Range 0.0..90.0. |
| `teleportMask` | int | `-1` | Land only on colliders of these layers (a bit mask, like Collider3D.mask). -1 = any. |
| `teleportTags` | json | `[]` | Land only on entities with one of these tags. [] = any; not a list = nowhere. |
| `navMesh` | bool | `false` | Land only where the navigation mesh has a path to. |
| `fade` | float | `0.2` | Seconds of fade from black after a teleport (0 = none). Range 0.0..5.0. |
| `marker` | entity |  | Entity shown at the aimed landing place, turned as one will face. |
| `turn` | enum: none \| snap \| smooth | `"snap"` | Turning about the head with the stick of turnHand: in steps (comfortable) or smoothly. |
| `turnHand` | enum: left \| right | `"right"` | Whose stick turns. |
| `snapAngle` | float | `45.0` | Degrees of one snap turn. Range 1.0..180.0. |
| `turnSpeed` | float | `90.0` | Degrees per second of a smooth turn. Range 0.0..720.0. |
| `wall` | enum: push \| fade | `"push"` | Head leaning into a wall (needs a CharacterController3D): push the player back, or fade to black. |
| `climb` | bool | `true` | Allows climbing XRGrabbable things of mode climb. |
| `vignette` | float | `0.6` | Strength of the vignette that closes while the stick or a climb moves or turns the player (0 = off). Range 0.0..1.0. |
| `teleportRequest` | bool | `false` | Write true to teleport to teleportTo now. |
| `teleportTo` | vec3 | `[0.0,0.0,0.0]` | Where the player's feet go, world metres. |
| `teleportYaw` | float | `0.0` | Yaw the player faces after it, degrees (teleportTurn). |
| `teleportTurn` | bool | `false` | Also turn the player to teleportYaw. |
| `turnBy` | float | `0.0` | Write degrees to turn the player about the head (+ = left). |
| `moveBy` | vec3 | `[0.0,0.0,0.0]` | Write metres to move the player (with collisions) at the next step. |
| `recentre` | bool | `false` | Write true: the head comes back over the origin's place, facing the origin's forward. |
| `aiming` | bool | `false` | A teleport arc is out. Read-only. |
| `aimValid` | bool | `false` | The arc ends where one can land. Read-only. |
| `aimPoint` | vec3 | `[0.0,0.0,0.0]` | Where the arc ends. Read-only. |
| `aimYaw` | float | `0.0` | The yaw one will face. Read-only. |
| `turnLatched` | bool | `false` | A snap turn was made and the stick is still pushed. Read-only. |
| `fallSpeed` | float | `0.0` | Speed of the fall, m/s. Read-only. |
| `blocked` | bool | `false` | The head is past a wall the body cannot cross. Read-only. |
| `vignetteNow` | float | `0.0` | The vignette drawn now, 0..1. Read-only. |
| `darkened` | entity |  | The camera faded to black while blocked. Read-only. |
| `climbing` | entity |  | The grabber that climbs now. Read-only. |
| `navWarned` | bool | `false` | The missing navigation mesh was reported. Read-only. Runtime-only (not saved). |

## XRMechanism

Since 0.82.0.

A lever, wheel, slider, door, push button or dial that hands move within real limits: put it on a body with a Joint3D (hinge for lever, wheel, door and dial; slider for slider and button). It gives `value` 0..1 and `step`, and a script that writes `value` moves it. docs/XR_INTERACTION.md.

| Field | Type | Default | Description |
|---|---|---|---|
| `enabled` | bool | `true` | False = hands and `value` do not move it. |
| `kind` | enum: lever \| wheel \| slider \| door \| button \| dial | `"lever"` | What it is. button = pressed by a finger (or a use ray), not grabbed, and springs back; dial = settles on a step when let go. |
| `value` | float | `-1.0` | 0 at the joint's lowerLimit, 1 at its upperLimit (without limits: turns for a hinge, metres for a slider). Write it to move the mechanism there; -1 before the first step = it starts where the joint is. |
| `steps` | int | `0` | Number of positions (2 or more) for `step`; 0 = continuous. Range 0..10000. |
| `returns` | bool | `false` | True = goes back to `rest` when nothing holds it (a button does). |
| `rest` | float | `0.0` | The value it returns to. |
| `friction` | float | `5.0` | Force (N m for a hinge, N for a slider) that keeps it where it was left, so it does not drift or shake; of a button or with returns, the spring's. Range 0.0..100000.0. |
| `strength` | float | `50.0` | Force with which a hand or a written value moves it. Range 0.0..100000.0. |
| `speed` | float | `3.0` | How fast a written value or the spring moves it, value per second. Range 0.0..1000.0. |
| `pressAt` | float | `0.7` | value at which `pressed` becomes true. Range 0.0..1.0. |
| `releaseAt` | float | `0.3` | value at which `pressed` becomes false again (below pressAt; above it, it counts as pressAt). Range 0.0..1.0. |
| `tick` | float | `0.1` | A buzz in the hand every this much value, when steps is 0 (0 = none). Range 0.0..100.0. |
| `haptics` | float | `0.2` | Strength of those buzzes (0 = none). Range 0.0..1.0. |
| `step` | int | `0` | The step it is at (0..steps-1). Read-only. |
| `pressed` | bool | `false` | True between pressAt and releaseAt, with hysteresis. Read-only. |
| `shown` | float | `-1000.0` | The value the engine last wrote. Read-only. |
| `target` | float | `0.0` | Where a written value drives it. Read-only. |
| `driving` | bool | `false` | True while a written value is moving it. Read-only. |
| `motorOn` | bool | `false` | The engine drives the joint's motor. Read-only. |

## XROrigin

Since 0.82.0.

Where the player of a headset stands: the entity's place is the headset's tracking origin, and its Transform (and its parents') moves, turns and scales the player (the same number in x, y, z: 10 makes a giant, whose eyes are also ten times as far apart). Put the Camera on a child entity: while a headset or xr.simulate is on, the engine writes the head's pose into that child's Transform every simulation step, so scripts, sounds and physics queries read it there; move the player by moving this entity, never the camera. Without a headset nothing is written and the camera is an ordinary camera. docs/XR.md.

| Field | Type | Default | Description |
|---|---|---|---|
| `camera` | entity |  | The entity (below this one, with a Camera) that is the player's head. Empty = the first active Camera below. |
| `space` | enum: floor \| stage \| local | `"floor"` | Where the origin is wanted: floor (on the floor under the player), stage (the middle of the room the player marked, on its floor), local (at the height of the head when the session started: a seated game, so place this entity where the head should be). A runtime that lacks it gives the nearest one (xr.info). Read when a session starts. |
| `heightWithoutFloor` | float | `1.6` | Metres added to the head's height when the runtime has no floor (space floor or stage), so a standing game still stands. Range 0.0..3.0. |
| `heightOffset` | float | `0.0` | Metres added to the height of the head and hands: seated play of a standing game, or a calibration (game.xr.calibrate). Range -3.0..3.0. |
| `nearClip` | float | `0.0` | Near clip of the two eyes, metres (times the origin's scale), when a headset's views need another than the head camera's; 0 = the camera's. Range 0.0..10.0. |
| `farClip` | float | `0.0` | Far clip of the two eyes, metres (times the origin's scale); 0 = the camera's. Range 0.0..100000.0. |
| `uiDistance` | float | `0.0` | Metres in front of the origin of a flat panel that shows the screen-space UI to both eyes: 1.2 times as wide as it is far, at heightWithoutFloor (at the origin's height with space local), fixed to the origin and not to the head. 0 = the eyes get no screen-space UI (the window still shows it). Range 0.0..100.0. |
| `uiLayer` | enum: auto \| off | `"auto"` | How the uiDistance panel reaches the headset: auto = as a layer of the runtime's own (a quad), which the headset samples once instead of twice, where the session takes the engine's images and the items can be drawn on their own (no multiply blend or 2D effect among them); off = drawn into the two eyes. xr.info uiLayer says which way it went and why. |
| `screenEffects` | bool | `false` | Also draw on the eyes the effects they leave out by default because the two pictures would not agree: depth of field, motion blur, film grain, vignette, chromatic aberration, lens distortion, radial blur and sun shafts. |
| `background` | enum: scene \| passthrough | `"scene"` | What is behind the things of the scene for the player of a headset: scene (the sky or the camera's clearColor) or passthrough (the real world: no sky is drawn). A headset that cannot see through, and a game without a headset, draw the scene (xr.info says which). docs/XR_MIXED_REALITY.md. |
| `realOcclusion` | bool | `true` | In mixed reality (background "passthrough"), real things nearer than a virtual one hide it, where the headset or browser measures how far they are (factoria.json "xr": {"depth": true}; xr.simulate "depth"). Elsewhere only the RealSurfaces of the scene hide things, the RealRoom's among them. |
| `realOcclusionHands` | bool | `true` | With realOcclusion, the player's own hands hide virtual things too. false cuts them out of the measured depth, for a game that draws hands or tools in their place. Not every device can (xr.info environmentDepth.handsCanBeLeftOut): there the hands go on hiding. |
| `lightEstimation` | bool | `false` | In mixed reality, light the scene as the room is lit where the headset or browser estimates it: its ambient colour becomes SceneSettings.ambientLight and its main direction, colour and strength the scene's directional light. Drawing only: nothing of the scene changes, and its own light is back when the estimate is lost. A browser gives one with factoria.json "xr": {"light": true}; xr.simulate "light" gives one anywhere. |

## XRSocket

Since 0.82.0.

A place that takes a thing: a holster, a slot, a lock for a key. An XRGrabbable that is let go (or flies) into it and matches is moved into place and stays until a hand takes it. docs/XR_INTERACTION.md.

| Field | Type | Default | Description |
|---|---|---|---|
| `enabled` | bool | `true` | False = takes nothing and lets go of what it has. |
| `radius` | float | `0.1` | How close the thing's origin has to come, metres. Range 0.0..100.0. |
| `tags` | json | `[]` | Takes only things with one of these tags, e.g. ["ammo"]. [] = any; not a list = none. |
| `layer` | int | `-1` | Takes only things whose Collider3D.layer is this number. -1 = any. Range -1..31. |
| `only` | entity |  | Takes only this thing (the one key of this lock). Empty = any. |
| `snapTime` | float | `0.15` | Seconds it takes to move the thing into place. Range 0.0..10.0. |
| `locked` | bool | `false` | True = what is in it cannot be taken out. |
| `preview` | entity |  | Entity switched on while a hand holds a thing that would go in (a ghost of it), else off. |
| `holds` | entity |  | The thing in it now; saved with the scene and save games. |
| `progress` | float | `0.0` | 0..1: how far the thing has moved into place. Read-only. |
| `fromPosition` | vec3 | `[0.0,0.0,0.0]` | Where the thing entered, for the move into place. Read-only. |
| `fromRotation` | vec3 | `[0.0,0.0,0.0]` | How it was turned when it entered, degrees. Read-only. |
| `captured` | entity |  | The thing fromPosition was taken from: a `holds` written by a script moves in from where it is. Read-only. |
| `released` | entity |  | A thing just taken out that still overlaps what carries the socket: they pass through each other until they part. Read-only. |

## XRTracked

Since 0.82.0.

Keeps this entity at a hand (or the gaze) of the headset's player: give it to a child of the XROrigin and put a controller model, a tool or a pointer on it. Every simulation step the engine writes the tracked pose into its Transform (position and rotation, never scale), so scripts and physics read it there; drawing uses the newest pose of the frame. Without a headset nothing is written. -Z of an aim pose is the ray. docs/XR.md, "Controllers and hands".

| Field | Type | Default | Description |
|---|---|---|---|
| `track` | enum: leftHand \| rightHand \| gaze | `"rightHand"` | What to follow: the left or right hand (its controller, or the hand itself with hand tracking), or where the eyes look (factoria.json "xr": {"eyeGaze": true}). |
| `pose` | enum: grip \| aim \| palm \| poke | `"grip"` | Which point of the hand: grip (where the hand holds: a tool, a controller model), aim (the pointer ray), palm (the middle of the palm; grip with a controller), poke (the tip of the index finger; the aim pose with a controller). Ignored for gaze. |
| `whenLost` | enum: hold \| hide | `"hold"` | While the pose is not known (controller asleep, hand out of sight): hold (it stays where it was) or hide (inactive until it is back; the engine only switches on what it switched off itself, so an entity the game made inactive stays so). |

