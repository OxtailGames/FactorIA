// shdc-slang: glsl430:metal_macos:metal_ios:metal_sim:hlsl5:spirv_vk
// The culling kernel of the GPU-driven path (M129.1b, engine/render/src/renderer_gpu_scene.h): one thread per instance record. It picks
// the instance's level of detail (the rule of fa/scene/lod.cpp and of LodFades without a cross-fade) with the camera, then tests its box
// against every view (the camera, then the shadow maps: the rule of box_in_frustum, mesh_batch.cpp, and the range sphere of a local
// light) and appends the instance to that view's list of its level: a row of the per-instance vertex buffer the mesh programs already
// read (the model matrix with the palette and tint values in its 4th row), and, for the camera, the previous model of the motion vectors.
// The instanceCount words of the indirect draw arguments are the lists' counters.
// With the camera's depth pyramid (SceneSettings.occlusionMode) the camera is culled twice. Phase 1 lists what the camera saw
// the frame before (the list the depth prepass draws first). The pyramid kernel below reduces that depth, and phase 2 tests
// every instance in the camera's frustum against it: those in view go to the list the main pass draws, and those phase 1 did
// not list also to a second list the prepass draws on top. An instance is only ever hidden by what this frame has drawn.
// The camera's list of a level can be written near to far (order.y bins of view depth): a first pass culls and counts the
// instances of each bin, a second writes their rows behind those of the nearer bins.
// No GLES3 / WebGL2 version (compute shaders).
@module gpu_cull

@cs cs
layout(local_size_x=64, local_size_y=1, local_size_z=1) in;

// 128 bytes (GpuInstance, renderer_gpu_scene.h).
struct gc_instance {
    vec4 m0; vec4 m1; vec4 m2;  // the model matrix's first three rows
    vec4 p0; vec4 p1; vec4 p2;  // the previous game frame's
    vec4 extra;                 // the values of the instance matrix's 4th row (set_instance_extra)
    uvec4 info;                 // x = chain, y = flags (1 alive, 2 casts shadows), z = generation of the slot, w = 0
};
struct gc_table { uvec4 a; uvec4 b; uvec4 c; };  // a chain of levels or a bucket (GpuTable, renderer_gpu_scene.cpp)
// A chain: a = the bucket of each level, b = the distance or screen size of each (floats; level 0 has none),
//          c = x 1 by screen size, y levels (1 to 4).
// A bucket: a = bmin and b = bmax (floats: the culling box of the level's mesh, in model space), a.w = how far the wind
//          moves a vertex (a float, metres in the world; the box is grown by it),
//          c = x first instance row in a view's region, y first argument row, z parts, w rows.
struct gc_view_item {
    vec4 c0; vec4 c1; vec4 c2; vec4 c3;  // the view projection, by columns
    vec4 sphere;                // the range of a local light (w < 0: none)
    uvec4 base;                 // x = first instance row of the view, y = first argument row, z = flags (1 camera, 2 depth 0 to 1)
};
struct gc_row { vec4 c0; vec4 c1; vec4 c2; vec4 c3; };  // one per-instance vertex of the mesh programs (64 bytes)
struct gc_prev_row { vec4 r0; vec4 r1; vec4 r2; };      // PrevModelRows (48 bytes)
struct gc_word { uint v; };
struct gc_depth { float v; };

