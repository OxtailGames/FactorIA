// Seeing the real world through a headset's picture (M124; renderer_see_through.cpp, docs/XR_MIXED_REALITY.md). The
// scene's alpha says how much each pixel covers of the real world, with the colour premultiplied by it.
@module pt

@include color_space.glsl
@include shadow_common.glsl

// Writes alpha 1 (the colour mask of the pipeline) where the depth test says something opaque was drawn: the triangle
// is at the far plane and passes only where the stored depth is nearer. Opaque materials may leave any alpha.
@vs vs_far
layout(location=0) in vec2 pos;
void main() {
    gl_Position = vec4(pos, 1.0, 1.0);
}
@end

@fs fs_alpha
out vec4 frag_color;
void main() {
    frag_color = vec4(0.0, 0.0, 0.0, 1.0);
}
@end

// A RealSurface: its mesh drawn over what the mesh itself drew, as the real world (nothing) or as its shadows on it
// (black with the darkness as alpha).
@vs vs_surface
layout(binding=0) uniform surf_vs_params {
    mat4 mvp;
    mat4 model;
};
layout(location=0) in vec3 pos;
layout(location=1) in vec3 normal;
out vec3 v_world;
out vec3 v_normal;
void main() {
    v_world = (model * vec4(pos, 1.0)).xyz;
    v_normal = mat3(model) * normal;
    gl_Position = mvp * vec4(pos, 1.0);
    // A hair nearer: the mesh's own depth is there already, computed by another program.
    gl_Position.z -= 0.00001 * gl_Position.w;
}
@end

@fs fs_surface
layout(binding=1) uniform texture2D fa_shadow_tex;
layout(binding=0) uniform sampler smp_pt;
@image_sample_type fa_shadow_tex unfilterable_float
@sampler_type smp_pt nonfiltering
#define FA_SHADOW_TEX fa_shadow_tex
#define FA_SHADOW_SMP smp_pt

layout(binding=1) uniform surf_fs_params {
    vec4 mode;    // x = 1: shadows on the real world; y = how dark a full shadow is
    vec4 sun;     // xyz = the direction to the directional light; w = 0 when there is none
};
in vec3 v_world;
in vec3 v_normal;
out vec4 frag_color;

// The shadow functions of shadow_common.glsl: only the sun's are used here, and every position receives.
vec4 fa_light_texel(int t) {
    return vec4(float(t) * 0.0);
}
const vec4 fa_pbr = vec4(0.0, 0.0, 1.0, 0.0);
@include_block fa_cube_face
@include_block fa_shadow_common

void main() {
    float dark = 0.0;
    if (mode.x > 0.5 && sun.w > 0.5) {
        vec3 n = normalize(v_normal);
        vec3 l = normalize(sun.xyz);
        if (dot(n, l) > 0.0) { dark = mode.y * (1.0 - fa_shadow_sun(v_world, n, l)); }
    }
    frag_color = vec4(0.0, 0.0, 0.0, clamp(dark, 0.0, 1.0));
}
@end

@vs vs
layout(binding=0) uniform full_vs_params {
    vec4 flip;      // x = 1 when the source render targets have their origin at the bottom (OpenGL)
    vec4 region;    // the part of the source to read, in uv (xy = origin, zw = size); zw = 0: the whole source
};
layout(location=0) in vec2 pos;
out vec2 uv;       // into a render target
out vec2 uv_top;   // the same place with 0 at the top, for a texture loaded from a file and for patterns
void main() {
    gl_Position = vec4(pos, 0.0, 1.0);
    float v_top_down = 0.5 - pos.y * 0.5;
    float v_bottom_up = 0.5 + pos.y * 0.5;
    uv = vec2(pos.x * 0.5 + 0.5, mix(v_top_down, v_bottom_up, flip.x));
    uv_top = vec2(pos.x * 0.5 + 0.5, v_top_down);
    if (region.z > 0.0) {
        uv = region.xy + uv * region.zw;
        uv_top = region.xy + uv_top * region.zw;
    }
}
@end

// Real things in front of virtual ones (renderer_real_depth.cpp): a full-screen draw over an eye's opaque picture that
// lowers its colour and coverage where the measured depth of the surroundings is nearer, and writes the real depth there,
// so that what is drawn later (particles, glass) is rejected behind it. The depth was measured from its own place: each
// pixel's ray is followed to it in three steps. Where the four depth texels around a point are of two distances, two
// draws tell them apart: the first at the farthest (all that is measured there), the second at the nearest.
@fs fs_depth
layout(binding=0) uniform texture2D tex_depth;
layout(binding=0) uniform sampler smp_depth;
@image_sample_type tex_depth unfilterable_float
@sampler_type smp_depth nonfiltering

