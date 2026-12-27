// Metal twin of rt_many_shade.hlsl: the second kernel of rayTracing.localShadows "many" (M125,
// docs/design/ARCHITECTURE_RT_MANY_LIGHTS.md): each pixel joins its reservoir with a few neighbours' (the unbiased
// combination: only the candidates of pixels that could have chosen the kept sample count), casts one shadow ray to it
// (two with raysPerPixel 2: its own reservoir too) and writes the light without the surface's colour: the diffuse light
// (out) and the specular light over the surface's f0 (out2, a: the distance to the light).
#include <metal_stdlib>
#include <metal_raytracing>
using namespace metal;
using namespace metal::raytracing;

#define FA_RT_TINT 1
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

#include "rt_many.msli"

kernel void rt_many_shade(instance_acceleration_structure tlas [[buffer(0)]],
                          texture2d<float, access::write> out_img [[texture(0)]],
                          constant RtEffectParams& params [[buffer(1)]],
                          texture2d<float, access::read> prepass [[texture(1)]],
                          constant RtHitParams& hit [[buffer(3)]],
                          constant RtManyParams& many [[buffer(4)]],
                          texture2d<float, access::read> reservoirs [[texture(4)]],
                          texture2d<float, access::read> albedo [[texture(2)]],
                          texture2d<float, access::read> material [[texture(3)]],
                          texture2d<float, access::write> spec_img [[texture(8)]],
                          const device RtInstanceRecord* records [[buffer(8)]],
#ifdef FA_RT_SURFACES
                          FA_RT_SURFACE_ARGS
#endif
                          constant RtSceneLightParams& sceneLight [[buffer(5)]],
                          const device RtGridLight* gridLights [[buffer(9)]],
                          const device RtGridTriangle* gridTriangles [[buffer(10)]],
                          texture2d<float, access::read> lightAtlas [[texture(5)]],
                          uint2 id [[thread_position_in_grid]]) {
    const uint width = uint(params.image.x);
    const uint height = uint(params.image.y);
    if (id.x >= width || id.y >= height) return;
    const RtManyPoint p = rt_many_point(params, prepass, albedo, material, id);
    const uint lightCount = sceneLight.grid.lightCount;
    if (!p.valid || lightCount == 0u) {
        out_img.write(float4(0.0, 0.0, 0.0, p.valid ? 1.0 : 0.0), id);
        spec_img.write(float4(0.0, 0.0, 0.0, -1.0), id);
        return;
    }
    const bool soft = (many.cfg.y & kRtManySoft) != 0u;
    const RtManyReservoir own = rt_many_load(reservoirs.read(id));
    uint state = rt_many_seed(id, params.frame.y ^ 0x5bd1e995u);
    // The reservoirs joined: the pixel's own and its neighbours' (where each is and faces, and how many candidates it
    // stands for).
    float3 positions[9];
    float3 normals[9];
    uint counts[9];
    uint used = 1u;
    positions[0] = p.shade.position;
    normals[0] = p.shade.normal;
    counts[0] = own.count;
    int chosen = -1;
    uint chosenSeed = 0u;
    float chosenTarget = 0.0;
    float weights = 0.0;
    if (own.light >= 0 && own.weight > 0.0) {
        const float target =
            rt_scene_lum(rt_many_eval(sceneLight, lightAtlas, gridLights, gridTriangles, own.light, p.shade, own.seed, soft).value);
        const float w = target * own.weight * float(own.count);
        if (w > 0.0) {
            weights = w;
            chosen = own.light;
            chosenSeed = own.seed;
            chosenTarget = target;
        }
    }
    const uint neighbours = min(many.cfg.w, 8u);
    for (uint k = 0u; k < neighbours; ++k) {
        const float radius = many.reuse.x * sqrt(rt_scene_random(state));
        const float phi = 2.0 * kRtHitPi * rt_scene_random(state);
        const int2 q = int2(id) + int2(int(round(radius * cos(phi))), int(round(radius * sin(phi))));
        if (q.x < 0 || q.y < 0 || q.x >= int(width) || q.y >= int(height) || (q.x == int(id.x) && q.y == int(id.y))) continue;
        const RtManyPoint other = rt_many_point(params, prepass, albedo, material, uint2(q));
        if (!other.valid) continue;
        if (abs(dot(other.shade.position - p.shade.position, p.shade.normal)) > many.reuse.y * p.depth + 0.02) continue;
        if (dot(other.shade.normal, p.shade.normal) < many.reuse.z) continue;
        const RtManyReservoir theirs = rt_many_load(reservoirs.read(uint2(q)));
        if (theirs.count == 0u) continue;
        positions[used] = other.shade.position;
        normals[used] = other.shade.normal;
        counts[used] = theirs.count;
        ++used;
        if (theirs.light < 0 || !(theirs.weight > 0.0)) continue;
        const float target = rt_scene_lum(
            rt_many_eval(sceneLight, lightAtlas, gridLights, gridTriangles, theirs.light, p.shade, theirs.seed, soft).value);
        const float w = target * theirs.weight * float(theirs.count);
        if (!(w > 0.0)) continue;
        weights += w;
        if (rt_scene_random(state) * weights < w) {
            chosen = theirs.light;
            chosenSeed = theirs.seed;
            chosenTarget = target;
        }
    }
    int lights[2] = {-1, -1};
    uint seeds[2] = {0u, 0u};
    float scales[2] = {0.0, 0.0};
    if (chosen >= 0 && chosenTarget > 0.0) {
        uint could = 0u;  // the candidates of the pixels that could have kept this sample
        for (uint i = 0u; i < used; ++i) {
            // Whether a light reaches a surface at all is a matter of where it is and faces: the pixel's own material serves,
            // with a diffuse part so that no neighbour's metal or albedo hides it.
            RtShadeInput at = p.shade;
            at.position = positions[i];
            at.normal = normals[i];
            at.geomNormal = normals[i];
            at.view = normals[i];
            at.diffuse = float3(1.0, 1.0, 1.0);
            at.roughness = 1.0;
            at.ndv = 1.0;
            const float target =
                rt_scene_lum(rt_many_eval(sceneLight, lightAtlas, gridLights, gridTriangles, chosen, at, chosenSeed, soft).value);
            if (target > 0.0) could += counts[i];
        }
        if (could > 0u) {
            lights[0] = chosen;
            seeds[0] = chosenSeed;
            scales[0] = weights / (float(could) * chosenTarget);
        }
    }
    uint samples = 1u;
    if ((many.cfg.y & kRtManyTwoRays) != 0u) {
        samples = 2u;
        lights[1] = own.light;
        seeds[1] = own.seed;
        scales[1] = own.weight;
    }

#ifdef FA_RT_SURFACES
    FA_RT_RES_DECL
#else
    const device RtInstanceRecord* res = records;
#endif
    RtRayCone cone = rt_pixel_cone(params.rayOY.xyz, params.rayDY.xyz, p.depth, params.image.w);
    cone.spread = 0.0;
    const float3 origin = p.shade.position + p.shade.normal * (params.user0.x + params.user0.y * p.depth);
    float3 diffuse = float3(0.0, 0.0, 0.0);
    float3 specular = float3(0.0, 0.0, 0.0);
    float distance = -1.0;
    for (uint j = 0u; j < samples; ++j) {
        if (lights[j] < 0 || !(scales[j] > 0.0) || !isfinite(scales[j])) continue;
        RtShadeInput white = p.shade;
        white.diffuse = float3(1.0, 1.0, 1.0);
        RtShadeInput black = p.shade;
        black.diffuse = float3(0.0, 0.0, 0.0);
        const RtLightSample both =
            rt_many_eval(sceneLight, lightAtlas, gridLights, gridTriangles, lights[j], white, seeds[j], soft);
        const RtLightSample shine =
            rt_many_eval(sceneLight, lightAtlas, gridLights, gridTriangles, lights[j], black, seeds[j], soft);
        const float3 spread = max(both.value - shine.value, 0.0);
        if (!(rt_scene_lum(spread + shine.value) > 0.0)) continue;
        float3 seen = float3(1.0, 1.0, 1.0);
        if (both.shadow) {
            const float3 v = p.shade.position + both.dir * both.reach - origin;
            const float len = length(v);
            if (len > 1.0e-4)
                seen = rt_ray_visibility(tlas, res, hit, origin, v / len, len - min(params.user0.z, len * params.user0.w),
                                         cone.width);
        }
        diffuse += spread * seen * scales[j];
        specular += shine.value * seen * scales[j];
        if (distance < 0.0) distance = both.reach;
    }
    diffuse /= float(samples);
    specular /= float(samples) * max(p.shade.f0, float3(many.reuse.w));
    // The images are 16-bit floats (largest value 65504): a very bright light must not become an infinity when it is stored.
    diffuse = min(diffuse, float3(65000.0, 65000.0, 65000.0));
    specular = min(specular, float3(65000.0, 65000.0, 65000.0));
    if (!all(isfinite(diffuse))) diffuse = float3(0.0, 0.0, 0.0);
    if (!all(isfinite(specular))) specular = float3(0.0, 0.0, 0.0);
    out_img.write(float4(diffuse, 1.0), id);
    spec_img.write(float4(specular, distance), id);
}
