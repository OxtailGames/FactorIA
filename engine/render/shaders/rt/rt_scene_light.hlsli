// What lights a ray hit besides the sun (rt_scene_light.h): the lights of the world light grid, the sky entry of the probe
// atlas, the realtime GI probes as the next bounce and the fog along a ray. Only the `_full` kernels that shade hits have it
// (FA_RT_SCENE_LIGHT, which their wrapper defines): rt_hit.hlsli includes this file, after the ray queries it uses. The
// formulas of the lights are the raster's (light_loop.glsl, light_data.glsl). rt_scene_light.msli and
// rt_scene_light_fn.msli are the Metal twin: the same functions, the same numbers.
#ifndef FA_RT_SCENE_LIGHT_HLSLI
#define FA_RT_SCENE_LIGHT_HLSLI

#include "rt_light_grid.hlsli"
#include "rt_gi_grid.hlsli"

// RtSceneLightParams::cfg.y
static const uint kRtSceneSkyTile = 1u << 0;
static const uint kRtSceneAtlasRgba8 = 1u << 1;
static const uint kRtSceneLightAtlas = 1u << 2;
static const uint kRtSceneFog = 1u << 3;
static const uint kRtSceneFogLinear = 1u << 4;
static const uint kRtSceneFogOrtho = 1u << 5;
static const uint kRtSceneLights = 1u << 6;  // pathTracing.lights: the path tracer takes the grid's lights and emitters
// RtGridLight::flags (light_grid.h)
static const uint kRtGridCastsShadow = 1u << 0;
static const uint kRtGridCookie = 1u << 3;
static const uint kRtGridIes = 1u << 4;

// BEGIN RtSceneLightParams
struct RtSceneLightParams {
    RtGridParams grid;
    uint4 cfg;        // x: shadow rays per hit, y: kRtScene flags, z: the frame's seed, w: the sun's grid light + 1 (0: none)
    float4 sky;       // the sky's tile of the probe atlas: x, y its origin in texels, z its resolution, w the lightning's gain
    float4 camera;    // xyz: the camera in renderer space
    float4 forward;   // xyz: the camera's forward axis
    float4 fog;       // rgb: the fog's colour, w: its density
    float4 fogHeight;  // start, height density, height base, height falloff
    float4 fogLinear;  // x: start, y: end
    uint4 gi;         // x: the realtime GI grids
    float4 grid0[4];
    float4 grid1[4];
    float4 grid2[4];
    float4 grid3[4];
};
// END RtSceneLightParams
[[vk::binding(22, 0)]] ConstantBuffer<RtSceneLightParams> g_scene : register(b3);
[[vk::binding(16, 0)]] StructuredBuffer<RtGridLight> g_gridLights : register(t8);
[[vk::binding(17, 0)]] StructuredBuffer<RtGridTriangle> g_gridTriangles : register(t9);
[[vk::binding(18, 0)]] StructuredBuffer<RtGridCell> g_gridCells : register(t10);
[[vk::binding(19, 0)]] StructuredBuffer<RtGridEntry> g_gridEntries : register(t11);
[[vk::binding(20, 0)]] Texture2D<float4> g_lightAtlas : register(t12);
[[vk::binding(21, 0)]] Texture2D<float4> g_probeAtlas : register(t13);

// What the lights of a hit are evaluated against.
struct RtShadeInput {
    float3 position;
    float3 normal;
    float3 geomNormal;
    float3 view;
    float3 diffuse;
    float3 f0;
    float roughness;
    float ndv;
};

struct RtLightSample {
    float3 value;  // the light reflected toward the viewer, without the shadow
    float3 dir;    // from the hit toward the sample
    float reach;   // the shadow ray's length (before the offset)
    bool shadow;
};

uint rt_scene_pcg(uint v) {
    const uint s = v * 747796405u + 2891336453u;
    const uint w = ((s >> ((s >> 28u) + 4u)) ^ s) * 277803737u;
    return (w >> 22u) ^ w;
}

float rt_scene_random(inout uint state) {
    state = rt_scene_pcg(state);
    return float(state >> 8u) * (1.0 / 16777216.0);
}

