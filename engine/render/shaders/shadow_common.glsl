// The shadow sampling of the mesh fragment shaders: the cascaded shadow of the directional light, shared by the engine's own light loop
// (mesh_common.glsl: fa_shadow_factor) and by the full-shader template (mesh_full_common.glsl: fa_shadow). Included with
// `@include_block fa_shadow_common` after the fragment head has declared the shadow atlas and its sampler (the macros FA_SHADOW_TEX and
// FA_SHADOW_SMP name them: the engine's meshes and the full-shader template use different names) and fa_pbr. Not compiled on its own.
//
// M73.2a: the shadow map is one 2D atlas (R32F, the fragment's depth 0..1 over the cascade's depth range) that holds one tile per cascade
// of the sun, the faces of the point lights and the maps of the spot lights (M73.2b). The CPU side (shadow_cascades.h,
// Renderer::Impl::shadow_bounds / scene_uniforms in renderer_draw.cpp) cuts the camera's view into cascades, fits a stable map to each
// and fills the block below; this block picks the cascade of a fragment, blends two at the seam and filters (hard, PCF or PCSS).
// fa_shadow_local does the same for a point or spot light: its record in the light data texture (light_data.glsl, "the shadow region")
// names its tiles, the face of a cube is chosen by the major axis, and the one filter below (fa_shadow_filter) reads the tile.
// docs/design/ARCHITECTURE_RENDERING_LIGHTING.md, "The shadow atlas".
// The face of a cube a direction falls in: the axis of its largest component (ties to the lower face), 0..5 = +X -X +Y -Y +Z -Z. The
// ONE selection of the shadows of a point light (fa_shadow_local), of the cookie of a point light (fa_light_sample_n, light_data.glsl)
// and of the volumetric march; the CPU's is cube_face_of (local_shadows.cpp). A block of its own, included BEFORE fa_light_data (which
// needs it) by the mesh templates and by volumetric.glsl, which includes no light_data.
@block fa_cube_face
int fa_cube_face(vec3 d) {
    vec3 a = abs(d);
    return (a.x >= a.y && a.x >= a.z) ? (d.x > 0.0 ? 0 : 1) : (a.y >= a.z ? (d.y > 0.0 ? 2 : 3) : (d.z > 0.0 ? 4 : 5));
}
// (right, up, forward) of a vector in a cube face's frame: the table of cube_face_basis (local_shadows.cpp).
vec3 fa_vsm_face_coords(int face, vec3 v) {
    if (face == 0) { return vec3(v.z, v.y, v.x); }
    if (face == 1) { return vec3(-v.z, v.y, -v.x); }
    if (face == 2) { return vec3(v.x, v.z, v.y); }
    if (face == 3) { return vec3(v.x, -v.z, -v.y); }
    if (face == 4) { return vec3(-v.x, v.y, v.z); }
    return vec3(v.x, v.y, -v.z);
}
@end

@block fa_shadow_common
layout(binding=7) uniform fa_shadows {
    mat4 fa_shadow_mat[4];      // cascade i: world position -> (u, v) in the atlas texture and depth 0..1 over the cascade's depth range
    vec4 fa_shadow_rect[4];     // cascade i: its tile in the atlas texture, (umin, vmin, umax, vmax), a texel smaller on every side
    vec4 fa_shadow_info[4];     // cascade i: x = metres per texel, y = metres between its near and far plane
    vec4 fa_shadow_split;       // where each cascade ends: the distance along the camera's forward axis (0 for the cascades not used)
    vec4 fa_shadow_cfg;         // x = cascades or page levels (0 = no shadow this frame), y = blend fraction of a cascade, z = filter (0 pcf, 1 hard, 2 pcss),
                                // w = tan of the light's angular radius (pcss)
    vec4 fa_shadow_bias;        // x = depth bias in metres (0 = automatic), y = normal bias in metres (0 = automatic), zw = one texel of the atlas in u, v
    vec4 fa_shadow_eye;         // xyz = the camera's position, w = 1 when the cascade debug view is on
    vec4 fa_shadow_fwd;         // xyz = the camera's forward axis, w = where the first cascade starts (distance along it)
    vec4 fa_shadow_lcfg;        // x = 1 + the first texel of the local lights' shadow region of the light data texture (0 = none),
                                // y = 1 + the first texel of the sun's page table there (virtual shadow maps; 0 = cascades)
    // The pages of the sun (virtual shadow maps; zeros with cascades): what finds a position's page.
    vec4 fa_vsm_win[12];        // level i: xy = its window's corner in light metres from the world's origin, zw = that corner's page, wrapped
    vec4 fa_vsm_ax;             // the light's right axis, w = the depth along the light where the maps start
    vec4 fa_vsm_ay;             // its up axis, w = one over the depth range
    vec4 fa_vsm_az;             // its forward axis, w = pages per row of the atlas
    vec4 fa_vsm_sel;            // how a level is chosen (x, y = a pixel's width is x * depth + y metres, z = bias in levels, w = the coarsest)
    vec4 fa_vsm_atlas;          // xy = the atlas's size in texels, z = the depth range in metres
};

