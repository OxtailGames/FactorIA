// The ProbeVolumes, read by the lit pixel (M126.2b; docs/design/ARCHITECTURE_PROBES.md, "Probe volumes on the GPU").
// Included by mesh_common.glsl: fa_pv_globals before the light hooks (fa_baked_keep reads the cover), fa_pv_read after the helpers it
// uses (fa_light_texel, fa_gi_fetch, fa_oct_encode). fa_pv_find needs fa_light_texel alone: volumetric.glsl reads the tables too.
//
// fa_gi_px.y = the first texel of the view's volume region in the light data texture, .z = how many volumes it has (0 = none: nothing
// here runs), .w = 1 for the probeVolumes debug view. The region is five texels a volume, then their tables (probe_volume_gpu.h):
//   [0] the world position of the table's first lattice point (xyz), the spacing of level 0 (w)
//   [1] the root cells per axis (xyz), the level of a root cell (w)
//   [2] where its table starts, in texels from the region's start (x), maxDistance (y), intensity (z)
//   [3], [4] the box of its bricks, in the world as [0] (volumetric.glsl clips its ray to it)
// probe_table_sample / probe_tables_sample (probe_volume_gpu.cpp) are the CPU twin of this file: change them together.

@block fa_pv_globals
vec3 fa_pv_light = vec3(0.0);  // the light the volumes give the fragment toward its normal (irradiance / pi), already times fa_pv_cover
float fa_pv_cover = 0.0;       // the part of the fragment the volumes answer for
vec3 fa_pv_info = vec3(0.0);   // of the finest volume there, for the debug view: level, the share of its 8 probes in use, checker
@end

@block fa_pv_find
// The record texel of the table leaf that holds `rel` (lattice units from the table's origin), 0 = nothing there.
int fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel) {
    float span = float(3 << rootLevel);  // a brick is 3 cells a side
    vec3 c = floor(rel / span);
    if (any(lessThan(c, vec3(0.0))) || any(greaterThanEqual(c, dims))) { return 0; }
    int cell = int(c.x + dims.x * (c.y + dims.y * c.z) + 0.5);
    int code = int(fa_light_texel(base + cell / 4)[cell & 3]);
    vec3 org = c * span;
    int steps = rootLevel + 2;  // down to half a lattice step
    for (int k = 0; k < steps && code > 0; ++k) {
        span *= 0.5;
        vec3 up = step(org + vec3(span), rel);
        org += up * span;
        int child = int(up.x + 2.0 * up.y + 4.0 * up.z + 0.5);
        code = int(fa_light_texel(base + code + child / 4)[child & 3]);
    }
    return code < 0 ? -code : 0;
}
@end

