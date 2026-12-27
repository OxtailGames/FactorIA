# Coloured shadows from shadow maps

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
- Skinned, morphed, vertex-animated and GPU-driven meshes, water, terrain and particles keep the shadow they had.
- Camera views and render targets (`CameraView`, `Camera.renderTarget`), XR eyes and global illumination captures draw
  no colour: the glass casts a solid shadow there.

## Where it does not run

It needs a depth prepass and floating point render targets (RGBA16F with blending, RGBA32F). Without them (WebGL2 and
GLES3 devices that lack the extensions) a coloured caster is solid, as before.

## What it costs

Nothing while no coloured caster is in view: no pass, no memory and the same picture. With one, two passes per view:
`shadow-tint-maps` draws the casters into one texture (up to 2048 wide; one view per sun cascade, one per spot or area
light, six per point light), `shadow-tint` reads it and the depth prepass at the screen's size. The memory is freed a
few frames after the last caster leaves. `render.stats` gives `translucentShadowCasters` (instances drawn into those
maps) and `translucentShadowBytes`; `render.frame_graph` gives the time of each pass.

The maps are as fine as their view: a sun cascade or a local light's face uses up to 1024 texels a side (512 per face
with more than six local views). A shadow from a small pane far from the camera is softer than the solid ones.
