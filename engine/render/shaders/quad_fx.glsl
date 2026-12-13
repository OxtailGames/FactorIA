// The built-in stackable 2D effects (M105, SpriteFx; docs/shaders/SHADERS_SPRITES.md, "Built-in effects (SpriteFx)"). Not compiled on its
// own: quad_common.glsl @includes this file and puts the block below into its `fs` program (the lean fs_plain never has it: an item with
// a SpriteFx row is never drawn by it).
//
// The values of an entity are a row of RGBA32F texels of the table fa_fx_tex (view 30, kQuadFxView in render_internal.h), made by the renderer once per frame
// (engine/render/src/sprite_fx.h describes the layout, which this file reads: change both together). The quads of the entity carry the
// index of their row's first texel in a flat varying (fa_fx_v, 0 = none), so entities with different effects share their batches and
// their draw calls.
//
// The picture is processed in the uv space of its texture: `lo`..`hi` is the frame (the region of the sprite, or the tile cell of a
// Tilemap), `upp` the uv width of one texture pixel, and every length of the row is in those pixels. Nothing outside the frame counts
// as picture, so the neighbours of an atlas never bleed into an outline. The texture is read with textureLod (no derivatives): the
// effects branch per pixel. The result replaces the colour the engine's own look (and the material's fragment()) made; the effects
// of the shape (outline, glow, shadow) are composited UNDER the picture, premultiplied, then the colour is made straight again.
@block fa_fx_code
layout(binding=30) uniform texture2D fa_fx_tex;
layout(binding=11) uniform sampler fa_fx_smp;
@image_sample_type fa_fx_tex unfilterable_float
@sampler_type fa_fx_smp nonfiltering

vec4 fa_fx_texel(int t) {
    return texelFetch(sampler2D(fa_fx_tex, fa_fx_smp), ivec2(t & 1023, t >> 10), 0);
}

// The alpha of the picture at uv `p`; 0 outside the frame.
float fa_fx_a(vec2 p, vec2 lo, vec2 hi) {
    float a = textureLod(sampler2D(tex, smp), clamp(p, lo, hi), 0.0).a;
    return (p.x >= lo.x && p.y >= lo.y && p.x <= hi.x && p.y <= hi.y) ? a : 0.0;
}

// The 8 neighbours of a pixel: offset i of 0..8 without the middle one (i = 4). Diagonals are shortened to the circle once the ring is
// wider than a pixel and a half; up to that they are the square's corners, so a one pixel outline of pixel art has its 8 neighbours.
vec2 fa_fx_dir(int i, float r) {
    vec2 d = vec2(float(i % 3 - 1), float(i / 3 - 1));
    if (d.x != 0.0 && d.y != 0.0 && r > 1.5) { d *= 0.70710678; }
    return d;
}

// The largest (or, with `lowest`, the smallest) alpha on three rings up to `w` pixels from `p`.
float fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, bool lowest) {
    float m = lowest ? 1.0 : 0.0;
    for (int k = 1; k <= 3; ++k) {
        float r = w * float(k) / 3.0;
        for (int i = 0; i < 9; ++i) {
            if (i == 4) { continue; }
            float a = fa_fx_a(p + fa_fx_dir(i, r) * r * upp, lo, hi);
            m = lowest ? min(m, a) : max(m, a);
        }
    }
    return m;
}

// How much picture lies within `radius` pixels of `p`: six rings, the nearer ones weighing more. About 0.5 at a straight edge.
float fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius) {
    float s = 0.0;
    for (int k = 1; k <= 6; ++k) {
        float r = radius * float(k) / 6.0;
        float wk = 1.0 - float(k - 1) / 6.0;
        for (int i = 0; i < 9; ++i) {
            if (i == 4) { continue; }
            s += wk * fa_fx_a(p + fa_fx_dir(i, 99.0) * r * upp, lo, hi);
        }
    }
    return s / 28.0 * 2.0;
}

