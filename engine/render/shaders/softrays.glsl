// shdc-slang: glsl430:metal_macos:metal_ios:metal_sim:hlsl5:spirv_vk
// The software rays (docs/design/ARCHITECTURE_SOFTWARE_RAYS.md; engine/render/src/soft_rays.cpp binds these, soft_world.h writes the
// buffers and has the CPU twin of the march over the pages). Three programs:
//   light   the lit points of the pages listed this frame: one per voxel next to a surface.
//   gather  one ray per 2x2 pixels from the prepass (or, for a debug view, one per pixel from the camera).
//   apply   adds the denoised light to the picture.
// Storage buffers: eight at most per program (the least OpenGL 4.3 promises).
@module softrays

@include light_data.glsl
@image_sample_type soft_sky_tex unfilterable_float
@image_sample_type soft_pre_tex unfilterable_float
@image_sample_type soft_signal_tex unfilterable_float
@image_sample_type soft_alb_tex unfilterable_float
@image_sample_type soft_mat_tex unfilterable_float
@sampler_type soft_smp nonfiltering
@sampler_type soft_apply_smp nonfiltering
@image_sample_type soft_apply_pre_tex unfilterable_float

@block soft_params
layout(binding=1) uniform soft_params {
    vec4 level_min[4];   // xyz = the window's min corner, w = the level's voxel
    vec4 level_base[4];  // xyz = the toroidal base of the page table (0 .. 15)
    vec4 sun_dir;        // xyz = toward the sun, w = 1 when there is one
    vec4 sun_color;
    vec4 ground;         // rgb = the terrain's albedo, w = the least share a new value of a lit point takes (light_cs)
    vec4 ambient;        // rgb = the constant ambient light, w = 1: the sky's spherical harmonics replace it
    vec4 sky;            // xy = the sky's tile in the probe atlas, z = size of the atlas, w = 1 when the atlas is RGBA8
    vec4 flash;          // x = the gain of a lightning flash on the ambient light
    vec4 fog;            // the scene's fog of the lit shader: x = density (0: none), y, z = start and end, w = 1 linear
    vec4 cam;            // see ssao.glsl
    vec4 lean;
    vec4 size;           // xy = size of the camera's images
    vec4 eye;            // the camera
    vec4 to_world0;      // rows of the rotation from view space to the world
    vec4 to_world1;
    vec4 to_world2;
    vec4 misc;           // x = frame (apply_fs: 1 = one value per 2x2 block, spread it), y = debug view (0 none,
                         // 1 fields, 2 clipmap, 3 cache), z = intensity, w = sign of the draw
    vec4 trace;          // x = pixels each way for one ray of the gather: 4 ("on") or 2 ("high"); y (apply_fs) = 1:
                         // rough surfaces reflect the gathered light
    vec4 gloss_top;      // apply_fs: the sky's colour overhead as a surface reflects it, w = 1: there is a skybox
    vec4 gloss_horizon;  // apply_fs: ... and at the horizon
};
@end

@block soft_view
const float SOFT_PI = 3.14159265;

vec3 soft_oct_decode(vec2 e) {
    vec3 n = vec3(e.x, e.y, 1.0 - abs(e.x) - abs(e.y));
    if (n.z < 0.0) {
        n.xy = (1.0 - abs(n.yx)) * vec2(e.x >= 0.0 ? 1.0 : -1.0, e.y >= 0.0 ? 1.0 : -1.0);
    }
    return normalize(n);
}

vec2 soft_tex(vec2 t) {
    return vec2(t.x, mix(t.y, 1.0 - t.y, cam.w));
}

vec3 soft_view_pos(vec2 uv, float d) {
    vec2 ndc = vec2(uv.x * 2.0 - 1.0, 1.0 - 2.0 * uv.y);
    float s = cam.z > 0.5 ? 1.0 : d;
    return vec3(ndc.x * cam.x * s + lean.x * s, ndc.y * cam.y * s + lean.y * s, -d);
}

vec3 soft_to_world(vec3 v) {
    return vec3(dot(to_world0.xyz, v), dot(to_world1.xyz, v), dot(to_world2.xyz, v));
}

// 0 .. 1 from a seed, the same on every backend.
float soft_random(uint seed) {
    uint s = seed * 747796405u + 2891336453u;
    uint w = ((s >> ((s >> 28u) + 4u)) ^ s) * 277803737u;
    return float((w >> 22u) ^ w) * (1.0 / 4294967296.0);
}
@end

@block soft_sky
layout(binding=13) uniform texture2D soft_sky_tex;
layout(binding=0) uniform sampler soft_smp;

// One SH coefficient of the sky's row in the environment atlas.
vec3 soft_sky_coef(int k) {
    vec2 px = sky.xy + vec2(float(k) + 0.5, 128.0 + 2.5);
    vec3 v = textureLod(sampler2D(soft_sky_tex, soft_smp), px / sky.z, 0.0).rgb;
    if (sky.w > 0.5) {
        v = (v * 255.0 - 128.0) * (4.0 / 127.0);
    }
    return v;
}

// The ambient light for a world direction, as the lit shader reads it. The nine reads are written out: the fragment shader of
// the last pass uses this too, and Direct3D's software device takes a loop of texture reads there badly.
vec3 soft_ambient(vec3 n) {
    vec3 a = ambient.rgb;
    if (ambient.w > 0.5) {
        vec3 c[9];
        c[0] = soft_sky_coef(0);
        c[1] = soft_sky_coef(1);
        c[2] = soft_sky_coef(2);
        c[3] = soft_sky_coef(3);
        c[4] = soft_sky_coef(4);
        c[5] = soft_sky_coef(5);
        c[6] = soft_sky_coef(6);
        c[7] = soft_sky_coef(7);
        c[8] = soft_sky_coef(8);
        a = fa_sh_eval(c, n);
    }
    return a * flash.x;
}
@end

// The march: the clipmap's pages, and the instances' own fields close to a surface.
@block soft_trace
struct soft_word { uint v; };
struct soft_cell { uint a; uint b; };
layout(binding=0) readonly buffer soft_table_buf { soft_word data[]; } soft_table;
layout(binding=1) readonly buffer soft_pool_buf { soft_word data[]; } soft_pool;
layout(binding=2) readonly buffer soft_inst_buf { soft_word data[]; } soft_inst;
layout(binding=3) readonly buffer soft_field_buf { soft_word data[]; } soft_field;
layout(binding=4) readonly buffer soft_cache_buf { soft_cell data[]; } soft_cache;

const int SOFT_PAGE_WORDS = 745;
const int SOFT_HEADER_WORDS = 16;
const uint SOFT_TERRAIN = 0xffffu;
const uint SOFT_NONE = 0xfffeu;

int soft_slot(int level, ivec3 page) {
    ivec3 a = (ivec3(level_base[level].xyz) + page) & ivec3(15);
    return int(soft_table.data[level * 4096 + (a.z * 16 + a.y) * 16 + a.x].v);
}

float soft_decode(uint w) {
    return float(w & 0xffffu) * (8.0 / 65535.0) - 4.0;
}

// The finest level whose window holds p, and p in pages from the window's corner; false beyond the last.
bool soft_level(vec3 p, out int level, out vec3 rel) {
    for (int l = 0; l < 4; ++l) {
        vec3 r = (p - level_min[l].xyz) / (level_min[l].w * 8.0);
        if (all(greaterThanEqual(r, vec3(0.0))) && all(lessThan(r, vec3(16.0)))) {
            level = l;
            rel = r;
            return true;
        }
    }
    level = 0;
    rel = vec3(0.0);
    return false;
}

// Keeps the two nearest instances: `id` at distance `best`, then `other` at `second`.
void soft_nearer(float d, uint who, inout float best, inout uint id, inout float second, inout uint other) {
    if (d < best) {
        if (who != id) {
            second = best;
            other = id;
        }
        best = d;
        id = who;
    } else if (who != id && d < second) {
        second = d;
        other = who;
    }
}

// The value of a page at `c` (voxels from its corner), in voxels, with its gradient, the instance nearest at the corner
// closest to the surface and the next other one.
float soft_value(int slot, vec3 c, out vec3 grad, out uint id, out uint other) {
    ivec3 i = clamp(ivec3(c), ivec3(0), ivec3(7));
    vec3 f = c - vec3(i);
    int at = slot * SOFT_PAGE_WORDS + SOFT_HEADER_WORDS + i.x + i.y * 9 + i.z * 81;
    uint w0 = soft_pool.data[at].v;
    uint w1 = soft_pool.data[at + 1].v;
    uint w2 = soft_pool.data[at + 9].v;
    uint w3 = soft_pool.data[at + 10].v;
    uint w4 = soft_pool.data[at + 81].v;
    uint w5 = soft_pool.data[at + 82].v;
    uint w6 = soft_pool.data[at + 90].v;
    uint w7 = soft_pool.data[at + 91].v;
    float d0 = soft_decode(w0);
    float d1 = soft_decode(w1);
    float d2 = soft_decode(w2);
    float d3 = soft_decode(w3);
    float d4 = soft_decode(w4);
    float d5 = soft_decode(w5);
    float d6 = soft_decode(w6);
    float d7 = soft_decode(w7);
    float x00 = mix(d0, d1, f.x);
    float x10 = mix(d2, d3, f.x);
    float x01 = mix(d4, d5, f.x);
    float x11 = mix(d6, d7, f.x);
    grad = vec3(mix(mix(d1 - d0, d3 - d2, f.y), mix(d5 - d4, d7 - d6, f.y), f.z),
                mix(x10 - x00, x11 - x01, f.z),
                mix(x01, x11, f.y) - mix(x00, x10, f.y));
    float best = abs(d0);
    float second = 1e9;
    id = w0 >> 16;
    other = SOFT_NONE;
    soft_nearer(abs(d1), w1 >> 16, best, id, second, other);
    soft_nearer(abs(d2), w2 >> 16, best, id, second, other);
    soft_nearer(abs(d3), w3 >> 16, best, id, second, other);
    soft_nearer(abs(d4), w4 >> 16, best, id, second, other);
    soft_nearer(abs(d5), w5 >> 16, best, id, second, other);
    soft_nearer(abs(d6), w6 >> 16, best, id, second, other);
    soft_nearer(abs(d7), w7 >> 16, best, id, second, other);
    return mix(mix(x00, x10, f.y), mix(x01, x11, f.y), f.z);
}