float fa_shadow_rmax = 16.0;  // the widest blur of fa_shadow_filter in texels (a page of a virtual map keeps a guard of 4)
float fa_shadow_want = 0.0;   // the blur the last pcss asked for, in texels
int fa_vsm_level = -1;        // the level of the pages the last shadow was read from (the debug view; a light's mip), and
float fa_vsm_fresh = 0.0;     // whether this picture drew that page

// A rotation per pixel that no neighbour shares (interleaved gradient noise): the same in every frame, so a still picture never shimmers.
// It is a function of gl_FragCoord, whose y runs the other way on OpenGL than on Metal and D3D11, so the pattern (not its quality) is
// mirrored between those backends. The kernels are the Vogel disk, never random.
#ifndef FA_FRAG_XY  // mesh_common.glsl starts it again at the right eye's half of a one-pass picture
#define FA_FRAG_XY gl_FragCoord.xy
#endif
float fa_shadow_noise() {
    return fract(52.9829189 * fract(dot(FA_FRAG_XY, vec2(0.06711056, 0.00583715))));
}
// The Vogel disk: point k of n is at radius sqrt((k + 0.5) / n) and angle k * golden angle + phi. The loops below step through it by turning
// the direction (cos, sin) by the golden angle (cos = FA_VOGEL_STEP.x, sin = FA_VOGEL_STEP.y) instead of calling cos and sin for every tap;
// they start from (cos phi, sin phi), computed once per pixel.
const vec2 FA_VOGEL_STEP = vec2(-0.7373688782616119, 0.675490294061441);
vec2 fa_shadow_vogel_turn(vec2 d) {
    return vec2(d.x * FA_VOGEL_STEP.x - d.y * FA_VOGEL_STEP.y, d.y * FA_VOGEL_STEP.x + d.x * FA_VOGEL_STEP.y);
}
// The end of cascade i (a vector is not indexed by a variable: legacy targets cannot flatten it).
float fa_shadow_split_at(int i) {
    return i == 0 ? fa_shadow_split.x : (i == 1 ? fa_shadow_split.y : (i == 2 ? fa_shadow_split.z : fa_shadow_split.w));
}
// The depth stored in the tile at uv (clamped into the tile: a filter never reads the neighbour's map).
float fa_shadow_depth(vec2 uv, vec4 rect) {
    uv = clamp(uv, rect.xy, rect.zw);
    return textureLod(sampler2D(FA_SHADOW_TEX, FA_SHADOW_SMP), uv, 0.0).r;  // explicit LOD: no gradients inside loops (HLSL X3570)
}

// What a tile stores is turned into the unit the receiver is compared in. The cascades store their depth over the cascade's range as it is
// (conv.x = 0); a perspective tile of a point or spot light stores the window depth z of a projection with near plane conv.y and far plane
// conv.z, which is metres along the tile's axis after c = n * f / (f - z * (f - n)).
float fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv) {
    float z = fa_shadow_depth(uv, rect);
    return conv.x < 0.5 ? z : conv.y * conv.z / (conv.z - z * (conv.z - conv.y));
}

