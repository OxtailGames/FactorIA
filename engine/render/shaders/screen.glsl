// FactorIA display screens (render.screen, docs/rendering/RENDERING_SCREENS.md): the last pass of the frame. One full-screen triangle reads the
// finished picture (the game, the HUD and the UI included) and writes the picture a CRT, an LCD, a composite video signal or a VHS tape would show.
// The colour filter (PostProcess.colorFilter) runs at the end of this same shader, so it works on what the screen shows.
//
//   mode 1  crt        scanlines, phosphor mask, curvature, bloom, vignette
//   mode 2  lcd        pixel grid, backlight tint
//   mode 3  composite  chroma bleed, luma/chroma crosstalk (dot crawl), colour fringing (NTSC or PAL)
//   mode 4  vhs        tracking bands, tape noise, chroma shift, line wobble
//   mode 5  text       the cells of a grid of glyphs of a font, picked by the brightness (and the edges) of the picture under each cell (mode 8 makes it)
//   mode 8  cells      not a screen: the picture reduced to one texel per cell of the text screen (the mean display colour of the cell)
//   mode 9  history    not a screen: the picture of the last frame blended into this one (CRT persistence, LCD ghosting), 1:1 with the source
//
// The pattern follows a grid (`g.xy` cells across the image, the first whole cell at `s.xy`): the texels of a low-resolution picture, else a few output pixels. The phosphor
// mask and the LCD gaps are measured in output pixels. Every random number comes from an integer hash of the cell and the frame counter, so a
// frame is the same on every machine. Precision: sokol-shdc qualifies every float of the GLSL ES 3.00 source it makes highp (the scan test of
// screen_tests.cpp reads it); the pixel and cell coordinates here reach thousands, which fp16 cannot tell apart. The source holds linear light (a linear scene that no final pass converted) or display values (a.y).
@module screen

@vs vs
layout(binding=0) uniform screen_vs_params {
    vec4 flip;      // x = 1 when render targets have their origin at the bottom (OpenGL), 0 otherwise
};
layout(location=0) in vec2 pos;
out vec2 uv;
void main() {
    gl_Position = vec4(pos, 0.0, 1.0);
    float v_top_down = 0.5 - pos.y * 0.5;
    float v_bottom_up = 0.5 + pos.y * 0.5;
    uv = vec2(pos.x * 0.5 + 0.5, mix(v_top_down, v_bottom_up, flip.x));
}
@end

@fs fs
layout(binding=0) uniform texture2D tex;     // the finished picture (mode 9: the picture of this frame)
layout(binding=1) uniform texture2D hist;    // mode 9: the picture of the last frame; the other modes do not read it
layout(binding=2) uniform texture2D cells;   // mode 5: one texel per cell, the mean colour of the picture under it (mode 8's output)
layout(binding=3) uniform texture2D atlas;   // mode 5: the glyphs of the text screen, coverage in r, `perRow` glyphs across
layout(binding=4) uniform texture2D pal;     // mode 5 with palette colours: the nearest-colour table of the palette (post.glsl apply_palette)
layout(binding=0) uniform sampler smp;       // bilinear, clamp to edge
layout(binding=1) uniform screen_params {
    vec4 a;     // x mode, y 1 when the source holds linear light, z colour filter (0 none .. 5 tritanopia), w 1 when targets are stored bottom-up (OpenGL)
    vec4 g;     // x y cells of the pattern grid across the picture, z w output size in pixels
    vec4 r;     // the picture's rectangle in the output (top-down, 0..1): x y w h; w = 0: no picture, only bars
    vec4 s;     // x y where the grid starts, in cells (0 unless the low-resolution picture sits inside a bigger image), z frame counter (modulo 65536),
                // w 1: reads snap to the centre of a grid row / cell
    vec4 m0;    // text: x the glyphs of the charset, y 1 when edges are drawn, z the edge threshold. crt: scanlines, maskStrength, curvature, bloom. lcd: gridStrength. composite: artefacts, pal. vhs: tracking, noise, chromaShift, wobble.
                // history: persistence, kind (0 max with the decayed last picture, 1 mix), 1 when the last picture exists
    vec4 m1;    // crt: vignette, mask (0 none, 1 aperture, 2 slot, 3 shadow). lcd: the cell size in output pixels.
                      // text and cells: x y the cell size in output pixels, z w the cells across and down
    vec4 m2;    // lcd: tint. text: the colour of the glyphs of "mono" colours, w the brightness of a cell's own colour behind a glyph (0 = black)
    vec4 m3;    // text: x y the palette's cells per channel and slices across, z colours (0 cell, 1 mono, 2 palette), w glyphs across the atlas
};
in vec2 uv;
out vec4 frag_color;