float soft_inst_float(int k) {
    return uintBitsToFloat(soft_inst.data[k].v);
}

float soft_field_float(int k) {
    return uintBitsToFloat(soft_field.data[k].v);
}

// fa::sdf::MeshSdf::sample (fa/scene/mesh_sdf.h) on the field that starts at word `o`.
float soft_field_sample(int o, vec3 p) {
    float voxel = soft_field_float(o);
    vec3 origin = vec3(soft_field_float(o + 1), soft_field_float(o + 2), soft_field_float(o + 3));
    ivec3 bricks = ivec3(int(soft_field.data[o + 4].v), int(soft_field.data[o + 5].v), int(soft_field.data[o + 6].v));
    vec3 rel = p - origin;
    vec3 over = max(max(-rel, rel - vec3(bricks) * (7.0 * voxel)), vec3(0.0));
    if (any(greaterThan(over, vec3(0.0)))) {
        return length(over) + 2.0 * voxel;
    }
    vec3 g = rel / voxel;
    ivec3 b = clamp(ivec3(g / 7.0), ivec3(0), bricks - ivec3(1));
    vec3 local = clamp(g - vec3(b) * 7.0, vec3(0.0), vec3(7.0));
    int slot = int(soft_field.data[o + int(soft_field.data[o + 8].v) + (b.z * bricks.y + b.y) * bricks.x + b.x].v);
    if (slot == -2) {
        return -2.0 * voxel;
    }
    if (slot < 0) {
        int coarse = o + int(soft_field.data[o + 9].v);
        float c = 0.0;
        for (int k = 0; k < 8; ++k) {
            ivec3 q = b + ivec3(k & 1, (k >> 1) & 1, k >> 2);
            int n = (q.z * (bricks.y + 1) + q.y) * (bricks.x + 1) + q.x;
            vec3 w = mix(vec3(1.0) - local / 7.0, local / 7.0, vec3(float(k & 1), float((k >> 1) & 1), float(k >> 2)));
            c += w.x * w.y * w.z * float((soft_field.data[coarse + (n >> 1)].v >> uint((n & 1) * 16)) & 0xffffu);
        }
        c = c / 65535.0 * soft_field_float(o + 7);
        return max(c - 0.87 * 7.0 * voxel, 2.0 * voxel);
    }
    ivec3 i = min(ivec3(local), ivec3(6));
    vec3 f = local - vec3(i);
    int data = o + int(soft_field.data[o + 10].v);
    float result = 0.0;
    for (int k = 0; k < 8; ++k) {
        ivec3 q = i + ivec3(k & 1, (k >> 1) & 1, k >> 2);
        int n = slot * 512 + (q.z * 8 + q.y) * 8 + q.x;
        float value = float((soft_field.data[data + (n >> 2)].v >> uint((n & 3) * 8)) & 0xffu);
        vec3 w = mix(vec3(1.0) - f, f, vec3(float(k & 1), float((k >> 1) & 1), float(k >> 2)));
        result += w.x * w.y * w.z * (value / 254.0 * 16.0 * voxel - 8.0 * voxel);
    }
    return result;
}

// The distance from p to instance `who`; `voxel` = the world size of its field's voxel, 0 for a box (exact).
float soft_instance(int who, vec3 p, out float voxel) {
    int b = who * 32;
    uint kind = soft_inst.data[b + 29].v;
    if (kind == 2u) {  // away (soft_world.h): a field that is not uploaded now, or a row no mesh owns; nothing is read
        voxel = -1.0;
        return 1e9;
    }
    vec4 p4 = vec4(p, 1.0);
    vec3 q = vec3(
        dot(vec4(soft_inst_float(b), soft_inst_float(b + 1), soft_inst_float(b + 2), soft_inst_float(b + 3)), p4),
        dot(vec4(soft_inst_float(b + 4), soft_inst_float(b + 5), soft_inst_float(b + 6), soft_inst_float(b + 7)), p4),
        dot(vec4(soft_inst_float(b + 8), soft_inst_float(b + 9), soft_inst_float(b + 10), soft_inst_float(b + 11)), p4));
    if (kind == 0u) {
        voxel = 0.0;
        vec3 centre = vec3(soft_inst_float(b + 14), soft_inst_float(b + 15), soft_inst_float(b + 16));
        vec3 extent = vec3(soft_inst_float(b + 17), soft_inst_float(b + 18), soft_inst_float(b + 19));
        vec3 scale = vec3(soft_inst_float(b + 20), soft_inst_float(b + 21), soft_inst_float(b + 22));
        vec3 d = (abs(q - centre) - extent) * scale;
        return length(max(d, vec3(0.0))) + min(max(d.x, max(d.y, d.z)), 0.0);
    }
    int o = int(soft_inst.data[b + 12].v);
    float s = soft_inst_float(b + 13);
    voxel = soft_field_float(o) * s;
    return soft_field_sample(o, q) * s;
}

vec3 soft_instance_normal(int who, vec3 p, float e) {
    float unused;
    vec3 a = vec3(1.0, -1.0, -1.0);
    vec3 b = vec3(-1.0, -1.0, 1.0);
    vec3 c = vec3(-1.0, 1.0, -1.0);
    vec3 d = vec3(1.0, 1.0, 1.0);
    return a * soft_instance(who, p + a * e, unused) + b * soft_instance(who, p + b * e, unused) +
           c * soft_instance(who, p + c * e, unused) + d * soft_instance(who, p + d * e, unused);
}

// The first surface along `dir` (unit) before `tmax`: `id` is the instance there and `n` its normal, toward the ray's side.
// `near_fields` marches the instances' own fields next to surfaces (the finest level) for the first `near_reach` metres.
// After `steps` steps the ray counts as a hit with id SOFT_NONE.
bool soft_march(vec3 from, vec3 dir, float tmax, bool near_fields, int steps, float near_reach, out float t, out uint id,
                out vec3 n) {
    t = 0.0;
    id = SOFT_NONE;
    n = -dir;
    vec3 safe = vec3(abs(dir.x) < 1e-6 ? 1e-6 : dir.x, abs(dir.y) < 1e-6 ? 1e-6 : dir.y,
                     abs(dir.z) < 1e-6 ? 1e-6 : dir.z);
    for (int i = 0; i < steps; ++i) {
        if (t > tmax) {
            return false;
        }
        vec3 p = from + dir * t;
        int level;
        vec3 rel;
        if (!soft_level(p, level, rel)) {
            return false;
        }
        float h = level_min[level].w;
        ivec3 page = ivec3(rel);
        int slot = soft_slot(level, page);
        if (slot < 0) {  // an empty page holds no surface: on to where the ray leaves it
            vec3 edge = vec3(page) + step(vec3(0.0), safe);
            vec3 exits = (edge - rel) * (h * 8.0) / safe;
            t += max(min(exits.x, min(exits.y, exits.z)), 0.0) + 0.05 * h;
            continue;
        }
        vec3 grad;
        uint who;
        uint who2;
        float v = soft_value(slot, (rel - vec3(page)) * 8.0, grad, who, who2) * h;
        uint head = soft_pool.data[slot * SOFT_PAGE_WORDS].v;
        // Past `near_reach` a hit is taken about a clipmap voxel wide (the threshold below), so the pages alone do.
        bool pages = true;
        if (near_fields && level == 0 && v < 1.5 * h && (head & 0x80000000u) != 0u && t < near_reach) {
            // The two meshes nearest at the corners of this voxel. The pages know of a third as close: a step goes no
            // further than half a voxel past what they say.
            float best = 2.0 * h;
            int nearest = -1;
            float voxel = 0.0;
            bool away = false;
            for (int k = 0; k < 2; ++k) {
                uint candidate = k == 0 ? who : who2;
                if (candidate >= SOFT_NONE) {
                    continue;
                }
                float own;
                float d = soft_instance(int(candidate), p, own);
                away = away || own < 0.0;  // the pages still hold its surface: they decide this step
                if (d < best) {
                    best = d;
                    nearest = int(candidate);
                    voxel = own;
                }
            }
            if (!away) {
                pages = false;
                float threshold = voxel > 0.0 ? min(voxel, 0.1 * voxel + 0.15 * t) : 0.01 + 0.002 * t;
                if (nearest >= 0 && best <= threshold) {
                    id = uint(nearest);
                    vec3 g = soft_instance_normal(nearest, p, max(voxel * 0.5, 0.005));
                    n = length(g) > 1e-6 ? normalize(g) : -dir;
                    if (dot(n, dir) > 0.0) {
                        n = -n;
                    }
                    return true;
                }
                float ahead = min(best - 0.87 * voxel, max(v, 0.0) + 0.5 * h);
                t += max(ahead, voxel > 0.0 ? 0.13 * voxel : 0.01);
            }
        }
        if (pages) {
            // A ray that leaves a surface starts near it: the threshold grows with the distance marched.
            if (v <= min(h, 0.1 * h + 0.15 * t)) {
                id = who;
                n = length(grad) > 1e-4 ? normalize(grad) : -dir;
                if (dot(n, dir) > 0.0) {
                    n = -n;
                }
                return true;
            }
            t += max(v - 0.87 * h, 0.13 * h);
        }
    }
    return true;  // out of steps: taken as a hit, so light never passes what the march could not cross
}