// The filter of every shadow map: the fraction of light (1 lit) at uv of the tile `rect`, for a receiver at depth zr (bias taken off),
// in the unit of the tile's depth: `unit` metres each (the cascade's range; 1 for a perspective tile, whose unit is the metre). texel_m is
// the width of a texel at the receiver in metres, `plane` how much deeper the surface gets per texel to the side, `reach` how far in
// metres PCSS looks for casters, `k` the tangent of the light's angular size (pcss). mode: 0 pcf, 1 hard, 2 pcss. `need`: a try at
// a coarser page is kept only for a penumbra wider than this many texels; a narrower one returns 1 after the blocker search,
// without the taps of the blur (-1: always filter).
float fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode,
                       float k, float need) {
    vec2 texel_uv = fa_shadow_bias.zw;
    if (mode == 1) {  // hard: one tap
        return (zr <= fa_shadow_fetch(uv, rect, conv)) ? 1.0 : 0.0;
    }
    float phi = fa_shadow_noise() * 6.2831853;
    vec2 dir = vec2(cos(phi), sin(phi));  // the first tap's direction; the taps turn it by the golden angle
    float radius = 1.5;  // pcf: a small fixed blur, in texels
    if (mode == 2) {
        // PCSS: find the casters in front of the receiver, take their mean depth, and size the blur by the distance to them.
        // A negative k is an area light's emitter size in metres (fa_shadow_local): the penumbra is that size times the distance
        // between the blocker and the receiver over the distance from the light to the blocker, a ratio of the tangent form below.
        float ks = k < 0.0 ? -k / max(zr, 0.1) : k;
        float search = clamp(ks * reach / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));
        fa_shadow_want = 0.0;
        float sum = 0.0;
        float cnt = 0.0;
        for (int i = 0; i < 16; i++) {
            float r = sqrt((float(i) + 0.5) / 16.0) * search;
            float d = fa_shadow_fetch(uv + dir * (r * texel_uv), rect, conv);
            if (d < zr - r * plane) { sum += d; cnt += 1.0; }
            dir = fa_shadow_vogel_turn(dir);
        }
        if (cnt < 0.5) { return 1.0; }
        float mean_d = sum / cnt;
        float penumbra_m = max(zr - mean_d, 0.0) * unit * (k < 0.0 ? -k / max(mean_d, 0.05) : k);
        fa_shadow_want = penumbra_m / texel_m;
        if (fa_shadow_want <= need) { return 1.0; }
        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);
        dir = vec2(cos(phi), sin(phi));  // the search turned it: the filter starts again from the pixel's rotation
    }
    float lit = 0.0;
    int taps = mode == 2 ? 24 : 16;
    for (int i = 0; i < taps; i++) {
        float r = sqrt((float(i) + 0.5) / float(taps)) * radius;
        float d = fa_shadow_fetch(uv + dir * (r * texel_uv), rect, conv);
        lit += (zr - r * plane <= d) ? 1.0 : 0.0;
        dir = fa_shadow_vogel_turn(dir);
    }
    return lit / float(taps);
}

// Where a receiver lands in one map of the sun, a cascade or a page: what fa_shadow_filter needs. `z` is (the receiver's depth with
// the bias taken off, metres per texel, metres of the depth range, how much deeper the surface gets per texel to the side).
// Cascade ci: false when the position is outside its map.
bool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, out vec4 rect, out vec4 z) {
    vec4 info = fa_shadow_info[ci];
    float texel_m = info.x;
    float range = max(info.y, 1e-3);
    float nl = clamp(dot(n, l), 0.0, 1.0);
    float sin_t = sqrt(1.0 - nl * nl);
    float slope = min(sin_t / max(nl, 0.2), 4.0);  // tan of the angle between the normal and the light, capped
    // The normal offset moves the position off the surface by what a texel of the map can be wrong by; the depth bias covers the rest.
    float nbias = fa_shadow_bias.y > 0.0 ? fa_shadow_bias.y : 1.5 * texel_m;
    vec3 p = (fa_shadow_mat[ci] * vec4(world + n * (nbias * sin_t), 1.0)).xyz;
    rect = fa_shadow_rect[ci];
    uv = p.xy;
    z = vec4(0.0);
    if (p.x < rect.x || p.x > rect.z || p.y < rect.y || p.y > rect.w || p.z > 1.0) { return false; }
    float bias_m = (fa_shadow_bias.x > 0.0 ? fa_shadow_bias.x : 1.5 * texel_m) * (1.0 + 0.5 * slope);
    z = vec4(p.z - bias_m / range, texel_m, range, texel_m * min(slope, 3.0) * 0.5 / range);
    return true;
}

// ---- virtual shadow maps of the sun ----
// The map is a clipmap of pages (renderer_vsm.cpp, shadow_pages.h): 12 levels of 64 x 64 pages of 128 texels, level 0 with
// pages of 0.125 m and each twice as wide as the one before. The levels' windows, the light's axes, the choice of a level
// and the atlas are in the block above (fa_vsm_*). The table follows the light data, one row of 1024 texels per level:
// per page the drawn page of that place at that level or else at the nearest coarser one (slot + 1 + its level * 16384;
// 0 = none; + 16384 * 16 in the debug view when this picture drew it). vsm.glsl chooses the levels it marks in the same way.
vec4 fa_vsm_texel(int i) { return fa_light_texel(int(fa_shadow_lcfg.y + 0.5) - 1 + i); }

// The table's entry of one place of a level's window.
float fa_vsm_entry(int level, int entry) {
    vec4 e = fa_vsm_texel(1024 * level + (entry >> 2));
    int c = entry & 3;
    return c == 0 ? e.x : (c == 1 ? e.y : (c == 2 ? e.z : e.w));
}