// Bilinear, clamped, of the texel coordinate `px` (texel centres at + 0.5), as the raster's linear clamp sampler reads it.
float4 rt_atlas_sample(Texture2D<float4> atlas, float2 px) {
    const float2 q = px - 0.5;
    const float2 f = q - floor(q);
    uint width, height;
    atlas.GetDimensions(width, height);
    const int2 size = int2(int(width), int(height));
    const int2 i = int2(clamp(floor(q), -1.0e6, 1.0e6));
    const int2 a = clamp(i, int2(0, 0), size - 1);
    const int2 b = clamp(i + 1, int2(0, 0), size - 1);
    const float4 top = lerp(atlas.Load(int3(a, 0)), atlas.Load(int3(b.x, a.y, 0)), f.x);
    const float4 bottom = lerp(atlas.Load(int3(a.x, b.y, 0)), atlas.Load(int3(b, 0)), f.x);
    return lerp(top, bottom, f.y);
}

// ---- the sky ---------------------------------------------------------------------------------------------------------------------------

float2 rt_probe_oct(float3 d) {
    const float s = abs(d.x) + abs(d.y) + abs(d.z);
    const float3 p = d / max(s, 1.0e-12);
    float2 e = float2(p.x, p.z);
    if (p.y < 0.0) e = float2((1.0 - abs(p.z)) * (p.x < 0.0 ? -1.0 : 1.0), (1.0 - abs(p.x)) * (p.z < 0.0 ? -1.0 : 1.0));
    return e;
}

float3 rt_probe_level(float2 origin, float res, int lv, float2 e) {
    const float size = res / float(1 << lv);
    const float lx = lv == 0 ? 0.0 : res + 2.0;
    const float ly = lv == 0 ? 0.0 : res - res / float(1 << max(lv - 1, 0)) + 2.0 * float(lv - 1);
    const float2 px = origin + float2(lx, ly) + 1.0 + (e * 0.5 + 0.5) * size;
    return rt_atlas_sample(g_probeAtlas, px).rgb;
}

// The sky toward `d` as a surface of this roughness reflects it (fa_probe_radiance of the sky's entry).
float3 rt_scene_sky(float3 d, float rough) {
    const float res = g_scene.sky.z;
    const float levels = res > 64.5 ? 5.0 : (res > 32.5 ? 4.0 : 3.0);
    const float f = clamp(rough, 0.0, 1.0) * (levels - 1.0);
    const int k = int(min(floor(f), levels - 2.0));
    const float t = f - float(k);
    const float2 e = rt_probe_oct(d);
    float3 c = rt_probe_level(g_scene.sky.xy, res, k, e);
    if (t >= 0.002) c = lerp(c, rt_probe_level(g_scene.sky.xy, res, k + 1, e), t);
    return c * g_scene.sky.w;
}

float3 rt_scene_sh_coef(int k) {
    float3 v = g_probeAtlas.Load(int3(int2(g_scene.sky.xy) + int2(k, int(g_scene.sky.z) + 2), 0)).rgb;
    if ((g_scene.cfg.y & kRtSceneAtlasRgba8) != 0u) v = (v * 255.0 - 128.0) * (4.0 / 127.0);
    return v;
}

// The sky's light on a surface of normal `n`, what the raster's ambient is under a sky with an entry (fa_sh_eval).
float3 rt_scene_sky_ambient(float3 n) {
    float3 r = rt_scene_sh_coef(0) * 0.282094792;
    r += rt_scene_sh_coef(1) * (0.325735008 * n.y) + rt_scene_sh_coef(2) * (0.325735008 * n.z) +
         rt_scene_sh_coef(3) * (0.325735008 * n.x);
    r += rt_scene_sh_coef(4) * (0.273137108 * n.x * n.y) + rt_scene_sh_coef(5) * (0.273137108 * n.y * n.z) +
         rt_scene_sh_coef(6) * (0.078847891 * (3.0 * n.z * n.z - 1.0));
    r += rt_scene_sh_coef(7) * (0.273137108 * n.x * n.z) + rt_scene_sh_coef(8) * (0.136568554 * (n.x * n.x - n.y * n.y));
    return max(r, 0.0) * g_scene.sky.w;
}

// ---- the next bounce -------------------------------------------------------------------------------------------------------------------

// The ambient light of a hit: the realtime GI probes where they cover the point, `ambient` elsewhere.
float3 rt_scene_probes(float3 p, float3 n, float3 ambient) {
    const uint grids = min(g_scene.gi.x, 4u);
    float left = 1.0;
    float3 light = float3(0.0, 0.0, 0.0);
    for (uint k = 0u; k < grids && left > 0.001; ++k) {
        float cover;
        const float3 l = gi_grid_light(g_probeAtlas, g_scene.grid0[k], g_scene.grid1[k], g_scene.grid2[k], g_scene.grid3[k], p, n, cover);
        const float share = cover * left;
        light += l * g_scene.grid2[k].w * share;  // the grid's intensity
        left -= share;
    }
    return light + ambient * max(left, 0.0);
}

