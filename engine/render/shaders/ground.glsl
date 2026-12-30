// The programs that compose the pages of a terrain's ground texture (renderer_ground.cpp, docs/design/ARCHITECTURE_RENDERING_GROUND.md):
// `layers` blends the terrain's layers over a whole stored page, `mesh` draws a part of a road from above and `decal` paints a
// ground decal. Each draw writes one section of a page: 0 = colour (sRGB encoded in a linear scene) and the high byte of the
// height, 1 = the normal's x and z in the terrain's space, the roughness and the low byte of the height, 2 = metallic,
// occlusion and how much of the point a road or a decal covers. `layers` writes them; the two others blend over them.
@module ground

@block page_common
layout(binding=0) uniform page_vs_params {
    vec4 rect;   // the terrain-local x, z at stored texel (0, 0) and at (136, 136)
    vec4 flip;   // x = 1 on GL (row 0 of a target is the bottom one)
};
@end

@block fix
// 0 as sampled, 1 sRGB-encoded values to linear, 2 linear to sRGB-encoded (mesh_common.glsl fa_tex_fix).
vec3 g_fix(vec3 c, float mode) {
    c = max(c, vec3(0.0));
    if (mode > 1.5) return mix(1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, c * 12.92, step(c, vec3(0.0031308)));
    if (mode > 0.5) return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, step(c, vec3(0.04045)));
    return c;
}
// Scene colour as the pages keep it.
vec3 g_store(vec3 c, float linear) { return linear > 0.5 ? g_fix(c, 2.0) : clamp(c, 0.0, 1.0); }
@end

// A triangle over the whole viewport (one stored page); `at` is the terrain-local x, z of each texel.
@vs page_vs
@include_block page_common
out vec2 at;
void main() {
    vec2 st = vec2((gl_VertexIndex << 1) & 2, gl_VertexIndex & 2);
    at = mix(rect.xy, rect.zw, st);
    vec2 ndc = st * 2.0 - 1.0;
    if (flip.x < 0.5) ndc.y = -ndc.y;
    gl_Position = vec4(ndc, 0.0, 1.0);
}
@end

@block heights
layout(binding=0) uniform texture2D height_tex;
layout(binding=0) uniform sampler height_smp;
float g_raw(ivec2 cr, int cells) {
    cr = clamp(cr, ivec2(0), ivec2(cells));
    vec2 t = texelFetch(sampler2D(height_tex, height_smp), cr, 0).rg;
    return floor(t.x * 255.0 + 0.5) * 256.0 + floor(t.y * 255.0 + 0.5);
}
// The raw height at a point of the grid (in cells), bilinear.
float g_height(vec2 p, int cells) {
    vec2 fl = floor(p);
    vec2 f = p - fl;
    ivec2 c = ivec2(fl);
    return mix(mix(g_raw(c, cells), g_raw(c + ivec2(1, 0), cells), f.x),
               mix(g_raw(c + ivec2(0, 1), cells), g_raw(c + ivec2(1, 1), cells), f.x), f.y);
}
// The terrain's normal (its local space, y up): the central-difference slopes of the four samples around the point, blended
// (as terrain.glsl). `grid`: metres of a cell along x and z, metres per raw step.
vec3 g_normal(vec2 p, int cells, vec3 grid) {
    vec2 fl = floor(p);
    vec2 f = p - fl;
    ivec2 c = ivec2(fl);
    vec2 k = vec2(grid.z) / (2.0 * grid.xy);
    vec2 s[4];
    for (int i = 0; i < 4; ++i) {
        ivec2 q = c + ivec2(i & 1, i >> 1);
        s[i] = vec2(g_raw(q + ivec2(1, 0), cells) - g_raw(q - ivec2(1, 0), cells),
                    g_raw(q + ivec2(0, 1), cells) - g_raw(q - ivec2(0, 1), cells)) * k;
    }
    vec2 slope = mix(mix(s[0], s[1], f.x), mix(s[2], s[3], f.x), f.y);
    return normalize(vec3(-slope.x, 1.0, -slope.y));
}
@end

@fs layers_fs
@include_block fix
@include_block heights
layout(binding=1) uniform layers_params {
    vec4 grid;      // as fa_t_grid of terrain.glsl
    vec4 cam;       // w = cells
    vec4 tex;       // x = splat maps, z and w = 0 without albedo / normal pictures, else 1 + their fix
    vec4 nrm;       // x, y = the layers with an albedo / normal picture, w = layers
    vec4 layer[8];  // 1 / tileSize, roughness, metallic, normalScale
    vec4 section;   // x = 0..2, y, z = the metres of a page texel along x and z, w = 1 in a linear scene
    vec4 grey;      // the colour of a layer without a picture (scene space), a = the roughness without layers
    vec4 bare;      // x = the metallic without layers, y = Terrain.heightBlend (0 until the albedo alpha holds the heights)
};
layout(binding=1) uniform texture2DArray lay_albedo;
layout(binding=2) uniform texture2DArray lay_normal;
layout(binding=3) uniform texture2DArray lay_control;
layout(binding=1) uniform sampler layer_smp;
layout(binding=2) uniform sampler control_smp;
in vec2 at;
out vec4 frag_color;

