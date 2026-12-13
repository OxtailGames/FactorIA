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
//
// Three stages (docs/design/ARCHITECTURE_RENDERING_SPRITEFX.md): fa_fx_begin() decodes the row into the globals below and moves the
// place the picture is read at (fa_fx_p: glitch, wave, wobble, wind, pixelate) before the engine samples the texture; fa_fx_picture() is
// that sample, with the colour split, the palette swap and the hue shift (so the lights and a material's fragment() see the recoloured
// texture); fa_fx_apply() colours and draws around the finished colour. No loop has a constant bound: the rings and taps come from
// the row, so a compiler (fxc above all) keeps loops instead of unrolling a hundred texture reads into every sprite program.
//
// Time: the shader never sees the clock. The CPU reduces every rate x game time in double and packs the phase (a fraction of a cycle, or
// a step number modulo 1024) into the section of the effect, so the effects are as exact at ten hours as at the start.
//
// Text glyphs (mode 4): the texel at fa_fx_v is a pointer (first value negative) to the glyph's own frame in the atlas, to its noise cell
// and to its pass, and says how far back the shared row of the Text is; the effects then run on the glyph's box (so an outline never
// reads the neighbouring glyph) with the coverage in the red channel of the atlas as the alpha of a white picture. Pass 1 draws only the
// layers under the glyph and pass 2 only the glyph, so the outline of a letter never lies over the one before.
@block fa_fx_code
layout(binding=30) uniform texture2D fa_fx_tex;
layout(binding=11) uniform sampler fa_fx_smp;
@image_sample_type fa_fx_tex unfilterable_float
@sampler_type fa_fx_smp nonfiltering

vec4 fa_fx_texel(int t) {
    return texelFetch(sampler2D(fa_fx_tex, fa_fx_smp), ivec2(t & 1023, t >> 10), 0);
}

// The row of this fragment, decoded by fa_fx_begin() (the engine's main() calls it when fa_fx_v is above 0.5). fa_fx_p is the uv the picture
// is read at: uv itself when no effect moves it.
vec2 fa_fx_p;
int fa_fx_mask;
int fa_fx_pal_t;     // the first pair of the palette swap
vec2 fa_fx_lo, fa_fx_hi, fa_fx_upp, fa_fx_cell;
float fa_fx_grain;
int fa_fx_pass;       // a glyph: 0 all, 1 only the layers under the glyph (outline, glow, shadow), 2 only the glyph (sprite_fx.h, append_sprite_fx_glyph)
bool fa_fx_glyph;    // the quad is a Text glyph (mode 4): the picture is the coverage in the red channel of the glyph atlas, rgb white
vec2 fa_fx_ddx, fa_fx_ddy;   // the derivatives of the undistorted uv, taken by main() before any branch (the lit reads use them, see there)
vec4 fa_fx_outl_a, fa_fx_outl_b, fa_fx_inner_a, fa_fx_inner_b, fa_fx_flash_a, fa_fx_shine_a, fa_fx_shine_b, fa_fx_glow_a, fa_fx_glow_b;
vec4 fa_fx_dis_a, fa_fx_dis_b, fa_fx_burn_a, fa_fx_burn_b, fa_fx_burn_c, fa_fx_shad_a, fa_fx_shad_b;
vec4 fa_fx_glitch, fa_fx_split, fa_fx_wave, fa_fx_wob, fa_fx_pix, fa_fx_hue, fa_fx_pal_h, fa_fx_holo_a, fa_fx_holo_b;
vec4 fa_fx_grad_a, fa_fx_grad_b, fa_fx_wind;

// The alpha of the picture at uv `p`; 0 outside the frame.
float fa_fx_a(vec2 p, vec2 lo, vec2 hi) {
    vec4 t = textureLod(sampler2D(tex, smp), clamp(p, lo, hi), 0.0);
    float a = fa_fx_glyph ? t.r : t.a;
    return (p.x >= lo.x && p.y >= lo.y && p.x <= hi.x && p.y <= hi.y) ? a : 0.0;
}

// The 8 neighbours of a pixel: offset i of 0..8 without the middle one (i = 4). Diagonals are shortened to the circle once the ring is
// wider than a pixel and a half; up to that they are the square's corners, so a one pixel outline of pixel art has its 8 neighbours.
// The loops below count 0..7 and ask for `i + i / 4`.
vec2 fa_fx_dir(int i, float r) {
    vec2 d = vec2(float(i % 3 - 1), float(i / 3 - 1));
    if (d.x != 0.0 && d.y != 0.0 && r > 1.5) { d *= 0.70710678; }
    return d;
}