vec3 to_linear(vec3 c) {
    return mix(pow(max((c + 0.055) / 1.055, vec3(0.0)), vec3(2.4)), c / 12.92, vec3(lessThanEqual(c, vec3(0.04045))));
}
vec3 to_srgb(vec3 c) {
    c = clamp(c, 0.0, 1.0);
    return mix(1.055 * pow(max(c, vec3(0.0)), vec3(1.0 / 2.4)) - 0.055, c * 12.92, vec3(lessThanEqual(c, vec3(0.0031308))));
}

// The picture at a top-down uv, clamped to white: as linear light and as display values.
vec3 raw_at(vec2 t) {
    vec2 q = vec2(t.x, a.w > 0.5 ? 1.0 - t.y : t.y);
    return clamp(textureLod(sampler2D(tex, smp), q, 0.0).rgb, 0.0, 1.0);
}
vec3 lin_at(vec2 t) {
    vec3 c = raw_at(t);
    return a.y > 0.5 ? c : to_linear(c);
}
vec3 enc_at(vec2 t) {
    vec3 c = raw_at(t);
    return a.y > 0.5 ? to_srgb(c) : c;
}

uint pcg(uint v) {
    uint st = v * 747796405u + 2891336453u;
    uint wd = ((st >> ((st >> 28u) + 4u)) ^ st) * 277803737u;
    return (wd >> 22u) ^ wd;
}
// A number in [0, 1) from two cell numbers: the same on every machine.
float hash01(uint x, uint y) {
    uint h = pcg(x + pcg(y));
    return float(h >> 8u) * (1.0 / 16777216.0);
}

// ---- CRT ----
vec3 crt(vec2 t, vec2 q, vec2 td) {
    float scan = m0.x;
    float mstr = m0.y;
    float bloomAmt = m0.w;
    float vig = m1.x;
    int mask = int(m1.y + 0.5);
    vec2 p = t * g.xy - s.xy;
    float row = floor(p.y);
    float fy = p.y - row;
    vec2 tc = vec2(t.x, s.w > 0.5 ? (row + 0.5 + s.y) / g.y : t.y);
    vec3 c = lin_at(tc);
    if (bloomAmt > 0.0) {
        vec2 st = 1.5 / g.xy;
        vec3 glow = lin_at(tc + vec2(st.x, 0.0)) + lin_at(tc - vec2(st.x, 0.0)) + lin_at(tc + vec2(0.0, st.y)) + lin_at(tc - vec2(0.0, st.y));
        glow += 0.7 * (lin_at(tc + st) + lin_at(tc - st) + lin_at(tc + vec2(st.x, -st.y)) + lin_at(tc + vec2(-st.x, st.y)));
        glow *= 1.0 / 6.8;
        c = 1.0 - (1.0 - c) * (1.0 - bloomAmt * glow * glow * 2.0);
    }
    // The beam is a gaussian across the row of the grid: a bright pixel has a fatter beam, so the gap between two lines closes.
    float lum = max(c.r, max(c.g, c.b));
    float sigma = 0.30 * (0.7 + 0.6 * lum);
    float dy = fy - 0.5;
    float beam = 1.0 - scan * (1.0 - exp(-(dy * dy) / (2.0 * sigma * sigma)));
    c *= beam * (1.0 + 0.25 * scan);
    if (mask > 0) {
        vec2 op = floor(vec2(td.x * g.z, td.y * g.w));
        float i = mod(op.x, 3.0);
        if (mask == 3) i = mod(op.x + 2.0 * mod(op.y, 2.0), 3.0);
        vec3 tri = vec3(float(i < 0.5), float(abs(i - 1.0) < 0.5), float(i > 1.5));
        vec3 m = 1.0 - mstr * (1.0 - tri);
        if (mask == 2) {
            float rr = mod(op.y + 2.0 * mod(floor(op.x / 3.0), 2.0), 4.0);
            m *= 1.0 - mstr * 0.7 * float(rr < 0.5);
        }
        c *= m / (1.0 - 0.6667 * mstr);
    }
    c *= 1.0 - vig * smoothstep(0.3, 2.0, dot(q, q));
    return to_srgb(c);
}

