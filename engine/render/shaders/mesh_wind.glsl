// The wind vertex stages of the engine's own mesh programs (M111.2b): the shadow and prepass stages of mesh_common.glsl with the wind channel
// of the part in the uv1 slot, which fa_wind_offset (mesh_common.glsl) turns into the sway of the trunk, the branches and the leaves. The colour
// pass needs no variant: `vs` always reads that slot (the lightmap UV, zeros otherwise) and applies the wind when the draw's fa_wind_a.w asks.
// A part with the channel is drawn with these programs in the shadow, the prepass and the G-buffer (the same displacement in every pass, and in
// the prepass's second run with the time of the frame before, so the motion vectors follow the sway); a draw with wind level 0 (the graphics
// preset's vegetationQuality off, a skinned or lightmapped part, a material of its own) keeps the plain programs.
//
// Included after mesh_common.glsl by mesh.glsl and mesh_clip_wind.glsl (which names prepass_vs_wind for the leaf cards of alphaMode "clip"),
// never by mesh_clip.glsl or the template of a material: those programs are static in the wind. No @program: those files name them.

// Depth-only pass for the shadow maps: shadow_vs plus the uv1 attribute (location 5, buffer 4) and the wind.
@vs shadow_vs_wind
#define FA_WIND_VERTEX
@include_block fa_vs_common
layout(location=0) in vec3 fa_position;
layout(location=1) in vec4 fa_inst_m0;
layout(location=2) in vec4 fa_inst_m1;
layout(location=3) in vec4 fa_inst_m2;
layout(location=4) in vec4 fa_inst_m3;
#define FA_X_BASE 5
@include_block fa_extra_attrs
void main() {
    mat4 model = FA_INST_MODEL;
    fa_inst_begin();
    gl_Position = fa_light_vp * vec4((model * vec4(fa_position, 1.0)).xyz + fa_wind_offset(model, fa_position), 1.0);
}
@end

// The prepass vertex stage (depth, normals, motion vectors; also the G-buffer's) with the uv1 attribute at 9 and the previous model after it.
@vs prepass_vs_wind
#define FA_PREPASS_VS
#define FA_WIND_VERTEX
@include_block fa_vs_common
@include_block fa_prepass_vs
layout(location=0) in vec3 fa_position;
layout(location=1) in vec3 fa_normal;
layout(location=2) in vec2 fa_texcoord0;
layout(location=3) in vec4 fa_tangent;
layout(location=4) in vec4 fa_color;
layout(location=5) in vec4 fa_inst_m0;
layout(location=6) in vec4 fa_inst_m1;
layout(location=7) in vec4 fa_inst_m2;
layout(location=8) in vec4 fa_inst_m3;
#define FA_X_BASE 9
@include_block fa_extra_attrs
#if !defined(FA_BUFFER_INST) && (FA_X_BASE + FA_NINST + FA_NUV1 + FA_NCOL1 + 3) <= 16
#define FA_PREV_BASE (FA_X_BASE + FA_NINST + FA_NUV1 + FA_NCOL1)
layout(location=FA_PREV_BASE) in vec4 fa_prev_r0;
layout(location=FA_PREV_BASE+1) in vec4 fa_prev_r1;
layout(location=FA_PREV_BASE+2) in vec4 fa_prev_r2;
mat4 fa_prev_model() { return fa_rows_to_mat4(fa_prev_r0, fa_prev_r1, fa_prev_r2); }
#define FA_HAS_PREV true
#else
mat4 fa_prev_model() { return mat4(1.0); }
#define FA_HAS_PREV false
#endif
void main() {
    fa_inst_begin();
    fa_prepass_vertex(FA_INST_MODEL, fa_position, fa_normal, fa_tangent, fa_texcoord0, fa_color, FA_HAS_PREV);
}
@end
