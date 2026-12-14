# Outdoors

Outdoor scenes: the things that make a place feel open air. Each section stands alone.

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
