// The Terrain component's programs (M75-P5a, docs/BIG_WORLDS_TERRAIN.md "Terrain"): the mesh template (mesh_common.glsl) with a vertex() that
// places each vertex of one shared 33 x 33 patch on the heightmap and morphs it toward the coarser level of detail (CDLOD), and a
// surface() that lights it. It is the shape of a custom material's generated top file (tools/common/src/shaders_generate.cpp), so the lighting,
// the shadows, the prepass, fog and the clustered lights are the ones of every MeshRenderer. engine/render/src/terrain_lod.cpp has the CPU twin
// of vertex() (terrain_vertex_raw), which the tests compare with the drawn geometry.
//
// Compiled with FA_HAS_VERTEX and FA_INST_2 (the `// shdc-defines:` line below; tools/shaders/compile_shaders.sh passes it to sokol-shdc).
// shdc-defines: FA_HAS_VERTEX:FA_INST_2
//
// Per node (instance data, two vec4): fa_nd0 = (first column, first row, step, level), fa_nd1 = (morph start, morph end) in metres from
// the camera. A fine node of the relief has a step under one cell (1/2, 1/4... down to 1/32) and level -1 to -5. Per draw (the material block, binding 4 in the vertex stage and 5 in the fragment stage; the same eight vec4):
//   fa_t_m0..m3  the entity's model matrix (the patch has no place of its own: vertex() puts the vertex in the world itself)
//   fa_t_cam     xyz the camera in the terrain's local space, w = cells (samples - 1)
//   fa_t_grid    x, y = the metres of one cell along x and z, z = metres per raw height step (heightScale / 65535), w = heightOffset
//   fa_t_tex     x = the splat maps (0..2), y = 1 when there are holes (the patch is then the split one: see vertex()), z = 0 without albedo textures, else 1 + their fix (fa_tex_fix of
//                mesh_common.glsl: 0 as sampled, 1 sRGB to linear, 2 linear to sRGB), w the same for the normal textures
//   fa_t_nrm     x = bit mask of the layers that have an albedo texture, y the same for the normal textures, z = the side of the holes
//                texture in pixels (one pixel per cell), w = the number of layers (0 = none: the shading values of the MeshRenderer)
//   fa_t_layer   per layer: x = 1 / tileSize, y = roughness, z = metallic, w = normalScale
//   fa_t_g       the ground texture's rows (fragment stage only, below)
//   fa_t_r0      the relief (Terrain.displacement, renderer_terrain.cpp): x = 1 when the ground moves, y = the metres at which it has
//                faded out, z = heightBlend for the fragment stage (0 until the albedo array's alpha holds the heights), w = the side
//                of the height maps
//   fa_t_r1      (vertex) x = the metres the maps are filtered for near the camera, y = beyond this many metres the filter widens
//                with the distance, z = the mips of the maps, w = the bit mask of the layers with a map
//   fa_t_r2      (vertex) x, y = the start and end of level 0's morph, z = heightBlend
//   fa_t_rl      (vertex) per layer: x = displacementScale, y = displacementMiddle
// The relief reads an RG8 array of the layers' height maps (view 12, sampler 8) and the control array (view 11, sampler 7) with
// texelFetch in the vertex stage. engine/render/src/terrain_lod.cpp (terrain_relief_position) is the CPU twin.
// The heights are in an RG8 texture (r = high byte, g = low byte), read with texelFetch: views 6 (fragment) and 10 (vertex), through a nearest sampler (samplers 2 and 6).
// The layers: view 7 is the albedo array and view 8 the normal array (one slice per layer, with mips, sampler 3 and 4), view 9 the CONTROL array
// (sampler 5, linear, clamped): slice 0 and 1 are the RGBA splat maps (channel c of map m weights layer 4m + c). The holes are NOT in it: they are
// an R8 texture of one pixel per cell (255 = hole) that only the VERTEX stage reads (view 13, sampler 9: the renderer binds it in the vertex copy of
// the control slot, Renderer::Impl::bind_textures), and vertex() collapses the quads of the hole cells, so the hole is in the geometry and the
// main, shadow and prepass programs need no discard (the Metal GPU compiler cannot build this fragment shader with one). The fragment stage
// reads 16 image-sampler pairs, all the 16 texture units that WebGL2 and GLES3 guarantee (pinned by the test "terrain: the fragment stage
// reads exactly the 16 texture units..."): a new texture for the fragment stage has to replace one. A terrain with no layers binds one-pixel arrays.
@module terrain