layout(binding=1) uniform depth_params {
    mat4 depth_from_eye;
    mat4 eye_from_depth;
    vec4 eye_rays;     // the tangents of the eye's angles: left, right, up, down
    vec4 depth_rays;   // the same of the depth camera
    vec4 proj;         // x, y = the depth terms of the eye's projection; z = 1: clip depth is 0..1; w = units per metre
    vec4 margin;       // x = how much nearer a real thing must be (units), y = plus this share of the distance;
                       // z = 0: the farthest of the texels, 1: the nearest, only where they differ
};
in vec2 uv;
in vec2 uv_top;
out vec4 frag_color;

// The distance measured at a texel, in world units; 0 where nothing was measured.
float measured(ivec2 p, ivec2 size) {
    float m = texelFetch(sampler2D(tex_depth, smp_depth), clamp(p, ivec2(0), size - 1), 0).r;
    return (m > 0.0 && m < 10000.0) ? m * proj.w : 0.0;
}

void main() {
    ivec2 size = textureSize(sampler2D(tex_depth, smp_depth), 0);
    vec3 ray = vec3(mix(eye_rays.x, eye_rays.y, uv_top.x), mix(eye_rays.z, eye_rays.w, uv_top.y), -1.0);
    // From near by: where two surfaces answer for a pixel (one seen past the edge of another) the nearer one is found.
    float t = 0.6 * proj.w;
    vec2 at = vec2(0.0);
    for (int i = 0; i < 4; ++i) {
        vec3 q = (depth_from_eye * vec4(ray * t, 1.0)).xyz;
        if (q.z > -0.0001) { discard; }
        at = vec2((q.x / -q.z - depth_rays.x) / (depth_rays.y - depth_rays.x),
                  (depth_rays.z - q.y / -q.z) / (depth_rays.z - depth_rays.w));
        float m = measured(ivec2(clamp(at, 0.0, 1.0) * vec2(size)), size);
        if (i < 3 && m > 0.0) {
            vec3 s = vec3(mix(depth_rays.x, depth_rays.y, at.x), mix(depth_rays.z, depth_rays.w, at.y), -1.0) * m;
            t = -(eye_from_depth * vec4(s, 1.0)).z;
            if (t <= 0.0) { discard; }
        }
    }
    if (at.x < 0.0 || at.x > 1.0 || at.y < 0.0 || at.y > 1.0) { discard; }
    vec2 p = at * vec2(size) - 0.5;
    ivec2 i0 = ivec2(floor(p));
    vec2 f = p - vec2(i0);
    vec4 d = vec4(measured(i0, size), measured(i0 + ivec2(1, 0), size), measured(i0 + ivec2(0, 1), size),
                  measured(i0 + ivec2(1, 1), size));
    vec4 w = vec4((1.0 - f.x) * (1.0 - f.y), f.x * (1.0 - f.y), (1.0 - f.x) * f.y, f.x * f.y);
    vec4 valid = step(vec4(0.000001), d);
    if (dot(valid, w) <= 0.0) { discard; }
    vec4 away = mix(vec4(1000000.0), d, valid);
    float near_d = min(min(away.x, away.y), min(away.z, away.w));
    float far_d = max(max(d.x, d.y), max(d.z, d.w));
    float cover = dot(valid, w);
    float dist = far_d;
    if (margin.z > 0.5) {
        if (far_d <= near_d * 1.05 + 0.05 * proj.w) { discard; }
        cover = dot(valid * step(d, vec4(near_d * 1.05 + 0.05 * proj.w)), w);
        dist = near_d;
    }
    vec3 s = vec3(mix(depth_rays.x, depth_rays.y, at.x), mix(depth_rays.z, depth_rays.w, at.y), -1.0) * dist;
    float z = -(eye_from_depth * vec4(s, 1.0)).z;
    z += margin.x + margin.y * z;
    if (cover <= 0.0 || z <= 0.0) { discard; }
    float ndc = -proj.x + proj.y / z;
    gl_FragDepth = clamp(proj.z > 0.5 ? ndc : 0.5 * ndc + 0.5, 0.0, 0.99999);
    frag_color = vec4(0.0, 0.0, 0.0, clamp(cover, 0.0, 1.0));
}
@end