layout(binding=0) readonly buffer gc_instances_buf { gc_instance item[]; } gc_instances;
layout(binding=1) readonly buffer gc_tables_buf { gc_table item[]; } gc_tables;  // the chains, then the buckets
layout(binding=2) readonly buffer gc_views_buf { gc_view_item item[]; } gc_views;
layout(binding=3) readonly buffer gc_pyramid_buf { gc_depth item[]; } gc_pyramid;  // the farthest depth, level after level
layout(binding=4) writeonly buffer gc_rows_buf { gc_row item[]; } gc_rows;
layout(binding=5) writeonly buffer gc_prevs_buf { gc_prev_row item[]; } gc_prevs;
layout(binding=6) buffer gc_args_buf { gc_word item[]; } gc_args;  // 5 words a row: the second is instanceCount
// generation << 8 | 128 and the bin << 3 when it is in the ordered list of this phase | 4 when the camera saw it the
// frame before | the level of that frame
layout(binding=7) buffer gc_state_buf { gc_word item[]; } gc_state;
layout(binding=0) uniform gpu_cull_params {
    ivec4 counts;   // x = instance records, y = views a list is culled for, z = 1 when the previous matrices are good,
                    // w = the word of gc_args that counts the instances some shadow map draws (w + 1: those in the camera's
                    // frustum, when the pyramid is used)
    vec4 camera;    // xyz = the camera's position, w = what a distance is multiplied by before a level is picked
    vec4 lod_view;  // x = 1 perspective, y = tan(fovY / 2), z = half the height of an orthographic view
    ivec4 occlusion;  // x = the phase (0: no pyramid), y = the view of the second list, z = the view of the main list,
                      // w = the first bucket in gc_tables
    ivec4 pyramid;    // x, y = the texels of level 0, z = levels, w = rows of a view (the second list's previous models)
    vec4 depth_size;  // x, y = the pixels of the depth image
    vec4 ahead;       // xyz = the way the camera looks
    ivec4 order;      // x = the word of gc_args where the words of the bins begin (32 a bucket and list: 16 counts, 16 rows
                      // taken), y = 1 when the camera's lists are written near to far, z = the pass, w = the buckets
};

uint gc_pick(vec4 threshold, uint levels, bool by_size, float dist, float screen) {
    uint level = 0u;
    float best = by_size ? 3.0e38 : -1.0;
    for (uint k = 1u; k < levels; ++k) {
        float at = threshold[k];
        if (by_size) {
            if (screen < at && at <= best) { best = at; level = k; }
        } else if (at <= dist && at >= best) {
            best = at;
            level = k;
        }
    }
    return level;
}

float gc_screen_size(float diameter, float dist) {
    float h = lod_view.x > 0.5 ? 2.0 * max(dist, 0.0001) * lod_view.y : 2.0 * lod_view.z;
    return h > 0.0 ? diameter / h : 3.0e38;
}

bool gc_outside(mat4 m, vec3 bmin, vec3 bmax, bool z01) {
    uint outside = 63u;
    for (uint c = 0u; c < 8u && outside != 0u; ++c) {
        vec3 corner = vec3((c & 1u) != 0u ? bmax.x : bmin.x, (c & 2u) != 0u ? bmax.y : bmin.y,
                           (c & 4u) != 0u ? bmax.z : bmin.z);
        vec4 p = m * vec4(corner, 1.0);
        uint out_bits = 0u;
        if (p.x < -p.w) out_bits |= 1u;
        if (p.x > p.w) out_bits |= 2u;
        if (p.y < -p.w) out_bits |= 4u;
        if (p.y > p.w) out_bits |= 8u;
        if (p.z < (z01 ? 0.0 : -p.w)) out_bits |= 16u;
        if (p.z > p.w) out_bits |= 32u;
        outside &= out_bits;
    }
    return outside != 0u;
}