@block fa_pv_read
// One volume toward n: rgb = its light (irradiance / pi), a = how much of the fragment it answers for. v: toward the camera.
vec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info) {
    spacing = 0.0;
    info = vec3(0.0);
    vec4 h0 = fa_light_texel(region + 5 * vol);
    vec4 h1 = fa_light_texel(region + 5 * vol + 1);
    vec4 h2 = fa_light_texel(region + 5 * vol + 2);
    float minSpacing = max(h0.w, 1.0e-4);
    vec3 g = (fa_world_pos - h0.xyz) / minSpacing;  // lattice units
    int base = region + int(h2.x + 0.5);
    int rec = fa_pv_find(base, g, h1.xyz, int(h1.w + 0.5));
    if (rec == 0) { return vec4(0.0); }
    // The point the probes see: pushed off the surface.
    vec3 seen = g + (n * 0.8 + v * 0.2) * 0.2;
    vec4 head = fa_light_texel(base + rec);
    bool list = head.x < 0.0;  // no brick holds the point: the bricks within a cell of it
    int count = list ? min(int(head.y + 0.5), 8) : 1;
    float b0 = 0.282094792;
    float b1 = 0.325735008 * n.y;
    float b2 = 0.325735008 * n.z;
    float b3 = 0.325735008 * n.x;
    float b4 = 0.273137108 * n.x * n.y;
    float b5 = 0.273137108 * n.y * n.z;
    float b6 = 0.078847891 * (3.0 * n.z * n.z - 1.0);
    float b7 = 0.273137108 * n.x * n.z;
    float b8 = 0.136568554 * (n.x * n.x - n.y * n.y);
    vec3 acc = vec3(0.0);
    float weights = 0.0;
    float pulls = 0.0;
    float reach = 0.0;
    float strongest = 0.0;
    int probes = 8 + int(h2.w);  // h2.w is 0: a bound the compiler cannot unroll (see fa_gi_grid)
    for (int i = 0; i < count; ++i) {
        int at = list ? int(fa_light_texel(base + rec + 1 + i / 4)[i & 3]) : rec;
        vec4 brick = head;  // without a list the leaf IS the brick
        if (list) { brick = fa_light_texel(base + at); }
        int code = int(brick.x + 0.5);  // the level, and above it what the loop may leave out (probe_volume_gpu.h)
        int level = code & 15;
        float cell = float(1 << level);
        bool open = !list && (code & 16) != 0;  // a listed brick is read from up to a cell outside
        bool still = (code & 32) != 0;
        vec3 spot = g;
        float within = 1.0;
        float pull = 1.0;
        if (list) {
            vec3 q = clamp(spot, brick.yzw, brick.yzw + vec3(3.0 * cell));
            within = 1.0 - length(spot - q) / cell;
            spot = q;
            if (!(within > 0.0)) { continue; }
            float away = 1.0 - within;
            pull = within / max(away * away, 1.0e-10);
        } else {
            spacing = minSpacing * cell;
            info.x = float(level);
        }
        reach = max(reach, within);
        pulls += pull;
        vec3 local = (spot - brick.yzw) / cell;
        vec3 i0 = clamp(floor(local), vec3(0.0), vec3(2.0));
        vec3 f = clamp(local - i0, vec3(0.0), vec3(1.0));
        vec3 here = vec3(0.0);
        float total = 0.0;
        float present = 0.0;
        vec4 blocks = vec4(-1.0);  // of the two probes along x: they share a texel
        for (int k = 0; k < probes; ++k) {
            vec3 d = vec3(float(k & 1), float((k >> 1) & 1), float((k >> 2) & 1));
            float w = (d.x > 0.5 ? f.x : 1.0 - f.x) * (d.y > 0.5 ? f.y : 1.0 - f.y) * (d.z > 0.5 ? f.z : 1.0 - f.z);
            vec3 p = i0 + d;
            int idx = int(p.x + 4.0 * p.y + 16.0 * p.z + 0.5);
            if ((k & 1) == 0) { blocks = fa_light_texel(base + at + 1 + idx / 4); }
            int blk = int(blocks[idx & 3]);
            if (blk >= 0) { present += 0.125; }
            if (!(w > 0.0) || blk < 0) { continue; }
            vec2 org = vec2(float(blk % 102) * 10.0, 1024.0 + float(blk / 102) * 11.0);  // gi_block_origin
            vec3 moved = vec3(0.0);  // how far the bake moved the probe
            if (!still) { moved = fa_gi_fetch(org + vec2(9.5, 10.5)).rgb; }
            vec3 toPoint = (seen - (brick.yzw + p * cell)) * minSpacing - moved;
            float dist = length(toPoint);
            if (dist > 1.0e-4) {
                vec3 dir = toPoint / dist;
                float back = max(0.0001, (1.0 - dot(dir, n)) * 0.5);
                w *= back * back;
                if (!open) {
                    vec2 mom = fa_gi_fetch(org + vec2(1.0) + (fa_oct_encode(dir) * 0.5 + vec2(0.5)) * 8.0).rg;
                    float dn = min(dist / h2.y, 1.0);
                    if (dn > mom.x) {
                        float variance = max(mom.y - mom.x * mom.x, 0.0);
                        float dd = dn - mom.x;
                        float cheb = variance / max(variance + dd * dd, 1.0e-12);
                        w *= cheb * cheb * cheb;
                    }
                }
            }
            if (!(w > 0.0)) { continue; }
            vec2 shRow = org + vec2(0.5, 10.5);
            // The nine coefficients' 27 values one after another in seven texels (probe_volume_pack_sh).
            vec4 s0 = fa_gi_fetch(shRow);
            vec4 s1 = fa_gi_fetch(shRow + vec2(1.0, 0.0));
            vec4 s2 = fa_gi_fetch(shRow + vec2(2.0, 0.0));
            vec4 s3 = fa_gi_fetch(shRow + vec2(3.0, 0.0));
            vec4 s4 = fa_gi_fetch(shRow + vec2(4.0, 0.0));
            vec4 s5 = fa_gi_fetch(shRow + vec2(5.0, 0.0));
            vec4 s6 = fa_gi_fetch(shRow + vec2(6.0, 0.0));
            vec3 irr = s0.rgb * b0 + vec3(s0.a, s1.rg) * b1 + vec3(s1.ba, s2.r) * b2 + s2.gba * b3 + s3.rgb * b4 +
                       vec3(s3.a, s4.rg) * b5 + vec3(s4.ba, s5.r) * b6 + s5.gba * b7 + s6.rgb * b8;
            here += irr * w;
            total += w;
        }
        if (!(total > 1.0e-5)) { continue; }
        float share = pull * smoothstep(0.0, 0.02, total);
        if (!(share > 0.0)) { continue; }
        acc += here * (share / total);
        weights += share;
        if (!list || share > strongest) {
            info.y = present;
            info.z = mod(dot(floor(local), vec3(1.0)), 2.0);
        }
        if (list && share > strongest) {
            strongest = share;
            spacing = minSpacing * cell;
            info.x = float(level);
        }
    }
    if (!(weights > 0.0)) { return vec4(0.0); }
    return vec4(max(acc / weights, vec3(0.0)) * h2.z, reach * (weights / pulls));
}

