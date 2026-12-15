# Outdoors

A game that happens outside has a sky that changes and air that moves. This page covers a clock of the game day that moves
the sun and the moon, brings out the stars, and changes the ambient light and the fog by the hour, with events scripts can
listen to; and one wind for the whole scene. Each section stands alone.

The code lives in `fa/scene/time_of_day.h`, `fa/scene/outdoor.h` and `fa/scene/wind.h`. Everything below follows the game clock, never the wall
clock: the same time at the same steps gives the same sky on every platform.

## The `TimeOfDay` component

Add one `TimeOfDay` to any entity (a world has ONE: the first active one drives, a second one is ignored with a warning).

| Field | Meaning |
|---|---|
| `time` | The hour, 0..24 (6.5 = half past six in the morning). Saved with the scene. |
| `dayLength` | Real seconds of game time per day. `0` = time stands still. Default 600. |
| `latitude` | Degrees, -90..90. Sets how high the sun climbs and how long the days are. |
| `dayOfYear` | 1..365. Sets the season and the moon's phase; it goes up by one each time the clock passes 24. |
| `north` | World heading of north, degrees about +Y. 0 = north is -Z, east is +X. |
| `sun`, `moon` | The entities whose directional `Light` are the sun and the moon. |
| `cycle` | A `*.daycycle.json`. Empty = the built-in day. |

Every fixed step the system (in the engine loop, next to the timeline) does this, in order:

1. advances `time` by `dt / dayLength * 24` hours and sends the events of the hours it crossed;
2. computes the direction of the sun and the moon (solar declination and hour angle from `latitude`, `dayOfYear` and `time`;
   the moon from a 29.53-day phase counted from `dayOfYear`, day 1 being a new moon);
3. aims `sun` and `moon` (their `Transform.rotation`; give them no rotated parent) and sets their `Light.color` and
   `Light.intensity`;
4. sets `SceneSettings.ambientLight`, `fogColor`, `skyStars`, `skyMoonDirection` and `skyMoonPhase`, and the settings a
   cycle curve names (`fogDensity`, `skyExposure`, `cloudCoverage`).

Setting `time` from a script or the editor moves the clock there; no event is sent for the hours it skips.

`SceneSettings.skyStars` (0..1), `skyMoonDirection` and `skyMoonPhase` (0..1) can also be written by hand for a night that
never changes. The physical sky (`skyModel: "physical"`) draws them: a moon disc of `skyMoonSize` degrees lit by `skyMoonPhase` with its
terminator towards the sun, and procedural stars that turn with the clock (docs/rendering/RENDERING_LIGHTING.md, "The night sky"). The
gradient sky draws neither. The light of the night is the moon's own `Light`.

### The built-in day (no `cycle`)

- The sun's intensity is the one you set on its `Light`, faded to 0 just below the horizon.
- The sun's colour turns warm near the horizon, unless the renderer does it already (`SceneSettings.skyModel` physical with
  `skyTintsSun` on, the default): then the colour stays as you set it.
- The moon's intensity is the one you set on its `Light`, scaled by its phase, 0 by day and while it is below the horizon.
- The ambient light and the fog colour you set are the colours of the day; at night they go dark and blue.
- The stars come out as the sun sinks from 3 to 12 degrees below the horizon.

### Your own edits are kept

