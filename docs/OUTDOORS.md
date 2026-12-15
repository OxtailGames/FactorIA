# Outdoors

A game that happens outside has a sky that changes and air that moves. This page covers a clock of the game day that moves
the sun and the moon, brings out the stars, and changes the ambient light and the fog by the hour, with events scripts can
listen to; one wind for the whole scene; and weather states (rain, storm, snow...) that blend over the time of day. Each section
stands alone.

The code lives in `fa/scene/time_of_day.h`, `fa/scene/outdoor.h`, `fa/scene/wind.h` and `fa/scene/weather.h`. Everything below follows the game clock, never the wall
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

## Weather

A `Weather` component blends weather STATES and turns the blend into cloud cover, fog, wind and dimmed light, and into the values
rain, wet ground and ambience read (`weather_output`). Every fixed step the order is: the authored values, then `TimeOfDay`, then
`Weather` on top of what TimeOfDay left. A scene with no `Weather` is not touched at all.

There is no `weather.set` command (there are no TimeOfDay commands either): a script writes the component's `state` field like any other
component field (`scene.set_component`, or the entity's component in a script), and the next step blends to it.

### The states

A state is a set of targets; every field is optional and an absent one leaves the value alone. The seven built-in states need no file:

| State | Clouds | Fog added | Wind m/s | Sun dimmed | Falls | Wet / snow / puddles | Lightning per minute |
|---|---|---|---|---|---|---|---|
| `clear` | 0.10 | 0 | 2 | 0 | | 0 | 0 |
| `cloudy` | 0.65 | 0 | 4 | 0.25 | | 0 | 0 |
| `rain` | 0.85 | 0.004 | 5 | 0.5 | rain 0.6 | 0.9 / 0 / 0.6 | 0 |
| `storm` | 1.0 | 0.008 | 12 | 0.75 | rain 1.0 | 1 / 0 / 1 | 6 |
| `snow` | 0.8 | 0.006 | 3 | 0.35 | snow 0.6 | 0.2 / 1 / 0 | 0 |
| `fog` | 0.5 | 0.04 | 1 | 0.3 | | 0.2 / 0 / 0 | 0 |
| `sandstorm` | 0.5 | 0.03 | 14 | 0.5 | dust 0.8 | 0 | 0 |

Your own state is a `*.weather.json` (`Weather.state` takes its project path; the file is read when the state is first asked for):

```json
{ "version": 1, "cloudCoverage": 0.9, "cloudDensity": 0.8, "fogDensity": 0.01, "fogColor": [0.5, 0.5, 0.6],
  "windSpeed": 8, "windGust": 0.4, "sunDim": 0.6, "exposure": -0.2,
  "precipitation": 0.6, "precipitationKind": "rain", "wetness": 0.9, "snowCover": 0, "puddles": 0.6, "lightning": 3 }
```

- `cloudCoverage`, `cloudDensity` replace `SceneSettings.cloudCoverage` and `cloudDensity`.
- `fogDensity` (0..10) is ADDED to the scene's fog density: rain adds a mist, it never thins a fog the scene has. `fogColor` replaces
  the fog colour (the alpha stays).
- `wind` ([x, y, z] m/s) replaces `SceneSettings.wind`; `windSpeed` keeps the authored direction and sets the speed (+X when the scene
  has no wind); `windGust` (0..1) replaces `SceneSettings.windGust`.
- `sunDim` (0..1) multiplies the sun's and the moon's `Light.intensity` by `1 - sunDim`, and the ambient light by `1 - 0.4 * sunDim`.
  `exposure` (stops, -4..4) is added to `skyExposure`.
- `precipitation` (0..1) and `precipitationKind` (`none`, `rain`, `snow`, `dust`; with a precipitation and no kind it is rain) say
  what falls. `wetness`, `snowCover` and `puddles` (0..1) are TARGETS: the levels move toward them (below), they do not jump.
- `lightning` is flashes per minute (0..120).

A file with an unknown key, a number out of range or a bad kind is refused with the JSON pointer and a "did you mean". The file is
checked for edits every 60 steps: a good edit is picked up while the game runs, a broken one keeps the previous document (a warning
says why). A name that is neither a built-in state nor a readable file is refused when a script asks for it and `state` goes back to the state
that was current.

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

A scene that starts in a state starts in it (no blend, no events, the levels at its targets).

### What a script reads

`weather_output(world)` (C++, `fa/scene/weather.h`) is a plain struct that is valid after the step: `active`, `state`, `precipitation`,
`kind`, `wetness`, `snowCover`, `puddles`, `lightningFlash` (0..1, the flash now, it falls to 0 in a quarter of a second),
`wind`, `cloudCoverage`, `fogDensity` and `sunDim`. Regional Weathers fold into it by the camera's place. It is all zero with no
Weather.

| Event | When, with the data |
|---|---|
| `weather.changed` | a new state starts blending: `{state, previous, transition, region}` |
| `weather.settled` | the blend reached its state: `{state}` |
| `weather.lightning` | a flash, about `lightning` times a minute, at random moments of a stream seeded by `seed`: `{strength, state}`. Only while this Weather has strength at the camera. |

The component saves its blend, the surface levels, the timers and the random streams, so a save and load in the middle of a transition
continues exactly like a run that never stopped. Disabling or removing the component gives the authored values back.

### 2D

The same values are written in a 2D scene (cloud cover, fog, wind, light, `weather_output`); nothing else changes yet. Rain and snow
that fall in front of the camera, weather the roofs keep off and the ambience are separate steps that read `weather_output`. The
wet and snowy look below belongs to 3D meshes and the terrain; a 2D sprite or tilemap reads `fa_weather` in its own material.

### The weather look

Every frame the renderer hands `weather_output` to the shaders as one `vec4`, `fa_weather = (wetness, snowCover, lightningFlash,
puddles)`, in every program that has `fa_time` (meshes, terrain, sprites, tilemaps, the sky, the post-process passes) and in custom
shaders ([Shaders](SHADERS.md#the-snippet)). With no `Weather`, or with all four at 0, the picture is exactly the one a scene without
this feature draws.

The engine's lit shader (every `MeshRenderer` and the `Terrain`) answers to it by itself, after the surface and the decals are known:

| What | How |
|---|---|
| Wet | A porous surface (the albedo times `1 - metallic`) darkens by up to 40% at wetness 1, its roughness falls towards 0.25, and a thin clear coat (strength 0.3 at wetness 1, roughness 0.1) adds the sheen of a film of water. A metal is only made shinier, never darker or coated. |
| Snow | Where the world normal looks up the snow lies: the weight is `snowCover` times `smoothstep(0.35, 0.75, normal.y)` (nothing on a vertical wall, full from about 41 degrees of slope). That part goes 95% of the way to snow white (0.92 in a gamma-space scene, 0.85 in a linear one), its roughness goes to 0.9, and its metal and clear coat are lost. Snow covers the wet: a snowy part is not darkened or made shiny by wetness. |
| Puddles | `fa_weather.w` is passed to the shaders (custom ones read it) and the lit shader does not draw puddles yet. |
| Lightning | `lightningFlash` brightens the ambient light, the sky colour the meshes reflect and the visible sky by `1 + 3 * flash` (a full flash is four times as bright), through the same value on every mesh and in every pass, so a flash needs no light of its own and a frame is a function of the value only. The flash falls from 1 to 0 in `kWeatherFlashSeconds`, a quarter of a second. |

`MeshRenderer.weatherResponse` and `Terrain.weatherResponse` (0..1, default 1) scale the wetness, the snow cover and the puddles of one
mesh or terrain: 0 turns the look off (an indoor prop, water, glass, a mesh whose colours must not change), 0.5 is half as strong. It
is part of the draw's batch key, so two meshes with different values are two draws. The flash is not scaled.

Which materials respond:

- A lit opaque or transparent mesh with the built-in material or a `surface()` material: yes. A custom `surface()` runs first and the weather
  look is applied to the surface it left; a custom `lighting()` hook receives that changed `Surface`. A transparent mesh is made wet or
  snowy like an opaque one: set `weatherResponse` to 0 on water and glass.
- An `unlit` mesh: no, it draws its colour as it is (a custom material of it may read `fa_weather`).
- A material in `full` mode: no, it draws everything itself; read `fa_weather` in it.
- Sprites, tilemaps, UI and post-process passes: no change by themselves; they read `fa_weather` (the 2D lit program draws no weather look).

A script cannot read `weather_output`; to light something in time with a strike it listens to the game event `weather.lightning
{strength, state}` (see "Events" below) and drives its own `Light`: set the light's `intensity` to `strength` times what you
want at that moment and lower it to 0 over `0.25` s from the game clock of the next fixed steps, the same envelope as
`lightningFlash`. The look needs no script: wetness, snow and the flash are already in the engine's own shading.

## Not here yet

The editor's time panel, the JSON schema and project checks for `*.daycycle.json` and `*.weather.json` (and the editor's
browser of weather states), the particles that fall with the weather, the roofs that keep them off, the ambience and the puddles
(`fa_weather.w` reaches the shaders; the lit shader does not draw them).
