// shdc-slang: glsl430:metal_macos:metal_ios:metal_sim:hlsl5:spirv_vk
// The cut of mesh clusters (M129.3a; renderer_clusters.h, docs/design/ARCHITECTURE_MESH_CLUSTERS.md). It runs after
// gpu_cull.glsl, once for every list of instances that kernel made for a clustered mesh, in four dispatches:
//   cluster_expand  one thread per instance: appends the runs of 64 clusters of the levels the instance can take
//   cluster_finish  (mode 0) writes the arguments of the next dispatch from how many runs there are
//   cluster_cull    one thread per cluster of each run: the rule of clusters::choose_clusters, then cone, frustum, light
//                   range and depth pyramid; appends (instance, cluster) to the list of the cluster's part
//   cluster_finish  (mode 1) writes one indirect draw per part
// Only some pages of a cluster file are resident (M129.4a; cluster_store.h). A group whose finer clusters are not says an
// error of 0 in its record, so the rule stops above it; cluster_cull also asks for the pages the view would use: for each
// cluster of a group whose real error is too large, the page it is in, with how many times too large as its priority.
// A list that does not hold what was chosen draws every instance with its coarsest clusters instead: no holes.
// A skinned mesh has kernels of its own (MC_SKIN): its error is judged, for every group alike, at the sphere of the pose the
// instance is in now, grown by the most a joint stretches, so the cut has no crack in any pose; each cluster's sphere is that
// of its rest sphere moved by the joints that move it (or the pose's, when they are too many), and no cone culls it.
// No GLES3 / WebGL2 version (compute shaders).
@module cluster_cull

@block mc_common
struct mc_entry { uvec2 v; };
struct mc_word { uint v; };
struct mc_texel { float v; };
struct mc_row { vec4 c0; vec4 c1; vec4 c2; vec4 c3; };
layout(binding=0) uniform mc_cut {
    vec4 planes[6];   // of the view's frustum, pointing in
    mat4 view_proj;   // for the depth pyramid
    vec4 eye;         // xyz = where the view looks from, w = 1 perspective, 0 orthographic
    vec4 cam_eye;     // xyz = the camera, w = 1 perspective
    vec4 lod;         // x = pixels (texels) per unit of the view, y = pixel error, z = near distance, w = the camera's pixels per unit
    vec4 sphere;      // the range of a local light: centre and radius, w < 0 none
    ivec4 mc_slot_i;       // x = the word of the instance count, y = first instance row, z = first run, w = runs that fit
    ivec4 mc_lists_i;      // x = first counter of the draw, y = first list entry, z = entries per part, w = parts
    ivec4 mc_flags_i;      // x = parts drawn two sided (bits), y = 1 test the pyramid, z = 1 a shadow view: also the camera's error
    ivec4 mc_outputs_i;    // x = mode of cluster_finish, y = the draw's dispatch arguments, z = its draw arguments, w = camera near, as float bits
    ivec4 pyramid;    // x, y = the texels of level 0, z = levels
    vec4 depth_size;  // xy = the depth image in pixels
    ivec4 mc_model_i;      // x = the word the model's tables start at, in the pool that holds every model's, y = its wants in mc_ctrl
                           // z = (float bits) how far the wind can move a vertex of weight 1 of this draw, in world units
    ivec4 mc_index_i;      // x = the first triangle of the cut's indices, y = triangles a part (0: no indices are written)
};
// Uniform blocks hold float and int only.
#define slot uvec4(mc_slot_i)
#define lists uvec4(mc_lists_i)
#define flags uvec4(mc_flags_i)
#define outputs uvec4(mc_outputs_i)
#define MODEL uint(mc_model_i.x)
@end

