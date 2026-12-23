# Vehicles

A wheeled vehicle is a `RigidBody3D` with a `Vehicle` component and one child entity with a `Wheel` component per
wheel. This page says what the two components hold, how the numbers are used and what the ground does to them.

**Status:** the components, their maths, their checks and the ground surfaces are in the engine. The step that drives a
vehicle in Play is not in yet: a `Vehicle` does not move by itself.

## A car

```json
{"id": "car", "components": {
    "Transform": {"position": [0, 0.6, 0]},
    "RigidBody3D": {"mass": 1400},
    "Collider3D": {"size": [1.8, 0.8, 4.0]},
    "Vehicle": {"inputActions": {"throttle": "accelerate", "brake": "brake", "steerLeft": "left", "steerRight": "right"}}},
 "children": [
    {"id": "wheelFL", "components": {"Transform": {"position": [-0.8, -0.28, -1.3]}, "Wheel": {}}},
    {"id": "wheelFR", "components": {"Transform": {"position": [0.8, -0.28, -1.3]}, "Wheel": {}}},
    {"id": "wheelRL", "components": {"Transform": {"position": [-0.8, -0.28, 1.3]}, "Wheel": {}}},
    {"id": "wheelRR", "components": {"Transform": {"position": [0.8, -0.28, 1.3]}, "Wheel": {}}}]}
```

The defaults are a mid-size front-wheel-drive car: 260 Nm, about 130 kW at 5500 rpm, six automatic gears. Forward is
the vehicle's -Z, right is +X; a positive steering angle turns right.

A wheel belongs to the nearest entity above it that has a `Vehicle`, at any depth. Its `Transform` is where the centre
of the wheel is with the vehicle standing still. `visual` names the model that shows it, another entity than the wheel
and the vehicle.

The fields of each component, with their ranges and defaults, are in the component reference (`Vehicle`, `Wheel`).

## Making one with `vehicle.create`

```json
vehicle.create {"model": "assets/car.glb", "preset": "sportsCar", "feel": "arcade", "position": [0, 0, 0]}
vehicle.create {"entity": "player_car", "preset": "offRoad"}
vehicle.create {"preset": "lorry", "name": "truck"}
```

What it starts from:

- **A model** (`model`, or an `entity` whose `MeshRenderer` shows a `.glb`/`.gltf`). The wheels are objects of their
  own in the file. The command writes `body.glb` and one `.glb` per wheel into `dir` (default `assets/vehicles/<name>`)
  and builds the entity from them. The model itself is only read. Materials are kept, and the textures packed inside the
  model are written into `dir` too. A texture the model keeps in a file of its own is not copied: the new files point at
  it, and one outside the project is left out with a warning. Skins, animations, cameras and lights are not carried
  over. Only glTF is split: any other mesh on the entity stays as it is, with a warning.
- **An entity with parts as children** (`entity` with mesh children). Nothing is written to disk: each wheel's parts move
  under a new pivot, which the `Wheel` names as its `visual`. A model that a child shows is not split from above: when
  the child shows `model`, or (with no `model`) a glTF with wheels in it, the error says which `entity` to pass.
- **Nothing** (no `model`, and no `entity` or an empty one). It builds the preset's vehicle out of cubes and cylinders.

The result has `RigidBody3D`, a box `Collider3D`, `Vehicle`, one child with a `Wheel` per wheel (`wheel_fl`, `wheel_fr`,
`wheel_rl`, `wheel_rr`; `wheel_f`, `wheel_r` for a motorbike; `wheel_a1l`, `wheel_a1r`... with three axles or more) and,
for the lorry, a `hitch` child at the back that marks where a trailer goes (no trailers are simulated). The vehicle
faces -Z. A new one stands with its origin on the ground under the middle of its wheels.

How it reads a model:

- A wheel is found by name (wheel, tyre, rim, rueda, roue, Rad, ruota, roda, koło and others) or, without names, by
  shape: a round part about an axle, near the bottom. Parts with one centre (tyre, rim, hub) are one wheel. Spare
  wheels, steering wheels, flywheels, wheel arches and whatever sits higher than the road wheels are left out. A name
  that says one of these counts for what hangs below the part too, unless that is most of the car (a root called
  `Spare_Parts_Truck` still has its wheels).
- Radius and width are measured, and so are track and wheelbase.
- The front comes from names (front, rear, FL, delantera, avant, headlight...). With nothing that says, a model is taken
  to face +Z, the glTF convention, and child parts to face -Z.
- The mass is the preset's, scaled by the volume of the model (of the simple shapes: by `scale`).
- The warnings of the glTF reader (a texture left out, morph targets read in their base shape...) are in `warnings`.

The result says what it found (`wheels` with the parts each came `from`, `mass`, `centerOfMass`, `wheelbase`, `track`,
`body`, `forward`), what it guessed (`guessed`, each line with the argument or field that changes it), what it left
alone (`ignored`) and `warnings`. To correct it: `wheels` (names of the parts that are wheels, at least two),
`forward` (`+x`, `-x`, `+z`, `-z`; the axles must run across it), `scale` (0.01 for a model in centimetres), `mass`.
`dryRun` returns all of this and writes nothing. A model whose wheels are not separate objects is an error that lists
the parts it has: split them in the modelling tool.

`replace` makes again a vehicle this command made, or gives a `Vehicle` without wheels its wheels. It keeps the `scale`,
`forward` and folder of before unless they are given (or `model` names another model), and on a vehicle made from child
entities it first puts the wheel parts back under the parents they had.

A file that differs is written over only with `replace`, and only when it is this vehicle's: the command made it from the
same model, and it is in the folder this entity already uses or in one that no other entity, scene or prefab names. A
file the command did not write is never written over. When the default folder holds another vehicle's files (two models
called `car.glb`, or one model at two sizes) the new ones go to `<name>_2`, `<name>_3`..., and the result says so; a
`dir` you give that holds them is an error. Undo is the list of calls in the result's `undo`; they put the entities back
and leave the written files on disk.

**The collider and the centre of mass.** The centre of mass is the centre of the `Collider3D`, so the box is made
symmetric about it. It does not reach the road, but it is often much lower than the body (the roof may not collide)
and, when the weight is not in the middle, it stops short of one end of the car. Make it larger by hand where a
collision matters more than the balance.

## Presets and feels

| `preset` | Mass (kg) | Wheel radius (m) | Track / axles | Drive | Gears | Peak torque (Nm) | Suspension (Hz) | Tyre |
|---|---|---|---|---|---|---|---|---|
| `cityCar` | 1150 | 0.30 | 1.50 / 2 | front | 6 | 220 | 1.6 | `road` |
| `sportsCar` | 1350 | 0.33 | 1.62 / 2 | rear | 6 | 460 | 2.2 | `sport` |
| `offRoad` | 2100 | 0.40 | 1.65 / 2 | all | 6 | 500 | 1.4 | `offroad` |
| `van` | 2300 | 0.34 | 1.70 / 2 | rear | 6 | 400 | 1.7 | `road` |
| `lorry` | 9000 | 0.52 | 2.05 / 3 | rear | 8 | 2000 | 1.9 | `truck` |
| `motorbike` | 270 | 0.31 | one line | rear | 6 | 105 | 1.9 | `motorbike` |
| `kart` | 160 | 0.135 | 1.05 / 2 | rear | 1 | 22 | 4.5 | `kart` |

The sizes are those of the preset's own shapes; on a model they are measured, and the engine, brakes and anti-roll bars
are scaled to its mass and wheels. A motorbike is two wheels in line: these numbers do not keep it upright by
themselves.

