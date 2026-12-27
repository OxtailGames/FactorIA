// Metal twin of rt_refract.hlsl (MSL 2.4, inline `intersection_query`): the same algorithm and the same integer sequence for a rough surface's
// cone, the bindings of the contract in the HLSL file (the tlas is buffer(0), the output texture(0), the constants buffer(1), the prepass
// texture(1), the records buffer(8), the hit constants buffer(3)). The hit shading is rt_hit.msli, whose text
// tools/shaders/compile_rt_shaders.sh puts at the `#include` below. It is compiled at run time with MTLDevice newLibraryWithSource
// (languageVersion 2_4), never by the build.
#include <metal_stdlib>
#include <metal_raytracing>
using namespace metal;
using namespace metal::raytracing;

#define FA_RT_GLASS 1  // the hit trace copes with walls millimetres apart
#define FA_RT_TINT 1   // a shadow ray takes the colour of the glass it goes through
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

constant uint kDefaultLayers = 4u;  // render.rayTracing.glassLayers when user1.x is 0
constant uint kMaxSurfaces = 64u;
constant float kInv24 = 1.0 / 16777216.0;
constant float kTwoPi = 6.28318530717958647692;

uint pcg(uint v) {
    const uint s = v * 747796405u + 2891336453u;
    const uint w = ((s >> ((s >> 28u) + 4u)) ^ s) * 277803737u;
    return (w >> 22u) ^ w;
}

float unit(uint h) { return float(h >> 8u) * kInv24; }