// The largest (or, with `lowest`, the smallest) alpha on `rings` rings up to `w` pixels from `p`. From a width of one pixel the first ring
// lies at exactly one pixel (the 8 neighbours: a ring on a pixel boundary would read half of two texels) and the others spread up to `w`.
float fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest) {
    float m = lowest ? 1.0 : 0.0;
    for (int k = 1; k <= rings; ++k) {
        float r = (w >= 1.0 && rings > 1) ? mix(1.0, w, float(k - 1) / float(rings - 1)) : w * float(k) / float(rings);
        for (int i = 0; i < 8; ++i) {
            float a = fa_fx_a(p + fa_fx_dir(i + i / 4, r) * r * upp, lo, hi);
            m = lowest ? min(m, a) : max(m, a);
        }
    }
    return m;
}

// How much picture lies within `radius` pixels of `p`: `rings` rings, the nearer ones weighing more. About 0.5 at a straight edge.
float fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings) {
    float s = 0.0;
    float fn = float(rings);
    for (int k = 1; k <= rings; ++k) {
        float r = radius * float(k) / fn;
        float wk = 1.0 - float(k - 1) / fn;
        for (int i = 0; i < 8; ++i) {
            s += wk * fa_fx_a(p + fa_fx_dir(i + i / 4, 99.0) * r * upp, lo, hi);
        }
    }
    return s / (4.0 * (fn + 1.0)) * 2.0;
}

