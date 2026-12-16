// The ocean's FFT detail in the water shader (M109 W4b, docs/rendering/RENDERING_3D_WATER.md "FFT detail"; engine/render/src/ocean_fft.h has the
// maths and the numbers, a test keeps the constants below equal to its). Included by water3d.glsl, after its uniform block and the two
// textures of the tile:
//   fa_w13   x = the side of the tile in metres (0 = the frame has no tile: every function below returns at once and the ocean is the Gerstner
//            sum alone), y = the texels of a side (a power of two), z = the steepness the displacement is scaled by (the Water's choppiness),
//            w = the variance of the slope of the band (what the fragment stage turns into roughness where the tile has faded)
//   the tile (renderer_ocean_fft.cpp): n wide, 2 n tall, rgba16f. Rows 0 .. n-1 = (height, displacement x, displacement z, jacobian xz),
//            rows n .. 2n-1 = (slope x, slope z, jacobian xx, jacobian zz). It is read with texelFetch and a bilinear filter of its own, wrapped
//            by the tile's size, so no sampler has to filter it. The vertex stage reads view 11 (the second material texture's vertex copy), the
//            fragment stage view 7.
@block fa_water_fft
const float FA_FFT_MAX_HEIGHT = 0.05;
const float FA_FFT_SCALE2 = 2.8125;
const float FA_FFT_FADE_START = 15.0;
const float FA_FFT_FADE_END = 60.0;
const float FA_FFT_VERTEX_FADE_START = 4.0;
const float FA_FFT_VERTEX_FADE_END = 12.0;

vec4 fa_fft_texel(ivec2 p) {
#ifdef GL_VERTEX_SHADER
    return texelFetch(sampler2D(fa_fft_vs_tex, fa_fft_vs_smp), p, 0);
#else
    return texelFetch(sampler2D(fa_fft_tex, fa_shadow_smp), p, 0);
#endif
}

// The tile in texels at the REST position (metres from the anchor of the draw). The anchor is a whole number of metres: its share of the
// coordinate is taken modulo the tile's side first, so the pattern stays where it is in the world when the anchor moves. `scale` 1 or
// FA_FFT_SCALE2 (a multiple of 1/16, so the anchor times it is exact in a float). fa_w12.zw is the world's origin (World::origin, a rebase
// moves it) modulo 16 tiles, which both scales repeat in: the pattern is the absolute position's, so a rebase does not make it jump.
vec2 fa_fft_uv(vec2 rest, float scale) {
    float side = fa_w13.x;
    vec2 anchor = (fa_w1.xy + fa_w12.zw) * scale;
    return (rest * scale + (anchor - side * floor(anchor / side))) * (fa_w13.y / side);
}

// The bilinear read of the half of the tile that starts at row `row0` (0 or n) at `uv` texels, the tile repeating.
vec4 fa_fft_bilinear(vec2 uv, int row0) {
    vec2 f = floor(uv);
    vec2 t = uv - f;
    int mask = int(fa_w13.y + 0.5) - 1;
    ivec2 p = ivec2(f);
    int x0 = p.x & mask, x1 = (p.x + 1) & mask;
    int y0 = row0 + (p.y & mask), y1 = row0 + ((p.y + 1) & mask);
    vec4 a = mix(fa_fft_texel(ivec2(x0, y0)), fa_fft_texel(ivec2(x1, y0)), t.x);
    vec4 b = mix(fa_fft_texel(ivec2(x0, y1)), fa_fft_texel(ivec2(x1, y1)), t.x);
    return mix(a, b, t.y);
}

#ifdef GL_VERTEX_SHADER
// The displacement (x, height, z) the tile adds to a vertex at the REST position `rest` (metres from the anchor) `dist` metres from the camera:
// at most FA_FFT_MAX_HEIGHT in each, fading out between FA_FFT_VERTEX_FADE_START and END (for a patch of 16 cells; the fade follows the patch).
vec3 fa_fft_disp(vec2 rest, float dist) {
    if (fa_w13.x <= 0.0) return vec3(0.0);
    float grid = max(fa_w9.w, 1.0) / 16.0;
    float f = 1.0 - smoothstep(FA_FFT_VERTEX_FADE_START * grid, FA_FFT_VERTEX_FADE_END * grid, dist);
    if (f <= 0.0) return vec3(0.0);
    vec4 t = fa_fft_bilinear(fa_fft_uv(rest, 1.0), 0);
    float lim = FA_FFT_MAX_HEIGHT;
    return f * vec3(fa_w13.z * clamp(t.y, -lim, lim), clamp(t.x, -lim, lim), fa_w13.z * clamp(t.z, -lim, lim));
}
#else
// What the tile adds to the waves of the fragment stage at the REST position `rest`: the slope and the jacobian sums of FaWaterSum (the normal
// and the foam read them), the slope variance of what is faded away added to `lostVar` (the roughness). It reads the tile at two scales (the
// second one's slope only, so the pattern does not repeat every tile) and fades between FA_FFT_FADE_START and END metres.
void fa_fft_add(inout FaWaterSum w, vec2 rest, float dist, inout float lostVar) {
    if (fa_w13.x <= 0.0) return;
    float f = 1.0 - smoothstep(FA_FFT_FADE_START, FA_FFT_FADE_END, dist);
    lostVar += (1.0 - f) * (1.0 - f) * fa_w13.w;
    if (f <= 0.0) return;
    int n = int(fa_w13.y + 0.5);
    vec2 uv = fa_fft_uv(rest, 1.0);
    vec4 top = fa_fft_bilinear(uv, 0);
    vec4 bottom = fa_fft_bilinear(uv, n);
    vec4 second = fa_fft_bilinear(fa_fft_uv(rest, FA_FFT_SCALE2), n);
    w.slope += f * (0.8 * bottom.xy + 0.6 * second.xy);
    w.jac += f * fa_w13.z * clamp(vec3(bottom.z, bottom.w, top.w), -0.5, 0.5);
}
#endif
@end
