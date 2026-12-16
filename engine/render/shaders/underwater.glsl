// FactorIA underwater view (M109-W2c): the picture of a camera that is under a Water, or at its surface, as seen through the water. Two
// programs, both drawing one full-screen triangle over ONE camera's rectangle of the picture (the prepass and the scratch image have the size
// of that rectangle, so uv runs 0..1 across the rectangle, as ssr.glsl):
//
//   fx     picture + prepass -> a scratch image of the camera's size: the picture seen through the water
//   copy   the scratch -> the camera's rectangle of the picture
//
// Every pixel's view ray is cut by the surface of the water, a horizontal plane at the height the CPU found at the camera (the waves
// there included): the part of the ray inside the water runs from the near plane to the opaque surface the prepass holds (the sky is
// far away: kFar), or, for a ray that rises, to where it leaves the water. Over that length L, in metres:
//
//   transmittance  T = exp(-(absorption + density) * L)           per channel: red goes first, then green
//   in-scatter     C = underwaterColor * light * (1 - exp(-density * L))
//   result         picture * T * lightAtHit + C
//
// `light` is the light that comes down from the surface: exp(-k * depth) at the middle of the path, `lightAtHit` the same, thinned by half,
// at the surface the ray ends on (what is lit down there gets less sun). Nothing is drawn above the surface: only the pixels whose ray
// STARTS under it (at the near plane) change, with a soft edge of about a pixel where the waterline crosses the screen (fwidth of the
// world height of the near-plane point), so a camera whose near plane dips through the surface sees the waterline and not a seam.
//
// The wobble moves where the picture and the prepass are read, by a sum of sines of the screen position and of the wrapped time `t.x` (0..1 =
// 64 s of the engine clock); every frequency in time is a whole number of turns per 64 s, so the wrap is seamless, and no random number is used.
//
// View space: the camera looks down -z; the prepass depth r is -z. The projection terms come from the camera's matrix (as ssr.glsl);
// `ax` are the world y components of the camera axes: the world height of the point at view depth d on the ray of pixel s is
// eye.y + d * (ax.x * v.x + ax.y * v.y + ax.z) with v the view-space direction of unit depth.
@module underwater

@vs vs
layout(binding=0) uniform underwater_vs_params {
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

// ---- fx: the picture seen through the water ---------------------------------------------------------------
@fs fs_fx
layout(binding=0) uniform texture2D tex_c;
layout(binding=1) uniform texture2D tex_p;
layout(binding=0) uniform sampler smp_lin;
layout(binding=1) uniform sampler smp_pt;
@image_sample_type tex_p unfilterable_float
@sampler_type smp_pt nonfiltering
layout(binding=1) uniform underwater_params {
    vec4 a;         // x = 1 when render targets are bottom-up (OpenGL), yz = the camera's rectangle in pixels, w = the near plane (view depth)
    vec4 rc;        // the rectangle of the source picture the pass covers (top-left, fractions of the picture): xy corner, zw size
    vec4 pa;        // the projection of the camera: P00, P11, P02, P12
    vec4 pb;        // P03, P13, P32, P33
    vec4 eye;       // xyz = the camera's world position, w = the world y of the surface at the camera
    vec4 ax;        // the y components of the camera axes in world space: right.y, up.y, forward.y; w = the wobble's amplitude (fraction of the picture)
    vec4 col;       // rgb = underwaterColor (in the scene's colour space), w = underwaterFogDensity (per metre)
    vec4 ab;        // rgb = absorption per metre and channel, w = k of the light that comes down (per metre of depth)
    vec4 t;         // x = the engine clock wrapped to 64 s as 0..1, yzw = 0
};
in vec2 uv;
out vec4 frag_color;

const float kFar = 10000.0;     // the view depth the sky counts as
const float kTwoPi = 6.2831853;

vec2 fl(vec2 s) { return vec2(s.x, mix(s.y, 1.0 - s.y, a.x)); }
vec2 game_uv(vec2 s) {
    vec2 h = 0.5 / max(a.yz, vec2(1.0));
    return fl(clamp(s, h, 1.0 - h) * rc.zw + rc.xy);
}

// The view-space direction of unit depth of the pixel at camera-local top-left uv `s`.
vec3 ray_dir(vec2 s) {
    vec2 ndc = vec2(s.x * 2.0 - 1.0, 1.0 - s.y * 2.0);
    float w = pb.w - pb.z;     // the clip w at z = -1: 1 for a perspective camera
    return vec3((ndc.x * w + pa.z - pb.x) / pa.x, (ndc.y * w + pa.w - pb.y) / pa.y, -1.0);
}
float world_dy(vec3 v) { return ax.x * v.x + ax.y * v.y + ax.z; }

void main() {
    vec2 s = fl(uv);
    // Where the near plane is under the surface: 1 under, 0 over, soft across about a pixel.
    float y0 = eye.y + a.w * world_dy(ray_dir(s));
    float soft = max(fwidth(y0) * 1.5, 1.0e-4);
    float under = clamp((eye.w - y0) / soft + 0.5, 0.0, 1.0);
    vec4 here = textureLod(sampler2D(tex_c, smp_lin), game_uv(s), 0.0);
    if (under <= 0.0) {
        frag_color = here;
        return;
    }
    // The wobble, scaled by how much of the pixel is under water.
    vec2 off = vec2(sin(kTwoPi * (7.0 * s.y + 48.0 * t.x)) + 0.5 * sin(kTwoPi * (19.0 * s.y - 32.0 * t.x)),
                    cos(kTwoPi * (9.0 * s.x + 80.0 * t.x)) + 0.5 * cos(kTwoPi * (23.0 * s.x + 64.0 * t.x)));
    vec2 s2 = clamp(s + off * (ax.w * under), vec2(0.0), vec2(1.0));
    vec4 pic = textureLod(sampler2D(tex_c, smp_lin), game_uv(s2), 0.0);
    vec4 pre = textureLod(sampler2D(tex_p, smp_pt), fl(s2), 0.0);
    float dEnd = pre.a > 0.5 ? pre.r : kFar;                   // the view depth the ray ends at
    vec3 v = ray_dir(s2);
    float dy = world_dy(v);
    float lo = a.w;
    float hi = dEnd;
    if (dy > 1.0e-5) hi = min(hi, (eye.w - eye.y) / dy);      // a rising ray leaves the water at the surface
    float len = max(hi - lo, 0.0) * length(v);                 // metres of water on the ray
    float depthMid = clamp(eye.w - (eye.y + 0.5 * (lo + hi) * dy), 0.0, 200.0);
    float depthHit = clamp(eye.w - (eye.y + hi * dy), 0.0, 200.0);
    float light = max(exp(-ab.w * depthMid), 0.03);
    float lightHit = max(exp(-0.5 * ab.w * depthHit), 0.1);
    vec3 trans = exp(-(ab.rgb + vec3(col.w)) * len);
    float scat = 1.0 - exp(-col.w * len);
    vec3 result = pic.rgb * trans * lightHit + col.rgb * (light * scat);
    frag_color = vec4(mix(here.rgb, result, under), here.a);
}
@end

// ---- copy: the scratch back into the camera's rectangle ---------------------------------------------------
@fs fs_copy
layout(binding=0) uniform texture2D tex_c;
layout(binding=0) uniform sampler smp_lin;
in vec2 uv;
out vec4 frag_color;
void main() {
    frag_color = textureLod(sampler2D(tex_c, smp_lin), uv, 0.0);
}
@end

@program fx vs fs_fx
@program copy vs fs_copy
