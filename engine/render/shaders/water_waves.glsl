// The Gerstner waves of Water (M109), evaluated on the GPU from the packed layout of pack_water_waves() (engine/scene/include/fa/scene/water.h,
// "The GPU contract"; docs/OUTDOORS.md, "Water"). Not compiled on its own and not an @program: the water programs @include it and declare the
// uniform array it reads before the block, inside one of their sokol-shdc uniform blocks:
//
//     layout(binding=N) uniform water_params { vec4 fa_water_pack[65]; ... };     // 65 = FA_WATER_PACK_MAX_VEC4
//
// The layout (vec4 index: contents):
//     0            (count, flow.x, flow.z, level)
//     1 + 2 i      (direction.x, direction.z, wavelength, amplitude)
//     2 + 2 i      (steepness, speed, phase, 0)
// `t` is water_wrap_time(World::time) (the CPU wraps the clock so the float phase stays exact after hours); omega = speed * k. The sum is the
// one of water_waves_at_rest() in water.cpp: a test (engine/scene/tests/test_water.cpp) keeps the constants and the unpack lines of this file
// equal to the C++ ones, so change both together.
//
//     FaWaterSum fa_water_waves(vec2 rest, float t)
//       rest      the REST position of the surface point (x, z), world metres
//       result    disp (x and z: the horizontal displacement, y: the height above the still level), slope (d height / d rest) and
//                 jac (the sums the normal and the jacobian are made of); fa_water_normal() and fa_water_jacobian() read them.
//     FaWaterSum fa_water_waves_n(vec2 rest, float t, int maxWaves)    the same with at most `maxWaves` waves (the first ones)
// The surface point is vec3(rest.x + disp.x, level + disp.y, rest.y + disp.z) with level = fa_water_pack[0].w.

@block fa_water_waves
const float FA_WATER_GRAVITY = 9.81;
const float FA_WATER_TIME_PERIOD = 3600.0;
const float FA_WATER_FOAM_JACOBIAN = 0.8;
const int FA_WATER_MAX_WAVES = 32;
const int FA_WATER_PACK_HEADER_VEC4 = 1;
const int FA_WATER_PACK_WAVE_VEC4 = 2;
const int FA_WATER_PACK_MAX_VEC4 = 65;

struct FaWaterSum {
    vec3 disp;      // x, z: horizontal displacement; y: height above the still level
    vec2 slope;     // d height / d rest x, z
    vec3 jac;       // sums of Q A k d.x d.x sin, Q A k d.z d.z sin, Q A k d.x d.z sin
};

// The first `maxWaves` waves only (the fragment stage of a cheap quality tier: a wave is a sin and a cos).
FaWaterSum fa_water_waves_n(vec2 rest, float t, int maxWaves) {
    FaWaterSum r;
    r.disp = vec3(0.0);
    r.slope = vec2(0.0);
    r.jac = vec3(0.0);
    int count = clamp(int(fa_water_pack[0].x), 0, FA_WATER_MAX_WAVES);
    count = min(count, maxWaves);
    for (int i = 0; i < count; ++i) {
        vec4 a = fa_water_pack[FA_WATER_PACK_HEADER_VEC4 + FA_WATER_PACK_WAVE_VEC4 * i];
        vec4 b = fa_water_pack[FA_WATER_PACK_HEADER_VEC4 + FA_WATER_PACK_WAVE_VEC4 * i + 1];
        float k = 6.28318530717959 / max(a.z, 0.001);
        float theta = k * dot(a.xy, rest) - b.y * k * t + b.z;
        float s = sin(theta);
        float c = cos(theta);
        float qa = b.x * a.w;
        float ak = a.w * k;
        float qak = qa * k;
        r.disp.x += qa * a.x * c;
        r.disp.z += qa * a.y * c;
        r.disp.y += a.w * s;
        r.slope += ak * c * a.xy;
        r.jac += qak * s * vec3(a.x * a.x, a.y * a.y, a.x * a.y);
    }
    return r;
}

FaWaterSum fa_water_waves(vec2 rest, float t) { return fa_water_waves_n(rest, t, FA_WATER_MAX_WAVES); }

// The unit normal of the surface (up on flat water).
vec3 fa_water_normal(FaWaterSum w) {
    vec3 n = vec3(-w.slope.y * w.jac.z - (1.0 - w.jac.y) * w.slope.x, (1.0 - w.jac.y) * (1.0 - w.jac.x) - w.jac.z * w.jac.z,
                  -w.jac.z * w.slope.x - w.slope.y * (1.0 - w.jac.x));
    return n * inversesqrt(max(dot(n, n), 1e-12));
}

// The jacobian of the horizontal map: 1 on flat water, 0 where the points meet.
float fa_water_jacobian(FaWaterSum w) {
    return (1.0 - w.jac.y) * (1.0 - w.jac.x) - w.jac.z * w.jac.z;
}