@block fa_user
// vertex() ignores the model matrix: the prepass derives the previous position from the matrices alone (mesh_common.glsl fa_prepass_vertex).
#define FA_VEL_STATIC_VERTEX
#ifdef GL_VERTEX_SHADER
layout(binding=4) uniform fa_material_vs {
    vec4 fa_t_m0; vec4 fa_t_m1; vec4 fa_t_m2; vec4 fa_t_m3;
    vec4 fa_t_cam; vec4 fa_t_grid; vec4 fa_t_tex; vec4 fa_t_nrm;
    vec4 fa_t_layer[8];
    vec4 fa_t_unused[4];  // the fragment stage's ground rows
    vec4 fa_t_r0; vec4 fa_t_r1; vec4 fa_t_r2;
    vec4 fa_t_rl[8];
};
layout(binding=11) uniform texture2DArray fa_vs_control;
layout(binding=7) uniform sampler fa_vs_control_smp;
layout(binding=12) uniform texture2DArray fa_vs_relief;
layout(binding=8) uniform sampler fa_vs_relief_smp;
layout(binding=10) uniform texture2D fa_vs_height;
layout(binding=6) uniform sampler fa_vs_height_smp;
layout(binding=13) uniform texture2D fa_vs_holes;
layout(binding=9) uniform sampler fa_vs_holes_smp;
#else
layout(binding=5) uniform fa_material {
    vec4 fa_t_m0; vec4 fa_t_m1; vec4 fa_t_m2; vec4 fa_t_m3;
    vec4 fa_t_cam; vec4 fa_t_grid; vec4 fa_t_tex; vec4 fa_t_nrm;
    vec4 fa_t_layer[8];
    // The ground texture (M128.3, renderer_ground.cpp): g0 = (first texel of the page table in fa_light_tex, or -1: none, the virtual
    // width, height, the atlas side in pixels), g1 = (1 / size x, 1 / size z, texels per metre along x, levels), g2 = (texels per
    // metre along z, 1 = linear scene).
    vec4 fa_t_g0; vec4 fa_t_g1; vec4 fa_t_g2; vec4 fa_t_g3;
    vec4 fa_t_r0;
};
// With a ground texture the standard maps' slots hold its atlases: surface() replaces what is read there, so every pixel
// reads one texel of them, which stays in the cache (the terrain's uv is in metres: it would fetch all over the atlas).
#define FA_STD_UV(uv) ((uv) * (fa_t_g0.x >= 0.0 ? 0.0 : 1.0))
layout(binding=6) uniform texture2D fa_t_height;
layout(binding=2) uniform sampler fa_t_height_smp;
layout(binding=7) uniform texture2DArray fa_t_albedo;
layout(binding=8) uniform texture2DArray fa_t_normal;
layout(binding=9) uniform texture2DArray fa_t_control;
layout(binding=3) uniform sampler fa_t_albedo_smp;
layout(binding=4) uniform sampler fa_t_normal_smp;
layout(binding=5) uniform sampler fa_t_control_smp;
#endif

// Terrain.heightBlend (fa::terrain_blend_heights): the splat weights of eight layers moved toward the ones whose height stands out.
void fa_t_blend_heights(inout vec4 w0, inout vec4 w1, vec4 h0, vec4 h1, float blend) {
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

// The per-node values, set from the instance buffer before vertex() runs.
vec4 fa_nd0;
vec4 fa_nd1;
void fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2) {
    fa_nd0 = fa_d0;
    fa_nd1 = fa_d1;
}

#ifdef GL_VERTEX_SHADER
// The raw 16-bit height of sample (column, row), the grid's edge repeated outside it (as terrain_vertex_raw).
float fa_t_raw(ivec2 cr) {
    cr = clamp(cr, ivec2(0), ivec2(int(fa_t_cam.w + 0.5)));
    vec2 t = texelFetch(sampler2D(fa_vs_height, fa_vs_height_smp), cr, 0).rg;
    return floor(t.x * 255.0 + 0.5) * 256.0 + floor(t.y * 255.0 + 0.5);
}

// How far the vertex at `xz` has morphed, for a level whose morph runs from range.x to range.y metres (TerrainLodRanges::morph).
float fa_t_morph(vec2 xz, vec2 range) {
    float d = length(xz - fa_t_cam.xz);
    return range.y > range.x ? clamp((d - range.x) / (range.y - range.x), 0.0, 1.0) : (d >= range.y ? 1.0 : 0.0);
}

// The raw height level 0 draws at a sample, its morph toward level 1 included.
float fa_t_corner(ivec2 cr) {
    float h = fa_t_raw(cr);
    ivec2 odd = ivec2(cr.x & 1, cr.y & 1);
    if (odd.x != 0 || odd.y != 0) {
        float coarse = 0.5 * (fa_t_raw(cr - odd) + fa_t_raw(cr + odd));
        h = mix(h, coarse, fa_t_morph((vec2(cr) - 0.5 * fa_t_cam.w) * fa_t_grid.xy, fa_t_r2.xy));
    }
    return h;
}