// True when every pixel the box can cover holds something nearer than its nearest corner. `m`: the camera's view projection times
// the model; the clip w of a perspective matrix is the view depth the pyramid holds.
bool gc_hidden(mat4 m, vec3 bmin, vec3 bmax) {
    vec2 lo = vec2(1.0e30);
    vec2 hi = vec2(-1.0e30);
    float near_w = 3.0e38;
    for (uint c = 0u; c < 8u; ++c) {
        vec3 corner = vec3((c & 1u) != 0u ? bmax.x : bmin.x, (c & 2u) != 0u ? bmax.y : bmin.y,
                           (c & 4u) != 0u ? bmax.z : bmin.z);
        vec4 p = m * vec4(corner, 1.0);
        if (p.w <= 0.02) return false;  // behind the near plane: no rectangle on screen
        vec2 uv = vec2(0.5 + 0.5 * p.x / p.w, 0.5 - 0.5 * p.y / p.w);  // row 0 at the top
        lo = min(lo, uv);
        hi = max(hi, uv);
        near_w = min(near_w, p.w);
    }
    // Texels of level 0 (2 x 2 pixels each), one pixel more on every side.
    ivec2 size = pyramid.xy;
    ivec2 t0 = clamp(ivec2(floor((clamp(lo, 0.0, 1.0) * depth_size.xy - 1.0) * 0.5)), ivec2(0), size - 1);
    ivec2 t1 = clamp(ivec2(floor((clamp(hi, 0.0, 1.0) * depth_size.xy + 1.0) * 0.5)), ivec2(0), size - 1);
    int offset = 0;
    for (int level = 1; level < pyramid.z; ++level) {
        if (t1.x - t0.x <= 1 && t1.y - t0.y <= 1) break;
        offset += size.x * size.y;
        size = (size + 1) / 2;
        t0 /= 2;
        t1 /= 2;
    }
    float farthest = 0.0;
    for (int y = t0.y; y <= t1.y && y < t0.y + 2; ++y)
        for (int x = t0.x; x <= t1.x && x < t0.x + 2; ++x)
            farthest = max(farthest, gc_pyramid.item[offset + y * size.x + x].v);
    return near_w > farthest * (1.0 + 1.0 / 256.0);
}

// Counts the instance into the bucket's list of `view`; its place in the order of the atomics.
uint gc_take(gc_table b, uint view) {
    uint row = gc_views.item[view].base.y + b.c.y;
    uint at = atomicAdd(gc_args.item[row * 5u + 1u].v, 1u);
    for (uint p = 1u; p < b.c.z; ++p) atomicAdd(gc_args.item[(row + p) * 5u + 1u].v, 1u);
    return at;
}

// Writes the instance into row `at` of the bucket in `view`'s list. `prev_base`: where this list's previous models begin,
// or -1 when it has none.
void gc_write(gc_instance s, gc_table b, uint view, uint at, int prev_base) {
    if (at >= b.c.w) return;  // never: a bucket has a row for each of its instances
    uint slot = b.c.x + at;
    gc_row r;
    r.c0 = vec4(s.m0.x, s.m1.x, s.m2.x, s.extra.x);
    r.c1 = vec4(s.m0.y, s.m1.y, s.m2.y, s.extra.y);
    r.c2 = vec4(s.m0.z, s.m1.z, s.m2.z, s.extra.z);
    r.c3 = vec4(s.m0.w, s.m1.w, s.m2.w, s.extra.w);
    gc_rows.item[gc_views.item[view].base.x + slot] = r;
    if (prev_base >= 0) {
        gc_prev_row prev;
        bool good = counts.z != 0;
        prev.r0 = good ? s.p0 : s.m0;
        prev.r1 = good ? s.p1 : s.m1;
        prev.r2 = good ? s.p2 : s.m2;
        gc_prevs.item[uint(prev_base) + slot] = prev;
    }
}

void gc_append(gc_instance s, gc_table b, uint view, int prev_base) { gc_write(s, b, view, gc_take(b, view), prev_base); }

// The words of the bins of a bucket in the list of this phase.
uint gc_bins(uint bucket) { return uint(order.x) + ((occlusion.x == 2 ? uint(order.w) : 0u) + bucket) * 32u; }

// Counts the instance into its bin of the list of `view`: 16 bins of view depth, two to each doubling from 4 m.
uint gc_count(gc_table b, uint bucket, uint view, vec3 centre) {
    float depth = dot(centre - camera.xyz, ahead.xyz);
    uint bin = uint(clamp(log2(max(depth, 4.0) * 0.25) * 2.0, 0.0, 15.0));
    gc_take(b, view);
    atomicAdd(gc_args.item[gc_bins(bucket) + bin].v, 1u);
    return bin;
}

