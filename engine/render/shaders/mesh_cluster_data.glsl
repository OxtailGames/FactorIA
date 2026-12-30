// What the programs that read the clusters of a mesh share (mesh_cluster.glsl, mesh_visbuf.glsl): the buffers, the block of
// the draw and the fetch of one corner of one cluster drawn. Only a block: nothing here is compiled on its own.
@block fa_mc_vs
struct fa_mc_entry { uvec2 v; };
struct fa_mc_word { uint v; };
struct fa_mc_row { vec4 c0; vec4 c1; vec4 c2; vec4 c3; };
layout(binding=6) readonly buffer fa_mc_data_buf { fa_mc_word w[]; } fa_mc_data;
layout(binding=7) readonly buffer fa_mc_list_buf { fa_mc_entry item[]; } fa_mc_list;
layout(binding=8) readonly buffer fa_mc_rows_buf { fa_mc_row item[]; } fa_mc_rows;
layout(binding=9) readonly buffer fa_mc_ctrl_buf { fa_mc_word w[]; } fa_mc_ctrl;
layout(binding=5) uniform fa_mc_draw {
    ivec4 fa_mc_ai;  // x = first list entry, y = the list's counter in fa_mc_ctrl, z = the list's capacity, w = first instance row
    ivec4 fa_mc_bi;  // x = first previous row, y = first word of the part's root clusters, z = root clusters, w = debug colours
    ivec4 fa_mc_mi;  // x = the word the model's tables start at, in the pool that holds every model's
                     // y = (float bits) the camera's pixels per unit over the error allowed, z = 1: perspective
                     // w = the word of the index buffer the draw's triangle ids start at (mesh_visbuf.glsl)
};
#define fa_mc_a uvec4(fa_mc_ai)
#define fa_mc_b uvec4(fa_mc_bi)
// The instance being drawn, under the names FA_INST_MODEL and FA_INST_TINT read.
vec4 fa_inst_m0;
vec4 fa_inst_m1;
vec4 fa_inst_m2;
vec4 fa_inst_m3;
uint fa_mc_instance;
uint fa_mc_record;  // the word of the drawn cluster's record
vec3 fa_mc_position;
vec3 fa_mc_normal;
vec4 fa_mc_tangent;
vec2 fa_mc_uv;
vec4 fa_mc_color;
#ifdef FA_MC_SKIN
uvec4 fa_mc_joints;  // of the model's palettes taken one after the other (mesh_clusters.h)
vec4 fa_mc_weights;  // they add up to 1; all 0: no joint moves the vertex
#endif

float fa_mc_snorm16(uint bits) { return float(int(bits << 16) >> 16) / 32767.0; }

