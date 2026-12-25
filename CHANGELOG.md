# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.79](changelog/0.79.md), [0.78](changelog/0.78.md), [0.77](changelog/0.77.md), [0.76](changelog/0.76.md), [0.75](changelog/0.75.md), [0.74](changelog/0.74.md), [0.73](changelog/0.73.md), [0.72](changelog/0.72.md), [0.71](changelog/0.71.md), [0.70](changelog/0.70.md), [0.69](changelog/0.69.md), [0.68](changelog/0.68.md), [0.67](changelog/0.67.md), [0.66](changelog/0.66.md), [0.65](changelog/0.65.md), [0.64](changelog/0.64.md), [0.63](changelog/0.63.md), [0.62](changelog/0.62.md), [0.61](changelog/0.61.md), [0.60](changelog/0.60.md), [0.59](changelog/0.59.md), [0.58](changelog/0.58.md), [0.57](changelog/0.57.md), [0.56](changelog/0.56.md), [0.55](changelog/0.55.md), [0.54](changelog/0.54.md), [0.53](changelog/0.53.md), [0.52](changelog/0.52.md), [0.51](changelog/0.51.md), [0.50](changelog/0.50.md), [0.49](changelog/0.49.md), [0.48](changelog/0.48.md), [0.47](changelog/0.47.md), [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

## 0.80.0

Things you can drive: one command turns a model, or nothing at all, into a car, lorry, motorbike, tank, hovercraft,
boat, aeroplane, helicopter or drone that drives in Play, with its sounds, marks and dust, a camera that follows it,
driving aids, telemetry and a report that says what to tune. The new `3d-racing` template is a whole race to start from.

- **Vehicles in one command.** `vehicle.create` turns a model (or an entity's parts, or nothing) into a vehicle: it
  finds the wheels by name and by shape, measures radius, track and wheelbase, splits the model into a body and one file
  per wheel, and adds the rigid body, a chassis collider, `Vehicle` and the `Wheel`s, with `dryRun`, `replace` and undo;
  it says what it guessed. `vehicle.apply_preset` retunes a vehicle and keeps the fields you name. Presets `cityCar`,
  `sportsCar`, `offRoad`, `van`, `lorry`, `motorbike` and `kart`, each with an arcade, balanced or simulation feel.
- **They drive in Play.** Throttle, brake, steering, handbrake, clutch and gear come from fields or input actions; there
  is an engine with a torque curve, an automatic or manual gearbox, open, limited-slip and locked differentials,
  suspension with bump stops and anti-roll, tyres limited by load and grip, air and water, and moving ground that feels
  the wheels. A parked vehicle sleeps. Scripts get `entity.vehicle` (inputs, speed, rpm, gear, `resetUpright`,
  `teleport`, `setWheelEnabled`) and the events `vehicle.gear`, `vehicle.landed` and `vehicle.upset`. `vehicle.info`
  says why a vehicle does not move, and `vehicle.set` drives one.
- **The ground matters.** Surfaces have names (`Collider3D.surface`, `surface` on a Terrain layer, `surfaces` in
  factoria.json) with grip, rolling resistance, dust and mark colour, and wet and snow variants that follow the weather.
- **Driving aids.** ABS, traction and stability control, a steering aid that limits the lock to what the tyres hold and
  steers into a slide, turning in the air, and ramps for keyboard steering. The feels set them: `arcade` all of them,
  `balanced` (the default of `vehicle.create`) moderate ones, `simulation` none. Read-only flags say what is acting, for
  a HUD.
- **Trailers, articulated lorries and motorbikes.** A trailer takes the brakes of its tractor, rigs may have several,
  and `vehicle.hitch` / `vehicle.unhitch` couple and uncouple them in play without a jolt. A vehicle with its wheels on
  the centre line is balanced and leaned into its turns.
- **Tracks and hovercraft.** `Tracks` makes a wheeled vehicle a tank or an excavator (pivot on the spot, brake steering,
  a track drawn over the wheels); `HoverCushion` carries a body over ground and water. Presets `tank`, `excavator` and
  `hovercraft`.
- **Boats.** Rowing boat, motorboat, ship, sailing boat and jet ski, pushed by the new `Propeller` (steering thrust,
  rudder, thrust that fades out of the water) and `Sail`; `Buoyancy` gains drag along the hull's own axes (`hullDrag`)
  and planing (`planingLift`). Bodies that float without them behave as before.
- **Aircraft.** Light plane, jet, glider, helicopter and drone, with `AeroSurface` (wings that stall, flaps, drag, the
  scene's wind, air that thins with height), `Rotor` (ground effect, autorotation) and `Aircraft` (flying aids from 0 to
  1, and an arcade mode where the nose goes where the player looks). `vehicle.create` says where the centre of lift falls
  against the centre of mass.
- **Marks, dust, sound and rumble.** `VehicleEffects` leaves skid marks, raises dust, snow and spray by surface, plays
  engine loops that follow the rpm, tyre squeal, gravel, wind, gear and impact sounds, and rumbles the gamepad;
  `skidMarkPoints` in the scene settings caps the marks. `vehicle.create` adds it with synthesized sounds in
  `assets/audio/vehicles/` (`"sounds": false` leaves them out). None of it changes the simulation.
- **A follow camera for 3D.** `FollowCamera` follows any entity (chase, orbit or fixed), springs behind it, looks ahead,
  widens the view with speed, and comes closer instead of going through walls.
- **Telemetry and a tune report.** `vehicle.telemetry` records a vehicle step by step and summarises it (speed,
  0-100 km/h, braking distance, laps, load and slip of each wheel), as JSON or CSV. `vehicle.tune_report` test-drives a
  copy and says what is wrong and which field to change. View > Vehicle in the editor shows graphs, the wheels from
  above, engine and tyre curves and the report, and tunes values while the game runs; Apply to scene after Stop writes
  them as one undo step. Show colliders also draws suspension, forces and the centre of mass.
- **Template `3d-racing`** (`factoria new <name> --template 3d-racing`): a short circuit with a spline road and terrain,
  laps with checkpoints that cannot be cut, a saved best lap, three rivals that drive the same inputs, start lights,
  HUD, pause, restart, keyboard, gamepad and touch, and a bot that `play.auto` drives to a result. Every asset is made
  with the engine's own generators.
- 3D bodies: `RigidBody3D.centerOfMass` and `inertiaScale` for any body that turns; scripts read
  `physics.isSleeping(entity)` in 2D and 3D.
- `project.validate` checks wheels without a vehicle, a suspension too stiff for the step, a vehicle that would roll
  over and unknown surface names.
- A scene now loads back the read-only fields the engine saves.
- What the engine makes out of your files says where it came from: the parts `vehicle.create` splits out of a model and
  the caches `model.bake_cache` records carry the model's record of `assets.json` (origin, AI use, license, author,
  attribution) into the credits and the AI disclosure. `assets.check_licenses` no longer warns about a `license` that is
  already an SPDX id, as the engine's generators write it.
- `model.bake_cache` records models whose parts share materials (a car's four wheels); it refused them.
- Docs: docs/VEHICLES.md, and AI guide 9.21.4, from a model to a car that drives, sounds and races, and the same for a
  boat, a plane and a tank. New benchmarks `vehicle.driving_1`, `driving_20`, `driving_100` and `parked_100`.
