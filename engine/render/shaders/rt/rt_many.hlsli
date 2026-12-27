// What the three reservoir kernels of rayTracing.localShadows "many" share (rt_many_gather, rt_many_shade, rt_many_pack;
// M125, docs/design/ARCHITECTURE_RT_MANY_LIGHTS.md): the surface of a pixel, the reservoir and surface texels, and one light
// of the grid evaluated from the seed a reservoir keeps. The kernel declares RtEffectParams (g_params), g_prepass, g_albedo
// and g_material before it includes this file. rt_many.msli is the Metal twin.
#ifndef FA_RT_MANY_HLSLI
#define FA_RT_MANY_HLSLI

#ifndef FA_RT_HIT_HLSLI
static const float kRtHitPi = 3.14159265358979;
#endif
#define FA_RT_LIGHT_EVAL_ONLY 1
#include "rt_scene_light.hlsli"

// BEGIN RtManyParams
struct RtManyParams {
    float4 prevViewProj0;  // the rows of the previous frame's unjittered view-projection (renderer space)
    float4 prevViewProj1;
    float4 prevViewProj2;
    float4 prevViewProj3;
    uint4 cfg;     // x: candidates, y: kRtMany flags, z: the most a reservoir's count M is, w: neighbours
    float4 reuse;  // x: the neighbours' radius in pixels, y: depth tolerance, z: least cosine of normals, w: the specular floor
};
// END RtManyParams

// RtManyParams::cfg.y
static const uint kRtManyEmitters = 1u << 0;  // emissive meshes are lights too
static const uint kRtManyHistory = 1u << 1;   // the history image is last frame's
static const uint kRtManyVelocity = 1u << 2;  // the velocity image is this frame's
static const uint kRtManySoft = 1u << 3;      // shadows "soft": rays to points of an area light
static const uint kRtManyTwoRays = 1u << 4;   // raysPerPixel 2 or more
// RtGridLight::flags (light_grid.h)
static const uint kRtGridBaked = 1u << 1;
static const uint kRtGridTwoSided = 1u << 2;
static const float kRtManyWhite = 16777215.0;

struct RtManyPoint {
    RtShadeInput shade;  // diffuse and f0 of the surface; geomNormal = normal
    float depth;         // linear view depth
    float metal;
    float lum;  // of the albedo
    bool valid;
};

float3 rt_many_oct_view(float2 e) {
    float3 n = float3(e, 1.0 - abs(e.x) - abs(e.y));
    if (n.z < 0.0) n.xy = (1.0 - abs(n.yx)) * float2(n.x >= 0.0 ? 1.0 : -1.0, n.y >= 0.0 ? 1.0 : -1.0);
    return normalize(n);
}

// The surface the camera sees at `id` (the prepass and the G-buffer).
RtManyPoint rt_many_point(uint2 id) {
    RtManyPoint p;
    p.shade.position = float3(0.0, 0.0, 0.0);
    p.shade.normal = float3(0.0, 1.0, 0.0);
    p.shade.geomNormal = float3(0.0, 1.0, 0.0);
    p.shade.view = float3(0.0, 1.0, 0.0);
    p.shade.diffuse = float3(0.0, 0.0, 0.0);
    p.shade.f0 = float3(0.04, 0.04, 0.04);
    p.shade.roughness = 1.0;
    p.shade.ndv = 1.0;
    p.depth = 0.0;
    p.metal = 0.0;
    p.lum = 0.0;
    p.valid = false;
    const float4 pre = g_prepass.Load(int3(id, 0));
    if (pre.a < 0.5 || !(pre.r > 0.0)) return p;
    const float depth = pre.r;
    const float2 ndc = float2((float(id.x) + 0.5) * g_params.image.z * 2.0 - 1.0, 1.0 - (float(id.y) + 0.5) * g_params.image.w * 2.0);
    const float3 pos = g_params.rayO0.xyz + ndc.x * g_params.rayOX.xyz + ndc.y * g_params.rayOY.xyz +
                       (g_params.rayD0.xyz + ndc.x * g_params.rayDX.xyz + ndc.y * g_params.rayDY.xyz) * depth;
    const float3 nv = rt_many_oct_view(pre.gb);
    const float3 n = normalize(g_params.viewRight.xyz * nv.x + g_params.viewUp.xyz * nv.y + g_params.viewBack.xyz * nv.z);
    const float4 base = g_albedo.Load(int3(id, 0));
    const float4 mat = g_material.Load(int3(id, 0));
    float3 color = float3(0.5, 0.5, 0.5);
    float rough = 0.5;
    float metal = 0.0;
    if (base.a > 0.5 && mat.a > 0.5) {
        color = base.rgb;
        rough = clamp(mat.r, 0.05, 1.0);
        metal = saturate(mat.g);
    }
    p.shade.position = pos;
    p.shade.normal = n;
    p.shade.geomNormal = n;
    p.shade.view = g_params.camera.w > 0.5 ? g_params.viewBack.xyz : normalize(g_params.camera.xyz - pos);
    p.shade.diffuse = color * (1.0 - metal);
    p.shade.f0 = lerp(float3(0.04, 0.04, 0.04), color, metal);
    p.shade.roughness = rough;
    p.shade.ndv = max(dot(n, p.shade.view), 1.0e-4);
    p.depth = depth;
    p.metal = metal;
    p.lum = dot(color, float3(0.2126, 0.7152, 0.0722));
    p.valid = true;
    return p;
}

