// Everything a ray hit reads of a surface (M125; docs/design/ARCHITECTURE_RT_SURFACE.md, "load_surface"): the triangle's
// interpolated attributes and tangent frame, the material's factors and its textures at a mip level chosen by the ray's
// cone. The Metal twin is rt_surface.msli (the same functions, the same numbers; MSL has no global resources, so there the
// buffers and the texture table are arguments of each function). A kernel that includes this file binds:
//
//   binding 0   g_tlas      acceleration structure                  t0         (Metal: buffer(0))
//   binding 4   g_records   StructuredBuffer of RtInstanceRecord    t2         (Metal: buffer(8))
//   binding 10  g_geometry  StructuredBuffer of 32-bit words        t6         (Metal: buffer(12))
//   binding 11  g_surfaces  StructuredBuffer of RtSurfaceRecord     t7         (Metal: buffer(13))
//   binding 12 to 15        the samplers of the textures            s0 to s3   (Metal: constexpr samplers)
//   set 2 binding 0         the texture table                       t0 space1  (Metal: buffer(24))
//
// and runs with ShaderDesc::usesTextureTable and CommandList::use_texture_table(RtSurfaces::texture_views()). A kernel that
// also includes rt_hit.hlsli includes it FIRST (it declares g_tlas and g_records).
#ifndef FA_RT_SURFACE_HLSLI
#define FA_RT_SURFACE_HLSLI

#include "rt_records.hlsli"

// The record of what a hit reads beyond RtInstanceRecord: the twin of rt_records.h (a test compares the field names).
struct RtSurfaceRecord {
    uint vertexOffset;  // words into g_geometry; 0 = no geometry, the hit is flat
    uint indexOffset;
    uint positionOffset;
    uint positionStride;  // 13 in the vertex block, 3 for a deformed (skinned, morphed) part
    uint uv1Offset;       // 0 = the mesh has no second UVs
    uint vertexCount;
    uint triangleCount;
    uint texInfo;       // kRtTex*: the sampler and two bits of colour fix per texture
    uint baseColorTex;  // the texture table's slot + 1; 0 = none
    uint normalTex;
    uint metalRoughTex;
    uint emissiveTex;
    uint occlusionTex;
    float alphaCutoff;  // 0 = no alpha test
    float normalScale;
    float occlusionStrength;
    float4 uvTransform;    // uv * xy + zw is what every texture is sampled at
    float4 modelEmissive;  // rgb: the share of the record's emission the emissive texture multiplies
};  // 96 bytes

static const uint kRtTexNearest = 1u << 0;
static const uint kRtTexClamp = 1u << 1;
static const uint kRtTexBaseFixShift = 2;
static const uint kRtTexEmissiveFixShift = 4;
static const uint kRtTexNormalFixShift = 6;
static const uint kRtTexMetalRoughFixShift = 8;
static const uint kRtTexOcclusionFixShift = 10;
static const uint kRtVertexWords = 13;

#ifndef FA_RT_HIT_HLSLI
[[vk::binding(0, 0)]] RaytracingAccelerationStructure g_tlas : register(t0);
[[vk::binding(4, 0)]] StructuredBuffer<RtInstanceRecord> g_records : register(t2);
#endif
[[vk::binding(10, 0)]] StructuredBuffer<uint> g_geometry : register(t6);
[[vk::binding(11, 0)]] StructuredBuffer<RtSurfaceRecord> g_surfaces : register(t7);
[[vk::binding(12, 0)]] SamplerState g_smpLinearRepeat : register(s0);
[[vk::binding(13, 0)]] SamplerState g_smpNearestRepeat : register(s1);
[[vk::binding(14, 0)]] SamplerState g_smpLinearClamp : register(s2);
[[vk::binding(15, 0)]] SamplerState g_smpNearestClamp : register(s3);
[[vk::binding(0, 2)]] Texture2D<float4> fa_textures[] : register(t0, space1);

// A committed triangle and the ray that found it.
struct RtHit {
    float3 origin;
    float3 dir;  // unit
    float t;
    uint record;  // the instance's custom index: its place in g_records and g_surfaces
    uint prim;    // the triangle of the instance's mesh
    float2 bary;  // the weights of the second and the third vertex
};

// The ray's footprint: its width (metres) at the origin and how much it grows per metre.
struct RtRayCone {
    float width;
    float spread;
};

