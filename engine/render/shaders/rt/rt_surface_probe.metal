// Metal twin of rt_surface_probe.hlsl (MSL 2.4): the same algorithm, the bindings of the contract in the HLSL file.
#include <metal_stdlib>
#include <metal_raytracing>
using namespace metal;
using namespace metal::raytracing;

#include "rt_surface.msli"

struct RtSurfaceProbeParams {
    float4 origin;
    float4 right;
    float4 up;
    float4 forward;
    float4 image;
    float4 options;
};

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

kernel void rt_surface_probe(instance_acceleration_structure tlas [[buffer(0)]],
                             constant RtSurfaceProbeParams& params [[buffer(1)]],
                             const device RtInstanceRecord* records [[buffer(8)]],
                             device float4* out [[buffer(11)]], const device uint* geometry [[buffer(12)]],
                             const device RtSurfaceRecord* surfaces [[buffer(13)]],
                             device const FaTexture* table [[buffer(24)]], uint3 id [[thread_position_in_grid]]) {
    const uint width = uint(params.image.x);
    const uint height = uint(params.image.y);
    if (id.x >= width || id.y >= height) return;
    const float2 at = (float2(id.xy) + 0.5) / params.image.xy * 2.0 - 1.0;
    const float3 dir = normalize(params.forward.xyz + params.right.xyz * at.x - params.up.xyz * at.y);
    RtHit hit;
    float4 value = float4(-1.0, -1.0, -1.0, -1.0);
    if (rt_trace_hit(tlas, params.origin.xyz, dir, 0.001, 1000.0, uint(params.image.w), params.options.x > 0.5, hit)) {
        RtRayCone cone;
        cone.width = params.origin.w;
        cone.spread = params.right.w;
        value = rt_probe_value(hit, load_surface(records, surfaces, geometry, table, hit, cone), uint(params.image.z));
    }
    out[id.y * width + id.x] = value;
}