`feel` goes over any preset: `balanced` (the preset as written), `arcade` (more grip and roll stiffness, quicker
steering that keeps more lock at speed, faster gear changes) or `simulation` (less grip and roll stiffness, slower
steering with more lock at speed, slower gear changes).

## Changing the tuning: `vehicle.apply_preset`

```json
vehicle.apply_preset {"entity": "player_car", "feel": "simulation", "keep": ["gears", "Wheel.tyreGrip"]}
```

It sets the fields a preset owns on the `Vehicle` and its `Wheel`s (engine, gearbox, drive, steering, air, suspension,
brakes, tyres), scaled to the vehicle's mass and wheel size. `preset` or `feel` left out is the one applied before. Mass,
sizes, positions, visuals, input actions and `Wheel.steered`, `driven` and `handbrake` stay. `keep` names fields to
leave as they are; `overwritten` lists those it changed that no longer held what the last preset gave them (your own
edits). `changed` lists every change, and `dryRun` only reports it. What was applied, with the mass and the wheel
radius it was applied to, is noted in `Vehicle.setup`, which the simulation does not read.

## Input and state

`throttle`, `brake`, `handbrake`, `clutch` (0 to 1), `steer` (-1 left to 1 right) and `gear` (the gear asked for: -1
reverse, 0 neutral, 1 and up) are what a script, a command or the input actions write. `inputActions` names the
project's actions for them (`throttle`, `brake`, `steerLeft`, `steerRight`, `handbrake`, `clutch`, `gearUp`,
`gearDown`, and `player` 0 to 3); `{}` reads no input.

The state (`rpm`, `currentGear`, `targetGear`, `shiftTimer`, `clutchEngagement`, `speed`, `steeringAngle` on the
vehicle; `angularSpeed`, `spinAngle`, `compression`, `load`, `slipRatio`, `slipAngle`, `steeringAngle`, `grounded`,
`surface` on a wheel) is read-only to scripts and commands. It is saved with the scene and is part of
`game.state_hash`, so a snapshot loads back as it was.

## Axles and roles

Wheels within 0.3 m of each other from front to back make an axle, numbered from the front (0). A wheel's `axle`
(0 and up) names the axle of its whole group. On `auto`:

- `steered`: the front axle. A rear wheel set to `yes` turns the other way.
- `driven`: from `Vehicle.drive` (`front` = the front axle, `rear` = all the others, `all`).
- `handbrake`: all but the front axle.

With one axle only, its wheels are driven and take the handbrake.

## Engine, gearbox and differentials

- `torqueCurve` is `[[rpm, Nm], ...]` at full throttle, rpm ascending, at most 64 points. `[]` = no engine (a trailer).
  Lifting off brakes with up to `engineBraking` Nm at `maxRpm` (twice that at twice the speed); at `maxRpm` the limiter
  cuts the throttle.
- The clutch takes up between `idleRpm` and 1.6 times `idleRpm` and passes at most `clutchTorque`.
- `gears` are the ratios of 1st, 2nd and so on (at most 16), each smaller than the one before; `finalDrive` multiplies
  them all. An `automatic` box shifts up over `shiftUpRpm` if the next gear stays over `shiftDownRpm`, and down under
  `shiftDownRpm` if the lower gear stays under `shiftUpRpm`. A change takes `shiftTime` seconds without drive.
- `autoReverse`: an automatic box that stands still with the brake held engages reverse, where the brake drives back
  and the throttle brakes; the throttle at a standstill returns to 1st.
- `drive` `all` splits the torque with `frontShare` to the front. Each axle's `frontDifferential` or `rearDifferential`
  is `open` (both wheels the same torque), `limitedSlip` (up to the preload plus `lock` times the torque moves to the
  slower wheel) or `locked` (both wheels turn together).

## Suspension, brakes and tyres

