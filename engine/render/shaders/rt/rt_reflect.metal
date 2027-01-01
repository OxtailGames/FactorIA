// Metal twin of rt_reflect.hlsl (MSL 2.4, inline `intersection_query`): the same algorithm, the bindings of the contract in the HLSL file
// (the tlas is buffer(0), the output texture(0), the constants buffer(1), the prepass texture(1), the records buffer(8), the G-buffer's
// albedo texture(2) and material texture(3), the hit constants buffer(3)). The hit shading is rt_hit.msli, whose text
// tools/shaders/compile_rt_shaders.sh puts at the `#include` below. It is compiled at run time with MTLDevice newLibraryWithSource
// (languageVersion 2_4), never by the build.
#include <metal_stdlib>
#include <metal_raytracing>
using namespace metal;
using namespace metal::raytracing;

#include "rt_hit.msli"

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

constant float kInv24 = 1.0 / 16777216.0;
constant float kTwoPi = 6.28318530717958647692;

// PCG (O'Neill): integer only, the same draws as the HLSL and the CPU reference of the test.
uint pcg(uint v) {
    const uint s = v * 747796405u + 2891336453u;
    const uint w = ((s >> ((s >> 28u) + 4u)) ^ s) * 277803737u;
    return (w >> 22u) ^ w;
}
float unit(uint h) { return float(h >> 8u) * kInv24; }

// A direction sampled from the GGX distribution of the visible normals (Heitz 2018); the reflected direction in tangent space.
float3 ggx_vndf_reflect(float3 ve, float alpha, float u1, float u2) {
    const float3 vh = normalize(float3(alpha * ve.x, alpha * ve.y, ve.z));
    const float lensq = vh.x * vh.x + vh.y * vh.y;
    const float3 t1 = lensq > 1.0e-7 ? float3(-vh.y, vh.x, 0.0) * rsqrt(lensq) : float3(1.0, 0.0, 0.0);
    const float3 t2 = cross(vh, t1);
    const float r = sqrt(u1);
    const float phi = kTwoPi * u2;
    const float a = r * cos(phi);
    float b = r * sin(phi);
    const float sh = 0.5 * (1.0 + vh.z);
    b = (1.0 - sh) * sqrt(max(1.0 - a * a, 0.0)) + sh * b;
    const float3 nh = a * t1 + b * t2 + sqrt(max(1.0 - a * a - b * b, 0.0)) * vh;
    const float3 ne = normalize(float3(alpha * nh.x, alpha * nh.y, max(nh.z, 0.0)));
    return reflect(-ve, ne);
}

float3 oct_decode(float2 e) {
    float3 n = float3(e, 1.0 - abs(e.x) - abs(e.y));
    if (n.z < 0.0) n.xy = (1.0 - abs(n.yx)) * float2(n.x >= 0.0 ? 1.0 : -1.0, n.y >= 0.0 ? 1.0 : -1.0);
    return normalize(n);
}

