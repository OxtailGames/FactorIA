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
// also includes rt_hit.hlsli includes it first (it declares g_tlas and g_records), except the `_full` variants
// (FA_RT_SURFACES), which include this file first so that rt_hit.hlsli reads surfaces.
#ifndef FA_RT_SURFACE_HLSLI
#define FA_RT_SURFACE_HLSLI

#include "rt_cone.hlsli"
#include "rt_records.hlsli"

// The record of what a hit reads beyond RtInstanceRecord: the twin of rt_records.h (a test compares the field names).
struct RtSurfaceRecord {
    uint vertexOffset;  // words into g_geometry; 0 = no geometry, the hit is flat
    uint indexOffset;
    uint positionOffset;
    uint positionStride;  // 13 in the vertex block; 10 (or 3, the positions alone) for a deformed part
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
static const uint kRtSkinVertexWords = 10;  // a deformed vertex: position, normal, tangent.xyzw (rt_skin.glsl)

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
#ifdef FA_RT_SCENE_LIGHT
    float area;  // of the hit triangle, in the world
#endif
#ifdef FA_RT_CUSTOM
    float3 vertexNormal;  // before the normal map, on the side the ray came from
    float tangentSign;    // of the bitangent
#endif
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
#ifdef FA_RT_CUSTOM
    o.vertexNormal = o.normal;
    o.tangentSign = 1.0;
#endif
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
#ifdef FA_RT_SCENE_LIGHT
    o.area = 0.5 * length(across);
#endif
    o.geomNormal = o.front ? face : -face;

    // A deformed part (skinned, morphed) has its normal and tangent behind each deformed position (rt_skin.glsl). One whose
    // positions came alone (the GPU's storage views are too small for both) has its face normal and no normal map.
    const bool posed = s.positionStride == kRtSkinVertexWords;
    const bool faceOnly = !posed && s.positionStride != kRtVertexWords;
    const uint a0 = posed ? s.positionOffset + i0 * s.positionStride : v0;  // where the normal is, 3 words on
    const uint a1 = posed ? s.positionOffset + i1 * s.positionStride : v1;
    const uint a2 = posed ? s.positionOffset + i2 * s.positionStride : v2;
    const uint tangentAt = posed ? 6u : 8u;
    float3 n = face;
    if (!faceOnly) {
        const float3 no = rt_word_float3(a0 + 3) * w.x + rt_word_float3(a1 + 3) * w.y + rt_word_float3(a2 + 3) * w.z;
        n = rt_unit_or((cross(c1, c2) * no.x + cross(c2, c0) * no.y + cross(c0, c1) * no.z) * mirror, face);
    }

    const float4 tangentWords =
        float4(rt_word_float3(a0 + tangentAt), rt_word_float(a0 + tangentAt + 3)) * w.x +
        float4(rt_word_float3(a1 + tangentAt), rt_word_float(a1 + tangentAt + 3)) * w.y +
        float4(rt_word_float3(a2 + tangentAt), rt_word_float(a2 + tangentAt + 3)) * w.z;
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
#ifdef FA_RT_CUSTOM
    o.vertexNormal = o.front ? n : -n;
    o.tangentSign = tangentWords.w * mirror < 0.0 ? -1.0 : 1.0;
#endif
    if (s.normalTex != 0 && !faceOnly) {
        float3 m = rt_tex_fix(rt_sample(s.normalTex, s.texInfo, o.uv, o.lod).xyz,
                              (s.texInfo >> kRtTexNormalFixShift) & 3) * 2.0 - 1.0;
        m.xy *= s.normalScale;
        n = rt_unit_or(o.tangent * m.x + o.bitangent * m.y + n * m.z, n);
    }
    o.normal = o.front ? n : -n;
    return o;
}

// The most candidate triangles one ray alpha tests: past them a candidate counts as solid (a count, never a time).
static const uint kRtMaxCandidates = 64u;
// The alpha test's cone never spreads more than this (radians): a wide bounced ray would read a mip level whose averaged
// alpha is under the cutoff, and a far canopy would vanish from its light.
static const float kRtAlphaSpread = 0.01;

