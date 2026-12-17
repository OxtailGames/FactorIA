Part of [Outdoors](../OUTDOORS.md): the `Weather` component, its states and everything that follows from the weather.

# Outdoors: weather


A `Weather` component blends weather STATES and turns the blend into cloud cover, fog, wind and dimmed light, and into
the values rain, wet ground and ambience read (`weather_output`). Every fixed step the order is: the authored values,
then `TimeOfDay`, then `Weather` on top of what TimeOfDay left. A scene with no `Weather` is not touched at all.

There is no `weather.set` command (there are no TimeOfDay commands either): a script writes the component's `state`
field like any other component field (`scene.set_component`, or the entity's component in a script), and the next step
blends to it.

## The states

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

### Weather schema, checks and commands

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

## The component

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

## What a script reads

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

## Ambience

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

## Precipitation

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

## Roofs: the cover map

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

## 2D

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

## The weather look

Every frame the renderer hands `weather_output` to the shaders as two `vec4`: `fa_weather = (wetness, snowCover,
lightningFlash, puddles)` and `fa_weather2 = (rain rate, snow rate, wind x, wind z)` (the rate is `precipitation` while
the kind is that one, else 0; the wind is in m/s), in every program that has `fa_time` (meshes, terrain, sprites,
tilemaps, the sky, the post-process passes) and in custom shaders ([Shaders](../SHADERS.md#the-snippet)). With no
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

## Footprints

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
