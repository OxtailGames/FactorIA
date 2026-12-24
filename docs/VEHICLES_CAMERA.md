# The follow camera

`FollowCamera` on a camera entity follows any entity in 3D: a character, a car, a boat, a plane. It moves the camera in
the fixed step, after the physics, and the engine interpolates it with its target, so it is steady at any refresh rate.
A 2D game follows with `CameraFollow2D` instead.

```json
{"id": "cam", "components": {
    "Transform": {},
    "Camera": {"projection": "perspective", "fov": 60},
    "FollowCamera": {"target": "car", "offset": [0, 2.2, 6], "speedFov": 12, "lookAhead": 0.15}}}
```

## Modes

| `mode` | Where the camera is |
|---|---|
| `chase` (default) | `offset` (right, up, back) behind the target's heading, plus `yaw` degrees round it. |
| `orbit` | `offset` turned by `yaw` and `pitch`, whatever way the target faces. `inputActions` turns it. |
| `fixed` | `offset` in world axes: an isometric or top view that only travels. |

It looks at the target plus `lookOffset`.

`inputActions` names the project's actions for `orbit`: `{"left": "cam_left", "right": "cam_right", "up": "cam_up",
"down": "cam_down"}`, and `"player"` (0 to 3) to read one player's. They turn `orbitSpeed` degrees a second. `pitch` is
kept in -80..80; positive looks down.

## How it moves

| Field | Default | What it does |
|---|---|---|
| `smoothing` | 0.15 | Seconds of the spring that lets the target pull ahead when it speeds up, brakes or turns sharply. At a steady speed the camera never trails. 0 = rigid. |
| `heightSmoothing` | 0.1 | The same spring for the height: it hides bumps. |
| `turnSmoothing` | 0.3 | Seconds to come round behind a target that turned. |
| `followPitch` | false | Tilt with the target's nose (a plane, a steep road). |
| `velocityHeading` | 0 | 0 = behind where the target faces, 1 = behind where it goes (a drifting car, a boat). In reverse it stays behind where the target faces. |
| `lookAhead`, `maxLookAhead` | 0.15, 3 | Look this many seconds ahead of a moving target, at most so many metres. |
| `speedFov`, `speedFovAt` | 0, 40 | Degrees added to the `Camera`'s `fov` at that speed (m/s). |

A target that jumps more than 20 m in a step is a teleport: the camera goes with it without a swing.

## Walls

With `avoidObstacles` (default) a sphere of `radius` is cast from the target to the camera against the layers of
`collisionMask`; the body the target is part of is passed through. A trailer is another body: give it a layer the
mask leaves out, or the camera comes in front of it. The camera never goes beyond what the sphere hits. A
wider sphere sees an obstacle coming, so it starts to move in before it has to, and it goes back out over
`returnSmoothing` seconds.

The other fields are its state (`started`, `arm`, `velocity`...), saved with the scene so that a loaded game goes on as
it was. A new `target` puts the camera in place at once, with no swing from one to the other.