// ---- LCD ----
vec3 lcd(vec2 t) {
    vec2 p = t * g.xy - s.xy;
    vec2 cell = p - floor(p);
    vec2 tc = s.w > 0.5 ? (floor(p) + 0.5 + s.xy) / g.xy : t;
    vec3 c = lin_at(tc);
    // One output pixel of every cell (its top and left side) is the gap between two pixels.
    float gap = 1.0 / max(m1.x, 1.0);
    vec2 e = 1.0 - smoothstep(vec2(gap * 0.6), vec2(gap), cell);
    c *= 1.0 - m0.x * max(e.x, e.y);
    c = m2.rgb * (0.01 + 0.99 * c);  // a little backlight leaks through a black pixel
    return to_srgb(c);
}

// ---- composite and VHS: the picture as luma and chroma (NTSC: YIQ, PAL: YUV) ----
vec3 to_lc(vec3 c, bool pal) {
    float y = dot(c, vec3(0.299, 0.587, 0.114));
    if (pal) return vec3(y, 0.492 * (c.b - y), 0.877 * (c.r - y));
    return vec3(y, dot(c, vec3(0.596, -0.274, -0.322)), dot(c, vec3(0.211, -0.523, 0.312)));
}
vec3 from_lc(vec3 l, bool pal) {
    if (pal) {
        float r = l.x + l.z / 0.877;
        float b = l.x + l.y / 0.492;
        return vec3(r, (l.x - 0.299 * r - 0.114 * b) / 0.587, b);
    }
    return vec3(l.x + 0.956 * l.y + 0.621 * l.z, l.x - 0.272 * l.y - 0.647 * l.z, l.x - 1.106 * l.y + 1.703 * l.z);
}
// The chroma of the line at `tc`, low-passed along it (the colour of a video signal has a fraction of the luma's bandwidth): 7 triangular taps
// `spread` apart, the middle one `shift` taps behind the luma.
vec2 chroma_at(vec2 tc, float spread, float shift, bool pal) {
    vec2 ch = vec2(0.0);
    float wsum = 0.0;
    for (int i = -3; i <= 3; ++i) {
        float w = 4.0 - abs(float(i));
        ch += to_lc(enc_at(vec2(tc.x + (float(i) - shift) * spread, tc.y)), pal).yz * w;
        wsum += w;
    }
    return ch / wsum;
}

