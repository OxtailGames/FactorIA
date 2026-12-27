// Metal twin of rt_gi_pixel.hlsl (MSL 2.4, inline `intersection_query`): the same algorithm, the same integer sequence of rays and the bindings of
// the contract in the HLSL file (the tlas is buffer(0), the output texture(0), the constants buffer(1), the prepass texture(1), the probe atlas
// texture(2), the records buffer(8), the hit constants buffer(3)). It is compiled at run time with MTLDevice newLibraryWithSource
// (languageVersion 2_4), never by the build. tools/shaders/compile_rt_shaders.sh embeds this text in the generated header.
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

// BEGIN RtGiPixelTail
struct RtGiPixelTail {
    uint4 count;
    float4 grid0[4];
    float4 grid1[4];
    float4 grid2[4];
    float4 grid3[4];
};
// END RtGiPixelTail

// BEGIN RtGiPixelParams
struct RtGiPixelParams {
    RtEffectParams e;
    RtGiPixelTail tail;
};
// END RtGiPixelParams

constant float kInv24 = 1.0 / 16777216.0;
constant float kTwoPi = 6.28318530717958647692;
constant float kRayLightCap = 256.0;  // the most one ray adds (irradiance / pi in scene units)

float3 oct_decode(float2 e) {
    float3 n = float3(e, 1.0 - abs(e.x) - abs(e.y));
    if (n.z < 0.0) n.xy = (1.0 - abs(n.yx)) * float2(n.x >= 0.0 ? 1.0 : -1.0, n.y >= 0.0 ? 1.0 : -1.0);
    return normalize(n);
}

uint pcg(uint v) {
    const uint s = v * 747796405u + 2891336453u;
    const uint w = ((s >> ((s >> 28u) + 4u)) ^ s) * 277803737u;
    return (w >> 22u) ^ w;
}

float unit(uint h) { return float(h >> 8u) * kInv24; }

#include "rt_gi_grid.msli"