// The corner (xy) and the side (z) of the page of level `got` that holds the page `page` of the finer `level`: the two
// corners are whole numbers of pages of `level` apart.
vec4 fa_vsm_ancestor(int level, int got, vec2 page) {
    vec4 win = fa_vsm_win[level];
    vec4 up = fa_vsm_win[got];
    float page_m = 0.125 * exp2(float(level));
    float wider = exp2(float(got - level));
    vec2 held = floor((page + floor((win.xy - up.xy) / page_m + vec2(0.5))) / wider);
    return vec4(up.xy + held * (page_m * wider), page_m * wider, 0.0);
}

// The drawn page that holds a place of the light's plane, of `level` or else of the nearest coarser one (the table's entry
// names it: write_page_table), so one read finds what is there. xy = the page's corner on the plane, z = its side in
// metres, w = the entry (slot + 1, its level << 14, and 1 << 18 in the debug view when this picture drew it), or -2 when the
// window of `level` does not hold the place, -1 when nothing is drawn there at this level or a coarser one.
vec4 fa_vsm_page_at(int level, vec2 at) {
    vec4 win = fa_vsm_win[level];
    float page_m = 0.125 * exp2(float(level));
    vec2 page = floor((at - win.xy) / page_m);
    if (page.x < 0.0 || page.y < 0.0 || page.x >= 64.0 || page.y >= 64.0) { return vec4(0.0, 0.0, 1.0, -2.0); }
    ivec2 w = (ivec2(win.zw + vec2(0.5)) + ivec2(page)) & ivec2(63);
    float stored = fa_vsm_entry(level, w.y * 64 + w.x);
    if (stored < 0.5) { return vec4(0.0, 0.0, 1.0, -1.0); }
    int got = (int(stored + 0.5) >> 14) & 15;
    if (got != level) { return vec4(fa_vsm_ancestor(level, got, page).xyz, stored); }
    return vec4(win.xy + page * page_m, page_m, stored);
}

// What the filter reads of the page fa_vsm_page_at found, for a = (the position on the light's plane, the normal on it) and
// b = (the position's depth along the light, the normal's, the sine and the slope of the light on the surface), which are
// computed once per pixel. Returns the level of the page. Metal keeps it a call (metal_out_of_line, shader_cache.h).
int fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z) {
    int bits = int(found.w + 0.5);
    float page_m = found.z;
    int slot = (bits & 16383) - 1;
    int per_row = int(fa_vsm_az.w + 0.5);
    float texel_m = page_m / 128.0;  // the bias and the normal offset follow the texel that is read
    float nbias = fa_shadow_bias.y > 0.0 ? fa_shadow_bias.y : 1.5 * texel_m;
    float off = nbias * b.z;
    // The offset position in the page of the surface: it can leave it by the guard's width, never more.
    vec2 local = (a.xy + a.zw * off - found.xy) / page_m;
    local = clamp(local * 128.0, vec2(-4.0), vec2(132.0));
    vec2 origin = vec2(float(slot - (slot / per_row) * per_row), float(slot / per_row)) * 136.0 +
                  vec2(4.0, 4.0);
    uv = (origin + local) / fa_vsm_atlas.xy;
    rect = vec4((origin - vec2(3.5)) / fa_vsm_atlas.xy, (origin + vec2(131.5)) / fa_vsm_atlas.xy);
    float range = max(fa_vsm_atlas.z, 1e-3);
    float bias_m = (fa_shadow_bias.x > 0.0 ? fa_shadow_bias.x : 1.5 * texel_m) * (1.0 + 0.5 * b.w);
    float zr = clamp((b.x + b.y * off - fa_vsm_ax.w) * fa_vsm_ay.w, 0.0, 1.0) - bias_m / range;
    z = vec4(zr, texel_m, range, texel_m * min(b.w, 3.0) * 0.5 / range);
    fa_vsm_fresh = float(bits >> 18);
    return (bits >> 14) & 15;
}

// ---- virtual shadow maps of the point, spot and area lights ----
// Their pages live in the same atlas as the sun's (shadow_light_pages.h): a face of a light is a pyramid of pages, 32 x 32 of
// them at mip 0 and one at mip 5. The record of such a light is in the shadow region like an atlas record: (kind 3 = one face,
// 4 = a cube; the fade distance; the filter; the softness), (depth bias, normal bias, level bias, its place in the marks),
// (near, far, metres per texel of mip 0 at distance 1, tan of the face's half angle), one texel per face (the first texel of
// its table, the finest mip in it or -1 = no page, the finest mip the light draws), and for one face its right, up and
// forward axes. A table lists, from that finest mip to mip 5, the drawn page of every place (slot + 1 + its mip * 16384, the
// same entry as the sun's table; a place with no page of its own holds the coarser one's; 0 = none).

