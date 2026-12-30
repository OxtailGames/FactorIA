// FactorIA volumetric fog and light shafts (SceneSettings.volumetricFog, Light.volumetric; M73.5): a raymarch of the medium between the camera and
// the surface of each pixel, at a fraction of the picture's resolution, and a depth-aware upsample that joins it to the picture.
// docs/design/ARCHITECTURE_VOLUMETRIC.md.
//
//   march   prepass (+ shadow atlas, light data texture) -> RGBA16F at 1/2 or 1/4 of the camera's rectangle: rgb = the light the medium scatters
//           toward the camera along the pixel's ray, a = the fraction of the picture behind it that gets through (transmittance). The ray
//           ends at the surface (the prepass) or at the medium's distance, whichever is nearer; a pixel with no mesh (the sky) marches to
//           the distance.
//             - ambient light and the directional lights: `steps` jittered samples along the ray, the sun's shadow read from the cascaded
//               atlas (hard, one tap: the jitter and the upsample soften it);
//             - every point and spot light: `samples` jittered samples inside the part of the ray that is within the light's range, its
//               attenuation, its cone and its shadow tile (one tap) read at each.
//           The density is  sigma(y) = density * exp(-falloff * max(y - base, 0))  and the transmittance along the ray comes from its
//           closed-form integral, so the number of samples sets the noise, never the amount of fog.
//   apply   the march image + the prepass -> the camera's rectangle of the picture, blended  picture * a + rgb  (alpha factors ZERO / ONE).
//           Each full-resolution pixel takes its four nearest march pixels, weighted by how near their depth is to its own (the prepass is read
//           at the same texel the march read), so a fog edge does not bleed over a silhouette.
//
// Nothing here is random and nothing reads the clock: the jitter is a function of the pixel (interleaved gradient noise), so the same picture
// comes out on every run and every frame. `uv` is the texture coordinate of the image being drawn; `s` is the same point in the camera-local
// top-left uv (the one the projection terms work in).
@module volumetric

// shadow_common.glsl's fa_shadow_local is not called here (vol_shadow_local below is the march's own one-tap copy), but its block must still
// compile: it reads the light data texture through fa_light_texel, defined further down, and picks a cube face with fa_cube_face (the block
// of that name, the same selection as the mesh shaders). It takes the light's position as an argument, so it never assumes the stride of a
// light's texels; vol_shadow_local does the same (`lp`, from the uniform array, and only the index of the shadow region: lcfg + li).
@include shadow_common.glsl
@include pv_read.glsl

@vs vs
layout(binding=0) uniform vol_vs_params {
    vec4 flip;      // x = 1 when render targets have their origin at the bottom (OpenGL), 0 otherwise
};
layout(location=0) in vec2 pos;
out vec2 uv;
void main() {
    gl_Position = vec4(pos, 0.0, 1.0);
    float v_top_down = 0.5 - pos.y * 0.5;
    float v_bottom_up = 0.5 + pos.y * 0.5;
    uv = vec2(pos.x * 0.5 + 0.5, mix(v_top_down, v_bottom_up, flip.x));
}
@end

@fs fs_march
layout(binding=0) uniform texture2D tex_p;      // the prepass
layout(binding=1) uniform texture2D fa_shadow_tex;
layout(binding=2) uniform texture2D fa_light_tex;
layout(binding=3) uniform texture2D fa_light_atlas;  // the cookies and light functions (light_atlas.h), read with filtering
layout(binding=4) uniform texture2D tex_atlas;       // the probe atlas: the ProbeVolumes' blocks (any image without them)
layout(binding=0) uniform sampler smp_pt;
layout(binding=1) uniform sampler smp_lin;
@image_sample_type tex_p unfilterable_float
@image_sample_type fa_shadow_tex unfilterable_float
@image_sample_type fa_light_tex unfilterable_float
@sampler_type smp_pt nonfiltering
#define FA_SHADOW_TEX fa_shadow_tex
#define FA_SHADOW_SMP smp_pt
#define FA_LIGHT_TEX fa_light_tex
#define FA_LIGHT_SMP smp_pt