// A lit point's code: 6 bits of each coordinate of its normal and 4 of the mesh it lies on; 0 is "no lit point here".
vec3 soft_code_normal(uint code) {
    uint c = code - 1u;
    return soft_oct_decode(vec2(float(c & 63u), float((c >> 6u) & 63u)) / 63.0 * 2.0 - 1.0);
}

uint soft_code_of(vec3 n, uint id) {
    vec2 o = n.xy / (abs(n.x) + abs(n.y) + abs(n.z));
    if (n.z < 0.0) {
        o = (1.0 - abs(o.yx)) * vec2(o.x >= 0.0 ? 1.0 : -1.0, o.y >= 0.0 ? 1.0 : -1.0);
    }
    uvec2 q = uvec2(clamp(o * 0.5 + 0.5, vec2(0.0), vec2(1.0)) * 63.0 + 0.5);
    return min(q.x | (q.y << 6u) | (((id * 2654435761u) >> 28u) << 12u), 65534u) + 1u;
}

// The light that leaves the surface at p with normal n, from the lit points round it on that side; false where none is.
bool soft_cached(vec3 p, vec3 n, out vec3 light) {
    light = vec3(0.0);
    int level;
    vec3 rel;
    if (!soft_level(p, level, rel)) {
        return false;
    }
    for (int l = level; l < min(level + 2, 4); ++l) {
        float h = level_min[l].w;
        vec3 g = (p + n * (0.5 * h) - level_min[l].xyz) / h - 0.5;
        ivec3 base = ivec3(floor(g));
        vec3 f = g - vec3(base);
        vec3 total = vec3(0.0);
        float weight = 0.0;
        for (int k = 0; k < 8; ++k) {
            ivec3 o = ivec3(k & 1, (k >> 1) & 1, k >> 2);
            ivec3 v = base + o;
            if (any(lessThan(v, ivec3(0))) || any(greaterThan(v, ivec3(127)))) {
                continue;
            }
            int slot = soft_slot(l, v >> ivec3(3));
            if (slot < 0) {
                continue;
            }
            ivec3 c = v & ivec3(7);
            soft_cell cell = soft_cache.data[slot * 512 + c.x + c.y * 8 + c.z * 64];
            uint code = cell.b >> 16u;
            // A cell that faces another way belongs to the other side of a thin wall: it gives no light here.
            if (code == 0u || dot(soft_code_normal(code), n) < 0.2) {
                continue;
            }
            vec3 share = mix(vec3(1.0) - f, f, vec3(o));
            float w = share.x * share.y * share.z + 0.001;
            total += w * vec3(unpackHalf2x16(cell.a), unpackHalf2x16(cell.b & 0xffffu).x);
            weight += w;
        }
        if (weight > 0.0) {
            light = total / weight;
            return true;
        }
    }
    return false;
}

// A direction round n, more often near it (the cosine's distribution).
vec3 soft_cosine(vec3 n, float u1, float u2) {
    vec3 up = abs(n.y) < 0.99 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0);
    vec3 a = normalize(cross(up, n));
    vec3 b = cross(n, a);
    float r = sqrt(u1);
    float phi = 2.0 * SOFT_PI * u2;
    return normalize(a * (r * cos(phi)) + b * (r * sin(phi)) + n * sqrt(max(1.0 - u1, 0.0)));
}
@end

@cs light_cs
layout(local_size_x=64, local_size_y=1, local_size_z=1) in;
@include_block soft_params
@include_block soft_view
@include_block fa_sh
@include_block soft_sky
@include_block soft_trace

struct soft_light_word { vec4 v; };
struct soft_entry { vec4 origin; uvec4 info; };
layout(binding=5) readonly buffer soft_light_buf { soft_light_word data[]; } soft_lights;
layout(binding=6) readonly buffer soft_list_buf { soft_entry data[]; } soft_list;
layout(binding=7) writeonly buffer soft_next_buf { soft_cell data[]; } soft_next;

bool soft_blocked(vec3 from, vec3 dir, float tmax) {
    float t;
    uint id;
    vec3 n;
    return soft_march(from, dir, tmax, true, 96, 8.0, t, id, n);
}

void main() {
    uint i = gl_GlobalInvocationID.x;  // the 512 cells of the page
    soft_entry e = soft_list.data[gl_GlobalInvocationID.y];
    int slot = int(e.info.x);
    uint age = e.info.y;
    uint turn = e.info.w & 0xffffu;    // picks the rays
    bool follow = e.info.w >= 0x80000000u;  // lit again for a small change (soft::kFollowAge)
    float h = e.origin.w;
    vec3 centre = vec3(float(i & 7u), float((i >> 3u) & 7u), float(i >> 6u)) + 0.5;
    vec3 grad;
    uint id;
    uint id2;
    float v = soft_value(slot, centre, grad, id, id2) * h;
    uint at = uint(slot) * 512u + i;
    soft_cell result = soft_cell(0u, 0u);
    float len = length(grad);
    if (abs(v) <= h && len > 1e-4 && id != SOFT_NONE) {
        vec3 n = grad / len;
        vec3 x = e.origin.xyz + centre * h - n * v;  // the point of the surface next to the cell
        vec3 albedo = ground.rgb;
        vec3 emissive = vec3(0.0);
        if (id != SOFT_TERRAIN) {
            int b = int(id) * 32;
            albedo = vec3(soft_inst_float(b + 23), soft_inst_float(b + 24), soft_inst_float(b + 25));
            emissive = vec3(soft_inst_float(b + 26), soft_inst_float(b + 27), soft_inst_float(b + 28));
        }
        vec3 start = x + n * (0.3 * h);
        vec3 direct = vec3(0.0);
        if (sun_dir.w > 0.5) {
            float ndl = dot(n, sun_dir.xyz);
            if (ndl > 0.0 && !soft_blocked(start, sun_dir.xyz, 1000.0)) {
                direct += sun_color.rgb * ndl;
            }
        }
        int count = int(soft_pool.data[slot * SOFT_PAGE_WORDS + 9].v);
        uint added = 0u;  // which of the page's lights this cell took, by their place in its list
        for (int k = 0; k < count; ++k) {
            uint two = soft_pool.data[slot * SOFT_PAGE_WORDS + 10 + (k >> 1)].v;
            int li = int((two >> uint((k & 1) * 16)) & 0xffffu) * 4;
            vec4 place = soft_lights.data[li].v;      // xyz, w = range
            vec4 colour = soft_lights.data[li + 1].v;  // rgb, w = type
            vec4 aim = soft_lights.data[li + 2].v;     // xyz = the direction, w = cos of the outer angle
            vec3 to = place.xyz - x;
            float reach = length(to);
            bool ball = colour.w > 2.5;  // a small mesh that glows (SoftRays::sample_emitter); it does not light itself
            if (reach >= place.w || reach < 1e-4 || (ball && reach <= aim.w + 0.5 * h)) {
                continue;
            }
            vec3 l = to / reach;
            float ndl = dot(n, l);
            if (ndl <= 0.0) {
                continue;
            }
            float ratio = reach / max(place.w, 1e-3);
            float atten = clamp(1.0 - ratio * ratio, 0.0, 1.0);
            atten *= atten;
            float short_of = 0.5 * h;
            if (ball) {
                // Falls off as the square of the distance, to nothing over the last fifth of its reach.
                atten = (1.0 - smoothstep(0.8, 1.0, ratio)) / max(reach * reach, soft_lights.data[li + 3].v.x);
                short_of += aim.w;
            } else if (colour.w > 1.5) {
                atten *= smoothstep(aim.w, soft_lights.data[li + 3].v.x, dot(-l, aim.xyz));
            }
            if (atten <= 0.0) {
                continue;
            }
            float far_end = length(place.xyz - start) - short_of;  // short of the lamp: its own fitting casts nothing
            if (far_end > 0.0 && soft_blocked(start, normalize(place.xyz - start), far_end)) {
                continue;
            }
            direct += colour.rgb * (ndl * atten);
            added |= 1u << uint(k);
        }
        // One bounce: what the lit points had last time, or the ambient light where a ray leaves the world.
        vec3 bounced = vec3(0.0);
        for (uint r = 0u; r < 4u; ++r) {
            uint seed = (at * 2048u + (turn & 255u) * 8u + r) * 2u;
            vec3 d = soft_cosine(n, soft_random(seed), soft_random(seed + 1u));
            float t;
            uint hid;
            vec3 hn;
            if (soft_march(start, d, 200.0, true, 96, 8.0, t, hid, hn)) {
                vec3 seen;
                if (soft_cached(start + d * t, hn, seen)) {
                    // What a mesh that is a light of the grid sends by itself is in `direct` already, where this cell took
                    // that light: not where the page's list has no room for it, or the cell is inside its ball.
                    if (hid != SOFT_TERRAIN) {
                        int m = int(hid) * 32;
                        int own = int(soft_inst_float(m + 30)) - 1;  // its place among the lights
                        for (int k = 0; own >= 0 && k < count; ++k) {
                            uint two = soft_pool.data[slot * SOFT_PAGE_WORDS + 10 + (k >> 1)].v;
                            if (int((two >> uint((k & 1) * 16)) & 0xffffu) == own && (added & (1u << uint(k))) != 0u) {
                                seen = max(seen - vec3(soft_inst_float(m + 26), soft_inst_float(m + 27),
                                                       soft_inst_float(m + 28)),
                                           vec3(0.0));
                            }
                        }
                    }
                    bounced += seen;
                }
            } else {
                bounced += soft_ambient(d);
            }
        }
        vec3 light = albedo * (direct + bounced * 0.25) + emissive;
        // The new value joins the old ones, except where the surface at the cell is another mesh's now (a lamp that left a
        // ceiling): what was there says nothing about what is.
        uint code = soft_code_of(n, id);
        soft_cell old = soft_cache.data[at];
        uint before_code = old.b >> 16u;
        if (before_code != 0u && ((before_code - 1u) >> 12u) == ((code - 1u) >> 12u)) {
            vec3 before = vec3(unpackHalf2x16(old.a), unpackHalf2x16(old.b & 0xffffu).x);
            // Each new one takes half while the bounces travel (the light of a bounce is the cache of the update before), and
            // the last eight of a page's 48 are averaged, which takes the noise of four rays away. "gather" takes more
            // (ground.w): in a closed room half left a visible trace of a lamp put out, for good.
            float share = age < 40u ? max(1.0 / float(age + 1u), follow ? 0.25 : ground.w) : 1.0 / float(age - 37u);
            light = mix(before, light, share);
        }
        light = min(light, vec3(60000.0));
        result = soft_cell(packHalf2x16(light.rg), (packHalf2x16(vec2(light.b, 0.0)) & 0xffffu) | (code << 16u));
    }
    soft_next.data[at] = result;
}
@end