// The error rule. ppu: pixels per unit of length at distance 1 (at any distance for an orthographic view).
@block mc_rule
float mc_reach(vec4 from, vec3 centre, float radius, float near_distance) {
    return from.w > 0.5 ? max(length(from.xyz - centre) - radius, near_distance) : 1.0;
}
// Is an error of `error` small enough when the surface is `reach` from the view and `cam_reach` from the camera?
bool mc_small_at(float error, float reach, float cam_reach) {
    bool small_here = error * lod.x <= lod.y * reach;
    // A shadow is never coarser than what the camera would draw at that distance: the caster stays on the receiver.
    if (flags.z != 0u) small_here = small_here && error * lod.w <= lod.y * cam_reach;
    return small_here;
}
// The most the matrix of an instance can stretch a length: the longest column when the columns are at right angles (a
// rotation and a scale), and the largest row sum of their Gram matrix in general (never less than the true stretch; a
// shear: a scaled parent with a turned child). `skewed`: they are not at right angles, so angles are not kept.
float mc_scale(mc_row row, out bool skewed) {
    vec3 a = row.c0.xyz;
    vec3 b = row.c1.xyz;
    vec3 c = row.c2.xyz;
    vec3 own = vec3(dot(a, a), dot(b, b), dot(c, c));
    vec3 off = abs(vec3(dot(a, b), dot(a, c), dot(b, c)));
    skewed = off.x * off.x > 1.0e-6 * own.x * own.y || off.y * off.y > 1.0e-6 * own.x * own.z ||
             off.z * off.z > 1.0e-6 * own.y * own.z;
    return sqrt(max(max(own.x + off.x + off.y, own.y + off.x + off.z), own.z + off.y + off.z));
}
@end

// The palettes of the skinned records (renderer_gpu_skin.h): 1024 texels a row, three a joint (the rows of its matrix);
// after the palettes of a record come the sphere of its pose in model space and the most a joint of it stretches.
@block mc_skin
layout(binding=8) uniform texture2D mc_pal_tex;
layout(binding=0) uniform sampler mc_pal_smp;
@image_sample_type mc_pal_tex unfilterable_float
@sampler_type mc_pal_smp nonfiltering
vec4 mc_pal(int t) { return texelFetch(sampler2D(mc_pal_tex, mc_pal_smp), ivec2(t & 1023, t >> 10), 0); }
// The sphere of the pose, in model space (xyz, radius), and the stretch: of the record at `base` of a model of `joints`.
vec4 mc_pose;
float mc_stretch;
void mc_load_pose(int base, int joints) {
    int t = base + joints * 3;
    mc_pose = mc_pal(t);
    mc_stretch = max(mc_pal(t + 1).x, 1.0);
}
@end

@block mc_expand_body
layout(local_size_x=64, local_size_y=1, local_size_z=1) in;
@include_block mc_common
@include_block mc_rule
layout(binding=0) readonly buffer mc_data_buf { mc_word w[]; } mc_data;
layout(binding=1) readonly buffer mc_rows_buf { mc_row item[]; } mc_rows;
layout(binding=2) readonly buffer mc_counts_buf { mc_word w[]; } mc_counts;
layout(binding=3) buffer mc_runs_buf { mc_entry item[]; } mc_runs;
layout(binding=4) buffer mc_ctrl_buf { mc_word w[]; } mc_ctrl;

void main() {
    uint i = gl_GlobalInvocationID.x;
    if (i >= mc_counts.w[slot.x].v) return;
    mc_row row = mc_rows.item[slot.y + i];
    bool skewed;
    float scale = mc_scale(row, skewed);
#ifdef MC_SKIN
    mc_load_pose(int(row.c0.w), int(mc_data.w[MODEL + 11u].v));
    vec3 local_centre = mc_pose.xyz;
    float radius = mc_pose.w * scale;
    float error_scale = scale * mc_stretch;
#else
    vec3 local_centre = vec3(uintBitsToFloat(mc_data.w[MODEL + 12u].v), uintBitsToFloat(mc_data.w[MODEL + 13u].v),
                             uintBitsToFloat(mc_data.w[MODEL + 14u].v));
    float radius = uintBitsToFloat(mc_data.w[MODEL + 15u].v) * scale;
    float error_scale = scale;
#endif
    vec3 centre = row.c0.xyz * local_centre.x + row.c1.xyz * local_centre.y + row.c2.xyz * local_centre.z + row.c3.xyz;
    float cam_near = uintBitsToFloat(outputs.w);
    // The nearest and the farthest any group of the mesh can be from the view and from the camera.
    float nearest = mc_reach(eye, centre, radius, lod.z);
    float farthest = eye.w > 0.5 ? max(length(eye.xyz - centre) + radius, lod.z) : 1.0;
    float cam_nearest = mc_reach(cam_eye, centre, radius, cam_near);
    float cam_farthest = cam_eye.w > 0.5 ? max(length(cam_eye.xyz - centre) + radius, cam_near) : 1.0;
    uint levels = min(mc_data.w[MODEL + 3u].v, 32u);
    for (uint l = 0u; l < levels; ++l) {
        uint at = MODEL + mc_data.w[MODEL + 8u].v + l * 4u;
        uint first = mc_data.w[at].v;
        uint end = mc_data.w[at + 1u].v;
        // Every group that replaces this level is small enough wherever it is: none of the level is taken.
        float parent_error = uintBitsToFloat(mc_data.w[at + 2u].v) * error_scale;
        if (mc_small_at(parent_error, nearest, cam_nearest)) continue;
        // No group that made this level is small enough, even at the far side.
        float own_error = uintBitsToFloat(mc_data.w[at + 3u].v) * error_scale;
        if (own_error > 0.0 && !mc_small_at(own_error, farthest, cam_farthest)) continue;
        uint count = end - first;
        uint runs = (count + 63u) / 64u;
        uint base = atomicAdd(mc_ctrl.w[lists.x].v, runs);
        atomicAdd(mc_ctrl.w[lists.x + 1u].v, count);
        for (uint k = 0u; k < runs && base + k < slot.w; ++k)
            mc_runs.item[slot.z + base + k].v = uvec2(i, (first + k * 64u) | (min(count - k * 64u, 64u) << 24));
    }
}
@end

