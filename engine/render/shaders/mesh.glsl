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

// The morph target vertex stages (M108.1): vs_morph, vs_skin_morph and the shadow and prepass ones, in a file of their own so that the
// template of the materials does not carry them (mesh_morph.glsl says why).
@include mesh_morph.glsl
// The wind vertex stages (M111.2b): the shadow and the prepass stages that read the wind channel of a plant (mesh_wind.glsl).
@include mesh_wind.glsl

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
// The morph target variants of the other passes (M108.1): the shadow maps, the prepass (depth, normals and motion vectors, with its LOD
// dither variants), the thin G-buffer and the debug views below, for the same draws as mesh_morph.
@program shadow_morph shadow_vs_morph shadow_fs
@program shadow_skin_morph shadow_vs_skin_morph shadow_fs
@program prepass_morph prepass_vs_morph prepass_fs
@program prepass_skin_morph prepass_vs_skin_morph prepass_fs
@program prepass_morph_lod prepass_vs_morph prepass_fs_lod
@program prepass_skin_morph_lod prepass_vs_skin_morph prepass_fs_lod
// The thin G-buffer (M79-P0c): the albedo and the roughness / metalness of what the prepass kept, in two RGBA8 images, drawn only when something
// asks for them (docs/design/ARCHITECTURE_RENDERING_GBUFFER.md). The vertex stage is the prepass's.
@program gbuffer prepass_vs gbuffer_fs
@program gbuffer_skin prepass_vs_skin gbuffer_fs
@program gbuffer_morph prepass_vs_morph gbuffer_fs
@program gbuffer_skin_morph prepass_vs_skin_morph gbuffer_fs
// The wind of the plants (M111.2b): a part with the wind channel (COLOR_1 of the model) is drawn with these in the shadow maps, the prepass and the
// G-buffer, where the colour pass's `vs` already applies it (mesh_wind.glsl).
@program shadow_wind shadow_vs_wind shadow_fs
@program prepass_wind prepass_vs_wind prepass_fs
@program prepass_wind_lod prepass_vs_wind prepass_fs_lod
@program gbuffer_wind prepass_vs_wind gbuffer_fs
// The debug views overdraw, cost and uvDensity (M88, Renderer::set_debug_view; renderer_draw.cpp, debug_view_pass): the meshes of the camera drawn
// again into an image of counts, which prepass_view.glsl paints as a heat map. The vertex stage is the prepass's; the programs follow their
// fragment stage, below.

// One fragment of the debug views (M88). fa_dbg: x = the view (1 overdraw, 2 cost, 3 uv density; 4 and up = the feedback of virtual textures), y = what one count is worth in the image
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
    vec2 du = dFdx(fa_uv);
    vec2 dv = dFdy(fa_uv);
    vec2 dx = du * tex_size;
    vec2 dy = dv * tex_size;
    float density = sqrt(max(dot(dx, dx), dot(dy, dy)));
    // The alpha the feedback cuts by, sampled outside any branch too.
    float cut_alpha = texture(sampler2D(fa_tex, fa_smp), fa_uv).a * fa_base_color.a * fa_vertex_color.a;
    // Reads the varyings of the prepass's vertex stage (all finite) only so that this stage declares the inputs that stage writes: the
    // backends that number the stage interface by position (HLSL, Metal) need both lists the same.
    float keep = 0.0 * (fa_pre_depth + fa_pre_r0.x + fa_pre_r1.x + fa_pre_r2.x + fa_vel_cur.x + fa_vel_prev.x +
                        fa_world_normal.x + fa_world_tangent.x + fa_vertex_color.x);
    if (fa_dbg.x > 3.5) {
        // Virtual textures (M128.2): which page of which draw's maps this pixel reads. y, z = the first map's sides over its
        // longer one, w = 1 + the draw's set of maps. The level is that of a map one texel on its longer side, anisotropy up to 4.
        // x - 4 holds bits: 1 = cut at alphaCutoff (glTF MASK); 2 = seen through (blended, or a cut this program cannot make):
        // every other pixel, so what is behind is asked for too; 4 = which half.
        int flags = int(fa_dbg.x - 3.5);
        if ((flags & 1) != 0 && cut_alpha < fa_layers_d.w) { discard; }
        if ((flags & 2) != 0 && ((int(gl_FragCoord.x) + int(gl_FragCoord.y) + (flags >> 2)) & 1) == 0) { discard; }
        vec2 a = du * fa_dbg.yz;
        vec2 b = dv * fa_dbg.yz;
        float la = dot(a, a);
        float lb = dot(b, b);
        float level = 0.5 * log2(max(max(min(la, lb), max(la, lb) / 16.0), 1.0e-14));
        fa_frag_color = vec4(fract(fa_uv) + vec2(keep), level, fa_dbg.w);
        return;
    }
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
@program debugview_morph prepass_vs_morph debug_fs
@program debugview_skin_morph prepass_vs_skin_morph debug_fs