@cs gather_cs
layout(local_size_x=8, local_size_y=8, local_size_z=1) in;
@include_block soft_params
@include_block soft_view
@include_block fa_sh
@include_block soft_sky
@include_block soft_trace
layout(binding=9) uniform texture2D soft_pre_tex;
layout(binding=8, rgba16f) uniform writeonly image2D soft_out_img;

void main() {
    ivec2 full = ivec2(size.xy);
    int debug_view = int(misc.y + 0.5);
    // Debug views: one pixel each. The light: one ray for each area of 4x4 pixels ("on") or 2x2 ("high").
    int each = debug_view != 0 ? 1 : int(trace.x);
    ivec2 corner = ivec2(gl_GlobalInvocationID.xy) * each;
    if (corner.x >= full.x || corner.y >= full.y) {
        return;
    }
    ivec2 px = corner;
    if (each == 4) {
        // The 2x2 block of the area that has the ray: another one every frame, all four in four frames.
        int f = int(misc.x);
        px = min(corner + ivec2((((f & 3) + 1) >> 1) & 1, f & 1) * 2, full - ivec2(1));
    }
    vec3 result = vec3(0.0);
    if (debug_view != 0) {
        vec3 view = soft_view_pos(soft_tex((vec2(px) + 0.5) / vec2(full)), 1.0);
        vec3 dir = normalize(soft_to_world(cam.z > 0.5 ? vec3(0.0, 0.0, -1.0) : view));
        vec3 from = eye.xyz + (cam.z > 0.5 ? soft_to_world(vec3(view.xy, 0.0)) : vec3(0.0));
        float d;
        uint id;
        vec3 n;
        if (soft_march(from, dir, 300.0, debug_view != 2, 96, 8.0, d, id, n)) {
            vec3 p = from + dir * d;
            float facing = 0.25 + 0.75 * abs(dot(n, dir));
            if (debug_view == 1) {
                result = (n * 0.5 + 0.5) * facing;
            } else if (debug_view == 2) {
                int level;
                vec3 rel;
                soft_level(p, level, rel);
                vec3 tint = level == 0 ? vec3(0.9, 0.3, 0.25) : level == 1 ? vec3(0.95, 0.75, 0.2)
                            : level == 2 ? vec3(0.3, 0.8, 0.35) : vec3(0.3, 0.5, 0.95);
                vec3 cell = step(vec3(0.02), fract(rel)) * step(fract(rel), vec3(0.98));  // the pages' edges, dark
                result = tint * facing * (cell.x + cell.y + cell.z >= 1.5 ? 1.0 : 0.4);
            } else {
                if (!soft_cached(p, n, result)) {
                    result = vec3(1.0, 0.0, 1.0);  // no lit point here
                }
            }
        }
        imageStore(soft_out_img, px, vec4(result, 1.0));
        return;
    }
    vec4 pre = texelFetch(sampler2D(soft_pre_tex, soft_smp), px, 0);
    // The ray's block shows the sky: the first of the area that does not takes its place, so no edge goes dark.
    for (int k = 0; each == 4 && pre.a < 0.5 && k < 4; ++k) {
        px = min(corner + ivec2(k & 1, k >> 1) * 2, full - ivec2(1));
        pre = texelFetch(sampler2D(soft_pre_tex, soft_smp), px, 0);
    }
    if (pre.a >= 0.5) {
        vec3 world = eye.xyz + soft_to_world(soft_view_pos(soft_tex((vec2(px) + 0.5) / vec2(full)), pre.r));
        vec3 n = normalize(soft_to_world(soft_oct_decode(pre.gb)));
        int level;
        vec3 rel;
        soft_level(world, level, rel);
        float h = level_min[level].w;
        vec3 start = world + n * (0.35 * h);
        uint seed = (uint(px.x) * 2654435761u + uint(px.y) * 40503u + uint(misc.x) * 1566083941u) * 2u;
        vec3 d = soft_cosine(n, soft_random(seed), soft_random(seed + 1u));
        float reach;
        uint id;
        vec3 hn;
        bool met = soft_march(start, d, 64.0, true, 64, 2.0, reach, id, hn);
        if (met) {
            if (!soft_cached(start + d * reach, hn, result)) {
                result = vec3(0.0);
            }
            result = min(result, vec3(16.0));  // one bright cell must not sparkle through the filter
        } else {
            result = soft_ambient(d);
        }
    }
    for (int y = 0; y < each; ++y) {
        for (int x = 0; x < each; ++x) {
            ivec2 q = corner + ivec2(x, y);
            if (q.x < full.x && q.y < full.y) {
                imageStore(soft_out_img, q, vec4(result, 1.0));
            }
        }
    }
}
@end

// ---- The screen probes of SceneSettings.globalIllumination "gather" (M126.4; docs/design/ARCHITECTURE_GLOBAL_ILLUMINATION.md) ----
// A probe on the surface of one pixel of every tile of 16 x 16 (a second one in a tile an edge cuts), with the light that
// arrives from 8 x 8 directions of an octahedral map of the whole sphere, in world space. A frame: place, adapt, trace (some
// of the directions, more often the bright ones of the frame before), update, project to spherical harmonics, resolve per pixel.
@block soft_probe
layout(binding=2) uniform soft_probe_params {
    vec4 grid;       // xy = tiles across and down, z = pixels of a tile, w = rays a probe traces in a frame
    vec4 probe;      // x = frame, y = 1: a second probe where an edge cuts a tile, z = 1: the frame before has probes, w = the cap of a direction's history
    vec4 prev0;      // rows of the frame before's world -> view matrix (translation in w)
    vec4 prev1;
    vec4 prev2;
    vec4 prev_cam;   // x, y = its half sizes, z, w = its lean
    vec4 output_;    // x = 1: a value for every pixel (nothing filters it but the upscaler), else one for each 2x2
                     // block; y = 1: the blocks of the frame before can be read, z: the most frames they remember
};
struct soft_meta { vec4 at; vec4 facing; };  // at: world position, w = view depth (<= 0: no probe); facing: normal, w = the probe of the frame before, -1 none

int soft_probes() {
    return int(grid.x + 0.5) * int(grid.y + 0.5);
}

