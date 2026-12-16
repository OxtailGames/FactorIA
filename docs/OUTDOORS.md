# Outdoors

A game that happens outside has a sky that changes and air that moves. This page covers a clock of the game day that
moves the sun and the moon, brings out the stars, and changes the ambient light and the fog by the hour, with events
scripts can listen to; one wind for the whole scene; and weather states (rain, storm, snow...) that blend over the time
of day. Each section stands alone.

The code lives in `fa/scene/time_of_day.h`, `fa/scene/outdoor.h`, `fa/scene/wind.h` and `fa/scene/weather.h`. Everything
below follows the game clock, never the wall clock: the same time at the same steps gives the same sky on every
platform.

## The `TimeOfDay` component

Add one `TimeOfDay` to any entity (a world has ONE: the first active one drives, a second one is ignored with a
warning).

| Field | Meaning |
|---|---|
| `time` | The hour, 0..24 (6.5 = half past six in the morning). Saved with the scene. |
| `dayLength` | Real seconds of game time per day. `0` = time stands still. Default 600. |
| `latitude` | Degrees, -90..90. Sets how high the sun climbs and how long the days are. |
| `dayOfYear` | 1..365. Sets the season and the moon's phase; it goes up by one each time the clock passes 24. |
| `north` | World heading of north, degrees about +Y. 0 = north is -Z, east is +X. |
| `sun`, `moon` | The entities whose directional `Light` are the sun and the moon. |
| `tint2D` | Default on. Drives `SceneSettings.tint2D`, the colour that multiplies the 2D world by the hour (see "The 2D day"). |
| `cycle` | A `*.daycycle.json`. Empty = the built-in day. |

Every fixed step the system (in the engine loop, next to the timeline) does this, in order:

1. advances `time` by `dt / dayLength * 24` hours and sends the events of the hours it crossed;
2. computes the direction of the sun and the moon (solar declination and hour angle from `latitude`, `dayOfYear` and
   `time`; the moon from a 29.53-day phase counted from `dayOfYear`, day 1 being a new moon);
3. aims `sun` and `moon` (their `Transform.rotation`; give them no rotated parent) and sets their `Light.color` and
   `Light.intensity`;
4. sets `SceneSettings.ambientLight`, `fogColor`, `skyStars`, `skyMoonDirection`, `skyMoonPhase` and (with `tint2D` on)
   `tint2D`, and the settings a cycle curve names (`fogDensity`, `skyExposure`, `cloudCoverage`).

Setting `time` from a script or the editor moves the clock there; no event is sent for the hours it skips.

`SceneSettings.skyStars` (0..1), `skyMoonDirection` and `skyMoonPhase` (0..1) can also be written by hand for a night
that never changes. The physical sky (`skyModel: "physical"`) draws them: a moon disc of `skyMoonSize` degrees lit by
`skyMoonPhase` with its terminator towards the sun, and procedural stars that turn with the clock
(docs/rendering/RENDERING_LIGHTING.md, "The night sky"). The gradient sky draws neither. The light of the night is the
moon's own `Light`.

### The built-in day (no `cycle`)

- The sun's intensity is the one you set on its `Light`, faded to 0 just below the horizon.
- The sun's colour turns warm near the horizon, unless the renderer does it already (`SceneSettings.skyModel` physical
  with `skyTintsSun` on, the default): then the colour stays as you set it.
- The moon's intensity is the one you set on its `Light`, scaled by its phase, 0 by day and while it is below the
  horizon.
- The ambient light and the fog colour you set are the colours of the day; at night they go dark and blue.
- The stars come out as the sun sinks from 3 to 12 degrees below the horizon.

### Your own edits are kept

The system keeps the value the author chose for each thing it drives (the base) and the value it wrote last step. When
what is in the world differs from what it wrote, a script or the editor changed it: that value becomes the new base. So
you tune the sun's `Light.intensity` or the `ambientLight` as always, and the day scales from what you set. Weather will
layer on the same base later (base, then time of day, then weather, then write; `fa/scene/outdoor.h`). A scene saved
while the system is driving holds the values it wrote; the editor's time preview ("Previewing the day in the editor")
never leaves them in the scene it saves. A saved game keeps the base: the component holds it in the internal field
`outdoorBase` (float bits; do not edit it), so after a load the morning sun is not the night's. A field a cycle stops
driving (a hot edit removes the curve of `fogDensity`, `skyExposure` or `cloudCoverage`, the only fields a cycle may
leave undriven) goes back to its base.

## `*.daycycle.json`

```json
{
  "version": 1,
  "curves": {
    "sunIntensity": [[0, 0], [5.5, 0], [7, 1], [17, 1], [19, 0], [24, 0]],
    "sunColor": [[0, "#ffffff"], [6, "#ff9a5a"], [9, "#fff4e0"], [17, "#fff4e0"], [19, "#ff7a3a"], [24, "#ffffff"]],
    "ambientLight": [[0, "#080c18"], [7, "#506080"], [12, "#8090b0"], [19, "#504860"], [24, "#080c18"]],
    "fogDensity": [[0, 0.02], [8, 0.005], [24, 0.02]]
  },
  "events": [{ "hour": 6, "name": "dawn" }, { "hour": 21.5, "name": "closingTime" }]
}
```

- The x axis of every curve is the hour, 0 to 24. Before the first key and after the last the value holds, so make the
  keys at 0 and 24 equal for a day that joins up.
- Scalar curves take every form of `Curve` (`[[hour, value], ...]`, `{"keys": ..., "interp": "smooth"}`, a number);
  colour curves are gradients (`[[hour, "#rrggbb"], ...]`). At most 16 keys per curve, at most 256 events.
- A curve gives the ABSOLUTE value of that hour and replaces the built-in curve of the same name. A name that is not in
  the file keeps its built-in curve (or, for `fogDensity`, `skyExposure` and `cloudCoverage`, which have none, the
  authored value).
- Curve names: `sunIntensity`, `sunColor`, `moonIntensity`, `moonColor`, `ambientLight`, `fogColor`, `fogDensity`,
  `skyExposure`, `cloudCoverage`, `skyStars`, `tint2D`.
- `events` send a game event with that name when the hour is crossed.

A file with a problem is logged with its path and the JSON pointer of the first mistake (an unknown curve name gets a
"did you mean"), and the built-in day is used (once per change of the file, not every check). When a file that loaded
before breaks in a hot edit, the previous document is kept until the file is fixed. The file is read again when `cycle`
changes and checked for changes every 60 steps (cached by path, modification time and size; a file saved in the last two
seconds is also compared by content, because a file's time moves in steps and a second save of the same size can keep
the same time).

### Schema, checks and commands

- `schemas/daycycle.schema.json` describes the file (`factoria docs read schemas/daycycle.schema.json`). The file has no
  `$schema` key: the game's reader refuses keys it does not know.
- `project.validate` checks every `*.daycycle.json` of the project. Errors, each at its JSON pointer with the fix: a
  curve name that does not exist (with "did you mean"), a key outside the hours 0..24, a value outside what the field
  takes (`sunIntensity` and `moonIntensity` from 0, `fogDensity` 0..10, `skyExposure` 0..16, `cloudCoverage` and
  `skyStars` 0..1), an event outside 0..24, and anything the game's reader refuses. Warnings: keys that are not in order
  of hour (the game sorts them) and a curve whose value at hour 0 differs from the one at hour 24, so the day jumps at
  midnight. `project.validate` is stricter than the loader: a value outside those ranges is an error even though the
  game would play it. A `TimeOfDay.cycle` that names a file that is not in the project is an error of the scene or
  prefab, like any missing asset; `project.graph` shows the file as `daycycle` and lists the scenes that use it.