// The raw height of level 0's surface at a point given in cells (terrain_level0_raw): the two triangles of a cell.
float fa_t_surface(vec2 p) {
    ivec2 c = clamp(ivec2(floor(p)), ivec2(0), ivec2(int(fa_t_cam.w + 0.5) - 1));
    vec2 f = p - vec2(c);
    float h00 = fa_t_corner(c), h11 = fa_t_corner(c + ivec2(1));
    if (f.x >= f.y) {
        float h10 = fa_t_corner(c + ivec2(1, 0));
        return h00 + (h10 - h00) * f.x + (h11 - h10) * f.y;
    }
    float h01 = fa_t_corner(c + ivec2(0, 1));
    return h00 + (h01 - h00) * f.y + (h11 - h01) * f.x;
}

vec4 fa_t_splat(ivec2 at, int side, int slice) {
    return texelFetch(sampler2DArray(fa_vs_control, fa_vs_control_smp), ivec3(clamp(at, ivec2(0), ivec2(side - 1)), slice), 0);
}
vec4 fa_t_splat_bilinear(vec2 uv, int side, int slice) {
    vec2 p = clamp(uv, vec2(0.0), vec2(1.0)) * float(side) - 0.5;
    vec2 fl = floor(p), f = p - fl;
    ivec2 a = ivec2(fl);
    return mix(mix(fa_t_splat(a, side, slice), fa_t_splat(a + ivec2(1, 0), side, slice), f.x),
               mix(fa_t_splat(a + ivec2(0, 1), side, slice), fa_t_splat(a + ivec2(1, 1), side, slice), f.x), f.y);
}

// The weight of each layer at `uv` (0..1 across the terrain), as fa_t_shade has it.
void fa_t_weights(vec2 uv, out vec4 w0, out vec4 w1) {
    w0 = vec4(1.0, 0.0, 0.0, 0.0);
    w1 = vec4(0.0);
    int nLayers = int(fa_t_nrm.w + 0.5), nSplat = int(fa_t_tex.x + 0.5);
    if (nSplat <= 0 || nLayers <= 1) return;
    int side = textureSize(sampler2DArray(fa_vs_control, fa_vs_control_smp), 0).x;
    vec4 c0 = fa_t_splat_bilinear(uv, side, 0);
    vec4 c1 = nSplat > 1 ? fa_t_splat_bilinear(uv, side, 1) : vec4(0.0);
    vec4 lim = vec4(float(nLayers));
    c0 *= vec4(lessThan(vec4(0.0, 1.0, 2.0, 3.0), lim));
    c1 *= vec4(lessThan(vec4(4.0, 5.0, 6.0, 7.0), lim));
    float sum = dot(c0, vec4(1.0)) + dot(c1, vec4(1.0));
    if (sum > 1.0e-4) {
        w0 = c0 / sum;
        w1 = c1 / sum;
    }
}

// The layers' height maps, filtered as fa::TerrainReliefMaps::sample: texelFetch, so the value is exact on every GPU.
float fa_t_texel(int k, ivec2 at, int level) {
    vec2 t = texelFetch(sampler2DArray(fa_vs_relief, fa_vs_relief_smp), ivec3(at, k), level).rg;
    return (floor(t.x * 255.0 + 0.5) * 256.0 + floor(t.y * 255.0 + 0.5)) * (1.0 / 65535.0);
}
float fa_t_bilinear(int k, vec2 uv, int level) {
    int n = max(int(fa_t_r0.w + 0.5) >> level, 1);
    vec2 p = fract(uv) * float(n) - 0.5;
    vec2 fl = floor(p), f = p - fl;
    ivec2 a = ivec2(fl);
    a = ivec2((a.x + n) % n, (a.y + n) % n);
    ivec2 b = ivec2((a.x + 1) % n, (a.y + 1) % n);
    float top = mix(fa_t_texel(k, a, level), fa_t_texel(k, ivec2(b.x, a.y), level), f.x);
    float bottom = mix(fa_t_texel(k, ivec2(a.x, b.y), level), fa_t_texel(k, b, level), f.x);
    return mix(top, bottom, f.y);
}
// Layer k's height (0..1) and how far it moves the ground, at the local point `xz` filtered for vertices `spacing` metres apart.
void fa_t_layer_relief(int k, float weight, vec2 xz, float spacing, int mask, inout float height, inout float move) {
    if (weight > 0.0 && ((mask >> k) & 1) != 0) {
        float perTile = fa_t_layer[k].x;
        float texels = spacing * perTile * fa_t_r0.w;
        float lod = min(texels > 1.0 ? log2(texels) : 0.0, fa_t_r1.z - 1.0);
        int low = int(lod);
        float t = lod - float(low);
        float value = fa_t_bilinear(k, xz * perTile, low);
        if (t > 0.0) value = mix(value, fa_t_bilinear(k, xz * perTile, low + 1), t);
        height = value;
        move = (value - fa_t_rl[k].y) * fa_t_rl[k].x;
    }
}