// As terrain.glsl (fa_t_blend_heights, fa_t_height_of): the higher layer wins where two meet.
float g_height_of(int k, float w) {
    if (w <= 0.0) return 0.5;
    float tile = layer[k].x;
    vec2 dx = vec2(section.y * tile, 0.0), dy = vec2(0.0, section.z * tile);
    return textureGrad(sampler2DArray(lay_albedo, layer_smp), vec3(at * tile, float(k)), dx, dy).a;
}
void g_blend_heights(inout vec4 w0, inout vec4 w1, float blend) {
    vec4 h0 = vec4(g_height_of(0, w0.x), g_height_of(1, w0.y), g_height_of(2, w0.z), g_height_of(3, w0.w));
    vec4 h1 = vec4(g_height_of(4, w1.x), g_height_of(5, w1.y), g_height_of(6, w1.z), g_height_of(7, w1.w));
    vec4 e0 = w0 * (vec4(1.0) + h0), e1 = w1 * (vec4(1.0) + h1);
    vec4 m = max(e0, e1);
    float top = max(max(max(m.x, m.y), max(m.z, m.w)) - 0.2, 0.0);
    e0 = max(e0 - top, vec4(0.0));
    e1 = max(e1 - top, vec4(0.0));
    float sum = dot(e0, vec4(1.0)) + dot(e1, vec4(1.0));
    if (sum > 1.0e-6) {
        float t = min(blend, 1.0);
        w0 = mix(w0, e0 / sum, t);
        w1 = mix(w1, e1 / sum, t);
    }
}

void g_layer(int k, float w, int aMask, int nMask, inout vec3 albedo, inout vec3 dsum, inout float rough, inout float metal) {
    if (w <= 0.0) return;
    vec4 L = layer[k];
    vec2 uv = at * L.x, dx = vec2(section.y * L.x, 0.0), dy = vec2(0.0, section.z * L.x);
    vec3 a = grey.rgb;
    if (((aMask >> k) & 1) != 0)
        a = g_fix(textureGrad(sampler2DArray(lay_albedo, layer_smp), vec3(uv, float(k)), dx, dy).rgb, tex.z - 1.0);
    albedo += a * w;
    vec3 d = vec3(0.0, 0.0, 1.0);
    if (((nMask >> k) & 1) != 0) {
        d = g_fix(textureGrad(sampler2DArray(lay_normal, layer_smp), vec3(uv, float(k)), dx, dy).xyz, tex.w - 1.0) * 2.0 - 1.0;
        d.xy *= L.w;
    }
    dsum += d * w;
    rough += L.y * w;
    metal += L.z * w;
}

void main() {
    int cells = int(cam.w + 0.5);
    vec2 p = at / grid.xy + 0.5 * cam.w;
    vec3 n = g_normal(p, cells, grid.xyz);
    int nLayers = int(nrm.w + 0.5);
    int nSplat = int(tex.x + 0.5);
    vec3 albedo = grey.rgb;
    float rough = grey.a, metal = bare.x;
    if (nLayers > 0) {
        vec4 w0 = vec4(1.0, 0.0, 0.0, 0.0), w1 = vec4(0.0);
        if (nSplat > 0 && nLayers > 1) {
            vec2 cuv = at / (grid.xy * cam.w) + 0.5;
            vec4 c0 = textureLod(sampler2DArray(lay_control, control_smp), vec3(cuv, 0.0), 0.0);
            vec4 c1 = nSplat > 1 ? textureLod(sampler2DArray(lay_control, control_smp), vec3(cuv, 1.0), 0.0) : vec4(0.0);
            vec4 lim = vec4(float(nLayers));
            c0 *= vec4(lessThan(vec4(0.0, 1.0, 2.0, 3.0), lim));
            c1 *= vec4(lessThan(vec4(4.0, 5.0, 6.0, 7.0), lim));
            float sum = dot(c0, vec4(1.0)) + dot(c1, vec4(1.0));
            if (sum > 1.0e-4) {
                w0 = c0 / sum;
                w1 = c1 / sum;
            }
        }
        if (bare.y > 0.0) g_blend_heights(w0, w1, bare.y);
        int aMask = int(nrm.x + 0.5), nMask = int(nrm.y + 0.5);
        albedo = vec3(0.0);
        rough = 0.0;
        metal = 0.0;
        vec3 dsum = vec3(0.0);
        g_layer(0, w0.x, aMask, nMask, albedo, dsum, rough, metal);
        g_layer(1, w0.y, aMask, nMask, albedo, dsum, rough, metal);
        g_layer(2, w0.z, aMask, nMask, albedo, dsum, rough, metal);
        g_layer(3, w0.w, aMask, nMask, albedo, dsum, rough, metal);
        g_layer(4, w1.x, aMask, nMask, albedo, dsum, rough, metal);
        g_layer(5, w1.y, aMask, nMask, albedo, dsum, rough, metal);
        g_layer(6, w1.z, aMask, nMask, albedo, dsum, rough, metal);
        g_layer(7, w1.w, aMask, nMask, albedo, dsum, rough, metal);
        if (nMask != 0) {
            vec3 t0 = normalize(vec3(1.0, 0.0, 0.0) - n * n.x);
            vec3 b0 = cross(n, t0);
            n = normalize(t0 * dsum.x + b0 * dsum.y + n * max(dsum.z, 0.05));
        }
    }
    float h = floor(g_height(p, cells) + 0.5);
    float hi = floor(h / 256.0);
    if (section.x < 0.5) frag_color = vec4(g_store(albedo, section.w), hi / 255.0);
    else if (section.x < 1.5) frag_color = vec4(n.x * 0.5 + 0.5, n.z * 0.5 + 0.5, rough, (h - hi * 256.0) / 255.0);
    else frag_color = vec4(metal, 1.0, 0.0, 1.0);
}
@end