vec3 fa_mc_hue(uint n) {
    float h = fract(float(n % 4096u) * 0.618034);
    vec3 c = clamp(abs(fract(vec3(h) + vec3(1.0, 0.6666667, 0.3333333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
    return mix(vec3(1.0), c, 0.75);
}

// A unit vector from the two numbers of the octahedral mapping (renderer_clusters.cpp, octahedral).
vec3 fa_mc_oct(vec2 o) {
    vec3 n = vec3(o, 1.0 - abs(o.x) - abs(o.y));
    if (n.z < 0.0) n.xy = (vec2(1.0) - abs(n.yx)) * vec2(n.x >= 0.0 ? 1.0 : -1.0, n.y >= 0.0 ? 1.0 : -1.0);
    return normalize(n);
}

// `draw` is the instance of the indirect draw and `corner` the index of the vertex. Below 384 it is a corner of the 384
// of a draw of one cluster an instance (three a triangle). From 384 on the draw is of compacted indices (cluster_cull.glsl):
// the cluster's place in the list and the vertex within the cluster, so the instance says nothing.
void fa_mc_fetch_at(uint draw, uint corner) {
    uint cluster;
    bool compacted = corner >= 384u;
    if (compacted) {
        uvec2 entry = fa_mc_list.item[fa_mc_a.x + ((corner - 384u) >> 7)].v;
        fa_mc_instance = entry.x;
        cluster = entry.y;
    } else if (fa_mc_ctrl.w[fa_mc_a.y].v > fa_mc_a.z) {
        // The list did not fit (or the work list before it): every instance is drawn with its coarsest clusters.
        fa_mc_instance = draw / fa_mc_b.z;
        cluster = fa_mc_data.w[fa_mc_b.y + draw % fa_mc_b.z].v;
    } else {
        uvec2 entry = fa_mc_list.item[fa_mc_a.x + draw].v;
        fa_mc_instance = entry.x;
        cluster = entry.y;
    }
    fa_mc_row row = fa_mc_rows.item[fa_mc_a.w + fa_mc_instance];
    fa_inst_m0 = row.c0;
    fa_inst_m1 = row.c1;
    fa_inst_m2 = row.c2;
    fa_inst_m3 = row.c3;
#ifdef FA_MC_WIND
    // The instance's wind values (pack_instance_wind), and the vertex channel below (mesh_common.glsl, fa_wind_sway).
    fa_wind_inst_a = row.c0.w;
    fa_wind_inst_b = row.c1.w;
    fa_wind_ch = vec2(0.0);
#endif

    // The model's header (cluster_pages.h, ClusterTables) and the cluster's record.
    uint model = uint(fa_mc_mi.x);
    uint stride = fa_mc_data.w[model + 4u].v;
    uint attributes = fa_mc_data.w[model + 5u].v;
    uint at = model + fa_mc_data.w[model + 6u].v + cluster * 12u;
    fa_mc_record = at;
    uint vertices = fa_mc_data.w[at + 7u].v;
    uint indices = fa_mc_data.w[at + 8u].v;
    uint triangles = fa_mc_data.w[at + 9u].v >> 16;
    uint local = 0u;
    if (compacted)
        local = (corner - 384u) & 127u;
    else if (corner / 3u < triangles)
        local = (fa_mc_data.w[indices + corner / 3u].v >> ((corner % 3u) * 8u)) & 255u;

    uint v = vertices + local * stride;
    fa_mc_position = vec3(uintBitsToFloat(fa_mc_data.w[v].v), uintBitsToFloat(fa_mc_data.w[v + 1u].v),
                          uintBitsToFloat(fa_mc_data.w[v + 2u].v));
    uint packed_normal = fa_mc_data.w[v + 3u].v;
    fa_mc_normal = fa_mc_oct(vec2(fa_mc_snorm16(packed_normal), fa_mc_snorm16(packed_normal >> 16)));
    v += 4u;
    fa_mc_tangent = vec4(1.0, 0.0, 0.0, 1.0);
    if ((attributes & 1u) != 0u) {
        uint t = fa_mc_data.w[v].v;
        vec2 o = vec2(fa_mc_snorm16(t), float(int(t) >> 17) / 16383.0);
        fa_mc_tangent = vec4(fa_mc_oct(o), (t & 65536u) != 0u ? -1.0 : 1.0);
        v += 1u;
    }
    fa_mc_uv = vec2(0.0);
    if ((attributes & 2u) != 0u) {
        fa_mc_uv = vec2(uintBitsToFloat(fa_mc_data.w[v].v), uintBitsToFloat(fa_mc_data.w[v + 1u].v));
        v += 2u;
    }
    fa_mc_color = vec4(1.0);
    if ((attributes & 8u) != 0u) {
        uint c = fa_mc_data.w[v].v;
        fa_mc_color = vec4(float(c & 255u), float((c >> 8) & 255u), float((c >> 16) & 255u), float(c >> 24)) / 255.0;
        v += 1u;
    }
#ifdef FA_MC_WIND
    // COLOR_1, the wind weights: r + 256 g and b + 256 a, as the renderer packs them for a mesh drawn whole.
    if ((attributes & 16u) != 0u) {
        uint c = fa_mc_data.w[v].v;
        fa_wind_ch = vec2(float(c & 65535u), float(c >> 16));
    }
#endif
#ifdef FA_MC_SKIN
    // The last four words of a skinned vertex: two joints a word, then two weights a word.
    uint s = vertices + local * stride + stride - 4u;
    uint j0 = fa_mc_data.w[s].v, j1 = fa_mc_data.w[s + 1u].v;
    uint w0 = fa_mc_data.w[s + 2u].v, w1 = fa_mc_data.w[s + 3u].v;
    fa_mc_joints = uvec4(j0 & 65535u, j0 >> 16, j1 & 65535u, j1 >> 16);
    fa_mc_weights = vec4(float(w0 & 65535u), float(w0 >> 16), float(w1 & 65535u), float(w1 >> 16)) / 65535.0;
#endif
    // The debug views: one colour per cluster, or per level.
    if (fa_mc_b.w == 1u) fa_mc_color = vec4(fa_mc_hue(cluster), 1.0);
    if (fa_mc_b.w == 2u) fa_mc_color = vec4(fa_mc_hue(fa_mc_data.w[at + 11u].v), 1.0);
}
@end
