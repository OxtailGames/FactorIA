// shdc-slang: glsl430:metal_macos:metal_ios:metal_sim:hlsl5:spirv_vk
// The culling kernel of the GPU-driven path (M129.1b, engine/render/src/renderer_gpu_scene.h): one thread per instance record. It picks
// the instance's level of detail (the rule of fa/scene/lod.cpp and of LodFades without a cross-fade) with the camera, then tests its box
// against every view (the camera, then the shadow maps: the rule of box_in_frustum, mesh_batch.cpp, and the range sphere of a local
// light) and appends the instance to that view's list of its level: a row of the per-instance vertex buffer the mesh programs already
// read (the model matrix with the palette and tint values in its 4th row), and, for the camera, the previous model of the motion vectors.
// The instanceCount words of the indirect draw arguments are the lists' counters. No GLES3 / WebGL2 version (compute shaders).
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
struct gc_chain {
    uvec4 bucket;               // the bucket of each level
    vec4 threshold;             // the distance or screen size of each level (level 0 has none)
    uvec4 info;                 // x = 1 by screen size, y = levels (1 to 4)
};
struct gc_bucket {
    vec4 bmin; vec4 bmax;       // the culling box of the level's mesh, in model space
    uvec4 info;                 // x = first instance row of the bucket in a view's region, y = first argument row, z = parts, w = rows
};
struct gc_view_item {
    vec4 c0; vec4 c1; vec4 c2; vec4 c3;  // the view projection, by columns
    vec4 sphere;                // the range of a local light (w < 0: none)
    uvec4 base;                 // x = first instance row of the view, y = first argument row, z = flags (1 camera, 2 depth 0 to 1)
};
struct gc_row { vec4 c0; vec4 c1; vec4 c2; vec4 c3; };  // one per-instance vertex of the mesh programs (64 bytes)
struct gc_prev_row { vec4 r0; vec4 r1; vec4 r2; };      // PrevModelRows (48 bytes)
struct gc_word { uint v; };

layout(binding=0) readonly buffer gc_instances_buf { gc_instance item[]; } gc_instances;
layout(binding=1) readonly buffer gc_chains_buf { gc_chain item[]; } gc_chains;
layout(binding=2) readonly buffer gc_buckets_buf { gc_bucket item[]; } gc_buckets;
layout(binding=3) readonly buffer gc_views_buf { gc_view_item item[]; } gc_views;
layout(binding=4) writeonly buffer gc_rows_buf { gc_row item[]; } gc_rows;
layout(binding=5) writeonly buffer gc_prevs_buf { gc_prev_row item[]; } gc_prevs;
layout(binding=6) buffer gc_args_buf { gc_word item[]; } gc_args;  // 5 words a row: the second is instanceCount
layout(binding=7) buffer gc_state_buf { gc_word item[]; } gc_state;// generation << 8 | the level of the frame before
layout(binding=0) uniform gpu_cull_params {
    ivec4 counts;   // x = instance records, y = views, z = 1 when the previous matrices are good,
                    // w = the word of gc_args that counts the instances some shadow map draws
    vec4 camera;    // xyz = the camera's position, w = what a distance is multiplied by before a level is picked
    vec4 lod_view;  // x = 1 perspective, y = tan(fovY / 2), z = half the height of an orthographic view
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

void main() {
    uint i = gl_GlobalInvocationID.x;
    if (i >= uint(counts.x)) return;
    gc_instance s = gc_instances.item[i];
    if ((s.info.y & 1u) == 0u) return;
    gc_chain ch = gc_chains.item[s.info.x];
    mat4 model = mat4(vec4(s.m0.x, s.m1.x, s.m2.x, 0.0), vec4(s.m0.y, s.m1.y, s.m2.y, 0.0),
                      vec4(s.m0.z, s.m1.z, s.m2.z, 0.0), vec4(s.m0.w, s.m1.w, s.m2.w, 1.0));
    float scale = max(max(length(model[0].xyz), length(model[1].xyz)), length(model[2].xyz));

    uint level = 0u;
    if (ch.info.y > 1u) {
        bool by_size = ch.info.x == 1u;
        float dist = length(model[3].xyz - camera.xyz) * camera.w;
        float screen = 0.0;
        if (by_size) {
            gc_bucket near_level = gc_buckets.item[ch.bucket.x];
            screen = gc_screen_size(length(near_level.bmax.xyz - near_level.bmin.xyz) * scale, dist);
        }
        level = gc_pick(ch.threshold, ch.info.y, by_size, dist, screen);
        // The hysteresis of LodFades: the level of the frame before stays while the pick farther away would take it.
        uint farther = gc_pick(ch.threshold, ch.info.y, by_size, dist * 1.05, screen * 0.95);
        uint before = gc_state.item[i].v;
        uint generation = s.info.z & 0xffffffu;
        if ((before >> 8u) == generation) level = max(level, min(before & 0xffu, farther));
        gc_state.item[i].v = (generation << 8u) | level;
    }
    uint which = ch.bucket[level];
    gc_bucket b = gc_buckets.item[which];
    vec3 bmin = b.bmin.xyz;
    vec3 bmax = b.bmax.xyz;

    bool shadowed = false;
    for (uint v = 0u; v < uint(counts.y); ++v) {
        gc_view_item view = gc_views.item[v];
        bool camera_view = (view.base.z & 1u) != 0u;
        if (!camera_view && (s.info.y & 2u) == 0u) continue;
        if (view.sphere.w >= 0.0) {
            vec3 centre = (model * vec4((bmin + bmax) * 0.5, 1.0)).xyz;
            float radius = 0.5 * length(bmax - bmin) * scale;
            if (length(centre - view.sphere.xyz) > view.sphere.w + radius) continue;
        }
        mat4 m = mat4(view.c0, view.c1, view.c2, view.c3) * model;
        bool z01 = (view.base.z & 2u) != 0u;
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
        if (outside != 0u) continue;
        shadowed = shadowed || !camera_view;
        uint row = view.base.y + b.info.y;
        uint at = atomicAdd(gc_args.item[row * 5u + 1u].v, 1u);
        for (uint p = 1u; p < b.info.z; ++p) atomicAdd(gc_args.item[(row + p) * 5u + 1u].v, 1u);
        if (at >= b.info.w) continue;  // never: a bucket has a row for each of its instances
        uint slot = b.info.x + at;
        gc_row r;
        r.c0 = vec4(s.m0.x, s.m1.x, s.m2.x, s.extra.x);
        r.c1 = vec4(s.m0.y, s.m1.y, s.m2.y, s.extra.y);
        r.c2 = vec4(s.m0.z, s.m1.z, s.m2.z, s.extra.z);
        r.c3 = vec4(s.m0.w, s.m1.w, s.m2.w, s.extra.w);
        gc_rows.item[view.base.x + slot] = r;
        if (camera_view) {
            gc_prev_row prev;
            bool good = counts.z != 0;
            prev.r0 = good ? s.p0 : s.m0;
            prev.r1 = good ? s.p1 : s.m1;
            prev.r2 = good ? s.p2 : s.m2;
            gc_prevs.item[slot] = prev;
        }
    }
    if (shadowed) atomicAdd(gc_args.item[uint(counts.w)].v, 1u);
}
@end

@program gpu_cull cs