// The metres the relief adds at a point given in cells, over a surface of raw height `raw` there.
float fa_t_relief(vec2 p, float raw) {
    if (fa_t_r0.x < 0.5) return 0.0;
    vec2 xz = (p - 0.5 * fa_t_cam.w) * fa_t_grid.xy;
    float d = length(vec3(xz.x, fa_t_grid.w + fa_t_grid.z * raw, xz.y) - fa_t_cam.xyz);
    float fade = 1.0 - smoothstep(0.7 * fa_t_r0.y, fa_t_r0.y, d);
    if (fade <= 0.0) return 0.0;
    float spacing = fa_t_r1.x * max(1.0, d / fa_t_r1.y);
    vec4 w0, w1;
    fa_t_weights(p / fa_t_cam.w, w0, w1);
    int mask = int(fa_t_r1.w + 0.5);
    vec4 h0 = vec4(0.5), h1 = vec4(0.5), v0 = vec4(0.0), v1 = vec4(0.0);
    fa_t_layer_relief(0, w0.x, xz, spacing, mask, h0.x, v0.x);
    fa_t_layer_relief(1, w0.y, xz, spacing, mask, h0.y, v0.y);
    fa_t_layer_relief(2, w0.z, xz, spacing, mask, h0.z, v0.z);
    fa_t_layer_relief(3, w0.w, xz, spacing, mask, h0.w, v0.w);
    fa_t_layer_relief(4, w1.x, xz, spacing, mask, h1.x, v1.x);
    fa_t_layer_relief(5, w1.y, xz, spacing, mask, h1.y, v1.y);
    fa_t_layer_relief(6, w1.z, xz, spacing, mask, h1.z, v1.z);
    fa_t_layer_relief(7, w1.w, xz, spacing, mask, h1.w, v1.w);
    if (fa_t_r2.z > 0.0) fa_t_blend_heights(w0, w1, h0, h1, fa_t_r2.z);
    return fade * (dot(w0, v0) + dot(w1, v1));
}

