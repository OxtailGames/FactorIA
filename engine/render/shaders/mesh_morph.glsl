// The morph target vertex stages of the engine's own mesh programs (M108.1; engine/render/src/morph.h has the layout): the vertex stages of
// mesh_common.glsl (vs, vs_skin, shadow_vs, shadow_vs_skin, prepass_vs, prepass_vs_skin) with the same attributes and outputs, the
// model-space attributes blended with the draw's morph targets first (fa_morph_common). A draw of a part with morph targets whose entity has
// a weight other than 0 is drawn with them; the others keep the plain programs.
//
// Included after mesh_common.glsl by mesh.glsl (the engine's programs), mesh_clip.glsl (its alphaMode "clip" programs) and the template of a
// custom mesh material (tools/common/src/shaders_generate.cpp: its twin gets "<program>_morph" programs, M108.1), never by the impostor or the
// terrain shaders: sokol-shdc compiles every vertex stage of the files a shader includes, so these would be built into every program that
// includes the template. No @program: the files that include it name the programs (tools/shaders/compile_shaders.sh compiles the engine's).

// The position offset of the morph header at texel `h` of the palette image (the layout of fa_morph_common; -1 = none, a count of 0 = none),
// for the motion vectors: the prepass programs place the vertex as it was the frame before with the header of the previous weights,
// fa_skin_info.z (-1 = the same weights as now, so no motion of its own).
@block fa_morph_prev
vec3 fa_morph_offset(int h) {
    if (h < 0) return vec3(0.0);
    vec4 info = fa_pal_texel(h);
    int count = min(int(info.x), 64);
    int verts = int(info.y);
    int width = max(int(info.z), 1);
    int flags = int(info.w);
    int stride = 1 + (flags & 1) + ((flags >> 1) & 1);
    int v = gl_VertexIndex;
    if (v >= verts) return vec3(0.0);
    vec3 dp = vec3(0.0);
    for (int i = 0; i < count; ++i) {
        vec4 pair = fa_pal_texel(h + 1 + (i >> 1));
        vec2 tw = (i & 1) == 0 ? pair.xy : pair.zw;
        dp += fa_morph_texel((int(tw.x) * verts + v) * stride, width).xyz * tw.y;
    }
    return dp;
}
// The model-space translation from where the vertex is now to where the weights of the frame before put it: the identity when the draw has
// no previous header. Applied first (right of the model and the skin matrix), as the blend is.
mat4 fa_morph_prev_shift() {
    int hp = int(fa_skin_info.z);
    hp = hp == -2 ? fa_anim_prev : fa_morph_at(hp);
    if (hp < 0) return mat4(1.0);
    vec3 d = fa_morph_offset(hp) - fa_morph_offset(fa_morph_header());
    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(d, 1.0));
}
@end

// ---- the main pass (vs / vs_skin) ----
// A morphed mesh is never lightmapped (it moves: fa_lm_so.x is 0), but vs_morph reads the lightmap UV as vs does, so both have the same
// attributes.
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
    fa_anim_header = FA_INST_SKIN_BASE;  // a geometry cache on the GPU (fa_morph_common)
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
layout(location=9) in uvec4 fa_joints;
layout(location=10) in uvec4 fa_weights;
#define FA_X_BASE 11
@include_block fa_extra_attrs

void main() {
    fa_anim_header = FA_INST_SKIN_BASE;  // the record of a skinned instance (fa_morph_common)
    fa_inst_begin();
    vec3 p = fa_position;
    vec3 n = fa_normal;
    vec4 t = fa_tangent;
    fa_morph(p, n, t);
    fa_shade_vertex(FA_INST_MODEL * fa_skin_matrix(fa_joints, fa_weights, FA_INST_SKIN_BASE), p, n, t, fa_texcoord0,
                    fa_color);
    fa_lm = vec3(0.0);  // a skinned mesh is never lightmapped
}
@end