layout(binding=1) uniform vol_params {
    vec4 a;         // x = 1 when render targets are bottom-up (OpenGL), y = steps along the ray, z = how many point and spot lights, w = samples per light
    vec4 b;         // xy = the size of the march image in pixels, z = how many directional lights, w = how far the medium reaches (metres)
    vec4 pa;        // the projection of the camera: P00, P11, P02, P12
    vec4 pb;        // P03, P13, P32, P33
    vec4 eye;       // xyz = the camera's position
    vec4 right;     // the camera's axes in the world
    vec4 up;
    vec4 fwd;
    vec4 m;         // x = density at and below the base (per metre), y = height base (world y), z = height falloff (per metre), w = anisotropy g
    vec4 albedo;    // rgb = the colour of the medium (SceneSettings.fogColor in the scene's colour space)
    vec4 amb;       // rgb = SceneSettings.ambientLight * volumetricAmbient (before the albedo)
    vec4 pvv;       // the ProbeVolumes: x = first texel of the view's volume region in the light data, y = how many (0 = none), z = volumetricAmbient
};
layout(binding=2) uniform vol_lights {
    vec4 dirs[8];   // directional light k: [2k] xyz = the direction TO the light, w = 1 when the sun's shadow applies (cascaded atlas); [2k+1] rgb = colour * intensity * strength,
                    // w = 1 + its index in the light table when it has a cookie, else 0
    vec4 loc[64];   // point or spot light k: [4k] xyz = position, w = range; [4k+1] rgb = colour * intensity * strength, w = cos of the inner cone;
                    // [4k+2] xyz = the spot axis, w = cos of the outer cone (-2 for a point light); [4k+3] x = index in the light table, y = 1 when it has a shadow,
                    // z = 1 when it has a cookie
};
in vec2 uv;
out vec4 frag_color;

// The light data texture is read the same way the mesh shaders read it (light_data.glsl): texel t is at (t & 1023, t >> 10). A small copy: this
// file does not include the mesh template.
vec4 fa_light_texel(int t) {
    return texelFetch(sampler2D(FA_LIGHT_TEX, FA_LIGHT_SMP), ivec2(t & 1023, t >> 10), 0);
}
// The shadow functions of shadow_common.glsl read this: every position here receives shadows.
const vec4 fa_pbr = vec4(0.0, 0.0, 1.0, 0.0);
@include_block fa_cube_face
@include_block fa_shadow_common

vec2 fl(vec2 s) { return vec2(s.x, mix(s.y, 1.0 - s.y, a.x)); }
float sane(float x) {
    if (((floatBitsToUint(x) >> 23u) & 255u) == 255u) { return 0.0; }
    return clamp(x, 0.0, 60000.0);
}
float ign(vec2 p) { return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))); }

@include_block fa_pv_find

vec4 vol_atlas(vec2 texel) { return textureLod(sampler2D(tex_atlas, smp_lin), texel / vec2(textureSize(sampler2D(tex_atlas, smp_lin), 0)), 0.0); }

vec2 vol_oct(vec3 d) {
    vec3 p = d / max(abs(d.x) + abs(d.y) + abs(d.z), 1.0e-12);
    if (p.y >= 0.0) { return p.xz; }
    return vec2((1.0 - abs(p.z)) * (p.x < 0.0 ? -1.0 : 1.0), (1.0 - abs(p.x)) * (p.z < 0.0 ? -1.0 : 1.0));
}

