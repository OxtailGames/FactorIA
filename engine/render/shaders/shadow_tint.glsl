// Shadows of what is not solid, without rays (M127.2). Two programs:
//
//   caster  draws the translucent casters (glass, blended meshes that ask for it) into the TRANSMITTANCE MAPS, one tile per shadow map of a
//           tinted light. rgb: the optical depth of everything the light goes through (-log of what a surface lets through, ADDED, so the
//           order of the draws does not matter); a: 1 - the depth of the first of them (MAXed), so what is in front of the glass is not tinted.
//   screen  writes, from the depth of the prepass and those maps, the image the lit pass reads for the traced shadows (rt_shadow_tint.metal):
//           the left half (view depth, 1 = the sun's map decides, 16777215 = the same for the local lights, 1 = written) and the right half
//           (the colour that reaches the pixel from the sun and from the local lights of the slots 1 to 3, packed RGB8; white = 16777215).
//
// The factors of a surface are the ones the shadow rays use (rt_media.msli, rt_glass_shadow; render::translucent_terms in C++).
// docs/design/ARCHITECTURE_SHADOW_TINT.md.
@module shadow_tint

@include shadow_common.glsl

@vs caster_vs
layout(binding=0) uniform caster_vs_params {
    mat4 light_vp;
    vec4 uv_scale;  // xy
    vec4 centre;    // xyz: the centre of the mesh's bounds, in its own space
};
layout(location=0) in vec3 pos;
layout(location=1) in vec4 inst_m0;
layout(location=2) in vec4 inst_m1;
layout(location=3) in vec4 inst_m2;
layout(location=4) in vec4 inst_m3;
layout(location=5) in vec2 uv0;
layout(location=6) in vec4 color0;
out vec3 v_world;
out vec2 v_uv;
out vec4 v_color;
out vec4 v_centre;  // xyz: the centre in the world; w: 1 for a mirrored instance
out float v_tint;   // the instance's tint, in the scene's colour space, as the meshes carry it (0 = white)
void main() {
    mat4 model = mat4(vec4(inst_m0.xyz, 0.0), vec4(inst_m1.xyz, 0.0), vec4(inst_m2.xyz, 0.0), vec4(inst_m3.xyz, 1.0));
    vec4 world = model * vec4(pos, 1.0);
    v_world = world.xyz;
    v_uv = uv0 * uv_scale.xy;
    v_color = color0;
    float side = dot(cross(inst_m0.xyz, inst_m1.xyz), inst_m2.xyz);
    v_centre = vec4((model * vec4(centre.xyz, 1.0)).xyz, side < 0.0 ? 1.0 : 0.0);
    v_tint = inst_m2.w;
    gl_Position = light_vp * world;
}
@end

// The particles of an emitter with castShadow: a quad per record, turned to face the light it shadows, six vertices and no
// mesh. caster_fs takes it from there (mode 3 a soft dot, 4 a textured square).
@vs particle_vs
layout(binding=0) uniform caster_vs_params {
    mat4 light_vp;
    vec4 uv_scale;  // unused
    vec4 centre;    // the light, as caster_fs_params.light
};
layout(location=0) in vec4 inst_m0;  // xyz: the particle; w: half its size
layout(location=1) in vec4 inst_m1;  // its colour and alpha, in the scene's colour space
layout(location=2) in vec4 inst_m2;  // the uv of its top left and bottom right corners
layout(location=3) in vec4 inst_m3;  // x, y: cos and sin of its turn; z: how many particles it stands for
out vec3 v_world;
out vec2 v_uv;
out vec4 v_color;
out vec4 v_centre;
out float v_tint;  // inst_m3.z
void main() {
    int id = gl_VertexIndex;
    vec2 corner = vec2(id == 1 || id == 2 || id == 4 ? 1.0 : -1.0, id == 2 || id == 4 || id == 5 ? 1.0 : -1.0);
    vec3 dir = centre.w > 0.5 ? normalize(inst_m0.xyz - centre.xyz + vec3(0.0, 1e-5, 0.0)) : normalize(centre.xyz);
    vec3 r = normalize(cross(dir, abs(dir.y) > 0.99 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0)));
    vec3 u = cross(r, dir);
    vec3 world = inst_m0.xyz +
                 ((r * inst_m3.x + u * inst_m3.y) * corner.x + (u * inst_m3.x - r * inst_m3.y) * corner.y) * inst_m0.w;
    v_world = world;
    v_uv = mix(inst_m2.xy, inst_m2.zw, vec2(corner.x * 0.5 + 0.5, 0.5 - corner.y * 0.5));
    v_color = inst_m1;
    v_centre = vec4(inst_m0.xyz, 0.0);
    v_tint = inst_m3.z;
    gl_Position = light_vp * vec4(world, 1.0);
}
@end

