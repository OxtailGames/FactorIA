# Vehicles

A wheeled vehicle is a `RigidBody3D` with a `Vehicle` component and one child entity with a `Wheel` component per
wheel. This page says what the two components hold, how the numbers are used and what the ground does to them. A boat
is a `Vehicle` too: "Boats", further down; so are tanks ("Tracked vehicles"), hovercraft ("Hovercraft"),
aeroplanes, helicopters and drones ("Aircraft").

In Play a vehicle drives by itself from what its inputs ask: write `throttle`, `brake` and `steer` from a script or with
`vehicle.set`, or name input actions in `inputActions`. When it does not move, `vehicle.info` says why.

A whole race to start from, with laps, rivals and a HUD: `factoria new <name> --template 3d-racing`. From a model of
your own to a car in that race: the AI guide, 9.21.4.

## A car

```json
{"id": "car", "components": {
    "Transform": {"position": [0, 0.6, 0]},
    "RigidBody3D": {"mass": 1400},
    "Collider3D": {"size": [1.8, 0.8, 4.0]},
    "Vehicle": {"inputActions": {"throttle": "move_forward", "brake": "move_back", "steerLeft": "move_left", "steerRight": "move_right"}}},
 "children": [
    {"id": "wheelFL", "components": {"Transform": {"position": [-0.8, -0.28, -1.3]}, "Wheel": {}}},
    {"id": "wheelFR", "components": {"Transform": {"position": [0.8, -0.28, -1.3]}, "Wheel": {}}},
    {"id": "wheelRL", "components": {"Transform": {"position": [-0.8, -0.28, 1.3]}, "Wheel": {}}},
    {"id": "wheelRR", "components": {"Transform": {"position": [0.8, -0.28, 1.3]}, "Wheel": {}}}]}
```

`inputActions` names actions of `input.actions` in `factoria.json` (these are the ones of a new 3D project); a name
the project does not have reads nothing.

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
  over. Only glTF is split: any other mesh on the entity stays as it is, with a warning. In `assets.json` each written
  file carries the origin, AI use, license and authorship recorded for the model, and names it in `derivedFrom`; a model
  with no record gives `imported`, with nothing else claimed about it.
- **An entity with parts as children** (`entity` with mesh children). Nothing is written to disk: each wheel's parts move
  under a new pivot, which the `Wheel` names as its `visual`. A model that a child shows is not split from above: when
  the child shows `model`, or (with no `model`) a glTF with wheels in it, the error says which `entity` to pass.
- **Nothing** (no `model`, and no `entity` or an empty one). It builds the preset's vehicle out of cubes and cylinders.

The result has `RigidBody3D`, a box `Collider3D`, `Vehicle`, one child with a `Wheel` per wheel (`wheel_fl`, `wheel_fr`,
`wheel_rl`, `wheel_rr`; `wheel_f`, `wheel_r` for a motorbike; `wheel_a1l`, `wheel_a1r`... with three axles or more) and,
for the lorry, a `hitch` child at the back that marks where a trailer goes ("Trailers" below). The vehicle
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

So a car of cubes gets its real model in one call, keeping its place and its heading: `vehicle.create
{"entity":"player","model":"assets/racer.glb","preset":"sportsCar","replace":true}`. A `model` the entity did not show is
turned to the entity's own front. A model the entity already shows stays as it looked, and the entity turns instead.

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
are scaled to its mass and wheels. A motorbike is two wheels in line: the engine balances it ("Motorbikes" below).

`feel` goes over any preset: `balanced` (the preset as written), `arcade` (more grip and roll stiffness, quicker
steering that keeps more lock at speed, faster gear changes) or `simulation` (less grip and roll stiffness, slower
steering with more lock at speed, slower gear changes). It also sets the "Driving aids" below.

## Changing the tuning: `vehicle.apply_preset`

```json
vehicle.apply_preset {"entity": "player_car", "feel": "simulation", "keep": ["gears", "Wheel.tyreGrip"]}
```