@cs expand_cs
@include_block mc_expand_body
@end

@cs skin_expand_cs
#define MC_SKIN
@include_block mc_skin
@include_block mc_expand_body
@end

@block mc_cull_body
layout(local_size_x=64, local_size_y=1, local_size_z=1) in;
@include_block mc_common
@include_block mc_rule
layout(binding=0) readonly buffer mc_data_buf { mc_word w[]; } mc_data;
layout(binding=1) readonly buffer mc_rows_buf { mc_row item[]; } mc_rows;
layout(binding=3) buffer mc_runs_buf { mc_entry item[]; } mc_runs;
layout(binding=4) buffer mc_ctrl_buf { mc_word w[]; } mc_ctrl;
layout(binding=5) buffer mc_list_buf { mc_entry item[]; } mc_list;
layout(binding=6) writeonly buffer mc_indices_buf { mc_word w[]; } mc_indices;
layout(binding=2) readonly buffer mc_pyramid_buf { mc_texel depth[]; } mc_pyramid;

vec3 mc_to_world(mc_row row, vec3 p) { return row.c0.xyz * p.x + row.c1.xyz * p.y + row.c2.xyz * p.z + row.c3.xyz; }

// The sphere the errors of the group at word `at` are judged at, in the world, and what they are multiplied by: of a
// skinned mesh the whole pose's, the same for every group of the instance.
float mc_group_sphere(uint at, mc_row row, float scale, out vec3 centre, out float radius) {
#ifdef MC_SKIN
    centre = mc_to_world(row, mc_pose.xyz);
    radius = mc_pose.w * scale;
    return scale * mc_stretch;
#else
    centre = mc_to_world(row, vec3(uintBitsToFloat(mc_data.w[at].v), uintBitsToFloat(mc_data.w[at + 1u].v),
                                   uintBitsToFloat(mc_data.w[at + 2u].v)));
    radius = uintBitsToFloat(mc_data.w[at + 3u].v) * scale;
    return scale;
#endif
}

#ifdef MC_SKIN
// Where the joint `bone` of the record at `base` takes a point of the rest pose; 0xffff: a vertex no joint moves.
vec3 mc_bone_point(int base, uint bone, vec3 p) {
    if (bone == 65535u) return p;
    int t = base + int(bone) * 3;
    return vec3(dot(mc_pal(t), vec4(p, 1.0)), dot(mc_pal(t + 1), vec4(p, 1.0)), dot(mc_pal(t + 2), vec4(p, 1.0)));
}
// The sphere of cluster `cluster` in the pose, in model space: every vertex is a blend of where its joints take it, so it
// is within the box of where they take the rest centre, grown by the stretched rest radius. Past what the file lists,
// the whole pose's.
void mc_posed_sphere(uint cluster, int base, inout vec3 centre, inout float radius) {
    uint at = MODEL + mc_data.w[MODEL + 10u].v + cluster * 8u;
    uint head = mc_data.w[at].v;
    uint count = head & 65535u;
    if (count == 0u || count > 14u) {
        centre = mc_pose.xyz;
        radius = mc_pose.w;
        return;
    }
    vec3 lo = mc_bone_point(base, head >> 16, centre);
    vec3 hi = lo;
    for (uint i = 1u; i < count; ++i) {
        uint two = mc_data.w[at + 1u + (i - 1u) / 2u].v;
        vec3 p = mc_bone_point(base, (two >> (((i - 1u) & 1u) * 16u)) & 65535u, centre);
        lo = min(lo, p);
        hi = max(hi, p);
    }
    centre = (lo + hi) * 0.5;
    radius = length(hi - lo) * 0.5 + radius * mc_stretch;
}
#endif