// ---- the lights ------------------------------------------------------------------------------------------------------------------------

// (diffuse + specular) * ndl, the lit pass' GGX (the diffuse not over pi, as the engine's lights count it).
float3 rt_scene_brdf(RtShadeInput s, float3 l, float roughness) {
    const float ndl = dot(s.normal, l);
    if (!(ndl > 0.0) || !(dot(s.geomNormal, l) > 0.0)) return float3(0.0, 0.0, 0.0);
    const float alpha = roughness * roughness;
    const float a2 = alpha * alpha;
    const float3 h = normalize(l + s.view);
    const float ndh = saturate(dot(s.normal, h));
    const float vdh = saturate(dot(s.view, h));
    const float dd = ndh * ndh * (a2 - 1.0) + 1.0;
    const float d = a2 / (kRtHitPi * dd * dd);
    const float vis = 0.5 / (ndl * sqrt(s.ndv * s.ndv * (1.0 - a2) + a2) + s.ndv * sqrt(ndl * ndl * (1.0 - a2) + a2));
    const float3 f = s.f0 + (1.0 - s.f0) * pow(1.0 - vdh, 5.0);
    return (s.diffuse + d * vis * f) * ndl;
}

float2 rt_tile_origin(uint packed) { return float2(float(packed & 0xffffu), float(packed >> 16)); }

float3 rt_cookie(float2 origin, float2 uv) { return rt_atlas_sample(g_lightAtlas, origin + 1.0 + clamp(uv, 0.0, 1.0) * 254.0).rgb; }

float rt_ies(float2 origin, float3 d, float3 axis, float3 right, float3 up) {
    const float v = acos(clamp(dot(d, axis), -1.0, 1.0)) * 0.3183098862;
    const float px = dot(d, right);
    const float py = dot(d, up);
    float h = (px * px + py * py > 1.0e-10) ? atan2(py, px) * 0.1591549431 : 0.0;
    h -= floor(h);
    return rt_atlas_sample(g_lightAtlas, origin + float2(1.0 + h * 64.0, 1.0 + v * 32.0)).r;
}

// A point light's cookie: six face tiles (3 x 2 of 256 texels), the faces and axes of the shadow's cube.
float3 rt_cube_cookie(float2 origin, float3 p) {
    const float3 a = abs(p);
    const int f = (a.x >= a.y && a.x >= a.z) ? (p.x > 0.0 ? 0 : 1) : (a.y >= a.z ? (p.y > 0.0 ? 2 : 3) : (p.z > 0.0 ? 4 : 5));
    float3 fwd = float3(0.0, 0.0, 0.0);
    float3 up = float3(0.0, 1.0, 0.0);
    if (f < 2) {
        fwd.x = f == 0 ? 1.0 : -1.0;
    } else if (f < 4) {
        fwd.y = f == 2 ? 1.0 : -1.0;
        up = float3(0.0, 0.0, f == 2 ? 1.0 : -1.0);
    } else {
        fwd.z = f == 4 ? 1.0 : -1.0;
    }
    const float w = max(dot(p, fwd), 1.0e-4);
    const float2 st = float2(dot(p, cross(fwd, up)), dot(p, up)) / w;
    const float2 face = float2(float(f % 3), float(f / 3)) * 256.0;
    return rt_cookie(origin + face, float2(0.5 + 0.5 * st.x, 0.5 - 0.5 * st.y));
}

// The cookie of a directional light (the sun's too): a picture tiled over the world along the light.
float3 rt_scene_directional_cookie(RtGridLight light, float3 p) {
    if ((light.flags & kRtGridCookie) == 0u || (g_scene.cfg.y & kRtSceneLightAtlas) == 0u) return float3(1.0, 1.0, 1.0);
    float2 uv = float2(dot(p, light.axisU.xyz) * light.axisU.w, -dot(p, light.axisV.xyz) * light.axisV.w) + 0.5;
    uv -= floor(uv);
    return rt_cookie(rt_tile_origin(light.first), uv);
}

