// FactorIA screen-space global illumination (PostProcess.ssgiEnabled): one diffuse bounce of light taken from what the camera shows. Fragment
// passes only, so it runs on every backend (GLES3 and WebGL2 included). Six programs, in this order (renderer_ssgi.cpp declares the passes):
//
//   levels    the depth image (depth, normal, drawn) and the lit colour at half and at a quarter of the camera's resolution: texel t of a
//             level is texel 2t of the level before. The march reads near the pixel in the finer images and far away in the coarser ones,
//             so that it stays in the texture cache.
//   trace     per texel (half resolution, full for the ultra quality): slices through the view vector, a march both ways on the screen, and a
//             32 sector mask of the cosine-weighted hemisphere of each slice that the found surfaces cover (the sectors are spaced by the
//             cosine integral of GTAO, so each is the same share of the light). rgb = E, the light that arrives from those surfaces (as a
//             share of the hemisphere: surfaces of radiance L that cover c give L * c), a = c, the share they cover.
//   temporal  E and c accumulated over frames: reprojected with the velocity image (or the camera where nothing wrote one), rejected by depth
//             and normal, clamped to the current neighbourhood. Writes the history: colour (E, c) and meta (depth, normal, length).
//   blur      two passes (horizontal, vertical), 5 taps each, weighted by depth and normal.
//   upsample  per pixel of the camera: joins the four texels around it and computes what the bounce changes in the picture:
//             delta = fog * occlusion * albedo * (1 - metalness) * intensity * (E - A * c), with A the scene's ambient light for the normal (the
//             picture already holds that light in the directions the surfaces cover), occlusion the material's (the lit shader weighs the
//             indirect light by it) and fog what the scene's fog left of the surface's light at the pixel. With the ambient occlusion on,
//             the A * c term is its job and left out.
//   apply     adds delta with blending: one draw on a float target, on an 8-bit one the positive part added and the negative one subtracted.
//
// View space, the `cam` and `lean` uniforms and the orientation convention (every program works in top-down picture coordinates; only a texture
// fetch flips on OpenGL) are those of shaders/ssao.glsl. A texel t of the reduced images stands for the pixel q * t of the camera, not for the
// centre of the block.
@module ssgi

@image_sample_type pre_tex unfilterable_float
@image_sample_type scene_tex unfilterable_float
@image_sample_type cur_tex unfilterable_float
@image_sample_type meta_tex unfilterable_float
@image_sample_type vel_tex unfilterable_float
@image_sample_type hist_tex float
@image_sample_type half_tex unfilterable_float
@image_sample_type halfc_tex unfilterable_float
@image_sample_type quart_tex unfilterable_float
@image_sample_type quartc_tex unfilterable_float
@image_sample_type histmeta_tex unfilterable_float
@image_sample_type alb_tex unfilterable_float
@image_sample_type mat_tex unfilterable_float
@image_sample_type sky_tex unfilterable_float
@sampler_type smp nonfiltering
@sampler_type smp_vs nonfiltering
@sampler_type smp_lin filtering

@include light_data.glsl