// What the filter reads of the drawn page of a face that holds q (the position in the face's frame) at mip `want` or coarser:
// face = (its table's first texel, the finest mip in the table, tan of the half angle, unused), dq = the normal offset's
// direction in the face's frame, biases = (depth bias, normal bias, slope, unused). z = (the receiver's distance along the
// face's axis with the bias taken off, metres per texel, how much deeper the surface gets per texel to the side, 0).
// Returns the page's mip, or -1 when nothing is drawn there. Metal keeps it a call (metal_out_of_line, shader_cache.h).
int fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z) {
    uv = vec2(0.0);
    rect = vec4(0.0);
    z = vec4(0.0);
    int finest = int(face.y + 0.5);
    int mip = want < finest ? finest : want;
    int first = 32 >> finest;
    int n = 32 >> mip;
    vec2 at = q.xy / (2.0 * face.z * q.z) + vec2(0.5);  // the face's uv
    ivec2 page = ivec2(clamp(floor(at * float(n)), vec2(0.0), vec2(float(n - 1))));
    int entry = (first * first - n * n) * 4 / 3 + page.y * n + page.x;
    vec4 e = fa_light_texel(int(face.x + 0.5) + (entry >> 2));
    int c = entry & 3;
    float stored = c == 0 ? e.x : (c == 1 ? e.y : (c == 2 ? e.z : e.w));
    if (stored < 0.5) { return -1; }
    int bits = int(stored + 0.5);
    int got = (bits >> 14) & 15;
    n = 32 >> got;
    page = ivec2(clamp(floor(at * float(n)), vec2(0.0), vec2(float(n - 1))));
    int slot = (bits & 16383) - 1;
    int per_row = int(fa_vsm_az.w + 0.5);
    float texel_m = 2.0 * face.z * q.z / (float(n) * 128.0);  // the bias and the normal offset follow the texel that is read
    float nbias = biases.y > 0.0 ? biases.y : 1.5 * texel_m;
    vec3 p = q + dq * nbias;
    vec2 puv = p.xy / (2.0 * face.z * max(p.z, 1e-4)) + vec2(0.5);
    vec2 local = clamp((puv * float(n) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0));
    vec2 origin = vec2(float(slot - (slot / per_row) * per_row), float(slot / per_row)) * 136.0 +
                  vec2(4.0, 4.0);
    uv = (origin + local) / fa_vsm_atlas.xy;
    rect = vec4((origin - vec2(3.5)) / fa_vsm_atlas.xy, (origin + vec2(131.5)) / fa_vsm_atlas.xy);
    float bias_m = (biases.x > 0.0 ? biases.x : 1.5 * texel_m) * (1.0 + 0.5 * biases.z);
    z = vec4(p.z - bias_m, texel_m, texel_m * min(biases.z, 3.0) * 0.5, 0.0);
    fa_vsm_fresh = float(bits >> 18);
    return got;
}

