# Vehicles

A wheeled vehicle is a `RigidBody3D` with a `Vehicle` component and one child entity with a `Wheel` component per
wheel. This page says what the two components hold, how the numbers are used and what the ground does to them. A boat
is a `Vehicle` too: "Boats", further down.

In Play a vehicle drives by itself from what its inputs ask: write `throttle`, `brake` and `steer` from a script or with
`vehicle.set`, or name input actions in `inputActions`. When it does not move, `vehicle.info` says why.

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

The engine writes the position and rotation of the `visual` entity every step (compression, steering and spin), so it
must be a child of the vehicle: give it no rotation of its own, and turn or shift the model on a child of it. A `visual`
kept outside the vehicle is left to its own scripts.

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
same model, and no other entity, scene or prefab names its folder. A file the command did not write is never written
over. When the folder holds another vehicle's files (two models called `car.glb`, one model at two sizes, a copy of
this vehicle) the new ones go to `<name>_2`, `<name>_3`..., and the result says so; a
`dir` you give that holds them is an error. Undo is the list of calls in the result's `undo`; they put the entities back
and leave the written files on disk.

**The collider and the centre of mass.** The `Collider3D` is a box around the body, from above the hubs up: it does not
reach the road, so that kerbs meet the wheels first. The centre of mass is `RigidBody3D.centerOfMass`, an offset from the
centre of that box, low and towards the axle that carries more weight. Lower it when the vehicle rolls over in a turn.

## Presets and feels

| `preset` | Mass (kg) | Wheel radius (m) | Track / axles | Drive | Gears | Peak torque (Nm) | Suspension (Hz) | Tyre |
|---|---|---|---|---|---|---|---|---|
| `cityCar` | 1150 | 0.30 | 1.50 / 2 | front | 6 | 220 | 1.6 | `road` |
| `sportsCar` | 1350 | 0.33 | 1.62 / 2 | rear | 6 | 460 | 2.2 | `sport` |
| `offRoad` | 2100 | 0.40 | 1.65 / 2 | all | 6 | 500 | 1.4 | `offroad` |
| `van` | 2300 | 0.34 | 1.70 / 2 | rear | 6 | 400 | 1.7 | `road` |
| `lorry` | 9000 | 0.52 | 2.05 / 3 | rear | 8 | 1250 | 1.9 | `truck` |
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

## Driving in Play

Each fixed step, before the physics step, the engine reads the inputs, turns the engine, clutch, gearbox, differentials,
brakes and steering into what each wheel asks of the ground, and solves the wheels together with the bodies. After the
step it writes the state back, moves the `visual` models and sends the events. An active entity with a `Vehicle`, a
dynamic `RigidBody3D` and at least one `Wheel` is driven; there is nothing to start.

- **Gearbox.** An automatic picks its gears by the road speed, not by the engine's, so a spinning or a locked wheel does
  not send it up or down. While it changes gear the clutch is open and the engine is brought to the speed of the gear
  coming in. `vehicle.info`, `Vehicle.currentGear` and the `vehicle.gear` event say which gear it is in.
- **Clutch.** It closes by itself as the engine revs past idle, and it is open at idle with the foot off, so a stopped
  vehicle does not creep. `clutch` is the pedal on top of that.
- **Steering.** `steer` asks for a share of the angle available at this speed; the wheels move there at `steerRate`, the
  inner one more (`ackermann`).
- **Water.** A wheel in water holds the vehicle back and loses up to 30% of its grip.
- **Sleep.** A vehicle left alone sleeps and costs almost nothing; the throttle, the brake or the steering wakes it, and so does ground that moves.
  Every other vehicle is simulated in full however far away it is, so that a run does not depend on where the camera is.
  Measured on an Apple M5 (Release build), a moving car costs about 20 microseconds of each fixed step and a sleeping
  one about 4: a hundred moving at once take some 2 ms.
- **Scale.** `Transform.scale` moves the wheels and scales their radius, width and travel; the springs are stiffened so
  that a smaller vehicle sags in proportion. The mass stays `RigidBody3D.mass`.
- **Saving.** A scene saved at speed goes on from there. The result is close to the run that was not saved, not equal to
  the last bit.

### From a script