@vs vs
layout(binding=0) uniform ssgi_vs_params {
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

// The upsample's vertex stage also reads the sky's spherical harmonics out of the probe atlas, once, for every pixel.
@vs vs_upsample
layout(binding=0) uniform ssgi_upsample_vs_params {
    vec4 flip;      // as in vs
    vec4 sky;       // xy = the sky's tile in the probe atlas, z = size of the atlas, w = 1 when the atlas is RGBA8
};
layout(binding=9) uniform texture2D sky_tex;
layout(binding=1) uniform sampler smp_vs;
layout(location=0) in vec2 pos;
layout(location=0) out vec2 uv;
layout(location=1) flat out vec3 sh[9];
void main() {
    gl_Position = vec4(pos, 0.0, 1.0);
    float v_top_down = 0.5 - pos.y * 0.5;
    float v_bottom_up = 0.5 + pos.y * 0.5;
    uv = vec2(pos.x * 0.5 + 0.5, mix(v_top_down, v_bottom_up, flip.x));
    for (int k = 0; k < 9; k++) {
        vec2 px = sky.xy + vec2(float(k) + 0.5, 128.0 + 2.5);
        vec3 v = textureLod(sampler2D(sky_tex, smp_vs), px / sky.z, 0.0).rgb;
        if (sky.w > 0.5) {
            v = (v * 255.0 - 128.0) * (4.0 / 127.0);
        }
        sh[k] = v;
    }
}
@end

@block ssgi_common
const float SSGI_PI = 3.14159265;

vec3 ssgi_oct_decode(vec2 e) {
    vec3 n = vec3(e.x, e.y, 1.0 - abs(e.x) - abs(e.y));
    if (n.z < 0.0) {
        n.xy = (1.0 - abs(n.yx)) * vec2(e.x >= 0.0 ? 1.0 : -1.0, e.y >= 0.0 ? 1.0 : -1.0);
    }
    return normalize(n);
}

// The uv of an image of this backend at the top-down uv `t` of the picture (flipped on OpenGL), and back.
vec2 ssgi_tex(vec2 t, vec4 cam) {
    return vec2(t.x, mix(t.y, 1.0 - t.y, cam.w));
}

vec3 ssgi_view_pos(vec2 uv, float d, vec4 cam, vec4 lean) {
    vec2 ndc = vec2(uv.x * 2.0 - 1.0, 1.0 - 2.0 * uv.y);
    float s = cam.z > 0.5 ? 1.0 : d;
    return vec3(ndc.x * cam.x * s + lean.x * s, ndc.y * cam.y * s + lean.y * s, -d);
}

// Weight of a neighbour at view position Pn for a centre at Pc with unit normal nc: 1 on the plane of the centre, 0 off it.
float ssgi_plane_weight(vec3 Pc, vec3 nc, vec3 Pn, float sigma) {
    float x = dot(Pn - Pc, nc) / max(sigma, 0.0001);
    return exp(-x * x);
}
@end

@fs fs_levels
layout(binding=0) uniform texture2D pre_tex;    // the depth image of the level before
layout(binding=1) uniform texture2D scene_tex;  // and its colour
layout(binding=0) uniform sampler smp;
layout(binding=1) uniform ssgi_levels_params {
    vec4 cam;       // see ssao.glsl
    vec4 sz;        // xy = size of this level, zw = size of the depth image before
    vec4 rect;      // xy = where the camera's rectangle starts in the colour image before, zw = the size of that image
};
in vec2 uv;
layout(location=0) out vec4 frag_depth;
layout(location=1) out vec4 frag_colour;
@include_block ssgi_common

void main() {
    vec2 texel = floor(ssgi_tex(uv, cam) * sz.xy);
    vec2 src = min(texel * 2.0, sz.zw - 1.0);
    frag_depth = textureLod(sampler2D(pre_tex, smp), ssgi_tex((src + 0.5) / sz.zw, cam), 0.0);
    frag_colour = textureLod(sampler2D(scene_tex, smp), ssgi_tex((rect.xy + src + 0.5) / rect.zw, cam), 0.0);
}
@end

@fs fs_trace
layout(binding=0) uniform texture2D pre_tex;
layout(binding=1) uniform texture2D scene_tex;
layout(binding=10) uniform texture2D half_tex;
layout(binding=11) uniform texture2D halfc_tex;
layout(binding=12) uniform texture2D quart_tex;
layout(binding=13) uniform texture2D quartc_tex;
layout(binding=0) uniform sampler smp;
layout(binding=1) uniform ssgi_trace_params {
    vec4 cam;       // see ssao.glsl
    vec4 lean;
    vec4 p;         // x = radius in world units, y = slices, z = steps per slice and side, w = thickness in world units
    vec4 sz;        // xy = size of this image, zw = size of the prepass image
    vec4 q;         // x = prepass pixels per texel (1 or 2), y = frame phase (0..7), z = the most a sample of light may be
    vec4 rect;      // xy = the camera's rectangle in the picture (pixels, from the top left), zw = size of the picture
    vec4 levels;    // xy = size of the half level, zw = size of the quarter level
    vec4 reach;     // x, y = from how many pixels away the march reads the half level and the quarter level
};
in vec2 uv;
out vec4 frag_color;
@include_block ssgi_common

// The depth image at prepass pixel `at` of level 0 (the prepass), 1 or 2; `at` must be a pixel the level holds (a multiple of 2 or 4).
vec4 ssgi_depth_at(int level, vec2 at) {
    if (level == 0) {
        return textureLod(sampler2D(pre_tex, smp), ssgi_tex((at + 0.5) / sz.zw, cam), 0.0);
    }
    if (level == 1) {
        return textureLod(sampler2D(half_tex, smp), ssgi_tex((at * 0.5 + 0.5) / levels.xy, cam), 0.0);
    }
    return textureLod(sampler2D(quart_tex, smp), ssgi_tex((at * 0.25 + 0.5) / levels.zw, cam), 0.0);
}

vec3 ssgi_colour_at(int level, vec2 at) {
    if (level == 0) {
        return textureLod(sampler2D(scene_tex, smp), ssgi_tex((rect.xy + at + 0.5) / rect.zw, cam), 0.0).rgb;
    }
    if (level == 1) {
        return textureLod(sampler2D(halfc_tex, smp), ssgi_tex((at * 0.5 + 0.5) / levels.xy, cam), 0.0).rgb;
    }
    return textureLod(sampler2D(quartc_tex, smp), ssgi_tex((at * 0.25 + 0.5) / levels.zw, cam), 0.0).rgb;
}

int ssgi_bayer(vec2 pixel) {
    int x = int(mod(pixel.x, 4.0));
    int y = int(mod(pixel.y, 4.0));
    int a = x ^ y;
    return ((a & 1) << 3) | ((y & 1) << 2) | (((a >> 1) & 1) << 1) | ((y >> 1) & 1);
}

float ssgi_bits(uint v) {
    v = v - ((v >> 1u) & 0x55555555u);
    v = (v & 0x33333333u) + ((v >> 2u) & 0x33333333u);
    return float((((v + (v >> 4u)) & 0x0F0F0F0Fu) * 0x01010101u) >> 24u);
}

// The cosine-weighted measure of a slice between the view vector and the angle t, the projected normal at angle g (sg and cg its sine
// and cosine): the integral of cos(a - g) * |sin a| from 0 to t.
float ssgi_cdf(float t, float g, float sg, float cg) {
    float v = 0.25 * (cg - cos(2.0 * t - g)) + 0.5 * t * sg;
    return t < 0.0 ? -v : v;
}

// acos within 0.0001 radians, without the library's cost (the march takes two for every sample).
float ssgi_acos(float x) {
    float y = abs(x);
    float p = ((-0.0187293 * y + 0.0742610) * y - 0.2121144) * y + 1.5707288;
    p *= sqrt(max(1.0 - y, 0.0));
    return x < 0.0 ? SSGI_PI - p : p;
}

void main() {
    frag_color = vec4(0.0);
    vec2 texel = floor(ssgi_tex(uv, cam) * sz.xy);
    vec2 psz = sz.zw;
    vec2 pix = min(texel * q.x, psz - 1.0);
    vec2 puv = (pix + 0.5) / psz;
    int finest = q.x > 1.5 ? 1 : 0;  // the level that holds one texel per texel of this image
    vec4 c = ssgi_depth_at(finest, pix);
    if (c.a < 0.5) {
        return;
    }
    float d = c.r;
    vec3 P = ssgi_view_pos(puv, d, cam, lean);
    vec3 n = ssgi_oct_decode(c.gb);
    vec3 V = cam.z > 0.5 ? vec3(0.0, 0.0, 1.0) : normalize(-P);

    // The radius on the screen in pixels, at most half the image; a radius of less than two pixels finds nothing.
    float ppu = psz.x / (2.0 * cam.x * (cam.z > 0.5 ? 1.0 : d));
    float rpx = min(p.x * ppu, 0.5 * max(psz.x, psz.y));
    if (rpx < 2.0) {
        return;
    }

    vec3 e1 = normalize(vec3(1.0, 0.0, 0.0) - V.x * V);
    vec3 e2 = cross(V, e1);
    // A fixed 4x4 pattern of the texel, moved by the frame's phase (no random numbers, no clock).
    float cell = float(ssgi_bayer(texel));
    float phase = q.y;
    float slice_shift = mod(phase * 3.0, 8.0) / 8.0 + floor(phase / 4.0) / 16.0;
    float noise_slice = fract((cell + 0.5) / 16.0 + slice_shift);
    float noise_step = fract(cell * 0.61803398875 + 0.25 + phase * 0.7548776662);
    float noise_sector = fract(cell * 0.7548776662 + phase * 0.5698402909 + 0.5);
    int slices = int(p.y);
    int steps = int(p.z);

    vec3 light = vec3(0.0);
    float covered = 0.0;
    float wsum = 0.0;
    for (int i = 0; i < 4; i++) {
        if (i >= slices) {
            break;
        }
        float phi = (float(i) + noise_slice) / float(slices) * SSGI_PI;
        vec3 T = cos(phi) * e1 + sin(phi) * e2;         // a direction of the plane the view vector is normal to
        vec3 axis = normalize(cross(T, V));
        vec3 pn = n - axis * dot(n, axis);
        float pn_len = length(pn);
        float g = (dot(T, pn) < 0.0 ? -1.0 : 1.0) * acos(clamp(dot(pn, V) / max(pn_len, 0.00001), 0.0, 1.0));
        float sg = sin(g), cg = cos(g);
        float first = ssgi_cdf(g - SSGI_PI * 0.5, g, sg, cg);
        float total = ssgi_cdf(g + SSGI_PI * 0.5, g, sg, cg) - first;
        // Where the direction goes on the screen (the derivative of the projection of P + t * T at t = 0), in pixels.
        vec2 dv = cam.z > 0.5 ? T.xy / cam.xy : (T.xy / d + P.xy * T.z / (d * d)) / cam.xy;
        vec2 dir = vec2(dv.x * psz.x, -dv.y * psz.y);
        dir /= max(length(dir), 0.000001);

        uint occ = 0u;
        // The surface found by the step before on each side: xyz = where, w = the front angle (100: none).
        vec4 last[2];
        vec3 last_n[2];
        last[0] = last[1] = vec4(0.0, 0.0, 0.0, 100.0);
        last_n[0] = last_n[1] = vec3(0.0, 0.0, 1.0);
        vec3 slice_light = vec3(0.0);
        float slice_cover = 0.0;
        for (int j = 0; j < 12; j++) {
            if (j >= steps) {
                break;
            }
            float t = (float(j) + noise_step) / float(steps);
            float r = max(t * sqrt(t) * rpx, q.x * (1.0 + float(j)));  // denser near the texel
            int level = r >= reach.y ? 2 : (r >= reach.x ? 1 : finest);
            float stride = level == 0 ? 1.0 : (level == 1 ? 2.0 : 4.0);
            for (int k = 0; k < 2; k++) {
                float side = k == 0 ? 1.0 : -1.0;
                vec2 at = floor(pix + 0.5 + dir * (side * r));
                if (at.x < 0.0 || at.y < 0.0 || at.x >= psz.x || at.y >= psz.y) {
                    continue;
                }
                // The nearest pixel the level holds.
                at = min(floor(at / stride + 0.5), floor((psz - 1.0) / stride)) * stride;
                if (at.x == pix.x && at.y == pix.y) {
                    continue;
                }
                vec2 suv = (at + 0.5) / psz;
                vec4 s = ssgi_depth_at(level, at);
                if (s.a < 0.5) {
                    last[k].w = 100.0;
                    continue;
                }
                vec3 Q = ssgi_view_pos(suv, s.r, cam, lean);
                vec3 delta = Q - P;
                float dist = length(delta);
                if (dist < 0.0001) {
                    last[k].w = 100.0;
                    continue;
                }
                // Two steps that lie on one plane found one surface: what is between them is covered too (without this a wall seen
                // at an angle has gaps between the steps).
                vec3 sn = ssgi_oct_decode(s.gb);
                bool joined = last[k].w < 99.0 && dot(sn, last_n[k]) > 0.9 && abs(dot(Q - last[k].xyz, sn)) < 0.25 * p.w &&
                              abs(dot(Q - last[k].xyz, last_n[k])) < 0.25 * p.w;
                bool beyond = dist > p.x;
                if (beyond) {
                    if (!joined) {
                        last[k].w = 100.0;
                        continue;
                    }
                    // The surface goes on past the radius: take it up to there (without this the outer part of the radius is
                    // missed by half a step on average).
                    float near_dist = length(last[k].xyz - P);
                    Q = mix(last[k].xyz, Q, clamp((p.x - near_dist) / max(dist - near_dist, 0.0001), 0.0, 1.0));
                    delta = Q - P;
                    dist = length(delta);
                }
                vec3 back = delta + (cam.z > 0.5 ? vec3(0.0, 0.0, -1.0) : normalize(Q)) * p.w;
                float back_len = max(length(back), 0.0001);
                // Behind the plane of the surface (a coplanar floor too): nothing of it is in the hemisphere.
                if (dot(delta, n) <= 0.02 * dist && dot(back, n) <= 0.02 * back_len) {
                    last[k].w = 100.0;
                    continue;
                }
                float a0 = side * ssgi_acos(clamp(dot(delta / dist, V), -1.0, 1.0));
                float a1 = side * ssgi_acos(clamp(dot(back / back_len, V), -1.0, 1.0));
                float lo = min(a0, a1), hi = max(a0, a1);
                if (joined) {
                    lo = min(lo, last[k].w);
                    hi = max(hi, last[k].w);
                }
                last[k] = vec4(Q, beyond ? 100.0 : a0);
                last_n[k] = sn;
                lo = clamp(lo, g - SSGI_PI * 0.5, g + SSGI_PI * 0.5);
                hi = clamp(hi, g - SSGI_PI * 0.5, g + SSGI_PI * 0.5);
                int b0 = int(clamp((ssgi_cdf(lo, g, sg, cg) - first) / total * 32.0 + noise_sector, 0.0, 32.0));
                int b1 = int(clamp((ssgi_cdf(hi, g, sg, cg) - first) / total * 32.0 + noise_sector, 0.0, 32.0));
                int count = b1 - b0;
                if (count <= 0) {
                    continue;
                }
                uint mask = count >= 32 ? 0xFFFFFFFFu : ((1u << uint(count)) - 1u) << uint(b0);
                uint fresh = mask & ~occ;
                occ |= mask;
                // A surface seen from behind covers the light of what is farther and gives none of its own.
                if (fresh != 0u && dot(sn, delta) < 0.0) {
                    float share = ssgi_bits(fresh) / 32.0;
                    vec3 L = ssgi_colour_at(level, at);
                    slice_light += clamp(L, vec3(0.0), vec3(q.z)) * share;
                    slice_cover += share;
                }
            }
        }
        float w = pn_len * total;
        light += slice_light * w;
        covered += slice_cover * w;
        wsum += w;
    }
    if (wsum > 0.0) {
        frag_color = vec4(light / wsum, covered / wsum);
    }
}
@end

@fs fs_temporal
layout(binding=2) uniform texture2D cur_tex;
layout(binding=0) uniform texture2D pre_tex;
layout(binding=4) uniform texture2D vel_tex;
layout(binding=5) uniform texture2D hist_tex;
layout(binding=6) uniform texture2D histmeta_tex;
layout(binding=0) uniform sampler smp;
layout(binding=2) uniform sampler smp_lin;
layout(binding=1) uniform ssgi_temporal_params {
    vec4 cam;       // see ssao.glsl
    vec4 lean;
    vec4 pcam;      // the same of the camera that made the history
    vec4 plean;
    vec4 sz;        // xy = size of this image, zw = size of the prepass image
    vec4 p;         // x = prepass pixels per texel, y = the longest history, z = depth tolerance (fraction), w = 1 with a history
    vec4 m;         // x = 1 with a velocity image, y = prepass pixels per texel of the history
    vec4 hsz;       // xy = size of the history's images, zw = size of the prepass image they were made from
    mat4 to_prev;   // this camera's view space to the view space of the camera that made the history
};
in vec2 uv;
layout(location=0) out vec4 frag_color;
layout(location=1) out vec4 frag_meta;
@include_block ssgi_common

void main() {
    frag_color = vec4(0.0);
    frag_meta = vec4(0.0);
    vec2 texel = floor(ssgi_tex(uv, cam) * sz.xy);
    vec2 psz = sz.zw;
    vec2 pix = min(texel * p.x, psz - 1.0);
    vec2 puv = (pix + 0.5) / psz;
    // pre_tex is the depth image of this image's resolution (the half level, or the prepass): texel t is prepass pixel q * t.
    vec4 c = textureLod(sampler2D(pre_tex, smp), ssgi_tex((texel + 0.5) / sz.xy, cam), 0.0);
    if (c.a < 0.5) {
        return;
    }
    vec3 P = ssgi_view_pos(puv, c.r, cam, lean);
    vec3 n = ssgi_oct_decode(c.gb);
    vec4 cur = textureLod(sampler2D(cur_tex, smp), ssgi_tex((texel + 0.5) / sz.xy, cam), 0.0);

    // Where this texel's surface was in the picture of the history.
    float len = 1.0;
    vec4 result = cur;
    vec3 Pp = (to_prev * vec4(P, 1.0)).xyz;
    float zexp = -Pp.z;
    vec3 np = mat3(to_prev) * n;
    float ps = pcam.z > 0.5 ? 1.0 : max(zexp, 0.0001);
    vec2 ndc = vec2((Pp.x - plean.x * ps) / (pcam.x * ps), (Pp.y - plean.y * ps) / (pcam.y * ps));
    vec2 prev = vec2(ndc.x * 0.5 + 0.5, 0.5 - ndc.y * 0.5);
    if (m.x > 0.5) {
        vec2 vel = textureLod(sampler2D(vel_tex, smp), ssgi_tex(puv, cam), 0.0).rg;
        if (abs(vel.x) < 512.0 && abs(vel.y) < 512.0) {
            prev = puv + vel;
        }
    }

    // What the current frame shows of the same surface around this texel: the history must lie within it.
    vec4 m1 = vec4(0.0);
    vec4 m2 = vec4(0.0);
    float count = 0.0;
    for (int j = -1; j <= 1; j++) {
        for (int i = -1; i <= 1; i++) {
            vec2 t = texel + vec2(float(i), float(j));
            if (t.x < 0.0 || t.y < 0.0 || t.x >= sz.x || t.y >= sz.y) {
                continue;
            }
            vec2 nuv = (min(t * p.x, psz - 1.0) + 0.5) / psz;
            vec4 pn = textureLod(sampler2D(pre_tex, smp), ssgi_tex((t + 0.5) / sz.xy, cam), 0.0);
            if (pn.a < 0.5 || ssgi_plane_weight(P, n, ssgi_view_pos(nuv, pn.r, cam, lean), c.r * 0.02 * p.x) < 0.5) {
                continue;
            }
            vec4 v = textureLod(sampler2D(cur_tex, smp), ssgi_tex((t + 0.5) / sz.xy, cam), 0.0);
            m1 += v;
            m2 += v * v;
            count += 1.0;
        }
    }
    vec4 mean = m1 / max(count, 1.0);
    vec4 dev = sqrt(max(m2 / max(count, 1.0) - mean * mean, vec4(0.0)));
    if (count < 0.5) {
        mean = cur;
    }

    if (p.w > 0.5) {
        if (prev.x >= 0.0 && prev.x <= 1.0 && prev.y >= 0.0 && prev.y <= 1.0 && (pcam.z > 0.5 || zexp > 0.0)) {
            // Where that is in the history, in its texels: its size may be the one before a step of the dynamic resolution.
            vec2 h = (prev * hsz.zw - 0.5) / m.y;
            vec2 i0 = floor(h);
            vec2 f = h - i0;
            vec4 sum = vec4(0.0);
            float slen = 0.0;
            float wsum = 0.0;
            for (int j = 0; j < 2; j++) {
                for (int i = 0; i < 2; i++) {
                    vec2 t = i0 + vec2(float(i), float(j));
                    if (t.x < 0.0 || t.y < 0.0 || t.x >= hsz.x || t.y >= hsz.y) {
                        continue;
                    }
                    vec2 tuv = ssgi_tex((t + 0.5) / hsz.xy, cam);
                    vec4 hm = textureLod(sampler2D(histmeta_tex, smp), tuv, 0.0);
                    if (hm.a < 0.5 || abs(hm.r - zexp) > p.z * abs(zexp) + 0.02 || dot(ssgi_oct_decode(hm.gb), np) < 0.8) {
                        continue;
                    }
                    float w = (i == 0 ? 1.0 - f.x : f.x) * (j == 0 ? 1.0 - f.y : f.y);
                    sum += textureLod(sampler2D(hist_tex, smp_lin), tuv, 0.0) * w;
                    slen += hm.a * w;
                    wsum += w;
                }
            }
            if (wsum > 0.01) {
                vec4 reach = dev * 1.5 + mean * 0.02;
                vec4 hist = clamp(sum / wsum, mean - reach, mean + reach);
                len = min(floor(slen / wsum + 0.5) + 1.0, p.y);
                // The light around changed (a lamp that arrived): a short history again. The clamp alone lets a sparse light in
                // over many frames. Only where all nine texels are of this surface: the history's reads do not choose, so at an
                // edge they would take the light of what is beside it for a change.
                // The history around the same place: four bilinear reads, each the corner between four texels.
                vec3 before = vec3(0.0);
                for (int k = 0; k < 4; k++) {
                    vec2 corner = vec2(float(k & 1), float(k >> 1)) - 0.5;
                    vec2 was = clamp(h + corner, vec2(0.0), hsz.xy - 1.0);
                    before += textureLod(sampler2D(hist_tex, smp_lin), ssgi_tex((was + 0.5) / hsz.xy, cam), 0.0).rgb;
                }
                float was_light = dot(before * 0.25, vec3(0.3333));
                float is_light = dot(mean.rgb, vec3(0.3333));
                if (count > 8.5 && abs(was_light - is_light) > 0.5 * max(was_light, is_light) + 0.01) {
                    len = min(len, 4.0);
                }
                result = mix(hist, cur, 1.0 / len);
            }
        }
    }
    frag_color = result;
    frag_meta = vec4(c.r, c.g, c.b, len);
}
@end

@fs fs_blur
layout(binding=2) uniform texture2D cur_tex;
layout(binding=3) uniform texture2D meta_tex;
layout(binding=0) uniform sampler smp;
layout(binding=1) uniform ssgi_blur_params {
    vec4 cam;       // see ssao.glsl
    vec4 lean;
    vec4 sz;        // xy = size of this image, zw = size of the prepass image
    vec4 p;         // x = prepass pixels per texel, y = tolerance off the plane (fraction of the depth), zw = the axis in texels
};
in vec2 uv;
out vec4 frag_color;
@include_block ssgi_common

void main() {
    frag_color = vec4(0.0);
    vec2 texel = floor(ssgi_tex(uv, cam) * sz.xy);
    vec2 psz = sz.zw;
    vec4 mc = textureLod(sampler2D(meta_tex, smp), ssgi_tex((texel + 0.5) / sz.xy, cam), 0.0);
    if (mc.a < 0.5) {
        return;
    }
    vec3 Pc = ssgi_view_pos((min(texel * p.x, psz - 1.0) + 0.5) / psz, mc.r, cam, lean);
    vec3 nc = ssgi_oct_decode(mc.gb);
    float sigma = mc.r * p.y;
    vec4 sum = vec4(0.0);
    float wsum = 0.0;
    for (int k = -2; k <= 2; k++) {
        vec2 t = texel + p.zw * float(k);
        if (t.x < 0.0 || t.y < 0.0 || t.x >= sz.x || t.y >= sz.y) {
            continue;
        }
        vec2 tuv = ssgi_tex((t + 0.5) / sz.xy, cam);
        vec4 mt = textureLod(sampler2D(meta_tex, smp), tuv, 0.0);
        if (mt.a < 0.5) {
            continue;
        }
        float w = 1.0;
        if (k != 0) {
            vec3 Pn = ssgi_view_pos((min(t * p.x, psz - 1.0) + 0.5) / psz, mt.r, cam, lean);
            w = ssgi_plane_weight(Pc, nc, Pn, sigma) * pow(max(dot(nc, ssgi_oct_decode(mt.gb)), 0.0), 8.0);
        }
        // The ends of the five taps weigh half: together they are one tap of the 4-texel period of the noise.
        w *= (k == 2 || k == -2 ? 0.5 : 1.0);
        sum += textureLod(sampler2D(cur_tex, smp), tuv, 0.0) * w;
        wsum += w;
    }
    frag_color = sum / max(wsum, 0.0001);
}
@end

@fs fs_upsample
layout(binding=2) uniform texture2D cur_tex;
layout(binding=3) uniform texture2D meta_tex;
layout(binding=0) uniform texture2D pre_tex;
layout(binding=7) uniform texture2D alb_tex;
layout(binding=8) uniform texture2D mat_tex;
layout(binding=1) uniform texture2D scene_tex;
layout(binding=0) uniform sampler smp;
layout(binding=1) uniform ssgi_upsample_params {
    vec4 cam;       // see ssao.glsl
    vec4 lean;
    vec4 sz;        // xy = size of the reduced images, zw = size of the prepass image
    vec4 p;         // x = prepass pixels per texel, y = intensity, z = tolerance off the plane, w = 1 when the ambient occlusion darkens
    vec4 rect;      // xy = the camera's rectangle in the picture, zw = size of the picture
    vec4 amb;       // rgb = the constant ambient light, w = 1: the sky's spherical harmonics replace it
    vec4 flash;     // x = the gain of a lightning flash on the ambient light
    vec4 to_world0; // rows of the rotation from view space to the world
    vec4 to_world1;
    vec4 to_world2;
    vec4 fog;       // the scene's fog of the lit shader: x = density (0: none), y, z = start and end, w = 1 for the linear fog
};
layout(location=0) in vec2 uv;
layout(location=1) flat in vec3 sh[9];
out vec4 frag_color;
@include_block ssgi_common
@include_block fa_sh

// What the scene's fog left of a surface's light `dist` metres from the camera (the lit shader's formula for an opaque mesh).
float ssgi_fog_left(float dist) {
    if (fog.x <= 0.0) {
        return 1.0;
    }
    if (fog.w > 0.5) {
        return 1.0 - clamp((dist - fog.y) / max(fog.z - fog.y, 0.0001), 0.0, 1.0);
    }
    float tau = fog.x * dist;
    return exp(-clamp(tau * tau, 0.0, 80.0));
}

// The ambient light for a world normal, as the lit shader reads it (fa_ambient_light without the reflection probes' share).
vec3 ssgi_ambient(vec3 n) {
    vec3 a = amb.rgb;
    if (amb.w > 0.5) {
        vec3 c[9];
        for (int k = 0; k < 9; k++) {
            c[k] = sh[k];
        }
        a = fa_sh_eval(c, n);
    }
    return a * flash.x;
}

void main() {
    frag_color = vec4(0.0);
    vec2 psz = sz.zw;
    vec2 pix = floor(ssgi_tex(uv, cam) * psz);
    vec2 puv = (pix + 0.5) / psz;
    vec4 c = textureLod(sampler2D(pre_tex, smp), ssgi_tex(puv, cam), 0.0);
    if (c.a < 0.5) {
        return;
    }
    vec4 mat = textureLod(sampler2D(mat_tex, smp), ssgi_tex(puv, cam), 0.0);
    if (mat.a < 0.5 || mat.b > 0.75) {
        return;                                     // not in the G-buffer, or unlit: it takes no light
    }
    float occlusion = clamp(1.0 - 2.0 * mat.b, 0.0, 1.0);  // of the material
    vec3 albedo = textureLod(sampler2D(alb_tex, smp), ssgi_tex(puv, cam), 0.0).rgb * (1.0 - mat.g);
    vec3 Pc = ssgi_view_pos(puv, c.r, cam, lean);
    vec3 nc = ssgi_oct_decode(c.gb);
    float sigma = c.r * p.z;
    vec2 qp = pix / p.x;
    vec2 i0 = floor(qp);
    vec2 f = qp - i0;
    vec4 sum = vec4(0.0);
    float wsum = 0.0;
    int around = p.x > 1.5 ? 2 : 1;                  // at full resolution the texel under the pixel is the pixel's own
    for (int j = 0; j < around; j++) {
        for (int i = 0; i < around; i++) {
            vec2 t = clamp(i0 + vec2(float(i), float(j)), vec2(0.0), sz.xy - 1.0);
            float wb = (i == 0 ? 1.0 - f.x : f.x) * (j == 0 ? 1.0 - f.y : f.y);
            vec2 tuv = ssgi_tex((t + 0.5) / sz.xy, cam);
            vec4 mt = textureLod(sampler2D(meta_tex, smp), tuv, 0.0);
            if (mt.a < 0.5) {
                continue;
            }
            vec3 Pn = ssgi_view_pos((min(t * p.x, psz - 1.0) + 0.5) / psz, mt.r, cam, lean);
            float w = (wb + 0.001) * ssgi_plane_weight(Pc, nc, Pn, sigma) *
                      pow(max(dot(nc, ssgi_oct_decode(mt.gb)), 0.0), 8.0);
            sum += textureLod(sampler2D(cur_tex, smp), tuv, 0.0) * w;
            wsum += w;
        }
    }
    if (wsum <= 0.0000001) {
        return;
    }
    vec4 gi = sum / wsum;
    vec3 world = vec3(dot(to_world0.xyz, nc), dot(to_world1.xyz, nc), dot(to_world2.xyz, nc));
    vec3 delta = gi.rgb * p.y;
    if (p.w < 0.5) {
        delta -= ssgi_ambient(world) * clamp(gi.a * p.y, 0.0, 1.0);
    }
    delta *= albedo * (occlusion * ssgi_fog_left(length(Pc)));
    vec2 cuv = (rect.xy + pix + 0.5) / rect.zw;
    vec3 colour = textureLod(sampler2D(scene_tex, smp), ssgi_tex(cuv, cam), 0.0).rgb;
    frag_color = vec4(max(colour + delta, vec3(0.0)) - colour, 1.0);
}
@end

@fs fs_apply
layout(binding=2) uniform texture2D cur_tex;
layout(binding=0) uniform sampler smp;
layout(binding=1) uniform ssgi_apply_params {
    vec4 cam;       // see ssao.glsl
    vec4 sz;        // xy = size of the delta image, z = 1 for the positive part, -1 for the negative one, 0 for both (a float target)
};
in vec2 uv;
out vec4 frag_color;
@include_block ssgi_common

void main() {
    vec2 pix = floor(ssgi_tex(uv, cam) * sz.xy);
    vec3 d = textureLod(sampler2D(cur_tex, smp), ssgi_tex((pix + 0.5) / sz.xy, cam), 0.0).rgb;
    frag_color = vec4(sz.z == 0.0 ? d : max(d * sz.z, vec3(0.0)), 0.0);
}
@end

@program levels vs fs_levels
@program trace vs fs_trace
@program temporal vs fs_temporal
@program blur vs fs_blur
@program upsample vs_upsample fs_upsample
@program apply vs fs_apply