@fs caster_fs
layout(binding=0) uniform texture2D base_tex;
layout(binding=0) uniform sampler base_smp;
layout(binding=1) uniform caster_fs_params {
    vec4 factor;  // rgb: a sheet: what one surface lets through; a volume: the tint taken at the way in; a film: its colour. a: a film's opacity
    vec4 coef;    // rgb: a volume: absorption per metre; a: a volume: 1 - F0, at each face
    vec4 light;   // xyz: a point or spot light: its position; the sun: the unit vector its light travels along. w: 1 = a position
    vec4 mode;    // x: 0 a sheet, 1 a volume, 2 a film; y: what the film's texture needs (TextureAsset::tex_fix: 0 nothing, 1 decode, 2 encode)
};
in vec3 v_world;
in vec2 v_uv;
in vec4 v_color;
in vec4 v_centre;
in float v_tint;
out vec4 frag_color;

vec3 stc_linear(vec3 c) {
    return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}
vec3 stc_srgb(vec3 c) {
    return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), c));
}

void main() {
    vec3 tint = vec3(1.0);
    if (mode.x < 2.5 && v_tint >= 0.5) {
        int packed = 16777215 - clamp(int(v_tint), 0, 16777215);
        tint = vec3(float(packed >> 16), float((packed >> 8) & 255), float(packed & 255)) / 255.0;
    }
    float least = 1.0 / 1024.0;
    vec3 tau = vec3(0.0);
    if (mode.x > 2.5) {
        vec4 t = vec4(1.0);
        if (mode.x > 3.5) {
            t = texture(sampler2D(base_tex, base_smp), v_uv);
            if (mode.y > 1.5) { t.rgb = stc_srgb(t.rgb); } else if (mode.y > 0.5) { t.rgb = stc_linear(t.rgb); }
        } else {  // the soft dot (quad_common.glsl, mode 3); v_uv spans -1..1
            float e = clamp(1.0 - length(v_uv), 0.0, 1.0);
            t.a = e * e * (3.0 - 2.0 * e);
        }
        float a = clamp(t.a * v_color.a, 0.0, 1.0);
        if (a < 1.0 / 2048.0) { discard; }  // many faint particles make a thick cloud
        vec3 c = clamp(v_color.rgb * t.rgb, 0.0, 1.0);
        tau = -log(clamp((1.0 - a) * mix(vec3(1.0), c, a), least, 1.0)) * v_tint;
    } else if (mode.x > 1.5) {
        vec4 t = texture(sampler2D(base_tex, base_smp), v_uv);
        if (mode.y > 1.5) { t.rgb = stc_srgb(t.rgb); } else if (mode.y > 0.5) { t.rgb = stc_linear(t.rgb); }  // TextureAsset::tex_fix
        float a = clamp(factor.a * t.a * v_color.a, 0.0, 1.0);
        if (a < 1.0 / 255.0) { discard; }
        vec3 c = clamp(factor.rgb * t.rgb * v_color.rgb * tint, 0.0, 1.0);
        tau = -log(clamp((1.0 - a) * mix(vec3(1.0), c, a), least, 1.0));
    } else if (mode.x > 0.5) {
        bool front = gl_FrontFacing != (v_centre.w > 0.5);
        float d = light.w > 0.5 ? length(v_world - light.xyz) : dot(v_world, light.xyz);
        float d0 = light.w > 0.5 ? length(v_centre.xyz - light.xyz) : dot(v_centre.xyz, light.xyz);
        // the absorption between the two faces: -k (way in) + k (way out), measured from the centre so the numbers stay small
        tau = vec3(-log(clamp(coef.a, least, 1.0)));
        if (front) {
            tau += -log(clamp(factor.rgb * tint, least, 1.0)) - coef.rgb * (d - d0);
        } else {
            tau += coef.rgb * (d - d0);
        }
    } else {
        tau = -log(clamp(factor.rgb * tint, least, 1.0));
    }
    frag_color = vec4(tau, 1.0 - gl_FragCoord.z);
}
@end

@vs screen_vs
layout(location=0) in vec2 pos;
void main() {
    gl_Position = vec4(pos, 0.0, 1.0);
}
@end

@fs screen_fs
@include_block fa_cube_face
layout(binding=0) uniform texture2D pre_tex;
layout(binding=1) uniform texture2D maps_tex;
layout(binding=0) uniform sampler point_smp;
@image_sample_type pre_tex unfilterable_float
@image_sample_type maps_tex unfilterable_float
@sampler_type point_smp nonfiltering
layout(binding=0) uniform screen_params {
    mat4 inv_vp;        // of the camera the prepass was drawn with
    vec4 eye;           // xyz: the camera; w: how far the receiver is moved toward the light before the depths are compared (metres)
    vec4 fwd;           // xyz: the camera's forward axis; w: -dot(forward, camera)
    vec4 size;          // xy: the prepass in pixels; z: 1 = render targets start at the bottom (OpenGL)
    vec4 sun_dir;       // xyz: toward the sun; w: its cascades (0: the sun is not tinted)
    vec4 split;         // the view depth where each cascade ends
    mat4 sun_mat[4];    // world -> (texel x, texel y, depth) in the maps image
    vec4 sun_rect[4];   // the tile (x0, y0, x1, y1) in texels
    vec4 light_pos[3];  // the local light of slot 1 + i; w: its tiles (0 = none, 1 = spot, 6 = point)
    mat4 light_mat[18];
    vec4 light_rect[18];
};
out vec4 frag_color;

