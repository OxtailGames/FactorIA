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

@block fa_mc_vs
struct fa_mc_entry { uvec2 v; };
struct fa_mc_word { uint v; };
struct fa_mc_row { vec4 c0; vec4 c1; vec4 c2; vec4 c3; };
layout(binding=16) readonly buffer fa_mc_data_buf { fa_mc_word w[]; } fa_mc_data;
layout(binding=17) readonly buffer fa_mc_list_buf { fa_mc_entry item[]; } fa_mc_list;
layout(binding=18) readonly buffer fa_mc_rows_buf { fa_mc_row item[]; } fa_mc_rows;
layout(binding=19) readonly buffer fa_mc_ctrl_buf { fa_mc_word w[]; } fa_mc_ctrl;
layout(binding=5) uniform fa_mc_draw {
    ivec4 fa_mc_ai;  // x = first list entry, y = the list's counter in fa_mc_ctrl, z = the list's capacity, w = first instance row
    ivec4 fa_mc_bi;  // x = first previous row, y = first word of the part's root clusters, z = root clusters, w = debug colours
};
#define fa_mc_a uvec4(fa_mc_ai)
#define fa_mc_b uvec4(fa_mc_bi)
// The instance being drawn, under the names FA_INST_MODEL and FA_INST_TINT read.
vec4 fa_inst_m0;
vec4 fa_inst_m1;
vec4 fa_inst_m2;
vec4 fa_inst_m3;
uint fa_mc_instance;
vec3 fa_mc_position;
vec3 fa_mc_normal;
vec4 fa_mc_tangent;
vec2 fa_mc_uv;
vec4 fa_mc_color;

float fa_mc_snorm16(uint bits) { return float(int(bits << 16) >> 16) / 32767.0; }

vec3 fa_mc_hue(uint n) {
    float h = fract(float(n % 4096u) * 0.618034);
    vec3 c = clamp(abs(fract(vec3(h) + vec3(1.0, 0.6666667, 0.3333333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
    return mix(vec3(1.0), c, 0.75);
}

// A unit vector from the two numbers of the octahedral mapping (renderer_clusters.cpp, octahedral).
vec3 fa_mc_oct(vec2 o) {
    vec3 n = vec3(o, 1.0 - abs(o.x) - abs(o.y));
    if (n.z < 0.0) n.xy = (vec2(1.0) - abs(n.yx)) * vec2(n.x >= 0.0 ? 1.0 : -1.0, n.y >= 0.0 ? 1.0 : -1.0);
    return normalize(n);
}

void fa_mc_fetch() {
    uint draw = uint(gl_InstanceIndex);
    uint cluster;
    if (fa_mc_ctrl.w[fa_mc_a.y].v > fa_mc_a.z) {
        // The list did not fit (or the work list before it): every instance is drawn with its coarsest clusters.
        fa_mc_instance = draw / fa_mc_b.z;
        cluster = fa_mc_data.w[fa_mc_b.y + draw % fa_mc_b.z].v;
    } else {
        uvec2 entry = fa_mc_list.item[fa_mc_a.x + draw].v;
        fa_mc_instance = entry.x;
        cluster = entry.y;
    }
    fa_mc_row row = fa_mc_rows.item[fa_mc_a.w + fa_mc_instance];
    fa_inst_m0 = row.c0;
    fa_inst_m1 = row.c1;
    fa_inst_m2 = row.c2;
    fa_inst_m3 = row.c3;

    // The model's header (renderer_clusters.cpp, ClusterWord) and the cluster's record.
    uint stride = fa_mc_data.w[4].v;
    uint attributes = fa_mc_data.w[5].v;
    uint at = fa_mc_data.w[6].v + cluster * 12u;
    uint vertices = fa_mc_data.w[at + 7u].v;
    uint indices = fa_mc_data.w[at + 8u].v;
    uint triangles = fa_mc_data.w[at + 9u].v >> 16;
    uint corner = uint(gl_VertexIndex);
    uint local = 0u;
    if (corner / 3u < triangles) local = (fa_mc_data.w[indices + corner / 3u].v >> ((corner % 3u) * 8u)) & 255u;

    uint v = vertices + local * stride;
    fa_mc_position = vec3(uintBitsToFloat(fa_mc_data.w[v].v), uintBitsToFloat(fa_mc_data.w[v + 1u].v),
                          uintBitsToFloat(fa_mc_data.w[v + 2u].v));
    uint packed_normal = fa_mc_data.w[v + 3u].v;
    fa_mc_normal = fa_mc_oct(vec2(fa_mc_snorm16(packed_normal), fa_mc_snorm16(packed_normal >> 16)));
    v += 4u;
    fa_mc_tangent = vec4(1.0, 0.0, 0.0, 1.0);
    if ((attributes & 1u) != 0u) {
        uint t = fa_mc_data.w[v].v;
        vec2 o = vec2(fa_mc_snorm16(t), float(int(t) >> 17) / 16383.0);
        fa_mc_tangent = vec4(fa_mc_oct(o), (t & 65536u) != 0u ? -1.0 : 1.0);
        v += 1u;
    }
    fa_mc_uv = vec2(0.0);
    if ((attributes & 2u) != 0u) {
        fa_mc_uv = vec2(uintBitsToFloat(fa_mc_data.w[v].v), uintBitsToFloat(fa_mc_data.w[v + 1u].v));
        v += 2u;
    }
    fa_mc_color = vec4(1.0);
    if ((attributes & 8u) != 0u) {
        uint c = fa_mc_data.w[v].v;
        fa_mc_color = vec4(float(c & 255u), float((c >> 8) & 255u), float((c >> 16) & 255u), float(c >> 24)) / 255.0;
    }
    // The debug views: one colour per cluster, or per level.
    if (fa_mc_b.w == 1u) fa_mc_color = vec4(fa_mc_hue(cluster), 1.0);
    if (fa_mc_b.w == 2u) fa_mc_color = vec4(fa_mc_hue(fa_mc_data.w[at + 11u].v), 1.0);
}
@end

@vs vs_cluster
@include_block fa_vs_common
@include_block fa_mc_vs
@include_block fa_extra_attrs
@include_block fa_mesh_vs
void main() {
    fa_mc_fetch();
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
    fa_mc_fetch();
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
    fa_mc_fetch();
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
layout(binding=20) readonly buffer fa_mc_prev_buf { fa_mc_prev item[]; } fa_mc_prevs;
mat4 fa_prev_model() {
    fa_mc_prev p = fa_mc_prevs.item[fa_mc_b.x + fa_mc_instance];
    return fa_rows_to_mat4(p.r0, p.r1, p.r2);
}
void main() {
    fa_mc_fetch();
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
    fa_mc_fetch();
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