It sets the fields a preset owns on the `Vehicle` and its `Wheel`s (engine, gearbox, drive, steering, air, suspension,
brakes, tyres) and the driving aids of the feel, scaled to the vehicle's mass and wheel size. `preset` or `feel` left out is the one applied before. Mass,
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
vehicle, with `steerInput` and the four flags of the "Driving aids"; `angularSpeed`, `spinAngle`, `compression`, `load`, `slipRatio`, `slipAngle`, `steeringAngle`, `grounded`,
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

For a car whose `inputActions` is `{}`: an input `inputActions` names is written over every step.

```js
import { Behaviour, input, world } from 'factoria';

export default class Driver extends Behaviour {
  onStart() {
    const car = world.find('car').vehicle;
    car.on('landed', (e) => console.log('airtime', e.airTime, 'impact', e.impact));
  }
  onFixedUpdate() {
    const car = world.find('car').vehicle;
    car.throttle = input.value('move_forward');
    car.steer = input.axis('move_left', 'move_right');
    if (input.pressed('move_up')) car.resetUpright();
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
it back (`wheel`, `enabled`); on an aircraft it also writes its sticks ("Aircraft" below). Both need a player with 3D
physics.

### What the wheels do not do

- A wheel finds the ground with one cast per step (`cast`: a ray, or a sphere that rounds kerbs). A surface steeper than
  about 72 degrees is a wall to it, and beside a wall the sphere behaves as a ray against that collider.
- The suspension pushes the body apart at 3 m/s at most, so after a very hard landing the body's collider takes the rest.
- A moving platform carries a vehicle when it is a kinematic body moved by its `velocity`, not by its position.
- With the "Driving aids" off (`feel: simulation`), full throttle spins the wheels of a powerful rear drive and turns
  it round in a bend, and a strong brake locks them.
- A locked rear axle, as a kart's, pushes wide in slow tight turns.

## Driving aids

Fields of `Vehicle`, each from 0 (off) to 1, except the two key rates. They act through the brake and the engine torque of
each wheel and through the steering; none pushes or turns the body from outside, except `airControl`, and then only
with no wheel on the ground.

| `Vehicle` field | `arcade` | `balanced` | `simulation` | What it does |
|---|---|---|---|---|
| `abs` | 1 | 1 | 0 | A braked wheel is not slowed past a slip: the tyre's peak at 1, up to a locked wheel towards 0 |
| `tractionControl` | 1 | 0.6 | 0 | The same limit for a wheel the engine drives, so it does not spin |
| `stability` | 1 | 0.5 | 0 | It brakes one wheel and cuts the engine: an outer front one when the vehicle turns more than the steering asks or slides, an inner rear one when it turns less |
| `steerAssist` | 1 | 0.5 | 0 | Above 5 m/s (whole from 8) it gives no more lock than the tyres hold at that speed, and steers into a slide |
| `airControl` | 0.6 | 0 | 0 | In the air the throttle pitches the nose down, the brake lifts it and the steering turns the vehicle; on its roof or side they rock it the same way |
| `steerRise` | 5 | 3.5 | 0 | Keys: how fast full lock is taken up, per second (0 = at once) |
| `steerFall` | 8 | 6 | 0 | Keys: how fast it is let go, per second (0 = at once) |

A vehicle node written by hand has them all at 0; `vehicle.create` and `vehicle.apply_preset` write those of the feel
(`balanced` when no feel was ever chosen).

- **ABS and traction control** work on every wheel on the ground above 1.5 m/s (traction control from rest too). A tyre
  held by either keeps at least part of its side grip for steering. ABS leaves a wheel alone while the handbrake holds
  it. A trailer takes the pedals of what pulls it, and its own `abs` covers its brakes.
- **Stability control** acts going forwards above 5 m/s with two or more wheels on the ground, not on the handbrake. It
  does nothing on a vehicle without an engine (a trailer) or with its wheels in line (a bike).
- **Steering aid.** The handbrake takes it away as far as it is pulled, so a handbrake turn has the whole lock. It does not apply to a vehicle with its wheels in line: a bike limits its own steering ("Motorbikes").
- **Keys and sticks.** `steer` of exactly -1, 0 or 1 is a key: `Vehicle.steerInput` moves towards it at `steerRise` or
  `steerFall`. Any other value is a stick and is taken as it is. It is the same for `inputActions`, scripts and
  `vehicle.set`, and both reach the same lock. A stick pushed to its end reads 1 and is ramped as a key is. The wheels
  then move at `steerRate` as before. Throttle and brake are not smoothed.
- **For a HUD.** `absActive`, `tractionActive`, `stabilityActive` and `steerAssistActive` say what is acting in this
  step; `vehicle.info` lists them under `aidsActing` when any of those four aids is on.
- There is no launch control: traction control is what holds the wheels at a start.

Measured on a `cityCar` braked from 30 m/s on asphalt (15 m/s on ice) with brakes strong enough to lock it: it stops in
43.6 m with `abs` 1 and 56.4 m with locked wheels (ice: 88 m and 114 m), and still turns while braking. A `sportsCar` at
full throttle from rest on wet asphalt covers 40.6 m in 4 s with `tractionControl` 1 and 32.2 m without.

## Trailers

A trailer is a `Vehicle` with no engine (`torqueCurve: []`): a dynamic body with a collider, `Wheel` children and a
`Joint3D` to what pulls it. There is no link field: the joint says who pulls whom.
`connected` is the id of the vehicle that pulls (for one `vehicle.create` made, the `entity` it answered, not its
`name`).

```json
{"id": "trailer", "components": {
    "Transform": {"position": [0, 0, 8.0]},
    "RigidBody3D": {"mass": 1500},
    "Collider3D": {"shape": "box", "size": [2.2, 1.0, 4.0], "offset": [0, 1.0, 0]},
    "Vehicle": {"torqueCurve": []},
    "Joint3D": {"type": "ball", "connected": "truck", "anchor": [0, 0.95, -3.0], "axis": [0, 0, -1],
                "swingAxis": [0, 1, 0], "swingLimit": 90, "swingLimit2": 25,
                "twistLowerLimit": -15, "twistUpperLimit": 15}},
 "children": ["... one entity with a Wheel per wheel ..."]}
