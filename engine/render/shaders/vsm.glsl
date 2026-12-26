// shdc-slang: glsl430:metal_macos:metal_ios:metal_sim:hlsl5:spirv_vk
// The GPU side of the virtual shadow maps (renderer_vsm.cpp, shadow_pages.h). `mark`: a compute pass over the depth and normal
// prepass of a camera sets one bit for every page of the sun's clipmap that its pixels look up (the choice of the level is that of
// fa_shadow_sun in shadow_common.glsl: keep the two alike). `copy`: the pages drawn in the scratch target go to their slots of the
// atlas; `clear` empties the marks before them. No GLES3 / WebGL2 version exists (compute shaders), so the web and Android players do not carry it.
@module vsm

@cs clear
layout(local_size_x=64) in;
struct vsm_clear_word { uint bits; };
layout(binding=0) buffer vsm_clear_buf { vsm_clear_word data[]; } vsm_cleared;  // the marks, 1536 words
void main() {
    if (gl_GlobalInvocationID.x < 1536u) { vsm_cleared.data[gl_GlobalInvocationID.x].bits = 0u; }
}
@end
@program clear clear

@cs mark
layout(local_size_x=8, local_size_y=8, local_size_z=1) in;
struct vsm_mark_word { uint bits; };
layout(binding=0) buffer vsm_marks_buf { vsm_mark_word data[]; } vsm_marks;  // 12 levels x 64 x 64 bits
layout(binding=1) uniform texture2D prepass_tex;
layout(binding=0) uniform sampler prepass_smp;
@image_sample_type prepass_tex unfilterable_float
@sampler_type prepass_smp nonfiltering
layout(binding=0) uniform vsm_mark_params {
    mat4 inv_view_proj;
    vec4 dims;        // x, y = the prepass image's size, z = 1 when its row 0 is the bottom of the picture, w = the stride in pixels
    vec4 eye;         // xyz = the camera, w = how far the sun's shadow reaches
    vec4 fwd;         // xyz = the camera's forward axis
    vec4 axis_right;  // the light's axes
    vec4 axis_up;
    vec4 lod;         // x, y = a pixel's width is x * depth + y metres, z = the bias in levels, w = the coarsest level
    vec4 flags;       // x = 1 for the pcss filter, y = the blend fraction between levels
    vec4 levels[12];  // per level: the window's corner (u, v) less the origin's light coordinates, and its wrapped page x, y
};

void vsm_set(int level, ivec2 page) {
    if (page.x < 0 || page.y < 0 || page.x >= 64 || page.y >= 64) { return; }
    ivec2 w = (ivec2(levels[level].zw + vec2(0.5)) + page) & ivec2(63);
    int bit = level * 4096 + w.y * 64 + w.x;
    int word = bit >> 5;
    uint mask = 1u << uint(bit & 31);
    if ((vsm_marks.data[word].bits & mask) == 0u) { atomicOr(vsm_marks.data[word].bits, mask); }
}

// The page of `level` over (u, v), or of the first coarser level whose window holds it; its neighbours too when (u, v) is near an
// edge, since the lookup works from a position that can differ in the last digits from the one the depth gives.
void vsm_ask(int level, vec2 uv) {
    int coarsest = int(lod.w + 0.5);
    for (int l = level; l <= coarsest; l++) {
        vec2 at = (uv - levels[l].xy) / (0.125 * exp2(float(l)));
        ivec2 page = ivec2(floor(at));
        if (page.x < 0 || page.y < 0 || page.x >= 64 || page.y >= 64) { continue; }
        vec2 f = at - floor(at);
        int dx = f.x < 0.07 ? -1 : (f.x > 0.93 ? 1 : 0);
        int dy = f.y < 0.07 ? -1 : (f.y > 0.93 ? 1 : 0);
        vsm_set(l, page);
        if (dx != 0) { vsm_set(l, page + ivec2(dx, 0)); }
        if (dy != 0) { vsm_set(l, page + ivec2(0, dy)); }
        if (dx != 0 && dy != 0) { vsm_set(l, page + ivec2(dx, dy)); }
        break;
    }
}

