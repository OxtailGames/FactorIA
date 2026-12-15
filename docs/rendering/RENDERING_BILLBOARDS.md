Part of [RENDERING.md](../RENDERING.md) and [Lighting (M73)](RENDERING_LIGHTING.md): a `Sprite` drawn as a lit billboard inside a 3D scene.

# Sprites in 3D (billboards)

A `Billboard` component on an entity that has a `Sprite` draws the sprite as a picture standing in the 3D world, the way a 2D character or a tree
is drawn in a 3D diorama. It is drawn with depth against the meshes (a mesh in front hides it, it hides a mesh behind it), it is lit by the 3D
`Light` entities, and it casts a shadow with the shape of its alpha. Without a `Billboard` a world `Sprite` is a 2D object as before.

```json
{ "Transform": {"position": [0, 0, 0]},
  "Sprite": {"texture": "assets/hero.png", "pivot": [0.5, 0]},
  "Billboard": {"mode": "cylindrical", "pixelsPerUnit": 64} }
```

The feature needs the Mesh3D features of the player (a slim player draws no billboard); `render.supports {"feature": "billboards"}` tells a script.

## What it draws

- **Which picture.** The `Sprite`'s `texture`, `region` (a rectangle of the texture in pixels; 0 size = the whole texture), `flipX`, `flipY`, `pivot`,
  `pixelArt` (nearest filtering when true) and `color` (RGB multiplies the picture). An entity with a `SpriteAnimator` shows the current frame and
  uses the animation's own pivot. An empty `texture` is a solid quad of `color` (set `Sprite.size`: there is no picture to take it from).
- **Size.** `Sprite.size` in world units (meters), and a side of 0 comes from the picture: its pixels divided by `Billboard.pixelsPerUnit`
  (default 100). The entity's Transform `scale` multiplies it.
- **Pivot.** The point of the picture that sits at the entity's position and that the billboard turns about (`0.5, 0` = bottom centre, the feet of a
  character on the ground).
- **Alpha cutout.** A pixel with an alpha below `Billboard.alphaCutoff` (default 0.5) is not drawn, in the colour pass, the depth prepass and the shadow
  pass alike, so the sprite is sharp, sorts by depth like any mesh and its shadow has the shape of its pixels. The cutout is hard: there is no partial
  transparency, and `Sprite.color.a` does not blend (an `a` of 0 hides the sprite). Soft edges are a job for a mesh with a blended material.

## Modes

| `mode` | The quad |
|---|---|
| `cylindrical` (default) | Stays upright (its up is the world's Y) and turns about the Y axis to face the camera. The usual mode for characters, trees and props. |
| `spherical` | Always parallel to the camera's image plane: it also tilts when the camera looks down. Good for particles and glows. |
| `none` | A flat quad oriented by the entity's own Transform (rotation included), facing its local +Z; the camera does not turn it. For a sign, a banner, or a sprite lying on the ground. |

In `spherical` and `cylindrical` the entity's rotation is not used (the camera decides it); its position and scale are. The quad is double sided. A
cylindrical billboard seen from straight above or below keeps the horizontal direction the camera's up points to.

## Light and shadow

- **Lit** by `SceneSettings.ambientLight` and every `Light` (directional with its cascaded shadows, point and spot, with the same fall-off as meshes); the surface normal is the quad's facing, the surface is rough (no highlight) and a normal map is not used. The
  sprite's `emissive` and `emissiveIntensity` add light of their own. `Billboard.unlit: true` draws the picture as it is, whatever the lights.
- **Shadows.** `castShadows` (default true) makes the sprite a shadow caster with the shape of its alpha, in every shadow of the scene (sun, spot, point);
  `receiveShadows` (default true) lets the shadows of other objects fall on it.
- **The shadow follows the quad that draws.** In `spherical` and `cylindrical` mode the shadow comes from the quad turned toward the camera that
  draws the frame, not from a fixed one: it changes as the camera moves, and it thins to a line when the sun is side-on to that quad (the sun in the
  plane of the picture). For a shadow that does not change with the camera use `mode: "none"` (a fixed facing, turned by the entity's own rotation), or
  `castShadows: false` on the sprite and a flat mesh under it as a blob shadow. The sprite does not shadow itself in a stripe pattern (the shadow
  pass leaves its own picture lit), but a shadow of another object falls on it as on any surface.
- A billboard has no lightmap and does not receive baked or realtime global illumination.

## What is not used

The sprite goes through the mesh pipeline, so the fields that belong to the 2D pipeline do nothing on a `Billboard` (the scene validation
warns for a `Billboard` without a `Sprite`, with a screen-space `Sprite` and with `Sprite.lit`): `layer` and the 2D sort, `blend`, `lit`, `normalMap`, `normalFrom`, `heightMap`, `rimIntensity`, `lightLayers`, `material` and its
parameters, SpriteFx, `skew`, mesh grids (`meshColumns`), 9-slice (`slice`), `emissiveMap` and the alpha of `color`; the Tint of ancestors, and a
`Sprite` in screen space (a `Billboard` needs `space: "world"`). The sprite is drawn by the 3D pass only: it is not drawn twice, and a 2D `Light2D` does not
light it (the 3D `Light` entities do). An entity that has a `MeshRenderer` and a `Billboard` draws both.

## Limits

Each distinct picture rectangle, flip combination and cutoff is one cached quad; a scene that shows more than 4096 different ones (animations count
each frame once) draws the extra ones with the whole texture and warns once in the log.

A billboard faces the camera that draws it: with several cameras (a mirror, a render target, a split screen) each sees it turned towards itself. The
probe captures and the ray tracing scene go through the same placement with the camera of their own job, so a billboard there is turned the same way:
a probe capture draws each of its six faces with that face's camera (the quad is turned to each face's direction, not to the probe), and the ray
tracing scene is collected once per frame from the main camera's items, so a billboard in it faces the main camera. A `Billboard` with no `Sprite.size` and no picture is `1 / pixelsPerUnit` meters wide
and tall (a speck at the default 100): give a solid sprite a `Sprite.size`. A picture with no `Sprite.size` is its pixels divided by `pixelsPerUnit`.
