// surface() of custom materials at ray hits (M125, docs/design/ARCHITECTURE_RT_SCENE.md, "Custom materials at a hit"): the
// records a `_custom` kernel writes for the compute shader of a material (tools/common/src/shaders_generate_rt.cpp) and
// reads back. rt_custom.msli is the Metal twin. Included by the `_custom` wrappers after rt_surface.hlsli and rt_hit.hlsli,
// built with FA_RT_CUSTOM.
//
// Bindings, besides those of the `_full` kernel:
//   binding 8   g_customBand  constant buffer, RtCustomBand          b2    (Metal: buffer(4))
//   binding 23  g_customHits  RWStructuredBuffer<uint>: ids, records u1    (Metal: buffer(15))
//   binding 24  g_customRows  StructuredBuffer<float4>               t14   (Metal: buffer(16))
//
// The phases, one band of image rows at a time, the passes and phase 1 dispatched indirectly (no hit: no groups):
//   2  one group empties the list.
//   0  the kernel traces as ever. A ray that meets an instance with a pass is not lit: of those of a pixel one is kept (each
//      with the same chance) and recorded with the sum of the others, and the pixel's id is that pass's slot + 1.
//   -  one dispatch per pass runs the material's surface() on the records with its id and writes what it says over them.
//   1  the same kernel, over the list of the pixels with a hit alone, lights the recorded hit, weighs it by the rays it stands for and writes the pixel. Where surface()
//      discarded it the ray goes on from there, and what it meets then is lit as it is.
//
// g_customHits: `capacity` ids (0: nothing recorded), `capacity` records of 26 words, `capacity` words of the list of
// pixels with a hit and the arguments of the indirect dispatches (rt_custom_args_at).
//   0-2 position, 3-4 uv, 5 vertex normal, 6 tangent, 7 direction to the viewer, 8 geometric normal, 9 shading normal (all
//   octahedral, snorm 2x16), 10 vertex colour (unorm 4x8), 11 albedo.rg, 12 albedo.b and alpha (half), 13 metallic,
//   roughness, occlusion (unorm 4x8), 14 emission.rg, 15 emission.b (half), 16 the mip level of a 1 x 1 texel texture,
//   17 the triangle's area, 18 the hit distance, 19 the record's index (bits 0-23) and flags, 20 the rays the hit stands for
//   | the rays that hit << 16, 21 the first row of the material's values, 22-24 the sum of the other rays, 25 of their
//   distances. The material's pass writes 9, 11 to 15 and the discard bit of 19.
// g_customRows: one row per instance record (x: its pass's slot + 1, 0 none; y: the first row of its values), then the values.
#ifndef FA_RT_CUSTOM_HLSLI
#define FA_RT_CUSTOM_HLSLI

// BEGIN RtCustomBand
struct RtCustomBand {
    uint rowStart;  // the first image row of this band
    uint rowCount;  // its rows
    uint phase;     // 0: trace and record, 1: light the records
    uint capacity;  // records of the buffer in use: width x rowCount
};
// END RtCustomBand

[[vk::binding(8, 0)]] ConstantBuffer<RtCustomBand> g_customBand : register(b2);
[[vk::binding(23, 0)]] RWStructuredBuffer<uint> g_customHits : register(u1);
[[vk::binding(24, 0)]] StructuredBuffer<float4> g_customRows : register(t14);

static const uint kRtCustomRecordWords = 26u;
static const uint kRtCustomMaxSlots = 32u;
// Bits of word 19 above the record's index (the low 24).
static const uint kRtCustomFront = 1u << 24;
static const uint kRtCustomUnlit = 1u << 25;
static const uint kRtCustomTangentNegative = 1u << 26;
static const uint kRtCustomDiscarded = 1u << 27;  // set by the material's pass: the ray goes on behind the hit
static const uint kRtCustomFaceFront = 1u << 28;

// The pass of the material of instance record `record` (0: none, its hits are lit as they are).
uint rt_custom_slot(uint record) { return uint(g_customRows[NonUniformResourceIndex(record)].x); }