// The second pass: the row of an instance the first one listed, behind the rows of the nearer bins.
void gc_place(uint i) {
    uint word = gc_state.item[i].v;
    if ((word & 128u) == 0u) return;
    gc_instance s = gc_instances.item[i];
    uint bucket = gc_tables.item[s.info.x].a[word & 3u];
    uint bin = (word >> 3u) & 15u;
    uint bins = gc_bins(bucket);
    uint at = atomicAdd(gc_args.item[bins + 16u + bin].v, 1u);
    for (uint k = 0u; k < bin; ++k) at += gc_args.item[bins + k].v;
    bool second = occlusion.x == 2;
    gc_write(s, gc_tables.item[uint(occlusion.w) + bucket], second ? uint(occlusion.z) : 0u, at, second ? -1 : 0);
}

void main() {
    uint i = gl_GlobalInvocationID.x;
    if (i >= uint(counts.x)) return;
    if (order.z != 0) {
        gc_place(i);
        return;
    }
    gc_instance s = gc_instances.item[i];
    if ((s.info.y & 1u) == 0u) {
        if (order.y != 0) gc_state.item[i].v &= ~128u;  // nothing for the second pass to place
        return;
    }
    gc_table ch = gc_tables.item[s.info.x];
    mat4 model = mat4(vec4(s.m0.x, s.m1.x, s.m2.x, 0.0), vec4(s.m0.y, s.m1.y, s.m2.y, 0.0),
                      vec4(s.m0.z, s.m1.z, s.m2.z, 0.0), vec4(s.m0.w, s.m1.w, s.m2.w, 1.0));
    float scale = max(max(length(model[0].xyz), length(model[1].xyz)), length(model[2].xyz));
    uint generation = s.info.z & 0xffffffu;
    uint before = gc_state.item[i].v;
    if ((before >> 8u) != generation) before = 0u;  // another record had this slot
    uint seen = before & 4u;
    uint level = before & 3u;
    if (occlusion.x != 2) {  // phase 2 keeps the level phase 1 picked
        level = 0u;
        if (ch.c.y > 1u) {
            bool by_size = ch.c.x == 1u;
            float dist = length(model[3].xyz - camera.xyz) * camera.w;
            float screen = 0.0;
            if (by_size) {
                gc_table near_level = gc_tables.item[uint(occlusion.w) + ch.a.x];
                screen = gc_screen_size(length(uintBitsToFloat(near_level.b.xyz) - uintBitsToFloat(near_level.a.xyz)) * scale,
                                        dist);
            }
            vec4 threshold = uintBitsToFloat(ch.b);
            level = gc_pick(threshold, ch.c.y, by_size, dist, screen);
            // The hysteresis of LodFades: the level of the frame before stays while the pick farther away would take it.
            uint farther = gc_pick(threshold, ch.c.y, by_size, dist * 1.05, screen * 0.95);
            if (before != 0u) level = max(level, min(before & 3u, farther));
        }
    }
    gc_table b = gc_tables.item[uint(occlusion.w) + ch.a[level]];
    vec3 bmin = uintBitsToFloat(b.a.xyz);
    vec3 bmax = uintBitsToFloat(b.b.xyz);
    float sway = uintBitsToFloat(b.a.w);  // metres the wind can move a vertex, in the world
    if (sway > 0.0) {
        // In model space: the rows of the inverse of the model matrix are these over its determinant.
        vec3 r0 = cross(model[1].xyz, model[2].xyz);
        vec3 r1 = cross(model[2].xyz, model[0].xyz);
        vec3 r2 = cross(model[0].xyz, model[1].xyz);
        float det = abs(dot(model[0].xyz, r0));
        if (det > 0.0) {
            vec3 grow = vec3(length(r0), length(r1), length(r2)) * (sway / det);
            bmin -= grow;
            bmax += grow;
        }
    }

    if (occlusion.x == 2) {
        gc_view_item cam = gc_views.item[0];
        mat4 m = mat4(cam.c0, cam.c1, cam.c2, cam.c3) * model;
        bool visible = false;
        if (!gc_outside(m, bmin, bmax, (cam.base.z & 2u) != 0u)) {
            atomicAdd(gc_args.item[uint(counts.w) + 1u].v, 1u);
            visible = !gc_hidden(m, bmin, bmax);
        }
        uint placed = 0u;  // the bit and the bin gc_place reads
        if (visible) {
            if (order.y != 0)
                placed = 128u | gc_count(b, ch.a[level], uint(occlusion.z), (model * vec4((bmin + bmax) * 0.5, 1.0)).xyz) << 3u;
            else
                gc_append(s, b, uint(occlusion.z), -1);
            if (seen == 0u) gc_append(s, b, uint(occlusion.y), pyramid.w);
        }
        gc_state.item[i].v = (generation << 8u) | (visible ? 4u : 0u) | level | placed;
        return;
    }

    bool shadowed = false;
    uint placed = 0u;
    for (uint v = 0u; v < uint(counts.y); ++v) {
        gc_view_item view = gc_views.item[v];
        bool camera_view = (view.base.z & 1u) != 0u;
        if (!camera_view && (s.info.y & 2u) == 0u) continue;
        if (camera_view && occlusion.x == 1 && seen == 0u) continue;
        if (view.sphere.w >= 0.0) {
            vec3 centre = (model * vec4((bmin + bmax) * 0.5, 1.0)).xyz;
            float radius = 0.5 * length(bmax - bmin) * scale;
            if (length(centre - view.sphere.xyz) > view.sphere.w + radius) continue;
        }
        if (gc_outside(mat4(view.c0, view.c1, view.c2, view.c3) * model, bmin, bmax, (view.base.z & 2u) != 0u)) continue;
        shadowed = shadowed || !camera_view;
        if (camera_view && order.y != 0)
            placed = 128u | gc_count(b, ch.a[level], v, (model * vec4((bmin + bmax) * 0.5, 1.0)).xyz) << 3u;
        else
            gc_append(s, b, v, camera_view ? 0 : -1);
    }
    gc_state.item[i].v = (generation << 8u) | seen | level | placed;
    if (shadowed) atomicAdd(gc_args.item[uint(counts.w)].v, 1u);
}
@end