// A part of a road, seen from above.
@vs mesh_vs
layout(binding=0) uniform mesh_vs_params {
    mat4 to_local;  // mesh space to the terrain's local space
    vec4 area;      // the terrain-local x, z at stored texel (0, 0) and at (136, 136)
    vec4 mflip;     // x = 1 on GL
    vec4 uv_scale;  // xy
};
layout(location=0) in vec3 position;
layout(location=1) in vec3 normal;
layout(location=2) in vec2 texcoord0;
layout(location=3) in vec4 tangent;
layout(location=4) in vec4 color0;
out vec2 uv;
out vec3 n_local;
out vec4 t_local;
out vec4 vcolor;
void main() {
    vec3 p = (to_local * vec4(position, 1.0)).xyz;
    vec2 ndc = (p.xz - area.xy) / (area.zw - area.xy) * 2.0 - 1.0;
    if (mflip.x < 0.5) ndc.y = -ndc.y;
    gl_Position = vec4(ndc, 0.0, 1.0);
    uv = texcoord0 * uv_scale.xy;
    mat3 m = mat3(to_local[0].xyz, to_local[1].xyz, to_local[2].xyz);
    // A normal goes by the inverse transpose, which is this up to its length and sign.
    mat3 c = mat3(cross(m[1], m[2]), cross(m[2], m[0]), cross(m[0], m[1]));
    n_local = c * normal * (dot(m[0], c[0]) < 0.0 ? -1.0 : 1.0);
    t_local = vec4(m * tangent.xyz, tangent.w);
    vcolor = color0;
}
@end

@fs mesh_fs
@include_block fix
layout(binding=1) uniform mesh_params {
    vec4 base;      // colour (scene space) and alpha
    vec4 pbr;       // x metallic, y roughness, z normal scale, w occlusion strength
    vec4 fixes;     // albedo, normal, metallic-roughness, occlusion (g_fix)
    vec4 opts;      // x = section 0..2, y = 1 with a normal map, z = the alpha cutoff, w = 1 in a linear scene
    vec4 rects[4];  // of each picture: the uv of its corners (0, 0, 1, 1 when it is not packed in an atlas)
};
layout(binding=0) uniform texture2D map_base;
layout(binding=1) uniform texture2D map_normal;
layout(binding=2) uniform texture2D map_mr;
layout(binding=3) uniform texture2D map_occlusion;
layout(binding=0) uniform sampler mesh_smp;
in vec2 uv;
in vec3 n_local;
in vec4 t_local;
in vec4 vcolor;
out vec4 frag_color;

// The picture's texel at uv, which may tile; a packed one repeats inside its place.
vec4 g_map(texture2D t, vec4 r, vec2 dx, vec2 dy) {
    vec2 size = r.zw - r.xy;
    vec2 at = r == vec4(0.0, 0.0, 1.0, 1.0) ? uv : r.xy + fract(uv) * size;
    return textureGrad(sampler2D(t, mesh_smp), at, dx * size, dy * size);
}

