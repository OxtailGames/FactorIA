// The debug view of the depth and normal prepass (Renderer::set_debug_view): draws what the prepass holds as a picture, over the game
// image of the frame. One full-screen triangle that reads the prepass image (mesh_common.glsl, prepass_fs: r = linear view depth in world
// units, gb = octahedral view-space normal, a = 1 where an opaque mesh was drawn) and writes
//   mode 1 (depth)    grey = 10 / (10 + depth): white next to the camera, darker the farther; black where nothing was drawn
//   mode 2 (normals)  the view-space normal as a colour, rgb = n * 0.5 + 0.5 (x right, y up, z toward the camera); black where nothing was drawn
//   mode 3 (motion)   reads the velocity image instead (M76, RG16F, rg = uvPrev - uvCurr, 1024 where no object wrote): the direction of the
//                     motion as a hue, its length as the brightness (black = still, full colour from 2.5% of the image per frame), mid grey
//                     where no object wrote a vector
//   mode 4 (raw)      TEST-ONLY (RendererTestAccess::read_velocity, renderer_draw.cpp kPrepassViewRaw): the velocity as floats, rg = the vector as it
//                     is, into an RGBA16F image a test reads back; no game or tool draws it
//   mode 5 (albedo)   reads the thin G-buffer's albedo image (M79-P0c, RGBA8, a = 1 where a mesh was drawn): its rgb; black where nothing was drawn
//   mode 6 (material) reads the G-buffer's material image: red = the roughness, green = the metalness; black where nothing was drawn
//   mode 7 (raw)      TEST-ONLY (RendererTestAccess::read_gbuffer): the four channels of a G-buffer image as they are, into an RGBA16F image
//   mode 8 (overdraw) M88: reads the image of counts of renderer_draw.cpp (debug_view_pass) (r = the count times its unit; mode.y = 1 / the unit):
//                     a heat map on log2 of the count, dark blue 1, green 2, yellow 4, red 8 and more; black where nothing was drawn
//   mode 9 (cost)     the same image filled with the cost of each fragment: dark blue 1, green 4, yellow 16, red 64 and more
//   mode 10 (uv)      the texel density image (r = texels per screen pixel, g = 1 where the mesh has no texture coordinates, b = 1 where it
//                     has no texture, a = 1 where a mesh was drawn): blue at 1/4 texel per pixel and below (too low: blurred), green at 1
//                     (the target), red at 4 and above (too high: the texture shimmers or wastes memory), on log2; a magenta and grey checker
//                     where the mesh has no texture coordinates, mid grey where it has no texture, black where nothing was drawn
//   Modes 8 to 10 draw a legend in the top left corner of the camera's rectangle: a swatch per step, its value written in it (mode.z = 1
//   on OpenGL, where the image's rows run bottom-up).
// The values are written as they are: in a linear scene the final pass encodes them like any picture.
@module prepass_view