// ---- the surface texel of the history: 12 + 12 bits of the octahedral world normal; roughness, metalness and albedo 8 bits each
float rt_many_pack_normal(float3 n) {
    const float3 q = n / max(abs(n.x) + abs(n.y) + abs(n.z), 1.0e-12);
    float2 e = q.xy;
    if (q.z < 0.0) e = (1.0 - abs(q.yx)) * float2(q.x >= 0.0 ? 1.0 : -1.0, q.y >= 0.0 ? 1.0 : -1.0);
    const uint2 b = uint2(clamp(e * 0.5 + 0.5, 0.0, 1.0) * 4095.0 + 0.5);
    return float(b.x + b.y * 4096u);
}

float3 rt_many_unpack_normal(float v) {
    const uint b = uint(v);
    return rt_many_oct_view(float2(float(b & 4095u), float(b >> 12u)) * (2.0 / 4095.0) - 1.0);
}

float rt_many_pack_material(float rough, float metal, float lum) {
    const uint r = uint(saturate(rough) * 255.0 + 0.5);
    const uint m = uint(saturate(metal) * 255.0 + 0.5);
    const uint l = uint(saturate(lum) * 255.0 + 0.5);
    return float(r + m * 256u + l * 65536u);
}

float3 rt_many_unpack_material(float v) {
    const uint b = uint(v);
    return float3(float(b & 255u), float((b >> 8u) & 255u), float(b >> 16u)) * (1.0 / 255.0);
}

// ---- the reservoir texel: x the light's index + 1 (0: none), y its seed (16 bits) + 65536 * M, z the weight W, w its id
struct RtManyReservoir {
    int light;
    uint seed;
    uint count;  // M: how many candidates it stands for
    float weight;
    uint id;
};

float4 rt_many_store(int light, uint seed, uint count, float weight, uint id) {
    return float4(float(light + 1), float((seed & 0xffffu) + min(count, 255u) * 65536u), weight, float(id & 0xffffffu));
}

RtManyReservoir rt_many_load(float4 t) {
    RtManyReservoir r;
    const uint y = uint(max(t.y, 0.0));
    r.light = int(max(t.x, 0.0) + 0.5) - 1;
    r.seed = y & 0xffffu;
    r.count = y >> 16u;
    r.weight = isfinite(t.z) && t.z > 0.0 ? t.z : 0.0;
    r.id = uint(max(t.w, 0.0));
    return r;
}

// Where the light a reservoir of an earlier frame chose is now: lights added or removed before it move it a few places.
// -1 when it is gone.
int rt_many_find(uint count, int index, uint id) {
    for (uint k = 0u; k < 9u; ++k) {
        const int off = (k & 1u) != 0u ? -int((k + 1u) / 2u) : int(k / 2u);
        const int i = index + off;
        if (i >= 0 && uint(i) < count && (g_gridLights[i].id & 0xffffffu) == id) return i;
    }
    return -1;
}

