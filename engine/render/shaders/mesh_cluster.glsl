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

// The palettes of a skinned cluster draw (renderer_gpu_skin.h), at the slots fa_skin_common and fa_prev_palette use: the
// instance's row says where its own begin, and a vertex's joints count over all of them (mesh_clusters.h).
@block fa_mc_skin
layout(binding=30) uniform texture2D fa_mc_pal_tex;
layout(binding=11) uniform sampler fa_mc_pal_smp;
@image_sample_type fa_mc_pal_tex unfilterable_float
@sampler_type fa_mc_pal_smp nonfiltering
mat4 fa_mc_skin_matrix(int base) {
    if (base < 0 || dot(fa_mc_weights, vec4(1.0)) == 0.0) return mat4(1.0);
    vec4 r0 = vec4(0.0), r1 = vec4(0.0), r2 = vec4(0.0);
    for (int i = 0; i < 4; ++i) {
        int t = base + int(fa_mc_joints[i]) * 3;
        float w = fa_mc_weights[i];
        r0 += texelFetch(sampler2D(fa_mc_pal_tex, fa_mc_pal_smp), ivec2(t & 1023, t >> 10), 0) * w;
        r1 += texelFetch(sampler2D(fa_mc_pal_tex, fa_mc_pal_smp), ivec2((t + 1) & 1023, (t + 1) >> 10), 0) * w;
        r2 += texelFetch(sampler2D(fa_mc_pal_tex, fa_mc_pal_smp), ivec2((t + 2) & 1023, (t + 2) >> 10), 0) * w;
    }
    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0),
                vec4(r0.w, r1.w, r2.w, 1.0));
}
@end

@block fa_mc_prev_skin
layout(binding=29) uniform texture2D fa_mc_prev_pal_tex;
@image_sample_type fa_mc_prev_pal_tex unfilterable_float
mat4 fa_mc_prev_skin_matrix(int base) {
    if (base < 0 || dot(fa_mc_weights, vec4(1.0)) == 0.0) return mat4(1.0);
    vec4 r0 = vec4(0.0), r1 = vec4(0.0), r2 = vec4(0.0);
    for (int i = 0; i < 4; ++i) {
        int t = base + int(fa_mc_joints[i]) * 3;
        float w = fa_mc_weights[i];
        r0 += texelFetch(sampler2D(fa_mc_prev_pal_tex, fa_mc_pal_smp), ivec2(t & 1023, t >> 10), 0) * w;
        r1 += texelFetch(sampler2D(fa_mc_prev_pal_tex, fa_mc_pal_smp), ivec2((t + 1) & 1023, (t + 1) >> 10), 0) * w;
        r2 += texelFetch(sampler2D(fa_mc_prev_pal_tex, fa_mc_pal_smp), ivec2((t + 2) & 1023, (t + 2) >> 10), 0) * w;
    }
    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0),
                vec4(r0.w, r1.w, r2.w, 1.0));
}
@end

@vs vs_cluster
#define FA_WIND_VERTEX
#define FA_MC_WIND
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
#define FA_WIND_VERTEX
#define FA_MC_WIND
@include_block fa_vs_common
@include_block fa_mc_vs
void main() {
    fa_mc_fetch_at(uint(gl_InstanceIndex), uint(gl_VertexIndex));
    vec4 world = FA_INST_MODEL * vec4(fa_mc_position, 1.0);
    world.xyz += fa_wind_offset(FA_INST_MODEL, fa_mc_position);
    gl_Position = fa_light_vp * world;
}
@end

// The shadow maps of a material with alphaMode "clip": the outputs of shadow_vs of mesh_common.glsl under FA_ALPHA_CLIP.
@vs shadow_clip_vs_cluster
#define FA_ALPHA_CLIP
#define FA_WIND_VERTEX
#define FA_MC_WIND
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
#define FA_WIND_VERTEX
#define FA_MC_WIND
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
#define FA_WIND_VERTEX
#define FA_MC_WIND
@include_block fa_vs_common
@include_block fa_mc_vs
out vec4 fa_mc_out;
void main() {
    fa_mc_fetch_at(uint(gl_InstanceIndex), uint(gl_VertexIndex));
    fa_mc_out = fa_mc_color;
    // The view "clusterStreaming": red where the finer clusters are not on the GPU and the camera would draw them (the
    // test of the culling, with the depth along the view for its distance), green where the cluster drawn is enough.
    if (fa_mc_b.w == 3u) {
        fa_mc_out = vec4(0.1, 0.7, 0.2, 1.0);
        uint group = fa_mc_data.w[fa_mc_record].v;
        if (int(group) >= 0) {
            uint model = uint(fa_mc_mi.x);
            uint g = model + fa_mc_data.w[model + 7u].v + group * 7u;
            vec3 centre = vec3(uintBitsToFloat(fa_mc_data.w[g].v), uintBitsToFloat(fa_mc_data.w[g + 1u].v),
                               uintBitsToFloat(fa_mc_data.w[g + 2u].v));
            float scale = max(max(length(FA_INST_MODEL[0].xyz), length(FA_INST_MODEL[1].xyz)),
                              length(FA_INST_MODEL[2].xyz));
            float depth = 1.0;
            if (fa_mc_mi.z != 0) {
                float middle = (fa_view_proj * (FA_INST_MODEL * vec4(centre, 1.0))).w;
                depth = max(middle - uintBitsToFloat(fa_mc_data.w[g + 3u].v) * scale, 0.1);
            }
            float error = uintBitsToFloat(fa_mc_data.w[g + 5u].v) * scale;
            if (uintBitsToFloat(fa_mc_data.w[g + 4u].v) == 0.0 && error * intBitsToFloat(fa_mc_mi.y) > depth)
                fa_mc_out = vec4(0.9, 0.1, 0.1, 1.0);
        }
    }
    vec4 world = FA_INST_MODEL * vec4(fa_mc_position, 1.0);
    world.xyz += fa_wind_offset(FA_INST_MODEL, fa_mc_position);
    gl_Position = fa_view_proj * world;
}
@end