@vs vs
layout(binding=0) uniform prepass_view_vs_params {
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
layout(binding=0) uniform texture2D tex;
layout(binding=0) uniform sampler smp;
@image_sample_type tex unfilterable_float
@sampler_type smp nonfiltering
layout(binding=1) uniform prepass_view_fs_params {
    vec4 mode;      // x = 1 depth, 2 normals, 3 motion vectors, 4 the raw floats, test-only (the image is the velocity's),
                    // 5 the G-buffer's albedo, 6 the G-buffer's roughness (red) and metalness (green), 7 the four channels as they are, test-only,
                    // 8 overdraw, 9 cost, 10 uv density (M88); y = what one stored unit counts for (modes 8 to 10), z = 1 on OpenGL
};
in vec2 uv;
out vec4 frag_color;

// A glyph of the legend: 3 x 5 cells, row by row from the top, the left cell the highest bit. 0..9 the digits, 10 '+', 11 '.'.
int dv_glyph(int c) {
    if (c == 0) return 31599;
    if (c == 1) return 11415;
    if (c == 2) return 29671;
    if (c == 3) return 29647;
    if (c == 4) return 23497;
    if (c == 5) return 31183;
    if (c == 6) return 31215;
    if (c == 7) return 29257;
    if (c == 8) return 31727;
    if (c == 9) return 31695;
    if (c == 10) return 1488;
    return 2;
}

// The label of swatch k of view m (8, 9, 10): up to three glyphs, 4 bits each, and their count in bits 12..13.
int dv_label(float m, int k) {
    if (m < 8.5) {  // overdraw: 1, 2, 4, 8+
        if (k == 0) return 1 | (1 << 12);
        if (k == 1) return 2 | (1 << 12);
        if (k == 2) return 4 | (1 << 12);
        return 8 | (10 << 4) | (2 << 12);
    }
    if (m < 9.5) {  // cost: 1, 4, 16, 64+
        if (k == 0) return 1 | (1 << 12);
        if (k == 1) return 4 | (1 << 12);
        if (k == 2) return 1 | (6 << 4) | (2 << 12);
        return 6 | (4 << 4) | (10 << 8) | (3 << 12);
    }
    // uv density: .25, .5, 1, 2, 4 texels per pixel
    if (k == 0) return 11 | (2 << 4) | (5 << 8) | (3 << 12);
    if (k == 1) return 11 | (5 << 4) | (2 << 12);
    if (k == 2) return 1 | (1 << 12);
    if (k == 3) return 2 | (1 << 12);
    return 4 | (1 << 12);
}

// The heat palette of the counts: t = 0 dark blue, 1/3 green, 2/3 yellow, 1 red.
vec3 dv_heat(float t) {
    float s = clamp(t, 0.0, 1.0) * 3.0;
    vec3 c0 = vec3(0.05, 0.12, 0.85);
    vec3 c1 = vec3(0.1, 0.8, 0.2);
    vec3 c2 = vec3(1.0, 0.85, 0.1);
    vec3 c3 = vec3(1.0, 0.1, 0.08);
    if (s < 1.0) return mix(c0, c1, s);
    if (s < 2.0) return mix(c1, c2, s - 1.0);
    return mix(c2, c3, s - 2.0);
}

// The texel density palette: t = 0 blue (1/4 texel per pixel and less), 1/2 green (1), 1 red (4 and more).
vec3 dv_density(float t) {
    float s = clamp(t, 0.0, 1.0) * 2.0;
    vec3 lo = vec3(0.1, 0.25, 1.0);
    vec3 ok = vec3(0.1, 0.85, 0.2);
    vec3 hi = vec3(1.0, 0.1, 0.08);
    return s < 1.0 ? mix(lo, ok, s) : mix(ok, hi, s - 1.0);
}

// The colour of swatch k of view m: the palette at the step the swatch stands for.
vec3 dv_swatch(float m, int k) {
    return m < 9.5 ? dv_heat(float(k) / 3.0) : dv_density(float(k) / 4.0);
}

// The legend over pixel p (the camera's rectangle, the top row 0): rgb, a = 1 inside it. Swatches of 36 x 16 pixels 4 apart from (8, 8),
// the label in glyphs of 2 x 2 pixel cells 8 pixels apart, black on the bright swatches and white on the dark one.
vec4 dv_legend(vec2 p, float m) {
    int n = m < 9.5 ? 4 : 5;
    vec2 q = p - vec2(8.0, 8.0);
    if (q.x < 0.0 || q.y < 0.0 || q.y >= 16.0 || q.x >= float(n) * 40.0) return vec4(0.0);
    int k = int(floor(q.x / 40.0));
    vec2 s = q - vec2(float(k) * 40.0, 0.0);
    if (s.x >= 36.0) return vec4(0.0);
    vec3 c = dv_swatch(m, k);
    vec3 ink = dot(c, vec3(0.299, 0.587, 0.114)) < 0.4 ? vec3(1.0) : vec3(0.0);
    int label = dv_label(m, k);
    int count = (label >> 12) & 3;
    vec2 g = s - vec2(4.0, 3.0);
    if (g.x >= 0.0 && g.y >= 0.0 && g.y < 10.0 && g.x < float(count) * 8.0) {
        int gi = int(floor(g.x / 8.0));
        vec2 cell = floor(vec2(g.x - float(gi) * 8.0, g.y) / 2.0);
        if (cell.x < 3.0) {
            int bits = dv_glyph((label >> (4 * gi)) & 15);
            int bit = 14 - (int(cell.y) * 3 + int(cell.x));
            if (((bits >> bit) & 1) == 1) return vec4(ink, 1.0);
        }
    }
    return vec4(c, 1.0);
}

void main() {
    vec4 t = textureLod(sampler2D(tex, smp), uv, 0.0);
    if (mode.x > 7.5) {  // modes 8 to 10 (M88): the counts or the texel density, and the legend
        vec2 size = vec2(textureSize(sampler2D(tex, smp), 0));
        vec2 p = vec2(uv.x, mode.z > 0.5 ? 1.0 - uv.y : uv.y) * size;
        vec4 legend = dv_legend(p, mode.x);
        if (legend.a > 0.5) {
            frag_color = vec4(legend.rgb, 1.0);
            return;
        }
        if (mode.x > 9.5) {
            if (t.a < 0.5) {
                frag_color = vec4(0.0, 0.0, 0.0, 1.0);
            } else if (t.g > 0.5) {  // no texture coordinates: a checker of 8-pixel squares
                vec2 cell = floor(p / 8.0);
                float odd = mod(cell.x + cell.y, 2.0);
                frag_color = vec4(mix(vec3(0.9, 0.1, 0.9), vec3(0.2, 0.2, 0.2), odd), 1.0);
            } else if (t.b > 0.5) {  // no texture: nothing to measure
                frag_color = vec4(0.5, 0.5, 0.5, 1.0);
            } else {
                float d = max(t.r * mode.y, 1.0e-6);
                frag_color = vec4(dv_density(log2(d) * 0.25 + 0.5), 1.0);
            }
            return;
        }
        float n = t.r * mode.y;
        if (n < 0.5) {
            frag_color = vec4(0.0, 0.0, 0.0, 1.0);
            return;
        }
        frag_color = vec4(dv_heat(log2(n) / (mode.x < 8.5 ? 3.0 : 6.0)), 1.0);
        return;
    }
    if (mode.x > 6.5) {  // mode 7 (test-only): the four channels as they are, into a float image
        frag_color = t;
        return;
    }
    if (mode.x > 4.5) {  // modes 5 and 6: the thin G-buffer (alpha 0: nothing was drawn, black)
        frag_color = t.a < 0.5 ? vec4(0.0, 0.0, 0.0, 1.0) : (mode.x < 5.5 ? vec4(t.rgb, 1.0) : vec4(t.r, t.g, 0.0, 1.0));
        return;
    }
    if (mode.x > 3.5) {  // mode 4 (test-only): the vector as it is, into a float image
        frag_color = vec4(t.rg, 0.0, 1.0);
        return;
    }
    if (mode.x > 2.5) {
        vec2 m = t.rg;
        // The sentinel (and anything not a motion: NaN too) is grey; the writer never leaves a real motion beyond 4 images.
        if (!(abs(m.x) < 512.0 && abs(m.y) < 512.0)) {
            frag_color = vec4(0.3, 0.3, 0.3, 1.0);
            return;
        }
        float len = length(m);
        float hue = atan(m.y, m.x) * 0.15915494 + 0.5;  // 0..1 around the circle
        vec3 rgb = clamp(abs(fract(hue + vec3(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
        frag_color = vec4(rgb * clamp(len * 40.0, 0.0, 1.0), 1.0);
        return;
    }
    if (t.a < 0.5) {
        frag_color = vec4(0.0, 0.0, 0.0, 1.0);
        return;
    }
    if (mode.x < 1.5) {
        float g = 10.0 / (10.0 + max(t.r, 0.0));
        frag_color = vec4(g, g, g, 1.0);
        return;
    }
    // Octahedral decode: n = (e.x, e.y, 1 - |e.x| - |e.y|); where n.z < 0 the corner is folded back first.
    vec2 e = t.gb;
    vec3 n = vec3(e.x, e.y, 1.0 - abs(e.x) - abs(e.y));
    if (n.z < 0.0) {
        n.xy = (1.0 - abs(n.yx)) * vec2(e.x >= 0.0 ? 1.0 : -1.0, e.y >= 0.0 ? 1.0 : -1.0);
    }
    frag_color = vec4(normalize(n) * 0.5 + 0.5, 1.0);
}
@end

@program prepass_view vs fs