// The view position of a world point with this frame's camera.
vec3 soft_from_world(vec3 p) {
    vec3 r = p - eye.xyz;
    return vec3(to_world0.x * r.x + to_world1.x * r.y + to_world2.x * r.z,
                to_world0.y * r.x + to_world1.y * r.y + to_world2.y * r.z,
                to_world0.z * r.x + to_world1.z * r.y + to_world2.z * r.z);
}

vec2 soft_project(vec3 v, vec4 c, float ortho) {
    float s = ortho > 0.5 ? 1.0 : max(-v.z, 0.0001);
    vec2 ndc = (v.xy / s - c.zw) / c.xy;
    return vec2(ndc.x * 0.5 + 0.5, 0.5 - ndc.y * 0.5);
}

// How much a probe at `at` with normal `facing` speaks for a surface at p with normal n, `depth` away: 0 .. 1.
float soft_likeness(vec3 p, vec3 n, float depth, vec3 at, vec3 facing) {
    float off = abs(dot(p - at, facing)) + abs(dot(at - p, n));
    float w = exp(-off / max(0.02 * depth, 0.02));
    float c = max(dot(n, facing), 0.0);
    return w * c * c * c * c;
}

vec3 soft_texel_dir(int t, vec2 in_texel) {
    return soft_oct_decode((vec2(float(t & 7), float(t >> 3)) + in_texel) / 4.0 - 1.0);
}

// The solid angle of a texel of the octahedral map (the 64 of them sum to 4 pi).
float soft_texel_angle(int t) {
    vec2 e = (vec2(float(t & 7), float(t >> 3)) + 0.5) / 4.0 - 1.0;
    vec3 q = vec3(e.x, e.y, 1.0 - abs(e.x) - abs(e.y));
    if (q.z < 0.0) {
        q.xy = (1.0 - abs(q.yx)) * vec2(e.x >= 0.0 ? 1.0 : -1.0, e.y >= 0.0 ? 1.0 : -1.0);
    }
    float l = length(q);
    return 0.0625 / (l * l * l);
}
@end

@cs place_cs
layout(local_size_x=8, local_size_y=8, local_size_z=1) in;
@include_block soft_params
@include_block soft_view
@include_block soft_probe
layout(binding=9) uniform texture2D soft_pre_tex;
layout(binding=0) uniform sampler soft_smp;
layout(binding=5) buffer soft_meta_out_buf { soft_meta data[]; } soft_metas;
layout(binding=6) readonly buffer soft_prev_meta_buf { soft_meta data[]; } soft_prev_metas;

// The probe of the frame before that lies on the same surface, -1 none.
float soft_before(vec3 p, vec3 n, float depth) {
    if (probe.z < 0.5) {
        return -1.0;
    }
    vec3 v = vec3(dot(prev0.xyz, p) + prev0.w, dot(prev1.xyz, p) + prev1.w, dot(prev2.xyz, p) + prev2.w);
    vec2 uv = soft_project(v, prev_cam, cam.z);
    ivec2 tile = ivec2(floor(soft_tex(uv) * size.xy / grid.z));  // tiles are counted in texels
    ivec2 across = ivec2(grid.xy + 0.5);
    float best = 0.05;
    int found = -1;
    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            ivec2 t = tile + ivec2(x, y);
            if (any(lessThan(t, ivec2(0))) || any(greaterThanEqual(t, across))) {
                continue;
            }
            int i = t.y * across.x + t.x;
            for (int k = 0; k < 2; ++k) {
                int at = i + k * soft_probes();
                soft_meta m = soft_prev_metas.data[at];
                if (m.at.w <= 0.0) {
                    continue;
                }
                float w = soft_likeness(p, n, depth, m.at.xyz, m.facing.xyz) / (1.0 + length(m.at.xyz - p) * 16.0 / max(depth, 0.1));
                if (w > best) {
                    best = w;
                    found = at;
                }
            }
        }
    }
    return float(found);
}

soft_meta soft_probe_at(ivec2 px) {
    vec4 pre = texelFetch(sampler2D(soft_pre_tex, soft_smp), px, 0);
    if (pre.a < 0.5) {
        return soft_meta(vec4(0.0), vec4(0.0, 0.0, 0.0, -1.0));
    }
    vec3 p = eye.xyz + soft_to_world(soft_view_pos(soft_tex((vec2(px) + 0.5) / size.xy), pre.r));
    vec3 n = normalize(soft_to_world(soft_oct_decode(pre.gb)));
    return soft_meta(vec4(p, pre.r), vec4(n, soft_before(p, n, pre.r)));
}

void main() {
    ivec2 tile = ivec2(gl_GlobalInvocationID.xy);
    ivec2 across = ivec2(grid.xy + 0.5);
    if (any(greaterThanEqual(tile, across))) {
        return;
    }
    // The middle of the tile, the same every frame (a probe that wanders from surface to surface spoils its own history);
    // where that shows the sky, the first of four other spots that does not.
    soft_meta m = soft_meta(vec4(0.0), vec4(0.0, 0.0, 0.0, -1.0));
    for (int k = 0; k < 5 && m.at.w <= 0.0; ++k) {
        vec2 spot = k == 0 ? vec2(0.5) : vec2(k == 1 || k == 3 ? 0.2 : 0.8, k < 3 ? 0.2 : 0.8);
        ivec2 px = min(tile * int(grid.z) + ivec2(spot * grid.z), ivec2(size.xy) - 1);
        m = soft_probe_at(px);
    }
    int i = tile.y * across.x + tile.x;
    soft_metas.data[i] = m;
    // The second probe: the pixel of the tile that its own probe and the three around it speak for least.
    soft_meta more = soft_meta(vec4(0.0), vec4(0.0, 0.0, 0.0, -1.0));
    if (probe.y > 0.5) {
        float worst = 0.35;
        ivec2 pick = ivec2(-1);
        for (int k = 0; k < 16; ++k) {
            ivec2 px = min(tile * int(grid.z) + ivec2((vec2(float(k & 3), float(k >> 2)) + 0.5) * grid.z / 4.0),
                           ivec2(size.xy) - 1);
            vec4 pre = texelFetch(sampler2D(soft_pre_tex, soft_smp), px, 0);
            if (pre.a < 0.5) {
                continue;
            }
            vec3 p = eye.xyz + soft_to_world(soft_view_pos(soft_tex((vec2(px) + 0.5) / size.xy), pre.r));
            vec3 n = normalize(soft_to_world(soft_oct_decode(pre.gb)));
            float w = m.at.w > 0.0 ? soft_likeness(p, n, pre.r, m.at.xyz, m.facing.xyz) : 0.0;
            if (w < worst) {
                worst = w;
                pick = px;
            }
        }
        if (pick.x >= 0) {
            more = soft_probe_at(pick);
        }
    }
    soft_metas.data[i + soft_probes()] = more;
}
@end

@cs trace_cs
layout(local_size_x=64, local_size_y=1, local_size_z=1) in;
@include_block soft_params
@include_block soft_view
@include_block fa_sh
@include_block soft_sky
@include_block soft_trace
@include_block soft_probe
layout(binding=9) uniform texture2D soft_pre_tex;
layout(binding=5) readonly buffer soft_meta_buf { soft_meta data[]; } soft_metas;
struct soft_texel { uint rg; uint bn; };  // half floats: red, green, blue, the frames averaged (0: never traced)
layout(binding=6) readonly buffer soft_prev_atlas_buf { soft_texel data[]; } soft_prev_atlas;
struct soft_ray { uint rg; uint bt; };  // half floats: what the ray saw (red, green, blue) and its direction's texel
layout(binding=7) writeonly buffer soft_ray_out_buf { soft_ray data[]; } soft_rays_out;

const float SOFT_PROBE_REACH = 64.0;

// Walks the depth image along the ray's first stretch, for what stands right at the probe and may be in no field (a skinned
// mesh, one that just moved). A hit: true, with the surface and its normal. No hit says nothing about the way: the fields
// march from the probe either way (samples this far apart step over a thin wall).
bool soft_screen(vec3 from, vec3 dir, float reach, float jitter, out vec3 at, out vec3 normal) {
    at = vec3(0.0);
    normal = -dir;
    for (int i = 0; i < 8; ++i) {
        float s = (float(i) + jitter) / 8.0;
        float t = reach * (0.05 + 0.95 * s * s);
        vec3 v = soft_from_world(from + dir * t);
        if (-v.z <= 0.05) {
            return false;
        }
        vec2 uv = soft_project(v, vec4(cam.xy, lean.xy), cam.z);
        if (any(lessThan(uv, vec2(0.0))) || any(greaterThanEqual(uv, vec2(1.0)))) {
            return false;
        }
        ivec2 px = ivec2(soft_tex(uv) * size.xy);
        vec4 pre = texelFetch(sampler2D(soft_pre_tex, soft_smp), px, 0);
        float behind = pre.a < 0.5 ? -1.0 : -v.z - pre.r;
        // Behind what the camera sees, but not by much (and more than a surface's own roughness in the depth).
        if (behind > 0.02 + 0.002 * pre.r) {
            if (behind > 0.08 + 0.02 * pre.r) {
                return false;
            }
            at = eye.xyz + soft_to_world(soft_view_pos(soft_tex((vec2(px) + 0.5) / size.xy), pre.r));
            normal = normalize(soft_to_world(soft_oct_decode(pre.gb)));
            return true;
        }
    }
    return false;
}

