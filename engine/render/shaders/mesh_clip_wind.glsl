// shdc-defines: FA_ALPHA_CLIP:FA_CLIP_BAND
// shdc-prune: only the vertex stages are kept, see compile_shaders.sh
// The vertex stages of a standard material with alphaMode "clip" for a part with the wind channel of a plant: leaf cards that sway with their
// trunk. They are the colour, shadow and prepass vertex stages of the engine's own mesh programs (mesh.glsl defines FA_LM_BUILTIN, so they read
// the channel in the uv1 slot), and ONLY the vertex stages are used: renderer_clip.cpp joins each with the fragment stage of the program of
// mesh_clip.glsl that draws the same pass, so no fragment shader is compiled twice and the static cut-out programs are what they were. Built
// only when a part with the channel is drawn with the wind: a world without one never compiles them. Skinned and morphed parts hold still and
// keep the programs of mesh_clip.glsl.
@module mesh_clip_wind

@block fa_user
void surface(in SurfaceInput i, inout Surface s) {}
#define alphaCutoff fa_layers_d.w
#define FA_LM_BUILTIN
@end

@include mesh_common.glsl
@include mesh_wind.glsl

// shadow_vs of mesh_common.glsl under FA_ALPHA_CLIP, with the wind added by fa_vertex_data and the attributes at the locations of the custom
// pipelines' layout (uv1 at 9).
@vs shadow_vs_clip_wind
#define FA_WIND_VERTEX
@include_block fa_vs_common
layout(location=0) in vec3 fa_position;
layout(location=1) in vec4 fa_inst_m0;
layout(location=2) in vec4 fa_inst_m1;
layout(location=3) in vec4 fa_inst_m2;
layout(location=4) in vec4 fa_inst_m3;
layout(location=5) in vec3 fa_normal;
layout(location=6) in vec2 fa_texcoord0;
layout(location=7) in vec4 fa_tangent;
layout(location=8) in vec4 fa_color;
@include_block fa_inst_out
#define FA_X_BASE 9
@include_block fa_extra_attrs
out vec3 fa_world_pos;
out vec3 fa_world_normal;
out vec4 fa_world_tangent;
out vec2 fa_uv;
out vec4 fa_vertex_color;
out vec3 fa_hash_pos;  // object space and at rest, for the soft cut-out shadow (shadow_fs): the pattern moves with the leaf
void main() {
    fa_inst_begin();
    VertexData v = fa_vertex_data(FA_INST_MODEL, fa_position, fa_normal, fa_tangent, fa_texcoord0, fa_color);
    fa_world_pos = v.world_pos;
    fa_world_normal = v.world_normal;
    fa_world_tangent = v.world_tangent;
    fa_uv = v.uv;
    fa_vertex_color = v.color;
    fa_hash_pos = fa_position;
    gl_Position = fa_light_vp * vec4(v.world_pos, 1.0);
}
@end

// The fragment stages here only make the vertex stages above link: they read every varying so that none is dropped, and no
// program is ever drawn with them.
@fs mesh_link_fs
in vec3 fa_world_pos;
in vec3 fa_world_normal;
in vec4 fa_world_tangent;
in vec2 fa_uv;
in vec4 fa_vertex_color;
in vec3 fa_lm;
layout(location=0) out vec4 fa_frag_color;
void main() {
    fa_frag_color = vec4(fa_world_pos, 0.0) + vec4(fa_world_normal, 0.0) + vec4(fa_world_tangent) + vec4(fa_uv, 0.0, 0.0) + vec4(fa_vertex_color) + vec4(fa_lm, 0.0);
}
@end

@fs clip_link_fs
in vec3 fa_world_pos;
in vec3 fa_world_normal;
in vec4 fa_world_tangent;
in vec2 fa_uv;
in vec4 fa_vertex_color;
in vec3 fa_hash_pos;
layout(location=0) out vec4 fa_frag_color;
void main() {
    fa_frag_color = vec4(fa_world_pos, 0.0) + vec4(fa_world_normal, 0.0) + vec4(fa_world_tangent) + vec4(fa_uv, 0.0, 0.0) + vec4(fa_vertex_color) + vec4(fa_hash_pos, 0.0);
}
@end

@fs prepass_link_fs
in vec3 fa_world_pos;
in vec3 fa_world_normal;
in vec4 fa_world_tangent;
in vec2 fa_uv;
in vec4 fa_vertex_color;
in float fa_pre_depth;
in vec3 fa_pre_r0;
in vec3 fa_pre_r1;
in vec3 fa_pre_r2;
in vec3 fa_vel_cur;
in vec3 fa_vel_prev;
layout(location=0) out vec4 fa_frag_color;
void main() {
    fa_frag_color = vec4(fa_world_pos, 0.0) + vec4(fa_world_normal, 0.0) + vec4(fa_world_tangent) + vec4(fa_uv, 0.0, 0.0) + vec4(fa_vertex_color) + vec4(fa_pre_depth) + vec4(fa_pre_r0, 0.0) + vec4(fa_pre_r1, 0.0) + vec4(fa_pre_r2, 0.0) + vec4(fa_vel_cur, 0.0) + vec4(fa_vel_prev, 0.0);
}
@end

@program mesh vs mesh_link_fs
@program shadow shadow_vs_clip_wind clip_link_fs
@program prepass prepass_vs_wind prepass_link_fs
