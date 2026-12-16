// The ripples bodies leave on the water (M109 W2d; docs/rendering/RENDERING_3D_WATER.md, "Ripples"), seen by the fragment stage of water3d.glsl: the
// CPU field of engine/render/src/water_ripples.h is an RGBA32F image (view 8, the third material texture; a texel per cell of a 128 x 128 grid in
// rows of 1024: r = the height in metres, g = the slope along x, b = the slope along z) and fa_w14 says where it is: xy = the corner of the region in
// world metres, z = its size, w = 1 when it is bound (0 = nothing: the water is as without ripples).
// Included by water3d.glsl inside the fragment branch of @block fa_user, after the declaration of `fa_ripple_tex` and the uniform block.
// (The sizes below are those of kRippleCells and the image's width in water_ripples.h; a test compares them.)
@block fa_water_ripples
const int FA_RIPPLE_CELLS = 128;
const float FA_RIPPLE_GAIN = 4.0;  // how much the slope of the field bends the normal
const float FA_RIPPLE_FADE = 3.0;  // metres from the edge of the region over which the ripples fade out

// The texel of cell c of the field: (height, slope x, slope z).
vec3 fa_ripple_cell(ivec2 c) {
    c = clamp(c, ivec2(0), ivec2(FA_RIPPLE_CELLS - 1));
    int idx = c.y * FA_RIPPLE_CELLS + c.x;
    return texelFetch(sampler2D(fa_ripple_tex, fa_shadow_smp), ivec2(idx - (idx / 1024) * 1024, idx / 1024), 0).rgb;
}

// The field at the world point xz (bilinear between the four cells around it): (height, slope x, slope z), faded to 0 toward the edge of the region.
vec3 fa_ripple_at(vec2 xz, vec4 row) {
    if (row.w < 0.5) return vec3(0.0);
    vec2 rel = xz - row.xy;
    vec2 edge = min(rel, vec2(row.z) - rel);
    float fade = smoothstep(0.0, FA_RIPPLE_FADE, min(edge.x, edge.y));
    if (fade <= 0.0) return vec3(0.0);
    vec2 g = rel * (float(FA_RIPPLE_CELLS) / row.z) - 0.5;
    vec2 b = floor(g);
    vec2 f = g - b;
    ivec2 q = ivec2(b);
    vec3 a0 = fa_ripple_cell(q);
    vec3 a1 = fa_ripple_cell(q + ivec2(1, 0));
    vec3 a2 = fa_ripple_cell(q + ivec2(0, 1));
    vec3 a3 = fa_ripple_cell(q + ivec2(1, 1));
    return mix(mix(a0, a1, f.x), mix(a2, a3, f.x), f.y) * fade;
}

// The normal `n` of the surface bent by the ripples at the world point xz (the surface's own up side: the caller flips it for a back face).
vec3 fa_ripple_normal(vec3 n, vec2 xz, vec4 row) {
    if (row.w < 0.5) return n;
    vec3 r = fa_ripple_at(xz, row);
    vec2 slope = clamp(r.yz * FA_RIPPLE_GAIN, vec2(-1.5), vec2(1.5));
    return normalize(n - vec3(slope.x, 0.0, slope.y));
}
@end