struct RtSurfaceFull {
    float3 position;    // world space (the renderer's)
    float3 geomNormal;  // the triangle's, unit, on the side the ray came from
    float3 normal;      // interpolated and normal mapped, unit, turned with geomNormal
    float3 tangent;     // the front face's frame, unit and at right angles
    float3 bitangent;
    float2 uv;  // as the textures are sampled (scaled and offset)
    float2 uv1;
    float4 vertexColor;
    float3 albedo;  // scene colour space, textures and vertex colour in
    float alpha;
    float alphaCutoff;  // alpha below this is not there; 0 = no test
    float roughness;
    float metalness;
    float3 emissive;
    float occlusion;
    float lod;  // the mip level of a texture of 1 x 1 texel: add half the log2 of a texture's texel count
    bool unlit;
    bool front;  // the ray came from the triangle's front face
    bool full;   // false: no geometry, the values are the instance record's and the normal faces the ray
    float t;
    uint record;
};

// The closest triangle of `mask` along the ray. forceOpaque: an alpha-tested triangle is a hit too.
bool rt_trace_hit(float3 origin, float3 dir, float tmin, float tmax, uint mask, bool forceOpaque, out RtHit hit) {
    hit = (RtHit)0;
    hit.origin = origin;
    hit.dir = dir;
    RayDesc ray;
    ray.Origin = origin;
    ray.TMin = tmin;
    ray.Direction = dir;
    ray.TMax = tmax;
    RayQuery<RAY_FLAG_NONE> q;
    q.TraceRayInline(g_tlas, forceOpaque ? RAY_FLAG_FORCE_OPAQUE : RAY_FLAG_NONE, mask, ray);
    while (q.Proceed()) {}  // a non-opaque candidate is never committed
    if (q.CommittedStatus() != COMMITTED_TRIANGLE_HIT) return false;
    hit.t = q.CommittedRayT();
    hit.record = q.CommittedInstanceID();
    hit.prim = q.CommittedPrimitiveIndex();
    hit.bary = q.CommittedTriangleBarycentrics();
    return true;
}

float rt_word_float(uint at) { return asfloat(g_geometry[at]); }
float2 rt_word_float2(uint at) { return float2(rt_word_float(at), rt_word_float(at + 1)); }
float3 rt_word_float3(uint at) { return float3(rt_word_float(at), rt_word_float(at + 1), rt_word_float(at + 2)); }

float3 rt_to_world(RtInstanceRecord r, float3 p) {
    const float4 q = float4(p, 1.0);
    return float3(dot(r.objectToWorldRow0, q), dot(r.objectToWorldRow1, q), dot(r.objectToWorldRow2, q));
}

float3 rt_unit_or(float3 v, float3 fallback) {
    const float len2 = dot(v, v);
    return len2 > 1.0e-20 ? v * rsqrt(len2) : fallback;
}

float3 rt_any_tangent(float3 n) {
    const float3 a = abs(n.x) < 0.9 ? float3(1.0, 0.0, 0.0) : float3(0.0, 1.0, 0.0);
    return normalize(a - n * dot(n, a));
}

// mesh_common.glsl fa_tex_fix: 0 none, 1 sRGB to linear, 2 linear to sRGB.
float3 rt_tex_fix(float3 c, uint mode) {
    if (mode == 1) {
        c = max(c, float3(0.0, 0.0, 0.0));
        return lerp(pow((c + 0.055) / 1.055, float3(2.4, 2.4, 2.4)), c / 12.92, step(c, float3(0.04045, 0.04045, 0.04045)));
    }
    if (mode == 2) {
        c = max(c, float3(0.0, 0.0, 0.0));
        return lerp(1.055 * pow(c, float3(1.0 / 2.4, 1.0 / 2.4, 1.0 / 2.4)) - 0.055, c * 12.92,
                    step(c, float3(0.0031308, 0.0031308, 0.0031308)));
    }
    return c;
}

// Texture `slot` - 1 of the table with the sampler of texInfo, at the level the cone asks of its size.
float4 rt_sample(uint slot, uint texInfo, float2 uv, float lod) {
    const uint i = slot - 1;
    uint width, height;
    fa_textures[NonUniformResourceIndex(i)].GetDimensions(width, height);
    const float level = clamp(lod + 0.5 * log2(float(width) * float(height)), 0.0, 16.0);
    const uint kind = texInfo & (kRtTexNearest | kRtTexClamp);
    if (kind == kRtTexNearest) return fa_textures[NonUniformResourceIndex(i)].SampleLevel(g_smpNearestRepeat, uv, level);
    if (kind == kRtTexClamp) return fa_textures[NonUniformResourceIndex(i)].SampleLevel(g_smpLinearClamp, uv, level);
    if (kind == (kRtTexNearest | kRtTexClamp))
        return fa_textures[NonUniformResourceIndex(i)].SampleLevel(g_smpNearestClamp, uv, level);
    return fa_textures[NonUniformResourceIndex(i)].SampleLevel(g_smpLinearRepeat, uv, level);
}