vec3 composite(vec2 t) {
    float art = m0.x;
    bool pal = m0.y > 0.5;
    vec2 px = 1.0 / g.xy;
    float line = floor(t.y * g.y - s.y);
    vec2 tc = vec2(t.x, s.w > 0.5 ? (line + 0.5 + s.y) / g.y : t.y);
    float yC = to_lc(enc_at(tc), pal).x;
    float yL = to_lc(enc_at(vec2(tc.x - px.x, tc.y)), pal).x;
    float yR = to_lc(enc_at(vec2(tc.x + px.x, tc.y)), pal).x;
    float yl = mix(yC, 0.25 * yL + 0.5 * yC + 0.25 * yR, art);
    float spread = px.x * (0.6 + 1.4 * art);
    vec2 ch = chroma_at(tc, spread, 0.7 * art, pal);
    // PAL averages the colour of two lines (the delay line): the hue errors and most of the crawl cancel.
    if (pal) ch = 0.5 * (ch + chroma_at(vec2(tc.x, tc.y - px.y), spread, 0.7 * art, pal));
    // Dot crawl: the luma edges leak into the colour carrier. Its phase moves by half a cycle per pixel and per line, and, in NTSC, per frame.
    float ph = 3.14159265 * (0.5 * floor(t.x * g.x - s.x) + line + (pal ? 0.0 : s.z));
    ch += art * (pal ? 0.12 : 0.5) * (yR - yL) * vec2(cos(ph), sin(ph));
    return clamp(from_lc(vec3(yl, ch), pal), 0.0, 1.0);
}

vec3 vhs(vec2 t) {
    float track = m0.x;
    float noiseAmt = m0.y;
    float cshift = m0.z;
    float wob = m0.w;
    uint fr = uint(s.z);
    vec2 px = 1.0 / g.xy;
    float line = floor(t.y * g.y - s.y);
    uint ln = uint(max(line, 0.0));
    // The line's horizontal jitter, and the slow wave of the tape.
    float off = wob * (0.006 * (hash01(ln, fr) - 0.5) + 0.004 * sin(t.y * 30.0 + s.z * 0.21));
    // A tracking band rolls up the picture; the last lines (the head switch) tear sideways.
    float d = t.y - fract(0.85 - s.z * 0.004);
    d -= floor(d + 0.5);
    float band = track * (1.0 - smoothstep(0.0, 0.07, abs(d)));
    off += band * 0.03 * (hash01(ln, fr + 7u) - 0.3);
    off += track * smoothstep(0.96, 1.0, t.y) * 0.05 * (hash01(ln, fr + 11u) - 0.4);
    vec2 tc = vec2(t.x + off, s.w > 0.5 ? (line + 0.5 + s.y) / g.y : t.y);
    vec3 l = to_lc(enc_at(tc), false);
    // The colour is smeared and displaced; the luma gets a little softer in the band.
    vec2 ch = chroma_at(tc, px.x * (1.0 + 2.0 * cshift), 0.0, false);
    vec2 shifted = chroma_at(vec2(tc.x - cshift * 0.012, tc.y), px.x * (1.0 + 2.0 * cshift), 0.0, false);
    ch = mix(ch, shifted, cshift);
    float yl = mix(l.x, 0.5 * (to_lc(enc_at(vec2(tc.x - px.x, tc.y)), false).x + to_lc(enc_at(vec2(tc.x + px.x, tc.y)), false).x), band);
    float n = hash01(uint(max(floor(t.x * g.x - s.x), 0.0)) + 4099u * ln, fr);
    yl += noiseAmt * (n - 0.5) * 0.3 * (1.0 + 2.5 * band);
    // Bright dashes in the band (tape dropouts).
    yl += band * noiseAmt * 0.8 * float(hash01(ln, fr + 3u) > 0.93);
    ch *= 1.0 - 0.3 * noiseAmt * band;
    return clamp(from_lc(vec3(yl, ch), false), 0.0, 1.0);
}