// ---- the shadow maps (shadow_vs / shadow_vs_skin): a morphed shape casts its morphed shadow ----
// The attributes of shadow_vs (the pipeline of Gpu::shadow_pipeline); the depth-only program blends the positions alone, the alphaMode
// "clip" one (mesh_clip.glsl) the normals and tangents too, for its surface().
@vs shadow_vs_morph
@include_block fa_vs_common
@include_block fa_skin_common
@include_block fa_morph_common
layout(location=0) in vec3 fa_position;
layout(location=1) in vec4 fa_inst_m0;
layout(location=2) in vec4 fa_inst_m1;
layout(location=3) in vec4 fa_inst_m2;
layout(location=4) in vec4 fa_inst_m3;
#if defined(FA_HAS_VERTEX) || defined(FA_ALPHA_CLIP)
layout(location=5) in vec3 fa_normal;
layout(location=6) in vec2 fa_texcoord0;
layout(location=7) in vec4 fa_tangent;
layout(location=8) in vec4 fa_color;
#ifdef FA_ALPHA_CLIP
@include_block fa_inst_out
#endif
#define FA_X_BASE 9
@include_block fa_extra_attrs
#endif
#ifdef FA_ALPHA_CLIP
out vec3 fa_world_pos;
out vec3 fa_world_normal;
out vec4 fa_world_tangent;
out vec2 fa_uv;
out vec4 fa_vertex_color;
out vec3 fa_hash_pos;
#endif
void main() {
    fa_anim_header = FA_INST_SKIN_BASE;  // a geometry cache on the GPU (fa_morph_common)
    mat4 model = FA_INST_MODEL;
    vec3 p = fa_position;
#if defined(FA_HAS_VERTEX) || defined(FA_ALPHA_CLIP)
    fa_inst_begin();
    vec3 n = fa_normal;
    vec4 t = fa_tangent;
    fa_morph(p, n, t);
    VertexData v = fa_vertex_data(model, p, n, t, fa_texcoord0, fa_color);
#ifdef FA_HAS_VERTEX
    vertex(v);
#endif
#ifdef FA_ALPHA_CLIP
    fa_world_pos = v.world_pos;
    fa_world_normal = v.world_normal;
    fa_world_tangent = v.world_tangent;
    fa_uv = v.uv;
    fa_vertex_color = v.color;
    fa_hash_pos = fa_position;
#endif
    gl_Position = fa_light_vp * vec4(v.world_pos, 1.0);
#else
    fa_morph_position(p);
    gl_Position = fa_light_vp * (model * vec4(p, 1.0));
#endif
}
@end

@vs shadow_vs_skin_morph
@include_block fa_vs_common
@include_block fa_skin_common
@include_block fa_morph_common
layout(location=0) in vec3 fa_position;
layout(location=1) in vec4 fa_inst_m0;
layout(location=2) in vec4 fa_inst_m1;
layout(location=3) in vec4 fa_inst_m2;
layout(location=4) in vec4 fa_inst_m3;
layout(location=5) in uvec4 fa_joints;
layout(location=6) in uvec4 fa_weights;
#if defined(FA_HAS_VERTEX) || defined(FA_ALPHA_CLIP)
layout(location=7) in vec3 fa_normal;
layout(location=8) in vec2 fa_texcoord0;
layout(location=9) in vec4 fa_tangent;
layout(location=10) in vec4 fa_color;
#ifdef FA_ALPHA_CLIP
@include_block fa_inst_out
#endif
#define FA_X_BASE 11
@include_block fa_extra_attrs
#endif
#ifdef FA_ALPHA_CLIP
out vec3 fa_world_pos;
out vec3 fa_world_normal;
out vec4 fa_world_tangent;
out vec2 fa_uv;
out vec4 fa_vertex_color;
out vec3 fa_hash_pos;
#endif
void main() {
    fa_anim_header = FA_INST_SKIN_BASE;  // the record of a skinned instance (fa_morph_common)
    mat4 model = FA_INST_MODEL * fa_skin_matrix(fa_joints, fa_weights, FA_INST_SKIN_BASE);
    vec3 p = fa_position;
#if defined(FA_HAS_VERTEX) || defined(FA_ALPHA_CLIP)
    fa_inst_begin();
    vec3 n = fa_normal;
    vec4 t = fa_tangent;
    fa_morph(p, n, t);
    VertexData v = fa_vertex_data(model, p, n, t, fa_texcoord0, fa_color);
#ifdef FA_HAS_VERTEX
    vertex(v);
#endif
#ifdef FA_ALPHA_CLIP
    fa_world_pos = v.world_pos;
    fa_world_normal = v.world_normal;
    fa_world_tangent = v.world_tangent;
    fa_uv = v.uv;
    fa_vertex_color = v.color;
    fa_hash_pos = fa_position;
#endif
    gl_Position = fa_light_vp * vec4(v.world_pos, 1.0);
#else
    fa_morph_position(p);
    gl_Position = fa_light_vp * (model * vec4(p, 1.0));
#endif
}
@end