- `daycycle.create {path, preset?, overwrite?}` writes a document from a preset: `temperate` (default), `desert`,
  `arctic` or `alien`. It refuses to replace a file unless `overwrite` is true. Then set `TimeOfDay.cycle` to the path.
- `timeofday.evaluate {entity?, time?}` gives what the scene's `TimeOfDay` (or `entity`) produces at an hour, with its
  latitude, day, `north` and `cycle`, without running the game and without changing anything: the sun and moon direction
  and elevation, the moon phase and age, `stars`, the sun and moon colour and intensity, `ambientLight`, `fogColor`, and
  `fogDensity`, `skyExposure` and `cloudCoverage` when the cycle draws them. The sun and moon intensities start from the
  Light of the `sun` and `moon` entities (the value at full day / full moon). To check a cycle, call it at 0, 6, 12, 18
  and 21. A `sun` or `moon` entity without a directional Light is ignored, as in the game. A `cycle` that does not load
  is an error for this command, while the game logs a warning and plays the built-in day.

## Events

Game events (`world.on("timeOfDay.hour", e => ...)`), all with data `{hour}`:

| Event | When |
|---|---|
| `timeOfDay.hour` | each whole hour crossed (hour 0..23) |
| `timeOfDay.sunrise`, `timeOfDay.sunset` | the sun's elevation crosses 0 (none at a latitude and season where it never does) |
| the cycle's names | the hour written in the cycle |

A step that crosses several hours (a short `dayLength`, a long step) sends every one of them in time order, also
past 24. At most 30 days of events are sent by one step.

## Wind

One wind for the whole scene moves foliage, sprites, particles, spring bones and the clouds, so a gust that bends the
grass also pulls the hair and carries the dust. It lives on `SceneSettings` (the `settings` of the scene); each thing
that reads it keeps its own multiplier, `sceneWind` (1 = as the scene blows, 0 = ignores the wind).

| `SceneSettings` field | What it does |
|---|---|
| `wind` | Vec3: the wind's direction times its speed, in metres per second, along the world axes (clamped to 1000 per axis). A 3D scene uses x and z for the ground and y for an updraught; a 2D scene reads x and y (the screen). `[0, 0, 0]` (default) = no wind: nothing in an existing scene changes. |
| `windGust` | 0..1 (default 0). How much gusts vary the speed: the wind blows between `1 - windGust` and `1 + windGust` times `wind`, always in the same direction. 0 = a steady wind. |
| `windGustFrequency` | 0..10 (default 0.25). How fast the gusts come, in gusts per second; they travel with the wind, about 30 m times this a second. |

The gusts are a smooth noise of the engine clock (`world.time()`, never the wall clock) and of the place: two places
have different gusts at the same instant, a replay or a fixed step blows the same wind, and a paused game holds still.
In a script, nothing needs to be done: setting `wind` is enough.

In a 2D scene 1 m is 100 world units (the same ratio as `gravity2D` -980 against `gravity3D` -9.81): `wind` `[3, 0, 0]`
moves things at 300 units a second.

What reads it (the multiplier is a field of each component):

- **Foliage** (`sceneWind`, 0..4): adds a lean along the wind to the sway of `windStrength`: about 0.04 m of lean at the
  top of an instance for every m/s of wind (at most 3 m), with a flutter of a third on top that follows the position.
  The wind is read at each instance's own place, so a gust is smooth across the field and two plants either side of a
  chunk border lean alike; a chunk grows its bounds for the lean so it is not culled while it leans into view, and the
  wind never changes which instances are drawn. Reduce Motion does not affect the foliage. A mesh with the wind channel
  (below, "Three levels of wind for plants") is moved by the GPU instead, and `windStiffness` reduces the sway of both ways.
- **SpriteFx** (`sceneWind`, 0..4): adds to the effect's wind sway half a pixel of `windLean` for every m/s of wind
  along x (a wind to the left leans left) and a quarter of a pixel of `windStrength` for every m/s of wind along x and y
  (the sway, at `windSpeed`), on top of what the effect sets. A SpriteFx with `windStrength` and `windLean` at 0 sways
  in the wind all the same while `sceneWind` is above 0. It acts on a sprite and a tilemap; a SpriteFx on a Text or a UI
  widget does not read the scene wind. With Reduce Motion on, the lean stays and the gusts and the sway do not move.
- **ParticleEmitter** (`sceneWind`, 0..10): the wind is a force that acts through `drag`: every step the velocity moves
  towards the wind's velocity by the share `drag` takes from it. A particle with no `drag` is not pushed; one with a
  high `drag` follows the wind closely (smoke, dust, leaves); a `worldSpace` emitter only, since the particles of a
  local-space emitter are carried by the emitter. A screen-space emitter ignores it. Reduce Motion does not affect the
  particles.
- **SpringBones** and **SpringBones2D** (`sceneWind`, 0..10): an acceleration of 0.6 per m/s of the wind (gusts
  included) is added to `gravity`: hair, a tail or a cape blow downwind. `SpringBones` reads the wind at the entity that
  holds the component, `SpringBones2D` at its first bone. A chain in the wind never goes to sleep; it falls asleep again
  after the wind stops and the chain hangs still.
- **Clouds** (`skyModel` `physical`): drift along `cloudWind` plus the horizontal scene wind (x and z). `cloudWind`
  stays, for a sky that moves on its own; set `wind` for one that follows the grass. The clouds follow the steady wind,
  not the gusts. The cloud offset is the wind times the game time, so changing `wind` or `cloudWind` while the game runs
  makes the clouds jump to where the new wind would have carried them: set the wind before the scene starts, or change
  it between scenes.
- **Water2D** does not read the wind. **Water** (3D) does: an ocean with a negative `windSpeed` or `windDirection` reads
  the steady wind (no gusts) times its `sceneWind` ("Water", below).

- **MeshRenderer** (`sceneWind`, 0..4, default 1): a mesh with the wind channel is moved by the three levels below. A mesh
  without the channel is not moved by the wind (a MeshRenderer has no CPU sway; use Foliage for that).

### Three levels of wind for plants

A model whose vertices carry the wind channel (the second vertex colour set, `COLOR_1`, which the `tree` op of the model
document writes: red = the trunk weight, green = the branch weight, blue = the leaf weight, alpha = the phase of the
branch) is moved by the vertex stage of the GPU, in three levels that add up:

| Level | What moves | Weight | Looks like |
|---|---|---|---|
| Trunk | the whole plant, by height | red | a slow sway and lean along the scene wind; the same formula as the CPU sway of Foliage (`windStrength` metres, `windFrequency` swings per second, plus the lean of `sceneWind`) |
| Branches | each branch, around its own root | green and the phase (alpha) | a medium swing, about three times the trunk's frequency, along and across the wind; its amplitude follows the wind (35% of the plant's total sway) |
| Leaves | each leaf | blue | a fast, small flutter (about 7 times the trunk's frequency) of `0.02 + 0.1 * sway` metres, in every direction, with the phase of the vertex |

The direction and the amount come from the scene wind and its gusts (`SceneSettings.wind`, `windGust`, `windGustFrequency`),
read at the place of the plant: the vertex stage computes the same gust noise as the CPU (`WindField::at`), so a
plant on the GPU and a Foliage instance beside it lean together. The fields, on `Foliage` (for its instances) and on
`MeshRenderer` (for a loose mesh): `windStrength` (the trunk's sway in metres, 0 = only the lean of the scene wind),
`windFrequency` (swings per second), `sceneWind` (how much the scene's wind counts), `branchWind` (0..4, the branch level
times this, 0 = off), `leafWind` (0..4, the same for the leaves) and `windStiffness` (0..1, how much of all of it the
plant resists: 1 = it does not move). A `MeshRenderer` has `windStrength` 0 by default; `Foliage` keeps its own defaults.

- **Graphics preset.** `vegetationQuality` (UPSCALING_PRESETS.md): `off` = no wind at all on plants (Foliage instances stand
  still too), `cheap` = the trunk level only, `full` = the three levels. The same level applies in the colour pass, the
  depth prepass and the shadow maps, so the shadow of a plant moves with it.
- **Motion vectors.** The depth prepass draws the plant a second time with the clock of the frame before and the model of the
  frame before, so TAA and the motion blur see the sway as motion of the pixels.
- **Cost.** A mesh without the wind channel draws as before, with no extra work. A mesh with the channel costs a handful
  of sines per vertex (more where `windGust` is above 0: the gust noise is a few hashes); no texture is read and no buffer is
  added to the draw (the channel is read from the vertex buffer of the lightmap UV, which such a mesh does not otherwise use).
- **Foliage.** A Foliage whose mesh has the channel hands its instances unsheared to the draw (the GPU moves them), and it
  grows each instance's bounds by the largest reach of the three levels so a plant that sways into view is not culled. A
  Foliage whose mesh has no channel keeps its CPU shear.
- **Still, whatever the wind:** a draw with a material (a custom material, which includes the clip leaf cards), a skinned or morphed mesh or one with an Animator, a lightmapped mesh, a mesh drawn
  from mesh buffers, the sub-surface and debug-view passes. Ray tracing (shadows, reflections, GI, translucency) and the
  path tracer see the plant at its rest pose: they do not know the wind. The culling and shadow-caster bounds of a loose
  `MeshRenderer` do not grow with the wind (only Foliage's do), so a loose plant that sways more than its bounds' edge can
  be culled a frame early at the border of the screen.

Reduce Motion: only `SpriteFx` changes (it drops the gusts and the sway and keeps the steady lean); foliage, particles
and spring bones blow as usual.

Where it is not read: the editor's particle preview and the particle-budget estimate (`vfx.*`) show an effect in still
air.

### Calm zones and plants that step aside

`Foliage.windMask` (painted by `foliage.paint_wind`) multiplies the wind of each instance by the cell it stands in, and
`Foliage.pushRadius`, `pushStrength` and `pushTag` bend the plants away from the actors as a stateless function of their distance in
that frame; `vegetationQuality` `off` stops both. The whole description is in docs/BIG_WORLDS_TERRAIN.md, "Wind zones and plants
that step aside".

## Weather

A `Weather` component blends weather STATES and turns the blend into cloud cover, fog, wind and dimmed light, and into
the values rain, wet ground and ambience read (`weather_output`). Every fixed step the order is: the authored values,
then `TimeOfDay`, then `Weather` on top of what TimeOfDay left. A scene with no `Weather` is not touched at all.

There is no `weather.set` command (there are no TimeOfDay commands either): a script writes the component's `state`
field like any other component field (`scene.set_component`, or the entity's component in a script), and the next step
blends to it.


### The states

A state is a set of targets; every field is optional and an absent one leaves the value alone. The seven built-in states
need no file:

| State | Clouds | Fog added | Wind m/s | Sun dimmed | Falls | Wet / snow / puddles | Lightning per minute |
|---|---|---|---|---|---|---|---|
| `clear` | 0.10 | 0 | 2 | 0 | | 0 | 0 |
| `cloudy` | 0.65 | 0 | 4 | 0.25 | | 0 | 0 |
| `rain` | 0.85 | 0.004 | 5 | 0.5 | rain 0.6 | 0.9 / 0 / 0.6 | 0 |
| `storm` | 1.0 | 0.008 | 12 | 0.75 | rain 1.0 | 1 / 0 / 1 | 6 |
| `snow` | 0.8 | 0.006 | 3 | 0.35 | snow 0.6 | 0.2 / 1 / 0 | 0 |
| `fog` | 0.5 | 0.04 | 1 | 0.3 | | 0.2 / 0 / 0 | 0 |
| `sandstorm` | 0.5 | 0.03 | 14 | 0.5 | dust 0.8 | 0 | 0 |

Your own state is a `*.weather.json` (`Weather.state` takes its project path; the file is read when the state is first
asked for):

```json
{ "version": 1, "cloudCoverage": 0.9, "cloudDensity": 0.8, "fogDensity": 0.01, "fogColor": [0.5, 0.5, 0.6],
  "windSpeed": 8, "windGust": 0.4, "sunDim": 0.6, "exposure": -0.2,
  "precipitation": 0.6, "precipitationKind": "rain", "wetness": 0.9, "snowCover": 0, "puddles": 0.6, "lightning": 3 }
```

- `cloudCoverage`, `cloudDensity` replace `SceneSettings.cloudCoverage` and `cloudDensity`.
- `fogDensity` (0..10) is ADDED to the scene's fog density: rain adds a mist, it never thins a fog the scene has.
  `fogColor` replaces the fog colour (the alpha stays).
- `wind` ([x, y, z] m/s) replaces `SceneSettings.wind`; `windSpeed` keeps the authored direction and sets the speed (+X
  when the scene has no wind); `windGust` (0..1) replaces `SceneSettings.windGust`.
- `sunDim` (0..1) multiplies the sun's and the moon's `Light.intensity` by `1 - sunDim`, and the ambient light by `1 -
  0.4 * sunDim`. `exposure` (stops, -4..4) is added to `skyExposure`.
- `precipitation` (0..1) and `precipitationKind` (`none`, `rain`, `snow`, `dust`; with a precipitation and no kind it is
  rain) say what falls. `wetness`, `snowCover` and `puddles` (0..1) are TARGETS: the levels move toward them (below),
  they do not jump.
- `lightning` is flashes per minute (0..120).
- `ambience` (a project path of a sound), `ambienceVolume` (0..1, default 1) and `thunder` (a list of up to 16 sound
  paths) give the state its sound (see "Ambience" below).

A file with an unknown key, a number out of range or a bad kind is refused with the JSON pointer and a "did you mean".
The file is checked for edits every 60 steps: a good edit is picked up while the game runs, a broken one keeps the
previous document (a warning says why). A name that is neither a built-in state nor a readable file is refused when a
script asks for it and `state` goes back to the state that was current.

#### Weather schema, checks and commands

- `schemas/weather.schema.json` describes the file (every key, its range and what it does; unknown keys are refused, as
  the game's parser does). It also lists the optional ambience keys `ambience` (the project path of an audio clip),
  `ambienceVolume` (0..1) and `thunder` (a list of audio clip paths).
- `project.validate` checks every `*.weather.json`. Errors, each with its JSON pointer and the fix: an unknown key (with
  a "did you mean"), a value of the wrong type or outside its range, a `precipitationKind` that is not `none`, `rain`,
  `snow` or `dust`, an `ambience` or `thunder` clip that is not an audio file of the project, and anything the game's
  parser refuses. Warnings: a `precipitation` above 0 with kind `none`, a kind with no `precipitation`, `thunder` clips
  with no `lightning`, an `ambienceVolume` with no `ambience`, a state that sets nothing.
- The same check reads every `Weather` in the scenes and prefabs: `state`, and the `state` of each `schedule` and `pool`
  entry, must be a built-in name or an existing file (an error with a "did you mean" for a name, or the folder's nearest
  file for a path).
- `project.graph` shows a weather document as kind `weather`: the scenes that use it (through `Weather.state`,
  `schedule` and `pool`), the audio clips it names, and it lists a document no scene reaches under `unused`.
- `weather.create {path, preset?, overwrite?}` writes a document that starts from a built-in state (`preset`: `rain` by
  default, or `clear`, `cloudy`, `storm`, `snow`, `fog`, `sandstorm`). The document is parsed with the game's parser
  before it is written, and an existing file is only replaced with `overwrite`. Then set `Weather.state` to the path and
  run `project.validate`.

### The component

| Field | Meaning |
|---|---|
| `enabled` | Off = the scene's authored values come back and no event is sent. |
| `state` | The state to be in. A script that writes it gets a blend to the new state. Also shows the current state in `schedule` and `seeded` modes. |
| `transition` | Seconds of a blend (smooth start and end). `0` = at once. A blend interrupted by another starts from where it is, with no jump. |
| `mode` | `manual` (the `state` field only), `schedule` (by the hour) or `seeded` (random durations from the pool). |
| `schedule` | `[{"hour": 6, "state": "clear"}, {"hour": 15, "state": "rain"}]`, at most 256 entries. The entry in force is the last one at or before the hour (the last of the day before for the hours before the first). The hour is the `TimeOfDay`'s `time`; with no TimeOfDay it is this component's own clock over `dayLength`. |
| `pool`, `seed`, `minDuration`, `maxDuration` | Seeded: `[{"state": "clear", "weight": 3}, ...]` (at most 64), each state stays between `minDuration` and `maxDuration` seconds. The same `seed` gives the same sequence on every platform and for any step size; its own random streams never touch `world.rng()`. |
| `dayLength` | Seconds of a day for the schedule when the scene has no TimeOfDay. |
| `shape`, `size`, `blendDistance` | Make it regional: `global` (default), `box`, `circle` or `sphere`, as a post-processing volume. The camera inside the shape gets all of it, outside it fades to nothing over `blendDistance`. With no active camera the point is the world origin. |
| `priority`, `weight` | Regions apply in ascending `priority` over the global weather (ties by entity); `weight` 0..1 scales the strength. |
| `wetnessRise`, `wetnessFall`, `snowRise`, `snowFall`, `puddleRise`, `puddleFall` | Levels per second: wet ground rises 0.1 a second in rain and dries 0.01 a second after it, snow builds at 0.02 and melts at 0.004, puddles rise at 0.05 and dry at 0.005 (the defaults). |
| `sun`, `moon` | The Lights to dim. Empty = the ones of the TimeOfDay. |
| `ambience`, `ambienceVolume`, `ambienceBus`, `ambienceClips`, `thunder` | The sound of this Weather, see "Ambience". |
| `precipitationParticles`, `precipitationLooks` | The rain, snow or sand that falls around the camera, see "Precipitation". |

A scene that starts in a state starts in it (no blend, no events, the levels at its targets).

### What a script reads

`weather_output(world)` (C++, `fa/scene/weather.h`) is a plain struct that is valid after the step: `active`, `state`,
`precipitation`, `kind`, `wetness`, `snowCover`, `puddles`, `lightningFlash` (0..1, the flash now, it falls to 0 in a
quarter of a second), `wind`, `cloudCoverage`, `fogDensity`, `sunDim` and `beds` (with `bedCount`, the looping sounds,
see "Ambience"). `state` is the target state of the strongest Weather at the camera (of equal ones, the later by
priority). Regional Weathers fold into it by the camera's place. It is all zero with no Weather.

| Event | When, with the data |
|---|---|
| `weather.changed` | a new state starts blending: `{state, previous, transition, region}` |
| `weather.settled` | the blend reached its state: `{state}` |
| `weather.lightning` | a flash, about `lightning` times a minute, at random moments of a stream seeded by `seed`: `{strength, distance, pick, state}`: `strength` 0.6..1, `distance` 0 (overhead) to 1 (far) and `pick` 0..1 (which thunder clip) come from the same seeded stream. Only while this Weather has strength at the camera. |

The component saves its blend, the surface levels, the timers and the random streams, so a save and load in the middle
of a transition continues exactly like a run that never stopped. Disabling or removing the component gives the authored
values back.

### Ambience

A Weather plays a looping BED for the state it is in and crossfades it with the blend: the bed of the old state fades
out as the one of the new state fades in, and a regional Weather's beds follow its strength at the camera like every
other value. The engine ships no audio, so the seven built-in states have NO sound until you give them a clip; with no
clip named nothing plays.

Where the clip comes from, in this order, for each state:

1. `Weather.ambienceClips`: `{"rain": "assets/sfx/rain.ogg", "storm": {"clip": "assets/sfx/storm.ogg", "volume": 0.8},
   "snow": false}`. It names the bed of a state (also a built-in one), with an optional volume; `false`, `null` or `""`
   turn the bed of that state off.
2. The `ambience` (and `ambienceVolume`) of the state's `*.weather.json`: `{"windSpeed": 12, "ambience":
   "assets/sfx/gale.ogg", "ambienceVolume": 0.7, "thunder": ["assets/sfx/thunder1.ogg"]}`.

`Weather.ambience = false` silences the whole Weather (beds and thunder). The level of a bed is the volume of its entry
times `Weather.ambienceVolume` times how hard the state falls or blows (`0.35 + 0.65 * precipitation`; a state with no
precipitation but a `windSpeed`: `0.35 + 0.65 * windSpeed / 20`, so a gale is louder than a breeze; a state with
neither: 1) times the blend. The beds fold like the other values (the output holds at most 8, the loudest first). A
level change moves the voice in about 0.3 s and a new bed fades in over 0.75 s, so a blend of any length is smooth. A
bed fades out over one second when it is no longer wanted, then stops (counted in real time, so it also stops at
`time.scale` 0). The beds play on `Weather.ambienceBus` (default `"sfx"`; the engine has no ambience bus of its own:
declare one in `factoria.json` `audio.buses`, e.g. `{"name": "ambience", "parent": "sfx"}`, and set `ambienceBus` to it
to route, duck or snapshot the weather on its own). They loop with a high priority, so a crowded mixer keeps them. A
clip that cannot be loaded is reported once by the mixer and not asked again. A bed whose voice is stopped from outside
(a script's `audio.stop_all`, a crowded mixer taking the voice) is started again about every five seconds while the
state still wants it, and a changed `ambienceBus` restarts the voice on the new bus.

Thunder: on every `weather.lightning` of a Weather with ambience on, one clip of its `thunder` list (the component's
when it is not empty, else the state's document) is played on the same bus. The clip is picked by the event's `pick` and
starts after `distance * 6` seconds (a strike far away is heard late) at a volume of `strength * (1 - 0.6 * distance)`
times `ambienceVolume` and times the Weather's strength at the camera (a regional Weather far away is quiet, as its beds
are). All of it comes from the Weather's seeded lightning stream, so a seed gives the same storm on every run and
platform. A save and load keeps the stream, not a thunder that was still waiting for its delay.

Disabling or removing the Weather fades the beds out and stops them, a scene load stops them at once; a world with no
Weather runs none of this. The bridge is the runtime's (`fa/runtime/weather_audio.h`); a game with its own sound code
can read `weather_output().beds` itself.

### Precipitation

While a `Weather` is raining, snowing or blowing sand, the engine keeps ONE particle emitter (`weatherPrecipitation`) in
front of the active camera, in world space. The emitter is driven state: it is rebuilt from the Weather after every load
and every edit, it is never saved, snapshotted, listed in the hierarchy or shown in a scene diff, and it removes itself
a few seconds after the precipitation stops. A scene with no `Weather` creates nothing and pays nothing, and
`precipitation` 0 spawns nothing. The settings (`precipitationParticles`, `precipitationLooks`) are read from the first
enabled Weather by priority, whatever its strength at the camera; what falls, how much and the wind are the values of
`weather_output` at the camera.

| Kind | Look (3D, metres) |
|---|---|
| `rain` | thin blue-grey drops that fall about 10 m/s and live 1.6 s, 1800 a second at precipitation 1 |
| `snow` | white flakes that fall about 1.5 m/s, drift on a little noise and live 11 s, 350 a second |
| `dust` (sand) | warm, soft grains blown across the view at the camera's height, 1200 a second |

There is no `hail` kind: the weather kinds are rain, snow and dust, and dust is the sand. The rate is the look's rate
times `precipitation`. The wind is the scene's wind (`SceneSettings.wind`, "Wind"): the emitter has `sceneWind` on, so
the drops lean and drift with it, and the emitter is placed upwind of the camera so the drops arrive over it. The
particles live in world space: a camera that turns or moves leaves the drops where they are, and the emitter moves with
it.

Fields of `Weather`:

| Field | Meaning |
|---|---|
| `precipitationParticles` | Default `true`. `false` = no emitter and no cover map for this Weather (the weather values, wet ground and sound go on). A scene whose Weathers all have it off does none of this. |
| `precipitationLooks` | Your own look: `{"rain": "prefabs/rain.prefab.json", "snow": "...", "dust": "..."}`, a prefab whose first `ParticleEmitter` is the look (texture, sizes, colours, lifetime, gravity, drag, noise, rate at precipitation 1). The system keeps the PLACE: it forces world space, the camera-following box, the scene wind, the rate times `precipitation`, `autoDestroy`, and the cap below. Each path is read once; a file that cannot be read, or has no `ParticleEmitter`, warns once and the built-in look is used. A kind with no entry uses the built-in. A key that is not a kind (`hail`, `snw`), a value that is not a path text, or a field that is not an object does nothing and warns once per key (with a "did you mean" among rain, snow and dust). When the kind (or the prefab) changes, a new emitter starts and the drops of the old one fall out with the look they had. |

Limits and costs. The emitter never has more than 4000 live particles (`ParticleEmitter.maxParticles` is clamped to it,
the engine's own cap is 10000), so a heavy storm costs a fixed amount however long it lasts. A scene that starts raining
starts with a full sky: the built-in rain and snow set `prewarm` to their lifetime, so the first frame already holds the
drops that have been falling for that long (a fixed number of steps, see `prewarm` in docs/PARTICLES.md; the same drops
every run). Rain is drawn as streaks: the built-in look sets `velocityStretch` so each drop is as long as it travels in
0.04 s, with its head on the drop; snow stays a dot. Drops stop where they land: in 3D a drop dies on the ground the
cover map knows, as it dies under a roof, and the built-in rain throws a short splash (the sub-emitter `collision` of
the drop) from the spot where it hit. A look of your own through `precipitationLooks` gets the same ground and roofs; it
has no splash, streaks or prewarm unless its emitter sets them.

### Roofs: the cover map

Rain does not fall under a roof. The engine keeps a CPU cover map for it: a grid of 32 x 32 cells of 1 m (32 x 32 m)
centred on the active camera. Each cell holds what two rays cast from the cell's centre, at the camera's height,
found: a ray straight UP, 12 m long, for the underside of a static collider (a roof, or nothing), and a ray straight
DOWN, 40 m long, for the top of the first static collider (the ground, or nothing). The rays hit `Collider3D`s of
bodies that are `static` (or have no body) on every layer; triggers and everything that moves are looked through, so
the map does not flicker with a crate or the player: a body that is `dynamic` or `kinematic`, a
`CharacterController3D` (the player's capsule has no body) and a `Collider3D` that is the child of one of those. A
`Terrain` adds its own height at the cell, so a terrain with `collision` off, or a hill that rises above the camera,
is a ground too. A drop that is in a covered cell, below that roof, dies there; a drop that reaches the ground of its
cell dies there (and a roof wins when both would stop it).

The map costs 64 cells a fixed step, each with an up and a down ray: 128 raycasts a step at least (twice the cost of
roofs alone). A ray whose first hit is something that moves casts a second one that lists what is along it, nearest
first, and the first static collider of that list is the answer, so a scene with moving bodies on its rays pays more,
up to 256 when every ray starts through one. The list holds at most 32 bodies: behind more than 32 moving bodies on
one ray the roof is not seen. A full refresh of the 1024 cells still takes 16 steps (a quarter of a second at 60 Hz),
the work of a step is always the same and does not depend on the speed of the machine. It is deterministic: the cells
are anchored to the world, walked in a fixed order, no random numbers and no clock. When the camera moves a cell the
window slides; the cells that stay keep their answer, the ones that come in are unknown (and let the drops through)
until their rays are cast. The first frame of a rain is the same: the prewarmed drops exist before the map has
measured anything, so for up to those 16 steps the ones under a roof or below the ground are still alive and then
disappear. A floating-origin rebase empties the map. The map only runs while something wet or falling is in the scene
(precipitation, wet ground, snow or puddles above 0) with a perspective camera, and its memory is a fixed array of
about 20 KB.

The same map keeps the weather look of the lit shader (wetness, snow cover, puddles and their ripples; see "The weather
look") off a surface under a roof.

Limits, so you know what it does not do: the rays start at the camera's height, so a roof BELOW the camera (the camera
on a balcony over a porch) does not count, a roof further than 12 m above it does not count, and a ground that is a
collider and is higher than the camera, or more than 40 m below it, is not seen (a `Terrain` is: its height is read, not
cast); the rain falls straight down for the cover test even where the wind slants it. Only the 3D physics is asked; a
scene with no 3D colliders is all open (no ground: the drops fall until their lifetime ends).

`weather.covered {x, y, z}` (a command, read-only) asks the map about a world point and answers `{covered, known,
roofY}`: `known` is false when the map cannot say (no Weather, `precipitationParticles` off, a 2D camera, a point more
than 16 m from the camera or one whose cell has not been cast yet) and `covered` is then false; `roofY` is the height of
the roof over the cell, or null. Use it for sheltered NPCs, a "drying off" state or a wet footstep; the grid is the map
the particles use, so what the player sees and what the command says agree. The values are rounded to millimetres.

### 2D

The same values are written in a 2D scene (cloud cover, fog, wind, light, `weather_output`). The precipitation has a
2D form: with an orthographic camera the emitter is a 2D emitter in world space: a strip a little wider than the view
above its top edge, which follows the camera and its zoom, scaled to the view (the drops are bigger, in world units,
the smaller the pixels per unit are, and a wind of 1 m/s is 100 units a second as in the rest of the 2D engine). Rain
and snow fall through the whole view, and sand fills it. A 2D scene has NO cover map: top-down and side-on games use
the same components and "up" is not the same in both, so the roofs of a 2D game are yours: a `precipitationLooks`
prefab that you place, or `precipitationParticles` off and your own emitter with `sceneWind` on. `weather.covered`
answers `known: false`. The look is sized to the view when the emitter is built: the drops are as big as the view's
height in world units says, so a game scaled by its render target (`scaleMode` expand) sees them follow the size of
the view; a zoom rebuilds the emitter in steps of about a fifth of the view's height, and the drops already in the air
take the new size and gravity at once (they live a few seconds). A change of kind (rain to snow) is not like that: a
new emitter starts and the drops of the old one fall out as they were. The wet and snowy look below belongs to 3D
meshes and the terrain; a 2D sprite or tilemap reads `fa_weather` in its own material.

### The weather look

Every frame the renderer hands `weather_output` to the shaders as two `vec4`: `fa_weather = (wetness, snowCover,
lightningFlash, puddles)` and `fa_weather2 = (rain rate, snow rate, wind x, wind z)` (the rate is `precipitation` while
the kind is that one, else 0; the wind is in m/s), in every program that has `fa_time` (meshes, terrain, sprites,
tilemaps, the sky, the post-process passes) and in custom shaders ([Shaders](SHADERS.md#the-snippet)). With no
`Weather`, or with all four at 0, the picture is exactly the one a scene without this feature draws (`fa_weather2` is
not scaled by `weatherResponse`; the ripples vanish with the puddles they live in).

The engine's lit shader (every `MeshRenderer` and the `Terrain`) answers to it by itself, after the surface and the
decals are known:

| What | How |
|---|---|
| Wet | A porous surface (the albedo times `1 - metallic`) darkens by up to 40% at wetness 1, its roughness falls towards 0.25, and a thin clear coat (strength 0.3 at wetness 1, roughness 0.1) adds the sheen of a film of water. A metal is only made shinier, never darker or coated. |
| Snow | Where the world normal looks up the snow lies: the weight is `snowCover` times `smoothstep(0.35, 0.75, normal.y)` (nothing on a vertical wall, full from about 41 degrees of slope). That part goes 95% of the way to snow white (0.92 in a gamma-space scene, 0.85 in a linear one), its roughness goes to 0.9, and its metal and clear coat are lost. Snow covers the wet: a snowy part is not darkened or made shiny by wetness. |
| Puddles | Only on flat ground: where the geometric normal is within about 20 degrees of up (a wall or a slope has none, and neither has a sphere's side). The ground's own noise (value noise of the absolute x and z, no texture, the same spots every frame, and the same after a floating-origin rebase; the pattern repeats every 1280 m and follows the origin in whole metres, so a fractional origin from a hand-edited scene shifts it by up to half a metre) is the depth: the water stands where it is below `puddles * 0.5`, so the low spots fill first and about half of the flat ground is under water at 1. A puddle darkens the albedo by up to 45%, has no metal, roughness 0.02, a normal flattened towards up and a full clear coat (roughness 0.03), so it mirrors the sky and the lights. Snow covers it. |
| Ripples | While the weather rains (`precipitationKind` `rain`, `fa_weather2.x` the rate), the water of a puddle shows rings that grow from the drops: one drop per 0.33 m cell, each cell with its own phase and its own spot, so no two rings run together. A ring takes 4/3 of a second to grow (a speed that does not depend on the rain, so a rain that changes never makes the rings jump) and fades out at the edge of its cell. The rate only decides how many cells have a drop: 30% of them in a drizzle, all in a downpour; snow, dust and dry weather show still water. The rings are 3 cm apart, so the amplitude fades to 0 where a pixel covers more than about 1.5 cm of the water (a wavelength under 2 pixels): far away or at a grazing angle the water is still, never shimmering. Deterministic: a function of the absolute world position and the game clock. |
| Lightning | `lightningFlash` brightens the ambient light, the sky colour the meshes reflect and the visible sky by `1 + 3 * flash` (a full flash is four times as bright), through the same value on every rasterized mesh (the ray-traced hit shading and the baked probes do not add it), so a flash needs no light of its own and a frame is a function of the value only. The flash falls from 1 to 0 in `kWeatherFlashSeconds`, a quarter of a second. |

Under a roof none of it shows. The renderer sends the cover map (see "Roofs: the cover map") to the lit shader, which
takes a point 0.3 m out of the surface along its geometric normal (the inner face of a wall lands in the covered cell,
its outer face in the open one) and spares the surface when that point is below the roof of its cell. The wetness, the
snow cover and the puddles (and so the ripples) are then scaled by how sheltered the surface is; the edge of a covered
cell is blended over about half a metre so the 1 m cells do not show as steps. The lightning flash is not affected. The shelter
is part of the engine's own look only: the `fa_weather` values a custom `surface()` or a `full` shader reads are not reduced
under a roof. A map made before a floating-origin rebase is not used again until the scene has moved its window to the
new origin (its next update): the frame in between is drawn as in the open.
Limits: only the 32 x 32 m window around the camera is sheltered (outside it the look is as in the open), the rays
that build the map start at the camera's height (a floor under a roof that is lower than the camera, seen from a tower,
is not found) and find roofs within 12 m above it, the map exists only while `precipitationParticles` is on and a 3D
perspective camera draws, and a project with 3D lighting off has no shelter (the roof map travels in the light data
texture).

`MeshRenderer.weatherResponse` and `Terrain.weatherResponse` (0..1, default 1) scale the wetness, the snow cover and the
puddles of one mesh or terrain: 0 turns the look off (an indoor prop, water, glass, a mesh whose colours must not
change), 0.5 is half as strong. It is part of the draw's batch key, so two meshes with different values are two draws.
The flash is not scaled.

Which materials respond:

- A lit opaque or transparent mesh with the built-in material or a `surface()` material: yes. A custom `surface()` runs
  first and the weather look is applied to the surface it left; a custom `lighting()` hook receives that changed
  `Surface`. A transparent mesh is made wet or snowy like an opaque one: set `weatherResponse` to 0 on water and glass.
- An `unlit` mesh: no, it draws its colour as it is (a custom material of it may read `fa_weather`).
- A material in `full` mode: no wet or snowy look, it draws everything itself; read `fa_weather` in it. The engine's
  `fa_environment` and `fa_sky_reflection` it may call already carry the flash; the `fa_ambient` value does not.
- Sprites, tilemaps, UI and post-process passes: no change by themselves; they read `fa_weather` (the 2D lit program
  draws no weather look).

A script cannot read `weather_output`; to light something in time with a strike it listens to the game event
`weather.lightning` (payload `{strength, state}`, see "Events" below) and drives its own `Light`: set the light's
`intensity` to `strength` times what you want at that moment and lower it to 0 over `0.25` s from the game clock of the
next fixed steps, the same envelope as `lightningFlash`. The look needs no script: wetness, snow and the flash are
already in the engine's own shading.

### Footprints

A `Footprints` component on a character or a vehicle makes it leave prints while it moves over snowy or wet ground. It
needs a `Weather` in the scene (no Weather, no prints, no cost: the system does nothing while no entity has the
component). The engine makes the marks as derived entities (never saved, snapshotted or listed in the Hierarchy), keeps
their state in the engine and removes them when the component is removed or disabled, when the Weather goes, and when
the scene is reloaded.

| Field | Default | Meaning |
|---|---|---|
| `enabled` | true | false: no new marks and the existing ones are removed. |
| `mode` | `feet` | `feet`: one print every `stride`, alternating left and right of the path by `spacing`. `tracks`: two tracks `spacing` apart (a vehicle), a segment of `stride` (plus 10%) on each side every stride. |
| `stride` | 0.7 | Metres of horizontal travel between two marks (0.05 to 20). |
| `spacing` | 0.3 | Metres between the left and the right mark, or between the two tracks. |
| `size` | 0.25 | Metres: the width of a mark. A foot is twice as long as wide. |
| `texture` | "" | Your own picture (its alpha is the shape, its top is the way on). Empty: the built-in shoe or tread. |
| `lifetime` | 60 | Seconds until a mark has faded away (solid for the first half). 0: it never fades by time. |
| `maxMarks` | 64 | At most this many live per component, 1 to 256; the oldest is reused first. A track segment counts as two. |
| `minSnow` | 0.15 | The Weather's `snowCover` from which the ground takes snow prints. |
| `minWetness` | 0.4 | The `wetness` from which it takes mud prints when there is not enough snow. |
| `colorSnow`, `colorMud` | blue-grey, dark brown | The tint of each look (multiplied with the picture). |

Marks are counted along the horizontal path of the entity (in a 3D scene x and z, in a 2D one x and y), every `stride`;
the first one comes a stride after the first step, a teleport (more than 20 m in a step) or a floating-origin rebase
starts the count again, and at most 4 marks are made in a step. The ground decides what the mark is when it is made:
`snowCover >= minSnow` makes a snow print (a pressed blue-grey decal), else `wetness >= minWetness` a mud print (a dark
one); a dry ground makes nothing, but the distance still counts. A mark keeps its look; it fades with its age against
`lifetime` and with the snow that falls on it: while the Weather snows, `precipitation` buries every mark of the world,
a full snowfall in 60 seconds. At most 256 marks live in a whole world (the most decals the renderer draws in a view);
past it the oldest of the world is reused.

3D (a perspective camera, or none): each mark is a `Decal` (projected onto the meshes with `receiveDecals`, the angle
fade 80 degrees) at the point where a physics ray cast down from the entity's position, 0.6 m above it and 2 m long,
hits a static collider (or one with no body; bodies that move and triggers are looked through) and turned so that it
lies on the ground's normal and points the way the entity walks. No ground in reach (more than 1.4 m below the entity),
or a ground steeper than about 70 degrees: no mark. The entity's position is taken as its feet. A mud print is a dark
decal: there is no glossy decal material, so it does not shine by itself. The decals are drawn by the lit forward
shaders (a mesh with a custom shader must call `fa_apply_decals`).

2D (an orthographic camera, also in a 3D game that looks through one, such as an isometric one: the marks are then
Sprites, not Decals; a change between the two forms starts the path again): each mark is a `Sprite` at the entity's
position, on the layer just under the entity's own `Sprite` (its layer minus 1; 0 when it has none, so -1); put the
ground (a tilemap) on a lower layer than that to see the prints. Lengths are metres times `physics.pixelsPerMeter`. The
picture is the same.

The built-in pictures are made in code (a 32 x 64 shoe and a tread) and become run-time textures of the renderer at the
first mark (the decal atlas reads their pixels from a copy the renderer keeps), so a `--no-graphics` run has flat,
tinted patches (and no cost of a texture). A picture lost when the renderer is recreated is not made again. The result
of a step depends only on the world, the weather and the steps: no random numbers and no clock.

`footprints.list {entity?}` (read-only) lists every entity with the component (also one with no marks): its live marks
(`x`, `y`, `z`, `kind`, `age`, `opacity`), its `ground` (`snow`, `mud` or `dry` against its own thresholds) and a
`reason` when it leaves nothing now (`no Weather`, `disabled`, `no step has run yet`, `dry ground`, `no ground`), plus
the count in the world. It is there to answer "why is there no print" from a script or an AI without reading the screen.

## The 2D day

A 2D scene with a `TimeOfDay` follows the hour with no extra setup, through two `SceneSettings` fields the system writes
like the rest (the author's value is the base, and goes back when the `TimeOfDay` is disabled or `tint2D` is turned
off):

- **Ambient light.** The 2D renderer's ambient light is `SceneSettings.ambientLight`, the same field the 3D scene uses,
  so the day dims and warms the lit 2D visuals (sprites with `lit`, `Light2D`) with no new field. There is no
  `ambient2D`.
- **Scene tint.** `SceneSettings.tint2D` (default white) multiplies every world-space 2D visual: sprites, shapes, text,
  tilemaps, particles and `Water2D`. It does not touch screen-space visuals (`space: screen`), UI or 3D meshes (a
  sprite, text or particle in a 3D scene is world-space and is tinted), and it composes with the `Tint` component (both
  multiply). White changes nothing (the picture is byte-identical to a scene without it). The built-in day goes from
  your `tint2D` at midday to a dark blue (about 0.42, 0.5, 0.78 of it) at night; a cycle's `tint2D` curve gives the
  absolute colour of each hour. Set `TimeOfDay.tint2D` to false to keep the tint yours, and `tint2D` is also fine to set
  by hand for a scene with no `TimeOfDay`. `Water2D` multiplies its own `tint` by it (and by a parent's `Tint`).
- **3D scenes too.** `TimeOfDay.tint2D` is on by default, and a world-space sprite, text or particle in a 3D scene (a
  billboard, a health bar above an enemy) is a world-space 2D visual, so the night tints it as well. Turn
  `TimeOfDay.tint2D` off for a 3D scene that lights its sprites itself (meshes, 3D models and screen-space visuals are
  never tinted).

A lit sprite gets both, ambient light and tint, so the night darkens it twice; use a cycle with a gentler `tint2D` (or
turn `TimeOfDay.tint2D` off) when you want only the ambient light to move.

## Previewing the day in the editor

When the scene has a `TimeOfDay`, the editor's **Scene settings** window (View > Scene settings) starts with a **Time of
day** section: an **Hour** slider (0 to 24, with the hour as text), **Play the day** with a speed in game hours per real
second, **Set as start time** and **Stop preview**. Moving the hour poses the sun, the moon, the sky, the ambient light,
the fog and the 2D tint of the editor's viewport, by running the same `TimeOfDay` evaluation as the game.

- The scene is not changed: no unsaved-changes mark, no undo step, no hour event for scripts. The authored values
  (including the base the system keeps) are put back before a save, a scene edit, an undo, Play and when the section or
  the window closes, so the saved file never holds the previewed values; the section poses again after an edit.
- **Set as start time** writes the previewed hour into `TimeOfDay.time` as one undo step, like editing the field.
- The preview works in edit mode only; a game that runs keeps its own clock.
- For an AI or a script: `editor.timeofday.preview {"time": 21.5}` shows that hour (and opens the section),
  `editor.timeofday.stop` ends the preview.

## Water

`Water` (category 3D, needs the 3D mesh feature) is a body of water: a lake or pond (`shape` `plane`), a model (`mesh`), a
river along a `Spline` (`spline`) or the open sea (`ocean`). The entity's Transform sets the still level (its y); a plane
is `size` metres around the entity, turned by its yaw and stretched by its scale (pitch and roll are ignored: water is
level). `Buoyancy` (category 3D, needs 3D physics) marks what floats: the engine pushes such a body up and drags it with the
current (docs/WATER_PHYSICS.md). The wave model is `fa/scene/water.h` (no renderer and no physics in it); the surface is
drawn by the mesh pipeline ([3D water](rendering/RENDERING_3D_WATER.md)).

Everything that reads the water (`water.sample`, the buoyancy system and the water renderer) uses one wave
model, so a boat will float on the waves the player sees. The surface is a sum of
Gerstner waves: up to 32, each with a direction, wavelength, amplitude, steepness and phase. A wave moves a point sideways
as well as up, so crests are pointed and troughs flat; `choppiness` (0..1) is how much, and 1 is the edge where a crest
folds over. The speed of a wave is the deep-water one, `sqrt(g L / 2 pi)`. Waves live in absolute world space (two lakes side by
side have the same waves, and a floating-origin rebase does not move them), do not travel with a river's current, and repeat exactly every hour of game time.

- **Lakes, ponds and rivers** (`plane`, `mesh`, `spline`): `waveCount` (1..8) waves around `waveDirection`, the main one
  `waveHeight` high (crest to trough) and `waveLength` long, the others shorter and lower, turned up to 55 degrees away.
  `seed` picks the directions, lengths and phases: the same seed gives the same waves on every machine, and the first waves
  keep their direction, length, height and phase when `waveCount` changes (their shared steepness follows). A wave cannot be steeper than a quarter of its length: a taller one is cut (and the
  scene load says so).
- **The ocean**: `oceanWaveCount` (4..32) waves with wavelengths from 1 m to 1 km whose heights follow the wind's spectrum
  (JONSWAP; Pierson-Moskowitz on a long `fetch`, in km). `windSpeed` and `windDirection` set the wind; a NEGATIVE value reads
  the scene wind (`SceneSettings.wind`, which Weather drives) times `sceneWind`, so the sea rises with a storm; a calm scene
  gives a flat sea. The wavelengths and phases do not depend on the wind, so a changing wind changes heights smoothly.
  `swellHeight`, `swellDirection` and `swellLength` add long regular waves that ignore the wind (2 of the waves).
  The renderer draws it from under the camera to the camera's far plane, dense near and coarse far, with the short waves fading
  with the distance, whitecaps (`whitecaps` times what the wind asks: none under 3 m/s, a white sea in a storm) and a horizon that
  melts into the sky (docs/rendering/RENDERING_3D_WATER.md, "The ocean").
- **Rivers** follow the `Spline` of the entity `spline`: the water covers a strip as wide as the curve times `widthScale`,
  at the height of the curve, and flows along it at `flowSpeed` m/s (negative = against it). A `plane` or `mesh` flows along
  `waveDirection` at `flowSpeed`; the ocean has no current.
- **`mesh`** covers the footprint of a model as a plane at the entity's height. The scene module cannot read models, so a
  host that can (the renderer) tells `WaterCache::meshBounds` the bounds; without them the water covers `size`.
- **Look** (`shallowColor`, `deepColor`, `absorption`, `clarity`, `foamColor`, `shoreFoamWidth`, `foamAmount`, `refraction`,
  `reflection`, `caustics`, `underwaterColor`, `underwaterFogDensity`, `ripples`, `castShadows`, `receiveShadows`,
  `whitecaps`) is data. The renderer reads `shallowColor`, `deepColor`, `foamColor`, `foamAmount`, `reflection`, `castShadows`
  and `receiveShadows`, and with the scene depth `absorption`, `clarity`, `shoreFoamWidth`, `refraction` and `caustics`; `underwaterColor`
  and `underwaterFogDensity` are the fog of the view from under the water (3D water page, "The underwater view") and `ripples` the waves a body leaves.

`water.sample {"position": [x, y, z]}` (read-only) answers `{covered, height, depth, normal, flow, water}` at the engine
clock: `height` is the world y of the surface (waves included), `depth` is `height - y` (positive = under water), `flow`
is `[x, z]` in m/s and `water` the id of the entity. Where several `Water` cover the point, the lowest surface above it
wins (the water it is in), else the highest below it. Nothing covers it: `covered` is false and the rest null. From C++:
`water_sample_at(world, position, cache)`; a caller that asks many times a step keeps one `WaterCache`.

`water.ripple {"position": [x, z], "radius": 0.8, "strength": 0.4}` makes a ripple on a `Water` from a script (a stone, a drop, a fish, an oar):
`position` is `[x, z]` or `[x, y, z]`, `radius` 0.1 to 6 m, `strength` 0 to 1, `entity` names a `Water` (default: the one that covers the point). It is
only a picture (`water.sample` and the physics do not change) and the result says `queued` and `visible`, with a `reason` when the ripple will not
show (no `Water` there, `ripples` off, headless, the `low` preset). docs/rendering/RENDERING_3D_WATER.md, "Ripples".

The same waves run on the GPU: `pack_water_waves` writes the set as a fixed array of `vec4` (header `(count, flow.x,
flow.z, level)`, then two `vec4` per wave) and `engine/render/shaders/water_waves.glsl` evaluates the same sum from it
(a test keeps both in step). Everything is `fa::det` maths and integer random numbers, so a replay is bit-identical.
The 3D water page says what the renderer draws (plane, mesh and spline shapes) and what it does not yet.

### Water from commands

`water.add_river {"spline":"river"}` binds a river `Water` to a Spline (a sibling entity `river_water`) and carves its bed
into the scene's Terrain with `terrain.apply_spline`; the surface is at the height of the curve. `water.add_lake
{"position":[40,-12],"size":[60,40],"level":3.5}` makes a plane lake (it does not dig) and `water.add_ocean
{"windSpeed":14}` the scene's one ocean. Calling a command again updates the same water (the same spline, the same ocean,
the lake `id`), and what you leave out keeps its value. Each result has `undo`: command lines to run in order (destroy a new
water and its bed modifier; put an updated one's old fields back).

## Shells

A `Shells` component next to a `MeshRenderer` draws fur, short grass or moss over that mesh (M111). The renderer draws the mesh
again `layers` times, each copy pushed further out along the surface normal (up to `height` metres at the last one), and a layer
keeps only the pixels where a strand passes through it, so the stack reads as thousands of strands with no hair geometry. It
works on static meshes (a plane, a terrain-like ground mesh) and on skinned ones: the layers of an animal's fur follow the bones
of its `Animator` as the mesh does, in the colour, shadow and motion vector passes (the motion vectors use the pose of the frame
before). A mesh that blends morph targets gets no layers and the log says so once. The skin needs UVs (the strands are a pattern over
them) and normals.

- **The strand pattern** is a grid of `density` cells per UV unit on each side (not per metre: a plane whose UVs run 0 to 1 over 6
  metres with `density` 30 has a strand every 20 cm; scale `density` with the UV tiling of the mesh). Each cell holds one strand
  of its own length (35 to 100 percent of `height`), position, shade and a taper to a point. `thickness` (0.05 to 1) is the width
  of a strand at its root as a share of its cell; `noise` is the seed.
- **Colour:** the strand goes from `rootColor` to `tipColor`, and the light reaches the roots less. The layers do not read the
  mesh's colour or textures, so give the mesh itself the root colour (the soil under the grass, the skin under the fur) or the
  base shows through between the strands.
- **Shape:** `gravity` pulls the tips (world metres, growing with the square of the height along the strand), `curl` (0 to 1)
  waves them sideways. `windStrength` is a breeze of the component's own (metres at the tips); `sceneWind` (a multiplier) says how
  much the scene's wind (`SceneSettings.wind`, the Wind section above) leans the strands, with the same gusts as the plants (the
  noise of the three levels is shared, read at the entity's position); 0 ignores it. The tips move and the roots do not: the
  offset grows with the square of the layer's height. The graphics preset's `vegetationQuality` picks the level: `full` leans
  the coat and adds the swing across the wind and the flutter of the tips, `cheap` only the lean (and the component's own
  breeze), `off` draws no layers at all.
- **Quality:** the graphics preset's `shellLayers` (0.25 low, 0.5 medium, 1 high and ultra) multiplies the layer count after the
  distance has chosen it (never below 2; 0 draws none), so a low preset draws a quarter of the layers.
- **Distance:** every layer is drawn up to `lodDistance` metres from the camera, then fewer down to 2 at `fadeEnd`, and none beyond
  it (only the mesh is drawn). A fixed camera distance gives a fixed count of layers on every machine. `shells_problems` (and the
  scene loader) reject a `fadeEnd` that is not beyond `lodDistance`, at `/fadeEnd`.
- **Shadows:** `castShadows` is off: the layers receive shadows and light (the clustered lights, the fog, the sky) as any mesh does,
  but only the base mesh casts. Turning it on draws every layer into every shadow map, a cost that grows with `layers`; the scene
  check warns above 32 layers.

**Cost.** Each layer is one more pass over the mesh's pixels with most of them discarded, so the cost is `layers` times the
fragments the mesh covers, as overdraw (the `overdraw` and `cost` debug views leave the layers out, see
docs/rendering/RENDERING_PASSES.md). All the layers of an entity are one instanced draw per pass, not one per layer. Keep `layers`
low (8 to 16), `height` small and `lodDistance` near for large surfaces. A scene is capped at 16384 layer copies a view, in
entity order; past it the layers are dropped and the log says so once.

**Not covered:** ray tracing and the denoiser's G-buffer pass ignore the layers (reflections and the Ray Reconstruction guide
images see the base mesh), meshes that blend morph targets, lightmapped meshes and blended meshes get none.

## Not here yet

What the water does to what is under it (refraction, caustics, the underwater look, shore foam), the ripples and the river
tools of the editor.

An editor for `*.daycycle.json` (the project browser lists the files with their own badge but does not open them) and
the editor's browser of weather states (the project browser lists `*.weather.json` with their own badge but does not
open them).