// One light at the hit, `u` the point of an area light's surface. Emitters give nothing here: the path tracer samples them apart.
RtLightSample rt_scene_light_eval(RtGridLight light, RtShadeInput s, float2 u) {
    RtLightSample result;
    result.value = float3(0.0, 0.0, 0.0);
    result.dir = float3(0.0, 1.0, 0.0);
    result.reach = 0.0;
    result.shadow = (light.flags & kRtGridCastsShadow) != 0u;
    const uint type = uint(light.colorType.w + 0.5);
    const float3 color = light.colorType.xyz;
    if (type == 0u) {  // directional
        result.dir = -light.dirCos.xyz;
        result.reach = 10000.0;
        result.value = rt_scene_brdf(s, result.dir, s.roughness) * color * rt_scene_directional_cookie(light, s.position);
        return result;
    }
    if (type > 3u) return result;
    const float3 toLight = light.posRange.xyz - s.position;
    const float centre = length(toLight);
    const float range = max(light.posRange.w, 1.0e-3);
    if (type == 3u) {  // an area light: a point of its surface
        const float3 axis = light.dirCos.xyz;
        const bool tube = light.shape > 1.5;
        if (!tube && dot(axis, toLight) >= 0.0) return result;  // a rectangle and a disc shine from their front only
        const float reach = max(centre - light.extent, 0.0);
        const float x = clamp(1.0 - (reach / range) * (reach / range), 0.0, 1.0);
        if (!(x > 0.0)) return result;
        const float3 right = light.axisU.xyz;
        float3 up = light.axisV.xyz;
        const float hx = light.axisU.w;
        const float hy = light.axisV.w;
        if (tube) {  // the thickness runs across the axis and the line of sight
            const float3 perp = cross(right, -toLight);
            const float len2 = dot(perp, perp);
            if (len2 > 1.0e-10) up = perp * rsqrt(len2);
        }
        float3 q = light.posRange.xyz;
        float area = 4.0 * hx * hy;
        if (light.shape > 0.5 && !tube) {
            const float r = sqrt(u.x) * hx;
            const float phi = 2.0 * kRtHitPi * u.y;
            q += right * (r * cos(phi)) + up * (r * sin(phi));
            area = kRtHitPi * hx * hx;
        } else {
            q += right * ((2.0 * u.x - 1.0) * hx) + up * ((2.0 * u.y - 1.0) * hy);
        }
        const float3 to = q - s.position;
        const float dist2 = dot(to, to);
        if (!(dist2 > 1.0e-12)) return result;
        const float dist = sqrt(dist2);
        result.dir = to / dist;
        result.reach = dist;
        const float3 normal = tube ? normalize(cross(right, up)) : axis;
        const float cosE = abs(dot(normal, result.dir));
        // The raster's integral (fa_area_shade) as an average over the surface; a point almost on the emitter is held off it.
        const float scale = centre * centre + area / kRtHitPi;
        result.value = rt_scene_brdf(s, result.dir, max(s.roughness, 0.1)) * color * (x * x * scale * cosE / max(dist2, max(area * 0.01, 1.0e-4)));
        return result;
    }
    if (!(centre > 1.0e-4)) return result;
    result.dir = toLight / centre;
    result.reach = centre;
    const float x = clamp(1.0 - (centre / range) * (centre / range), 0.0, 1.0);
    float atten = x * x;
    if (type == 2u) {
        const float cosOuter = light.dirCos.w;
        const float cosInner = light.cosInner > 1.5 ? lerp(cosOuter, 1.0, 0.25) : light.cosInner;
        atten *= smoothstep(cosOuter, cosInner, dot(-result.dir, light.dirCos.xyz));
    }
    if (!(atten > 0.0)) return result;
    float3 tint = float3(1.0, 1.0, 1.0);
    if ((g_scene.cfg.y & kRtSceneLightAtlas) != 0u) {
        const float3 rel = -toLight;
        const float3 right = light.axisU.xyz;
        const float3 up = light.axisV.xyz;
        if ((light.flags & kRtGridCookie) != 0u) {
            if (type == 1u) {
                const float3 p = float3(dot(rel, right), dot(rel, up), dot(rel, cross(right, up)));
                tint = rt_cube_cookie(rt_tile_origin(light.first), p);
            } else {
                const float c = light.dirCos.w;
                const float tanOuter = sqrt(max(1.0 - c * c, 0.0)) / max(c, 1.0e-3);
                const float k = 0.5 / max(dot(rel, light.dirCos.xyz) * tanOuter, 1.0e-4);
                tint = rt_cookie(rt_tile_origin(light.first), float2(0.5 + dot(rel, right) * k, 0.5 - dot(rel, up) * k));
            }
        }
        if ((light.flags & kRtGridIes) != 0u)
            atten *= rt_ies(rt_tile_origin(light.count), -result.dir, light.dirCos.xyz, right, up);
    }
    result.value = rt_scene_brdf(s, result.dir, s.roughness) * color * tint * atten;
    return result;
}