uint rt_many_seed(uint2 id, uint frame) { return rt_scene_pcg(id.x ^ rt_scene_pcg(id.y ^ rt_scene_pcg(frame))); }

// The point of a light's surface a seed stands for.
float2 rt_many_uv(uint seed) {
    const uint a = rt_scene_pcg(seed + 1u);
    const uint b = rt_scene_pcg(a);
    return float2(float(a >> 8u), float(b >> 8u)) * (1.0 / 16777216.0);
}

// A point of an emissive mesh: the triangle by its share of the area, the light it sends per unit of that point's density.
RtLightSample rt_many_emitter(RtGridLight light, RtShadeInput s, float2 u) {
    RtLightSample result;
    result.value = float3(0.0, 0.0, 0.0);
    result.dir = float3(0.0, 1.0, 0.0);
    result.reach = 0.0;
    result.shadow = true;
    if (light.count == 0u) return result;
    uint lo = light.first;
    uint hi = light.first + light.count - 1u;
    while (lo < hi) {
        const uint mid = lo + (hi - lo) / 2u;
        if (g_gridTriangles[mid].e1Cdf.w > u.x)
            hi = mid;
        else
            lo = mid + 1u;
    }
    const RtGridTriangle t = g_gridTriangles[lo];
    const float before = lo > light.first ? g_gridTriangles[lo - 1u].e1Cdf.w : 0.0;
    const float share = t.e1Cdf.w - before;
    if (!(share > 0.0)) return result;
    const float su = sqrt(clamp((u.x - before) / share, 0.0, 0.99999994));
    const float3 q = t.v0Area.xyz + t.e1Cdf.xyz * (su * (1.0 - u.y)) + t.e2.xyz * (su * u.y);
    const float3 across = cross(t.e1Cdf.xyz, t.e2.xyz);
    const float twice = length(across);
    if (!(twice > 0.0)) return result;
    const float3 to = q - s.position;
    const float d2 = dot(to, to);
    if (!(d2 > 1.0e-8)) return result;
    const float dist = sqrt(d2);
    const float3 l = to / dist;
    float cosl = -dot(across / twice, l);
    if ((light.flags & kRtGridTwoSided) != 0u) cosl = abs(cosl);
    if (!(cosl > 1.0e-4)) return result;
    RtShadeInput lambert = s;
    lambert.diffuse = s.diffuse / kRtHitPi;
    result.value = rt_scene_brdf(lambert, l, max(s.roughness, 0.1)) * light.colorType.rgb *
                   (cosl / max(d2, 0.0025) * (0.5 * twice / share));
    result.dir = l;
    result.reach = dist;
    return result;
}

// What light `index` of the grid gives the surface at the point of it that `seed` stands for, without its shadow. Nothing
// from a directional or a baked light (the lit pass has those). Without `soft` the ray toward an area light goes to its
// centre (a hard shadow); what the light gives is the same.
RtLightSample rt_many_eval(int index, RtShadeInput s, uint seed, bool soft) {
    RtLightSample result;
    result.value = float3(0.0, 0.0, 0.0);
    result.dir = float3(0.0, 1.0, 0.0);
    result.reach = 0.0;
    result.shadow = false;
    if (index < 0 || uint(index) >= g_scene.grid.lightCount) return result;
    const RtGridLight light = g_gridLights[index];
    const uint type = uint(light.colorType.w + 0.5);
    if ((light.flags & kRtGridBaked) != 0u || type == 0u || type > 4u) return result;
    const float2 u = rt_many_uv(seed);
    if (type == 4u) return rt_many_emitter(light, s, u);
    result = rt_scene_light_eval(light, s, u);
    if (type == 3u && !soft && result.reach > 0.0) {
        const float3 to = light.posRange.xyz - s.position;
        const float dist = length(to);
        if (dist > 1.0e-4) {
            result.dir = to / dist;
            result.reach = dist;
        }
    }
    return result;
}

#endif