void main() {
    int stride = int(dims.w + 0.5);
    ivec2 px = ivec2(gl_GlobalInvocationID.xy) * stride + ivec2(stride / 2);
    if (px.x >= int(dims.x + 0.5) || px.y >= int(dims.y + 0.5)) { return; }
    vec4 s = texelFetch(sampler2D(prepass_tex, prepass_smp), px, 0);
    float depth = s.r;
    if (s.a < 0.5 || depth > eye.w) { return; }
    float x = (float(px.x) + 0.5) / dims.x * 2.0 - 1.0;
    float row = (float(px.y) + 0.5) / dims.y;
    float y = dims.z > 0.5 ? row * 2.0 - 1.0 : 1.0 - row * 2.0;
    // Two points of the pixel's ray, and the one at the pixel's depth along the camera's axis: any projection.
    vec4 a = inv_view_proj * vec4(x, y, 0.25, 1.0);
    vec4 b = inv_view_proj * vec4(x, y, 0.75, 1.0);
    vec3 p0 = a.xyz / a.w;
    vec3 p1 = b.xyz / b.w;
    float d0 = dot(p0 - eye.xyz, fwd.xyz);
    float d1 = dot(p1 - eye.xyz, fwd.xyz);
    if (abs(d1 - d0) < 1e-9) { return; }
    vec3 world = p0 + (p1 - p0) * ((depth - d0) / (d1 - d0));
    vec2 uv = vec2(dot(world, axis_right.xyz), dot(world, axis_up.xyz));
    int coarsest = int(lod.w + 0.5);
    float l = log2(max((lod.x * depth + lod.y) * 1024.0, 1e-6)) + lod.z;  // 1024: texels per metre of level 0
    int level = clamp(int(floor(l)), 0, coarsest);
    vsm_ask(level, uv);
    if (l > 0.0 && level < coarsest && fract(l) > 0.95 - flags.y) { vsm_ask(level + 1, uv); }
    if (flags.x > 0.5) { vsm_ask(min(level + 2, coarsest), uv); }
}
@end
@program mark mark

@vs copy_vs
layout(binding=0) uniform vsm_copy_params {
    vec4 size;  // x, y = the atlas in texels, z = 1 when its row 0 is the bottom (OpenGL render targets)
};
layout(location=0) in vec4 dst;  // the rectangle in the atlas: x, y (texture rows), width, height
layout(location=1) in vec4 src;  // the source column of the first texel, the source row of the first row, the step per row (+-1)
flat out vec4 v_dst;
flat out vec4 v_src;
void main() {
    int k = gl_VertexIndex;
    vec2 corner = vec2((k == 1 || k == 2 || k == 4) ? 1.0 : 0.0, (k == 2 || k == 4 || k == 5) ? 1.0 : 0.0);
    vec2 p = (dst.xy + corner * dst.zw) / size.xy;
    v_dst = dst;
    v_src = src;
    gl_Position = vec4(p.x * 2.0 - 1.0, size.z > 0.5 ? p.y * 2.0 - 1.0 : 1.0 - p.y * 2.0, 0.0, 1.0);
}
@end

@fs copy_fs
layout(binding=0) uniform texture2D copy_tex;
layout(binding=0) uniform sampler copy_smp;
@image_sample_type copy_tex unfilterable_float
@sampler_type copy_smp nonfiltering
flat in vec4 v_dst;
flat in vec4 v_src;
out vec4 frag;
void main() {
    ivec2 at = ivec2(gl_FragCoord.xy) - ivec2(v_dst.xy + vec2(0.5));  // gl_FragCoord.y runs with the texture rows everywhere
    ivec2 from = ivec2(int(v_src.x + 0.5) + at.x, int(v_src.y + 0.5) + int(v_src.z) * at.y);
    frag = vec4(texelFetch(sampler2D(copy_tex, copy_smp), from, 0).r, 0.0, 0.0, 1.0);
}
@end
@program copy copy_vs copy_fs
