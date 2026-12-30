# Big worlds: terrain relief

Part of [Big worlds](BIG_WORLDS.md) (the entry page lists every page).

## Relief (`Terrain.displacement`)

The layers of a [Terrain](BIG_WORLDS_TERRAIN.md#terrain-m755) can move the ground: stones, ruts and cobbles that stand out
of the heightmap near the camera. It is off by default, and then nothing changes: no texture, no job, no triangle.

```json
"Terrain": {
  "heightmap": "terrain/valley.png",
  "displacement": true,
  "displacementDistance": 24,
  "heightBlend": 0.6,
  "layers": [
    {"albedo": "grass.png", "tileSize": 4},
    {"albedo": "rock.png", "normal": "rock_n.png", "tileSize": 2,
     "displacementMap": "rock_h.png", "displacementScale": 0.08, "displacementMiddle": 0.5}
  ]
}
```

| Field | Meaning |
|---|---|
| `displacement` | the ground near the camera is drawn with finer grids and its vertices move by the height maps of the layers |
| `displacementDistance` | 4..90 m (default 24): the relief fades out from 0.7 to 1 times this distance. It is never more than the distance where level 0 starts to turn into level 1 (48 cells at `lodQuality` 1) |
| `heightBlend` | 0..1 (default 0): where two layers meet, the higher one of their height maps wins (0 = the splat weights as they are). The colours and the relief blend the same way; it works without `displacement` too |

A layer has the four numbers of a material's displacement ([Displacement](assets/ASSETS_DISPLACEMENT.md)):
`displacementMap` (a picture, repeating every `tileSize` metres), `displacementChannel` (`r`, `g`, `b` or `a`),
`displacementScale` (metres from black to white, default 0.05, in the terrain's local space) and `displacementMiddle`
(the value that does not move the ground, default 0.5). A layer without a map does not move; for `heightBlend` it counts
as 0.5. The lighting reads the heightmap's normal and the layer's `normal`, not the moved geometry: give a layer with a
map a normal map made from the same heights.

**The grid.** Under level 0 of the quadtree the nodes near the camera split again, up to 5 times: vertices 1/2, 1/4, down
to 1/32 of a cell apart, as fine as 1/32 of the smallest `tileSize`. The vertex count depends on the distance, not on the
size of the map. Each finer grid turns into the next coarser one before its border, so there is no crack and no pop, and
the relief has faded to nothing where level 0 ends. The height maps are read with mips that match the spacing of the
vertices. A turning camera changes nothing. A heightmap hole stays a hole.

**What stands on it.** The picture only moves; positions in the scene do not. A [Foliage](BIG_WORLDS_TERRAIN.md#foliage) instance
placed within 0.5 m of the ground is drawn moved by the relief under it, from the same maps sampled on the CPU, and it
fades with the distance like the ground, with `render.gpuDriven` off or on (the terrain scaled the same along x and z).
With it on, the plant fades the height it has near the camera and leaves out the coarser filtering of the maps that the
ground gets far away. A plant on a slope or between two vertices can differ from the drawn ground by a fraction of the
relief's height.
Entities that are not foliage keep their transforms. Decals are projected on the moved surface (their box must be as tall
as the relief), and what is composed into the [ground texture](rendering/RENDERING_GROUND.md) follows it. Motion vectors, the depth
prepass and the shadow passes run the same vertex shader. A terrain is drawn into its virtual shadow pages again every
frame, so its shadow follows the ground as it changes: painting, the numbers, the levels under the camera.

**Collision.** By default the collider is the heightmap's surface, flat where the picture is not.
`Terrain.displacedCollision` adds the layers' relief to the collider's samples (with `heightBlend`, and whether
`displacement` is on or not): what a body rests on and a physics ray hits. The limit is the heightmap's resolution: each
map is averaged to the spacing of the samples (`size` / (samples - 1)), and between samples the collider is flat
triangles, so bumps smaller than about two samples are not there. With 1 m samples and a 2 m tile almost nothing is left.
The sum is the same on every platform. A painted or sculpted rectangle is computed again; turning the field on reads the
maps and goes over every sample once (seconds for a 4097 x 4097 map). The collider reads its maps under the project's
`importLimits`, as the picture does, and reads them again when a number changes or an asset reload says that a file did
(hot reload, the editor, a command that wrote it): it does not look at the files at every step. The other height queries
(`terrain_height_at`, scattering) read the heightmap alone.

**Budget.** `render.terrainDisplacementTriangles` in the project file (default 500000, 0 to 4000000) is the most triangles
the finer grids draw for one terrain, counted for the worst place of the camera. Over it the finest grid gets coarser, the
same everywhere, so the picture does not depend on where the camera looks. 0 turns the relief off.

**Loading and memory.** The maps are decoded off the render thread into one 16-bit array with mips (at most 1024 a side:
about 2.7 MB a layer); until it is ready the ground is flat. A map that cannot be read, or is over the project's
`importLimits`, leaves its layer flat and is named in the terrain's note. A change to a map file is read again when the
asset is reloaded.

**GPUs.** No tessellation: plain grids whose vertex shader reads the maps with `texelFetch`, on every backend, WebGL2 and
GLES3 included (they guarantee 16 vertex texture units; the terrain uses 4).