float rt_scene_lum(float3 c) { return dot(c, float3(0.2126, 0.7152, 0.0722)); }

// Whether the sample's shadow ray reaches it (any hit ends the search, as rt_sun_visibility).
float rt_scene_visible(RtShadeInput s, RtLightSample light, float hitT, float width) {
    if (!light.shadow) return 1.0;
    const float offset = g_hit.limits.x + g_hit.limits.y * hitT;
    const float reach = light.reach - 2.0 * offset;
    if (!(reach > 0.0)) return 1.0;
    RayDesc ray;
    ray.Origin = s.position + s.geomNormal * offset;
    ray.TMin = 0.0;
    ray.Direction = light.dir;
    ray.TMax = reach;
    RayQuery<RAY_FLAG_ACCEPT_FIRST_HIT_AND_END_SEARCH> q;
    q.TraceRayInline(g_tlas, RAY_FLAG_NONE, kRtMaskCastsShadow, ray);
    RtRayCone cone;
    cone.width = width;
    cone.spread = 0.0;
    RT_ALPHA_PROCEED(q, ray.Direction, cone);
    return q.CommittedStatus() == COMMITTED_TRIANGLE_HIT ? 0.0 : 1.0;
}

// The light of the grid's lights and the directional ones besides the sun at a hit. With no more lights on the point than
// shadow rays, every one is taken; else each ray takes one, chosen by what it would give there (resampled among 4 of the grid's
// picks and the directional ones), which averages to the sum of all of them. The grid's emitters are not lights here (a
// surface's glow reaches a hit through the path tracer alone): neither counted nor evaluated. `found[0..cells)`: the cells of
// the hit (rt_light_grid_cells).
float3 rt_scene_direct_found(RtShadeInput s, float hitT, float width, RtGridFound found[RT_LIGHT_GRID_FOUND], uint cells,
                             inout uint state) {
    const uint directional = min(g_scene.grid.directionalCount, 8u);
    const uint sun = g_scene.cfg.w;  // the sun's index + 1: it has its own term
    const uint others = directional - ((sun > 0u && sun <= directional) ? 1u : 0u);
    uint total = 0u;
    uint emitters = 0u;
    for (uint c = 0u; c < cells; ++c) {
        total += found[c].total;
        emitters += found[c].emitters;
    }
    const uint lamps = total - min(emitters, total);
    if (lamps == 0u && others == 0u) return float3(0.0, 0.0, 0.0);
    const uint rays = clamp(g_scene.cfg.x, 1u, 4u);
    float3 sum = float3(0.0, 0.0, 0.0);
    if (lamps + others <= rays) {
        for (uint d = 0u; d < directional + total; ++d) {
            uint index = d;
            if (d < directional) {
                if (d + 1u == sun) continue;
            } else {
                uint k = d - directional;
                uint c = 0u;
                while (c + 1u < cells && k >= found[c].total) {
                    k -= found[c].total;
                    ++c;
                }
                index = g_gridEntries[found[c].first + k].light;
                if (uint(g_gridLights[index].colorType.w) == 4u) continue;  // before its random numbers are drawn
            }
            const float u1 = rt_scene_random(state);
            const float u2 = rt_scene_random(state);
            const RtLightSample l = rt_scene_light_eval(g_gridLights[index], s, float2(u1, u2));
            if (rt_scene_lum(l.value) > 0.0) sum += l.value * rt_scene_visible(s, l, hitT, width);
        }
        return sum;
    }
    for (uint r = 0u; r < rays; ++r) {
        RtLightSample chosen;
        chosen.value = float3(0.0, 0.0, 0.0);
        chosen.dir = float3(0.0, 1.0, 0.0);
        chosen.reach = 0.0;
        chosen.shadow = false;
        float chosenTarget = 0.0;
        float weights = 0.0;
        for (uint k = 0u; k < 4u + directional; ++k) {
            uint index;
            float share;
            if (k < 4u) {
                if (lamps == 0u) continue;
                const RtGridPick pick = rt_light_grid_pick_found(g_gridEntries, found, cells, rt_scene_random(state));
                if (pick.light < 0 || !(pick.pdf > 0.0)) continue;
                index = uint(pick.light);
                share = 0.25 / pick.pdf;
            } else {
                index = k - 4u;
                if (index + 1u == sun) continue;
                share = 1.0;
            }
            const float u1 = rt_scene_random(state);
            const float u2 = rt_scene_random(state);
            const RtLightSample l = rt_scene_light_eval(g_gridLights[index], s, float2(u1, u2));
            const float target = rt_scene_lum(l.value);
            if (!(target > 0.0)) continue;
            const float w = target * share;
            weights += w;
            if (rt_scene_random(state) * weights < w) {
                chosen = l;
                chosenTarget = target;
            }
        }
        if (chosenTarget > 0.0) sum += chosen.value * (weights / chosenTarget * rt_scene_visible(s, chosen, hitT, width));
    }
    return sum / float(rays);
}

