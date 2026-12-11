// The engine's mesh programs: the template (mesh_common.glsl) with the default snippet, an empty surface(). A custom
// material's generated top file has this very shape with its own fa_user block, so a material whose surface() is empty
// renders exactly what a plain MeshRenderer does.
@module mesh

@block fa_user
void surface(in SurfaceInput i, inout Surface s) {}
// The engine's own program reads the lightmap UV attribute of every mesh (mesh_common.glsl, fa_extra_attrs).
#define FA_LM_BUILTIN
@end

@include mesh_common.glsl

// The morph variants (M108.1): the same outputs, the attributes blended with the draw's morph targets first (fa_morph_common). Chosen by the
// draws of a part with morph targets whose entity has a weight other than 0; the others keep vs / vs_skin. A morphed mesh is never
// lightmapped (it moves: fa_lm_so.x is 0), but vs_morph reads the lightmap UV as vs does, so both have the same attributes.
// They live here, not in mesh_common.glsl: sokol-shdc compiles every vertex stage of the files a shader includes, so in the template they
// would be built into every shader that includes it (impostor, mesh_clip, the custom materials).
@vs vs_morph
@include_block fa_vs_common
@include_block fa_skin_common
@include_block fa_morph_common
@include_block fa_mesh_vs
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
#define FA_LM_PASS
@include_block fa_extra_attrs

void main() {
    fa_inst_begin();
    vec3 p = fa_position;
    vec3 n = fa_normal;
    vec4 t = fa_tangent;
    fa_morph(p, n, t);
    fa_shade_vertex(FA_INST_MODEL, p, n, t, fa_texcoord0, fa_color);
#ifdef FA_LM_ATTR
    fa_lm = vec3(fa_attr_uv1 * fa_lm_so.xy + fa_lm_so.zw, fa_lm_so.x > 0.0 ? 1.0 : 0.0);
#else
    fa_lm = vec3(0.0);
#endif
}
@end

@vs vs_skin_morph
@include_block fa_vs_common
@include_block fa_skin_common
@include_block fa_morph_common
@include_block fa_mesh_vs
layout(location=0) in vec3 fa_position;
layout(location=1) in vec3 fa_normal;
layout(location=2) in vec2 fa_texcoord0;
layout(location=3) in vec4 fa_tangent;
layout(location=4) in vec4 fa_color;
layout(location=5) in vec4 fa_inst_m0;
layout(location=6) in vec4 fa_inst_m1;
layout(location=7) in vec4 fa_inst_m2;
layout(location=8) in vec4 fa_inst_m3;
layout(location=9) in vec4 fa_joints;
layout(location=10) in vec4 fa_weights;
#define FA_X_BASE 11
@include_block fa_extra_attrs

void main() {
    fa_inst_begin();
    vec3 p = fa_position;
    vec3 n = fa_normal;
    vec4 t = fa_tangent;
    fa_morph(p, n, t);
    fa_shade_vertex(FA_INST_MODEL * fa_skin_matrix(fa_joints, fa_weights), p, n, t, fa_texcoord0, fa_color);
    fa_lm = vec3(0.0);  // a skinned mesh is never lightmapped
}
@end

@program mesh vs fs
@program mesh_skin vs_skin fs
// The subsurface variants (M73.5): the diffuse light and the scatter parameters in two targets, drawn by renderer_subsurface.cpp.
@program mesh_sss vs fs_sss
@program mesh_skin_sss vs_skin fs_sss
// The LOD cross-fade variants (M75.1): the only programs with the dither's discard, used by the draws that fade (renderer_draw.cpp).
@program mesh_lod vs fs_lod
@program mesh_skin_lod vs_skin fs_lod
// The morph target variants (M108.1; engine/render/src/morph.h): the vertex stages vs_morph / vs_skin_morph with the same fragment stages,
// used by the draws of a part whose entity blends a morph target (renderer_draw.cpp). A weight of 0 everywhere keeps the programs above.
@program mesh_morph vs_morph fs
@program mesh_skin_morph vs_skin_morph fs
@program mesh_morph_sss vs_morph fs_sss
@program mesh_skin_morph_sss vs_skin_morph fs_sss
@program mesh_morph_lod vs_morph fs_lod
@program mesh_skin_morph_lod vs_skin_morph fs_lod
@program shadow shadow_vs shadow_fs
@program shadow_skin shadow_vs_skin shadow_fs
@program prepass prepass_vs prepass_fs
@program prepass_skin prepass_vs_skin prepass_fs
@program prepass_lod prepass_vs prepass_fs_lod
@program prepass_skin_lod prepass_vs_skin prepass_fs_lod
// The thin G-buffer (M79-P0c): the albedo and the roughness / metalness of what the prepass kept, in two RGBA8 images, drawn only when something
// asks for them (docs/design/ARCHITECTURE_RENDERING_GBUFFER.md). The vertex stage is the prepass's.
@program gbuffer prepass_vs gbuffer_fs
@program gbuffer_skin prepass_vs_skin gbuffer_fs
// The debug views overdraw, cost and uvDensity (M88, Renderer::set_debug_view; renderer_draw.cpp, debug_view_pass): the meshes of the camera drawn
// again into an image of counts, which prepass_view.glsl paints as a heat map. The vertex stage is the prepass's; the programs follow their
// fragment stage, below.

