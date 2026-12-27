// The first kernel of rayTracing.localShadows "many" (M125, docs/design/ARCHITECTURE_RT_MANY_LIGHTS.md): each pixel draws
// candidates from the world light grid, keeps one by the light it would give unshadowed (a reservoir) and joins it with the
// reservoir the same point had last frame. No rays. Out, twice as wide as the screen: left the reservoir, right the surface
// it was made at (what the next frame checks before reusing it). rt_many_gather.metal is the Metal twin.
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
[[vk::binding(3, 0)]] Texture2D<float4> g_prepass : register(t1);
[[vk::binding(5, 0)]] Texture2D<float4> g_albedo : register(t3);
[[vk::binding(6, 0)]] Texture2D<float4> g_material : register(t4);
[[vk::binding(9, 0)]] Texture2D<float4> g_history : register(t5);
[[vk::binding(25, 0)]] Texture2D<float4> g_velocity : register(t15);

#include "rt_many.hlsli"

[[vk::binding(8, 0)]] ConstantBuffer<RtManyParams> g_many : register(b2);

[numthreads(8, 8, 1)]
void main(uint3 id : SV_DispatchThreadID) {
    const uint width = uint(g_params.image.x);
    if (id.x >= width || id.y >= uint(g_params.image.y)) return;
    const uint2 beside = uint2(id.x + width, id.y);
    const RtManyPoint p = rt_many_point(id.xy);
    if (!p.valid) {
        g_out[id.xy] = float4(0.0, 0.0, 0.0, 0.0);
        g_out[beside] = float4(0.0, 0.0, 0.0, 0.0);
        return;
    }
    g_out[beside] = float4(p.depth, rt_many_pack_normal(p.shade.normal), rt_many_pack_material(p.shade.roughness, p.metal, p.lum), 1.0);
    const RtGridParams grid = g_scene.grid;
    if (grid.lightCount == 0u) {
        g_out[id.xy] = float4(0.0, 0.0, 0.0, 0.0);
        return;
    }
    const bool soft = (g_many.cfg.y & kRtManySoft) != 0u;
    const bool lamps = (g_many.cfg.y & kRtManyEmitters) == 0u;
    uint state = rt_many_seed(id.xy, g_params.frame.y);
    RtGridFound found[RT_LIGHT_GRID_FOUND];
    const uint cells = rt_light_grid_cells(grid, g_gridCells, p.shade.position, found);
    int chosen = -1;
    uint chosenSeed = 0u;
    float chosenTarget = 0.0;
    float weights = 0.0;
    uint count = 0u;
    const uint candidates = clamp(g_many.cfg.x, 1u, 64u);
    for (uint k = 0u; k < candidates; ++k) {
        const float u = rt_scene_random(state);
        const RtGridPick pick = rt_light_grid_pick_found(g_gridEntries, found, cells, u, lamps);
        state = rt_scene_pcg(state);
        const uint seed = state >> 16u;
        ++count;
        if (pick.light < 0 || !(pick.pdf > 0.0)) continue;
        const RtLightSample l = rt_many_eval(pick.light, p.shade, seed, soft);
        const float target = rt_scene_lum(l.value);
        if (!(target > 0.0)) continue;
        const float w = target / pick.pdf;
        weights += w;
        if (rt_scene_random(state) * weights < w) {
            chosen = pick.light;
            chosenSeed = seed;
            chosenTarget = target;
        }
    }

    // The reservoir of the same surface in the last frame.
    const uint cap = g_many.cfg.z;
    if ((g_many.cfg.y & kRtManyHistory) != 0u) {
        const float4 world = float4(p.shade.position, 1.0);
        const float4 prevClip = float4(dot(g_many.prevViewProj0, world), dot(g_many.prevViewProj1, world), dot(g_many.prevViewProj2, world),
                                   dot(g_many.prevViewProj3, world));
        if (prevClip.w > 1.0e-6) {
            float2 uv = (prevClip.xy / prevClip.w) * float2(0.5, -0.5) + 0.5;
            if ((g_many.cfg.y & kRtManyVelocity) != 0u) {
                const float2 mv = g_velocity.Load(int3(id.xy, 0)).rg;
                if (abs(mv.x) < 512.0 && abs(mv.y) < 512.0) uv = (float2(id.xy) + 0.5) * g_params.image.zw + mv;
            }
            // The previous camera's view depth of the point: w for a perspective camera, this frame's for an orthographic one.
            const float expected = g_params.camera.w > 0.5 ? p.depth : prevClip.w;
            // The frame before may have had another size (user1.zw): the same uv, its pixels.
            const float2 lastSize = g_params.user1.zw;
            const float2 q = uv * lastSize - 0.5;
            const int2 base = int2(clamp(floor(q), -1.0e6, 1.0e6));
            const float2 f = q - floor(q);
            int2 best = int2(-1, -1);
            float bestWeight = -1.0;
            for (int i = 0; i < 4; ++i) {
                const int2 c = base + int2(i & 1, i >> 1);
                if (c.x < 0 || c.y < 0 || c.x >= int(lastSize.x) || c.y >= int(lastSize.y)) continue;
                const float4 was = g_history.Load(int3(c.x + int(lastSize.x), c.y, 0));
                if (was.a < 0.5) continue;
                if (abs(was.r - expected) > g_many.reuse.y * expected + 0.02) continue;
                if (dot(rt_many_unpack_normal(was.g), p.shade.normal) < g_many.reuse.z) continue;
                const float3 mat = rt_many_unpack_material(was.b);
                if (abs(mat.x - p.shade.roughness) > 0.15 || abs(mat.y - p.metal) > 0.25 || abs(mat.z - p.lum) > 0.25) continue;
                const float share = ((i & 1) != 0 ? f.x : 1.0 - f.x) * ((i >> 1) != 0 ? f.y : 1.0 - f.y);
                if (share > bestWeight) {
                    bestWeight = share;
                    best = c;
                }
            }
            if (best.x >= 0) {
                const RtManyReservoir was = rt_many_load(g_history.Load(int3(best, 0)));
                const uint before = min(was.count, cap);
                // Where its light is among this frame's: user1.x lights had an index then (0: none of them can be told,
                // the history is dropped), and user1.y says where the table to the new ones starts in the entries (< 0:
                // the lights are the same). A light that is gone weighs nothing and still counts its candidates, as any
                // sample that gives nothing now: without them its share would go to the others for many frames.
                int now = -1;
                if (g_params.user1.x > 0.0) {
                    count += before;
                    if (was.light >= 0 && was.light < int(g_params.user1.x))
                        now = g_params.user1.y < 0.0 ? was.light : int(g_gridEntries[uint(g_params.user1.y) + uint(was.light)].light);
                }
                if (now >= 0 && was.weight > 0.0) {
                    const RtLightSample l = rt_many_eval(now, p.shade, was.seed, soft);
                    const float target = rt_scene_lum(l.value);
                    const float w = target * was.weight * float(before);
                    if (w > 0.0) {
                        weights += w;
                        if (rt_scene_random(state) * weights < w) {
                            chosen = now;
                            chosenSeed = was.seed;
                            chosenTarget = target;
                        }
                    }
                }
            }
        }
    }
    float weight = 0.0;
    if (chosen >= 0 && chosenTarget > 0.0 && count > 0u) weight = weights / (float(count) * chosenTarget);
    if (!isfinite(weight)) weight = 0.0;
    g_out[id.xy] = rt_many_store(chosen, chosenSeed, min(count, cap), weight);
}