// The light that reaches a world position from the shadow of the point or spot light li of the light table (1 lit, 0 in shadow); n the
// geometric normal, l the direction to the light. 1 when the light has no shadow map this frame, when the MeshRenderer does not receive
// shadows, and past the light's shadow distance (it fades out over its last quarter). The record of the light is in the shadow region of
// the light data texture: [base + li] = the texel of its record or -1; the record is 2 header texels (kind 1 = one tile, 2 = a cube; the
// fade distance; the filter; the softness k / the biases) and 6 texels per tile (4 rows of the sample matrix, the tile's rectangle, and
// metres per texel at distance 1, the near and far plane); a cube's faces are in the order +X -X +Y -Y +Z -Z. Kinds 3 and 4
// are lights whose shadow is in pages (above): the level is the one whose texels match the pixel's width, and a pcss blur
// wider than a page's guard is read from two levels coarser, as the sun's.
// `lpos` is the light's position (its first texel): the caller knows the light's stride, this file does not.
float fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l) {
    if (fa_pbr.z < 0.5 || fa_shadow_lcfg.x < 0.5) { return 1.0; }
    float at = fa_light_texel(int(fa_shadow_lcfg.x + 0.5) - 1 + li).x;
    if (at < 0.0) { return 1.0; }
    int rec = int(at + 0.5);
    vec4 h0 = fa_light_texel(rec);
    vec4 h1 = fa_light_texel(rec + 1);
    float fade = 1.0;
    if (h0.y > 0.0) {
        fade = 1.0 - smoothstep(0.75 * h0.y, h0.y, length(world - fa_shadow_eye.xyz));
        if (fade <= 0.0) { return 1.0; }
    }
    bool paged = h0.x > 2.5;
    int face = 0;
    if (h0.x > 3.5 || (!paged && h0.x > 1.5)) {  // a cube: the face of the major axis of the direction from the light
        vec3 d = world - lpos;
        face = fa_cube_face(d);
    }
    float nl = clamp(dot(n, l), 0.0, 1.0);
    float sin_t = sqrt(1.0 - nl * nl);
    int mode = int(h0.z + 0.5);
    vec2 uv = vec2(0.0);
    vec4 rect = vec4(0.0);
    vec4 z = vec4(0.0);      // (the receiver's depth less the bias, metres per texel, depth per texel to the side, 0)
    vec2 planes = vec2(0.0);  // the near and far plane of the face
    vec4 page_face = vec4(0.0);  // paged: what fa_vsm_light_lookup takes
    vec4 biases = vec4(0.0);
    vec3 q = vec3(0.0);
    vec3 dq = vec3(0.0);
    int own = 0;  // paged: the mip of the pixel
    bool wide = false;
    int tries = 1;
    if (paged) {
        vec4 h2 = fa_light_texel(rec + 2);  // near, far, metres per texel of mip 0 at distance 1, tan of the half angle
        vec4 held = fa_light_texel(rec + 3 + face);
        if (held.y < -0.5) { return 1.0; }  // no page of this face is drawn
        vec3 v = world - lpos;
        vec3 axis;
        if (h0.x > 3.5) {
            q = fa_vsm_face_coords(face, v);
            dq = fa_vsm_face_coords(face, n) * sin_t;
            axis = fa_vsm_face_coords(face, n);
        } else {
            vec3 right = fa_light_texel(rec + 4).xyz;
            vec3 up = fa_light_texel(rec + 5).xyz;
            vec3 fwd = fa_light_texel(rec + 6).xyz;
            q = vec3(dot(v, right), dot(v, up), dot(v, fwd));
            axis = vec3(dot(n, right), dot(n, up), dot(n, fwd));
            dq = axis * sin_t;
        }
        planes = h2.xy;
        if (q.z < planes.x || q.z > planes.y || abs(q.x) > h2.w * q.z || abs(q.y) > h2.w * q.z) { return 1.0; }
        float na = clamp(axis.z, -1.0, 1.0);
        float nr = abs(dot(n, v)) / max(q.z, 1e-3);
        biases = vec4(h1.x, h1.y, min(sqrt(1.0 - na * na) / max(nr, 0.2), 4.0), 0.0);
        page_face = vec4(held.x, held.y, h2.w, 0.0);
        float d = dot(world - fa_shadow_eye.xyz, fa_shadow_fwd.xyz);
        float footprint = max(fa_vsm_sel.x * d + fa_vsm_sel.y, 0.0);
        float lod = log2(max(footprint / max(h2.z * q.z, 1e-9), 1e-6)) + h1.z;
        own = clamp(int(floor(lod)), int(held.z + 0.5), 5);
        wide = mode == 2 && own < 5;
        tries = wide ? 2 : 1;
        fa_shadow_rmax = 3.5;
    } else {
        int t = rec + 2 + face * 6;
        vec4 r0 = fa_light_texel(t);
        vec4 r1 = fa_light_texel(t + 1);
        vec4 r3 = fa_light_texel(t + 3);
        rect = fa_light_texel(t + 4);
        vec4 tinfo = fa_light_texel(t + 5);  // x = metres per texel at distance 1, y = near plane, z = far plane
        float texel_m = tinfo.x * max(dot(r3, vec4(world, 1.0)), 1e-3);
        float pw0 = max(dot(r3, vec4(world, 1.0)), 1e-3);
        // The depth that is compared is the distance along the tile's AXIS, so how much it changes per texel across the surface is
        // measured against the axis, not against the light's ray: with a = the axis (the xyz of row 3) and r = the ray from the
        // light divided by pw0 (its component along the axis is 1), a plane of normal n has dw/dtexel = texel_m *
        // sqrt(1 - (n.a)^2) / |n.r|. A surface that faces the light at a cube face's diagonal has up to 0.5 where the angle
        // between n and l says 0; one square to the axis has 0.
        vec3 axis = r3.xyz;
        float na = clamp(dot(n, axis), -1.0, 1.0);
        float nr = abs(dot(n, world - lpos)) / pw0;
        float slope = min(sqrt(1.0 - na * na) / max(nr, 0.2), 4.0);
        float nbias = h1.y > 0.0 ? h1.y : 1.5 * texel_m;
        vec4 wp = vec4(world + n * (nbias * sin_t), 1.0);
        float pw = dot(r3, wp);  // the receiver's distance along the tile's axis, in metres
        if (pw < tinfo.y) { return 1.0; }
        uv = vec2(dot(r0, wp), dot(r1, wp)) / pw;
        if (uv.x < rect.x || uv.x > rect.z || uv.y < rect.y || uv.y > rect.w) { return 1.0; }
        float bias_m = (h1.x > 0.0 ? h1.x : 1.5 * texel_m) * (1.0 + 0.5 * slope);
        z = vec4(pw - bias_m, texel_m, texel_m * min(slope, 3.0) * 0.5, 0.0);
        planes = tinfo.yz;
    }
    // ONE call of fa_shadow_filter for both kinds of map, in a loop bound by data (D3D's compiler inlines each call).
    float s = -1.0;
    for (int i = 0; i < tries; i++) {
        int got = 0;
        if (paged) {
            got = fa_vsm_light_lookup(wide ? min(own + 2, 5) : own, page_face, q, dq, biases, uv, rect, z);
            if (got < 0) {
                wide = false;
                continue;
            }
        }
        float need = wide ? 3.5 * exp2(float(own - got)) : -1.0;  // 3.5 texels of the pixel's own mip
        float v = fa_shadow_filter(uv, rect, z.x, z.y, 1.0, planes.y * 0.25, z.z, vec3(1.0, planes.x, planes.y), mode, h0.w, need);
        if (wide) {
            wide = false;
            if (!(v < 1.0)) { continue; }  // nothing in the way, or too sharp a penumbra: the pixel's own mip
        }
        s = v;
        if (paged) { fa_vsm_level = got; }
        break;
    }
    fa_shadow_rmax = 16.0;
    return s < 0.0 ? 1.0 : mix(1.0, s, fade);
}