// The light the ProbeVolumes give the medium at p (the mean of what arrives from all sides): rgb, and in a how much of the
// point they answer for. The same tables, bricks and weights as the lit pixel reads (fa_pv_volume in pv_read.glsl: a point
// outside every brick takes all the bricks near it, so it has no seams), without a direction: the finest volume there, the
// probes that see the point by their depth moments.
vec4 vol_pv(vec3 p) {
    int region = int(pvv.x + 0.5);
    int count = int(pvv.y + 0.5);
    vec4 found = vec4(0.0);
    float finest = 1.0e30;
    for (int vol = 0; vol < 8; ++vol) {
        if (vol >= count) { break; }
        vec4 h0 = fa_light_texel(region + 5 * vol);
        vec4 h1 = fa_light_texel(region + 5 * vol + 1);
        vec4 h2 = fa_light_texel(region + 5 * vol + 2);
        float minSpacing = max(h0.w, 1.0e-4);
        vec3 g = (p - h0.xyz) / minSpacing;
        int base = region + int(h2.x + 0.5);
        int rec = fa_pv_find(base, g, h1.xyz, int(h1.w + 0.5));
        if (rec == 0) { continue; }
        vec4 head = fa_light_texel(base + rec);
        bool list = head.x < 0.0;
        int bricks = list ? min(int(head.y + 0.5), 8) : 1;
        int probes = 8 + int(h2.w);  // h2.w is 0: a bound the compiler cannot unroll
        vec3 acc = vec3(0.0);
        float weights = 0.0;
        float pulls = 0.0;
        float reach = 0.0;
        float strongest = 0.0;
        float spacing = 0.0;
        for (int j = 0; j < bricks; ++j) {
            int at = list ? int(fa_light_texel(base + rec + 1 + j / 4)[j & 3]) : rec;
            vec4 brick = fa_light_texel(base + at);
            float cell = float(1 << (int(brick.x + 0.5) & 15));
            vec3 spot = g;
            float within = 1.0;
            float pull = 1.0;
            if (list) {
                spot = clamp(g, brick.yzw, brick.yzw + vec3(3.0 * cell));
                within = 1.0 - length(g - spot) / cell;
                if (!(within > 0.0)) { continue; }
                float away = 1.0 - within;
                pull = within / max(away * away, 1.0e-10);
            }
            reach = max(reach, within);
            pulls += pull;
            vec3 local = (spot - brick.yzw) / cell;
            vec3 i0 = clamp(floor(local), vec3(0.0), vec3(2.0));
            vec3 f = clamp(local - i0, vec3(0.0), vec3(1.0));
            vec3 sum = vec3(0.0);
            float total = 0.0;
            for (int k = 0; k < probes; ++k) {
                vec3 d = vec3(float(k & 1), float((k >> 1) & 1), float((k >> 2) & 1));
                float w = (d.x > 0.5 ? f.x : 1.0 - f.x) * (d.y > 0.5 ? f.y : 1.0 - f.y) * (d.z > 0.5 ? f.z : 1.0 - f.z);
                vec3 q = i0 + d;
                int idx = int(q.x + 4.0 * q.y + 16.0 * q.z + 0.5);
                int blk = int(fa_light_texel(base + at + 1 + idx / 4)[idx & 3]);
                if (!(w > 0.0) || blk < 0) { continue; }
                vec2 org = vec2(float(blk % 102) * 10.0, 1024.0 + float(blk / 102) * 11.0);  // gi_block_origin
                vec3 toPoint = (g - (brick.yzw + q * cell)) * minSpacing - vol_atlas(org + vec2(9.5, 10.5)).rgb;
                float dist = length(toPoint);
                if (dist > 1.0e-4) {
                    vec2 mom = vol_atlas(org + vec2(1.0) + (vol_oct(toPoint / dist) * 0.5 + vec2(0.5)) * 8.0).rg;
                    float dn = min(dist / h2.y, 1.0);
                    if (dn > mom.x) {
                        float variance = max(mom.y - mom.x * mom.x, 0.0);
                        float cheb = variance / max(variance + (dn - mom.x) * (dn - mom.x), 1.0e-12);
                        w *= cheb * cheb * cheb;
                    }
                }
                sum += vol_atlas(org + vec2(0.5, 10.5)).rgb * w;
                total += w;
            }
            if (!(total > 1.0e-5)) { continue; }
            float share = pull * smoothstep(0.0, 0.02, total);
            if (!(share > 0.0)) { continue; }
            acc += sum * (share / total);
            weights += share;
            if (!list || share > strongest) {
                strongest = share;
                spacing = minSpacing * cell;
            }
        }
        if (!(weights > 0.0) || !(spacing < finest)) { continue; }
        finest = spacing;
        found = vec4(max(acc / weights, vec3(0.0)) * (0.282094792 * h2.z), reach * (weights / pulls));
    }
    return found;
}