void vertex(inout VertexData v) {
    ivec2 g = ivec2(floor(v.object_pos.xz + 0.5));  // 0..32: the vertex of the patch
    bool fine = fa_nd0.w < -0.5;                    // a node of the relief under level 0
    float step_cells = fa_nd0.z;
    int st = int(fa_nd0.z + 0.5);
    vec2 first = floor(fa_nd0.xy + 0.5);
    if (fa_t_tex.y > 0.5) {
        // A terrain with holes is drawn with the split patch (every quad has its own four vertices, whose uv is the quad's lower-left
        // corner 0..31). A quad whose middle cell is a hole collapses to a point: its four vertices all take the corner's place.
        ivec2 q = ivec2(floor(v.uv + 0.5));
        ivec2 cell = clamp(ivec2(floor(first + (vec2(q) + 0.5) * step_cells)), ivec2(0), ivec2(int(fa_t_cam.w + 0.5) - 1));
        float side = fa_t_nrm.z;  // the holes texture is one pixel per cell, so tp is the cell itself (the formula also holds for a coarser one)
        ivec2 tp = ivec2(min(vec2(side - 1.0), floor((vec2(cell) + 0.5) * (side / fa_t_cam.w))));
        if (texelFetch(sampler2D(fa_vs_holes, fa_vs_holes_smp), tp, 0).r > 0.5) g = q;
    }
    vec2 p;  // the vertex, in cells
    float h;
    bool ox = (g.x & 1) != 0, oz = (g.y & 1) != 0;
    if (!fine) {
        ivec2 cr = ivec2(first) + g * st;
        p = vec2(cr);
        h = fa_t_raw(cr);
        if (ox || oz) {
            // The height the coarser level has here: the mean of its two neighbours on the line of the cell's edge, or of the corners of
            // the diagonal (r, c) - (r + 1, c + 1) in the middle of a coarse cell.
            float coarse;
            if (ox && oz)
                coarse = 0.5 * (fa_t_raw(cr - ivec2(st)) + fa_t_raw(cr + ivec2(st)));
            else if (ox)
                coarse = 0.5 * (fa_t_raw(cr - ivec2(st, 0)) + fa_t_raw(cr + ivec2(st, 0)));
            else
                coarse = 0.5 * (fa_t_raw(cr - ivec2(0, st)) + fa_t_raw(cr + ivec2(0, st)));
            h = mix(h, coarse, fa_t_morph((p - 0.5 * fa_t_cam.w) * fa_t_grid.xy, fa_nd1.xy));
        }
    } else {
        // Toward the next coarser level an odd vertex slides onto the even one before it, so a border with a coarser node has no vertex
        // of its own (a vertex in the middle of another's edge leaves pinholes there).
        p = first + vec2(g) * step_cells;
        if (ox || oz) {
            float m = fa_t_morph((p - 0.5 * fa_t_cam.w) * fa_t_grid.xy, fa_nd1.xy);
            p -= vec2(ox ? step_cells : 0.0, oz ? step_cells : 0.0) * m;
        }
        // Where the relief has ended, every vertex slides onto a sample: there level 0's own triangles are drawn, whatever levels touch.
        if (length((p - 0.5 * fa_t_cam.w) * fa_t_grid.xy - fa_t_cam.xz) >= fa_t_r0.y) p = floor(p);
        h = fa_t_surface(p);
    }
    // Level 0 and the fine levels take the relief (one call site: the vertices two levels share come out equal).
    float up = fa_nd0.w < 0.5 ? fa_t_relief(p, h) : 0.0;
    vec2 xz = (p - 0.5 * fa_t_cam.w) * fa_t_grid.xy;
    vec3 local = vec3(xz.x, fa_t_grid.w + fa_t_grid.z * h + up, xz.y);
    mat4 model = mat4(fa_t_m0, fa_t_m1, fa_t_m2, fa_t_m3);
    v.world_pos = (model * vec4(local, 1.0)).xyz;
    v.uv = xz;  // the terrain's local x and z: the fragment stage tiles the textures and finds its heights by it
}
#else
float fa_t_raw(ivec2 cr) {
    cr = clamp(cr, ivec2(0), ivec2(int(fa_t_cam.w + 0.5)));
    vec2 t = texelFetch(sampler2D(fa_t_height, fa_t_height_smp), cr, 0).rg;
    return floor(t.x * 255.0 + 0.5) * 256.0 + floor(t.y * 255.0 + 0.5);
}
// The fix of one texture sample (as fa_tex_fix of mesh_common.glsl, which is declared after this block): 0 as sampled, 1 sRGB-encoded
// values to linear, 2 linear to sRGB-encoded.
vec3 fa_t_fix(vec3 c, float mode) {
    c = max(c, vec3(0.0));
    if (mode > 1.5) return mix(1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, c * 12.92, step(c, vec3(0.0031308)));
    if (mode > 0.5) return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, step(c, vec3(0.04045)));
    return c;
}
// The raw heights of the 4 x 4 samples around the cell (c, r) minus its four corners (twelve fetches), as the central-difference slope at each of
// the cell's four corners: what fa_t_slope of the four corners gives (sixteen fetches), the shared samples read once.
void fa_t_slopes(ivec2 c, out vec2 s00, out vec2 s10, out vec2 s01, out vec2 s11) {
    float a0 = fa_t_raw(c + ivec2(-1, 0)), a1 = fa_t_raw(c), a2 = fa_t_raw(c + ivec2(1, 0)), a3 = fa_t_raw(c + ivec2(2, 0));
    float b0 = fa_t_raw(c + ivec2(-1, 1)), b1 = fa_t_raw(c + ivec2(0, 1)), b2 = fa_t_raw(c + ivec2(1, 1)), b3 = fa_t_raw(c + ivec2(2, 1));
    float u0 = fa_t_raw(c + ivec2(0, -1)), u1 = fa_t_raw(c + ivec2(1, -1));
    float d0 = fa_t_raw(c + ivec2(0, 2)), d1 = fa_t_raw(c + ivec2(1, 2));
    vec2 k = vec2(fa_t_grid.z) / (2.0 * fa_t_grid.xy);
    s00 = vec2(a2 - a0, b1 - u0) * k;
    s10 = vec2(a3 - a1, b2 - u1) * k;
    s01 = vec2(b2 - b0, d0 - a1) * k;
    s11 = vec2(b3 - b1, d1 - a2) * k;
}

// Adds layer k, weighted w (nothing when w is 0), to the blend: its albedo, its normal-map vector, its roughness and its metallic.
void fa_t_layer_add(int k, float w, in SurfaceInput i, vec2 duvx, vec2 duvy, vec3 grey, int aMask, int nMask, inout vec3 albedo,
                    inout vec3 dsum, inout float rough, inout float metal) {
    if (w > 0.0) {
        vec4 L = fa_t_layer[k];  // 1 / tileSize, roughness, metallic, normalScale
        vec3 a = grey;
        if (((aMask >> k) & 1) != 0)
            a = fa_t_fix(textureGrad(sampler2DArray(fa_t_albedo, fa_t_albedo_smp), vec3(i.uv * L.x, float(k)), duvx * L.x, duvy * L.x).rgb,
                         fa_t_tex.z - 1.0);
        albedo += a * w;
        vec3 d = vec3(0.0, 0.0, 1.0);  // flat
        if (((nMask >> k) & 1) != 0) {
            d = fa_t_fix(textureGrad(sampler2DArray(fa_t_normal, fa_t_normal_smp), vec3(i.uv * L.x, float(k)), duvx * L.x, duvy * L.x).xyz,
                         fa_t_tex.w - 1.0) * 2.0 - 1.0;
            d.xy *= L.w;
        }
        dsum += d * w;
        rough += L.y * w;
        metal += L.z * w;
    }
}

