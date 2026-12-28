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
@image_sample_type soft_apply_sky_tex unfilterable_float
@sampler_type soft_apply_smp nonfiltering
@image_sample_type soft_apply_pre_tex unfilterable_float

@block soft_params
layout(binding=1) uniform soft_params {
    vec4 level_min[4];   // xyz = the window's min corner, w = the level's voxel
    vec4 level_base[4];  // xyz = the toroidal base of the page table (0 .. 15)
    vec4 sun_dir;        // xyz = toward the sun, w = 1 when there is one
    vec4 sun_color;
    vec4 ground;         // rgb = the terrain's albedo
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
    vec4 misc;           // x = frame, y = debug view (0 none, 1 fields, 2 clipmap, 3 cache), z = intensity, w = sign of the draw
    vec4 trace;          // x = pixels each way for one ray of the gather: 4 ("on") or 2 ("high")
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
@end

@block soft_sky
layout(binding=13) uniform texture2D soft_sky_tex;
layout(binding=0) uniform sampler soft_smp;

// The ambient light for a world direction, as the lit shader reads it.
vec3 soft_ambient(vec3 n) {
    vec3 a = ambient.rgb;
    if (ambient.w > 0.5) {
        vec3 c[9];
        for (int k = 0; k < 9; k++) {
            vec2 px = sky.xy + vec2(float(k) + 0.5, 128.0 + 2.5);
            vec3 v = textureLod(sampler2D(soft_sky_tex, soft_smp), px / sky.z, 0.0).rgb;
            if (sky.w > 0.5) {
                v = (v * 255.0 - 128.0) * (4.0 / 127.0);
            }
            c[k] = v;
        }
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

float soft_random(uint seed) {
    uint s = seed * 747796405u + 2891336453u;
    uint w = ((s >> ((s >> 28u) + 4u)) ^ s) * 277803737u;
    return float((w >> 22u) ^ w) * (1.0 / 4294967296.0);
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
        for (int k = 0; k < count; ++k) {
            uint two = soft_pool.data[slot * SOFT_PAGE_WORDS + 10 + (k >> 1)].v;
            int li = int((two >> uint((k & 1) * 16)) & 0xffffu) * 4;
            vec4 place = soft_lights.data[li].v;      // xyz, w = range
            vec4 colour = soft_lights.data[li + 1].v;  // rgb, w = type
            vec4 aim = soft_lights.data[li + 2].v;     // xyz = the direction, w = cos of the outer angle
            vec3 to = place.xyz - x;
            float reach = length(to);
            if (reach >= place.w || reach < 1e-4) {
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
            if (colour.w > 1.5) {
                atten *= smoothstep(aim.w, soft_lights.data[li + 3].v.x, dot(-l, aim.xyz));
            }
            if (atten <= 0.0) {
                continue;
            }
            float far_end = length(place.xyz - start) - 0.5 * h;  // short of the lamp: its own fitting casts nothing
            if (far_end > 0.0 && soft_blocked(start, normalize(place.xyz - start), far_end)) {
                continue;
            }
            direct += colour.rgb * (ndl * atten);
        }
        // One bounce: what the lit points had last time, or the ambient light where a ray leaves the world.
        vec3 bounced = vec3(0.0);
        for (uint r = 0u; r < 4u; ++r) {
            uint seed = (at * 2048u + age * 8u + r) * 2u;
            vec3 d = soft_cosine(n, soft_random(seed), soft_random(seed + 1u));
            float t;
            uint hid;
            vec3 hn;
            if (soft_march(start, d, 200.0, true, 96, 8.0, t, hid, hn)) {
                vec3 seen;
                if (soft_cached(start + d * t, hn, seen)) {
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
            // the last eight of a page's 48 are averaged, which takes the noise of four rays away.
            float share = age < 40u ? max(1.0 / float(age + 1u), 0.5) : 1.0 / float(age - 37u);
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
layout(location=0) in vec2 uv;
out vec4 frag_color;

void main() {
    vec2 pix = floor(soft_tex(uv) * size.xy);
    vec2 puv = (pix + 0.5) / size.xy;
    vec3 signal = textureLod(sampler2D(soft_signal_tex, soft_smp), soft_tex(puv), 0.0).rgb;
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
    vec3 albedo = textureLod(sampler2D(soft_alb_tex, soft_smp), soft_tex(puv), 0.0).rgb * (1.0 - mat.g);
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
    frag_color = vec4(misc.w == 0.0 ? delta : max(delta * misc.w, vec3(0.0)), 0.0);
}
@end

@program light light_cs
@program gather gather_cs
@program apply apply_vs apply_fs
