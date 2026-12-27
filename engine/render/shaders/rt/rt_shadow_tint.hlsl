// Coloured shadow through glass (M125). Runs after the traced shadows of a frame whose scene has casters with the mask
// kRtMaskTint, which the shadow kernels do not see. The output is twice as wide as the screen: its left half is the finished shadow
// image (g_src) as it was (r: depth, g: how much of the sun arrives, b: the three bytes of the local lights, a: 1 on a surface),
// its right half what the glass lets through toward the sun (x) and the local lights 0 to 2 (y, z, w), each a colour packed as
// r + g * 256 + b * 65536 in bytes; 16777215 where no glass is in the way (rt_glass_shadow keeps a tinted texel below 255).
// One ray per light toward its centre, not denoised: soft penumbrae are the solid casters' only.
// user0: x = the normal offset in metres, y = more of it per metre of view depth, z = TMin (unused), w = the sun ray's TMax.
// user1: x = 1 when the sun is traced, y = how many local lights the image carries, z = 1 when the scene has tinted volumes.
#define FA_RT_HIT_REGISTER b5
#define FA_RT_HIT_BINDING 31
#include "rt_hit.hlsli"
#include "rt_media.hlsli"

[[vk::binding(1, 0)]] [[vk::image_format("rgba32f")]] RWTexture2D<float4> g_out : register(u0);

// BEGIN RtEffectParams
struct RtEffectParams {
    float4 camera;    // xyz: the camera's position (the renderer's space); w: 1 for an orthographic camera
    float4 lightDir;  // xyz: the unit vector from a surface toward the light; w: 0
    float4 image;     // xy: the size of the image in pixels; zw: 1 / size
    uint4 frame;      // x: the frame serial; y: the seed of the frame; z: rays per pixel; w: 0
    // The camera the prepass was drawn with (jittered). The world position of pixel (x, y), with ndc = (2 (x + 0.5) / w - 1, 1 - 2 (y + 0.5) / h)
    // and d the linear view depth: rayO0 + ndc.x rayOX + ndc.y rayOY + (rayD0 + ndc.x rayDX + ndc.y rayDY) d.
    float4 rayO0, rayOX, rayOY, rayD0, rayDX, rayDY;
    // The same for the unjittered camera (what history and reprojection use).
    float4 uRayO0, uRayOX, uRayOY, uRayD0, uRayDX, uRayDY;
    float4 viewRight, viewUp, viewBack;  // xyz: the camera's axes in the renderer's space; a view-space normal (x, y, z) is right x + up y + back z
    float4 viewProj0, viewProj1, viewProj2, viewProj3;  // the rows of the unjittered view-projection matrix
    float4 user0, user1;                                // the effect's own numbers
};
// END RtEffectParams
[[vk::binding(2, 0)]] ConstantBuffer<RtEffectParams> g_params : register(b0);
[[vk::binding(3, 0)]] Texture2D<float4> g_src : register(t1);
[[vk::binding(9, 0)]] Texture2D<float4> g_prepass : register(t5);

// BEGIN RtLocalLight
struct RtLocalLight {
    float4 posReach;  // xyz: the light's position; w: how far it reaches (the pixels past it are lit)
    float4 axisCos;   // xyz: a spot's axis / an area light's front (unit); w: a spot's cos(half angle) (-2 = no cone)
    float4 kind;      // x: 1 point, 2 spot, 3 rectangle, 4 disc, 5 tube; y: the tangent of the cone of a point or spot light (0 = hard); z: the factor on an area light's half sizes (0 = hard)
    float4 right;     // xyz: an area light's first axis times its half size; w: 0
    float4 up;        // xyz: the second axis times its half size (a tube: its half thickness); w: 0
};
// END RtLocalLight
struct RtLocalParams {
    // x: how many lights are traced (0 .. 3); y: how many metres short of the light a ray stops (so a light inside a mesh's skin does not shadow
    // itself); z: the most of the ray's length that stop may be (a fraction, so a light very near the surface still shadows it); w: 0
    float4 header;
    RtLocalLight lights[3];
};
[[vk::binding(7, 0)]] ConstantBuffer<RtLocalParams> g_local : register(b1);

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

[numthreads(8, 8, 1)]
void main(uint3 id : SV_DispatchThreadID) {
    const uint width = (uint)g_params.image.x;
    if (id.x >= width || id.y >= (uint)g_params.image.y) return;
    const uint2 beside = uint2(id.x + width, id.y);
    const float4 s = g_src.Load(int3(id.xy, 0));
    g_out[id.xy] = s;
    const float white = 16777215.0;
    const float4 pre = g_prepass.Load(int3(id.xy, 0));
    if (s.a < 0.5 || pre.a < 0.5) {  // the sky
        g_out[beside] = float4(white, white, white, white);
        return;
    }
    const float depth = pre.r;
    const float2 ndc = float2((float(id.x) + 0.5) * g_params.image.z * 2.0 - 1.0, 1.0 - (float(id.y) + 0.5) * g_params.image.w * 2.0);
    const float3 pos = g_params.rayO0.xyz + ndc.x * g_params.rayOX.xyz + ndc.y * g_params.rayOY.xyz +
                       (g_params.rayD0.xyz + ndc.x * g_params.rayDX.xyz + ndc.y * g_params.rayDY.xyz) * depth;
    const float3 nv = tint_normal(pre.gb);
    const float3 n = normalize(g_params.viewRight.xyz * nv.x + g_params.viewUp.xyz * nv.y + g_params.viewBack.xyz * nv.z);
    const float3 origin = pos + n * (g_params.user0.x + g_params.user0.y * depth);
    RtRayCone cone = rt_pixel_cone(g_params.rayOY.xyz, g_params.rayDY.xyz, depth, g_params.image.w);
    cone.spread = 0.0;
    const bool volumes = g_params.user1.z > 0.5;
    float4 packed = float4(white, white, white, white);
    if (g_params.user1.x > 0.5 && s.g > 0.0)
        packed.x = tint_pack(rt_glass_shadow(origin, g_params.lightDir.xyz, g_params.user0.w, cone, volumes));
    const uint count = min((uint)g_params.user1.y, min((uint)g_local.header.x, 3u));
    const float stopMetres = max(g_local.header.y, 0.0), stopCap = clamp(g_local.header.z, 0.0, 0.5);
    const uint bytes = uint(s.b);
    for (uint li = 0u; li < count; ++li) {
        const RtLocalLight L = g_local.lights[li];
        const float3 toLight = L.posReach.xyz - pos;
        const float dist = length(toLight);
        if (((bytes >> (8u * li)) & 255u) == 0u || dist > L.posReach.w || dist < 1.0e-4) continue;
        const uint kind = uint(L.kind.x + 0.5);
        if (kind == 2u && dot(-toLight / dist, L.axisCos.xyz) < L.axisCos.w - 0.02) continue;
        if ((kind == 3u || kind == 4u) && dot(-toLight, L.axisCos.xyz) < -0.01) continue;
        const float3 v = L.posReach.xyz - origin;
        const float len = max(length(v), 1.0e-4);
        const float t = tint_pack(rt_glass_shadow(origin, v / len, len - min(stopMetres, len * stopCap), cone, volumes));
        if (li == 0u) packed.y = t;
        if (li == 1u) packed.z = t;
        if (li == 2u) packed.w = t;
    }
    g_out[beside] = packed;
}