kernel void rt_gi_pixel(instance_acceleration_structure tlas [[buffer(0)]],
                        texture2d<float, access::write> out_img [[texture(0)]],
                        constant RtGiPixelParams& params [[buffer(1)]],
                        texture2d<float, access::read> prepass [[texture(1)]],
                        texture2d<float, access::read> atlas [[texture(2)]],
                        const device RtInstanceRecord* records [[buffer(8)]],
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
    if (resolve && !rt_custom_listed(customHits, band.capacity, uint(params.e.image.x), id)) return;
    const uint slotAt = id.y * uint(params.e.image.x) + id.x;  // the record and the pass's id of this pixel
    const uint recordAt = band.capacity + slotAt * kRtCustomRecordWords;
    id.y += band.rowStart;
#endif
    if (id.x >= uint(params.e.image.x) || id.y >= uint(params.e.image.y)) return;
#ifdef FA_RT_CUSTOM
    if (!resolve) customHits[slotAt] = 0u;
#endif
    const float4 pre = prepass.read(id);
    if (pre.a < 0.5) {  // the sky: no surface to light
        out_img.write(float4(0.0, 0.0, 0.0, 0.0), id);
        return;
    }
    const float depth = pre.r;
    const float2 ndc = float2((float(id.x) + 0.5) * params.e.image.z * 2.0 - 1.0, 1.0 - (float(id.y) + 0.5) * params.e.image.w * 2.0);
    const float3 pos = params.e.rayO0.xyz + ndc.x * params.e.rayOX.xyz + ndc.y * params.e.rayOY.xyz +
                       (params.e.rayD0.xyz + ndc.x * params.e.rayDX.xyz + ndc.y * params.e.rayDY.xyz) * depth;
    const float3 nv = oct_decode(pre.gb);
    const float3 n = normalize(params.e.viewRight.xyz * nv.x + params.e.viewUp.xyz * nv.y + params.e.viewBack.xyz * nv.z);
    const float sg = n.z >= 0.0 ? 1.0 : -1.0;
    const float ba = -1.0 / (sg + n.z);
    const float bb = n.x * n.y * ba;
    const float3 tx = float3(1.0 + sg * n.x * n.x * ba, sg * bb, -sg * n.x);
    const float3 ty = float3(bb, sg + n.y * n.y * ba, -n.y);

    const uint count = clamp(params.e.frame.z, 1u, 64u);
    const float invCount = 1.0 / float(count);
    const uint grids = min(params.tail.count.x, 4u);
    uint state = pcg(id.x + pcg(id.y + pcg(params.e.frame.y)));
    const float3 origin = pos + n * (params.e.user0.y + params.e.user0.z * depth);
    const RtRayCone cone =
        rt_cone_at(rt_pixel_cone(params.e.rayOY.xyz, params.e.rayDY.xyz, depth, params.e.image.w), 0.0, kRtDiffuseSpread);
    float3 sum = float3(0.0, 0.0, 0.0);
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
        state = pcg(state);
        const float u1 = (float(i) + unit(state)) * invCount;
        state = pcg(state);
        const float u2 = unit(state);
        const float r = sqrt(u1);  // cosine-weighted: the density is cos(theta) / pi
        const float phi = kTwoPi * u2;
        float3 dir = normalize(tx * (r * cos(phi)) + ty * (r * sin(phi)) + n * sqrt(1.0 - u1));
        RtSurface s;
        float3 color;
        bool found = true;
        bool traced = true;
        float3 from = origin;
        float tmin = params.e.user0.w;
        float travelled = 0.0;
        RtRayCone rayCone = cone;
#ifdef FA_RT_CUSTOM
        if (resolve) {
            bool discarded;
            s = rt_custom_load(customHits, recordAt, dir, discarded, px);
            traced = discarded;  // surface() let the ray through: it goes on from there, and what it meets is lit as it is
            if (discarded) {
                travelled = s.t;
                from = s.position + dir * (params.e.user0.y + params.e.user0.z * depth);
                tmin = 0.0;
                rayCone = rt_cone_at(cone, travelled, 0.0);
            }
        }
#endif
        if (traced) {
            found = rt_trace_surface(tlas, res, hit, from, dir, tmin, params.e.user0.x, rayCone, s);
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
            color = rt_shade_hit(tlas, res, hit, s, -dir, rayCone);
            if (grids > 0 && !s.unlit) {
                float left = 1.0;
                float3 light = float3(0.0, 0.0, 0.0);
                for (uint k = 0; k < grids; ++k) {
                    float cover;
                    const float3 l = gi_grid_light(atlas, params.tail.grid0[k], params.tail.grid1[k], params.tail.grid2[k], params.tail.grid3[k],
                                                   s.position, s.normal, cover);
                    const float share = cover * left;
                    light += l * (params.tail.grid2[k].w * params.tail.grid3[k].x) * share;  // intensity x bounce
                    left -= share;
                    if (left < 0.001) {
                        left = 0.0;
                        break;
                    }
                }
                const float3 diffuse = s.albedo * (1.0 - s.metalness);
                color = max(color + diffuse * (light - rt_hit_ambient(res, hit, s.position, s.normal) * (1.0 - left)) * s.occlusion, 0.0);
            }
        } else {
            color = rt_miss_color(res, hit, dir);
        }
        // A NaN or an infinity (a degenerate hit) adds nothing, and one ray's light is capped (a firefly: a tiny bright emitter hit by one ray in
        // thousands): the denoiser cannot remove what has no neighbour like it, and one such value would flash over the pixel.
        sum += all(isfinite(color)) ? min(color, float3(kRayLightCap, kRayLightCap, kRayLightCap)) : float3(0.0, 0.0, 0.0);
    }
#ifdef FA_RT_CUSTOM
    if (resolve) {  // the recorded ray stands for `px.k` of them
        sum = px.partial + sum * float(px.k);
    } else if (keptCount > 0) {
        px.partial = sum;
        px.k = keptCount;
        rt_custom_store(customHits, recordAt, res, origin, cone, kept, uint(customRows[kept.record].y), px);
        customHits[slotAt] = rt_custom_slot(customRows, kept.record);
        rt_custom_append(customHits, band.capacity, slotAt, customHits[slotAt]);
        return;
    }
#endif
    out_img.write(float4(sum * invCount, 1.0), id);
}