```

- `anchor` is the coupling point, on the trailer. A `ball` joint turns in every direction within `swingAxis`,
  `swingLimit` (yaw), `swingLimit2` (pitch) and the twist limits (roll); a `sixDof` joint with its linear axes locked
  works too. `breakForce` and `breakTorque` let go of the trailer.
- Every step a `Vehicle` with no engine takes the `brake` and `handbrake` of the nearest vehicle with an engine along the
  joints, through any number of trailers; its `throttle` and `gear` stay 0. A tractor driven by `inputActions` is
  followed one physics step late. With no engine at the end of its joints it keeps its own inputs. A joint that breaks
  leaves it with the last ones it took.
- Its brakes are those of its wheels (`Wheel.brakeTorque`, `handbrakeTorque`): 0 makes a trailer that only the tractor
  stops, which folds the rig on a slippery road.
- A trailer may have any number of axles, two wheels on each end (twin wheels are two `Wheel` entities side by side) and
  steered or unsteered axles (a steered one turns with the trailer's own `steer`, which a script or `vehicle.set` writes:
  it does not follow the tractor's). The weight on the hitch is what the centre of mass leaves ahead of the axles: keep it
  small for a light tractor.
- Bodies that hold a `Vehicle` do not feel `RigidBody3D.chainDrag`: a rig coasting loses only its rolling resistance and
  the air.

### Coupling in play

A hitch is a child entity of a vehicle named `hitch` (or tagged `vehicle:hitch`): the lorry preset has one, and any
vehicle may be given one. The coupling point of a trailer is the `anchor` of its `Joint3D` (`ball` or `sixDof`, broken or
connected to nothing) or, with no joint, a child named `coupling` (tag `vehicle:coupling`), which gets a ball joint that
yaws 90 degrees, pitches 25 and rolls 15.

`vehicle.hitch {"entity": "truck"}` couples the nearest free pair within `range` metres (1 by default, at most 5), either
way round; `other` names the second vehicle. Nothing jumps: the two are joined where the trailer stands and the hitch
point slides them together at 0.25 m/s (`Vehicle.couplingGap` counts down). It fails, changing nothing, when nothing is
in range or the trailer is turned past the limits of its joint. `vehicle.unhitch` uncouples a vehicle from what pulls it,
or every trailer from a tractor; the joint stays, broken, and a trailer left without an engine holds its handbrake.
From a script: `this.entity.vehicle.hitch({ range: 2 })` and `unhitch()`. `vehicle.info` says `coupledTo`, `follows` and
`trailers`.

`vehicle.set` with `upright` or `position` moves one vehicle, not what is coupled to it: unhitch first.

## Motorbikes

A vehicle whose wheels are all on its centre line (within 0.1 m), at least 0.3 m apart from front to back, is balanced:
a torque holds it up and leans it as its turn asks, `atan(v^2 / (R g))` for speed `v` and turn radius `R`.

| `Vehicle` field | Default | |
|---|---|---|
| `stand` | `auto` | Standing still: `auto` stays upright, `rider` holds up to 20 degrees of tilt (a foot down), `none` falls over |
| `maxLean` | 45 | The most it leans, degrees |
| `leanRate` | 90 | Degrees per second the lean it aims for changes: lower is heavier to flick |
| `fallAngle` | 65 | Tilted further, nothing holds it and it falls; a turn never asks for a lean within 10 degrees of it. 0 = no balance at all |
| `pitchAssist` | 1 | 1 = no wheelie and no stoppie, 0 = both are free |

Above 2 m/s the handlebar turns less than asked: never more than `maxLean` (or 80 % of the side grip of the tyres) can
hold, and only a little ahead of the lean there is, so a turn begins by leaning. `Wheel.steeringAngle` shows the angle
it really has.

It only balances with a wheel on the ground: in the air it turns as physics says. A hard enough knock (a heavy body
driven into it) takes it past `fallAngle`; `vehicle.set` with `upright` (script: `resetUpright()`) gets it up again. `vehicle.info` says `lean`,
`leanTarget` and `fallen`. A trike or a sidecar has a wheel off the centre line: it is an ordinary vehicle that stands on
its wheels and does not lean.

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

## Feel

Skid marks, dust, sound and rumble come from what the wheels do. They are presentation: nothing of the simulation or of
`game.state_hash` reads them. `VehicleEffects` on the vehicle's entity sets them; a vehicle without one still leaves
marks, raises dust and rumbles with the defaults, and makes no sound. `vehicle.create` adds one with sounds of its own.

| Field | Default | What it does |
|---|---|---|
| `skidMarks` | true | Draw marks. |
| `markSeconds` | 90 | A mark fades over its last third and is gone; 0 = it stays until the cap takes it. |
| `dust`, `dustAmount` | true, 1 | Dust, snow and spray; 0 to 4 times as much. |
| `rumble`, `rumbleStrength` | true, 1 | The driver's gamepad. |
| `volume` | 1 | All of this vehicle's sounds. |
| `engineLoops` | `[]` | 1 to 4 of `{"clip", "rpm"}`: seamless loops and the engine speed each sounds like. |
| `squealSound`, `gravelSound`, `windSound` | `""` | Loops for sliding tyres, loose ground and speed. |
| `gearSound`, `impactSound` | `""` | One-shots for a gear change and a hard landing. |

**Skid marks** are one strip per wheel where a tyre slides (spinning or locked past 15 %, or 7 degrees sideways) and, on
loose ground, wherever it rolls. `markColor` of the surface colours them and the tyre's `width` sizes them. A strip ends
when the wheel leaves the ground or the surface changes. They are meshes the engine draws and not entities: nothing to
save, nothing in the scene tree, gone at a scene load, and not drawn once their vehicle is destroyed or inactive.
`skidMarkPoints` in the scene's `settings` caps them all (4000, about 600 m; the oldest go first; 0 = none). They are
drawn on static ground only: **a moving platform, a kinematic or a dynamic body gets no mark**. Wheels more than 200 m
from every camera draw none, and at most 96 wheels draw at once.

**Dust** takes the surface's `dust` and `dustColor`, grows with speed and slip, and thins from 60 m of the camera to
nothing at 150 m. Water under a wheel, or rain on firm ground, throws spray.

**Sound.** The 8 nearest vehicles to the camera sound, within 150 m; the nearest wins over the game's other sounds when
voices run out, the others lose to them (`docs/SOUND.md`). The engine crossfades the two loops around its rpm
and shifts their pitch (0.5 to 2.5 times). A paused game is silent. `vehicle.create` writes its WAV files to
`assets/audio/vehicles/` and never over a file that is there: replace any of them, or point the fields elsewhere. Loops
made with `sfx.bake` or recorded must wrap without a click.

**Rumble** goes to the pad of the `player` in `inputActions` (sliding, kerbs, landings); a vehicle whose
`inputActions` is `{}` rumbles nobody. `rumble: false` turns it off (a game's Vibration option sets it); it goes
through `input.rumble`, so a pad that cannot rumble ignores it.

For a camera behind it, use a `FollowCamera` ([VEHICLES_CAMERA.md](VEHICLES_CAMERA.md)).

## Boats

A boat is a `Vehicle` of `kind` `boat` on a floating body: `RigidBody3D` (dynamic), `Collider3D`, `Buoyancy`
(docs/WATER_PHYSICS.md) and children that push it, each with a `Propeller` or a `Sail`. The scene needs a `Water`.

```json
vehicle.create {"preset": "motorboat", "position": [0, 0, 0]}
vehicle.create {"preset": "sailingBoat", "model": "assets/yacht.glb"}
```

`vehicle.create` takes `preset`, `model`, `entity`, `name`, `position`, `forward`, `scale`, `mass` and `dryRun` for a
boat; `feel`, `wheels`, `dir`, `replace` and `sounds` are for wheeled vehicles. With a model (or an entity that shows one) the box,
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
under it; `any`), `control` who sets it (the `vehicle` above, its `own` `throttle`, or `throttle`: the `Vehicle`'s
throttle alone, for an aeroplane), `maxThrust`, `reverse` (share astern), `spoolTime` and `zeroThrustSpeed` (the speed
at which the thrust has fallen to nothing; 0 = never). `steerAngle` turns the thrust with the steering (an outboard);
`rudderArea` and `rudderAngle` put a blade behind it, which steers with the boat's own speed (so also coasting, and the
other way backing) and, ahead, with the wash. `maxThrust` 0 is a rudder alone. A unit ahead of the centre of mass turns
the other way, so that steering keeps its sense.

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

## Tracked vehicles

A tank or an excavator is a wheeled `Vehicle` with a `Tracks` component on the same entity. The `Wheel` children of
each side (left and right of their common middle) turn as one, none of them steers, and the difference of the two sides
turns it. Engine, gearbox, suspension, tyres and brakes are those of `Vehicle` and `Wheel`. Differentials,
`Wheel.steered`, `stability`, `steerAssist`, `abs` and `tractionControl` do nothing.

```json
vehicle.create {"preset": "tank", "position": [0, 0, 0]}
vehicle.create {"preset": "excavator", "model": "assets/digger.glb"}
```

`vehicle.create` takes what it takes for a car ("Making one with `vehicle.create`"), `feel` included, and finds the
wheels of a model by the same search: each road wheel a part of its own. `vehicle.apply_preset` with a tracked preset
adds `Tracks`, and with a wheeled one removes it; `changed` and `overwritten` list those fields too (`keep` does not
cover them).

| `preset` | Mass (kg) | Wheels | `turnRate` (deg/s) | Top speed (km/h) |
|---|---|---|---|---|
| `tank` | 30000 | 6 a side | 40 | 43 |
| `excavator` | 14000 | 4 a side | 25 | 6.7 |

They are the hull and the running gear: a turret or an arm is your own children and joints.

**Steering.** `Vehicle.steer` asks for a yaw rate of up to `turnRate`; at speed it asks for less, so that the turn pulls
5 m/s^2 at most. `steerTorque` is the most torque it moves between the sides to get it. With `steering` `difference` one
side is driven faster than the other; with `brake`, from 1 m/s the inner side is braked instead.

**On the spot.** With `steer` and neither throttle nor brake, under 1 m/s, the two sides run against each other, in both
`steering` modes. While it does, a force also stops it from wandering off; that force holds it to the spot in the world,
so a moving deck drives away from under it.

**Grip.** `lateralGrip` scales the sideways grip of the tyres, and `turnGrip` is the share of it left at full steer:
the tracks scrub sideways. With `hold` (the default) a tank standing with no pedal and no steer brakes itself and
stays parked on a slope.

**The track you see** is drawn while the game runs, over the wheels of each side: it follows the suspension and runs at
the wheels' speed. It is not an entity and is not saved, and without a renderer it is not computed. By default it is
links made by the engine, in `color`; `linkMesh` draws your own link every `linkLength` metres (`.glb`/`.gltf` or a
built-in shape, +Y out of the track, Z along it), and `texture` draws one band with that texture, repeating once a link.
`width` and `thickness` set its size; `draw` false hides it.

`vehicle.info` says `kind` `tracked` and `tracks`: the wheels of each side and their mean speed in rad/s.

## Hovercraft

A hovercraft is a dynamic `RigidBody3D` with a `HoverCushion`, pushed by `Propeller` children of `medium` `air`
("Boats" says what a `Propeller` holds) and driven by a `Vehicle` of `kind` `hovercraft`.

```json
vehicle.create {"preset": "hovercraft", "position": [0, 0.5, 0]}
```

`vehicle.create` makes it as it makes a boat, with the same arguments (`scale` also scales the skirt's height, by the
length), and the scene needs no `Water`. The preset is
1200 kg, 2.4 x 1.3 x 4.6 m, with a 0.35 m skirt and a 4500 N fan that steers and has a rudder; it reaches about
35 m/s on flat ground and on still water.

**The cushion** carries the body `height` metres over what is under it, ground or water with its waves, by forces at
twelve points of its bottom. It leaks, and carries less, over an edge and on ground steeper than `maxSlope` (from 1.5
times that it holds nothing). `damping` settles its bounce, `spinUp` is the time it takes to fill, and `sideDrag` and
`yawDamping` are the little friction it has: it turns its nose first and keeps going the way it went. `size` and
`offset` are those of the bottom of the `Collider3D` unless given.

**Driving.** `throttle` runs the fan, `brake` runs it astern (30 % of the thrust in the preset), `steer` turns the
thrust and the rudder, which need the fan or speed to act. `gear` works as on a boat, `handbrake` and `clutch` do
nothing. `HoverCushion.lift` is the lift fan, set from a script or a tool: at 0 the craft settles on its hull, and with
`Buoyancy` (the preset has it) it floats. `vehicle.info` adds `cushion`: `inflation`, the `gap` under it and
`overWater`.

A `HoverCushion` without a `Vehicle` works too: the body floats over the ground and your script or its propellers
(`control` `own`) move it.

## Aircraft

An aeroplane, a helicopter or a drone is a `Vehicle` on a dynamic `RigidBody3D` with an `Aircraft` component (what the
pilot asks, the flying aids, the air) and children that hold it up: `AeroSurface` (a wing, a tailplane, a fin),
`Rotor`, a `Propeller` with `medium: "air"` for an engine, and `Wheel`s for the gear.

```json
vehicle.create {"preset": "lightPlane", "position": [0, 0, 0]}
vehicle.create {"preset": "helicopter", "model": "assets/heli.glb", "feel": "simulation"}
```

| `preset` | Mass (kg) | Size w x h x l (m) | What it is | Cruise (m/s) | Top speed at 60 Hz (m/s) |
|---|---|---|---|---|---|
| `lightPlane` | 1100 | 11 x 2.7 x 8 | one 3500 N propeller | 50 | 58 |
| `jet` | 9000 | 10 x 4.2 x 14 | 60000 N engine | 150 | 240 |
| `glider` | 350 | 15 x 1.6 x 7 | no engine, glides 1:24 | 28 | about 70, diving |
| `helicopter` | 1200 | 2 x 3 x 10 | main and tail rotor | - | 53 |
| `drone` | 1.5 | 0.45 x 0.14 x 0.45 | four rotors | - | 20 |

Measured with the aid on: level flight at full throttle (planes) or full forward stick (rotors), and the glider nose
down.

**What `vehicle.create` does.** It takes `preset`, `feel`, `model`, `entity`, `name`, `position`, `forward`, `scale`,
`mass` (from 0.05 kg) and `dryRun`; `wheels`, `dir`, `replace` and `sounds` are for cars, and no file is written. The
parts of a model, or the children of an `entity`, are told by their names: wing (aileron, flap), tailplane (stabilizer,
elevator), fin (rudder), rotor, tail rotor, propeller (a drone's rotors may be called so), wheel. The wings, tail and gear go where those parts are, and
where there is none they are placed in the box of the whole craft. The front of a model is away from its tail; a model
that names no tail is taken to face +Z. An `entity` made of parts flies along its own -Z. With neither it builds the
craft out of cubes. The result lists the `units` it made and, for a plane, `centerOfLift` and `staticMargin`: metres the
lift acts behind the centre of mass. A negative margin pitches up and tumbles; the result warns.

A rotor turns on screen when `Rotor.visual` names an entity: the stand-in blades of the cube craft, or, in an `entity`
of parts, the child named `rotor...` (`propeller...` for a drone too) whose origin is at the hub. It is spun about its own
Y (added to `Transform.rotation.y`, so a yaw you gave it stays), so a tail rotor needs a parent turned to its axle. The
blades inside one model file do not turn.

**Flying.** `Vehicle.throttle` is the engine's power (`brake`, `handbrake` and `steer` work the wheels on the ground;
`steer` is also the rudder, or the yaw of a rotorcraft). On `Aircraft`: `pitch` (positive is nose up, so a rotorcraft
flies forward with a negative one), `roll`, `flaps` (0 to 1), `climb` (up and down, rotorcraft) and `engine`. Write them
from a script, with `vehicle.set`, or name input actions in `Aircraft.inputActions` (`pitchUp`, `pitchDown`, `rollLeft`,
`rollRight`, `climbUp`, `climbDown`, `flapsUp`, `flapsDown`, `player`; each press of a flaps action moves them by half).

**Aids** (`Aircraft.aid`, 0 to 1). With the aid an aeroplane holds the climb that `pitch` asks for (up to
`maxClimbAngle`) and the bank that `roll` asks for (up to `maxBank`), so hands off it flies level; `coordination` works
the rudder in turns and `stallGuard` holds the elevator short of the stall. A rotorcraft levels itself, stops and hovers
hands off, `climb` sets how fast it rises (`climbRate`) and released it holds the height; `pitch` and `roll` lean it up
to `maxTilt` and `steer` turns it at `yawRate`. When the rotor cannot carry both the speed and the weight, the aid gives
up speed. At `aid` 0 the sticks go straight to the surfaces or the rotors and a rotorcraft's collective is
`Vehicle.throttle`: raw, as hard as the real one. `arcade: true` flies an aeroplane to where the player looks
(`aimYaw`, `aimPitch`). `feel` of `vehicle.create` sets them: `balanced` (all on), `arcade` (on, with steeper limits),
`simulation` (all 0).

**The air.** A surface lifts by its angle of attack up to `stallAngle` and as a flat plate past it, both ways round, and
drags by its own `drag` plus what its lift costs (`aspectRatio`, `efficiency`). `control` names the stick that moves its
flap, which way it moves follows from where the surface is. A flap put down also holds the flow on for longer (0.6
degrees for each degree it turns the zero lift), so the wing lifts more at the most and stalls slower. The wind and gusts of `SceneSettings` push on every surface
and rotor, and the air thins with height (`airDensity`, `scaleHeight`). The fuselage drags by `Aircraft.dragArea`. A
rotor lifts more near the ground (`groundEffect`), less climbing fast (`inflowSpeed`). With the engine off it
autorotates: the air coming up through the disc keeps it turning and holds back the fall, far slower than a stone, and
pulling the collective (`Vehicle.throttle`) near the ground spends that spin to land. With the aid on, the flare is the
aid's.

**Watching it.** `vehicle.info` answers `kind: "aircraft"` with `airspeed`, `altitude`, `angleOfAttack`, `stalled`,
each surface, rotor and propeller and, in `why`, what keeps it on the ground. A car or a boat with a spoiler or a rotor
and no `Aircraft` keeps its own answer, with `surfaces` and `rotors` added. `vehicle.set` with `position` or `upright`
leaves rotors under power turning. `vehicle.tune_report` drives wheels on a
road and refuses to judge an aircraft.

**What is not simulated.** The wash of a propeller or a rotor on the surfaces, one wing shading another, the ground
effect of a wing, compressibility near the speed of sound, retracting gear, damage and fuel. An engine does not twist the
craft against its propeller. Two bodies joined by a joint (a sling load) work as any joint does; what hangs from a
rotorcraft this way is not taken for the ground under it.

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
- `Tracks` without a wheeled `Vehicle` on its entity, or with all its wheels on one side.
- A `HoverCushion` with no dynamic `RigidBody3D` or with neither a `Collider3D` nor a `size`; a `hovercraft` without a
  `HoverCushion`.
- An `AeroSurface` or `Rotor` with no dynamic `RigidBody3D` on it or above it; an `Aircraft` without a `Vehicle` and a
  `RigidBody3D` on its entity, with nothing that lifts it, with its centre of lift ahead of its centre of mass, or with
  wrong `inputActions`.

## Telemetry

`vehicle.telemetry` records what a vehicle does, one sample per fixed step. Nothing is recorded, and nothing is spent,
until a vehicle is asked for; what is recorded never changes the simulation.

```
vehicle.telemetry {"entity": "car"}                       starts recording (the last 60 s are kept; `buffer` changes it)
game.step {"frames": 600}                                 drive it (vehicle.set, input, a script)
vehicle.telemetry {"entity": "car"}                       the summary of what happened
vehicle.telemetry {"entity": "car", "seconds": 5, "channels": ["speedKmh", "rpm", "load"]}
vehicle.telemetry {"entity": "car", "path": "telemetry/lap.csv"}
vehicle.telemetry {"entity": "car", "record": false}      reads what there is and stops
```

The reply's `summary` answers most questions without rows: top and mean speed, distance, rpm, gear changes,
acceleration, braking and lateral g, the best 0 to 100 km/h, the braking with the highest entry speed, laps (returns
within `lapRadius` metres of where the window starts) and, per wheel, load, travel, the time on the bump stop or in the
air, and slip. `channels` adds rows: `speed` (m/s), `speedKmh`, `rpm`, `gear`, `throttle`, `brake`, `handbrake`,
`clutch`, `steer`, `steeringAngle`, `accelLong`, `accelLat` (m/s^2), `x`, `y`, `z`, and per wheel `load` (N),
`slipRatio`, `slipAngle` (degrees), `compression` (m), `grounded`, `surface`, `angularSpeed`, `wheelAngle`,
`longitudinal` and `lateral` (N). A wheel channel alone gives a column per wheel; `"wheel_fl.load"` gives that one, with
the wheel's name or entity id before the dot. `format` chooses `json` or `csv` (always with a point for decimals). A long reply
keeps one row in `every`; `path` writes the rows to a `.csv` or `.json` file of the project.

Times are game time: a `time.scale` under 1 takes more samples per second. `vehicle.set` with `upright` or `position`, or a
jump, does not count as braking nor as distance.

Up to 8 vehicles are recorded at once, each at most ten minutes and 8 MB. Loading a scene drops every recording.

## Tune report

`vehicle.tune_report {"entity": "car"}` checks a vehicle and says what to change. It reads the `Vehicle` and `Wheel`
values and test-drives a copy on a flat dry road in a world of its own (yours is not touched): standing still, full
throttle, braking, and a circle that tightens until the tyres give up.

Each finding has a `severity` (`problem` or `note`), a `code`, a `message` in words, and the `field` and `entity` to
change. `ok` is true when there is no problem. It finds, among others: springs too stiff for the step or bottoming out,
a centre of mass so high that it tips, no driven wheel, shift speeds that never shift, a top speed set by the gearing,
wheelspin, weak brakes, wheels that lock, a wheel off the ground, an inside wheel that lifts in a turn, and understeer
or oversteer. `measured` holds 0 to 100 km/h, top speed, braking distance, the most lateral g and the balance. The same
vehicle gives the same report on the same machine.

A tracked vehicle is driven as one, without the circle: its findings say nothing of cornering. Boats and hovercraft
have no tune report.

The copy has its `Vehicle`, `Wheel`, `Tracks`, `Collider3D` and `RigidBody3D` values; a mesh collider is its box, and scripts do
not run on it. `abs` and `tractionControl` work as in the game; `stability` and `steerAssist` are off in the circle, so
that the balance it tells is that of the car and not of the aids (`notes` says so).
