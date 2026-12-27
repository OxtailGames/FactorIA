// The second kernel of rayTracing.localShadows "many" (M125, docs/design/ARCHITECTURE_RT_MANY_LIGHTS.md): each pixel joins
// its reservoir with a few neighbours' (the unbiased combination: only the candidates of pixels that could have chosen the
// kept sample count), casts one shadow ray to it (two with raysPerPixel 2: its own reservoir too) and writes the light
// without the surface's colour: the diffuse light (out) and the specular light over the surface's f0 (out2, a: the distance
// to the light). rt_many_shade.metal is the Metal twin.
#define FA_RT_TINT 1
#include "rt_hit.hlsli"
#include "rt_media.hlsli"

[[vk::binding(1, 0)]] [[vk::image_format("rgba16f")]] RWTexture2D<float4> g_out : register(u0);
[[vk::binding(26, 0)]] [[vk::image_format("rgba16f")]] RWTexture2D<float4> g_spec : register(u2);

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
[[vk::binding(3, 0)]] Texture2D<float4> g_prepass : register(t1);
[[vk::binding(5, 0)]] Texture2D<float4> g_albedo : register(t3);
[[vk::binding(6, 0)]] Texture2D<float4> g_material : register(t4);
[[vk::binding(9, 0)]] Texture2D<float4> g_reservoirs : register(t5);

#include "rt_many.hlsli"

[[vk::binding(8, 0)]] ConstantBuffer<RtManyParams> g_many : register(b2);

[numthreads(8, 8, 1)]
void main(uint3 id : SV_DispatchThreadID) {
    const uint width = uint(g_params.image.x);
    const uint height = uint(g_params.image.y);
    if (id.x >= width || id.y >= height) return;
    const RtManyPoint p = rt_many_point(id.xy);
    const uint lightCount = g_scene.grid.lightCount;
    if (!p.valid || lightCount == 0u) {
        g_out[id.xy] = float4(0.0, 0.0, 0.0, p.valid ? 1.0 : 0.0);
        g_spec[id.xy] = float4(0.0, 0.0, 0.0, -1.0);
        return;
    }
    const bool soft = (g_many.cfg.y & kRtManySoft) != 0u;
    const RtManyReservoir own = rt_many_load(g_reservoirs.Load(int3(id.xy, 0)));
    uint state = rt_many_seed(id.xy, g_params.frame.y ^ 0x5bd1e995u);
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
        const float target = rt_scene_lum(rt_many_eval(own.light, p.shade, own.seed, soft).value);
        const float w = target * own.weight * float(own.count);
        if (w > 0.0) {
            weights = w;
            chosen = own.light;
            chosenSeed = own.seed;
            chosenTarget = target;
        }
    }
    const uint neighbours = min(g_many.cfg.w, 8u);
    for (uint k = 0u; k < neighbours; ++k) {
        const float radius = g_many.reuse.x * sqrt(rt_scene_random(state));
        const float phi = 2.0 * kRtHitPi * rt_scene_random(state);
        const int2 q = int2(id.xy) + int2(int(round(radius * cos(phi))), int(round(radius * sin(phi))));
        if (q.x < 0 || q.y < 0 || q.x >= int(width) || q.y >= int(height) || (q.x == int(id.x) && q.y == int(id.y))) continue;
        const RtManyPoint other = rt_many_point(uint2(q));
        if (!other.valid) continue;
        if (abs(dot(other.shade.position - p.shade.position, p.shade.normal)) > g_many.reuse.y * p.depth + 0.02) continue;
        if (dot(other.shade.normal, p.shade.normal) < g_many.reuse.z) continue;
        const RtManyReservoir theirs = rt_many_load(g_reservoirs.Load(int3(q, 0)));
        if (theirs.count == 0u) continue;
        positions[used] = other.shade.position;
        normals[used] = other.shade.normal;
        counts[used] = theirs.count;
        ++used;
        if (theirs.light < 0 || !(theirs.weight > 0.0)) continue;
        const float target = rt_scene_lum(rt_many_eval(theirs.light, p.shade, theirs.seed, soft).value);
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
            const float target = rt_scene_lum(rt_many_eval(chosen, at, chosenSeed, soft).value);
            if (target > 0.0) could += counts[i];
        }
        if (could > 0u) {
            lights[0] = chosen;
            seeds[0] = chosenSeed;
            scales[0] = weights / (float(could) * chosenTarget);
        }
    }
    uint samples = 1u;
    if ((g_many.cfg.y & kRtManyTwoRays) != 0u) {
        samples = 2u;
        lights[1] = own.light;
        seeds[1] = own.seed;
        scales[1] = own.weight;
    }

    RtRayCone cone = rt_pixel_cone(g_params.rayOY.xyz, g_params.rayDY.xyz, p.depth, g_params.image.w);
    cone.spread = 0.0;
    const float3 origin = p.shade.position + p.shade.normal * (g_params.user0.x + g_params.user0.y * p.depth);
    float3 diffuse = float3(0.0, 0.0, 0.0);
    float3 specular = float3(0.0, 0.0, 0.0);
    float distance = -1.0;
    for (uint j = 0u; j < samples; ++j) {
        if (lights[j] < 0 || !(scales[j] > 0.0) || !isfinite(scales[j])) continue;
        RtShadeInput white = p.shade;
        white.diffuse = float3(1.0, 1.0, 1.0);
        RtShadeInput black = p.shade;
        black.diffuse = float3(0.0, 0.0, 0.0);
        const RtLightSample both = rt_many_eval(lights[j], white, seeds[j], soft);
        const RtLightSample shine = rt_many_eval(lights[j], black, seeds[j], soft);
        const float3 spread = max(both.value - shine.value, 0.0);
        if (!(rt_scene_lum(spread + shine.value) > 0.0)) continue;
        float3 seen = float3(1.0, 1.0, 1.0);
        if (both.shadow) {
            const float3 v = p.shade.position + both.dir * both.reach - origin;
            const float len = length(v);
            if (len > 1.0e-4)
                seen = rt_ray_visibility(origin, v / len, len - min(g_params.user0.z, len * g_params.user0.w), cone.width);
        }
        diffuse += spread * seen * scales[j];
        specular += shine.value * seen * scales[j];
        if (distance < 0.0) distance = both.reach;
    }
    diffuse /= float(samples);
    specular /= float(samples) * max(p.shade.f0, (float3)g_many.reuse.w);
    // The images are 16-bit floats (largest value 65504): a very bright light must not become an infinity when it is stored.
    diffuse = min(diffuse, float3(65000.0, 65000.0, 65000.0));
    specular = min(specular, float3(65000.0, 65000.0, 65000.0));
    if (!all(isfinite(diffuse))) diffuse = float3(0.0, 0.0, 0.0);
    if (!all(isfinite(specular))) specular = float3(0.0, 0.0, 0.0);
    g_out[id.xy] = float4(diffuse, 1.0);
    g_spec[id.xy] = float4(specular, distance);
}