// The hit buffer's parts, in words (rt_custom.h): `capacity` ids, the records, the list of the pixels with a hit, then
// four words for the resolve (index 0) and for each pass (its slot + 1): thread groups x, y, z, and in the first the
// pixels in the list.
uint rt_custom_list_at(uint capacity) { return capacity * (1u + kRtCustomRecordWords); }
uint rt_custom_args_at(uint capacity) { return capacity * (2u + kRtCustomRecordWords); }
// Phase 2: the list is empty, and every dispatch over it runs no groups until a pixel joins.
void rt_custom_reset(uint capacity) {
    const uint args = rt_custom_args_at(capacity);
    for (uint s = 0u; s <= kRtCustomMaxSlots; ++s) {
        g_customHits[args + s * 4u] = 0u;
        g_customHits[args + s * 4u + 1u] = 1u;
        g_customHits[args + s * 4u + 2u] = 1u;
        g_customHits[args + s * 4u + 3u] = 0u;
    }
}
// Adds pixel `slotAt` to the list, with groups of 64 for the resolve and for pass `slot` to reach it.
void rt_custom_append(uint capacity, uint slotAt, uint slot) {
    const uint args = rt_custom_args_at(capacity);
    uint at = 0u;
    InterlockedAdd(g_customHits[args + 3u], 1u, at);
    g_customHits[rt_custom_list_at(capacity) + at] = slotAt;
    InterlockedMax(g_customHits[args], at / 64u + 1u);
    InterlockedMax(g_customHits[args + slot * 4u], at / 64u + 1u);
}
// Phase 1: the pixel of the band (`width` wide) that thread `id` lights, of 8 x 8 groups in one row. False past the list.
bool rt_custom_listed(uint capacity, uint width, inout uint2 id) {
    const uint at = (id.x >> 3u) * 64u + id.y * 8u + (id.x & 7u);
    if (at >= g_customHits[rt_custom_args_at(capacity) + 3u]) return false;
    const uint slotAt = g_customHits[rt_custom_list_at(capacity) + at];
    id = uint2(slotAt % width, slotAt / width);
    return true;
}
uint rt_custom_row(uint record) { return uint(g_customRows[NonUniformResourceIndex(record)].y); }

// The packings of GLSL (packSnorm2x16, packUnorm4x8, packHalf2x16), which the material's pass reads and writes.
uint rt_custom_snorm2(float2 v) {
    const int2 q = int2(round(clamp(v, -1.0, 1.0) * 32767.0));
    return (uint(q.x) & 0xffffu) | (uint(q.y) << 16);
}
float2 rt_custom_unsnorm2(uint word) {
    const int2 q = int2(int(word << 16) >> 16, int(word) >> 16);
    return clamp(float2(q) / 32767.0, -1.0, 1.0);
}
uint rt_custom_unorm4(float4 v) {
    const uint4 q = uint4(round(saturate(v) * 255.0));
    return q.x | (q.y << 8) | (q.z << 16) | (q.w << 24);
}
float4 rt_custom_ununorm4(uint word) {
    return float4(float(word & 255u), float((word >> 8) & 255u), float((word >> 16) & 255u), float(word >> 24)) / 255.0;
}
uint rt_custom_oct(float3 n) {
    float2 e = n.xy / max(abs(n.x) + abs(n.y) + abs(n.z), 1.0e-8);
    if (n.z < 0.0) e = (1.0 - abs(e.yx)) * float2(e.x >= 0.0 ? 1.0 : -1.0, e.y >= 0.0 ? 1.0 : -1.0);
    return rt_custom_snorm2(e);
}
float3 rt_custom_dir(uint word) {
    const float2 e = rt_custom_unsnorm2(word);
    float3 n = float3(e, 1.0 - abs(e.x) - abs(e.y));
    if (n.z < 0.0) n.xy = (1.0 - abs(n.yx)) * float2(n.x >= 0.0 ? 1.0 : -1.0, n.y >= 0.0 ? 1.0 : -1.0);
    return normalize(n);
}
uint rt_custom_half2(float a, float b) { return f32tof16(min(a, 65000.0)) | (f32tof16(min(b, 65000.0)) << 16); }
float2 rt_custom_unhalf2(uint word) { return float2(f16tof32(word & 0xffffu), f16tof32(word >> 16)); }

// What the kernel keeps of a pixel's traced rays while the material's pass works on the one hit it records.
struct RtCustomPixel {
    float3 partial;  // the sum of the rays already lit
    float partialDist;
    uint hits;  // the rays that hit something, the recorded one's group included
    uint k;     // the rays the recorded hit stands for
};

// The one hit of a pixel that phase 0 keeps for the material's pass: what is needed to load it again, not what was loaded (a
// whole surface carried through the trace loop cost every pixel of the kernel, hit or not).
struct RtCustomHit {
    float3 dir;
    float t;
    float2 bary;
    uint record;
    uint prim;
    bool front;
};