// ---- text screen: mode 8 reduces the picture to one texel per cell, mode 5 draws a glyph of the atlas for each cell (screen.cpp has the same maths) ----
// The mean display colour of the cell `cell` (8 x 8 taps spread over it, the ones past the image left out; the bars around a picture that is not
// placed yet count as black).
vec3 cell_mean(vec2 cell) {
    vec3 sum = vec3(0.0);
    float wsum = 0.0;
    for (int j = 0; j < 8; ++j) {
        for (int i = 0; i < 8; ++i) {
            vec2 px = (cell + (vec2(float(i), float(j)) + 0.5) * 0.125) * m1.xy;
            vec2 ti = px / g.zw;
            if (ti.x < 1.0 && ti.y < 1.0) {
                vec2 sp = r.w > 0.0 ? (ti - r.xy) / r.zw : ti;
                if (sp.x >= 0.0 && sp.y >= 0.0 && sp.x < 1.0 && sp.y < 1.0) sum += enc_at(sp);
                wsum += 1.0;
            }
        }
    }
    return wsum > 0.0 ? sum / wsum : vec3(0.0);
}

// The colour of a cell of the cells image (cells past its edge repeat the edge's).
vec3 cell_rgb(ivec2 c) {
    ivec2 n = ivec2(m1.zw + 0.5);
    c = clamp(c, ivec2(0), n - ivec2(1));
    if (a.w > 0.5) c.y = n.y - 1 - c.y;
    return texelFetch(sampler2D(cells, smp), c, 0).rgb;
}
float cell_luma(ivec2 c) {
    return dot(cell_rgb(c), vec3(0.2126, 0.7152, 0.0722));
}

vec3 text_screen(vec2 td) {
    vec2 pix = floor(td * g.zw);
    vec2 cp = m1.xy;
    vec2 cell = floor(pix / cp);
    ivec2 c0 = ivec2(cell);
    ivec2 loc = ivec2(clamp(pix - cell * cp, vec2(0.0), cp - 1.0));
    int count = int(m0.x + 0.5);
    vec3 cc = cell_rgb(c0);
    float l4 = dot(cc, vec3(0.2126, 0.7152, 0.0722));
    int slot = count > 1 ? min(int(clamp(l4, 0.0, 1.0) * float(count)), count - 1) : 0;
    if (m0.y > 0.5) {
        float l0 = cell_luma(c0 + ivec2(-1, -1));
        float l1 = cell_luma(c0 + ivec2(0, -1));
        float l2 = cell_luma(c0 + ivec2(1, -1));
        float l3 = cell_luma(c0 + ivec2(-1, 0));
        float l5 = cell_luma(c0 + ivec2(1, 0));
        float l6 = cell_luma(c0 + ivec2(-1, 1));
        float l7 = cell_luma(c0 + ivec2(0, 1));
        float l8 = cell_luma(c0 + ivec2(1, 1));
        float gx = ((l2 + 2.0 * l5 + l8) - (l0 + 2.0 * l3 + l6)) * 0.25;
        float gy = ((l6 + 2.0 * l7 + l8) - (l0 + 2.0 * l1 + l2)) * 0.25;
        if (sqrt(gx * gx + gy * gy) >= m0.z) {
            float ax = abs(gx);
            float ay = abs(gy);
            int e = 3;
            if (ay < 0.41421356 * ax) e = 0;
            else if (ax < 0.41421356 * ay) e = 2;
            else if (gx * gy > 0.0) e = 1;
            slot = count + e;
        }
    }
    int perRow = int(m3.w + 0.5);
    ivec2 at = ivec2(slot % perRow, slot / perRow) * ivec2(m1.xy) + loc;
    float cover = texelFetch(sampler2D(atlas, smp), at, 0).r;
    vec3 fg = cc;
    if (m3.z > 1.5) {
        int size = int(m3.x + 0.5);
        int cols = int(m3.y + 0.5);
        ivec3 gi = ivec3(floor(clamp(cc, 0.0, 1.0) * float(size - 1) + 0.5));
        fg = texelFetch(sampler2D(pal, smp), ivec2(gi.b % cols, gi.b / cols) * size + gi.rg, 0).rgb;
    } else if (m3.z > 0.5) {
        fg = m2.rgb;
    }
    return mix(cc * m2.w, fg, cover);
}