// The Henyey-Greenstein phase function times 4 pi: 1 for g = 0 (the same in every direction), so the light colours keep their meaning.
// `c` is the cosine of the angle between the direction to the light and the direction the camera looks along the ray.
float vol_phase(float c) {
    float g = m.w;
    float d = 1.0 + g * g - 2.0 * g * c;
    return (1.0 - g * g) / (d * sqrt(d));
}

// The density at height y, and the integral of it from the base up to y (0 at the base, negative below it, the density being constant there).
float dens_at(float y) {
    float u = y - m.y;
    if (u <= 0.0 || m.z < 1e-5) return m.x;
    return m.x * exp(-min(m.z * u, 80.0));
}
float dens_int(float y) {
    float u = y - m.y;
    if (u <= 0.0 || m.z < 1e-5) return m.x * u;
    return m.x * (1.0 - exp(-min(m.z * u, 80.0))) / m.z;
}
// The optical depth from the camera to the point t metres along the ray (whose height changes by ry per metre): the closed form of the
// integral of the density. A nearly level stretch (or one where the density hardly changes) uses the density at its middle, where the
// difference of integrals loses its digits.
float tau_at(float t, float ry) {
    if (m.z < 1e-5) return m.x * t;                  // the same density at every height
    float dy = ry * t;
    if (abs(dy) < 1e-3 || abs(dy) * m.z < 2e-3) return dens_at(eye.y + 0.5 * dy) * t;
    return (dens_int(eye.y + dy) - dens_int(eye.y)) / ry;
}

// The part of a point or spot light that reaches p: its attenuation in range and its cone (the formulas of fa_light_sample in
// light_data.glsl), x = 0 outside. `l` is the unit direction from p to the light.
float local_atten(int k, vec3 p, out vec3 l) {
    vec4 pr = loc[4 * k];
    vec3 to = pr.xyz - p;
    float d = length(to);
    l = to / max(d, 1e-4);
    float x = clamp(1.0 - (d / max(pr.w, 1e-3)) * (d / max(pr.w, 1e-3)), 0.0, 1.0);
    float att = x * x;
    vec4 ax = loc[4 * k + 2];
    if (ax.w > -1.5) {
        float cosOuter = ax.w;
        float cosInner = loc[4 * k + 1].w;
        att *= smoothstep(cosOuter, cosInner, dot(-l, ax.xyz));
    }
    return att;
}

