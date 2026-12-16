// The reflection of the scene in the surface of a Water (M109-W2b), for shaders/water3d.glsl. Not compiled on its own and not an @program:
// water3d.glsl @includes it and puts the block in its fragment stage, after fa_wt_scene and fa_wt_picture (it reads the depth prepass and the
// picture of the opaque meshes through them, and the fa_w1 / fa_w12 rows of the material block).
//
// A ray from the surface along reflect(view ray, normal) is walked on the screen (the same walk as ssr.glsl: steps of equal SCREEN length, the
// depth of the ray interpolated as 1/z, a hit where the ray goes behind the prepass surface by less than a thickness, five bisections to find
// where) and, where it hits, the colour of the opaque picture at the hit is the reflection. The reflection does not take the place of the sky
// and the probes: fa_wr_apply() mixes it with them by how sure the hit is (the share `a` of fa_wr_trace()), so a ray that misses, leaves the
// picture, goes back toward the camera or hits at the border of the picture shows the environment the lighting already adds (the reflection
// probes that reach the draw, else the sky). That is also what the surface shows where the frame has no prepass, no copy of the picture or
// no SSR steps (fa_w12.x = 0: the preset's ssr off).
//
// With ray tracing (W2e, render.rayTracing.reflections on a GPU that traces rays) the frame also gives the surface the image of a mirror ray
// traced from it (fa_water_rt_tex, water3d.glsl): where that ray hit something, its colour is the reflection, whole, before any walk (it sees
// what the picture does not: what is off the picture or hidden behind something). Where it missed, the walk, the probes and the sky do as above.
//
//   vec4 fa_wr_reflect(vec3 p, vec3 n, vec3 rd, bool ortho, bool picture)   rgb = the reflected scene, a = the share of the mirror it takes
//                                                                           (0 = none); `picture`: the opaque picture is bound (the walk reads it)
//   void fa_wr_apply(inout Surface s, vec4 refl, float ndv, float foam)   adds it to the emission and takes its share from the specular
//
// The material block (fa_w12): x = the steps of the walk (the preset's ssrSteps up to FA_WR_MAX_STEPS; 0 = no screen-space reflection), y = 1
// when the ray traced image is bound (0 = none: the walk only).
@block fa_water_reflect
const int FA_WR_MAX_STEPS = 64;       // the loop's constant bound (GLES 3 and WebGL 2 want one); the walk breaks at its own count
const float FA_WR_MAX_DIST = 300.0;   // metres the ray is followed at most

float fa_wr_ign(vec2 p) { return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))); }

// The same split-sum environment BRDF as mesh_common.glsl's fa_env_brdf (that one is not in every program that compiles surface()).
vec2 fa_wr_env_brdf(float rough, float ndv) {
    vec4 c0 = vec4(-1.0, -0.0275, -0.572, 0.022);
    vec4 c1 = vec4(1.0, 0.0425, 1.04, -0.04);
    vec4 r = rough * c0 + c1;
    float a004 = min(r.x * r.x, exp2(-9.28 * ndv)) * r.x + r.y;
    return vec2(-1.04, 1.04) * a004 + r.zw;
}

// The uv (the prepass's rows) of a world point in front of the camera, with no check that it is on the picture.
vec2 fa_wr_uv(vec3 p) {
    vec4 pw = vec4(p, 1.0);
    float ww = max(dot(fa_ct_vpw, pw), 1e-4);
    vec2 ndc = vec2(dot(fa_ct_vpx, pw), dot(fa_ct_vpy, pw)) / ww;
    return vec2(ndc.x * 0.5 + 0.5, fa_ct_a.y > 0.5 ? ndc.y * 0.5 + 0.5 : 0.5 - ndc.y * 0.5);
}

// The view depth of the ray at the fraction q of its screen path (depth dA at 0, dB at 1): 1 / depth is linear on the screen for a
// perspective camera, the depth itself for an orthographic one.
float fa_wr_depth(float q, float dA, float dB, bool persp) {
    return persp ? 1.0 / mix(1.0 / dA, 1.0 / dB, q) : mix(dA, dB, q);
}

// How far behind a surface of view depth d the ray still counts as touching it.
float fa_wr_thick(float d) { return 0.25 + 0.01 * d; }