// The weight of a direction for the choice of rays: what it can add to the surface, more where the frame before saw light.
float soft_weight(int t, vec3 n, int before, float floor_light) {
    float c = dot(soft_texel_dir(t, vec2(0.5)), n);
    if (c <= 0.0) {
        return 0.0;
    }
    float light = 0.0;
    if (before >= 0) {
        soft_texel was = soft_prev_atlas.data[before * 64 + t];
        light = dot(unpackHalf2x16(was.rg), vec2(0.3, 0.5)) + 0.2 * unpackHalf2x16(was.bn).x;
    }
    return (c + 0.05) * soft_texel_angle(t) * (floor_light + light);
}

void main() {
    int rays = int(grid.w + 0.5);
    int r = int(gl_GlobalInvocationID.x + gl_GlobalInvocationID.y * 65536u);  // groups of 64, 1024 of them a row
    if (r >= soft_probes() * 2 * rays) {
        return;
    }
    int i = r / rays;
    int k = r - i * rays;
    uint seed = (uint(i) * 2654435761u + uint(probe.x) * 1566083941u) * 4u;
    soft_meta m = soft_metas.data[i];
    if (m.at.w <= 0.0) {
        soft_rays_out.data[r] = soft_ray(0u, packHalf2x16(vec2(0.0, -1.0)));
        return;
    }
    vec3 n = m.facing.xyz;
    int before = int(m.facing.w);
    float floor_light = 0.02;
    if (before >= 0) {
        float sum = 0.0;
        for (int t = 0; t < 64; ++t) {
            soft_texel was = soft_prev_atlas.data[before * 64 + t];
            sum += dot(unpackHalf2x16(was.rg), vec2(0.3, 0.5)) + 0.2 * unpackHalf2x16(was.bn).x;
        }
        floor_light += sum / 160.0;  // a fifth of the mean, over the half that is traced
    }
    float total = 0.0;
    for (int t = 0; t < 64; ++t) {
        total += soft_weight(t, n, before, floor_light);
    }
    // Stratified over the directions: ray k takes the k-th of `rays` equal shares of the weight.
    float want = (float(k) + soft_random(seed)) / float(rays) * total;
    int texel = 0;
    float run = 0.0;
    for (int t = 0; t < 64; ++t) {
        float w = soft_weight(t, n, before, floor_light);
        if (w > 0.0) {
            texel = t;
            run += w;
            if (run >= want) {
                break;
            }
        }
    }
    uint s = seed + uint(k) * 4u;
    vec3 d = soft_texel_dir(texel, vec2(soft_random(s + 1u), soft_random(s + 2u)));
    float below = dot(d, n);
    if (below < 0.02) {
        d = normalize(d + n * (0.04 - 2.0 * min(below, 0.0)));
    }
    int level;
    vec3 rel;
    soft_level(m.at.xyz, level, rel);
    float h = level_min[level].w;
    vec3 start = m.at.xyz + n * (0.02 + 0.002 * m.at.w);
    vec3 light = vec3(0.0);
    vec3 at;
    vec3 hn;
    float reach = 0.2 * (cam.z > 0.5 ? 1.0 : m.at.w) * cam.y;  // a tenth of the screen's height (cam.y: half of it)
    bool done = false;
    if (soft_screen(start, d, clamp(reach, 0.1, 2.0), soft_random(s + 3u), at, hn)) {
        done = soft_cached(at, hn, light);
    }
    if (!done) {
        // The fields, with the meshes' own fields only close to the probe.
        vec3 from = m.at.xyz + n * (0.35 * h);
        float t;
        uint id;
        // The meshes' own fields decide near the probe: a thin wall must hold the light back.
        if (soft_march(from, d, SOFT_PROBE_REACH, true, 64, 2.0, t, id, hn)) {
            if (!soft_cached(from + d * t, hn, light)) {
                light = vec3(0.0);
            }
        } else {
            light = soft_ambient(d);
        }
    }
    light = min(light, vec3(16.0));  // one bright cell must not sparkle through the filter
    soft_rays_out.data[r] = soft_ray(packHalf2x16(light.rg), packHalf2x16(vec2(light.b, float(texel))));
}
@end

@cs update_cs
layout(local_size_x=64, local_size_y=1, local_size_z=1) in;
@include_block soft_params
@include_block soft_view
@include_block soft_probe
layout(binding=5) readonly buffer soft_meta_buf { soft_meta data[]; } soft_metas;
struct soft_texel { uint rg; uint bn; };
layout(binding=6) readonly buffer soft_prev_atlas_buf { soft_texel data[]; } soft_prev_atlas;
struct soft_ray { uint rg; uint bt; };
layout(binding=7) readonly buffer soft_ray_buf { soft_ray data[]; } soft_rays_in;
layout(binding=4) writeonly buffer soft_atlas_out_buf { soft_texel data[]; } soft_atlas;

void main() {
    int t = int(gl_LocalInvocationID.x);
    int i = int(gl_WorkGroupID.x + gl_WorkGroupID.y * 1024u);  // a group for each probe, 1024 of them a row
    if (i >= soft_probes() * 2) {
        return;
    }
    soft_meta m = soft_metas.data[i];
    int rays = int(grid.w + 0.5);
    vec4 value = vec4(0.0);
    if (m.at.w > 0.0) {
        int before = int(m.facing.w);
        if (before >= 0) {
            soft_texel was = soft_prev_atlas.data[before * 64 + t];
            value = vec4(unpackHalf2x16(was.rg), unpackHalf2x16(was.bn));
        }
        vec3 sum = vec3(0.0);
        float hits = 0.0;
        for (int k = 0; k < rays; ++k) {
            soft_ray r = soft_rays_in.data[i * rays + k];
            vec2 bt = unpackHalf2x16(r.bt);
            if (int(bt.y) == t) {
                sum += vec3(unpackHalf2x16(r.rg), bt.x);
                hits += 1.0;
            }
        }
        if (hits > 0.0) {
            float frames = min(value.a + 1.0, probe.w);
            value = vec4(mix(value.rgb, sum / hits, 1.0 / frames), frames);
        }
    }
    soft_atlas.data[i * 64 + t] = soft_texel(packHalf2x16(value.rg), packHalf2x16(value.ba));
}
@end

@cs project_cs
layout(local_size_x=64, local_size_y=1, local_size_z=1) in;
@include_block soft_params
@include_block soft_view
@include_block soft_probe
layout(binding=5) readonly buffer soft_meta_buf { soft_meta data[]; } soft_metas;
struct soft_texel { uint rg; uint bn; };
layout(binding=4) readonly buffer soft_atlas_buf { soft_texel data[]; } soft_atlas;
struct soft_coef { vec4 v; };
layout(binding=6) writeonly buffer soft_sh_out_buf { soft_coef data[]; } soft_sh;

void main() {
    int i = int(gl_GlobalInvocationID.x);
    if (i >= soft_probes() * 2) {
        return;
    }
    soft_meta m = soft_metas.data[i];
    if (m.at.w <= 0.0) {
        return;  // nobody reads it
    }
    // The mean of the traced directions stands for those not traced yet and for the half under the surface.
    vec3 mean = vec3(0.0);
    float weight = 0.0;
    for (int t = 0; t < 64; ++t) {
        soft_texel x = soft_atlas.data[i * 64 + t];
        float c = dot(soft_texel_dir(t, vec2(0.5)), m.facing.xyz);
        if (c > 0.0 && unpackHalf2x16(x.bn).y > 0.0) {
            float w = c * soft_texel_angle(t);
            mean += w * vec3(unpackHalf2x16(x.rg), unpackHalf2x16(x.bn).x);
            weight += w;
        }
    }
    mean = weight > 0.0 ? mean / weight : vec3(0.0);
    vec3 c[9];
    for (int k = 0; k < 9; ++k) {
        c[k] = vec3(0.0);
    }
    float all_angle = 0.0;
    for (int t = 0; t < 64; ++t) {
        soft_texel x = soft_atlas.data[i * 64 + t];
        vec3 d = soft_texel_dir(t, vec2(0.5));
        vec3 light = mean;
        if (dot(d, m.facing.xyz) > 0.0 && unpackHalf2x16(x.bn).y > 0.0) {
            light = vec3(unpackHalf2x16(x.rg), unpackHalf2x16(x.bn).x);
        }
        float angle = soft_texel_angle(t);
        all_angle += angle;
        light *= angle;
        c[0] += light * 0.282094792;
        c[1] += light * (0.488602512 * d.y);
        c[2] += light * (0.488602512 * d.z);
        c[3] += light * (0.488602512 * d.x);
        c[4] += light * (1.092548431 * d.x * d.y);
        c[5] += light * (1.092548431 * d.y * d.z);
        c[6] += light * (0.315391565 * (3.0 * d.z * d.z - 1.0));
        c[7] += light * (1.092548431 * d.x * d.z);
        c[8] += light * (0.546274215 * (d.x * d.x - d.y * d.y));
    }
    float fit = 4.0 * SOFT_PI / all_angle;  // the texels' angles taken at their centres do not sum to the sphere exactly
    for (int k = 0; k < 9; ++k) {
        soft_sh.data[i * 9 + k] = soft_coef(vec4(c[k] * fit, 0.0));
    }
}
@end