kernel void rt_refract(instance_acceleration_structure tlas [[buffer(0)]],
                       texture2d<float, access::write> out_img [[texture(0)]],
                       constant RtEffectParams& params [[buffer(1)]],
                       texture2d<float, access::read> prepass [[texture(1)]],
                       const device RtInstanceRecord* records [[buffer(8)]],
                       constant RtHitParams& hit [[buffer(3)]],
                       FA_RT_SURFACE_ARGS
                       uint2 id [[thread_position_in_grid]]) {
    FA_RT_RES_DECL
    if (id.x >= uint(params.image.x) || id.y >= uint(params.image.y)) return;
    const float4 pre = prepass.read(id);
    const float2 ndc = float2((float(id.x) + 0.5) * params.image.z * 2.0 - 1.0, 1.0 - (float(id.y) + 0.5) * params.image.w * 2.0);
    const float3 origin0 = params.rayO0.xyz + ndc.x * params.rayOX.xyz + ndc.y * params.rayOY.xyz;
    const float3 dirPerDepth = params.rayD0.xyz + ndc.x * params.rayDX.xyz + ndc.y * params.rayDY.xyz;
    const float dirLength = max(length(dirPerDepth), 1.0e-6);
    float3 dir = dirPerDepth / dirLength;
    const float tmax = pre.a > 0.5 ? pre.r * dirLength : params.user0.w;
    RtRayCone cone = rt_pixel_cone(params.rayOY.xyz, params.rayDY.xyz, 0.0, params.image.w);
    cone.spread /= dirLength;  // per metre of the ray, not per metre of view depth
    RtSurface cur;
    if (!rt_trace_surface_mask(tlas, res, hit, origin0, dir, 0.0, tmax, kRtMaskRefractive, cone, cur)) {
        out_img.write(float4(0.0, 0.0, 0.0, 0.0), id);
        return;
    }
    uint state = pcg(id.x + pcg(id.y + pcg(params.frame.y)));
    float3 throughput = float3(1.0, 1.0, 1.0);
    float3 gathered = float3(0.0, 0.0, 0.0);  // the light of panes that let only part of it through
    float3 radiance = float3(0.0, 0.0, 0.0);
    bool ended = false;
    bool onSurface = false;
    float3 endPosition = float3(0.0, 0.0, 0.0);
    // Glass in layers: user1.x panes and volumes a ray may go into; past them glass lets it through untouched. The way out of a
    // volume is not counted, so a ray meets at most a few surfaces for each of them.
    const uint layers = params.user1.x >= 1.0 ? uint(min(params.user1.x, 16.0)) : kDefaultLayers;
    const uint maxSurfaces = min(4u * layers + 4u, kMaxSurfaces);
    uint entered = 0u;
    RtMedia media;
    media.count = 0u;
    if (params.user1.y > 0.5) rt_media_at_origin(tlas, res, records, origin0, dir, params.user0.w, kRtMaskRefractive, cone, media);
    float3 last = origin0;  // where the ray was last: Beer-Lambert takes the distance travelled
#ifdef FA_RT_SCENE_LIGHT
    // What crosses the fog behind the first surface (the camera's part is on the glass' own colour), and the path's length so far.
    float clear = 1.0;
    float travelled = rt_scene_fog_distance(*res.scene, cur.position);
#endif
    for (uint seg = 0u; seg < maxSurfaces && !ended; ++seg) {
        throughput *= rt_media_transmit(media, length(cur.position - last));
        last = cur.position;
        const device RtInstanceRecord& r = records[cur.record];
        const bool opaque = (r.flags & kRtFlagRefractive) == 0;
        float share = opaque ? 1.0 : 0.0;  // of the surface's own shading in the picture
        float3 tint = float3(1.0, 1.0, 1.0);
        float3 next = dir;
        float widen = 0.0;
        if (!opaque) {
            const bool thin = !(r.volume.y > 0.0);
            const RtMedium x = rt_medium_of(r, cur.record);
            RtInterface f;
            f.at = -1;
            f.bends = false;
            if (!thin) f = rt_media_interface(media, x, cur.front);
            const bool wayIn = thin || f.at < 0;
            if (!wayIn || entered < layers) {
                if (wayIn) entered += 1u;
                bool reflected = false;
                if (!thin && f.bends) {
                    const float3 rd = refract(dir, cur.normal, f.n1 / f.n2);
                    if (dot(rd, rd) > 0.5) {
                        next = normalize(rd);
                    } else {
                        next = reflect(dir, cur.normal);
                        reflected = true;
                    }
                }
                if (!thin && !reflected) rt_media_cross(media, x, f);
                if (wayIn && (thin || f.bends)) {
                    // The first surface's colour and transmission are the raster's: it draws that glass over this picture.
                    if (seg > 0u && !reflected) {
                        const float tr = saturate(r.volume.w) * (1.0 - saturate(cur.metalness));
                        share = 1.0 - tr;
                        tint = cur.albedo * tr;
                    }
                    const float rough = saturate(r.roughness);
                    if (rough > 0.0) {
                        const float3 up = abs(next.y) < 0.9 ? float3(0.0, 1.0, 0.0) : float3(1.0, 0.0, 0.0);
                        const float3 t1 = normalize(cross(up, next));
                        const float3 t2 = cross(next, t1);
                        state = pcg(state);
                        const float u1 = unit(state);
                        state = pcg(state);
                        const float u2 = unit(state);
                        const float tanSpread = rough * params.user0.z * saturate(2.0 * x.ior - 2.0);
                        const float rr = sqrt(u1) * tanSpread;
                        const float phi = kTwoPi * u2;
                        next = normalize(next + (t1 * cos(phi) + t2 * sin(phi)) * rr);
                        widen = tanSpread;
                    }
                }
            }
        }
        if (share > 0.0) {
            float3 color = rt_shade_hit(tlas, res, hit, cur, -dir, cone);
#ifdef FA_RT_SCENE_LIGHT
            color = mix(res.scene->fog.rgb, color, clear);
#endif
            if (opaque) {
                radiance = color;
                endPosition = cur.position;
                onSurface = true;
                ended = true;
            } else {
                gathered += throughput * color * share;
            }
        }
        throughput *= tint;
        if (!ended) {
#ifdef FA_RT_SURFACES
            // Off the triangle, not along the bent ray: a smooth normal may bend it close to the face.
            const float3 away = dot(next, cur.geomNormal) >= 0.0 ? cur.geomNormal : -cur.geomNormal;
#else
            const float3 away = next;
#endif
            const float3 start = cur.position + away * (params.user0.x + params.user0.y * cur.t);
            dir = next;
            cone = rt_cone_at(cone, cur.t, widen);
            if (!rt_trace_surface_mask(tlas, res, hit, start, dir, 0.0, params.user0.w, kRtMaskSurfaces, cone, cur)) {
                radiance = rt_miss_color(res, hit, dir);
                ended = true;
            }
#ifdef FA_RT_SCENE_LIGHT
            if (!ended) {
                clear *= rt_scene_fog_transmit(*res.scene, start, cur.position, travelled, travelled + cur.t);
                travelled += cur.t;
            }
#endif
        }
    }
    if (!ended) radiance = rt_miss_color(res, hit, dir);
    // Where the ray ended on a surface the picture already shows, the lit pass reads the picture there (its own light and shadows).
    if (onSurface && all(gathered == float3(0.0, 0.0, 0.0))) {
        const float4 p4 = float4(endPosition, 1.0);
        const float w = dot(params.viewProj3, p4);
        if (w > 1.0e-4) {
            const float2 q = float2(dot(params.viewProj0, p4), dot(params.viewProj1, p4)) / w;
            const float2 uv = float2(q.x * 0.5 + 0.5, 0.5 - q.y * 0.5);
            if (uv.x >= 0.0 && uv.x < 1.0 && uv.y >= 0.0 && uv.y < 1.0) {
                const uint2 texel = uint2(uv * params.image.xy);
                const float4 there = prepass.read(texel);
                const float depth = dot(endPosition - params.rayO0.xyz, -params.viewBack.xyz);
                if (there.a > 0.5 && abs(there.r - depth) <= 0.02 * depth + 0.05) {
                    const float u = min(floor(uv.x * 4096.0), 4095.0);
                    const float v = min(floor(uv.y * 4096.0), 4095.0);
                    out_img.write(float4(throughput, -(1.0 + u + 4096.0 * v)), id);
                    return;
                }
            }
        }
    }
    out_img.write(float4(gathered + radiance * throughput, 1.0), id);
}