// The fraction of light that reaches a world position (1 = lit) from the directional light's shadow, n the geometric normal, l the
// direction to the light. 1 when the MeshRenderer does not receive shadows, past the shadow's end, and while no shadow is drawn.
// Cascades: the first that holds the position, blended near its end into the next one (the last fades out into light). Pages: the
// level whose texels match the pixel's width, or the first coarser one that has a page there (the coarsest is always drawn),
// blended near the change of level and faded out at the shadow distance; a pcss blur wider than a page's guard is read from two
// levels coarser. `m` below is a cascade or a level.
float fa_shadow_sun(vec3 world, vec3 n, vec3 l) {
    if (fa_pbr.z < 0.5) { return 1.0; }
    int count = int(fa_shadow_cfg.x + 0.5);
    if (count < 1) { return 1.0; }
    bool paged = fa_shadow_lcfg.y > 0.5;
    float d = dot(world - fa_shadow_eye.xyz, fa_shadow_fwd.xyz);
    if (d > (paged ? fa_shadow_split.x : fa_shadow_split_at(count - 1))) { return 1.0; }
    float blend = fa_shadow_cfg.y;
    int mode = int(fa_shadow_cfg.z + 0.5);
    float t = 0.0;
    int m = 0;       // the map that is read next,
    int end = 0;     // the first one that does not exist
    int tries = 0;   // and the most the loop reads
    int own = 0;     // pages: the level of the pixel
    bool wide = false;
    if (paged) {
        vec4 sel = fa_vsm_sel;
        int coarsest = int(sel.w + 0.5);
        float lod = log2(max((sel.x * d + sel.y) * 1024.0, 1e-6)) + sel.z;  // 1024: texels per metre of level 0
        own = clamp(int(floor(lod)), 0, coarsest);
        if (blend > 0.0 && lod > 0.0 && own < coarsest) { t = clamp((fract(lod) - (1.0 - blend)) / blend, 0.0, 1.0); }
        wide = mode == 2 && own < coarsest;
        m = wide ? min(own + 2, coarsest) : own;
        end = coarsest + 1;
        tries = coarsest + 3;
        fa_shadow_rmax = 3.5;
    } else {
        if (count > 1 && d > fa_shadow_split.x) { m = 1; }
        if (count > 2 && d > fa_shadow_split.y) { m = 2; }
        if (count > 3 && d > fa_shadow_split.z) { m = 3; }
        end = min(count, 4);
        tries = end;
    }
    float s = -1.0;
    float s2 = -1.0;
    int found = -1;
    float found_fresh = 0.0;
    vec4 pa = vec4(0.0);  // pages: what fa_vsm_page_at takes, the same at every level
    vec4 pb = vec4(0.0);
    if (paged) {
        pa = vec4(dot(world, fa_vsm_ax.xyz), dot(world, fa_vsm_ay.xyz), dot(n, fa_vsm_ax.xyz), dot(n, fa_vsm_ay.xyz));
        float nl = clamp(dot(n, l), 0.0, 1.0);
        float sin_t = sqrt(1.0 - nl * nl);
        pb = vec4(dot(world, fa_vsm_az.xyz), dot(n, fa_vsm_az.xyz), sin_t, min(sin_t / max(nl, 0.2), 4.0));
    }
    // One loop with a bound read from the data and ONE call of fa_shadow_filter for both kinds of map: D3D's compiler inlines each
    // call and unrolls a loop of a constant count, so a second call would compile the filter once more.
    for (int i = 0; i < tries; i++) {
        if (m >= end) { break; }
        vec2 uv = vec2(0.0);
        vec4 rect = vec4(0.0);
        vec4 z = vec4(0.0);
        bool has = false;
        bool none = false;  // pages: nothing is drawn here at this level or a coarser one
        if (paged) {
            vec4 held = fa_vsm_page_at(m, pa.xy);
            has = held.w >= 0.0;
            none = held.w > -1.5 && !has;
            if (has) { m = fa_vsm_lookup(held, pa, pb, uv, rect, z); }
        } else {
            has = fa_shadow_cascade_at(m, world, n, l, uv, rect, z);
        }
        float v = -1.0;
        float need = wide ? 3.5 * exp2(float(own - m)) : -1.0;  // 3.5 texels of the pixel's own level
        if (has) { v = fa_shadow_filter(uv, rect, z.x, z.y, z.z, z.z * 0.25, z.w, vec3(0.0), mode, fa_shadow_cfg.w, need); }
        if (wide) {
            wide = false;
            if (!(v >= 0.0 && v < 1.0)) {  // no page, nothing in the way, or too sharp a penumbra: the pixel's own level
                m = own;
                continue;
            }
            s = v;
            found = m;
            found_fresh = fa_vsm_fresh;
            t = 0.0;
            break;
        }
        if (s >= 0.0) {
            s2 = v;
            break;
        }
        if (v < 0.0) {
            m = none ? end : m + 1;
            continue;
        }
        s = v;
        found = m;
        if (paged) {
            found_fresh = fa_vsm_fresh;
            if (m != own) { t = 0.0; }
        } else if (blend > 0.0) {
            float start = m > 0 ? fa_shadow_split_at(m - 1) : fa_shadow_fwd.w;
            float band = blend * max(fa_shadow_split_at(m) - start, 1e-4);
            t = clamp((d - (fa_shadow_split_at(m) - band)) / band, 0.0, 1.0);
        }
        if (t <= 0.0) { break; }
        m++;
    }
    fa_shadow_rmax = 16.0;
    if (paged) {
        fa_vsm_level = found;
        fa_vsm_fresh = found_fresh;
    }
    if (s < 0.0) { return 1.0; }
    if (paged) {
        if (s2 >= 0.0) { s = mix(s, s2, t); }
        float reach = fa_shadow_split.x;
        float band = max(blend, 0.02) * reach;
        return mix(s, 1.0, clamp((d - (reach - band)) / band, 0.0, 1.0));
    }
    if (t > 0.0) {
        float next = found + 1 < count ? (s2 < 0.0 ? s : s2) : 1.0;
        s = mix(s, next, t);
    }
    return s;
}