// Layer k's height for Terrain.heightBlend: the alpha of its albedo slice (renderer_terrain.cpp, pack_relief_heights).
float fa_t_height_of(int k, float w, in SurfaceInput i, vec2 duvx, vec2 duvy) {
    if (w <= 0.0) return 0.5;
    float tile = fa_t_layer[k].x;
    return textureGrad(sampler2DArray(fa_t_albedo, fa_t_albedo_smp), vec3(i.uv * tile, float(k)), duvx * tile, duvy * tile).a;
}

// The shading of a point of the terrain.
void fa_t_shade(in SurfaceInput i, inout Surface s, vec2 duvx, vec2 duvy, vec2 cuv, int nLayers, int nSplat) {
    // The normal comes from the heights, not from the (coarser) geometry: the shading does not change when a tile changes level. The
    // slope at the four samples around the point, blended.
    vec2 p = i.uv / fa_t_grid.xy + 0.5 * fa_t_cam.w;
    vec2 fl = floor(p);
    vec2 f = p - fl;
    ivec2 c = ivec2(fl);
    vec2 s00, s10, s01, s11;
    fa_t_slopes(c, s00, s10, s01, s11);
    vec2 slope = mix(mix(s00, s10, f.x), mix(s01, s11, f.x), f.y);
    vec3 nl = normalize(vec3(-slope.x, 1.0, -slope.y));  // the terrain's local space (y up)
    // To the tangent frame of the patch (tangent = local +x, normal = +y, bitangent = -z): fa_tangent_normal makes it world space.
    vec3 n = fa_tangent_normal(i, vec3(nl.x, -nl.z, nl.y));
    if (nLayers > 0) {
        // The weight of each layer: the splat maps (bilinear), normalised over the layers there are; layer 0 alone without maps.
        vec4 w0 = vec4(1.0, 0.0, 0.0, 0.0), w1 = vec4(0.0);
        if (nSplat > 0 && nLayers > 1) {
            // (the maps have one level: textureLod reads what texture would, and this code may run in a branch)
            vec4 c0 = textureLod(sampler2DArray(fa_t_control, fa_t_control_smp), vec3(cuv, 0.0), 0.0);
            vec4 c1 = nSplat > 1 ? textureLod(sampler2DArray(fa_t_control, fa_t_control_smp), vec3(cuv, 1.0), 0.0) : vec4(0.0);
            vec4 lim = vec4(float(nLayers));
            c0 *= vec4(lessThan(vec4(0.0, 1.0, 2.0, 3.0), lim));
            c1 *= vec4(lessThan(vec4(4.0, 5.0, 6.0, 7.0), lim));
            float sum = dot(c0, vec4(1.0)) + dot(c1, vec4(1.0));
            if (sum > 1.0e-4) {
                w0 = c0 / sum;
                w1 = c1 / sum;
            }
        }
        if (fa_t_r0.z > 0.0) {
            vec4 h0 = vec4(fa_t_height_of(0, w0.x, i, duvx, duvy), fa_t_height_of(1, w0.y, i, duvx, duvy),
                           fa_t_height_of(2, w0.z, i, duvx, duvy), fa_t_height_of(3, w0.w, i, duvx, duvy));
            vec4 h1 = vec4(fa_t_height_of(4, w1.x, i, duvx, duvy), fa_t_height_of(5, w1.y, i, duvx, duvy),
                           fa_t_height_of(6, w1.z, i, duvx, duvy), fa_t_height_of(7, w1.w, i, duvx, duvy));
            fa_t_blend_heights(w0, w1, h0, h1, fa_t_r0.z);
        }
        int aMask = int(fa_t_nrm.x + 0.5), nMask = int(fa_t_nrm.y + 0.5);
        vec3 grey = s.albedo;  // a layer without an albedo texture keeps the grey of the MeshRenderer
        vec3 albedo = vec3(0.0), dsum = vec3(0.0);
        float rough = 0.0, metal = 0.0;
        // Unrolled: the Metal GPU compiler crashes on this blend as a loop over a local array.
        fa_t_layer_add(0, w0.x, i, duvx, duvy, grey, aMask, nMask, albedo, dsum, rough, metal);
        fa_t_layer_add(1, w0.y, i, duvx, duvy, grey, aMask, nMask, albedo, dsum, rough, metal);
        fa_t_layer_add(2, w0.z, i, duvx, duvy, grey, aMask, nMask, albedo, dsum, rough, metal);
        fa_t_layer_add(3, w0.w, i, duvx, duvy, grey, aMask, nMask, albedo, dsum, rough, metal);
        fa_t_layer_add(4, w1.x, i, duvx, duvy, grey, aMask, nMask, albedo, dsum, rough, metal);
        fa_t_layer_add(5, w1.y, i, duvx, duvy, grey, aMask, nMask, albedo, dsum, rough, metal);
        fa_t_layer_add(6, w1.z, i, duvx, duvy, grey, aMask, nMask, albedo, dsum, rough, metal);
        fa_t_layer_add(7, w1.w, i, duvx, duvy, grey, aMask, nMask, albedo, dsum, rough, metal);
        s.albedo = albedo;
        s.roughness = rough;
        s.metallic = metal;
        if (nMask != 0) {
            vec3 t0 = normalize(i.world_tangent.xyz - n * dot(n, i.world_tangent.xyz));
            vec3 b0 = cross(n, t0);
            n = normalize(t0 * dsum.x + b0 * dsum.y + n * max(dsum.z, 0.05));
        }
    }
    s.normal = n;
}
// Where the page of `level` of the ground texture that holds the terrain's `uv` is in the atlases (as fa_vt_page of
// mesh_common.glsl, whose table it shares): xy = the atlas uv of one atlas, zw = atlas uv per uv of the terrain.
vec4 fa_t_page(vec2 uv, int level) {
    int base = int(fa_t_g0.x + 0.5);
    int at = base + (level >> 1);
    vec4 head = texelFetch(sampler2D(fa_light_tex, fa_shadow_smp), ivec2(at & 1023, at >> 10), 0);
    vec2 first_across = (level & 1) == 0 ? head.xy : head.zw;
    vec2 size = vec2(max(ivec2(fa_t_g0.yz + 0.5) >> level, ivec2(1)));  // whole numbers, as fa_vt_page
    vec2 page = min(floor(uv * size / 128.0), ceil(size / 128.0) - 1.0);
    int index = int(first_across.x) + int(page.y) * int(first_across.y) + int(page.x);
    int t = base + 8 + (index >> 2);
    vec4 four = texelFetch(sampler2D(fa_light_tex, fa_shadow_smp), ivec2(t & 1023, t >> 10), 0);
    int c = index & 3;
    float value = c == 0 ? four.x : (c == 1 ? four.y : (c == 2 ? four.z : four.w));
    float entry = max(value - 1.0, 0.0);
    float held = floor(entry / 4096.0);
    float rest = entry - held * 4096.0;
    float slot_y = floor(rest / 64.0);
    vec2 slot = vec2(rest - slot_y * 64.0, slot_y);
    int held_level = int(held);
    vec2 held_size = vec2(max(ivec2(fa_t_g0.yz + 0.5) >> held_level, ivec2(1)));
    vec2 held_page = min(vec2(ivec2(page + 0.5) >> max(held_level - level, 0)), ceil(held_size / 128.0) - 1.0);
    vec2 inside = clamp(uv * held_size - held_page * 128.0, vec2(-3.5), vec2(131.5));
    return vec4((slot * 136.0 + 4.0 + inside) / fa_t_g0.w, held_size / fa_t_g0.w);
}
// One level of the ground texture: the three records of its page (ground.glsl). The atlas of the first two is twice as wide.
void fa_t_taps(vec2 uv, vec2 dx, vec2 dy, int level, out vec4 a, out vec4 b, out vec4 c) {
    vec4 at = fa_t_page(uv, level);
    vec2 gx = dx * at.zw, gy = dy * at.zw;
    vec2 half_x = vec2(0.5, 1.0);
    a = textureGrad(sampler2D(fa_tex, fa_smp), at.xy * half_x, gx * half_x, gy * half_x);
    b = textureGrad(sampler2D(fa_tex, fa_smp), at.xy * half_x + vec2(0.5, 0.0), gx * half_x, gy * half_x);
    c = textureGrad(sampler2D(fa_mr_tex, fa_smp), at.xy, gx, gy);
}
// The point's look from the ground texture into `g`. Returns the share of the look the layers must still be blended for:
// past the finest level (magnified) they fade back in over one level, so there is no step where the pages' resolution ends.
// What a road or a decal covered keeps the pages: the layers must not show through it.
float fa_t_ground(in SurfaceInput i, inout Surface g, float biasScale) {
    vec2 uv = i.uv * fa_t_g1.xy + 0.5;
    // uv of the terrain per pixel, and the same in texels of level 0.
    vec2 dx = dFdx(i.uv) * fa_t_g1.xy * biasScale, dy = dFdy(i.uv) * fa_t_g1.xy * biasScale;
    vec2 a = dx * fa_t_g0.yz, b = dy * fa_t_g0.yz;
    float la = dot(a, a), lb = dot(b, b);
    float level = 0.5 * log2(max(max(min(la, lb), max(la, lb) / 16.0), 1.0e-8));
    float lv = clamp(level, 0.0, fa_t_g1.w - 1.0);
    float low = floor(lv);
    float w = lv - low;
    vec4 ra, rb, rc;
    fa_t_taps(clamp(uv, vec2(0.0), vec2(1.0)), dx, dy, int(low), ra, rb, rc);
    if (w > 0.0) {
        vec4 ha, hb, hc;
        fa_t_taps(clamp(uv, vec2(0.0), vec2(1.0)), dx, dy, int(low) + 1, ha, hb, hc);
        ra = mix(ra, ha, w);
        rb = mix(rb, hb, w);
        rc = mix(rc, hc, w);
    }
    vec2 n = rb.xy * 2.0 - 1.0;
    // To the tangent frame of the patch, as the layered normal (fa_t_shade).
    g.normal = fa_tangent_normal(i, normalize(vec3(n.x, -n.y, sqrt(max(1.0 - dot(n, n), 0.0)))));
    g.albedo = fa_t_g2.y > 0.5 ? fa_t_fix(ra.rgb, 1.0) : ra.rgb;
    g.roughness = rb.z;
    g.metallic = rc.x;
    g.occlusion = rc.y;
    if (fa_t_g3.x > 0.0) {  // the virtualPages debug view: the colour of the level, black along the edges of its pages
        vec2 inside = mod(clamp(uv, vec2(0.0), vec2(1.0)) * fa_t_g0.yz * exp2(-low), 128.0);
        vec2 to_edge = min(inside, 128.0 - inside);
        vec3 hue = 0.5 + 0.5 * cos(6.2831853 * (vec3(0.0, 0.33, 0.67) + low * 0.19));
        g.albedo = min(to_edge.x, to_edge.y) < 2.0 ? vec3(0.0) : hue;
        return 0.0;
    }
    return clamp(-level, 0.0, 1.0) * (1.0 - rc.z);
}