// The same stages for a skinned mesh: the model matrix of a vertex is the instance's times the blend of its joints' (the
// instance's row says where its palettes are, fa_inst_m0.w, and those of the frame before, fa_inst_m1.w). No wind: a
// skinned mesh in the wind is drawn by the CPU.
@vs vs_skin_cluster
#define FA_MC_SKIN
@include_block fa_vs_common
@include_block fa_mc_vs
@include_block fa_mc_skin
@include_block fa_extra_attrs
@include_block fa_mesh_vs
void main() {
    fa_mc_fetch_at(uint(gl_InstanceIndex), uint(gl_VertexIndex));
    fa_inst_begin();
    fa_shade_vertex(FA_INST_MODEL * fa_mc_skin_matrix(int(fa_inst_m0.w)), fa_mc_position, fa_mc_normal, fa_mc_tangent,
                    fa_mc_uv, fa_mc_color);
    fa_lm = vec3(0.0);
}
@end

@vs shadow_vs_skin_cluster
#define FA_MC_SKIN
@include_block fa_vs_common
@include_block fa_mc_vs
@include_block fa_mc_skin
void main() {
    fa_mc_fetch_at(uint(gl_InstanceIndex), uint(gl_VertexIndex));
    gl_Position = fa_light_vp * (FA_INST_MODEL * fa_mc_skin_matrix(int(fa_inst_m0.w)) * vec4(fa_mc_position, 1.0));
}
@end

@vs shadow_clip_vs_skin_cluster
#define FA_ALPHA_CLIP
#define FA_MC_SKIN
@include_block fa_vs_common
@include_block fa_mc_vs
@include_block fa_mc_skin
@include_block fa_extra_attrs
@include_block fa_inst_out
out vec3 fa_world_pos;
out vec3 fa_world_normal;
out vec4 fa_world_tangent;
out vec2 fa_uv;
out vec4 fa_vertex_color;
out vec3 fa_hash_pos;
void main() {
    fa_mc_fetch_at(uint(gl_InstanceIndex), uint(gl_VertexIndex));
    fa_inst_begin();
    VertexData v = fa_vertex_data(FA_INST_MODEL * fa_mc_skin_matrix(int(fa_inst_m0.w)), fa_mc_position, fa_mc_normal,
                                  fa_mc_tangent, fa_mc_uv, fa_mc_color);
    fa_world_pos = v.world_pos;
    fa_world_normal = v.world_normal;
    fa_world_tangent = v.world_tangent;
    fa_uv = v.uv;
    fa_vertex_color = v.color;
    fa_hash_pos = fa_mc_position;
    gl_Position = fa_light_vp * vec4(v.world_pos, 1.0);
}
@end

@vs prepass_vs_skin_cluster
#define FA_PREPASS_VS
#define FA_MC_SKIN
@include_block fa_vs_common
@include_block fa_mc_vs
@include_block fa_mc_skin
@include_block fa_mc_prev_skin
@include_block fa_extra_attrs
@include_block fa_prepass_vs
struct fa_mc_prev { vec4 r0; vec4 r1; vec4 r2; };
layout(binding=10) readonly buffer fa_mc_prev_buf { fa_mc_prev item[]; } fa_mc_prevs;
mat4 fa_prev_model() {
    fa_mc_prev p = fa_mc_prevs.item[fa_mc_b.x + fa_mc_instance];
    return fa_rows_to_mat4(p.r0, p.r1, p.r2) * fa_mc_prev_skin_matrix(int(fa_inst_m1.w));
}
void main() {
    fa_mc_fetch_at(uint(gl_InstanceIndex), uint(gl_VertexIndex));
    fa_inst_begin();
    fa_prepass_vertex(FA_INST_MODEL * fa_mc_skin_matrix(int(fa_inst_m0.w)), fa_mc_position, fa_mc_normal,
                      fa_mc_tangent, fa_mc_uv, fa_mc_color, int(fa_inst_m1.w) >= 0);
}
@end

@vs color_vs_skin_cluster
#define FA_MC_SKIN
@include_block fa_vs_common
@include_block fa_mc_vs
@include_block fa_mc_skin
out vec4 fa_mc_out;
void main() {
    fa_mc_fetch_at(uint(gl_InstanceIndex), uint(gl_VertexIndex));
    // "clusterStreaming" shows a skinned mesh green: its levels are not judged at the groups' spheres.
    fa_mc_out = fa_mc_b.w == 3u ? vec4(0.1, 0.7, 0.2, 1.0) : fa_mc_color;
    gl_Position = fa_view_proj * (FA_INST_MODEL * fa_mc_skin_matrix(int(fa_inst_m0.w)) * vec4(fa_mc_position, 1.0));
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
@program main_skin vs_skin_cluster mesh_link_fs
@program shadow_skin shadow_vs_skin_cluster shadow_link_fs
@program shadow_clip_skin shadow_clip_vs_skin_cluster clip_link_fs
@program prepass_skin prepass_vs_skin_cluster prepass_link_fs
@program color_skin color_vs_skin_cluster color_fs