// The cascade debug view (render.debug_view cascades): the colour tinted by the cascade the position falls in (red, green, blue,
// yellow; grey past the last). With virtual shadow maps (render.debug_view shadowPages) the level of the page that was
// read, six colours that repeat, pale when this picture drew the page. Unchanged while the view is off.
vec3 fa_shadow_debug(vec3 color, vec3 world) {
    if (fa_shadow_eye.w < 0.5) { return color; }
    if (fa_shadow_lcfg.y > 0.5 || fa_vsm_level >= 0) {
        vec3 paint = vec3(0.35);
        if (fa_vsm_level >= 0) {
            int h = fa_vsm_level - (fa_vsm_level / 6) * 6;
            paint = h == 0 ? vec3(1.0, 0.15, 0.1)
                           : (h == 1 ? vec3(0.1, 0.9, 0.2)
                                     : (h == 2 ? vec3(0.15, 0.3, 1.0)
                                               : (h == 3 ? vec3(1.0, 0.9, 0.1)
                                                         : (h == 4 ? vec3(0.9, 0.2, 0.9) : vec3(0.1, 0.9, 0.9)))));
            paint = mix(paint, vec3(1.0), 0.7 * fa_vsm_fresh);
        }
        return mix(color, paint, 0.55);
    }
    int count = int(fa_shadow_cfg.x + 0.5);
    float d = dot(world - fa_shadow_eye.xyz, fa_shadow_fwd.xyz);
    vec3 tint = vec3(0.35);
    if (count > 0 && d <= fa_shadow_split_at(count - 1)) {
        tint = vec3(1.0, 0.15, 0.1);
        if (count > 1 && d > fa_shadow_split.x) { tint = vec3(0.1, 0.9, 0.2); }
        if (count > 2 && d > fa_shadow_split.y) { tint = vec3(0.15, 0.3, 1.0); }
        if (count > 3 && d > fa_shadow_split.z) { tint = vec3(1.0, 0.9, 0.1); }
    }
    return mix(color, tint, 0.55);
}
@end