// Loads hit `k` of a ray from `origin` again and writes its record at `at` words.
void rt_custom_store(uint at, float3 origin, RtRayCone cone, RtCustomHit k, uint paramRow, RtCustomPixel px) {
    RtHit h;
    h.origin = origin;
    h.dir = k.dir;
    h.t = k.t;
    h.record = k.record;
    h.prim = k.prim;
    h.bary = k.bary;
    const RtSurfaceFull f = load_surface(h, cone);
    RtSurface s = (RtSurface)0;
    rt_surface_from_full(s, f, k.dir);
    const float3 dir = k.dir;
    g_customHits[at + 0] = asuint(s.position.x);
    g_customHits[at + 1] = asuint(s.position.y);
    g_customHits[at + 2] = asuint(s.position.z);
    g_customHits[at + 3] = asuint(f.uv.x);
    g_customHits[at + 4] = asuint(f.uv.y);
    g_customHits[at + 5] = rt_custom_oct(f.vertexNormal);
    g_customHits[at + 6] = rt_custom_oct(f.tangent);
    g_customHits[at + 7] = rt_custom_oct(-dir);
    g_customHits[at + 8] = rt_custom_oct(s.geomNormal);
    g_customHits[at + 9] = rt_custom_oct(f.normal);
    g_customHits[at + 10] = rt_custom_unorm4(f.vertexColor);
    g_customHits[at + 11] = rt_custom_half2(s.albedo.r, s.albedo.g);
    g_customHits[at + 12] = rt_custom_half2(s.albedo.b, f.alpha);
    g_customHits[at + 13] = rt_custom_unorm4(float4(s.metalness, s.roughness, s.occlusion, 0.0));
    g_customHits[at + 14] = rt_custom_half2(s.emissive.r, s.emissive.g);
    g_customHits[at + 15] = rt_custom_half2(s.emissive.b, 0.0);
    g_customHits[at + 16] = asuint(f.lod);
    g_customHits[at + 17] = asuint(f.area);
    g_customHits[at + 18] = asuint(k.t);
    g_customHits[at + 19] = (k.record & 0x00ffffffu) | (k.front ? kRtCustomFront : 0u) | (s.unlit ? kRtCustomUnlit : 0u) |
                            (f.tangentSign < 0.0 ? kRtCustomTangentNegative : 0u) | (s.faceFront ? kRtCustomFaceFront : 0u);
    g_customHits[at + 20] = px.k | (px.hits << 16);
    g_customHits[at + 21] = paramRow;
    g_customHits[at + 22] = asuint(px.partial.x);
    g_customHits[at + 23] = asuint(px.partial.y);
    g_customHits[at + 24] = asuint(px.partial.z);
    g_customHits[at + 25] = asuint(px.partialDist);
}

// Reads the record at `at` words as the material's pass left it: the surface to light, the direction it was seen along,
// whether surface() discarded it, and the pixel's other rays.
RtSurface rt_custom_load(uint at, out float3 dir, out bool discarded, out RtCustomPixel px) {
    RtSurface s = (RtSurface)0;
    const uint meta = g_customHits[at + 19];
    dir = -rt_custom_dir(g_customHits[at + 7]);
    s.position = float3(asfloat(g_customHits[at + 0]), asfloat(g_customHits[at + 1]), asfloat(g_customHits[at + 2]));
    s.geomNormal = rt_custom_dir(g_customHits[at + 8]);
    s.normal = rt_shading_normal(rt_custom_dir(g_customHits[at + 9]), s.geomNormal, -dir);
    const float2 rg = rt_custom_unhalf2(g_customHits[at + 11]);
    s.albedo = float3(rg, rt_custom_unhalf2(g_customHits[at + 12]).x);
    const float4 mro = rt_custom_ununorm4(g_customHits[at + 13]);
    s.metalness = mro.x;
    s.roughness = mro.y;
    s.occlusion = mro.z;
    s.emissive = float3(rt_custom_unhalf2(g_customHits[at + 14]), rt_custom_unhalf2(g_customHits[at + 15]).x);
    s.area = asfloat(g_customHits[at + 17]);
    s.t = asfloat(g_customHits[at + 18]);
    s.record = meta & 0x00ffffffu;
    s.front = (meta & kRtCustomFront) != 0u;
    s.unlit = (meta & kRtCustomUnlit) != 0u;
    s.faceFront = (meta & kRtCustomFaceFront) != 0u;
    discarded = (meta & kRtCustomDiscarded) != 0u;
    px.k = g_customHits[at + 20] & 0xffffu;
    px.hits = g_customHits[at + 20] >> 16;
    px.partial = float3(asfloat(g_customHits[at + 22]), asfloat(g_customHits[at + 23]), asfloat(g_customHits[at + 24]));
    px.partialDist = asfloat(g_customHits[at + 25]);
    return s;
}

#endif