void surface(in SurfaceInput i, inout Surface s) {
    // The derivatives of the position first: the layers' textures are read inside branches (textureGrad).
    // The texture LOD bias of the frame (fa_mip_bias, mesh_common.glsl): the derivatives scale by 2^bias, which is a bias of the level
    // textureGrad picks. 1 when the frame has none. The control (splat) maps are data at their own resolution: read as they are.
    float biasScale = exp2(fa_mip_bias);
    vec2 duvx = dFdx(i.uv) * biasScale, duvy = dFdy(i.uv) * biasScale;
    // 0..1 across the terrain, 0 at its -X and -Z edge.
    vec2 cuv = i.uv / (fa_t_grid.xy * fa_t_cam.w) + 0.5;
    int nLayers = int(fa_t_nrm.w + 0.5);
    int nSplat = int(fa_t_tex.x + 0.5);
    float layered = 1.0;
    Surface ground = s;
    if (fa_t_g0.x >= 0.0) {
        // The standard surface read its maps from the ground's atlases (they are bound in their place): start over.
        s.albedo = fa_base_color.rgb;
        s.alpha = fa_base_color.a;
        s.roughness = fa_pbr.y;
        s.metallic = fa_pbr.x;
        ground = s;
        layered = fa_t_ground(i, ground, biasScale);
    }
    // One call: the blend is big, and Apple's compiler builds it once.
    if (layered > 0.0) fa_t_shade(i, s, duvx, duvy, cuv, nLayers, nSplat);
    if (layered <= 0.0) {
        s = ground;
    } else if (layered < 1.0) {
        s.albedo = mix(ground.albedo, s.albedo, layered);
        s.normal = normalize(mix(ground.normal, s.normal, layered));
        s.roughness = mix(ground.roughness, s.roughness, layered);
        s.metallic = mix(ground.metallic, s.metallic, layered);
        s.occlusion = mix(ground.occlusion, s.occlusion, layered);
    }
}
#endif
@end

@include mesh_common.glsl

@program terrain vs fs
@program shadow shadow_vs shadow_fs
@program prepass prepass_vs prepass_fs
// The thin G-buffer (M79-P0c, mesh_common.glsl, fa_prepass_fs_main): the albedo and the roughness / metalness, drawn only when something asks.
@program gbuffer prepass_vs gbuffer_fs_plain