The system keeps the value the author chose for each thing it drives (the base) and the value it wrote last step. When what
is in the world differs from what it wrote, a script or the editor changed it: that value becomes the new base. So you tune
the sun's `Light.intensity` or the `ambientLight` as always, and the day scales from what you set. Weather will layer on the
same base later (base, then time of day, then weather, then write; `fa/scene/outdoor.h`). A scene saved while the system is
driving holds the values it wrote (the editor's time panel, a later package, will restore the authored ones before a save). A saved game keeps the base: the component holds it in the internal field `outdoorBase` (float bits; do not edit it), so after a load the morning sun is not the night's. A field a cycle stops driving (a hot edit removes its curve) goes back to its base.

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

- The x axis of every curve is the hour, 0 to 24. Before the first key and after the last the value holds, so make the keys
  at 0 and 24 equal for a day that joins up.
- Scalar curves take every form of `Curve` (`[[hour, value], ...]`, `{"keys": ..., "interp": "smooth"}`, a number); colour
  curves are gradients (`[[hour, "#rrggbb"], ...]`). At most 16 keys per curve, at most 256 events.
- A curve gives the ABSOLUTE value of that hour and replaces the built-in curve of the same name. A name that is not in the
  file keeps its built-in curve (or, for `fogDensity`, `skyExposure` and `cloudCoverage`, which have none, the authored
  value).
- Curve names: `sunIntensity`, `sunColor`, `moonIntensity`, `moonColor`, `ambientLight`, `fogColor`, `fogDensity`,
  `skyExposure`, `cloudCoverage`, `skyStars`.
- `events` send a game event with that name when the hour is crossed.

A file with a problem is logged with its path and the JSON pointer of the first mistake (an unknown curve name gets a "did you
mean"), and the built-in day is used (once per change of the file, not every check). When a file that loaded before breaks in a hot edit, the previous document is kept until the file is fixed. The file is read again when `cycle` changes and checked for changes every 60 steps (cached by path, modification time and size).

### Schema, checks and commands

- `schemas/daycycle.schema.json` describes the file (`factoria docs read schemas/daycycle.schema.json`). The file has no `$schema` key: the game's reader refuses keys it does not know.
- `project.validate` checks every `*.daycycle.json` of the project. Errors, each at its JSON pointer with the fix: a curve name that does not exist (with "did you mean"), a key outside the hours 0..24, a value outside what the field takes (`sunIntensity` and `moonIntensity` from 0, `fogDensity` 0..10, `skyExposure` 0..16, `cloudCoverage` and `skyStars` 0..1), an event outside 0..24, and anything the game's reader refuses. Warnings: keys that are not in order of hour (the game sorts them) and a curve whose value at hour 0 differs from the one at hour 24, so the day jumps at midnight. `project.validate` is stricter than the loader: a value outside those ranges is an error even though the game would play it. A `TimeOfDay.cycle` that names a file that is not in the project is an error of the scene or prefab, like any missing asset; `project.graph` shows the file as `daycycle` and lists the scenes that use it.
- `daycycle.create {path, preset?, overwrite?}` writes a document from a preset: `temperate` (default), `desert`, `arctic` or `alien`. It refuses to replace a file unless `overwrite` is true. Then set `TimeOfDay.cycle` to the path.
- `timeofday.evaluate {entity?, time?}` gives what the scene's `TimeOfDay` (or `entity`) produces at an hour, with its latitude, day, `north` and `cycle`, without running the game and without changing anything: the sun and moon direction and elevation, the moon phase and age, `stars`, the sun and moon colour and intensity, `ambientLight`, `fogColor`, and `fogDensity`, `skyExposure` and `cloudCoverage` when the cycle draws them. The sun and moon intensities start from the Light of the `sun` and `moon` entities (the value at full day / full moon). To check a cycle, call it at 0, 6, 12, 18 and 21. A `sun` or `moon` entity without a directional Light is ignored, as in the game. A `cycle` that does not load is an error for this command, while the game logs a warning and plays the built-in day.

## Events

Game events (`world.on("timeOfDay.hour", e => ...)`), all with data `{hour}`:

| Event | When |
|---|---|
| `timeOfDay.hour` | each whole hour crossed (hour 0..23) |
| `timeOfDay.sunrise`, `timeOfDay.sunset` | the sun's elevation crosses 0 (none at a latitude and season where it never does) |
| the cycle's names | the hour written in the cycle |

A step that crosses several hours (a short `dayLength`, a long step) sends every one of them in time order, also past 24.
At most 30 days of events are sent by one step.

## Wind

One wind for the whole scene moves foliage, sprites, particles, spring bones and the clouds, so a gust that bends the grass
also pulls the hair and carries the dust. It lives on `SceneSettings` (the `settings` of the scene); each thing that reads it
keeps its own multiplier, `sceneWind` (1 = as the scene blows, 0 = ignores the wind).

| `SceneSettings` field | What it does |
|---|---|
| `wind` | Vec3: the wind's direction times its speed, in metres per second, along the world axes (clamped to 1000 per axis). A 3D scene uses x and z for the ground and y for an updraught; a 2D scene reads x and y (the screen). `[0, 0, 0]` (default) = no wind: nothing in an existing scene changes. |
| `windGust` | 0..1 (default 0). How much gusts vary the speed: the wind blows between `1 - windGust` and `1 + windGust` times `wind`, always in the same direction. 0 = a steady wind. |
| `windGustFrequency` | 0..10 (default 0.25). How fast the gusts come, in gusts per second; they travel with the wind, about 30 m times this a second. |

The gusts are a smooth noise of the engine clock (`world.time()`, never the wall clock) and of the place: two places have
different gusts at the same instant, a replay or a fixed step blows the same wind, and a paused game holds still. In a script,
nothing needs to be done: setting `wind` is enough.

In a 2D scene 1 m is 100 world units (the same ratio as `gravity2D` -980 against `gravity3D` -9.81): `wind` `[3, 0, 0]` moves
things at 300 units a second.

What reads it (the multiplier is a field of each component):

- **Foliage** (`sceneWind`, 0..4): adds a lean along the wind to the sway of `windStrength`: about 0.04 m of lean at the top of an
  instance for every m/s of wind (at most 3 m), with a flutter of a third on top that follows the position. The wind is read at
  each instance's own place, so a gust is smooth across the field and two plants either side of a chunk border lean alike; a chunk
  grows its bounds for the lean so it is not culled while it leans into view, and the wind never changes which instances are drawn.
  Reduce Motion does not affect the foliage.
- **SpriteFx** (`sceneWind`, 0..4): adds to the effect's wind sway half a pixel of `windLean` for every m/s of wind along x (a wind
  to the left leans left) and a quarter of a pixel of `windStrength` for every m/s of wind along x and y (the sway, at `windSpeed`),
  on top of what the effect sets. A SpriteFx with `windStrength` and `windLean` at 0 sways in the wind all the same while `sceneWind`
  is above 0. It acts on a sprite and a tilemap; a SpriteFx on a Text or a UI widget does not read the scene wind. With Reduce
  Motion on, the lean stays and the gusts and the sway do not move.
- **ParticleEmitter** (`sceneWind`, 0..10): the wind is a force that acts through `drag`: every step the velocity moves towards
  the wind's velocity by the share `drag` takes from it. A particle with no `drag` is not pushed; one with a high `drag` follows the
  wind closely (smoke, dust, leaves); a `worldSpace` emitter only, since the particles of a local-space emitter are carried by the
  emitter. A screen-space emitter ignores it. Reduce Motion does not affect the particles.
- **SpringBones** and **SpringBones2D** (`sceneWind`, 0..10): an acceleration of 0.6 per m/s of the wind (gusts included) is added to `gravity`: hair, a tail or a cape blow downwind. `SpringBones` reads the wind at the entity that holds
  the component, `SpringBones2D` at its first bone. A chain in the wind never goes to sleep; it falls asleep again after the wind
  stops and the chain hangs still.
- **Clouds** (`skyModel` `physical`): drift along `cloudWind` plus the horizontal scene wind (x and z). `cloudWind` stays, for a sky
  that moves on its own; set `wind` for one that follows the grass. The clouds follow the steady wind, not the gusts. The cloud offset is the wind
  times the game time, so changing `wind` or `cloudWind` while the game runs makes the clouds jump to where the new wind would have
  carried them: set the wind before the scene starts, or change it between scenes.
- **Water2D** does not read the wind.

Reduce Motion: only `SpriteFx` changes (it drops the gusts and the sway and keeps the steady lean); foliage, particles and spring
bones blow as usual.

Where it is not read: the editor's particle preview and the particle-budget estimate (`vfx.*`) show an effect in still air.

## Not here yet

The editor's time panel (and an editor for `*.daycycle.json`: the project browser lists the files with their own badge but does not open them), and weather.
