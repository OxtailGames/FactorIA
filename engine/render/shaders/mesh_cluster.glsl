// shdc-slang: glsl430:metal_macos:metal_ios:metal_sim:hlsl5:spirv_vk
// The vertex stages of mesh clusters drawn from storage buffers (M129.3a; renderer_clusters.h,
// docs/design/ARCHITECTURE_MESH_CLUSTERS.md). ONLY the vertex stages are used: the renderer makes each program from one of
// these and the fragment stage of the program of mesh.glsl or mesh_clip.glsl that draws the same pass, so no fragment
// shader is compiled twice and every program of an engine without clusters is what it was (renderer_clusters.cpp,
// cluster_program). A draw is one material of one mesh: one instance per chosen cluster, 384 indices (0 to 383) each. A
// cluster with fewer than 128 triangles repeats its first vertex, which makes triangles without area. Nothing comes from
// vertex buffers: the vertex is pulled from the model's words, the instance from the rows the culling kernel wrote
// (gpu_cull.glsl). No GLES3 / WebGL2 / WebGPU version (storage buffers in a vertex stage).
// shdc-prune: only the vertex stages (and color_fs) are kept, see compile_shaders.sh
@module mesh_cluster

@block fa_user
void surface(in SurfaceInput i, inout Surface s) {}
@end

@include mesh_common.glsl

@include mesh_cluster_data.glsl

@vs vs_cluster
@include_block fa_vs_common
@include_block fa_mc_vs
@include_block fa_extra_attrs
@include_block fa_mesh_vs
void main() {
    fa_mc_fetch_at(uint(gl_InstanceIndex), uint(gl_VertexIndex));
    fa_inst_begin();
    fa_shade_vertex(FA_INST_MODEL, fa_mc_position, fa_mc_normal, fa_mc_tangent, fa_mc_uv, fa_mc_color);
    fa_lm = vec3(0.0);  // a clustered mesh is never lightmapped
}
@end

// The shadow maps. Without a surface the stage writes the position alone.
@vs shadow_vs_cluster
@include_block fa_vs_common
@include_block fa_mc_vs
void main() {
    fa_mc_fetch_at(uint(gl_InstanceIndex), uint(gl_VertexIndex));
    gl_Position = fa_light_vp * (FA_INST_MODEL * vec4(fa_mc_position, 1.0));
}
@end

// The shadow maps of a material with alphaMode "clip": the outputs of shadow_vs of mesh_common.glsl under FA_ALPHA_CLIP.
@vs shadow_clip_vs_cluster
#define FA_ALPHA_CLIP
@include_block fa_vs_common
@include_block fa_mc_vs
@include_block fa_extra_attrs
@include_block fa_inst_out
out vec3 fa_world_pos;
out vec3 fa_world_normal;
out vec4 fa_world_tangent;
out vec2 fa_uv;
out vec4 fa_vertex_color;
out vec3 fa_hash_pos;  // object space, for the soft cut-out shadow (shadow_fs)
void main() {
    fa_mc_fetch_at(uint(gl_InstanceIndex), uint(gl_VertexIndex));
    fa_inst_begin();
    VertexData v = fa_vertex_data(FA_INST_MODEL, fa_mc_position, fa_mc_normal, fa_mc_tangent, fa_mc_uv, fa_mc_color);
    fa_world_pos = v.world_pos;
    fa_world_normal = v.world_normal;
    fa_world_tangent = v.world_tangent;
    fa_uv = v.uv;
    fa_vertex_color = v.color;
    fa_hash_pos = fa_mc_position;
    gl_Position = fa_light_vp * vec4(v.world_pos, 1.0);
}
@end

@vs prepass_vs_cluster
#define FA_PREPASS_VS
@include_block fa_vs_common
@include_block fa_mc_vs
@include_block fa_extra_attrs
@include_block fa_prepass_vs
// The previous model of each instance: three rows of an affine matrix, at the same place in its list as the row.
struct fa_mc_prev { vec4 r0; vec4 r1; vec4 r2; };
layout(binding=10) readonly buffer fa_mc_prev_buf { fa_mc_prev item[]; } fa_mc_prevs;
mat4 fa_prev_model() {
    fa_mc_prev p = fa_mc_prevs.item[fa_mc_b.x + fa_mc_instance];
    return fa_rows_to_mat4(p.r0, p.r1, p.r2);
}
void main() {
    fa_mc_fetch_at(uint(gl_InstanceIndex), uint(gl_VertexIndex));
    fa_inst_begin();
    fa_prepass_vertex(FA_INST_MODEL, fa_mc_position, fa_mc_normal, fa_mc_tangent, fa_mc_uv, fa_mc_color, true);
}
@end

// The debug views "clusters" and "clusterLevels": each cluster, or each level, in a colour of its own.
@vs color_vs_cluster
@include_block fa_vs_common
@include_block fa_mc_vs
out vec4 fa_mc_out;
void main() {
    fa_mc_fetch_at(uint(gl_InstanceIndex), uint(gl_VertexIndex));
    fa_mc_out = fa_mc_color;
    gl_Position = fa_view_proj * (FA_INST_MODEL * vec4(fa_mc_position, 1.0));
}
@end

@fs color_fs
in vec4 fa_mc_out;
layout(location=0) out vec4 fa_frag_color;
void main() { fa_frag_color = fa_mc_out; }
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

@fs shadow_link_fs
layout(location=0) out vec4 fa_frag_color;
void main() {
    fa_frag_color = vec4(0.0);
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

@program main vs_cluster mesh_link_fs
@program shadow shadow_vs_cluster shadow_link_fs
@program shadow_clip shadow_clip_vs_cluster clip_link_fs
@program prepass prepass_vs_cluster prepass_link_fs
@program color color_vs_cluster color_fs