// 0..1 foam from the jacobian.
float fa_water_foam(float jacobian) {
    return clamp((FA_WATER_FOAM_JACOBIAN - jacobian) / FA_WATER_FOAM_JACOBIAN, 0.0, 1.0);
}

// ---- the ocean (M109 W4a): waves that fade with the distance. The numbers are the ones of ocean_lod.h; a test keeps them equal. ----
const float FA_OCEAN_NODE0 = 8.0;                 // metres: the width of a node of the finest level
const float FA_OCEAN_VERTEX_FADE_START = 0.5;     // x cells of a patch side x the wavelength: fully there up to this distance ...
const float FA_OCEAN_VERTEX_FADE_END = 1.5;       // ... and gone from this one
const float FA_OCEAN_FRAGMENT_FADE_START = 30.0;  // x the wavelength (the fragment stage fades its waves where a pixel is wider than they are)
const float FA_OCEAN_FRAGMENT_FADE_END = 120.0;
const float FA_OCEAN_HAZE_START = 0.15;
const float FA_OCEAN_FLAT_START = 0.004;
const float FA_OCEAN_FLAT_END = 0.06;

// The displacement (x, z: horizontal, y: height above the still level) of every wave at the REST point `rest`, each wave scaled by its fade at
// `dist` metres from the camera (the vertex stage of the ocean; `cells` = the cells of a patch side). The same sum as fa_water_waves_n.
vec3 fa_water_disp_fade(vec2 rest, float t, float dist, float cells) {
    vec3 d = vec3(0.0);
    int count = clamp(int(fa_water_pack[0].x), 0, FA_WATER_MAX_WAVES);
    for (int i = 0; i < count; ++i) {
        vec4 a = fa_water_pack[FA_WATER_PACK_HEADER_VEC4 + FA_WATER_PACK_WAVE_VEC4 * i];
        float len = max(a.z, 0.001);
        float f = 1.0 - smoothstep(FA_OCEAN_VERTEX_FADE_START * cells * len, FA_OCEAN_VERTEX_FADE_END * cells * len, dist);
        if (f <= 0.0) continue;
        vec4 b = fa_water_pack[FA_WATER_PACK_HEADER_VEC4 + FA_WATER_PACK_WAVE_VEC4 * i + 1];
        float k = 6.28318530717959 / len;
        float theta = k * dot(a.xy, rest) - b.y * k * t + b.z;
        float qa = b.x * a.w * f;
        float c = cos(theta);
        d.x += qa * a.x * c;
        d.z += qa * a.y * c;
        d.y += a.w * f * sin(theta);
    }
    return d;
}

// The first `maxWaves` waves, each faded by its distance (the fragment stage of the ocean). `lostSlopeVar` is the variance of the slope the faded
// waves would have added (the surface is rougher for it: a wider highlight), `keptJacVar` the variance of the jacobian the kept ones add (what is
// left of the foam).
FaWaterSum fa_water_waves_fade(vec2 rest, float t, int maxWaves, float dist, out float lostSlopeVar, out float keptJacVar) {
    FaWaterSum r;
    r.disp = vec3(0.0);
    r.slope = vec2(0.0);
    r.jac = vec3(0.0);
    lostSlopeVar = 0.0;
    keptJacVar = 0.0;
    int count = min(clamp(int(fa_water_pack[0].x), 0, FA_WATER_MAX_WAVES), maxWaves);
    for (int i = 0; i < count; ++i) {
        vec4 a = fa_water_pack[FA_WATER_PACK_HEADER_VEC4 + FA_WATER_PACK_WAVE_VEC4 * i];
        vec4 b = fa_water_pack[FA_WATER_PACK_HEADER_VEC4 + FA_WATER_PACK_WAVE_VEC4 * i + 1];
        float len = max(a.z, 0.001);
        float f = 1.0 - smoothstep(FA_OCEAN_FRAGMENT_FADE_START * len, FA_OCEAN_FRAGMENT_FADE_END * len, dist);
        float k = 6.28318530717959 / len;
        float ak = a.w * k;
        float qak = b.x * a.w * k;
        lostSlopeVar += 0.5 * (1.0 - f) * (1.0 - f) * ak * ak;
        keptJacVar += 0.5 * f * f * qak * qak;
        if (f <= 0.0) continue;
        float theta = k * dot(a.xy, rest) - b.y * k * t + b.z;
        float s = sin(theta);
        float c = cos(theta);
        float qa = b.x * a.w * f;
        r.disp.x += qa * a.x * c;
        r.disp.z += qa * a.y * c;
        r.disp.y += a.w * f * s;
        r.slope += ak * f * c * a.xy;
        r.jac += qak * f * s * vec3(a.x * a.x, a.y * a.y, a.x * a.y);
    }
    return r;
}
@end