kernel void rt_reflect(instance_acceleration_structure tlas [[buffer(0)]],
                       texture2d<float, access::write> out_img [[texture(0)]],
                       constant RtEffectParams& params [[buffer(1)]],
                       texture2d<float, access::read> prepass [[texture(1)]],
                       const device RtInstanceRecord* records [[buffer(8)]],
                       texture2d<float, access::read> albedo_img [[texture(2)]],
                       texture2d<float, access::read> material_img [[texture(3)]],
                       constant RtHitParams& hit [[buffer(3)]],
                       FA_RT_SURFACE_ARGS
#ifdef FA_RT_CUSTOM
                       FA_RT_CUSTOM_ARGS
#endif
                       uint2 id [[thread_position_in_grid]]) {
    FA_RT_RES_DECL
#ifdef FA_RT_CUSTOM
    // One band of rows at a time (rt_custom.hlsli, "The phases"). The resolve takes its pixel from the list of hits.
    if (band.phase == 2u) {
        if (id.x == 0u && id.y == 0u) rt_custom_reset(customHits, band.capacity);
        return;
    }
    const bool resolve = band.phase == 1u;
    if (resolve && !rt_custom_listed(customHits, band.capacity, uint(params.image.x), id)) return;
    const uint slotAt = id.y * uint(params.image.x) + id.x;  // the record and the pass's id of this pixel
    const uint recordAt = band.capacity + slotAt * kRtCustomRecordWords;
    id.y += band.rowStart;
#endif
    if (id.x >= uint(params.image.x) || id.y >= uint(params.image.y)) return;
#ifdef FA_RT_CUSTOM
    if (!resolve) customHits[slotAt] = 0u;
#endif
    const float4 pre = prepass.read(id);
    const float4 mat = material_img.read(id);
    const float limit = max(params.user1.x, params.user0.z);
    if (pre.a < 0.5 || mat.a < 0.5 || mat.r >= limit) {  // the sky, no G-buffer texel, a surface too rough to trace
        out_img.write(float4(0.0, 0.0, 0.0, 0.0), id);
        return;
    }
    const float depth = pre.r;
    const float2 ndc = float2((float(id.x) + 0.5) * params.image.z * 2.0 - 1.0, 1.0 - (float(id.y) + 0.5) * params.image.w * 2.0);
    const float3 pos = params.rayO0.xyz + ndc.x * params.rayOX.xyz + ndc.y * params.rayOY.xyz +
                       (params.rayD0.xyz + ndc.x * params.rayDX.xyz + ndc.y * params.rayDY.xyz) * depth;
    const float3 nv = oct_decode(pre.gb);
    const float3 n = normalize(params.viewRight.xyz * nv.x + params.viewUp.xyz * nv.y + params.viewBack.xyz * nv.z);
    const float3 view = params.camera.w > 0.5 ? -params.viewBack.xyz : normalize(pos - params.camera.xyz);
    const float3 r = reflect(view, n);
    const float3 tint = mix(float3(1.0, 1.0, 1.0), albedo_img.read(id).rgb, saturate(mat.g));
    const float offset = params.user0.x + params.user0.y * depth;
    const float3 origin = pos + n * offset;
    const bool glossy = mat.r >= params.user0.z;
    const uint count = glossy ? clamp(params.frame.z, 1u, 16u) : 1u;
    const float sg = n.z >= 0.0 ? 1.0 : -1.0;
    const float ba = -1.0 / (sg + n.z);
    const float bb = n.x * n.y * ba;
    const float3 tx = float3(1.0 + sg * n.x * n.x * ba, sg * bb, -sg * n.x);
    const float3 ty = float3(bb, sg + n.y * n.y * ba, -n.y);
    const float3 toViewer = -view;
    const float3 ve = normalize(float3(dot(tx, toViewer), dot(ty, toViewer), max(dot(n, toViewer), 1.0e-3)));
    const float alpha = mat.r * mat.r;
    // The pixel's footprint on the reflector; a rough surface's ray stands for a wider cone.
    const RtRayCone cone = rt_cone_at(rt_pixel_cone(params.rayOY.xyz, params.rayDY.xyz, depth, params.image.w), 0.0, 0.5 * alpha);
    const float invCount = 1.0 / float(count);
    uint state = pcg(id.x + pcg(id.y + pcg(params.frame.y)));
    float3 sum = float3(0.0, 0.0, 0.0);
    float distSum = 0.0;
    uint hits = 0;
    uint loops = count;
#ifdef FA_RT_CUSTOM
    // Phase 0 keeps one of the rays that met a custom material, each with the same chance; phase 1 lights that one.
    RtCustomHit kept = RtCustomHit();
    uint keptCount = 0;
    uint pick = pcg(state ^ 0x9e3779b9u);  // its own sequence: the rays stay those of a kernel without custom materials
    RtCustomPixel px = RtCustomPixel();
    if (resolve) loops = 1u;
#endif
    for (uint i = 0; i < loops; ++i) {
        float3 dir = r;
        if (glossy) {
            state = pcg(state);
            const float u1 = (float(i) + unit(state)) * invCount;  // stratified over the rays of the pixel
            state = pcg(state);
            const float u2 = unit(state);
            const float3 l = ggx_vndf_reflect(ve, alpha, u1, u2);
            const float3 w = normalize(tx * l.x + ty * l.y + n * l.z);
            if (l.z > 1.0e-3) dir = w;  // a sample under the surface is the mirror direction instead
        }
        RtSurface s;
        bool found = true;
        bool traced = true;
        float3 from = origin;
        float travelled = 0.0;
        RtRayCone rayCone = cone;
#ifdef FA_RT_CUSTOM
        if (resolve) {
            bool discarded;
            s = rt_custom_load(customHits, recordAt, dir, discarded, px);
            traced = discarded;  // surface() let the ray through: it goes on from there, and what it meets is lit as it is
            if (discarded) {
                travelled = s.t;
                from = s.position + dir * offset;
                rayCone = rt_cone_at(cone, travelled, 0.0);
            }
        }
#endif
        if (traced) {
            found = rt_trace_surface(tlas, res, hit, from, dir, 0.0, params.user0.w, rayCone, s);
            if (found) s.t += travelled;
        }
#ifdef FA_RT_CUSTOM
        if (!resolve && found && rt_custom_slot(customRows, s.record) != 0u) {
            ++keptCount;
            pick = pcg(pick);
            if (unit(pick) * float(keptCount) < 1.0) {
                kept.dir = dir;
                kept.t = s.t;
                kept.bary = s.bary;
                kept.record = s.record;
                kept.prim = s.prim;
                kept.front = s.front;
            }
            continue;
        }
#endif
        if (found) {
            float3 seen = rt_shade_hit(tlas, res, hit, s, -dir, rayCone);
#ifdef FA_RT_SCENE_LIGHT
            // The fog between the mirror and what it shows; the camera's part is on the mirror's own colour.
            const float d0 = rt_scene_fog_distance(*res.scene, pos);
            seen = rt_scene_fogged(*res.scene, seen, pos, s.position, d0, d0 + s.t);
#endif
            sum += seen * tint;
            distSum += s.t;
            ++hits;
        }
    }
#ifdef FA_RT_CUSTOM
    if (resolve) {  // the recorded ray stands for `px.k` of them
        sum = px.partial + sum * float(px.k);
        distSum = px.partialDist + distSum * float(px.k);
        hits = px.hits + hits * px.k;
    } else if (keptCount > 0) {
        px.partial = sum;
        px.partialDist = distSum;
        px.hits = hits;
        px.k = keptCount;
        rt_custom_store(customHits, recordAt, res, origin, cone, kept, uint(customRows[kept.record].y), px);
        customHits[slotAt] = rt_custom_slot(customRows, kept.record);
        rt_custom_append(customHits, band.capacity, slotAt, customHits[slotAt]);
        return;
    }
#endif
    if (hits > 0) {
        out_img.write(float4(sum / float(hits), max(distSum / float(hits), 0.0001)), id);
    } else {
        out_img.write(float4(0.0, 0.0, 0.0, -1.0), id);
    }
}