// One fragment of the debug views (M88). fa_dbg: x = the view (1 overdraw, 2 cost, 3 uv density), y = what one count is worth in the image
// (1 in a half-float image; in the RGBA8 image of a GPU that cannot blend float images 8 / 255, so the counts stop at 31, and
// 1 / 8 for the texel density, which stops at 8), z = the extra
// passes of the draw's material (material_cost_report's extraPasses), w = 1 when the mesh part has texture coordinates.
//   overdraw    r = one count per fragment the rasteriser makes (no depth test: every layer counts), added up by the pipeline's blending
//   cost        r = (1 + the extra passes + the lights of the fragment's cluster) counts per fragment: the shading work, an upper bound
//   uv density  r = y times the texels of the base colour texture one screen pixel covers (the longer of the two screen axes), g = 1 where the mesh
//               has no texture coordinates, b = 1 where it has no texture (a 1x1 image), a = 1; drawn with the depth test, the nearest wins
@fs debug_fs
@include_block fa_fs_surface
@include_block fa_cube_face
@include_block fa_light_data
layout(binding=4) uniform fa_debug_params {
    vec4 fa_dbg;
};
in float fa_pre_depth;
in vec3 fa_pre_r0;
in vec3 fa_pre_r1;
in vec3 fa_pre_r2;
in vec3 fa_vel_cur;
in vec3 fa_vel_prev;
layout(location=0) out vec4 fa_frag_color;
void main() {
    fa_inst_load();
    // The texel footprint first, outside any branch (a derivative inside flow control is an error for fxc where it cannot prove the
    // condition uniform).
    vec2 tex_size = vec2(textureSize(sampler2D(fa_tex, fa_smp), 0));
    vec2 dx = dFdx(fa_uv) * tex_size;
    vec2 dy = dFdy(fa_uv) * tex_size;
    float density = sqrt(max(dot(dx, dx), dot(dy, dy)));
    // Reads the varyings of the prepass's vertex stage (all finite) only so that this stage declares the inputs that stage writes: the
    // backends that number the stage interface by position (HLSL, Metal) need both lists the same.
    float keep = 0.0 * (fa_pre_depth + fa_pre_r0.x + fa_pre_r1.x + fa_pre_r2.x + fa_vel_cur.x + fa_vel_prev.x +
                        fa_world_normal.x + fa_world_tangent.x + fa_vertex_color.x);
    if (fa_dbg.x < 1.5) {
        fa_frag_color = vec4(fa_dbg.y + keep, 0.0, 0.0, 0.0);
        return;
    }
    if (fa_dbg.x < 2.5) {
        // The lights the engine's light loop runs for this fragment (fa_light_count, light_loop.glsl): the directional ones and the local
        // ones of its cluster; none for an unlit mesh (fa_emissive.w = 1), which runs no light loop.
        ivec2 cluster = fa_cluster_lookup(fa_world_pos);
        float lights = fa_emissive.w > 0.5 ? 0.0 : max(fa_cl_info.z, 0.0) + float(cluster.y);
        fa_frag_color = vec4(fa_dbg.y * (1.0 + fa_dbg.z + lights) + keep, 0.0, 0.0, 0.0);
        return;
    }
    fa_frag_color = vec4(density * fa_dbg.y + keep, fa_dbg.w > 0.5 ? 0.0 : 1.0, tex_size.x * tex_size.y <= 1.0 ? 1.0 : 0.0, 1.0);
}
@end

@program debugview prepass_vs debug_fs
@program debugview_skin prepass_vs_skin debug_fs