void main() {
    vec2 dx = dFdx(uv), dy = dFdy(uv);
    vec4 b = g_map(map_base, rects[0], dx, dy);
    b.rgb = g_fix(b.rgb, fixes.x);
    vec4 nt = g_map(map_normal, rects[1], dx, dy);
    vec4 mr = g_map(map_mr, rects[2], dx, dy);
    vec4 oc = g_map(map_occlusion, rects[3], dx, dy);
    mr.rgb = g_fix(mr.rgb, fixes.z);
    vec4 col = base * vcolor * b;
    vec3 n = normalize(n_local);
    float a = col.a;
    // Faces that look down or sideways are not part of the ground; a clip material cuts at its cutoff.
    if (n.y <= 0.05 || a < opts.z) a = 0.0;
    if (opts.z > 0.0 && a > 0.0) a = 1.0;
    if (opts.y > 0.5) {
        vec3 m = g_fix(nt.xyz, fixes.y) * 2.0 - 1.0;
        m.xy *= pbr.z;
        vec3 t = normalize(t_local.xyz - n * dot(n, t_local.xyz));
        vec3 bi = cross(n, t) * t_local.w;
        n = normalize(t * m.x + bi * m.y + n * m.z);
    }
    float occ = mix(1.0, g_fix(oc.rgb, fixes.w).r, pbr.w);
    if (opts.x < 0.5) frag_color = vec4(g_store(col.rgb, opts.w), a);
    else if (opts.x < 1.5) frag_color = vec4(n.x * 0.5 + 0.5, n.z * 0.5 + 0.5, clamp(pbr.y * mr.g, 0.05, 1.0), a);
    else frag_color = vec4(clamp(pbr.x * mr.b, 0.0, 1.0), occ, 1.0, a);
}
@end

@fs decal_fs
@include_block fix
@include_block heights
layout(binding=1) uniform decal_params {
    vec4 grid;       // as fa_t_grid of terrain.glsl
    vec4 cam;        // w = cells
    vec4 row0;       // the terrain's local space to the decal's box
    vec4 row1;
    vec4 row2;
    vec4 tint;       // scene space
    vec4 prm;        // x = opacity, y = normal strength, z = angle scale, w = 1 with a normal map
    vec4 uvrect[2];  // albedo, normal
    vec4 opts;       // x = section, y, z = the metres of a page texel along x and z, w = 1 in a linear scene
    vec4 fixes;      // x albedo, y normal
};
layout(binding=1) uniform texture2D dec_albedo;
layout(binding=2) uniform texture2D dec_normal;
layout(binding=1) uniform sampler decal_smp;
in vec2 at;
out vec4 frag_color;

void main() {
    int cells = int(cam.w + 0.5);
    vec2 p = at / grid.xy + 0.5 * cam.w;
    vec3 local = vec3(at.x, grid.w + grid.z * g_height(p, cells), at.y);
    vec3 gn = g_normal(p, cells, grid.xyz);
    vec3 b = vec3(dot(row0.xyz, local) + row0.w, dot(row1.xyz, local) + row1.w, dot(row2.xyz, local) + row2.w);
    float facing = clamp(dot(gn, normalize(row2.xyz)) * prm.z, 0.0, 1.0);
    float edge = clamp((0.5 - abs(b.z)) * 10.0, 0.0, 1.0);
    float cover = edge * facing * prm.x;
    if (abs(b.x) > 0.5 || abs(b.y) > 0.5 || abs(b.z) > 0.5) cover = 0.0;
    vec2 duv = vec2(b.x + 0.5, 0.5 - b.y);
    vec2 dx = vec2(row0.x, -row1.x) * opts.y, dy = vec2(row0.z, -row1.z) * opts.z;
    vec2 sa = uvrect[0].zw - uvrect[0].xy, sn = uvrect[1].zw - uvrect[1].xy;
    vec4 tx = textureGrad(sampler2D(dec_albedo, decal_smp), uvrect[0].xy + clamp(duv, 0.0, 1.0) * sa, dx * sa, dy * sa);
    vec4 nt = textureGrad(sampler2D(dec_normal, decal_smp), uvrect[1].xy + clamp(duv, 0.0, 1.0) * sn, dx * sn, dy * sn);
    tx.rgb = g_fix(tx.rgb, fixes.x);
    float a = clamp(cover * tx.a * tint.a, 0.0, 1.0);
    if (opts.x < 0.5) {
        frag_color = vec4(g_store(tint.rgb * tx.rgb, opts.w), a);
    } else if (opts.x < 1.5) {
        vec3 m = g_fix(nt.rgb, fixes.y) * 2.0 - 1.0;
        m.xy *= prm.y;
        vec3 d = normalize(row0.xyz) * m.x + normalize(row1.xyz) * m.y;
        vec3 bent = normalize(gn * max(m.z, 0.05) + (d - gn * dot(gn, d)));
        frag_color = vec4(bent.x * 0.5 + 0.5, bent.z * 0.5 + 0.5, 0.0, clamp(cover * tx.a, 0.0, 1.0));
    } else {
        frag_color = vec4(0.0, 0.0, 1.0, a);
    }
}
@end

@program layers page_vs layers_fs
@program mesh mesh_vs mesh_fs
@program decal page_vs decal_fs
