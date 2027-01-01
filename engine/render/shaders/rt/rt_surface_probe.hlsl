// The surface probe (M125; docs/design/ARCHITECTURE_RT_SURFACE.md, "The probe kernel"): one primary ray per pixel against
// the ray tracing scene, and ONE attribute of what load_surface (rt_surface.hlsli) reads there, so a test can compare each
// with the CPU. No effect of the renderer uses it. rt_surface_probe.metal is the Metal twin.
//
//   binding 1  g_out     RWStructuredBuffer of float4, one per pixel, row by row   u0   (Metal: buffer(11))
//   binding 2  g_params  constant buffer, RtSurfaceProbeParams                     b0   (Metal: buffer(1))
//   and the bindings of rt_surface.hlsli.
//
// A miss writes (-1, -1, -1, -1) whatever the attribute.
#include "rt_surface.hlsli"

struct RtSurfaceProbeParams {
    float4 origin;   // xyz: the camera; w: the ray cone's width at the origin
    float4 right;    // xyz: from the centre of the picture to its right edge (the direction before normalising); w: the cone's spread
    float4 up;       // xyz: from the centre to the top edge; w: 0
    float4 forward;  // xyz: the direction through the centre; w: 0
    float4 image;    // x: width, y: height, z: the attribute, w: the instance mask
    float4 options;  // x: 1 = alpha-tested triangles are hit too; yzw: 0
};
[[vk::binding(1, 0)]] RWStructuredBuffer<float4> g_out : register(u0);
[[vk::binding(2, 0)]] ConstantBuffer<RtSurfaceProbeParams> g_params : register(b0);

float4 rt_probe_value(RtHit hit, RtSurfaceFull s, uint attribute) {
    switch (attribute) {
        case 0: return float4(hit.record, hit.prim, s.t, s.front ? 1.0 : 0.0);
        case 1: return float4(s.position, s.full ? 1.0 : 0.0);
        case 2: return float4(s.geomNormal, 0.0);
        case 3: return float4(s.normal, 0.0);
        case 4: return float4(s.tangent, dot(cross(s.front ? s.normal : -s.normal, s.tangent), s.bitangent) < 0.0 ? -1.0 : 1.0);
        case 5: return float4(s.uv, s.uv1);
        case 6: return s.vertexColor;
        case 7: return float4(s.albedo, s.alpha);
        case 8: return float4(s.roughness, s.metalness, s.occlusion, s.unlit ? 1.0 : 0.0);
        case 9: return float4(s.emissive, s.alphaCutoff);
        case 10: return float4(s.lod, hit.bary, 0.0);
        case 11: return float4(s.bitangent, 0.0);
        default: return float4(0.0, 0.0, 0.0, 0.0);
    }
}

[numthreads(8, 8, 1)]
void main(uint3 id : SV_DispatchThreadID) {
    const uint width = uint(g_params.image.x);
    const uint height = uint(g_params.image.y);
    if (id.x >= width || id.y >= height) return;
    const float2 at = (float2(id.xy) + 0.5) / g_params.image.xy * 2.0 - 1.0;
    const float3 dir = normalize(g_params.forward.xyz + g_params.right.xyz * at.x - g_params.up.xyz * at.y);
    RtHit hit;
    float4 value = float4(-1.0, -1.0, -1.0, -1.0);
    if (rt_trace_hit(g_params.origin.xyz, dir, 0.001, 1000.0, uint(g_params.image.w), g_params.options.x > 0.5, hit)) {
        RtRayCone cone;
        cone.width = g_params.origin.w;
        cone.spread = g_params.right.w;
        value = rt_probe_value(hit, load_surface(hit, cone), uint(g_params.image.z));
    }
    g_out[id.y * width + id.x] = value;
}