@block premultiplied
// A colour premultiplied by `a` from linear light to sRGB display values, and back. What `a` covers is encoded as its
// straight colour; light added without coverage (a glow: more than `a`) is encoded as the light it is, on top, so over
// a black room it looks as it does over a black sky.
vec3 encode_premultiplied(vec3 lin, float a) {
    vec3 covered = min(lin, vec3(a));
    vec3 own = fa_linear_to_srgb(clamp(covered / max(a, 0.0001), 0.0, 1.0)) * a;
    return clamp(own + fa_linear_to_srgb(clamp(lin - covered, 0.0, 1.0)), 0.0, 1.0);
}
vec3 decode_premultiplied(vec3 disp, float a) {
    vec3 covered = min(disp, vec3(a));
    vec3 own = fa_srgb_to_linear(clamp(covered / max(a, 0.0001), 0.0, 1.0)) * a;
    return clamp(own + fa_srgb_to_linear(clamp(disp - covered, 0.0, 1.0)), 0.0, 1.0);
}
@end

// An eye's picture: the colour of the finished frame with the coverage the scene had before its effects.
@fs fs_compose
layout(binding=0) uniform texture2D tex_color;
layout(binding=1) uniform texture2D tex_cover;
layout(binding=0) uniform sampler smp;
layout(binding=1) uniform compose_params {
    vec4 mode;    // x = 1: tex_color holds linear light; y = 1: decode an eye's picture for an sRGB image (tex_color only)
};
in vec2 uv;
in vec2 uv_top;
out vec4 frag_color;
@include_block color_space
@include_block premultiplied
void main() {
    vec4 c = texture(sampler2D(tex_color, smp), uv);
    float a = texture(sampler2D(tex_cover, smp), uv).a;
    if (mode.y > 0.5) {
        frag_color = vec4(decode_premultiplied(c.rgb, c.a), c.a);
    } else if (mode.x > 0.5) {
        frag_color = vec4(encode_premultiplied(max(c.rgb, vec3(0.0)), a), a);
    } else {
        // Display values that the blending of the scene premultiplied already.
        frag_color = vec4(clamp(c.rgb, 0.0, 1.0), a);
    }
}
@end

// The window's picture: an eye over what stands for the real world.
@fs fs_real
layout(binding=0) uniform texture2D tex_eye;
layout(binding=1) uniform texture2D tex_real;
layout(binding=0) uniform sampler smp;
layout(binding=1) uniform real_params {
    vec4 kind;     // x = 0 black, 1 the test pattern, 2 one colour, 3 the picture
    vec4 color;    // kind 2
};
in vec2 uv;
in vec2 uv_top;
out vec4 frag_color;
void main() {
    vec4 eye = texture(sampler2D(tex_eye, smp), uv);
    vec3 picture = texture(sampler2D(tex_real, smp), uv_top).rgb;
    vec3 real = vec3(0.0);
    if (kind.x > 2.5) {
        real = picture;
    } else if (kind.x > 1.5) {
        real = color.rgb;
    } else if (kind.x > 0.5) {
        vec2 cell = floor(uv_top * vec2(8.0, 6.0));
        real = mod(cell.x + cell.y, 2.0) < 0.5 ? vec3(0.2, 0.4, 0.6) : vec3(0.6, 0.4, 0.2);
    }
    frag_color = vec4(clamp(eye.rgb + (1.0 - eye.a) * real, 0.0, 1.0), 1.0);
}
@end

@program alpha vs_far fs_alpha
@program surface vs_surface fs_surface
@program compose vs fs_compose
// A headset's own depth image (a layer per eye, holding the window depth of a projection from `near` to `far`) into
// metres with the rows from the top, which is what fs_depth reads.
@fs fs_unpack
layout(binding=0) uniform texture2DArray tex_native;
layout(binding=0) uniform sampler smp_native;
@image_sample_type tex_native unfilterable_float
@sampler_type smp_native nonfiltering

layout(binding=1) uniform unpack_params {
    vec4 unpack;  // x = near, y = far (at most near: no far plane), z = the layer, w = 1: its rows go from the bottom
};
in vec2 uv;
in vec2 uv_top;
out vec4 frag_color;

void main() {
    ivec3 size = textureSize(sampler2DArray(tex_native, smp_native), 0);
    // A fragment's place in the target is the texel it writes, whichever way the API counts its rows.
    ivec2 p = ivec2(gl_FragCoord.xy);
    if (unpack.w > 0.5) { p.y = size.y - 1 - p.y; }
    float d = texelFetch(sampler2DArray(tex_native, smp_native), ivec3(p, int(unpack.z)), 0).r;
    float m = 0.0;  // not measured: nothing, or beyond the far plane
    if (d > 0.0 && d < 1.0) {
        m = unpack.y > unpack.x ? unpack.x * unpack.y / (unpack.y - d * (unpack.y - unpack.x)) : unpack.x / (1.0 - d);
    }
    frag_color = vec4(m, 0.0, 0.0, 1.0);
}
@end

@program real vs fs_real
@program depth vs fs_depth
@program unpack vs fs_unpack
