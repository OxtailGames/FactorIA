// The engine's programs for a standard material with alphaMode "clip" (glTF MASK; M82-H2b): the mesh template (mesh_common.glsl) with an empty
// surface(), as mesh.glsl, compiled with FA_ALPHA_CLIP, so the colour, the shadow and the prepass programs all run the surface and cut the
// fragments whose alpha is below alphaCutoff (the programs of every other mesh have no discard, so a tile-based GPU keeps its early depth
// test for them). The renderer draws a part with these programs when its material is a standard one with alphaMode "clip" and the
// MeshRenderer has no material of its own (renderer_clip.cpp).
//
// FA_CLIP_BAND (the `// shdc-defines:` line below, passed to sokol-shdc by tools/shaders/compile_shaders.sh) softens the edge of the colour
// and prepass programs (fa_alpha_clip of mesh_common.glsl): alpha to coverage where the pipeline has it on, else a band of alpha dithered
// with the ordered pattern of fa_lod_dither. The shadow program cuts hard.
// shdc-defines: FA_ALPHA_CLIP:FA_CLIP_BAND
//
// alphaCutoff is a per-draw value of the fragment block (fa_layers_d.w, set by fill_layers of renderer_draw.cpp from SubMesh::alphaCutoff).
@module mesh_clip

@block fa_user
void surface(in SurfaceInput i, inout Surface s) {}
#define alphaCutoff fa_layers_d.w
@end

@include mesh_common.glsl

@program mesh vs fs
@program mesh_skin vs_skin fs
@program shadow shadow_vs shadow_fs
@program shadow_skin shadow_vs_skin shadow_fs
@program prepass prepass_vs prepass_fs
@program prepass_skin prepass_vs_skin prepass_fs