@cs resolve_cs
layout(local_size_x=8, local_size_y=8, local_size_z=1) in;
@include_block soft_params
@include_block soft_view
@include_block fa_sh
@include_block soft_sky
@include_block soft_probe
layout(binding=9) uniform texture2D soft_pre_tex;
layout(binding=5) readonly buffer soft_meta_buf { soft_meta data[]; } soft_metas;
struct soft_coef { vec4 v; };
layout(binding=6) readonly buffer soft_sh_buf { soft_coef data[]; } soft_sh;
layout(binding=8, rgba16f) uniform writeonly image2D soft_out_img;
// What each block showed, for the frame after: its light, the frames it averages and its view depth (<= 0: nothing).
struct soft_past { uint rg; uint bn; float depth; float pad; };
layout(binding=4) readonly buffer soft_prev_past_buf { soft_past data[]; } soft_prev_past;
layout(binding=7) writeonly buffer soft_past_out_buf { soft_past data[]; } soft_pasts;

// A NaN (or an infinity) by the bits of the float: a GPU compiler that assumes there are none may drop isnan().
bool soft_nan(vec4 v) {
    uvec4 b = floatBitsToUint(v) & uvec4(0x7fffffffu);
    return any(greaterThanEqual(b, uvec4(0x7f800000u)));
}

// One value for each block of 2x2 pixels, worked out at its first pixel and written there (apply_fs spreads them over
// the screen), and averaged over frames (`soft_pasts`: the point is found on the frame before, and only its own surface
// is taken). For an upscaler that denoises (output_.x), one for every pixel and no average.
void main() {
    ivec2 full = ivec2(size.xy);
    int block = output_.x > 0.5 ? 1 : 2;
    ivec2 corner = ivec2(gl_GlobalInvocationID.xy) * block;
    if (corner.x >= full.x || corner.y >= full.y) {
        return;
    }
    ivec2 px = corner;
    vec4 pre = texelFetch(sampler2D(soft_pre_tex, soft_smp), px, 0);
    for (int k = 0; pre.a < 0.5 && block == 2 && k < 4; ++k) {
        px = min(corner + ivec2(k & 1, k >> 1), full - 1);
        pre = texelFetch(sampler2D(soft_pre_tex, soft_smp), px, 0);
    }
    vec3 result = vec3(0.0);
    vec3 p = vec3(0.0);
    if (pre.a >= 0.5) {
        vec3 view = soft_view_pos(soft_tex((vec2(px) + 0.5) / size.xy), pre.r);
        p = eye.xyz + soft_to_world(view);
        vec3 n = normalize(soft_to_world(soft_oct_decode(pre.gb)));
        ivec2 across = ivec2(grid.xy + 0.5);
        vec2 at = (vec2(px) + 0.5) / grid.z - 0.5;
        ivec2 base = ivec2(floor(at));
        vec2 fr = at - vec2(base);
        vec3 c[9];
        for (int k = 0; k < 9; ++k) {
            c[k] = vec3(0.0);
        }
        float total = 0.0;
        int nearest = -1;
        float near_weight = -1.0;
        for (int q = 0; q < 8; ++q) {
            ivec2 o = ivec2(q & 1, (q >> 1) & 1);
            ivec2 t = clamp(base + o, ivec2(0), across - 1);
            int i = t.y * across.x + t.x + (q >> 2) * soft_probes();
            soft_meta m = soft_metas.data[i];
            if (m.at.w <= 0.0) {
                continue;
            }
            vec2 b = mix(vec2(1.0) - fr, fr, vec2(o));
            float share = b.x * b.y + 0.02;
            float w = share * soft_likeness(p, n, pre.r, m.at.xyz, m.facing.xyz);
            float loose = share * (max(dot(n, m.facing.xyz), 0.0) + 0.05) / (1.0 + length(m.at.xyz - p));
            if (loose > near_weight) {
                near_weight = loose;
                nearest = i;
            }
            if (w > 1e-5) {
                for (int k = 0; k < 9; ++k) {
                    c[k] += w * soft_sh.data[i * 9 + k].v.rgb;
                }
                total += w;
            }
        }
        if (total > 1e-4) {
            for (int k = 0; k < 9; ++k) {
                c[k] /= total;
            }
            result = fa_sh_eval(c, n);
        } else if (nearest >= 0) {
            for (int k = 0; k < 9; ++k) {
                c[k] = soft_sh.data[nearest * 9 + k].v.rgb;
            }
            result = fa_sh_eval(c, n);
        } else {
            result = soft_ambient(n);
        }
        // The contact detail the probes are too far apart for: what the depth image shows close over the surface.
        float radius = 0.35;
        float footprint = cam.z > 0.5 ? radius / cam.y : radius / max(cam.y * pre.r, 0.001);
        float pixels = clamp(footprint * 0.5 * size.y, 3.0, 48.0);
        // The samples turn the same way every frame (the average over frames below then settles on one picture); an
        // upscaler that denoises gets a new turn every frame.
        uint frame = uint(output_.x > 0.5 ? probe.x : 0.0);
        uint seed = (uint(px.x) * 2654435761u + uint(px.y) * 40503u + frame * 1566083941u) * 2u;
        float turn = soft_random(seed) * 2.0 * SOFT_PI;
        float covered = 0.0;
        for (int k = 0; k < 6; ++k) {
            float a = turn + float(k) * 2.39996323;
            float r = pixels * (float(k) + soft_random(seed + 1u)) / 6.0;
            ivec2 q = clamp(px + ivec2(vec2(cos(a), sin(a)) * max(r, 1.5)), ivec2(0), full - 1);
            vec4 other = texelFetch(sampler2D(soft_pre_tex, soft_smp), q, 0);
            if (other.a < 0.5) {
                continue;
            }
            vec3 d = soft_view_pos(soft_tex((vec2(q) + 0.5) / size.xy), other.r) - view;
            float l = length(d);
            if (l > 0.001) {
                vec3 vn = soft_oct_decode(pre.gb);
                covered += max(dot(vn, d / l) - 0.15, 0.0) * clamp(1.0 - l / radius, 0.0, 1.0);
            }
        }
        result *= 1.0 - clamp(covered / 3.0, 0.0, 0.6);
    }
    if (block == 2) {
        ivec2 blocks = (full + 1) / 2;
        float frames = 1.0;
        float depth = pre.a >= 0.5 ? pre.r : 0.0;
        if (depth > 0.0 && output_.y > 0.5) {
            vec3 v = vec3(dot(prev0.xyz, p) + prev0.w, dot(prev1.xyz, p) + prev1.w, dot(prev2.xyz, p) + prev2.w);
            // Where the point was on the frame before, in blocks (a block's value is its first pixel's).
            vec2 was = (soft_tex(soft_project(v, prev_cam, cam.z)) * size.xy - 0.5) * 0.5;
            ivec2 b = ivec2(floor(was));
            vec2 fr = was - vec2(b);
            vec4 sum = vec4(0.0);
            float total = 0.0;
            for (int k = 0; k < 4; ++k) {
                ivec2 o = ivec2(k & 1, k >> 1);
                ivec2 q = b + o;
                if (any(lessThan(q, ivec2(0))) || any(greaterThanEqual(q, blocks))) {
                    continue;
                }
                soft_past past = soft_prev_past.data[q.y * blocks.x + q.x];
                // Another surface was there: what it showed says nothing about this one.
                if (past.depth <= 0.0 || abs(past.depth + v.z) > 0.03 * -v.z + 0.02) {
                    continue;
                }
                vec4 had = vec4(unpackHalf2x16(past.rg), unpackHalf2x16(past.bn));
                // A NaN would stay in the average for ever.
                if (soft_nan(had)) {
                    continue;
                }
                vec2 w = mix(vec2(1.0) - fr, fr, vec2(o));
                sum += (w.x * w.y + 0.001) * had;
                total += w.x * w.y + 0.001;
            }
            if (total > 0.01) {
                sum /= total;
                frames = min(sum.a + 1.0, output_.z);
                result = mix(sum.rgb, result, 1.0 / frames);
            }
        }
        if (soft_nan(vec4(result, frames))) {
            result = vec3(0.0);
            frames = 1.0;
        }
        soft_pasts.data[corner.y / 2 * blocks.x + corner.x / 2] =
            soft_past(packHalf2x16(result.rg), packHalf2x16(vec2(result.b, frames)), depth, 0.0);
    }
    imageStore(soft_out_img, corner, vec4(result, block == 1 || pre.a >= 0.5 ? 1.0 : 0.0));
}
@end

@vs apply_vs
layout(binding=0) uniform soft_vs_params {
    vec4 flip;  // x = 1 when render targets have their origin at the bottom (OpenGL), 0 otherwise
};
layout(location=0) in vec2 pos;
layout(location=0) out vec2 uv;
void main() {
    gl_Position = vec4(pos, 0.0, 1.0);
    float v_top_down = 0.5 - pos.y * 0.5;
    float v_bottom_up = 0.5 + pos.y * 0.5;
    uv = vec2(pos.x * 0.5 + 0.5, mix(v_top_down, v_bottom_up, flip.x));
}
@end