float fa_fx_hash(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

// Two octaves of value noise, spread over 0..1: the same every frame, and practically the same on every machine.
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

// Decodes the row and moves the place the picture is read at. The row is read in the order of its bits (sprite_fx.h).
void fa_fx_begin() {
    int t = int(fa_fx_v + 0.5);
    vec4 h0 = fa_fx_texel(t);
    // A Text glyph does not point at the row but at a pointer texel (a negative first value: a mask is never negative) = (minus the distance
    // back to the shared row of its Text, cell x, cell y, 0), then its own frame in the atlas = (lo u, lo v, hi u, hi v).
    fa_fx_glyph = h0.x < -0.5;
    vec4 gframe = vec4(0.0);
    vec2 gcell = vec2(0.0);
    if (fa_fx_glyph) {
        gframe = fa_fx_texel(t + 1);
        gcell = h0.yz;
        fa_fx_pass = int(h0.w + 0.5);
        t += int(h0.x - 0.5);
        h0 = fa_fx_texel(t);
    }
    vec4 h1 = fa_fx_texel(t + 1);
    vec4 h2 = fa_fx_texel(t + 2);
    t += 3;
    int mask = int(h0.x + 0.5);
    fa_fx_mask = mask;
    fa_fx_grain = h0.z;
    fa_fx_upp = h2.xy;
    vec2 cell = gcell;
    vec2 lo = fa_fx_glyph ? gframe.xy : h1.xy;
    vec2 hi = fa_fx_glyph ? gframe.zw : h1.zw;
    if (h0.y > 0.5) {   // a tile grid: the cell of this pixel
        cell = floor((uv - h1.xy) / h1.zw + 1e-4);
        lo = h1.xy + cell * h1.zw;
        hi = lo + h2.zw;
    }
    fa_fx_cell = cell;
    fa_fx_p = uv;
    fa_fx_lo = lo;
    fa_fx_hi = hi;
    if ((mask & 1) != 0) { fa_fx_outl_a = fa_fx_texel(t); fa_fx_outl_b = fa_fx_texel(t + 1); t += 2; }
    if ((mask & 2) != 0) { fa_fx_inner_a = fa_fx_texel(t); fa_fx_inner_b = fa_fx_texel(t + 1); t += 2; }
    if ((mask & 4) != 0) { fa_fx_flash_a = fa_fx_texel(t); t += 1; }
    if ((mask & 8) != 0) { fa_fx_shine_a = fa_fx_texel(t); fa_fx_shine_b = fa_fx_texel(t + 1); t += 2; }
    if ((mask & 16) != 0) { fa_fx_glow_a = fa_fx_texel(t); fa_fx_glow_b = fa_fx_texel(t + 1); t += 2; }
    if ((mask & 32) != 0) { fa_fx_dis_a = fa_fx_texel(t); fa_fx_dis_b = fa_fx_texel(t + 1); t += 2; }
    if ((mask & 64) != 0) { fa_fx_burn_a = fa_fx_texel(t); fa_fx_burn_b = fa_fx_texel(t + 1); fa_fx_burn_c = fa_fx_texel(t + 2); t += 3; }
    if ((mask & 128) != 0) { fa_fx_shad_a = fa_fx_texel(t); fa_fx_shad_b = fa_fx_texel(t + 1); t += 2; }
    if ((mask & 256) != 0) { fa_fx_glitch = fa_fx_texel(t); t += 1; }
    if ((mask & 512) != 0) { fa_fx_split = fa_fx_texel(t); t += 1; }
    if ((mask & 1024) != 0) { fa_fx_wave = fa_fx_texel(t); t += 1; }
    if ((mask & 2048) != 0) { fa_fx_wob = fa_fx_texel(t); t += 1; }
    if ((mask & 4096) != 0) { fa_fx_pix = fa_fx_texel(t); t += 1; }
    if ((mask & 8192) != 0) { fa_fx_hue = fa_fx_texel(t); t += 1; }
    if ((mask & 16384) != 0) { fa_fx_pal_h = fa_fx_texel(t); fa_fx_pal_t = t + 1; t += 1 + 2 * int(fa_fx_pal_h.z + 0.5); }
    if ((mask & 32768) != 0) { fa_fx_holo_a = fa_fx_texel(t); fa_fx_holo_b = fa_fx_texel(t + 1); t += 2; }
    if ((mask & 65536) != 0) { fa_fx_grad_a = fa_fx_texel(t); fa_fx_grad_b = fa_fx_texel(t + 1); t += 2; }
    if ((mask & 131072) != 0) { fa_fx_wind = fa_fx_texel(t); t += 1; }

    // The effects that move the picture, in the uv space of the texture: wobble, wind, wave, glitch, then the pixelate (so a pixelated
    // picture stays made of blocks). A displacement `d` moves the picture towards +d: it is read at p - d.
    if ((mask & 138496) != 0) {   // glitch | wave | wobble | pixelate | wind (256 + 1024 + 2048 + 4096 + 131072)
        vec2 upp = fa_fx_upp;
        vec2 p = uv;
        vec2 fr = (uv - lo) / max(hi - lo, vec2(1e-6));
        // The clocks are phases the CPU reduced in double (sprite_fx.cpp): a float of the game time stops resolving a frame after hours.
        if ((mask & 2048) != 0) {   // wobble: squash and stretch about the middle of the frame, the area kept
            float sc = 1.0 + fa_fx_wob.x * sin(6.2831853 * fa_fx_wob.y);
            vec2 mid = 0.5 * (lo + hi);
            p = mid + (p - mid) * vec2(1.0 / sc, sc);
        }
        if ((mask & 131072) != 0) {   // wind: the bend grows with the square of the height over the base
            float hg = clamp(fa_fx_wind.w > 0.5 ? 1.0 - fr.y : fr.y, 0.0, 1.0);
            float sway = sin(6.2831853 * fa_fx_wind.y);
            p.x -= (fa_fx_wind.x * sway + fa_fx_wind.z) * hg * hg * upp.x;
        }
        if ((mask & 1024) != 0) {   // wave
            vec2 q = (p - lo) / upp;
            float k = 6.2831853 / max(fa_fx_wave.z, 1.0);
            float ph = 6.2831853 * fa_fx_wave.w;
            p += vec2(fa_fx_wave.x * sin(q.y * k + ph), fa_fx_wave.y * sin(q.x * k + ph)) * upp;
        }
        if ((mask & 256) != 0) {   // glitch: bands that jump, picked by a hash of the band and of the step of the clock
            float band = mod(floor((p.y - lo.y) / (upp.y * fa_fx_glitch.y)), 4096.0);
            float stp = fa_fx_glitch.w;
            float torn = fa_fx_hash(vec2(band, stp));
            float jump = fa_fx_hash(vec2(band + 37.0, stp + 11.0)) * 2.0 - 1.0;
            if (torn < fa_fx_glitch.x) { p.x += jump * fa_fx_glitch.z * upp.x; }
        }
        if ((mask & 4096) != 0) {   // pixelate: the middle texel of the block the pixel is in
            vec2 q = (p - lo) / upp;
            vec2 size = (hi - lo) / upp;
            vec2 mid = lo + (floor((floor(q / fa_fx_pix.x) + 0.5) * fa_fx_pix.x) + 0.5) * upp;
            bool within = q.x >= 0.0 && q.y >= 0.0 && q.x <= size.x && q.y <= size.y;
            p = within ? clamp(mid, lo + 0.5 * upp, hi - 0.5 * upp) : mid;
        }
        fa_fx_p = p;
    }
}

// tex_color at mip level 0: the effects branch per pixel, so no derivatives (the texture of a sprite has no mips anyway).
vec4 fa_fx_tex_color(vec2 p) {
    vec4 t = textureLod(sampler2D(tex, smp), p, 0.0);
    if (fa_fx_glyph) { return vec4(1.0, 1.0, 1.0, t.r); }   // a glyph: white, the coverage in the alpha; the vertex colour paints it
    return vec4(fa_tex_fix(t.rgb, xform.y), t.a);
}

// Is uv `p` inside the frame of the row (a hair wider: a pixel on its edge is inside)?
bool fa_fx_in(vec2 p) {
    vec2 e = fa_fx_upp * 0.01;
    return p.x >= fa_fx_lo.x - e.x && p.y >= fa_fx_lo.y - e.y && p.x <= fa_fx_hi.x + e.x && p.y <= fa_fx_hi.y + e.y;
}

// The palette swap and the hue shift of the row on a colour (scene space): the texture's for a sprite, the vertex colour for a glyph.
vec3 fa_fx_recolor(vec3 c) {
    int mask = fa_fx_mask;
    if ((mask & 16384) != 0) {   // palette swap: the colours are compared in sRGB, the pairs come from the row
        vec3 ts = xform.x > 0.5 ? fa_linear_to_srgb(max(c, vec3(0.0))) : c;
        float tol = fa_fx_pal_h.y;
        vec3 res = c;
        int n = int(fa_fx_pal_h.z + 0.5);
        for (int i = 0; i < n; ++i) {
            vec4 from = fa_fx_texel(fa_fx_pal_t + 2 * i);
            vec4 to = fa_fx_texel(fa_fx_pal_t + 2 * i + 1);
            float w = 1.0 - smoothstep(0.5 * tol, tol, distance(ts, from.rgb));
            res = mix(res, scene_rgb(to.rgb), w * to.a * fa_fx_pal_h.x);
        }
        c = res;
    }
    if ((mask & 8192) != 0) {   // hue shift: a turn about the grey axis (Rodrigues), which the turn of a saturated colour can push below 0
        vec3 k = vec3(0.57735027);
        c = max(c * fa_fx_hue.x + cross(k, c) * fa_fx_hue.y + k * (dot(k, c) * (1.0 - fa_fx_hue.x)), vec3(0.0));
    }
    return c;
}

// The picture of the sprite at fa_fx_p, in the scene's colour space, straight alpha, nothing outside the frame: the texture with the colour
// split, the palette swap and the hue shift of the row. The engine multiplies the vertex colour in and lights it.
vec4 fa_fx_picture() {
    vec2 p = fa_fx_p;
    int mask = fa_fx_mask;
    vec4 t = fa_fx_tex_color(p);
    if (!fa_fx_in(p)) { t.a = 0.0; }
    if ((mask & 512) != 0) {   // colour split: red and blue read from the two sides, each channel premultiplied by its own alpha
        vec2 d = fa_fx_split.xy * fa_fx_upp;
        vec4 tr = fa_fx_tex_color(p - d);
        vec4 tb = fa_fx_tex_color(p + d);
        if (!fa_fx_in(p - d)) { tr.a = 0.0; }
        if (!fa_fx_in(p + d)) { tb.a = 0.0; }
        float a = max(t.a, max(tr.a, tb.a));
        vec3 pm = vec3(tr.r * tr.a, t.g * t.a, tb.b * tb.a);
        t = vec4(a > 1e-5 ? pm / a : t.rgb, a);
    }
    if (!fa_fx_glyph) { t.rgb = fa_fx_recolor(t.rgb); }   // a glyph is white: main() recolours its vertex colour instead
    return t;
}

// What the engine samples for the main picture of a quad that may have a row.
vec4 fa_fx_color() {
    return fa_fx_v > 0.5 ? fa_fx_picture() : tex_color(uv);
}

// `c`: what the sprite draws here (straight alpha), the effects of its row applied.
vec4 fa_fx_apply(vec4 c) {
    int mask = fa_fx_mask;
    vec2 upp = fa_fx_upp;
    vec2 lo = fa_fx_lo;
    vec2 hi = fa_fx_hi;
    vec2 p = fa_fx_p;
    vec2 fr = (p - lo) / max(hi - lo, vec2(1e-6));   // 0..1 across the frame (in the picture's own axes)
    vec2 elo = lo - upp * 0.01;                       // the frame, a hair wider: a pixel on its edge is inside
    vec2 ehi = hi + upp * 0.01;

    bool inside = p.x >= elo.x && p.y >= elo.y && p.x <= ehi.x && p.y <= ehi.y;
    if (!inside && (mask & 512) != 0) {   // the fringes of a colour split lie where only a shifted copy of a channel is in the frame
        vec2 d = fa_fx_split.xy * upp;
        inside = fa_fx_in(p - d) || fa_fx_in(p + d);
    }
    float alpha = inside ? c.a : 0.0;
    vec3 rgb = c.rgb;
    float a0 = fa_fx_a(p, elo, ehi);   // the silhouette of the picture itself: tint, lights and the effects below do not change it
    float fade = 1.0;                  // the outer effects fade out as the picture dissolves or burns away

    // The noise of dissolve and burn: texture pixels of the frame, in whole pixels (the same grain on every frame, and a Tilemap's
    // tiles do not repeat each other's pattern).
    float n = 0.0;
    if ((mask & 96) != 0) {
        vec2 pix = floor(abs(p - lo) / upp) / max(fa_fx_grain, 0.5);
        n = fa_fx_noise2(pix + fa_fx_cell * 17.31);
    }
    if ((mask & 32) != 0) {   // dissolve: dead where the noise is below the threshold, an edge on the pixels just above it
        // The threshold starts a hair below -w, so that the noise 0 (a few pixels in a hundred) is not an edge at amount 0.001.
        float w = fa_fx_dis_b.x;
        float thr = mix(-(w + 0.04), 1.0, fa_fx_dis_a.w);
        float alive = smoothstep(thr, thr + 0.02, n);
        float edge = (1.0 - smoothstep(thr + w, thr + w + 0.02, n)) * alive * fa_fx_dis_b.y;
        alpha *= alive;
        rgb = mix(rgb, scene_rgb(fa_fx_dis_a.rgb), edge);
        fade *= 1.0 - fa_fx_dis_a.w;
    }
    if ((mask & 64) != 0) {   // burn: a front across the frame along a direction, ragged by the noise
        vec2 dir = fa_fx_burn_c.yz;
        float s = dot(fr - 0.5, dir) / (abs(dir.x) + abs(dir.y) + 1e-4) + 0.5;
        float q = s + (n - 0.5) * 0.3;
        float w = fa_fx_burn_c.x;
        float front = mix(-0.15 - w, 1.15, fa_fx_burn_a.w);
        float alive = smoothstep(front, front + 0.02, q);
        float edge = (1.0 - smoothstep(front + w, front + w + 0.02, q)) * alive * fa_fx_burn_c.w;
        float charred = (1.0 - smoothstep(front + w, front + w + max(2.0 * w, 0.01), q)) * alive * fa_fx_burn_b.w *
                        smoothstep(0.0, 0.05, fa_fx_burn_a.w);
        alpha *= alive;
        rgb = mix(rgb, scene_rgb(fa_fx_burn_b.rgb), charred);
        rgb = mix(rgb, scene_rgb(fa_fx_burn_a.rgb), edge);
        fade *= 1.0 - fa_fx_burn_a.w;
    }
    if (fa_fx_pass != 1) {   // the layers-under pass draws no glyph: its colour effects would only be thrown away
        if ((mask & 65536) != 0) {   // gradient fill: the colour towards a ramp from A to B along a direction
            vec2 dir = vec2(cos(fa_fx_grad_b.w), sin(fa_fx_grad_b.w));
            float s = clamp(dot(fr - 0.5, dir) / (abs(dir.x) + abs(dir.y) + 1e-4) + 0.5, 0.0, 1.0);
            rgb = mix(rgb, scene_rgb(mix(fa_fx_grad_a.rgb, fa_fx_grad_b.rgb, s)), fa_fx_grad_a.w);
        }
        if ((mask & 32768) != 0) {   // hologram: a tinted projection with scanlines (the second half of each line is dark) and a flicker
            float lum = dot(rgb, vec3(0.299, 0.587, 0.114));
            float ln = fract((p.y - lo.y) / (upp.y * fa_fx_holo_b.x) + fa_fx_holo_b.z);   // z: the scroll's phase, reduced on the CPU
            float dark = step(0.5, ln);
            float fl = 1.0 - fa_fx_holo_b.y * fa_fx_hash(vec2(fa_fx_holo_b.w, 7.0));       // w: the step of the flicker clock (24 a second)
            vec3 hc = scene_rgb(fa_fx_holo_a.rgb) * (0.25 + 1.1 * lum) * (1.0 - 0.45 * dark) * fl;
            rgb = mix(rgb, hc, fa_fx_holo_a.w);
            alpha *= mix(1.0, 0.9 - 0.4 * dark, fa_fx_holo_a.w);
        }
        if ((mask & 2) != 0) {    // inner outline: where a neighbour within the width is empty (or outside the frame)
            float m = fa_fx_ring(p, elo, ehi, upp, fa_fx_inner_b.x, int(fa_fx_inner_b.y + 0.5), true);
            rgb = mix(rgb, scene_rgb(fa_fx_inner_a.rgb), a0 * (1.0 - m) * fa_fx_inner_a.w);
        }
        if ((mask & 4) != 0) {    // hit flash: the colour towards the flash colour, the alpha kept
            rgb = mix(rgb, scene_rgb(fa_fx_flash_a.rgb), fa_fx_flash_a.w);
        }
        if ((mask & 8) != 0) {    // shine: a band across the frame along a direction, progress sweeps it from one side to the other
            vec2 dir = fa_fx_shine_b.zw;
            float s = dot(fr - 0.5, dir) / (abs(dir.x) + abs(dir.y) + 1e-4) + 0.5;
            float wd = max(fa_fx_shine_b.y, 1e-3);
            float centre = mix(-0.5 * wd, 1.0 + 0.5 * wd, fa_fx_shine_b.x);
            float band = 1.0 - smoothstep(0.0, 0.5 * wd, abs(s - centre));
            rgb = mix(rgb, scene_rgb(fa_fx_shine_a.rgb), band * fa_fx_shine_a.w);
        }
    }

    // Under the picture, from the bottom: shadow, glow, outline. Premultiplied, each laid over what is below it.
    vec4 acc = vec4(0.0);
    if (fa_fx_pass != 2) {   // the glyph's own pass has no under layers: skip their taps
        float k = color.a * fade;
        if ((mask & 128) != 0) {
            vec2 o = fa_fx_shad_b.xy * upp;
            float soft = fa_fx_shad_b.z;
            int taps = int(fa_fx_shad_b.w + 0.5);
            float s = 2.0 * fa_fx_a(p - o, elo, ehi);
            for (int i = 0; i < taps; ++i) {
                s += fa_fx_a(p - o + fa_fx_dir(i + i / 4, 99.0) * soft * upp, elo, ehi);
            }
            float cov = s / (2.0 + float(taps)) * fa_fx_shad_a.w * k;
            acc = vec4(scene_rgb(fa_fx_shad_a.rgb) * cov, cov);
        }
        if ((mask & 16) != 0) {
            float cov = clamp(fa_fx_glow(p, elo, ehi, upp, fa_fx_glow_b.x, int(fa_fx_glow_b.y + 0.5)) * fa_fx_glow_a.w, 0.0, 1.0) * k;
            acc = vec4(scene_rgb(fa_fx_glow_a.rgb) * cov, cov) + acc * (1.0 - cov);
        }
        if ((mask & 1) != 0) {
            float cov = fa_fx_ring(p, elo, ehi, upp, fa_fx_outl_b.x, int(fa_fx_outl_b.y + 0.5), false) * (1.0 - a0) * fa_fx_outl_a.w * k;
            acc = vec4(scene_rgb(fa_fx_outl_a.rgb) * cov, cov) + acc * (1.0 - cov);
        }
    }
    if (fa_fx_pass == 1) { alpha = 0.0; }   // the under layers' pass draws no glyph: the next pass lays it over them
    acc = vec4(rgb * alpha, alpha) + acc * (1.0 - alpha);
    return vec4(acc.a > 1e-5 ? acc.rgb / acc.a : rgb, acc.a);
}
@end