float fa_fx_hash(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

// Two octaves of value noise, spread over 0..1: the same everywhere, every frame.
float fa_fx_noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = mix(mix(fa_fx_hash(i), fa_fx_hash(i + vec2(1.0, 0.0)), f.x),
                  mix(fa_fx_hash(i + vec2(0.0, 1.0)), fa_fx_hash(i + vec2(1.0, 1.0)), f.x), f.y);
    return a;
}
float fa_fx_noise2(vec2 p) {
    float n = 0.65 * fa_fx_noise(p) + 0.35 * fa_fx_noise(p * 2.13 + 17.0);
    return smoothstep(0.15, 0.85, n);
}

// `c`: what the sprite draws here (straight alpha), the effects of its row applied.
vec4 fa_fx_apply(vec4 c) {
    int t = int(fa_fx_v + 0.5);
    vec4 h0 = fa_fx_texel(t);
    vec4 h1 = fa_fx_texel(t + 1);
    vec4 h2 = fa_fx_texel(t + 2);
    t += 3;
    int mask = int(h0.x + 0.5);
    vec2 upp = h2.xy;
    vec2 cell = vec2(0.0);
    vec2 lo = h1.xy;
    vec2 hi = h1.zw;
    if (h0.y > 0.5) {   // a tile grid: the cell of this pixel
        cell = floor((uv - h1.xy) / h1.zw + 1e-4);
        lo = h1.xy + cell * h1.zw;
        hi = lo + h2.zw;
    }
    vec2 fr = (uv - lo) / max(hi - lo, vec2(1e-6));   // 0..1 across the frame (in the picture's own axes)
    vec2 elo = lo - upp * 0.01;                       // the frame, a hair wider: a pixel on its edge is inside
    vec2 ehi = hi + upp * 0.01;
    vec2 p = uv;

    vec4 outl_a = vec4(0.0), outl_b = vec4(0.0), inner_a = vec4(0.0), inner_b = vec4(0.0), flash_a = vec4(0.0);
    vec4 shine_a = vec4(0.0), shine_b = vec4(0.0), glow_a = vec4(0.0), glow_b = vec4(0.0);
    vec4 dis_a = vec4(0.0), dis_b = vec4(0.0), burn_a = vec4(0.0), burn_b = vec4(0.0), burn_c = vec4(0.0);
    vec4 shad_a = vec4(0.0), shad_b = vec4(0.0);
    // The row is read in the order of its bits (sprite_fx.h).
    if ((mask & 1) != 0) { outl_a = fa_fx_texel(t); outl_b = fa_fx_texel(t + 1); t += 2; }
    if ((mask & 2) != 0) { inner_a = fa_fx_texel(t); inner_b = fa_fx_texel(t + 1); t += 2; }
    if ((mask & 4) != 0) { flash_a = fa_fx_texel(t); t += 1; }
    if ((mask & 8) != 0) { shine_a = fa_fx_texel(t); shine_b = fa_fx_texel(t + 1); t += 2; }
    if ((mask & 16) != 0) { glow_a = fa_fx_texel(t); glow_b = fa_fx_texel(t + 1); t += 2; }
    if ((mask & 32) != 0) { dis_a = fa_fx_texel(t); dis_b = fa_fx_texel(t + 1); t += 2; }
    if ((mask & 64) != 0) { burn_a = fa_fx_texel(t); burn_b = fa_fx_texel(t + 1); burn_c = fa_fx_texel(t + 2); t += 3; }
    if ((mask & 128) != 0) { shad_a = fa_fx_texel(t); shad_b = fa_fx_texel(t + 1); t += 2; }

    bool inside = uv.x >= elo.x && uv.y >= elo.y && uv.x <= ehi.x && uv.y <= ehi.y;
    float alpha = inside ? c.a : 0.0;
    vec3 rgb = c.rgb;
    float a0 = fa_fx_a(p, elo, ehi);   // the silhouette of the picture itself: tint, lights and the effects below do not change it
    float fade = 1.0;                  // the outer effects fade out as the picture dissolves or burns away

    // The noise of dissolve and burn: texture pixels of the frame, in whole pixels (the same grain on every frame, and a Tilemap's
    // tiles do not repeat each other's pattern).
    float n = 0.0;
    if ((mask & 96) != 0) {
        vec2 pix = floor(abs(uv - lo) / upp) / max(h0.z, 0.5);
        n = fa_fx_noise2(pix + cell * 17.31);
    }
    if ((mask & 32) != 0) {   // dissolve: dead where the noise is below the threshold, an edge on the pixels just above it
        float w = dis_b.x;
        float thr = mix(-w, 1.0, dis_a.w);
        float alive = smoothstep(thr, thr + 0.02, n);
        float edge = (1.0 - smoothstep(thr + w, thr + w + 0.02, n)) * alive * dis_b.y;
        alpha *= alive;
        rgb = mix(rgb, scene_rgb(dis_a.rgb), edge);
        fade *= 1.0 - dis_a.w;
    }
    if ((mask & 64) != 0) {   // burn: a front across the frame along a direction, ragged by the noise
        vec2 dir = burn_c.yz;
        float s = dot(fr - 0.5, dir) / (abs(dir.x) + abs(dir.y) + 1e-4) + 0.5;
        float q = s + (n - 0.5) * 0.3;
        float w = burn_c.x;
        float front = mix(-0.15 - w, 1.15, burn_a.w);
        float alive = smoothstep(front, front + 0.02, q);
        float edge = (1.0 - smoothstep(front + w, front + w + 0.02, q)) * alive * burn_c.w;
        float charred = (1.0 - smoothstep(front + w, front + w + max(2.0 * w, 0.01), q)) * alive * burn_b.w *
                        smoothstep(0.0, 0.05, burn_a.w);
        alpha *= alive;
        rgb = mix(rgb, scene_rgb(burn_b.rgb), charred);
        rgb = mix(rgb, scene_rgb(burn_a.rgb), edge);
        fade *= 1.0 - burn_a.w;
    }
    if ((mask & 2) != 0) {    // inner outline: where a neighbour within the width is empty (or outside the frame)
        float m = fa_fx_ring(p, elo, ehi, upp, inner_b.x, true);
        rgb = mix(rgb, scene_rgb(inner_a.rgb), a0 * (1.0 - m) * inner_a.w);
    }
    if ((mask & 4) != 0) {    // hit flash: the colour towards the flash colour, the alpha kept
        rgb = mix(rgb, scene_rgb(flash_a.rgb), flash_a.w);
    }
    if ((mask & 8) != 0) {    // shine: a band across the frame along a direction, progress sweeps it from one side to the other
        vec2 dir = shine_b.zw;
        float s = dot(fr - 0.5, dir) / (abs(dir.x) + abs(dir.y) + 1e-4) + 0.5;
        float wd = max(shine_b.y, 1e-3);
        float centre = mix(-0.5 * wd, 1.0 + 0.5 * wd, shine_b.x);
        float band = 1.0 - smoothstep(0.0, 0.5 * wd, abs(s - centre));
        rgb = mix(rgb, scene_rgb(shine_a.rgb), band * shine_a.w);
    }

    // Under the picture, from the bottom: shadow, glow, outline. Premultiplied, each laid over what is below it.
    float k = color.a * fade;
    vec4 acc = vec4(0.0);
    if ((mask & 128) != 0) {
        vec2 o = shad_b.xy * upp;
        float soft = shad_b.z;
        float s = 2.0 * fa_fx_a(p - o, elo, ehi);
        for (int i = 0; i < 9; ++i) {
            if (i == 4) { continue; }
            s += fa_fx_a(p - o + fa_fx_dir(i, 99.0) * soft * upp, elo, ehi);
        }
        float cov = s / 10.0 * shad_a.w * k;
        acc = vec4(scene_rgb(shad_a.rgb) * cov, cov);
    }
    if ((mask & 16) != 0) {
        float cov = clamp(fa_fx_glow(p, elo, ehi, upp, glow_b.x) * glow_a.w, 0.0, 1.0) * k;
        acc = vec4(scene_rgb(glow_a.rgb) * cov, cov) + acc * (1.0 - cov);
    }
    if ((mask & 1) != 0) {
        float cov = fa_fx_ring(p, elo, ehi, upp, outl_b.x, false) * (1.0 - a0) * outl_a.w * k;
        acc = vec4(scene_rgb(outl_a.rgb) * cov, cov) + acc * (1.0 - cov);
    }
    acc = vec4(rgb * alpha, alpha) + acc * (1.0 - alpha);
    return vec4(acc.a > 1e-5 ? acc.rgb / acc.a : rgb, acc.a);
}
@end