RtSurfaceFull load_surface(RtHit hit, RtRayCone cone) {
    const RtInstanceRecord r = g_records[hit.record];
    const RtSurfaceRecord s = g_surfaces[hit.record];
    RtSurfaceFull o = (RtSurfaceFull)0;
    o.record = hit.record;
    o.t = hit.t;
    o.position = hit.origin + hit.dir * hit.t;
    o.geomNormal = -hit.dir;
    o.normal = -hit.dir;
    o.tangent = rt_any_tangent(o.normal);
    o.bitangent = cross(o.normal, o.tangent);
    o.vertexColor = float4(1.0, 1.0, 1.0, 1.0);
    o.albedo = r.albedo.rgb;
    o.alpha = r.albedo.a;
    o.alphaCutoff = s.alphaCutoff;
    o.roughness = saturate(r.roughness);
    o.metalness = saturate(r.metalness);
    o.emissive = r.emissive.rgb;
    o.occlusion = 1.0;
    o.lod = -32.0;
    o.unlit = (r.flags & kRtFlagUnlit) != 0;
    o.front = true;
    if (s.vertexOffset == 0 || hit.prim >= s.triangleCount) return o;
    const uint first = s.indexOffset + hit.prim * 3;
    const uint i0 = g_geometry[first];
    const uint i1 = g_geometry[first + 1];
    const uint i2 = g_geometry[first + 2];
    if (max(i0, max(i1, i2)) >= s.vertexCount) return o;
    o.full = true;
    const float3 w = float3(1.0 - hit.bary.x - hit.bary.y, hit.bary.x, hit.bary.y);
    const uint v0 = s.vertexOffset + i0 * kRtVertexWords;
    const uint v1 = s.vertexOffset + i1 * kRtVertexWords;
    const uint v2 = s.vertexOffset + i2 * kRtVertexWords;

    const float3 p0 = rt_to_world(r, rt_word_float3(s.positionOffset + i0 * s.positionStride));
    const float3 p1 = rt_to_world(r, rt_word_float3(s.positionOffset + i1 * s.positionStride));
    const float3 p2 = rt_to_world(r, rt_word_float3(s.positionOffset + i2 * s.positionStride));
    o.position = p0 * w.x + p1 * w.y + p2 * w.z;

    // The instance's axes. A normal goes with their cofactor matrix, which a mirrored instance (det < 0) turns round.
    const float3 c0 = float3(r.objectToWorldRow0.x, r.objectToWorldRow1.x, r.objectToWorldRow2.x);
    const float3 c1 = float3(r.objectToWorldRow0.y, r.objectToWorldRow1.y, r.objectToWorldRow2.y);
    const float3 c2 = float3(r.objectToWorldRow0.z, r.objectToWorldRow1.z, r.objectToWorldRow2.z);
    const float mirror = dot(c0, cross(c1, c2)) < 0.0 ? -1.0 : 1.0;
    const float3 across = cross(p1 - p0, p2 - p0) * mirror;  // towards the front face, twice the triangle's area long
    const float3 face = rt_unit_or(across, -hit.dir);
    o.front = dot(face, hit.dir) <= 0.0;
    o.geomNormal = o.front ? face : -face;

    // A deformed part keeps the vertex normals and tangents of its bind pose: it has its face normal and no normal map.
    const bool deformed = s.positionStride != kRtVertexWords;
    float3 n = face;
    if (!deformed) {
        const float3 no = rt_word_float3(v0 + 3) * w.x + rt_word_float3(v1 + 3) * w.y + rt_word_float3(v2 + 3) * w.z;
        n = rt_unit_or((cross(c1, c2) * no.x + cross(c2, c0) * no.y + cross(c0, c1) * no.z) * mirror, face);
    }

    const float4 tangentWords =
        float4(rt_word_float3(v0 + 8), rt_word_float(v0 + 11)) * w.x +
        float4(rt_word_float3(v1 + 8), rt_word_float(v1 + 11)) * w.y +
        float4(rt_word_float3(v2 + 8), rt_word_float(v2 + 11)) * w.z;
    const float3 along = c0 * tangentWords.x + c1 * tangentWords.y + c2 * tangentWords.z;
    o.tangent = rt_unit_or(along - n * dot(n, along), rt_any_tangent(n));
    o.bitangent = cross(n, o.tangent) * (tangentWords.w * mirror < 0.0 ? -1.0 : 1.0);

    const float2 t0 = rt_word_float2(v0 + 6);
    const float2 t1 = rt_word_float2(v1 + 6);
    const float2 t2 = rt_word_float2(v2 + 6);
    o.uv = (t0 * w.x + t1 * w.y + t2 * w.z) * s.uvTransform.xy + s.uvTransform.zw;
    if (s.uv1Offset != 0)
        o.uv1 = rt_word_float2(s.uv1Offset + i0 * 2) * w.x + rt_word_float2(s.uv1Offset + i1 * 2) * w.y +
                rt_word_float2(s.uv1Offset + i2 * 2) * w.z;
    const uint k0 = g_geometry[v0 + 12];
    const uint k1 = g_geometry[v1 + 12];
    const uint k2 = g_geometry[v2 + 12];
    o.vertexColor = (float4(k0 & 255, (k0 >> 8) & 255, (k0 >> 16) & 255, k0 >> 24) * w.x +
                     float4(k1 & 255, (k1 >> 8) & 255, (k1 >> 16) & 255, k1 >> 24) * w.y +
                     float4(k2 & 255, (k2 >> 8) & 255, (k2 >> 16) & 255, k2 >> 24) * w.z) / 255.0;

    // The ray cone (docs: "The mip level"): the triangle's UV area per world area, and the cone's width where it meets it.
    const float2 e1 = (t1 - t0) * s.uvTransform.xy;
    const float2 e2 = (t2 - t0) * s.uvTransform.xy;
    const float uvArea = abs(e1.x * e2.y - e1.y * e2.x);
    const float worldArea = length(across);
    const float width = cone.width + cone.spread * hit.t;
    if (uvArea > 0.0 && worldArea > 0.0 && width > 0.0)
        o.lod = 0.5 * log2(uvArea / worldArea) + log2(width / max(abs(dot(face, hit.dir)), 0.0625));

    o.albedo *= o.vertexColor.rgb;
    o.alpha *= o.vertexColor.a;
    if (s.baseColorTex != 0) {
        const float4 c = rt_sample(s.baseColorTex, s.texInfo, o.uv, o.lod);
        o.albedo *= rt_tex_fix(c.rgb, (s.texInfo >> kRtTexBaseFixShift) & 3);
        o.alpha *= c.a;
    }
    if (s.metalRoughTex != 0) {
        const float3 c = rt_tex_fix(rt_sample(s.metalRoughTex, s.texInfo, o.uv, o.lod).rgb,
                                    (s.texInfo >> kRtTexMetalRoughFixShift) & 3);
        o.roughness = saturate(r.roughness * c.g);
        o.metalness = saturate(r.metalness * c.b);
    }
    if (s.occlusionTex != 0) {
        const float3 c = rt_tex_fix(rt_sample(s.occlusionTex, s.texInfo, o.uv, o.lod).rgb,
                                    (s.texInfo >> kRtTexOcclusionFixShift) & 3);
        o.occlusion = 1.0 + s.occlusionStrength * (c.r - 1.0);
    }
    if (s.emissiveTex != 0) {
        const float3 c = rt_tex_fix(rt_sample(s.emissiveTex, s.texInfo, o.uv, o.lod).rgb,
                                    (s.texInfo >> kRtTexEmissiveFixShift) & 3);
        o.emissive = r.emissive.rgb + s.modelEmissive.rgb * (c - 1.0);
    }
    if (s.normalTex != 0 && !deformed) {
        float3 m = rt_tex_fix(rt_sample(s.normalTex, s.texInfo, o.uv, o.lod).xyz,
                              (s.texInfo >> kRtTexNormalFixShift) & 3) * 2.0 - 1.0;
        m.xy *= s.normalScale;
        n = rt_unit_or(o.tangent * m.x + o.bitangent * m.y + n * m.z, n);
    }
    o.normal = o.front ? n : -n;
    return o;
}

#endif