@fs apply_fs
// The compute programs use these too, and a block or a texture belongs to one stage: other names here.
#define soft_params soft_apply_params
#define soft_sky_tex soft_apply_sky_tex
#define soft_smp soft_apply_smp
#define soft_pre_tex soft_apply_pre_tex
@include_block soft_params
@include_block soft_view
@include_block fa_sh
@include_block soft_sky
layout(binding=9) uniform texture2D soft_pre_tex;
layout(binding=10) uniform texture2D soft_signal_tex;
layout(binding=11) uniform texture2D soft_alb_tex;
layout(binding=12) uniform texture2D soft_mat_tex;
layout(binding=1) uniform sampler soft_apply_lin_smp;  // bilinear, for the sky's tile
layout(location=0) in vec2 uv;
out vec4 frag_color;

// Level `lv` (0 .. 4) of the sky's tile of 128 texels, in the octahedral coordinate e (mesh_common.glsl fa_probe_level).
vec3 soft_sky_level(int lv, vec2 e) {
    float wide = 128.0 / float(1 << lv);
    vec2 at = lv == 0 ? vec2(0.0) : vec2(130.0, 128.0 - 128.0 / float(1 << max(lv - 1, 0)) + 2.0 * float(lv - 1));
    vec2 px = sky.xy + at + vec2(1.0) + (e * 0.5 + vec2(0.5)) * wide;
    vec2 full = vec2(textureSize(sampler2D(soft_sky_tex, soft_apply_lin_smp), 0));
    return textureLod(sampler2D(soft_sky_tex, soft_apply_lin_smp), px / full, 0.0).rgb;
}

// What a surface of the given roughness sees of that sky toward d (fa_probe_radiance).
vec3 soft_sky_reflected(vec3 d, float rough) {
    float f = clamp(rough, 0.0, 1.0) * 4.0;
    int k = int(min(floor(f), 3.0));
    float t = f - float(k);
    vec3 p = d / max(abs(d.x) + abs(d.y) + abs(d.z), 1.0e-12);
    vec2 e = vec2(p.x, p.z);
    if (p.y < 0.0) {
        e = vec2((1.0 - abs(p.z)) * (p.x < 0.0 ? -1.0 : 1.0), (1.0 - abs(p.x)) * (p.z < 0.0 ? -1.0 : 1.0));
    }
    vec3 a = soft_sky_level(k, e);
    return t < 0.002 ? a : mix(a, soft_sky_level(k + 1, e), t);
}

// One block's share of soft_spread: its value times its weight, and the weight.
vec4 soft_block(ivec2 q, vec2 b, ivec2 full, vec3 at, vec3 n, float reach) {
    if (q.x >= full.x || q.y >= full.y) {
        return vec4(0.0);
    }
    vec4 other = texelFetch(sampler2D(soft_pre_tex, soft_smp), q, 0);
    vec4 value = texelFetch(sampler2D(soft_signal_tex, soft_smp), q, 0);
    if (other.a < 0.5 || value.a < 0.5) {
        return vec4(0.0);
    }
    float off = abs(dot(soft_view_pos(soft_tex((vec2(q) + 0.5) / size.xy), other.r) - at, n));
    float c = max(dot(n, soft_oct_decode(other.gb)), 0.0);
    float w = (b.x * b.y + 0.001) * exp(-off / reach) * c * c * c * c;
    return vec4(value.rgb * w, w);
}

// The signal of "gather" at a pixel, from the four blocks of 2x2 round it (a value at each one's first pixel): by
// distance, and only from those that lie on the pixel's own surface.
vec3 soft_spread(ivec2 px) {
    ivec2 full = ivec2(size.xy);
    ivec2 base = (px / 2) * 2;
    vec4 own = texelFetch(sampler2D(soft_signal_tex, soft_smp), base, 0);
    vec4 pre = texelFetch(sampler2D(soft_pre_tex, soft_smp), px, 0);
    vec3 n = soft_oct_decode(pre.gb);
    vec3 at = soft_view_pos(soft_tex((vec2(px) + 0.5) / size.xy), pre.r);
    vec2 f = vec2(px - base) * 0.5;
    // The four blocks written out: a loop of texel reads in a fragment shader has made WARP lose its device.
    float reach = max(0.005 * pre.r, 0.005);
    vec4 sum = soft_block(base, vec2(1.0) - f, full, at, n, reach) +
               soft_block(base + ivec2(2, 0), vec2(f.x, 1.0 - f.y), full, at, n, reach) +
               soft_block(base + ivec2(0, 2), vec2(1.0 - f.x, f.y), full, at, n, reach) +
               soft_block(base + ivec2(2, 2), f, full, at, n, reach);
    return sum.a > 1e-5 ? sum.rgb / sum.a : own.rgb;
}

// The sky as a rough surface reflects it toward d (mesh_common.glsl fa_environment): the gradient of a sky without a
// skybox, else the sky's tile of the atlas.
vec3 soft_glossy_sky(vec3 d, float rough) {
    if (gloss_top.w > 0.5) {
        return soft_sky_reflected(d, rough) * flash.x;
    }
    float blur = rough * rough;
    float h = clamp(d.y * (1.0 - 0.7 * blur), 0.0, 1.0);
    vec3 up = mix(gloss_horizon.rgb, gloss_top.rgb, pow(h, 0.55));
    vec3 down = gloss_horizon.rgb * 0.55;
    float k = smoothstep(-0.05 - 0.6 * blur, 0.05 + 0.6 * blur, d.y);
    vec3 e = mix(down, up, k);
    return mix(e, 0.5 * (gloss_top.rgb + gloss_horizon.rgb) * 0.8, blur * 0.6) * flash.x;
}

void main() {
    vec2 pix = floor(soft_tex(uv) * size.xy);
    vec2 puv = (pix + 0.5) / size.xy;
    vec3 signal = misc.x > 0.5 ? soft_spread(ivec2(floor(soft_tex(puv) * size.xy)))
                               : textureLod(sampler2D(soft_signal_tex, soft_smp), soft_tex(puv), 0.0).rgb;
    if (misc.y > 0.5) {
        frag_color = vec4(signal, 1.0);
        return;
    }
    frag_color = vec4(0.0);
    vec4 c = textureLod(sampler2D(soft_pre_tex, soft_smp), soft_tex(puv), 0.0);
    if (c.a < 0.5) {
        return;
    }
    vec4 mat = textureLod(sampler2D(soft_mat_tex, soft_smp), soft_tex(puv), 0.0);
    if (mat.a < 0.5 || mat.b > 0.75) {
        return;  // not in the G-buffer, or unlit: it takes no light
    }
    float occlusion = clamp(1.0 - 2.0 * mat.b, 0.0, 1.0);  // of the material
    vec4 base = textureLod(sampler2D(soft_alb_tex, soft_smp), soft_tex(puv), 0.0);
    if (base.a < 0.75) {
        return;  // its light is baked (a lightmap, probes): it stays as it is
    }
    vec3 albedo = base.rgb * (1.0 - mat.g);
    float dist = length(soft_view_pos(puv, c.r));
    float left = 1.0;
    if (fog.x > 0.0) {
        float tau = fog.x * dist;
        left = fog.w > 0.5 ? 1.0 - clamp((dist - fog.y) / max(fog.z - fog.y, 0.0001), 0.0, 1.0)
                           : exp(-clamp(tau * tau, 0.0, 80.0));
    }
    // What the traced light has that the ambient light of the lit shader did not.
    vec3 world = soft_to_world(soft_oct_decode(c.gb));
    vec3 delta = (signal - soft_ambient(world)) * misc.z * albedo * (occlusion * left);
    // A rough surface reflects about what reaches it from all round (trace.y: "gather"; a smooth one keeps the sky's): the
    // sky's reflection, as the lit shader added it, is swapped for the gathered light.
    float share = trace.y * smoothstep(0.35, 0.65, mat.r);
    if (share > 0.0) {
        vec3 toward = normalize(soft_view_pos(puv, c.r));
        vec3 n = soft_oct_decode(c.gb);
        float ndv = max(dot(n, -toward), 1e-4);
        // The environment BRDF of the lit shader (fa_env_brdf).
        vec4 r = mat.r * vec4(-1.0, -0.0275, -0.572, 0.022) + vec4(1.0, 0.0425, 1.04, -0.04);
        float a004 = min(r.x * r.x, exp2(-9.28 * ndv)) * r.x + r.y;
        vec2 ab = vec2(-1.04, 1.04) * a004 + r.zw;
        vec3 f0 = mix(vec3(0.04), base.rgb, mat.g);
        delta += (signal - soft_glossy_sky(soft_to_world(reflect(toward, n)), mat.r)) * (f0 * ab.x + ab.y) *
                 (share * misc.z * occlusion * left);
    }
    frag_color = vec4(misc.w == 0.0 ? delta : max(delta * misc.w, vec3(0.0)), 0.0);
}
@end

@program light light_cs
@program gather gather_cs
@program place place_cs
@program trace trace_cs
@program update update_cs
@program project project_cs
@program resolve resolve_cs
@program apply apply_vs apply_fs