```js
import { Behaviour, input, world } from 'factoria';

export default class Driver extends Behaviour {
  onStart() {
    const car = world.find('car').vehicle;
    car.on('landed', (e) => console.log('airtime', e.airTime, 'impact', e.impact));
  }
  onFixedUpdate() {
    const car = world.find('car').vehicle;
    car.throttle = input.value('accelerate');
    car.steer = input.axis('left', 'right');
    if (input.pressed('reset')) car.resetUpright();
  }
}
```

`entity.vehicle` reads and writes `throttle`, `brake`, `steer`, `handbrake`, `clutch` and `gear`; reads `speed` (m/s,
negative backwards), `speedKmh`, `rpm`, `currentGear` and `grounded`; and has `info()`, `resetUpright(yaw)`,
`teleport(position, yaw)`, `setWheelEnabled(wheel, enabled)` and `on(name, fn)`.

| Event | Data | When |
|---|---|---|
| `vehicle.gear` | `id`, `from`, `gear` | the gear engaged changes (0 while between two) |
| `vehicle.landed` | `id`, `airTime` (s), `impact` (m/s downwards) | a wheel touches the ground after 0.25 s or more with none on it; a hard landing that bounces can send it again |
| `vehicle.upset` | `id` | it has lain on its side or roof, nearly still, for a second |

They are game events (`world.on('vehicle.landed', fn)`); `car.on('landed', fn)` hears those of one vehicle.

### From a tool

`vehicle.info {"entity": "car"}` gives the speed, rpm, gear, inputs, sleep and each wheel (roles, ground, surface, load,
slip), and in `why` what keeps a still vehicle from moving. Without `entity` it lists every vehicle. `vehicle.set` writes
the inputs, puts a vehicle back on its wheels (`upright`), teleports it (`position`, `yaw`) or takes a wheel off and puts
it back (`wheel`, `enabled`). Both need a player with 3D physics.

### What the wheels do not do

- A wheel finds the ground with one cast per step (`cast`: a ray, or a sphere that rounds kerbs). A surface steeper than
  about 72 degrees is a wall to it, and beside a wall the sphere behaves as a ray against that collider.
- The suspension pushes the body apart at 3 m/s at most, so after a very hard landing the body's collider takes the rest.
- A moving platform carries a vehicle when it is a kinematic body moved by its `velocity`, not by its position.
- There is no traction control and no anti-lock brake: full throttle spins the wheels of a powerful rear drive and turns
  it round in a bend, and a strong brake locks them.
- A `motorbike` falls over: nothing balances it yet.
- A locked rear axle, as a kart's, pushes wide in slow tight turns.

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
  is `open` (both wheels the same torque), `limitedSlip` (up to the preload plus `lock` times the torque of the axle
  moves to the slower wheel) or `locked` (both wheels turn together).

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

On a terrain the surfaces of the painted layers are mixed by their weights under the wheel, and `Wheel.surface` names
the heaviest one. Other ground takes its `Collider3D.surface`; ground with no name, a voxel volume included, is
`asphalt`.

The weather changes a surface in two steps: towards its `wet` form by the wetness, then towards `snow` by the snow
cover. Neither adds grip to a surface that has less, except rain on loose ground (`loose` 0.5 or more): wet sand is firmer.

## Boats

A boat is a `Vehicle` of `kind` `boat` on a floating body: `RigidBody3D` (dynamic), `Collider3D`, `Buoyancy`
(docs/WATER_PHYSICS.md) and children that push it, each with a `Propeller` or a `Sail`. The scene needs a `Water`.

```json
vehicle.create {"preset": "motorboat", "position": [0, 0, 0]}
vehicle.create {"preset": "sailingBoat", "model": "assets/yacht.glb"}
```

`vehicle.create` takes `preset`, `model`, `entity`, `name`, `position`, `forward`, `scale`, `mass` and `dryRun` for a
boat; `feel`, `wheels`, `dir` and `replace` are for wheeled vehicles. With a model (or an entity that shows one) the box,
the float points and the units are sized to it, and nothing is written to disk; a model is taken to face +Z unless
`forward` says otherwise. The hull is measured without the parts named mast, sail, boom, rigging, keel, rudder, outboard,
oar and the like (`ignored` lists them); a single mesh much taller than a hull is measured by its lowest part, with a
warning. An `entity` made of parts is sized to them and its bow is its own -Z. Without a model it builds the hull out of
cubes. A new boat has its origin at the bottom of its
hull, so at rest the origin sits its draught under the surface.