// The accessibility colour filter (colorfilter.glsl: the same modes, the same numbers) on display values.
vec3 color_filter(vec3 c, int mode) {
    c = clamp(c, 0.0, 1.0);
    vec3 o = c;
    if (mode == 1) {
        float y = dot(to_linear(c), vec3(0.2126, 0.7152, 0.0722));
        o = to_srgb(vec3(y));
    } else if (mode == 2) {
        o = clamp((c - 0.5) * 1.8 + 0.5, 0.0, 1.0);
    } else if (mode >= 3) {
        vec3 l = to_linear(c);
        mat3 m;
        if (mode == 3) {
            m = mat3(vec3(0.152286, 0.114503, -0.003882), vec3(1.052583, 0.786281, -0.048116), vec3(-0.204868, 0.099216, 1.051998));
        } else if (mode == 4) {
            m = mat3(vec3(0.367322, 0.280085, -0.011820), vec3(0.860646, 0.672501, 0.042940), vec3(-0.227968, 0.047413, 0.968881));
        } else {
            m = mat3(vec3(1.255528, -0.078411, 0.004733), vec3(-0.076749, 0.930809, 0.691367), vec3(-0.178779, 0.147602, 0.303900));
        }
        vec3 err = l - m * l;
        vec3 add = mode == 5 ? vec3(err.r + 0.7 * err.b, err.g + 0.7 * err.b, 0.0)
                             : vec3(0.0, 0.7 * err.r + err.g, 0.7 * err.r + err.b);
        o = to_srgb(l + add);
    }
    return o;
}

void main() {
    int mode = int(a.x + 0.5);
    if (mode == 9) {
        // The same texel of both pictures (the images have the same size): a plain blend, in the format of the source.
        vec4 now = textureLod(sampler2D(tex, smp), uv, 0.0);
        vec4 old = textureLod(sampler2D(hist, smp), uv, 0.0);
        float p = m0.z > 0.5 ? m0.x : 0.0;
        vec3 outc = m0.y > 0.5 ? mix(now.rgb, old.rgb, p) : max(now.rgb, old.rgb * p);
        frag_color = vec4(outc, now.a);
        return;
    }
    vec2 td = vec2(uv.x, a.w > 0.5 ? 1.0 - uv.y : uv.y);
    if (mode == 8) {
        // One texel of the cells image: the cell it stands for, counted from the top (uv is the texture coordinate of the image itself).
        frag_color = vec4(cell_mean(floor(td * m1.zw)), 1.0);
        return;
    }
    if (mode == 5) {
        vec3 tc = text_screen(td);
        int tf = int(a.z + 0.5);
        if (tf != 0) tc = color_filter(tc, tf);
        frag_color = vec4(tc, 1.0);
        return;
    }
    vec2 loc = r.w > 0.0 ? (td - r.xy) / r.zw : vec2(2.0);
    vec2 q = loc * 2.0 - 1.0;
    vec2 qs = q;
    if (mode == 1) qs = q * (1.0 + m0.z * 0.25 * q.yx * q.yx);  // the bulge of the tube: black outside it (the pointer is not bent)
    // How far inside the picture this pixel is, in output pixels: an edge of one pixel instead of a staircase.
    float inside = min((1.0 - abs(qs.x)) * 0.5 * r.z * g.z, (1.0 - abs(qs.y)) * 0.5 * r.w * g.w) + 0.5;
    vec3 col = vec3(0.0);
    if (inside > 0.0) {
        vec2 t = qs * 0.5 + 0.5;
        if (mode == 1) col = crt(t, q, td);
        else if (mode == 2) col = lcd(t);
        else if (mode == 3) col = composite(t);
        else col = vhs(t);
        col *= clamp(inside, 0.0, 1.0);
    }
    int filt = int(a.z + 0.5);
    if (filt != 0) col = color_filter(col, filt);
    frag_color = vec4(col, 1.0);
}
@end

@program screen vs fs