vec4 fa_wr_trace(vec3 p, vec3 n, vec3 rd, bool ortho, int steps) {
    vec3 r = reflect(rd, n);
    // A ray that goes back toward the camera finds nothing the picture shows; one that dives under the level is not a reflection of the scene.
    float share = smoothstep(0.0, 0.3, dot(r, rd)) * smoothstep(0.0, 0.1, r.y);
    if (share < 0.01) return vec4(0.0);
    bool persp = !ortho;
    vec3 A = p + n * 0.02;
    float dA = dot(fa_ct_fwd.xyz, A) + fa_ct_fwd.w;
    float dz = dot(fa_ct_fwd.xyz, r);
    float T = FA_WR_MAX_DIST;
    if (persp && dz < 0.0) T = min(T, (dA - 0.1) / -dz);  // not past the near plane
    if (T < 0.05 || (persp && dA < 0.1)) return vec4(0.0);
    vec3 B = A + r * T;
    float dB = dA + dz * T;
    vec2 size = fa_ct_a.zw;
    vec2 pA = fa_wr_uv(A) * size;
    vec2 dp = fa_wr_uv(B) * size - pA;
    // The part of the path that is on the picture.
    float qmax = 1.0;
    if (dp.x > 1e-4) { qmax = min(qmax, (size.x - pA.x) / dp.x); } else if (dp.x < -1e-4) { qmax = min(qmax, -pA.x / dp.x); }
    if (dp.y > 1e-4) { qmax = min(qmax, (size.y - pA.y) / dp.y); } else if (dp.y < -1e-4) { qmax = min(qmax, -pA.y / dp.y); }
    qmax = clamp(qmax, 0.0, 1.0);
    float len = length(dp) * qmax;
    if (len < 2.0) return vec4(0.0);
    int count = int(min(float(min(steps, FA_WR_MAX_STEPS)), ceil(len * 0.5)));  // a step is at least two pixels

    float jit = 0.2 + 0.8 * fa_wr_ign(gl_FragCoord.xy);
    float qPrev = 0.0;
    float dPrev = dA;
    float qHit = -1.0;
    float qLo = 0.0;
    for (int k = 0; k < FA_WR_MAX_STEPS; k++) {
        if (k >= count) break;
        float q = (float(k) + jit) / float(count) * qmax;
        float dr = fa_wr_depth(q, dA, dB, persp);
        vec4 sp = fa_wt_scene((pA + dp * q) / size);
        if (sp.a > 0.5 && dr >= sp.r && dPrev <= sp.r + fa_wr_thick(sp.r)) {
            qHit = q;
            qLo = qPrev;
            break;
        }
        qPrev = q;
        dPrev = dr;
    }
    if (qHit < 0.0) return vec4(0.0);
    float lo = qLo;
    float hi = qHit;
    for (int j = 0; j < 5; j++) {
        float m = 0.5 * (lo + hi);
        vec4 sp = fa_wt_scene((pA + dp * m) / size);
        if (sp.a > 0.5 && fa_wr_depth(m, dA, dB, persp) >= sp.r) { hi = m; } else { lo = m; }
    }
    vec2 sh = (pA + dp * hi) / size;
    vec4 hp = fa_wt_scene(sh);
    if (hp.a < 0.5 || fa_wr_depth(hi, dA, dB, persp) - hp.r > fa_wr_thick(hp.r)) return vec4(0.0);  // it went behind an edge
    vec2 edge = min(sh, 1.0 - sh);
    share *= smoothstep(0.0, 0.1, min(edge.x, edge.y));
    vec3 c = min(fa_wt_picture(sh), vec3(64.0));
    return vec4(c, share);
}

// The ray traced mirror at the surface's own pixel (the image is the camera's size, in the prepass's rows): the hit's colour with the whole
// share, or nothing where the ray missed, nothing was traced or the image is not bound.
vec4 fa_wr_rt(vec3 p) {
    if (fa_w12.y < 0.5) return vec4(0.0);
    vec3 uvq = fa_wt_uv(p);
    if (uvq.z < 0.5) return vec4(0.0);
    ivec2 px = clamp(ivec2(uvq.xy * fa_ct_a.zw), ivec2(0), ivec2(fa_ct_a.zw) - 1);
    vec4 t = texelFetch(sampler2D(fa_water_rt_tex, fa_shadow_smp), px, 0);
    return t.a > 0.0 ? vec4(min(t.rgb, vec3(64.0)), 1.0) : vec4(0.0);
}

// What the surface asks for, only where the mirror is on: the ray traced hit, else the walk of the preset's steps where the caller has the
// picture bound.
vec4 fa_wr_reflect(vec3 p, vec3 n, vec3 rd, bool ortho, bool picture) {
    if (fa_w1.z < 0.01) return vec4(0.0);
    vec4 traced = fa_wr_rt(p);
    if (traced.a > 0.0) return traced;
    int steps = int(fa_w12.x);
    if (steps < 1 || !picture) return vec4(0.0);
    return fa_wr_trace(p, n, rd, ortho, steps);
}

// The hit's colour times the Fresnel weight of the surface (a dielectric of index 1.33, f0 0.02, the lighting's own environment BRDF) and the
// mirror's strength, in place of its share of the sky and probe reflection (the specular of the lighting, sun glint included: where the ray
// found a surface, the sun is behind it). The roughness and the specular are already in `s`.
void fa_wr_apply(inout Surface s, vec4 refl, float ndv, float foam) {
    if (refl.a <= 0.0) return;
    vec2 ab = fa_wr_env_brdf(s.roughness, ndv);
    float f = 0.02 * ab.x + ab.y;
    float k = clamp(fa_w1.z, 0.0, 1.0) * (1.0 - foam);
    s.emission += refl.rgb * (f * k * refl.a);
    s.specular *= 1.0 - refl.a;
}
@end
