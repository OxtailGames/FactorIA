// Metal twin of rt_shadow_tint.hlsl (M125: coloured shadow through glass), same algorithm and bindings: the tlas buffer(0), the
// records buffer(8), the output texture(0), the constants buffer(1), the finished shadow image texture(1), the prepass
// texture(4), the lights buffer(3). The contract is written in the HLSL file.
#include <metal_stdlib>
#include <metal_raytracing>
using namespace metal;
using namespace metal::raytracing;

#include "rt_hit.msli"
#include "rt_media.msli"

// BEGIN RtEffectParams
struct RtEffectParams {
    float4 camera;
    float4 lightDir;
    float4 image;
    uint4 frame;
    float4 rayO0, rayOX, rayOY, rayD0, rayDX, rayDY;
    float4 uRayO0, uRayOX, uRayOY, uRayD0, uRayDX, uRayDY;
    float4 viewRight, viewUp, viewBack;
    float4 viewProj0, viewProj1, viewProj2, viewProj3;
    float4 user0, user1;
};
// END RtEffectParams

// BEGIN RtLocalLight
struct RtLocalLight {
    float4 posReach;
    float4 axisCos;
    float4 kind;
    float4 right;
    float4 up;
};
// END RtLocalLight
struct RtLocalParams {
    float4 header;  // x: how many lights are traced; y: metres short of the light a ray stops; z: the most of the ray's length that stop may be
    RtLocalLight lights[3];
};

float3 tint_normal(float2 e) {
    float3 n = float3(e, 1.0 - abs(e.x) - abs(e.y));
    if (n.z < 0.0) n.xy = (1.0 - abs(n.yx)) * float2(n.x >= 0.0 ? 1.0 : -1.0, n.y >= 0.0 ? 1.0 : -1.0);
    return normalize(n);
}

// Three bytes in one float (exact: at most 2^24 - 1).
float tint_pack(float3 c) {
    const uint3 b = uint3(saturate(c) * 255.0 + 0.5);
    return float(b.x | (b.y << 8u) | (b.z << 16u));
}

kernel void rt_shadow_tint(instance_acceleration_structure tlas [[buffer(0)]],
                           texture2d<float, access::write> out_img [[texture(0)]],
                           constant RtEffectParams& params [[buffer(1)]],
                           texture2d<float, access::read> src [[texture(1)]],
                           texture2d<float, access::read> prepass [[texture(4)]],
                           constant RtLocalParams& local [[buffer(3)]],
                           const device RtInstanceRecord* records [[buffer(8)]],
                           uint2 id [[thread_position_in_grid]]) {
    const uint width = uint(params.image.x);
    if (id.x >= width || id.y >= uint(params.image.y)) return;
    const uint2 beside = uint2(id.x + width, id.y);
    const float4 s = src.read(id);
    out_img.write(s, id);
    const float white = 16777215.0;
    const float4 pre = prepass.read(id);
    if (s.a < 0.5 || pre.a < 0.5) {  // the sky
        out_img.write(float4(white, white, white, white), beside);
        return;
    }
    const float depth = pre.r;
    const float2 ndc = float2((float(id.x) + 0.5) * params.image.z * 2.0 - 1.0, 1.0 - (float(id.y) + 0.5) * params.image.w * 2.0);
    const float3 pos = params.rayO0.xyz + ndc.x * params.rayOX.xyz + ndc.y * params.rayOY.xyz +
                       (params.rayD0.xyz + ndc.x * params.rayDX.xyz + ndc.y * params.rayDY.xyz) * depth;
    const float3 nv = tint_normal(pre.gb);
    const float3 n = normalize(params.viewRight.xyz * nv.x + params.viewUp.xyz * nv.y + params.viewBack.xyz * nv.z);
    const float3 origin = pos + n * (params.user0.x + params.user0.y * depth);
    RtRayCone cone = rt_pixel_cone(params.rayOY.xyz, params.rayDY.xyz, depth, params.image.w);
    cone.spread = 0.0;
    const bool volumes = params.user1.z > 0.5;
    float4 packed = float4(white, white, white, white);
    if (params.user1.x > 0.5 && s.g > 0.0)
        packed.x = tint_pack(rt_glass_shadow(tlas, records, records, origin, params.lightDir.xyz, params.user0.w, cone, volumes));
    const uint count = min(uint(params.user1.y), min(uint(local.header.x), 3u));
    const float stopMetres = max(local.header.y, 0.0), stopCap = clamp(local.header.z, 0.0, 0.5);
    const uint bytes = uint(s.b);
    for (uint li = 0u; li < count; ++li) {
        const RtLocalLight L = local.lights[li];
        const float3 toLight = L.posReach.xyz - pos;
        const float dist = length(toLight);
        if (((bytes >> (8u * li)) & 255u) == 0u || dist > L.posReach.w || dist < 1.0e-4) continue;
        const uint kind = uint(L.kind.x + 0.5);
        if (kind == 2u && dot(-toLight / dist, L.axisCos.xyz) < L.axisCos.w - 0.02) continue;
        if ((kind == 3u || kind == 4u) && dot(-toLight, L.axisCos.xyz) < -0.01) continue;
        const float3 v = L.posReach.xyz - origin;
        const float len = max(length(v), 1.0e-4);
        const float t = tint_pack(rt_glass_shadow(tlas, records, records, origin, v / len, len - min(stopMetres, len * stopCap), cone, volumes));
        if (li == 0u) packed.y = t;
        if (li == 1u) packed.z = t;
        if (li == 2u) packed.w = t;
    }
    out_img.write(packed, beside);
}