// The light of a point or spot light that its shadow lets through at p (1 lit): the record of fa_shadow_local (shadow_common.glsl) read with
// one tap, whatever filter the light has: a fog sample does not need the soft edge and takes a few of them per pixel. `l` points to the light.
// A light in pages is read the same way from its pages of mip 4 or coarser.
float vol_shadow_local(int li, vec3 lp, vec3 world, vec3 l) {
    if (fa_shadow_lcfg.x < 0.5) { return 1.0; }
    float at = fa_light_texel(int(fa_shadow_lcfg.x + 0.5) - 1 + li).x;
    if (at < 0.0) { return 1.0; }
    int rec = int(at + 0.5);
    vec4 h0 = fa_light_texel(rec);
    vec4 h1 = fa_light_texel(rec + 1);
    float fade = 1.0;
    if (h0.y > 0.0) {
        fade = 1.0 - smoothstep(0.75 * h0.y, h0.y, length(world - fa_shadow_eye.xyz));
        if (fade <= 0.0) { return 1.0; }
    }
    int face = 0;
    if (h0.x > 3.5 || (h0.x < 2.5 && h0.x > 1.5)) {  // a cube: the face of the major axis of the direction from the light
        face = fa_cube_face(world - lp);
    }
    vec2 suv = vec2(0.0);
    vec4 rect = vec4(0.0);
    vec4 z = vec4(0.0);
    vec2 planes = vec2(0.0);
    if (h0.x > 2.5) {  // pages: the whole fog reads mip 4 (2 x 2 pages a face) or what the light draws instead
        vec4 h2 = fa_light_texel(rec + 2);
        vec4 held = fa_light_texel(rec + 3 + face);
        if (held.y < -0.5) { return 1.0; }
        vec3 v = world - lp;
        vec3 q;
        if (h0.x > 3.5) {
            q = fa_vsm_face_coords(face, v);
        } else {
            q = vec3(dot(v, fa_light_texel(rec + 4).xyz), dot(v, fa_light_texel(rec + 5).xyz),
                     dot(v, fa_light_texel(rec + 6).xyz));
        }
        planes = h2.xy;
        if (q.z < planes.x || q.z > planes.y || abs(q.x) > h2.w * q.z || abs(q.y) > h2.w * q.z) { return 1.0; }
        if (fa_vsm_light_lookup(4, vec4(held.x, held.y, h2.w, 0.0), q, vec3(0.0), vec4(h1.x, h1.y, 1.0, 0.0), suv, rect,
                                z) < 0) {
            return 1.0;
        }
    } else {
        int t = rec + 2 + face * 6;
        vec4 r0 = fa_light_texel(t);
        vec4 r1 = fa_light_texel(t + 1);
        vec4 r3 = fa_light_texel(t + 3);
        rect = fa_light_texel(t + 4);
        vec4 tinfo = fa_light_texel(t + 5);  // x = metres per texel at distance 1, y = near plane, z = far plane
        vec4 wp = vec4(world, 1.0);
        float pw = dot(r3, wp);  // the distance along the tile's axis, in metres
        if (pw < tinfo.y) { return 1.0; }
        float texel_m = tinfo.x * max(pw, 1e-3);
        suv = vec2(dot(r0, wp), dot(r1, wp)) / pw;
        if (suv.x < rect.x || suv.x > rect.z || suv.y < rect.y || suv.y > rect.w) { return 1.0; }
        float bias_m = (h1.x > 0.0 ? h1.x : 1.5 * texel_m) * 1.5;
        z = vec4(pw - bias_m, texel_m, 0.0, 0.0);
        planes = tinfo.yz;
    }
    float s = fa_shadow_filter(suv, rect, z.x, z.y, 1.0, 0.0, 0.0, vec3(1.0, planes.x, planes.y), 1, 0.0, -1.0);
    return mix(1.0, s, fade);
}