// Is group `g` small enough? A cluster of source triangles has no group that made it (-1), a root none that replaces it.
bool mc_small(int g, mc_row row, float scale) {
    if (g < 0) return true;
    uint at = MODEL + mc_data.w[MODEL + 7u].v + uint(g) * 7u;
    vec3 centre;
    float radius;
    float error_scale = mc_group_sphere(at, row, scale, centre, radius);
    return mc_small_at(uintBitsToFloat(mc_data.w[at + 4u].v) * error_scale, mc_reach(eye, centre, radius, lod.z),
                       mc_reach(cam_eye, centre, radius, uintBitsToFloat(outputs.w)));
}

// Asks for the page that holds the clusters group `g` replaces, when the real error of `g` is too large on screen and the
// sphere of the cluster is in view: whether the page is resident or not, so that what is in use is not evicted.
void mc_want(int g, mc_row row, float scale, vec3 centre, float radius) {
    uint at = MODEL + mc_data.w[MODEL + 7u].v + uint(g) * 7u;
    vec3 group;
    float reach;
    float error_scale = mc_group_sphere(at, row, scale, group, reach);
    float error = uintBitsToFloat(mc_data.w[at + 5u].v) * error_scale;
    float ratio = error * lod.x / (lod.y * mc_reach(eye, group, reach, lod.z));
    if (flags.z != 0u)
        ratio = max(ratio, error * lod.w / (lod.y * mc_reach(cam_eye, group, reach, uintBitsToFloat(outputs.w))));
    if (!(ratio > 1.0)) return;
    for (int p = 0; p < 6; ++p)
        if (dot(planes[p].xyz, centre) + planes[p].w < -radius) return;
    if (sphere.w >= 0.0 && length(centre - sphere.xyz) > sphere.w + radius) return;
    float priority = clamp(log2(ratio) * 1024.0 + 32768.0, 2049.0, 65535.0);
    // A shadow map's want counts as a quarter of the camera's.
    uint value = uint(priority) - (flags.z != 0u ? 2048u : 0u);
    atomicMax(mc_ctrl.w[uint(mc_model_i.y) + mc_data.w[at + 6u].v].v, value);
}

// Is the sphere behind what the pyramid holds everywhere its box covers? The test of gpu_cull.glsl.
bool mc_hidden(vec3 centre, float radius) {
    vec2 lo = vec2(1.0e30);
    vec2 hi = vec2(-1.0e30);
    float near_w = 1.0e30;
    for (int k = 0; k < 8; ++k) {
        vec3 corner = centre + vec3((k & 1) != 0 ? radius : -radius, (k & 2) != 0 ? radius : -radius,
                                    (k & 4) != 0 ? radius : -radius);
        vec4 p = view_proj * vec4(corner, 1.0);
        if (!(p.w > 1.0e-4)) return false;
        vec2 ndc = p.xy / p.w;
        lo = min(lo, ndc);
        hi = max(hi, ndc);
        near_w = min(near_w, p.w);
    }
    lo = clamp(lo, vec2(-1.0), vec2(1.0));
    hi = clamp(hi, vec2(-1.0), vec2(1.0));
    // Pixels of the depth image from the top left, two more on each side for the jitter of the projection.
    vec2 a = vec2(lo.x + 1.0, 1.0 - hi.y) * 0.5 * depth_size.xy - 2.0;
    vec2 b = vec2(hi.x + 1.0, 1.0 - lo.y) * 0.5 * depth_size.xy + 2.0;
    ivec2 last = pyramid.xy - 1;
    ivec2 t0 = clamp(ivec2(floor(a * 0.5)), ivec2(0), last);
    ivec2 t1 = clamp(ivec2(floor(b * 0.5)), ivec2(0), last);
    int level = 0;
    int offset = 0;
    ivec2 size = pyramid.xy;
    // The level where the box covers at most two texels each way.
    for (; level + 1 < pyramid.z && (t1.x - t0.x > 1 || t1.y - t0.y > 1); ++level) {
        offset += size.x * size.y;
        size = (size + 1) / 2;
        t0 /= 2;
        t1 /= 2;
    }
    float farthest = 0.0;
    for (int y = t0.y; y <= min(t1.y, t0.y + 1); ++y)
        for (int x = t0.x; x <= min(t1.x, t0.x + 1); ++x)
            farthest = max(farthest, mc_pyramid.depth[offset + y * size.x + x].v);
    return near_w > farthest * (1.0 + 1.0 / 256.0);
}