@program gpu_cull cs

// The depth pyramid of the camera from its depth and normal prepass (r = view depth, a = 1 where a mesh was drawn): one
// dispatch a level, each texel the farthest of the 2 x 2 under it. A pixel that shows no mesh is farther than anything.
@cs pyramid_cs
layout(local_size_x=8, local_size_y=8, local_size_z=1) in;
struct gp_depth { float v; };
layout(binding=0) buffer gp_pyramid_buf { gp_depth item[]; } gp_pyramid;
layout(binding=1) uniform texture2D gp_prepass_tex;
layout(binding=0) uniform sampler gp_prepass_smp;
@image_sample_type gp_prepass_tex unfilterable_float
@sampler_type gp_prepass_smp nonfiltering
layout(binding=0) uniform gpu_pyramid_params {
    ivec4 source;  // x = first texel of the level above, y, z = its size, w = 1 when the source is the prepass image
    ivec4 target;  // x = first texel of this level, y, z = its size, w = 1 when the image's row 0 is the bottom
};

void main() {
    ivec2 at = ivec2(gl_GlobalInvocationID.xy);
    if (at.x >= target.y || at.y >= target.z) return;
    float farthest = 0.0;
    for (int c = 0; c < 4; ++c) {
        ivec2 from = min(at * 2 + ivec2(c & 1, c >> 1), source.yz - 1);
        float d;
        if (source.w != 0) {
            int row = target.w != 0 ? source.z - 1 - from.y : from.y;
            vec4 t = texelFetch(sampler2D(gp_prepass_tex, gp_prepass_smp), ivec2(from.x, row), 0);
            d = t.a > 0.5 ? t.r : 3.0e38;
        } else {
            d = gp_pyramid.item[source.x + from.y * source.y + from.x].v;
        }
        farthest = max(farthest, d);
    }
    gp_pyramid.item[target.x + at.y * target.y + at.x].v = farthest;
}
@end

@program gpu_pyramid pyramid_cs