float3 rt_scene_direct(RtShadeInput s, float hitT, float width, inout uint state) {
    RtGridFound found[RT_LIGHT_GRID_FOUND];
    const uint cells = rt_light_grid_cells(g_scene.grid, g_gridCells, s.position, found);
    return rt_scene_direct_found(s, hitT, width, found, cells, state);
}

// ---- the fog ---------------------------------------------------------------------------------------------------------------------------

// The camera's distance to a point as the raster's fog counts it.
float rt_scene_fog_distance(float3 p) {
    const float3 rel = p - g_scene.camera.xyz;
    return (g_scene.cfg.y & kRtSceneFogOrtho) != 0u ? dot(rel, g_scene.forward.xyz) : length(rel);
}

// What crosses the fog of the segment from p0 to p1, whose distances along the path from the camera are d0 and d1: the raster's
// distance and height fog, so that a straight path from the camera has its value.
float rt_scene_fog_transmit(float3 p0, float3 p1, float d0, float d1) {
    if ((g_scene.cfg.y & kRtSceneFog) == 0u) return 1.0;
    if ((g_scene.cfg.y & kRtSceneFogLinear) != 0u) {
        const float span = max(g_scene.fogLinear.y - g_scene.fogLinear.x, 1.0e-4);
        const float a = 1.0 - clamp((d0 - g_scene.fogLinear.x) / span, 0.0, 1.0);
        const float b = 1.0 - clamp((d1 - g_scene.fogLinear.x) / span, 0.0, 1.0);
        return a > 1.0e-6 ? b / a : 1.0;
    }
    const float start = g_scene.fogHeight.x;
    const float len0 = max(d0 - start, 0.0);
    const float len1 = max(d1 - start, 0.0);
    const float len = len1 - len0;
    if (!(len > 0.0)) return 1.0;
    const float density = g_scene.fog.w;
    float tau = (density * len1) * (density * len1) - (density * len0) * (density * len0);
    const float heightDensity = g_scene.fogHeight.y;
    if (heightDensity > 0.0) {
        const float ya = lerp(p0.y, p1.y, saturate((start - d0) / max(d1 - d0, 1.0e-6)));
        const float dy = p1.y - ya;
        const float base = g_scene.fogHeight.z;
        const float falloff = g_scene.fogHeight.w;
        const float ka = ya - base;
        const float kb = p1.y - base;
        const bool flatA = ka <= 0.0 || falloff < 1.0e-4;
        const bool flatB = kb <= 0.0 || falloff < 1.0e-4;
        const float ha = flatA ? heightDensity : heightDensity * exp(-min(falloff * ka, 80.0));
        const float ia = flatA ? heightDensity * ka : heightDensity * (1.0 - exp(-min(falloff * ka, 80.0))) / falloff;
        const float ib = flatB ? heightDensity * kb : heightDensity * (1.0 - exp(-min(falloff * kb, 80.0))) / falloff;
        const float average = abs(dy) < 1.0e-3 ? ha : (ib - ia) / dy;
        tau += len * max(average, 0.0);
    }
    return exp(-clamp(tau, 0.0, 80.0));
}

// `color` seen through the fog of that segment.
float3 rt_scene_fogged(float3 color, float3 p0, float3 p1, float d0, float d1) {
    return lerp(g_scene.fog.rgb, color, rt_scene_fog_transmit(p0, p1, d0, d1));
}

#endif