void main() {
    uint run = gl_WorkGroupID.y * 1024u + gl_WorkGroupID.x;
    if (run >= min(mc_ctrl.w[lists.x].v, slot.w)) return;
    uvec2 entry = mc_runs.item[slot.z + run].v;
    uint lane = gl_LocalInvocationID.x;
    if (lane >= (entry.y >> 24)) return;
    uint cluster = (entry.y & 0xffffffu) + lane;
    uint at = MODEL + mc_data.w[MODEL + 6u].v + cluster * 12u;
    mc_row row = mc_rows.item[slot.y + entry.x];
    vec3 s = vec3(length(row.c0.xyz), length(row.c1.xyz), length(row.c2.xyz));
    bool skewed;
    float scale = mc_scale(row, skewed);
    vec3 local = vec3(uintBitsToFloat(mc_data.w[at + 2u].v), uintBitsToFloat(mc_data.w[at + 3u].v),
                      uintBitsToFloat(mc_data.w[at + 4u].v));
    float local_radius = uintBitsToFloat(mc_data.w[at + 5u].v);
#ifdef MC_SKIN
    int base = int(row.c0.w);
    mc_load_pose(base, int(mc_data.w[MODEL + 11u].v));
    mc_posed_sphere(cluster, base, local, local_radius);
#endif
    vec3 centre = mc_to_world(row, local);
    float radius = local_radius * scale;
    int parent = int(mc_data.w[at + 1u].v);
    // The wind moves the cluster's vertices: its sphere grows by the sway of its largest weight, and its cone, which the sway
    // also turns, culls nothing. The choice of levels reads the groups' spheres, which stay: both sides of a border agree.
    float sway = uintBitsToFloat(uint(mc_model_i.z)) * float(mc_data.w[at + 10u].v >> 16) / 255.0;
    radius += sway;
    if (parent >= 0) mc_want(parent, row, scale, centre, radius);
    if (!mc_small(int(mc_data.w[at].v), row, scale)) return;
    if (parent >= 0 && mc_small(parent, row, scale)) return;

    uint part = mc_data.w[at + 10u].v & 65535u;
    uint cone = mc_data.w[at + 6u].v;
    float cutoff = float(int(cone) >> 24) / 127.0;
    // The normal cone, for the camera: never for two-sided materials, nor where the scale or a shear bends the angles. A mirrored
    // instance needs no rule of its own: the matrix mirrors the axis with the normals, and the draw turns the front face.
#ifndef MC_SKIN
    if (flags.z == 0u && cutoff < 1.0 && sway <= 0.0 && (flags.x & (1u << part)) == 0u && !skewed &&
        min(min(s.x, s.y), s.z) >= scale * 0.999) {
        vec3 axis = vec3(float(int(cone << 24) >> 24), float(int(cone << 16) >> 24), float(int(cone << 8) >> 24)) / 127.0;
        vec3 to_world = row.c0.xyz * axis.x + row.c1.xyz * axis.y + row.c2.xyz * axis.z;
        to_world = normalize(to_world);
        if (eye.w > 0.5) {
            vec3 d = centre - eye.xyz;
            if (dot(d, to_world) >= cutoff * length(d) + radius) return;
        }
    }
#endif
    for (int p = 0; p < 6; ++p)
        if (dot(planes[p].xyz, centre) + planes[p].w < -radius) return;
    if (sphere.w >= 0.0 && length(centre - sphere.xyz) > sphere.w + radius) return;
    if (flags.y != 0u && mc_hidden(centre, radius)) return;

    uint index = atomicAdd(mc_ctrl.w[lists.x + 4u + part].v, 1u);
    if (index >= lists.z) return;
    mc_list.item[lists.y + part * lists.z + index].v = uvec2(entry.x, cluster);
    uint triangles = mc_data.w[at + 9u].v >> 16;
    atomicAdd(mc_ctrl.w[lists.x + 2u].v, triangles);

    // The indices of the draw (mesh_cluster_data.glsl): one a corner, the cluster's place in the list and the vertex within
    // the cluster, so the corners that share a vertex are shaded once. Past the capacity the counter still counts, and the
    // finish kernel draws the whole part without indices.
    uint capacity = uint(mc_index_i.y);
    if (capacity == 0u) return;
    uint first = atomicAdd(mc_ctrl.w[lists.x + 36u + part].v, triangles);
    if (first + triangles > capacity) return;
    uint tri_base = uint(mc_index_i.x) + part * capacity + first;
    uint locals = mc_data.w[at + 8u].v;
    uint value = 384u + (index << 7);
    for (uint t = 0u; t < triangles; ++t) {
        uint corners = mc_data.w[locals + t].v;
        uint o = 384u + (tri_base + t) * 3u;
        mc_indices.w[o].v = value + (corners & 127u);
        mc_indices.w[o + 1u].v = value + ((corners >> 8) & 127u);
        mc_indices.w[o + 2u].v = value + ((corners >> 16) & 127u);
    }
}
@end