void main() {
    vec2 s = fl(uv);
    vec4 pre = textureLod(sampler2D(tex_p, smp_pt), uv, 0.0);
    bool sky = pre.a < 0.5;
    float dep = sky ? 1.0 : pre.r;
    vec2 ndc = vec2(s.x * 2.0 - 1.0, 1.0 - s.y * 2.0);
    float z = -dep;
    float w = pb.z * z + pb.w;                       // clip w: -z for a perspective camera
    vec3 vp = vec3((ndc.x * w - pa.z * z - pb.x) / pa.x, (ndc.y * w - pa.w * z - pb.y) / pa.y, z);
    vec3 off = right.xyz * vp.x + up.xyz * vp.y + fwd.xyz * dep;
    float dl = max(length(off), 1e-4);
    vec3 r = off / dl;                               // the unit ray from the camera through the pixel
    float reach = b.w;
    float len = sky ? reach : min(dl, reach);
    int steps = int(a.y + 0.5);
    int nd = int(b.z + 0.5);
    int nl = int(a.z + 0.5);
    int ns = int(a.w + 0.5);
    float j = ign(floor(s * b.xy));
    vec3 acc = vec3(0.0);
    // A cookie (or a light function) colours a shaft as it colours a surface: the projections of fa_light_sample (light_data.glsl),
    // written out where they are read (no function of their own). A light with one stores its 8 texels in the light table, and a tile of
    // the atlas is 256 texels with the picture in the inner 254.
    vec2 atlas = vec2(textureSize(sampler2D(fa_light_atlas, smp_lin), 0));

    // Ambient light and the directional lights: `steps` samples along the whole ray, each the part of the medium it stands for.
    float dt = len / float(max(steps, 1));
    // With ProbeVolumes the ambient part follows them: read at four points of the part of the ray inside their boxes and taken
    // linearly between them.
    vec3 around[4] = vec3[4](amb.rgb, amb.rgb, amb.rgb, amb.rgb);
    float near_t = len;
    float far_t = 0.0;
    if (pvv.y > 0.5) {
        int region = int(pvv.x + 0.5);
        int count = int(pvv.y + 0.5);
        vec3 inv = vec3(1.0) / mix(r, vec3(1.0e-6), vec3(lessThan(abs(r), vec3(1.0e-6))));
        for (int vol = 0; vol < 8; vol++) {
            if (vol >= count) { break; }
            vec3 lo = fa_light_texel(region + 5 * vol + 3).xyz;
            vec3 hi = fa_light_texel(region + 5 * vol + 4).xyz;
            if (lo.x > hi.x) { continue; }
            vec3 ta = (lo - eye.xyz) * inv;
            vec3 tb = (hi - eye.xyz) * inv;
            vec3 tmin = min(ta, tb);
            vec3 tmax = max(ta, tb);
            float t0 = max(max(tmin.x, tmin.y), max(tmin.z, 0.0));
            float t1 = min(min(tmax.x, tmax.y), min(tmax.z, len));
            if (t1 > t0) {
                near_t = min(near_t, t0);
                far_t = max(far_t, t1);
            }
        }
        for (int k = 0; k < 4; k++) {
            if (!(far_t > near_t)) { break; }
            vec4 inside = vol_pv(eye.xyz + r * mix(near_t, far_t, (float(k) + 0.5) * 0.25));
            around[k] = mix(amb.rgb, inside.rgb * pvv.z, clamp(inside.a, 0.0, 1.0));
        }
    }
    for (int i = 0; i < 64; i++) {
        if (i >= steps) { break; }
        float t = (float(i) + j) * dt;
        vec3 p = eye.xyz + r * t;
        // The light the medium scatters in the stretch [i dt, (i+1) dt]: the transmittance at its start minus the one at its end (the
        // exact integral, so the stretches add up to 1 - T(len) and a furnace of albedo 1 keeps its light, whatever the height fog does).
        float t_a = float(i) * dt;
        float tr_a = exp(-tau_at(t_a, r.y));
        float absorb = tr_a - exp(-tau_at(t_a + dt, r.y));
        if (absorb < 1e-6) { continue; }
        // The part of the stretch inside the volumes' boxes takes their light, at the nearest point of it to the sample.
        vec3 lit = amb.rgb;
        float covered = min(t_a + dt, far_t) - max(t_a, near_t);
        if (covered > 0.0) {
            float along = clamp((t - near_t) / max(far_t - near_t, 1.0e-4) * 4.0 - 0.5, 0.0, 3.0);
            int seg = int(min(along, 2.0));
            lit = mix(amb.rgb, mix(around[seg], around[seg + 1], along - float(seg)), clamp(covered / dt, 0.0, 1.0));
        }
        for (int k = 0; k < 4; k++) {
            if (k >= nd) { break; }
            vec4 d0 = dirs[2 * k];
            vec3 l = d0.xyz;
            float sh = d0.w > 0.5 ? fa_shadow_sun(p, l, l) : 1.0;
            vec3 tint = vec3(1.0);
            if (dirs[2 * k + 1].w > 0.5) {
                int base = (int(dirs[2 * k + 1].w + 0.5) - 1) * 8;
                vec4 e4 = fa_light_texel(base + 4);
                vec4 e5 = fa_light_texel(base + 5);
                vec4 e6 = fa_light_texel(base + 6);
                vec2 cuv = fract(vec2(dot(p, e4.xyz) * e4.w, -dot(p, e5.xyz) * e5.w) + vec2(0.5));
                tint = textureLod(sampler2D(fa_light_atlas, smp_lin), (e6.xy + vec2(1.0) + cuv * 254.0) / atlas, 0.0).rgb;
            }
            lit += dirs[2 * k + 1].rgb * tint * (vol_phase(dot(l, r)) * sh);
        }
        acc += lit * absorb;
    }

    // The point and spot lights: samples inside the stretch of the ray that is within the light's range (a sphere), so a short range costs
    // as many samples as a long one and its shaft is as sharp.
    for (int k = 0; k < 16; k++) {
        if (k >= nl) { break; }
        vec4 pr = loc[4 * k];
        vec3 oc = pr.xyz - eye.xyz;
        float tb = dot(oc, r);
        float disc = tb * tb - (dot(oc, oc) - pr.w * pr.w);
        if (disc <= 0.0) { continue; }
        float sq = sqrt(disc);
        float t0 = max(tb - sq, 0.0);
        float t1 = min(tb + sq, len);
        if (t1 <= t0) { continue; }
        float dtl = (t1 - t0) / float(max(ns, 1));
        float jl = fract(j + float(k) * 0.61803399);
        vec4 meta = loc[4 * k + 3];
        vec3 col = loc[4 * k + 1].rgb;
        vec3 sum = vec3(0.0);
        vec4 ax = loc[4 * k + 2];
        bool cookie = meta.z > 0.5;
        vec4 e4 = vec4(0.0);
        vec4 e5 = vec4(0.0);
        vec4 e6 = vec4(0.0);
        if (cookie) {
            int base = int(meta.x + 0.5) * 8;
            e4 = fa_light_texel(base + 4);
            e5 = fa_light_texel(base + 5);
            e6 = fa_light_texel(base + 6);
        }
        for (int q = 0; q < 24; q++) {
            if (q >= ns) { break; }
            float t = t0 + (float(q) + jl) * dtl;
            vec3 p = eye.xyz + r * t;
            vec3 l;
            float att = local_atten(k, p, l);
            if (att <= 0.0) { continue; }
            float sh = meta.y > 0.5 ? vol_shadow_local(int(meta.x + 0.5), loc[4 * k].xyz, p, l) : 1.0;
            float sg = dens_at(p.y);
            vec3 tint = vec3(1.0);
            if (cookie) {
                vec3 rel = p - pr.xyz;
                vec2 origin = e6.xy;
                vec2 cuv = vec2(0.5);
                if (ax.w > -1.5) {  // a spot: a perspective projection through the cone, the cone's edge on the picture's edge
                    float tan_outer = sqrt(max(1.0 - ax.w * ax.w, 0.0)) / max(ax.w, 1e-3);
                    float scale = 0.5 / max(dot(rel, ax.xyz) * tan_outer, 1e-4);
                    cuv = vec2(0.5 + dot(rel, e4.xyz) * scale, 0.5 - dot(rel, e5.xyz) * scale);
                } else {  // a point: a cube of 3 x 2 face tiles in the light's own frame (the faces of fa_cube_face_basis)
                    vec3 c = vec3(dot(rel, e4.xyz), dot(rel, e5.xyz), dot(rel, cross(e4.xyz, e5.xyz)));
                    int f = fa_cube_face(c);
                    vec3 cf = vec3(0.0);
                    vec3 cu = vec3(0.0, 1.0, 0.0);
                    if (f == 0) { cf = vec3(1.0, 0.0, 0.0); }
                    else if (f == 1) { cf = vec3(-1.0, 0.0, 0.0); }
                    else if (f == 2) { cf = vec3(0.0, 1.0, 0.0); cu = vec3(0.0, 0.0, 1.0); }
                    else if (f == 3) { cf = vec3(0.0, -1.0, 0.0); cu = vec3(0.0, 0.0, -1.0); }
                    else if (f == 4) { cf = vec3(0.0, 0.0, 1.0); }
                    else { cf = vec3(0.0, 0.0, -1.0); }
                    vec2 st = vec2(dot(c, cross(cf, cu)), dot(c, cu)) / max(dot(c, cf), 1e-4);
                    origin += vec2(float(f - (f / 3) * 3), float(f / 3)) * 256.0;
                    cuv = vec2(0.5 + 0.5 * st.x, 0.5 - 0.5 * st.y);
                }
                tint = textureLod(sampler2D(fa_light_atlas, smp_lin),
                                  (origin + vec2(1.0) + clamp(cuv, 0.0, 1.0) * 254.0) / atlas, 0.0).rgb;
            }
            sum += col * tint * (att * sh * vol_phase(dot(l, r)) * min(sg * dtl, 1.0) * exp(-tau_at(t, r.y)));
        }
        acc += sum;
    }

    float trans = exp(-tau_at(len, r.y));
    vec3 rgb = acc * albedo.rgb;
    // NaN and Inf (by their bits) become 0 and the rest is kept inside what a half float holds: one bad sample never spreads through the upsample.
    frag_color = vec4(sane(rgb.x), sane(rgb.y), sane(rgb.z), clamp(trans, 0.0, 1.0));
}
@end

