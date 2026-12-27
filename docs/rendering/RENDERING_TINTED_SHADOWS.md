# Coloured and soft shadows from shadow maps

A shadow map stores one depth, so by itself it makes every caster solid. Glass is the exception: it throws a shadow in
its own colour, with no ray tracing hardware. With [ray traced shadows](../RAY_TRACING.md#shadows) on, the rays do it
instead and nothing on this page applies to the views they draw.

## Who casts a coloured shadow

The mesh needs `MeshRenderer.castShadows`, and then:

| Mesh | What it does |
| --- | --- |
| Its material (or the model's) has `transmission` above 0 and `metallic` below 1 | Coloured, by itself. A thin sheet keeps colour x `transmission` x (1 - `metallic`) x (1 - F0); a volume (`thickness` above 0) keeps the Beer-Lambert absorption of its `attenuationColor` and F0 at each face. The same formula the rays use. |
| Blended (`alphaMode: "blend"`, or an alpha below 1 without a material) with `MeshRenderer.translucentShadow: true` | Takes `alpha` of the light and keeps `colour` of that part: `1 - alpha x (1 - colour)`, per texel of its texture. |
| `MeshRenderer.solidShadow: true` | Solid, as before. |
| Anything else | As before: opaque and cut-out meshes cast solid shadows, blended meshes without the option too. |

Several of them multiply, in any order. What stands between the light and the first of them is not tinted: the map keeps
the depth of the first caster.

```json
{"type": "MeshRenderer", "mesh": "cube", "material": "materials/red_glass.mat.json"}
{"type": "MeshRenderer", "mesh": "quad", "color": [0.9, 0.2, 0.2, 0.5], "translucentShadow": true}
```

## What it covers

- The sun (the first shadow-casting directional light), with cascades or [virtual shadow maps](RENDERING_VIRTUAL_SHADOWS.md)
  (with pages, two cascades are fitted for the coloured casters alone), and up to **three** point, spot or area lights: the
  ones with a coloured caster in range that matter most to the camera. The other lights see through nothing: their
  shadow of a glass is solid.
- **Who takes the colour**: opaque meshes and terrain drawn by the standard lit shader and by surface shaders. Cut-outs,
  LOD cross-fades, full materials, blended surfaces (glass behind glass), impostors, shells and volumetric fog get no
  shadow at all from the coloured casters: the light reaches them whole.
- A receiver between two coloured casters takes the colour of both: the map holds one product and one depth per texel.
  Ray traced shadows do not have this limit.
- Skinned, morphed, vertex-animated and GPU-driven meshes, water and terrain keep the shadow they had. Fog and cloud
  volumes cast nothing here.
- Camera views and render targets (`CameraView`, `Camera.renderTarget`), XR eyes and global illumination captures draw
  no colour: the glass casts a solid shadow there.
- With ray traced shadows on, the rays draw the coloured shadows of the lights they trace and these maps are off for
  every light: a light the rays leave to its map has a solid shadow of the glass.
- Glass with a volume (`thickness` above 0 and an `attenuationColor`) absorbs over the way between its front and its back
  faces, so it needs a closed mesh: an open sheet has no back and takes its tint alone. Use `thickness` 0 for a sheet.

## Where it does not run

It needs a depth prepass and floating point render targets (RGBA16F with blending, RGBA32F). Without them (WebGL2 and
GLES3 devices that lack the extensions) a coloured caster is solid, as before.

## What it costs

Nothing while no coloured caster is in view: no pass, no memory and the same picture. With one, two passes per view:
`shadow-tint-maps` draws the casters into one texture (up to 2048 wide; one view per sun cascade, one per spot or area
light, six per point light), `shadow-tint` reads it and the depth prepass at the screen's size. The memory is freed a
few frames after the last caster leaves. `render.stats` gives `translucentShadowCasters` (instances drawn into those
maps) and `translucentShadowBytes`; `render.frame_graph` gives the time of each pass.

`translucentShadowCasters` counts particles too. The maps are as fine as their view: a sun cascade uses up to 1024 texels a side,
a local light's face up to 512 (256 with more than six local views). A shadow from a small pane far from the camera is softer than the solid ones.

## Shadows of particles

`ParticleEmitter.castShadow: true` puts an emitter's particles (its sub-emitters' too) into the same maps: smoke, dust,
steam or a flock of leaves darken and colour what is under them.

```json
{"type": "ParticleEmitter", "is3D": true, "rate": 30, "startColor": "#404040a0", "castShadow": true}
```

- Each particle faces the light: a soft-edged disc without a `texture` (a square in `pixelMode`), the texture's alpha and colour (the
  current flipbook frame) with one. It takes its alpha of the light and keeps its colour of that part, the formula of a
  blended mesh.
- One draw per emitter and map. A map holding only particles is at most 512 texels a side for a sun cascade and 256 for a
  local light's face. An emitter with more than 4096 live particles puts every second, third, ... one into the map, each
  that many times as dense. All the emitters together put 32,768 particles in at most: past that each gives up the same
  part of its own.
- Smoke does not move the solid shadows: with `shadowDistance` 0 the sun's range is what the solid casters need, so smoke
  farther from the camera than all of them casts nothing until you set `shadowDistance`.
- Cast nothing: `blend: "additive"` (it adds light), screen-space emitters, trail ribbons, an emitter the camera does not
  see (its layer mask). The look of an emitter's own material is not reproduced.
- Where the rays trace a light's shadows, particles cast nothing on it.
- The receivers are those above, so particles and blended surfaces are not shadowed by the smoke themselves.

## Soft shadows of leaves and hair

A cut-out mesh (`alphaMode: "clip"`, glTF `MASK`: leaves, hair cards, fences) casts its shadow with holes cut at
`alphaCutoff`: each texel of the map is in or out. `MeshRenderer.cutoutShadow`, and `Foliage.cutoutShadow` for every
instance, choose otherwise:

```json
{"type": "MeshRenderer", "mesh": "quad", "material": "materials/leaf.mat.json", "cutoutShadow": "soft"}
```

| Value | Shadow |
| --- | --- |
| `hard` (default) | The cut at `alphaCutoff`, as before. |
| `soft` | The cut varies over the mesh's surface around `alphaCutoff`, and the light's shadow filter averages kept and dropped texels: with a cutoff of 0.5 a surface of alpha 0.3 takes about 30 % of the light. Alpha 0 never casts and alpha 1 always does. |
| `auto` | `soft` where the picture itself smooths the cut with alpha to coverage (a model's own cut-out parts, camera with `sampleCount` above 1), `hard` elsewhere: a material of its own included. |

The pattern is fixed to the mesh in object space, one cell per shadow-map texel, so it does not swim when the camera or
the light moves; it moves with the mesh. It works with cascades, virtual shadow maps and the local lights' atlas. With a
`shadowFilter` of `hard`, or where the map is coarser than the eye, it reads as grain rather than a shade. No extra pass
or memory: the shadow draw of that mesh runs a few more instructions per texel.