A spring is set by its natural frequency (`suspensionFrequency`, Hz), so the same numbers work for any mass: a road car
is 1 to 2, a racing car 3 to 5. Its sag under the vehicle's weight is `9.81 / (2 * pi * f)^2` metres, which must fit in
`suspensionTravel` less `bumpStop`. `bumpDamping` and `reboundDamping` are shares of critical damping. `antiRoll` joins
the two wheels of an axle. `brakeTorque` and `handbrakeTorque` are per wheel, in Nm.

`tyre` picks a preset: `road`, `sport`, `race`, `offroad`, `truck`, `kart`, `drift`, `motorbike`. `tyreCurve` replaces
parts of it:

```json
{"longitudinal": [[0.1, 1.1], [0.8, 0.85]], "lateral": [[8, 1.05], [30, 0.85]],
 "loadSensitivity": 0.1, "looseGrip": 1.3}
```

A curve gives the friction against the slip (a ratio along the wheel, degrees across it). It starts at 0, is linear
between the points and holds the last one: the highest point is the peak, the last the slide. Braking and cornering
share one friction circle. `loadSensitivity` is how much friction a tyre loses as its load grows. `looseGrip`
multiplies the grip on loose ground (over 1 = an off-road tyre). `tyreGrip` multiplies everything.

`toe` steers the two wheels of an axle towards each other (positive) or apart. There is no camber setting: the tyre
touches the ground at a point, so a lean is only a look, and the wheel's `visual` model can have it.

## Surfaces

What a wheel rolls on is a named surface. `Collider3D.surface` and the `surface` key of a `Terrain` layer name it; an
empty name is `asphalt`. A collider's `friction` has nothing to do with it.

| Surface | Grip | Rolling resistance | Loose | In the rain |
|---|---|---|---|---|
| `asphalt` | 1.0 | 0.012 | 0 | `wetAsphalt` (0.7) |
| `dirt` | 0.7 | 0.030 | 0.7 | `wetDirt` (0.5) |
| `grass` | 0.6 | 0.050 | 0.6 | `wetGrass` (0.4) |
| `sand` | 0.55 | 0.150 | 1.0 | `wetSand` (0.6) |
| `gravel` | 0.65 | 0.040 | 0.9 | `wetGravel` (0.55) |
| `snow` | 0.35 | 0.040 | 0.8 | `wetSnow` (0.25) |
| `ice` | 0.12 | 0.010 | 0 | `wetIce` (0.06) |

The project changes them and adds its own in `factoria.json`:

```json
"surfaces": {
    "asphalt": {"grip": 0.95},
    "mud": {"base": "wetDirt", "grip": 0.35, "sound": "mud", "markColor": "#3a2a1ae0"}
}
```

Each entry takes `base` (the built-in it starts from; default: the built-in of its name, else `asphalt`), `grip` (0 to
3), `rollingResistance`, `loose`, `dust` (0 to 1), `dustColor`, `markColor`, `sound` (a family or a sound file) and `wet`
(the surface it becomes in the rain; `""` = none). A name nothing knows is an error of `project.validate`, with the
closest one.

The weather changes a surface in two steps: towards its `wet` form by the wetness, then towards `snow` by the snow
cover. Neither adds grip to a surface that has less, except rain on loose ground (`loose` 0.5 or more): wet sand is firmer.

## What `project.validate` checks

- A `Wheel` with no `Vehicle` above it (in a scene; a prefab may be one part of a vehicle) or on the same entity, a `Vehicle` without a dynamic `RigidBody3D` or without wheels.
- A `clutchTorque` under the engine's peak, a `visual` that carries a wheel.
- A torque or tyre curve out of order, gears that do not descend, shift speeds that never shift.
- A suspension that sags past its travel, or too stiff for the physics step: `(2 * pi * f / physics.fixedHz)^2` over
  0.5.
- A vehicle so tall for its track that it rolls over before it slides hard (under 0.5 g). The centre of mass is taken at
  `Collider3D.offset`.
- A surface name that does not exist.
