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

- **Any `COLOR_1` is the wind channel.** The engine does not look at who wrote the second vertex colour set: a glTF mesh that has one
  (an `RGBA` or `RGB` `COLOR_1` from any tool, not only the `tree` op) is read as weights and a phase, so a model that uses `COLOR_1`
  for something else (a paint mask, a second tint) sways in the scene wind where its values are above 0. To keep such a mesh still,
  remove the set from the file, or set the MeshRenderer's `sceneWind` to 0 and `windStrength` to 0 (nothing is left to move it), or
  `windStiffness` to 1. A custom material that lists `color1` in `vertexAttributes` draws with its own program, which the wind does
  not move (below), so it keeps its `COLOR_1` as data.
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
- **Mesh clusters.** A mesh with the channel that is drawn as clusters (`render.meshClusters`,
  [ASSETS_MESH_CLUSTERS.md](assets/ASSETS_MESH_CLUSTERS.md)) sways by the same rules.
- **Cut leaf cards.** A part with `alphaMode` `clip` of a mesh with the channel (a crown made of leaf cards) sways with its trunk, on
  every path: the colour, depth, G-buffer and shadow passes, the motion vectors, mesh clusters and the records of
  `render.gpuDriven`. Its holes move with it, and so does their shadow. A part that nothing can move (`windStrength` 0, and calm
  air or `sceneWind` 0) is drawn as it was, at the same cost. The first frame in which a cut part moves compiles the wind
  programs, a one-off pause; if they cannot be built, the console says so and no plant sways.
- **Still, whatever the wind:** a draw with a custom material (a material asset, with a `vertex()` of its own or without), a skinned or morphed mesh or one with an Animator, a lightmapped mesh, a mesh drawn
  from mesh buffers, the sub-surface and debug-view passes. Ray tracing (shadows, reflections, GI, translucency) and the
  path tracer see the plant at its rest pose: they do not know the wind. On the CPU path the culling and shadow-caster
  bounds of a loose `MeshRenderer` do not grow with the wind (only Foliage's do), so a loose plant that sways more than
  its bounds' edge can be culled a frame early at the border of the screen. With `render.gpuDriven` the bounds of the
  plants it draws grow by the most the wind can move them.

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
then `TimeOfDay`, then `Weather` on top of what TimeOfDay left. A scene with no `Weather` is not touched at all. There is
no `weather.set` command: a script writes the component's `state` field like any other component field.

The rest of the chapter is on its own page, [Outdoors: weather](outdoors/OUTDOORS_WEATHER.md):

- [The states](outdoors/OUTDOORS_WEATHER.md#the-states): the built-in ones (clear, cloudy, rain, storm, snow, fog, sandstorm), your own
  `*.weather.json`, and its [schema, checks and commands](outdoors/OUTDOORS_WEATHER.md#weather-schema-checks-and-commands).
- [The component](outdoors/OUTDOORS_WEATHER.md#the-component) and [what a script reads](outdoors/OUTDOORS_WEATHER.md#what-a-script-reads).
- [Ambience](outdoors/OUTDOORS_WEATHER.md#ambience): the sound of the weather.
- [Precipitation](outdoors/OUTDOORS_WEATHER.md#precipitation), the [roofs and the cover map](outdoors/OUTDOORS_WEATHER.md#roofs-the-cover-map)
  and [2D](outdoors/OUTDOORS_WEATHER.md#2d).
- [The weather look](outdoors/OUTDOORS_WEATHER.md#the-weather-look): wet ground, puddles, snow and frost on surfaces.
- [Footprints](outdoors/OUTDOORS_WEATHER.md#footprints): the marks a character leaves on snow, mud and wet ground.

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

When the scene has a `TimeOfDay`, the editor's **Scene settings** (select the level's row of the Hierarchy, or Panels > Scene settings) start with a **Time of
day** section: an **Hour** slider (0 to 24, with the hour as text), **Play the day** with a speed in game hours per real
second, **Set as start time** and **Stop preview**. Moving the hour poses the sun, the moon, the sky, the ambient light,
the fog and the 2D tint of the editor's viewport, by running the same `TimeOfDay` evaluation as the game.

- The scene is not changed: no unsaved-changes mark, no undo step, no hour event for scripts. The authored values
  (including the base the system keeps) are put back before a save, a scene edit, an undo, Play and when its fold is
  closed or the level is left, so the saved file never holds the previewed values; the section poses again after an edit.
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