// ---- the depth and normal prepass, the motion vectors, the G-buffer and the debug views (prepass_vs / prepass_vs_skin) ----
// The attributes and outputs of prepass_vs; the shape is the one of this frame's weights, and the previous model matrix ends with
// fa_morph_prev_shift(), so the previous position of the point is where the weights of the frame before put it (a weight that changes moves
// the pixel's vector, one that does not gives none).
@vs prepass_vs_morph
#define FA_PREPASS_VS
@include_block fa_vs_common
@include_block fa_skin_common
@include_block fa_morph_common
@include_block fa_morph_prev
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
mat4 fa_prev_model() { return fa_rows_to_mat4(fa_prev_r0, fa_prev_r1, fa_prev_r2) * fa_morph_prev_shift(); }
#define FA_HAS_PREV true
#else
mat4 fa_prev_model() { return mat4(1.0); }
#define FA_HAS_PREV false
#endif
void main() {
    fa_anim_header = FA_INST_SKIN_BASE;  // a geometry cache on the GPU (fa_morph_common)
    fa_anim_prev = FA_INST_PREV_BASE;
    fa_inst_begin();
    vec3 p = fa_position;
    vec3 n = fa_normal;
    vec4 t = fa_tangent;
    fa_morph(p, n, t);
    fa_prepass_vertex(FA_INST_MODEL, p, n, t, fa_texcoord0, fa_color, FA_HAS_PREV);
}
@end

@vs prepass_vs_skin_morph
#define FA_PREPASS_VS
@include_block fa_vs_common
@include_block fa_skin_common
@include_block fa_prev_palette
@include_block fa_morph_common
@include_block fa_morph_prev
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
layout(location=9) in uvec4 fa_joints;
layout(location=10) in uvec4 fa_weights;
#define FA_X_BASE 11
@include_block fa_extra_attrs
#if !defined(FA_BUFFER_INST) && (FA_X_BASE + FA_NINST + FA_NUV1 + FA_NCOL1 + 3) <= 16
#define FA_PREV_BASE (FA_X_BASE + FA_NINST + FA_NUV1 + FA_NCOL1)
layout(location=FA_PREV_BASE) in vec4 fa_prev_r0;
layout(location=FA_PREV_BASE+1) in vec4 fa_prev_r1;
layout(location=FA_PREV_BASE+2) in vec4 fa_prev_r2;
mat4 fa_prev_model() {
    return fa_rows_to_mat4(fa_prev_r0, fa_prev_r1, fa_prev_r2) *
           fa_prev_skin_matrix(fa_joints, fa_weights, FA_INST_PREV_BASE) * fa_morph_prev_shift();
}
#define FA_HAS_PREV (FA_INST_PREV_BASE >= 0)
#else
mat4 fa_prev_model() { return mat4(1.0); }
#define FA_HAS_PREV false
#endif
void main() {
    fa_anim_header = FA_INST_SKIN_BASE;  // the record of a skinned instance (fa_morph_common)
    fa_inst_begin();
    vec3 p = fa_position;
    vec3 n = fa_normal;
    vec4 t = fa_tangent;
    fa_morph(p, n, t);
    fa_prepass_vertex(FA_INST_MODEL * fa_skin_matrix(fa_joints, fa_weights, FA_INST_SKIN_BASE), p, n, t, fa_texcoord0,
                      fa_color,
                      FA_HAS_PREV);
}
@end