@fs fs_apply
layout(binding=0) uniform texture2D tex_av;      // the march image
layout(binding=1) uniform texture2D tex_ap;      // the prepass
layout(binding=0) uniform sampler smp_ap;
@image_sample_type tex_av unfilterable_float
@image_sample_type tex_ap unfilterable_float
@sampler_type smp_ap nonfiltering
layout(binding=1) uniform apply_params {
    vec4 a;         // xy = the size of the march image in pixels
};
in vec2 uv;
out vec4 frag_color;

// The depth the upsample compares: the prepass's linear depth, or a far value for a pixel with no mesh.
float eff_depth(vec2 q) {
    vec4 pre = textureLod(sampler2D(tex_ap, smp_ap), q, 0.0);
    return pre.a < 0.5 ? 1.0e4 : min(pre.r, 1.0e4);
}

void main() {
    vec2 size = a.xy;
    float dp = eff_depth(uv);
    vec2 p = uv * size - 0.5;
    vec2 i0 = floor(p);
    vec2 f = p - i0;
    vec4 sum = vec4(0.0);
    float wsum = 0.0;
    for (int k = 0; k < 4; k++) {
        vec2 d = vec2(float(k & 1), float(k >> 1));
        vec2 ix = clamp(i0 + d, vec2(0.0), size - 1.0);
        vec2 q = (ix + 0.5) / size;                  // the centre of that march pixel: where the march read the prepass
        float bil = (d.x > 0.5 ? f.x : 1.0 - f.x) * (d.y > 0.5 ? f.y : 1.0 - f.y);
        float dq = eff_depth(q);
        float rel = abs(dq - dp) / max(min(dq, dp), 0.1);
        float wt = bil / (0.02 + rel) + 1e-5;
        sum += textureLod(sampler2D(tex_av, smp_ap), q, 0.0) * wt;
        wsum += wt;
    }
    vec4 v = sum / wsum;
    frag_color = vec4(v.rgb, v.a);                   // rgb added, a = what the blend multiplies the picture by (its alpha is not written)
}
@end

@program march vs fs_march
@program apply vs fs_apply