@cs cull_cs
@include_block mc_cull_body
@end

@cs skin_cull_cs
#define MC_SKIN
@include_block mc_skin
@include_block mc_cull_body
@end

@cs finish_cs
// One thread writes (a group has 32 at least).
layout(local_size_x=32, local_size_y=1, local_size_z=1) in;
@include_block mc_common
layout(binding=0) readonly buffer mc_data_buf { mc_word w[]; } mc_data;
layout(binding=2) readonly buffer mc_counts_buf { mc_word w[]; } mc_counts;
layout(binding=4) buffer mc_ctrl_buf { mc_word w[]; } mc_ctrl;
layout(binding=6) writeonly buffer mc_dispatch_buf { mc_word w[]; } mc_dispatch;
layout(binding=7) writeonly buffer mc_draws_buf { mc_word w[]; } mc_draws;
// The index buffer of the cuts: the first 384 words are the indices of a draw without compaction, 0 .. 383.
layout(binding=5) writeonly buffer mc_sequential_buf { mc_word w[]; } mc_sequential;

void main() {
    if (gl_LocalInvocationIndex != 0u) return;
    uint runs = mc_ctrl.w[lists.x].v;
    if (outputs.x == 0u) {
        uint n = min(runs, slot.w);
        mc_dispatch.w[outputs.y].v = min(n, 1024u);
        mc_dispatch.w[outputs.y + 1u].v = (n + 1023u) / 1024u;
        mc_dispatch.w[outputs.y + 2u].v = 1u;
        return;
    }
    uint instances = mc_counts.w[slot.x].v;
    uint parts = min(lists.w, 32u);
    uint capacity = uint(mc_index_i.y);
    if (capacity != 0u)
        for (uint i = 0u; i < 384u; ++i) mc_sequential.w[i].v = i;
    for (uint p = 0u; p < parts; ++p) {
        uint chosen = mc_ctrl.w[lists.x + 4u + p].v;
        bool overflow = chosen > lists.z || runs > slot.w;
        uint roots = mc_data.w[MODEL + 16u + p * 4u + 1u].v;
        uint drawn = overflow ? instances * roots : chosen;
        // Two draws a part: one instance of 384 indices a cluster, then the compacted one. The second is the first again
        // when the part's triangles did not fit, or its indices could pass 2^24 - 1 (what every Vulkan device reads).
        uint at = outputs.z + p * 10u;
        uint triangles = capacity != 0u ? mc_ctrl.w[lists.x + 36u + p].v : 0u;
        bool indexed = capacity != 0u && !overflow && triangles <= capacity && chosen <= 131068u;
        mc_draws.w[at].v = 384u;
        mc_draws.w[at + 1u].v = drawn;
        mc_draws.w[at + 2u].v = 0u;
        mc_draws.w[at + 3u].v = 0u;
        mc_draws.w[at + 4u].v = 0u;
        mc_draws.w[at + 5u].v = indexed ? triangles * 3u : 384u;
        mc_draws.w[at + 6u].v = indexed ? 1u : drawn;
        mc_draws.w[at + 7u].v = indexed ? 384u + (uint(mc_index_i.x) + p * capacity) * 3u : 0u;
        mc_draws.w[at + 8u].v = 0u;
        mc_draws.w[at + 9u].v = 0u;
        if (overflow) mc_ctrl.w[lists.x + 4u + p].v = lists.z + 1u;  // the vertex stage draws the roots
    }
}
@end

@program cluster_expand expand_cs
@program cluster_cull cull_cs
@program cluster_expand_skin skin_expand_cs
@program cluster_cull_skin skin_cull_cs
@program cluster_finish finish_cs
