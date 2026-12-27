// Metal twin of rt_many_gather.hlsl: the first kernel of rayTracing.localShadows "many" (M125, docs/design/ARCHITECTURE_RT_MANY_LIGHTS.md):
// each pixel draws candidates from the world light grid, keeps one by the light it would give unshadowed (a reservoir) and
// joins it with the reservoir the same point had last frame. No rays. Out, twice as wide as the screen: left the reservoir,
// right the surface it was made at (what the next frame checks before reusing it).
#include <metal_stdlib>
using namespace metal;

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

kernel void rt_many_gather(texture2d<float, access::write> out_img [[texture(0)]],
                           constant RtEffectParams& params [[buffer(1)]],
                           texture2d<float, access::read> prepass [[texture(1)]],
                           texture2d<float, access::read> albedo [[texture(2)]],
                           texture2d<float, access::read> material [[texture(3)]],
                           texture2d<float, access::read> history [[texture(4)]],
                           constant RtManyParams& many [[buffer(4)]],
                           texture2d<float, access::read> velocity [[texture(7)]],
                           constant RtSceneLightParams& sceneLight [[buffer(5)]],
                           const device RtGridLight* gridLights [[buffer(9)]],
                           const device RtGridTriangle* gridTriangles [[buffer(10)]],
                           const device RtGridCell* gridCells [[buffer(11)]],
                           const device RtGridEntry* gridEntries [[buffer(14)]],
                           texture2d<float, access::read> lightAtlas [[texture(5)]],
                           uint2 id [[thread_position_in_grid]]) {
    const uint width = uint(params.image.x);
    if (id.x >= width || id.y >= uint(params.image.y)) return;
    const uint2 beside = uint2(id.x + width, id.y);
    const RtManyPoint p = rt_many_point(params, prepass, albedo, material, id);
    if (!p.valid) {
        out_img.write(float4(0.0, 0.0, 0.0, 0.0), id);
        out_img.write(float4(0.0, 0.0, 0.0, 0.0), beside);
        return;
    }
    out_img.write(float4(p.depth, rt_many_pack_normal(p.shade.normal), rt_many_pack_material(p.shade.roughness, p.metal, p.lum), 1.0),
                  beside);
    const RtGridParams grid = sceneLight.grid;
    if (grid.lightCount == 0u) {
        out_img.write(float4(0.0, 0.0, 0.0, 0.0), id);
        return;
    }
    const bool soft = (many.cfg.y & kRtManySoft) != 0u;
    const bool lamps = (many.cfg.y & kRtManyEmitters) == 0u;
    uint state = rt_many_seed(id, params.frame.y);
    RtGridFound found[RT_LIGHT_GRID_FOUND];
    const uint cells = rt_light_grid_cells(grid, gridCells, p.shade.position, found);
    int chosen = -1;
    uint chosenSeed = 0u;
    float chosenTarget = 0.0;
    float weights = 0.0;
    uint count = 0u;
    const uint candidates = clamp(many.cfg.x, 1u, 64u);
    for (uint k = 0u; k < candidates; ++k) {
        const float u = rt_scene_random(state);
        const RtGridPick pick = rt_light_grid_pick_found(gridEntries, found, cells, u, lamps);
        state = rt_scene_pcg(state);
        const uint seed = state >> 16u;
        ++count;
        if (pick.light < 0 || !(pick.pdf > 0.0)) continue;
        const RtLightSample l = rt_many_eval(sceneLight, lightAtlas, gridLights, gridTriangles, pick.light, p.shade, seed, soft);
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
    const uint cap = many.cfg.z;
    if ((many.cfg.y & kRtManyHistory) != 0u) {
        const float4 world = float4(p.shade.position, 1.0);
        const float4 clip = float4(dot(many.prevViewProj0, world), dot(many.prevViewProj1, world), dot(many.prevViewProj2, world),
                                   dot(many.prevViewProj3, world));
        if (clip.w > 1.0e-6) {
            float2 uv = (clip.xy / clip.w) * float2(0.5, -0.5) + 0.5;
            if ((many.cfg.y & kRtManyVelocity) != 0u) {
                const float2 mv = velocity.read(id).rg;
                if (abs(mv.x) < 512.0 && abs(mv.y) < 512.0) uv = (float2(id) + 0.5) * params.image.zw + mv;
            }
            // The previous camera's view depth of the point: w for a perspective camera, this frame's for an orthographic one.
            const float expected = params.camera.w > 0.5 ? p.depth : clip.w;
            // The frame before may have had another size (user1.zw): the same uv, its pixels.
            const float2 lastSize = params.user1.zw;
            const float2 q = uv * lastSize - 0.5;
            const int2 base = int2(clamp(floor(q), -1.0e6, 1.0e6));
            const float2 f = q - floor(q);
            int2 best = int2(-1, -1);
            float bestWeight = -1.0;
            for (int i = 0; i < 4; ++i) {
                const int2 c = base + int2(i & 1, i >> 1);
                if (c.x < 0 || c.y < 0 || c.x >= int(lastSize.x) || c.y >= int(lastSize.y)) continue;
                const float4 was = history.read(uint2(uint(c.x) + uint(lastSize.x), uint(c.y)));
                if (was.a < 0.5) continue;
                if (abs(was.r - expected) > many.reuse.y * expected + 0.02) continue;
                if (dot(rt_many_unpack_normal(was.g), p.shade.normal) < many.reuse.z) continue;
                const float3 mat = rt_many_unpack_material(was.b);
                if (abs(mat.x - p.shade.roughness) > 0.15 || abs(mat.y - p.metal) > 0.25 || abs(mat.z - p.lum) > 0.25) continue;
                const float share = ((i & 1) != 0 ? f.x : 1.0 - f.x) * ((i >> 1) != 0 ? f.y : 1.0 - f.y);
                if (share > bestWeight) {
                    bestWeight = share;
                    best = c;
                }
            }
            if (best.x >= 0) {
                const RtManyReservoir was = rt_many_load(history.read(uint2(best)));
                const uint before = min(was.count, cap);
                // Where its light is among this frame's: user1.x lights had an index then (0: none of them can be told,
                // the history is dropped), and user1.y says where the table to the new ones starts in the entries (< 0:
                // the lights are the same). A light that is gone weighs nothing and still counts its candidates, as any
                // sample that gives nothing now: without them its share would go to the others for many frames.
                int now = -1;
                if (params.user1.x > 0.0) {
                    count += before;
                    if (was.light >= 0 && was.light < int(params.user1.x))
                        now = params.user1.y < 0.0 ? was.light : int(gridEntries[uint(params.user1.y) + uint(was.light)].light);
                }
                if (now >= 0 && was.weight > 0.0) {
                    const RtLightSample l =
                        rt_many_eval(sceneLight, lightAtlas, gridLights, gridTriangles, now, p.shade, was.seed, soft);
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
    out_img.write(rt_many_store(chosen, chosenSeed, min(count, cap), weight), id);
}