// Is the candidate triangle there at that point: is its alpha (material, vertex colour, base colour texture) at least the
// cutoff? A record without geometry cannot be tested and is not there, as a flat kernel sees every cutout.
bool rt_alpha_passes(uint record, uint prim, float2 bary, float3 dir, float t, RtRayCone cone) {
    const RtSurfaceRecord s = g_surfaces[record];
    if (s.vertexOffset == 0 || prim >= s.triangleCount) return false;
    const uint first = s.indexOffset + prim * 3;
    const uint i0 = g_geometry[first];
    const uint i1 = g_geometry[first + 1];
    const uint i2 = g_geometry[first + 2];
    if (max(i0, max(i1, i2)) >= s.vertexCount) return false;
    const float3 w = float3(1.0 - bary.x - bary.y, bary.x, bary.y);
    const uint v0 = s.vertexOffset + i0 * kRtVertexWords;
    const uint v1 = s.vertexOffset + i1 * kRtVertexWords;
    const uint v2 = s.vertexOffset + i2 * kRtVertexWords;
    const RtInstanceRecord r = g_records[record];
    float alpha = r.albedo.a * dot(w, float3(float(g_geometry[v0 + 12] >> 24), float(g_geometry[v1 + 12] >> 24),
                                             float(g_geometry[v2 + 12] >> 24))) / 255.0;
    if (s.baseColorTex != 0) {
        const float2 t0 = rt_word_float2(v0 + 6);
        const float2 t1 = rt_word_float2(v1 + 6);
        const float2 t2 = rt_word_float2(v2 + 6);
        const float2 uv = (t0 * w.x + t1 * w.y + t2 * w.z) * s.uvTransform.xy + s.uvTransform.zw;
        const float3 p0 = rt_to_world(r, rt_word_float3(s.positionOffset + i0 * s.positionStride));
        const float3 p1 = rt_to_world(r, rt_word_float3(s.positionOffset + i1 * s.positionStride));
        const float3 p2 = rt_to_world(r, rt_word_float3(s.positionOffset + i2 * s.positionStride));
        const float3 across = cross(p1 - p0, p2 - p0);
        const float2 e1 = (t1 - t0) * s.uvTransform.xy;
        const float2 e2 = (t2 - t0) * s.uvTransform.xy;
        const float uvArea = abs(e1.x * e2.y - e1.y * e2.x);
        const float worldArea = length(across);
        const float width = cone.width + min(cone.spread, kRtAlphaSpread) * t;
        float lod = -32.0;
        if (uvArea > 0.0 && worldArea > 0.0 && width > 0.0)
            lod = 0.5 * log2(uvArea / worldArea) + log2(width / max(abs(dot(across, dir)) / worldArea, 0.0625));
        alpha *= rt_sample(s.baseColorTex, s.texInfo, uv, lod).a;
    }
    return alpha >= s.alphaCutoff;
}

#ifdef FA_RT_SURFACES
// A `_custom` kernel takes a clip card whose alpha only its surface() knows (no base colour texture) as solid: the
// material's pass says whether the ray goes on. Shadow rays (the first hit ends their search) pass it as ever.
#ifdef FA_RT_CUSTOM
static const uint kRtFlagCustomPass = 1u << 11;
#define RT_ALPHA_SOLID(q)                                                              \
    ((q.RayFlags() & RAY_FLAG_ACCEPT_FIRST_HIT_AND_END_SEARCH) == 0 &&                 \
     (g_records[NonUniformResourceIndex(q.CandidateInstanceID())].flags & kRtFlagCustomPass) != 0u && \
     g_surfaces[NonUniformResourceIndex(q.CandidateInstanceID())].alphaCutoff > 1.5)
#else
#define RT_ALPHA_SOLID(q) false
#endif
// The candidate loop of a query `q`: a candidate that passes the alpha test is committed. A macro, since not every compiler
// takes a RayQuery as a function's argument.
#define RT_ALPHA_PROCEED(q, rayDir, cone)                                                                             \
    {                                                                                                                 \
        uint rtCandidates = 0;                                                                                        \
        while (q.Proceed()) {                                                                                         \
            if (q.CandidateType() != CANDIDATE_NON_OPAQUE_TRIANGLE) continue;                                         \
            ++rtCandidates;                                                                                           \
            if (rtCandidates > kRtMaxCandidates || RT_ALPHA_SOLID(q) ||                                              \
                rt_alpha_passes(q.CandidateInstanceID(), q.CandidatePrimitiveIndex(), q.CandidateTriangleBarycentrics(), \
                                rayDir, q.CandidateTriangleRayT(), cone))                                             \
                q.CommitNonOpaqueTriangleHit();                                                                       \
        }                                                                                                             \
    }
#endif

#endif
