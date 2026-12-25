# Hands on things: grab, sockets, mechanisms and moving around

Five components give a game the usual ways of touching its world. They work with controllers, with bare hands and with
one hand, and the grab also works in a flat game with a mouse or a gamepad. Nothing here needs a script; scripts add to
it. The headset side (starting a session, poses, actions, `xr.simulate`) is in [docs/XR.md](XR.md).

| Component | Goes on | What it does |
|---|---|---|
| `XRGrabber` | a hand, or a camera of a flat game | takes, holds, throws |
| `XRGrabbable` | a thing | can be taken |
| `XRSocket` | a place | takes a thing that fits and keeps it |
| `XRMechanism` | a jointed body | lever, wheel, slider, door, button, dial |
| `XRLocomotion` | the `XROrigin` | teleport, walk, turn, climb, comfort |

`docs.components {"name": "XRGrabber"}` lists every field of one. In the editor, right-click in the Hierarchy, "Create
interaction", makes a ready player or thing; the Scene view draws a selected thing's attach points and a selected
socket's reach.

## A player and a thing to take

```json
{"format": "factoria.scene/1", "entities": [
  {"id": "player", "components": {"Transform": {}, "XROrigin": {}, "XRLocomotion": {},
                                  "CharacterController3D": {"radius": 0.2, "height": 1.7, "center": [0, 0.85, 0]}},
   "children": [
    {"id": "head", "components": {"Transform": {}, "Camera": {"projection": "perspective"}}},
    {"id": "rightHand", "components": {"Transform": {}, "XRTracked": {"track": "rightHand"}, "XRGrabber": {}}},
    {"id": "leftHand", "components": {"Transform": {}, "XRTracked": {"track": "leftHand"}, "XRGrabber": {}}}]},
  {"id": "floor", "components": {"Transform": {"position": [0, -0.5, 0]}, "Collider3D": {"size": [20, 1, 20]}}},
  {"id": "box", "components": {"Transform": {"position": [0, 1, -0.5]}, "Collider3D": {"size": [0.2, 0.2, 0.2]},
                               "RigidBody3D": {"mass": 1}, "XRGrabbable": {}}}
]}
```

An `XRHand` draws a hand: give it an entity of its own below the origin, next to the tracked one (both move their
entity, so do not put the two on one).

## Grab

The grip button, a pinch or a fist takes what is within `radius` of the hand, else what the ray points at within
`distance` and `angle` with nothing in front (a far thing comes to the hand, or with the grabber's `farGrab: "hold"` is
moved from where it is). `action` names an input action to use instead; `toggle` takes with one press and lets go with
the next, for a player who cannot hold a button down. A hand whose pose is lost keeps what it holds, and the thing
stays where it is until the hand is back (a body too heavy for `strength` sinks, as it does in a tracked hand). A grabber the game disables (or whose entity it deactivates) lets go without
a throw.

- A thing with a dynamic `RigidBody3D` is pulled by a limited force and torque (`strength`, `torque`): it stops at
  walls, does not push its holder, a heavy one lags, and one that stays `breakDistance` away from the hand is let go.
- A thing without one, or with `mode: "kinematic"`, follows the hand exactly.
- `mode: "climb"` does not move: pulling on it moves the player (`XRLocomotion.climb`).
- `attach` puts the thing in the hand at `attachPosition` and `attachRotation` (a tool, a weapon); the left hand gets
  the mirror unless `leftAttach`. Without `attach` it is held as it was taken.
- `secondHand`: `handOver` (default), `steer` (rifle, bat, wheel: the line between the hands turns it), `scale` (the
  distance of the hands, within `minScale` and `maxScale` times the size it had before two hands first scaled it) or
  `none`. When the first hand lets go or is disabled, the second keeps it.
- Letting go throws with the fastest of the last steps, spin included, times `throwScale` of the hand and the thing. A
  dynamic body gains only what `strength` and `torque` can give its mass in that time: a heavy one is hardly thrown.
- A thing let go inside its holder's body passes through it until the two are apart.

`held` says what a hand has. Write `give` to put a thing in it, `drop` to let go.