// The volumes that answer a fragment are kept in eight slots of their own, finest first (of two as fine, the first volume): no
// array indexed by a variable (FXC and WARP). fa_pv_sift puts `one` in its place, moving what was there and after it down.
void fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving) {
    if (!moving && !(spacing < slotSpacing)) { return; }
    vec4 light = slot;
    float at = slotSpacing;
    slot = one;
    slotSpacing = spacing;
    one = light;
    spacing = at;
    moving = true;
}

// One slot over what the finer ones left (probe_light_at); an empty slot covers nothing.
void fa_pv_over(vec4 layer, inout vec3 acc, inout float left) {
    float w = left * layer.a;
    if (!(left > 1.0e-3) || !(w > 0.0)) { return; }
    acc += layer.rgb * w;
    left -= w;
}

// Sets fa_pv_light and fa_pv_cover: the finest brick at the fragment first, each volume taking its cover of what the ones before
// left.
void fa_pv_apply(vec3 n, vec3 v) {
    int region = int(fa_gi_px.y + 0.5);
    int count = int(fa_gi_px.z + 0.5);
    vec4 f0 = vec4(0.0), f1 = vec4(0.0), f2 = vec4(0.0), f3 = vec4(0.0), f4 = vec4(0.0), f5 = vec4(0.0), f6 = vec4(0.0), f7 = vec4(0.0);
    float s0 = 1.0e30, s1 = 1.0e30, s2 = 1.0e30, s3 = 1.0e30, s4 = 1.0e30, s5 = 1.0e30, s6 = 1.0e30, s7 = 1.0e30;
    for (int i = 0; i < count && i < 8; ++i) {
        float spacing;
        vec3 info;
        vec4 one = fa_pv_volume(region, i, n, v, spacing, info);
        if (!(one.a > 0.0)) { continue; }
        if (spacing < s0) { fa_pv_info = info; }
        if (count == 1) {  // nothing to order: the one volume of almost every scene skips the slots
            f0 = one;
            continue;
        }
        bool moving = false;
        fa_pv_sift(f0, s0, one, spacing, moving);
        fa_pv_sift(f1, s1, one, spacing, moving);
        fa_pv_sift(f2, s2, one, spacing, moving);
        fa_pv_sift(f3, s3, one, spacing, moving);
        fa_pv_sift(f4, s4, one, spacing, moving);
        fa_pv_sift(f5, s5, one, spacing, moving);
        fa_pv_sift(f6, s6, one, spacing, moving);
        fa_pv_sift(f7, s7, one, spacing, moving);
    }
    float left = 1.0;
    vec3 acc = vec3(0.0);
    fa_pv_over(f0, acc, left);
    fa_pv_over(f1, acc, left);
    fa_pv_over(f2, acc, left);
    fa_pv_over(f3, acc, left);
    fa_pv_over(f4, acc, left);
    fa_pv_over(f5, acc, left);
    fa_pv_over(f6, acc, left);
    fa_pv_over(f7, acc, left);
    fa_pv_light = acc;
    fa_pv_cover = 1.0 - left;
}

// What a rough surface's reflection of its surroundings keeps where the volumes answer: they hold no directions sharp enough to
// reflect, so it is darkened by how much less light they see than the sky and the reflection probes send (never brightened).
float fa_pv_reflect(vec3 n, float roughness) {
    float k = fa_pv_cover * smoothstep(0.2, 0.7, roughness);
    if (!(k > 0.0)) { return 1.0; }
    vec3 luma = vec3(0.2126, 0.7152, 0.0722);
    float inside = dot(fa_pv_light, luma) / fa_pv_cover;
    float open_air = dot(fa_ambient_light(n), luma);
    return mix(1.0, clamp(inside / max(open_air, 1.0e-4), 0.0, 1.0), k);
}

// The probeVolumes debug view: green, yellow, orange, red = the level of the brick read (finest first); the checker is the probe
// cells; toward magenta = probes not in use (inside geometry, or their blocks not loaded); dark = no volume answers here.
vec3 fa_pv_debug(vec3 color) {
    if (fa_gi_px.w < 0.5) { return color; }
    if (!(fa_pv_cover > 0.0)) { return color * 0.2; }
    int level = int(fa_pv_info.x + 0.5);
    vec3 paint = level == 0 ? vec3(0.1, 0.8, 0.2)
                            : (level == 1 ? vec3(0.9, 0.8, 0.1) : (level == 2 ? vec3(0.95, 0.45, 0.1) : vec3(0.9, 0.12, 0.1)));
    paint *= 0.75 + 0.25 * fa_pv_info.z;
    paint = mix(vec3(0.9, 0.1, 0.9), paint, fa_pv_info.y);
    return mix(color * 0.2, paint, 0.25 + 0.6 * fa_pv_cover);
}
@end