| `preset` | Mass (kg) | Size w x h x l (m) | Draught (m) | Pushed by | Top speed (m/s) | Turning radius (m) |
|---|---|---|---|---|---|---|
| `rowingBoat` | 200 | 1.4 x 0.55 x 3.6 | 0.17 | oars (a `Propeller`, 120 N, as much astern) | 3.3 | 5 |
| `motorboat` | 900 | 2.1 x 0.9 x 5 | 0.27 | outboard that turns, planes | 22 | 15 |
| `ship` | 200000 | 8 x 5 x 30 | 2.0 | screw and rudder, 8 s to spool | 10.5 | 70 |
| `sailingBoat` | 1200 | 2.4 x 1.2 x 7 | 0.42 | one sail and a rudder | 5 to 6 in an 8 m/s wind | 18 |
| `jetSki` | 350 | 1.1 x 0.8 x 3 | 0.28 | water jet that turns, no rudder | 31 | 12 |

Measured on still water, at full throttle and full steer.

**Driving.** The pedals are the `Vehicle`'s: `throttle` ahead, `brake` astern, `gear` -1 turns the throttle astern and 0
gives none (at -1 the brake does nothing), `steer` left to right. `handbrake` and `clutch` do nothing. `vehicle.info` lists each propeller (`power`,
`thrust`, `immersion`), each sail (`boomAngle`, `force`) and `why` it does not move.

**`Propeller`** is a propeller, a water jet or a fan, at its entity's position, pushing along its -Z (`pitch` up, `yaw`
right). `medium` says what it works in (`water` pushes nothing out of the water and fades as it comes out; `air` nothing
under it; `any`), `control` who sets it (the `vehicle` above, or its `own` `throttle`), `maxThrust`, `reverse` (share
astern), `spoolTime` and `zeroThrustSpeed` (the speed at which the thrust has fallen to nothing; 0 = never). `steerAngle`
turns the thrust with the steering (an outboard); `rudderArea` and `rudderAngle` put a blade behind it, which steers
with the boat's own speed (so also coasting, and the other way backing) and, ahead, with the wash. `maxThrust` 0 is a
rudder alone. A unit ahead of the centre of mass turns the other way, so that steering keeps its sense.

**`Sail`** takes the wind of `SceneSettings.wind` as the boat feels it (less its own speed). The boom swings to leeward
as far as the sheet lets it, from 5 degrees (`sheet` 0, hauled in) to `maxBoomAngle` (1), or `autoTrim` sets it. It needs a keel to sail across or
towards the wind: `Buoyancy.hullDrag` high to the side. No sail pushes straight into the wind: zigzag.

**Staying upright.** A wide flat hull is as stable upside down as upright, as a real one is. To have it come back, give
`Buoyancy.points` some high up on the centre line (a deckhouse) and a low `RigidBody3D.centerOfMass`, as `sailingBoat`
has; or call `vehicle.set {"upright": true}`.

**What is not simulated.** The wake is ripples on the water, with no spray and no foam. There is no anchor
component: a `Joint3D` of type `distance` to a fixed body holds a boat in a current. The sail and the boom are not moved
on screen (read `Sail.boomAngle` to turn a mesh). Buoyancy does not know the water's own motion under a wave: a small
fast boat in waves as high as its freeboard can be thrown over (the `jetSki` at full speed in 1 m waves is).

## What `project.validate` checks

- A `Wheel` with no `Vehicle` above it (in a scene; a prefab may be one part of a vehicle) or on the same entity, a `Vehicle` without a dynamic `RigidBody3D` or without wheels.
- A `clutchTorque` under the engine's peak, a `visual` that carries a wheel.
- A torque or tyre curve out of order, gears that do not descend, shift speeds that never shift.
- A suspension that sags past its travel, or too stiff for the physics step: `(2 * pi * f / physics.fixedHz)^2` over
  0.5.
- A vehicle so tall for its track that it rolls over before it slides hard (under 0.5 g). The centre of mass is the centre
  of the `Collider3D` plus `RigidBody3D.centerOfMass`.
- A surface name that does not exist.
- A `Propeller` or `Sail` with no dynamic `RigidBody3D` on it or above it; a boat with no `Buoyancy` or with nothing that
  pushes it.
