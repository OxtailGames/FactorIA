# Images: a picture becomes a material

[Images](../IMAGES.md) > Images: a picture becomes a material

`image.to_material` takes a picture of a flat surface (a wall, the ground, a plank) and writes a material that repeats:
albedo, height, normal, roughness and occlusion maps, the `.material.json` that uses them and a sheet of it under three
lights.

```bash
factoria call image.to_material '{"path":"assets/photos/bricks.png","surface":"red_brick","invertHeight":true}'
```

It works everything out from the brightness of the picture. It runs offline, uses no AI, and the same picture and
arguments give the same maps. The answer carries the sheet (`$image`): look at it before using the material.

## Arguments

| Argument | Meaning |
|---|---|
| `path` | The picture: PNG, JPG, TGA or BMP, at most 4096 pixels a side. Required. |
| `out` | The material to write, a `.material.json` under `assets/`. Default: the picture's name (under `assets/materials/` for a picture outside `assets/`). |
| `surface` | A material preset (`material.presets`: `red_brick`, `granite`, `dry_soil`, `iron`...). It gives the range of the roughness map and `metallic`. Without it: roughness 0.5 to 0.9, not a metal. |
| `tile` | The maps repeat without a seam. Default `true`. |
| `size` | The longest side of the maps, 8 to 2048. Default: the picture's, at most 2048. |
| `invertHeight` | Light is deep and dark is high. |
| `overwrite` | Replace files of the set that this command did not write, or that were changed since. |

## What is written

For `"out": "assets/materials/wall.material.json"`:

- `wall.material.json` and `wall.surface.glsl`, a node graph material (docs/SHADERS.md, "Node graphs").
- `wall_albedo`, `wall_height`, `wall_normal`, `wall_roughness`, `wall_occlusion`: each an image document
  (`.image.json`), its layer (`.layers/`) and its baked `.png`. Touch a map up with `image.paint` on its document.
- `wall_sheet.png`: the material lit from the upper left, low from the right and from below, side by side. With `tile`
  each panel shows 2 x 2 copies.

All of it is written or nothing is: when one write fails, what the call had written is put back. A later call replaces
the files it wrote that are still as it wrote them. A file made by something else, or changed since (a painted map, a
material whose params you set), is refused with `exists` until you pass `overwrite`. `assets.regenerate` follows the
same rule: it makes the set again when the picture changed, and refuses with `exists`, naming the file, when one of the
set was changed by hand.

The maps, their layers and the sheet carry the `ai`, `license` and `author` that `assets.json` records for the picture.
When it records no license or no author, neither do they.

## How each map is made

- **albedo**: the picture with its light removed. The slope of brightness across the whole picture and then its large
  soft patches are divided out, in linear light.
- **height**: several bands of the albedo's brightness (grain, shapes, the large form). Darker is taken as deeper. A
  picture with little contrast stays nearly flat.
- **normal**: of that height, +Y up, as `image.normal.generate` makes it.
- **occlusion**: how much of the sky the height around each pixel hides.
- **roughness**: the local contrast, scaled into the range of `surface`.

With `tile` the albedo is cut to repeat first (`image.make_seamless`), and the other maps are computed from that
albedo with windows that wrap around, so they line up with it. `seamCheck` in the answer gives the seam check of every
map. The cut lays pieces of the picture over each other: on a regular pattern (brick courses, boards) look at the sheet
for broken joints, and crop the picture to whole repeats of the pattern first when there are some.

## What it cannot know

A picture does not say how deep, how rough or how lit its surface is. Every map has a `confidence` (0 to 1) and
`reasons` in words; read them.

- **Which way is up.** A dark joint and a dark stone look alike. Light mortar between dark bricks comes out raised:
  pass `invertHeight`.
- **Paint or shape.** A dark stain becomes a hollow.
- **Shadows.** A cast shadow with a sharp edge cannot be told from darker material: it stays in the maps, and is
  reported when it is large. Take pictures under an overcast sky.
- **Light from one side.** The slope across the picture is removed; the shading of each single bump is not.
- **Roughness.** Contrast is not roughness. Only the range (from `surface`) means something.
- **Too little to read.** A picture under 128 pixels a side, one flat colour, burnt out or black areas, transparent
  parts (filled with the average colour) all lower the confidence.

A picture taken at an angle stays at an angle: straighten and crop it first.

## The material

It reads albedo, normal, roughness and occlusion: a material has four textures, so the height map is not bound (use it
for parallax, terrain or further work). Its one param is `metallic`, from `surface`. The normal, roughness and occlusion
textures are declared `"data": true` (docs/SHADERS.md, "Data textures"): they are read as stored, so one material serves
scenes of either `colorSpace`.
