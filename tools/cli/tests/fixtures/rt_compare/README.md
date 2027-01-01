# rt_compare: the scene the ray traced effects are compared with the path tracer on

A checker floor and crate, an alpha-clipped fence in front of a red box, a glass ball, a metal ball, a skinned post, an emissive
panel, a sun, a point, a spot and an area light, all casting shadows, and the fog of the camera's `PostProcess`. The project
turns `render.rayTracing` on (hard shadows, ambient occlusion, reflections, translucency).

- **Comparison.** `engine/runtime/tests/rt_compare_tests.cpp` draws it by those effects and with `render.pathtrace`, and holds
  each region of the picture to a tolerance (`engine/runtime/tests/rt_compare.h`). The regions are rectangles of this scene and
  this camera: whoever moves an object or the camera moves them too.
- **Performance.** The scene is also a baseline for what ray tracing costs: `factoria call --project <copy> perf.measure
  '{"frames":60}'` against a copy without the `render` block (and the note on GPU time in `../rt_cost/README.md`). It has no
  budget file.

`assets/make_assets.py` writes the textures and `fence.gltf`; `assets/skinned.gltf` is a copy of
`engine/render/tests/data/skinned_two_bone_uv.gltf` with
its triangles wound outwards.