vec3 stt_tap(ivec2 p, float z) {
    vec4 m = texelFetch(sampler2D(maps_tex, point_smp), p, 0);
    if (m.a <= 0.0 || z <= 1.0 - m.a) { return vec3(1.0); }  // nothing there, or the receiver is in front of it
    return exp(-max(m.rgb, vec3(0.0)));
}

// What gets through at `at` (texels and depth) of the tile `rect`: the four texels around it, mixed (a soft edge).
vec3 stt_through(vec3 at, vec4 rect) {
    if (at.x < rect.x || at.y < rect.y || at.x >= rect.z || at.y >= rect.w) { return vec3(1.0); }
    vec2 q = at.xy - 0.5;
    vec2 base = floor(q);
    vec2 f = q - base;
    ivec2 lo = ivec2(rect.xy), hi = ivec2(rect.zw) - 1;
    ivec2 p0 = clamp(ivec2(base), lo, hi), p1 = clamp(ivec2(base) + 1, lo, hi);
    vec3 a = mix(stt_tap(p0, at.z), stt_tap(ivec2(p1.x, p0.y), at.z), f.x);
    vec3 b = mix(stt_tap(ivec2(p0.x, p1.y), at.z), stt_tap(p1, at.z), f.x);
    return mix(a, b, f.y);
}

// The colour as the lit pass unpacks it (fa_rt_unpack); white = no tint.
float stt_pack(vec3 c) {
    if (min(c.r, min(c.g, c.b)) >= 254.5 / 255.0) { return 16777215.0; }
    vec3 u = floor(clamp(c, 0.0, 1.0) * 255.0 + 0.5);
    return u.r + u.g * 256.0 + u.b * 65536.0;
}

vec3 stt_sun(vec3 world, float depth) {
    int n = int(sun_dir.w + 0.5);
    vec3 moved = world + sun_dir.xyz * eye.w;
    for (int c = 0; c < 4; c++) {
        float last = c == 0 ? split.x : (c == 1 ? split.y : (c == 2 ? split.z : split.w));
        if (c >= n || depth > last) { continue; }
        vec4 q = sun_mat[c] * vec4(moved, 1.0);
        vec4 rect = sun_rect[c];
        if (q.x >= rect.x && q.y >= rect.y && q.x < rect.z && q.y < rect.w) { return stt_through(q.xyz, rect); }
    }
    return vec3(1.0);
}

vec3 stt_local(int s, vec3 world) {
    vec4 lp = light_pos[s];
    if (lp.w < 0.5) { return vec3(1.0); }
    vec3 toLight = lp.xyz - world;
    float dist = length(toLight);
    vec3 moved = world + toLight * (min(eye.w, 0.5 * dist) / max(dist, 1e-6));
    int i = s * 6 + (lp.w > 1.5 ? fa_cube_face(world - lp.xyz) : 0);
    vec4 q = light_mat[i] * vec4(moved, 1.0);
    if (q.w <= 1e-6) { return vec3(1.0); }
    return stt_through(q.xyz / q.w, light_rect[i]);
}

void main() {
    ivec2 px = ivec2(gl_FragCoord.xy);
    int w = int(size.x + 0.5);
    bool right = px.x >= w;
    if (right) { px.x -= w; }
    vec4 pre = texelFetch(sampler2D(pre_tex, point_smp), px, 0);
    if (pre.a < 0.5) {
        frag_color = vec4(0.0);
        return;
    }
    if (!right) {
        frag_color = vec4(pre.r, 1.0, 16777215.0, 1.0);
        return;
    }
    vec2 uv = (vec2(px) + 0.5) / size.xy;
    vec2 ndc = vec2(uv.x * 2.0 - 1.0, size.z > 0.5 ? uv.y * 2.0 - 1.0 : 1.0 - uv.y * 2.0);
    vec4 a = inv_vp * vec4(ndc, 0.0, 1.0);
    vec4 b = inv_vp * vec4(ndc, 0.5, 1.0);
    vec3 p0 = a.xyz / a.w, p1 = b.xyz / b.w;
    vec3 dir = p1 - p0;
    float t = (pre.r - (dot(fwd.xyz, p0) + fwd.w)) / dot(fwd.xyz, dir);
    vec3 world = p0 + dir * t;
    frag_color = vec4(stt_pack(stt_sun(world, pre.r)), stt_pack(stt_local(0, world)), stt_pack(stt_local(1, world)),
                      stt_pack(stt_local(2, world)));
}
@end

@program caster caster_vs caster_fs
@program particle particle_vs caster_fs
@program screen screen_vs screen_fs