On Apple Vision Pro a hand points from afar only while it pinches: the pinch takes what the eyes looked at when it
began, moving the hand moves it, and opening the fingers lets go
([XR.md](XR.md#apple-vision-pro-hands-and-look-and-pinch) (repository only, not in the binary)).
Nothing is hovered before the press, so `xr.hover` comes with it: do not make a thing's highlight the only sign that it
can be taken. Panels of the world are pressed, dragged and clicked the same way.

## Sockets

`XRSocket` takes an `XRGrabbable` that comes within `radius` while no hand holds it, moves it into place in `snapTime`
seconds and keeps it until a hand takes it (never while `locked`). `tags`, `layer` and `only` say what fits. `preview`
is an entity switched on while a hand holds a thing that would go in. `holds` is saved with the scene and save games,
and a scene may start with something already in it; writing it brings the thing in from where it is. A `tags` that is
not a list takes nothing (`factoria validate` says so).

What is in a socket does not collide with what carries the socket (a gun's magazine and the gun, a belt's knife and the
player) nor with whoever holds that; taken out, it still passes through them until it is clear of them.

## Mechanisms

Put `XRMechanism` on a dynamic body with a `Joint3D`: a `hinge` for `lever`, `wheel`, `door` and `dial`, a `slider` for
`slider` and `button`. The joint's limits are the travel. A grabber takes it as it takes a thing, and the hand moves it
about the hinge or along the slider; a button is pressed by the finger (or used with the ray).

```json
{"id": "lever", "components": {
  "Transform": {"position": [0.5, 1, -0.5]}, "Collider3D": {"size": [0.06, 0.4, 0.06]},
  "RigidBody3D": {"mass": 1}, "XRMechanism": {"kind": "lever"},
  "Joint3D": {"type": "hinge", "anchor": [0, -0.2, 0], "axis": [1, 0, 0],
              "useLimits": true, "lowerLimit": -45, "upperLimit": 45}}}
```

- `value` is 0 at the lower limit and 1 at the upper one; write it and the thing moves there. The default, -1, starts
  where the joint is.
- `steps` (2 or more) also gives `step`; a `dial` settles on a step when let go.
- `pressed` turns true at `pressAt` and false again at `releaseAt`, so it does not flicker (a `releaseAt` above
  `pressAt` counts as `pressAt`).
- `returns` (a button always does) goes back to `rest`; otherwise `friction` keeps it where it was left.
- The hand buzzes at each step, or every `tick` of the value, and when `pressed` changes.
- Disabling it leaves the joint to its `friction`.

## Moving the player

`XRLocomotion` on the `XROrigin`. The defaults are the careful ones: teleport and snap turn, smooth movement off.

- **Teleport**: push the stick of `teleportHand` forward to aim an arc, turn the stick to choose where to face, let go.
  One lands only on ground flatter than `maxSlope` with room for the whole capsule (other characters take room too),
  and as asked on the layers of `teleportMask`, the tags of `teleportTags` (not a list: nowhere) and, with `navMesh`,
  where a path leads from the player's feet (without a navmesh, nowhere; the log says so once). The arc passes through
  what the player carries. `marker` is an entity shown at the landing place.
- **Smooth movement** (`move: "smooth"`): the stick of `moveHand`, forward where the head or the hand points.
- **Turn**: `snap` in steps of `snapAngle`, `smooth` at `turnSpeed`, or `none`; always about the head, and not while
  the same stick aims a teleport.
- **Body**: with a `CharacterController3D` on the same entity the player collides and falls, and the capsule follows the
  head. Leaning into a wall pushes the player back (`wall: "push"`) or fades to black (`"fade"`).
- **Vignette**: `vignette` closes the edges of the picture while the stick or a climb moves or turns the player.
- **Seated play**: `game.xr.calibrate(1.7)` sets `XROrigin.heightOffset` so the eyes are 1.7 m high (in the player's
  own metres when the origin is scaled); `recentre` brings the head back over the origin.

Walking and teleporting need a controller's stick. With bare hands or one controller, give the game buttons or places
that write `teleportRequest` with `teleportTo`, `turnBy` or `moveBy`, or set `moveHand`, `teleportHand` and `turnHand`
to the hand there is.

## Scripts and events

A script on the thing, or on the hand, hears:

| Method | When |
|---|---|
| `onHover(by, on)` | a hand could now take it, or no longer |
| `onGrab(other)`, `onRelease(other)` | taken, let go (`other` = the hand on the thing, the thing on the hand) |
| `onSocket(other)`, `onUnsocket(other)` | into and out of a socket, on both |
| `onValue(by, value)` | a mechanism's value changed |
| `onPress(by, pressed)` | a mechanism crossed `pressAt` or `releaseAt` |
| `onTeleport(by, point)` | on the player, after a teleport (`by` is null) |

The same come to `game.on` as `xr.hover`, `xr.grab`, `xr.release`, `xr.socket`, `xr.unsocket`, `xr.value`, `xr.press`
and `xr.teleport`, with `{by, value}` as data. A thing with `highlight` is also drawn lighter while a hand could take it.

`game.xr` acts for the player: `grab("right", "box")`, `release("right")`, `holding("left")`, `teleport([x, y, z],
yaw)`, `turn(degrees)` (+ = left), `move([x, y, z])`, `recenter()`, `calibrate(eyeHeight)`.

### The player's options

An options menu reads `game.xr.comfort` (move, direction, moveHand, speed, teleport, teleportHand, turn, turnHand,
snapAngle, turnSpeed, wall, vignette) and writes it with `game.xr.setComfort({turn: "smooth"})`, which applies it and
keeps it in the player's storage (`xr.comfort`). Call `game.xr.restoreComfort()` when a scene with the player starts.

## Flat games

Put an `XRGrabber` on the camera (or the player): without a headset the left mouse button (or `action`, so a gamepad
button) takes what the mouse points at; `pointer: "forward"` aims along the entity's -Z, for a gamepad or a first-person
crosshair. With the grabber's `farGrab: "hold"` a far thing stays at its distance and follows the camera.

## Testing

`xr.simulate` moves the hands and presses their controls, so a test or an AI plays without a headset. A `path` changes
the controls gradually: set `grip` in a call of its own before moving.

```json
{"hands": {"right": {"position": [0, 1, -0.5], "grip": 1}}}
```

Then read `held`, `value` or `holds` with `scene.get_entity`, and compare `game.state_hash` of two runs: everything here
runs on the fixed step from the recorded input, and snapshots and rewind restore what is held.

## Over the network

In a `replicate` session each player has a rig of its own: an entity with `XROrigin` and `Networked`, its camera and
hands under it, given to that player. A machine's headset, actions and hands drive only its own rig; a rig of another
player (one not given to anybody yet included, on a client) takes no head or hand pose and grabs, teleports and walks
nothing there. Spawn one for each player who joins (`prefabs/vr_player.prefab.json`):

```json
{"format": "factoria.prefab/1", "entity": {"name": "VrPlayer", "components": {
  "Transform": {}, "XROrigin": {}, "XRLocomotion": {"move": "smooth"},
  "CharacterController3D": {"radius": 0.2, "height": 1.7, "center": [0, 0.85, 0]},
  "Networked": {"relevance": "always"}},
 "children": [
  {"name": "Head", "components": {"Transform": {}, "Camera": {"projection": "perspective"}}},
  {"name": "Right", "components": {"Transform": {}, "XRTracked": {"track": "rightHand"}, "XRGrabber": {}}},
  {"name": "Left", "components": {"Transform": {}, "XRTracked": {"track": "leftHand"}, "XRGrabber": {}}}]}}
```

from a script on an entity of the scene (`scripts/rules.js`):

```js
import { Behaviour, game, net, world } from "factoria";

export default class Rules extends Behaviour {
  static runsOn = "server";
  seated = new Set();
  onStart() {
    if (!net.dedicated) this.seat(0);
    for (const peer of net.peers) this.seat(peer);
    game.on("netJoined", ({ peer }) => this.seat(peer));
    game.on("netLeft", ({ peer }) => this.seated.delete(peer));
  }
  seat(peer) {
    if (this.seated.has(peer)) return;
    this.seated.add(peer);
    const rig = world.spawnPrefab("prefabs/vr_player.prefab.json", { position: [this.seated.size, 0, 0] });
    if (peer !== 0) net.setOwner(rig, peer);
  }
}
```

Give the head and the hands something to be seen by (a `MeshRenderer`, or an `XRHand` on an entity of its own below the
rig): what is under the rig is shown to the others where its player has it.

### Who moves a rig

The player who owns it. Its machine sends, at the rig's `Networked.rate` (20 times a second unless set) and without
resending what is lost, the origin's pose, the poses the head camera, the `XRTracked` entities and the `XRHand` wrists
have below the origin, and which of them are tracked. So `XRLocomotion`, or a script that moves the origin, works on the
player's own machine with no delay. The server writes the poses in its copy and passes them on; the other players
interpolate them like any networked `Transform`. A player who joins late is told within a second.

- The server checks what it is told: finite numbers, the head and hands within `rigMaxReach` of the origin (5 m), and
  an origin no faster than `rigMaxSpeed` (20 m/s), with up to a second and a half of it saved up for a teleport (30 m).
  Both are options of `net.host` and of the project's `net.server`; 0 is no limit. A refused pose puts the rig back
  where the server has it, and the log says it once for each player.
- Only time gives back what was saved up: it is whole when the server first hears of a rig and when its game places it.
  What a player's machine says of its rig past three times its rate (60 messages a second at least) is dropped and
  counted in `refusedCalls` of `net.info`.
- The server does not check the rig against walls or anything else solid: a modified client walks through them. A game
  that minds has its own server script check where the players are.
- A server script still places a rig (a respawn, a door): moving or turning the origin there wins over what the player
  said before. A script that moves it in every step carries the player, whose head and hands go on being heard. On a
  rig with `predict`, only a jump of more than a metre in one step counts, since the server's smaller moves are the twin
  of the player's own; `predict` changes nothing else for a rig.
- A rig under another entity (a seat in a vehicle, a lift) is told, checked and written from its nearest ancestor with
  `Networked`, in that one's turn: the ride does not count against `rigMaxSpeed`, and the others see the player on it
  wherever they have it. The server's game is what parents a rig (`setParent` in a server script); a pose from under
  another parent than the server has it under is not taken, and not held against the player, until the two agree. An
  ancestor without `Networked` cannot be named: a rig with no other is told in world coordinates, which is right while
  its ancestors stand still. One that moves carries nobody there, so give it a `Networked`.
- A headset taken off stops the hands being tracked (`XRTracked.whenLost`), and the rig stays where it is.
- Not sent: buttons, sticks, triggers, fingers (a hand of capsules shows as open) and the gaze's direction, unless an
  `XRTracked` follows the gaze. What the others should see of them goes in script fields.
- Each rig costs about 70 bytes a message from its player and 45 to each other player: at 20 a second, 1.4 kB/s up and
  0.9 kB/s down for each rig seen, before the transport's own headers.
- A child of the rig with a `Networked` of its own stays its player's unless that child names another owner.

### Passing things

A thing to be handed around carries `XRGrabbable` and `Networked` (with `Transform.position` and `Transform.rotation`
among its fields). In a `replicate` session a grab asks for it first: `held` says it at once, nothing in the world changes
until the answer is yes, and a refusal lets go.

- The server decides. It says yes when the thing is free, within reach of something the player owns (`grabReach` of
  `net.host`, default 6 m, 0 for no limit) and not in a socket that is locked. A player may have 8 things at once.
- While a player holds it, the thing is that player's (`Networked.owner`): the machine with the hand says where it is.
  Thrown, it stays that player's until it comes to rest (5 s at most) and flies on without a jump; then it is again
  whose it was. A hand catches it in the air only within `grabReach`, and the server does not believe a flight faster
  than 50 m/s from where it was let go.
- A second player takes it out of the first one's hand if `secondHand` is `handOver` (the default), and the first hand
  lets go (`onRelease`). With any other `secondHand` a held thing is refused to another player: two-hand steering and
  scaling are for the two hands of one player.
- A player who leaves lets go. What was its own follows `Networked.onOwnerLeft`; what it only held goes back to whose it
  was. A connection that is lost lets go too. On a host migration what was in a hand is its owner's again, and a hand
  that still has it asks the new server for it.
- A socket takes only what its own machine places: what a player lets go inside another player's socket is taken by the
  server's once the thing is the server's again, and a socket forgets what another player draws from it.
- A socket on the player's own rig (a holster, a belt) goes on placing what is in it while no other player has it, so it
  keeps up with the player. The server's copy of that socket takes the thing only if it was let go within its `radius`;
  otherwise the others see it where it was let go. Once the server shows it somewhere else for half a second (its own
  script moved it, or the player walked off from where it was let go), the player's socket forgets it too.
- A game with its own `Engine::set_xr_ownership` keeps it, and the session does not touch it.

Limits: only a grabbable that is carried is shared. A lever, a door, a wheel or anything climbed stays as each machine
leaves it, and so does a grabbable without `Networked`. A `rollback` or `lockstep` match has no headset (docs/XR.md,
"Multiplayer").
