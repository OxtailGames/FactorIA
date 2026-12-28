// The light loop of the mesh fragment shader and the glue to the custom-light hooks. Not compiled on its own: mesh_common.glsl
// @includes this file and includes its blocks where they are used.
//   fa_contact           the screen-space contact shadow of a light (M73.2c), included before fa_light_hooks.
//   fa_light_hooks       the shadowed light as the loop hands it to light(), and the lighting API of a "custom" material
//                        (fa_light_count(), fa_light(n, i), fa_light_unshadowed(), fa_light_shadow()); in fa_fs_light, after
//                        fa_light_data (light_data.glsl), fa_shadow_sun (shadow_common.glsl) and fa_light_shared.
//   fa_light_hooks_none  the same functions in the shadow and prepass fragment shaders, which have no lights (they only have to
//                        compile the snippet): fa_fs_nolight.
//   fa_light_loop        the standard loop, text included in the middle of main() of the main fragment shader (it uses main()'s
//                        locals: the surface s, the normal n, the view v, the geometric normal gn, lit and the BRDF terms). With
//                        FA_CUSTOM_LIGHT the snippet's light() takes the place of Cook-Torrance.
// M73.1 (clustered lights): the loop runs over this fragment's cluster, the directional lights and then the local lights whose
// sphere reaches the cluster, instead of every light of the frame; fa_light_count() and fa_light(n, i) are the same list. The
// contract the snippets see does not change (docs/design/ARCHITECTURE_RENDERING_LIGHTING.md).

// ---- Contact shadows (M73.2c; docs/design/ARCHITECTURE_SCREEN_EFFECTS.md) ----
// A short ray march in screen space from the fragment toward the light: the shadow map cannot show the dark line where a small object
// touches the surface under it, a depth ray of a few steps can. Each step projects a point of the ray to the screen (the rows
// fa_ct_vpx / vpy / vpw of the view-projection matrix, no inverse matrix) and compares its depth along the camera's forward axis with the
// prepass's at that pixel (view 28: r = linear view depth, a = 1 on an opaque mesh). A point that is behind the surface by more than the
// bias and less than the thickness is occluded. Per light: Light.contactShadowLength (metres, 0 = none), the y of the light's texel of
// the shadow region of the light data texture (light_data.glsl), whatever the light's index and the stride of the light table. A draw
// that takes none (fa_ct_a.x = 0: a blended mesh, a mesh that does not receive shadows, a frame with no prepass) skips all of it at
// the first branch.
@block fa_contact
const int FA_CONTACT_STEPS = 12;
// 1 = the light reaches the fragment, 0 = a contact shadow. `l` the unit direction to the light, `dist` the distance to it (any large
// number for a directional light), `gn` the geometric normal.
float fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist) {
    if (fa_ct_a.x < 0.5 || fa_shadow_lcfg.x < 0.5) { return 1.0; }
    float len = fa_light_texel(int(fa_shadow_lcfg.x + 0.5) - 1 + li).y;
    if (len <= 0.0) { return 1.0; }
    float cam_d = length(world - fa_camera_pos.xyz);
    float far_fade = 1.0 - smoothstep(0.5 * fa_ct_b.x, fa_ct_b.x, cam_d);
    if (far_fade <= 0.0) { return 1.0; }
    len = min(len, 0.9 * dist);  // never march past a point light
    // A few millimetres plus what a pixel of the prepass covers at this distance (a depth within that is the surface itself).
    float bias = 0.005 + 0.003 * cam_d;
    float thick = bias + 0.5 * len;
    vec3 origin = world + gn * bias;
    float jitter = fa_shadow_noise();  // interleaved gradient noise of the pixel: the same in every frame, so a still picture never shimmers
    float occ = 0.0;
    for (int k = 0; k < FA_CONTACT_STEPS; k++) {
        float f = (float(k) + jitter) / float(FA_CONTACT_STEPS);  // 0 .. 1 along the ray
        vec3 p = origin + l * (f * len);
        vec4 pv = vec4(p, 1.0);
        float w = dot(fa_ct_vpw, pv);
        if (w < 1e-4) { break; }  // behind the camera
        vec2 ndc = vec2(dot(fa_ct_vpx, pv), dot(fa_ct_vpy, pv)) / w;
        vec2 uv = vec2(ndc.x * 0.5 + 0.5, fa_ct_a.y > 0.5 ? ndc.y * 0.5 + 0.5 : 0.5 - ndc.y * 0.5);
        if (uv.x < 0.0 || uv.x >= 1.0 || uv.y < 0.0 || uv.y >= 1.0) { break; }  // off screen: nothing is known there
        ivec2 px = clamp(ivec2(uv * fa_ct_a.zw), ivec2(0), ivec2(fa_ct_a.zw) - 1);  // uv < 1 can still round up to the size
        vec4 scene = texelFetch(sampler2D(fa_screen_tex, fa_shadow_smp), px, 0);
        if (scene.a < 0.5) { continue; }  // no mesh at this pixel (the sky)
        float delta = (dot(fa_ct_fwd.xyz, p) + fa_ct_fwd.w) - scene.r;  // > 0: the point is behind the visible surface
        if (delta > bias && delta < thick) {
            // The shadow fades toward the end of the ray and toward the edge of the screen (the surface that hides it may be off screen).
            float edge = smoothstep(0.0, 0.05, min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y)));
            occ = max(occ, (1.0 - f * f) * edge);
        }
    }
    return 1.0 - occ * far_fade;
}
@end

@block fa_light_hooks
// How much of light li this fragment still takes in realtime (M73.4d). A light of another light channel than the mesh is not taken at
// all (M127.3: 0, fa_light_reaches). Else only a Baked light is ever reduced: its direct light is in the lightmap a lightmapped fragment
// reads (0) and in the light probes a covered dynamic fragment reads (1 - coverage: fa_pv_cover, fa_probe_sh[0].w). Without lightmap, probes and
// channels to test, every light keeps 1 without reading the light table. The channel test is written out here, behind that one branch
// and with one read of the texel: an early return of its own cost 0.2 ms a frame with no channel set (M5, 1080p, eight lights).
float fa_baked_keep(int li) {
    float keep = fa_lm.z > 0.5 ? 0.0 : (1.0 - clamp(fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);
    bool masked = fa_gi_px.y > 0.5;
    if (keep >= 1.0 && !masked) { return 1.0; }
    vec4 t3 = fa_light_texel(fa_light_base(li) + 3);
    if (masked && (int(t3.y + 0.5) & (int(fa_gi_px.y + 0.5) - 1)) == 0) { return 0.0; }
    return (keep < 1.0 && t3.w > 0.5) ? keep : 1.0;
}

// The cluster of the fragment (fa_cluster_begin, called at the start of main()): how many directional lights there are (they are
// lights 0 .. fa_cl_ndir - 1 of the table and belong to every cluster) and where the list of the local ones starts.
int fa_cl_ndir;
int fa_cl_slot;
int fa_cl_local;

void fa_cluster_begin(vec3 world_pos) {
    // The depth slope of the traced shadows' mask test (fa_rt_slope, mesh_common.glsl), once per fragment, here: the four pixels of the quad run this
    // together (main() calls it before any discard or per-pixel branch). The derivative is taken outside the `if` (a gradient inside flow control is
    // an error for fxc where it cannot prove the condition uniform); only the use of it depends on the draw reading a mask.
    float rt_depth = dot(fa_ct_fwd.xyz, world_pos) + fa_ct_fwd.w;
#ifdef FA_VIS_RESOLVE
    float rt_dd = abs(dot(fa_ct_fwd.xyz, fa_vis_ddx_world)) + abs(dot(fa_ct_fwd.xyz, fa_vis_ddy_world));  // no quad
#else
    float rt_dd = fwidth(rt_depth);
#endif
    if (fa_ct_b.y > 0.5 || fa_ct_b.w > 0.5) fa_rt_slope = min(1.5 * rt_dd, 0.1 * rt_depth);
    fa_cl_ndir = int(fa_cl_info.z);
    ivec2 c = fa_cluster_lookup(world_pos);
    fa_cl_slot = c.x;
    fa_cl_local = c.y;
}

// Light n (0 .. directional + local - 1) of this fragment's cluster as an index of the light table.
int fa_cl_light(int n) {
    if (n < fa_cl_ndir) { return n; }
    return fa_cluster_index(fa_cl_slot, n - fa_cl_ndir);
}

// The same with the shadow applied: the first light when it is directional has the sun's cascaded shadow map, a point or spot light
// that has a shadow map this frame (Light.castShadows, within the budget) its own one: what the engine's light loop hands to light().
// li is an index of the light table, gn the geometric normal. seen and coat are the normals of the lobes that will read the sample
// (the shading normal; the clear coat's, else the same again): a light behind both lights nothing, so no shadow is looked up for it
// and shadow stays 1. An area light reaches past its centre and is always looked up, and so is every light with shadow_always: lobes
// that see behind the surface (a leaf, hair) and a custom light().
LightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always) {
    float keep = fa_baked_keep(li);
    if (keep <= 0.0) {  // a Baked light whose direct light is in the lightmap or the probes this fragment reads: no light, no shadow lookup
        LightSample none;
        none.direction = vec3(0.0, 1.0, 0.0);
        none.color = vec3(0.0);
        none.attenuation = 0.0;
        none.shadow = 1.0;
        none.distance = 0.0;
        none.type = int(fa_light_type(li) + 0.5);
        return none;
    }
    LightSample ls = fa_light_sample_n(li, world_pos, gn);
    fa_rt_tint = vec3(1.0);  // a light with no shadow lookup takes no glass's colour, whatever the one before it left
    // The shadow debug views paint what was read, so they read as before (fa_shadow_eye.w).
    bool read = shadow_always || fa_light_is_area || fa_shadow_eye.w > 0.5 || dot(seen, ls.direction) > 0.0 ||
                dot(coat, ls.direction) > 0.0;
    if (read && ls.type == 0 && li == 0) {
        ls.shadow = fa_shadow_factor(gn, ls.direction);
        ls.color = ls.color * ls.shadow * fa_rt_tint;
    } else if (read && ls.type != 0 && ls.attenuation > 0.0) {
        ls.shadow = fa_shadow_local_rt(li, fa_light_texel(fa_light_base(li)).xyz, world_pos, gn, ls.direction);
        ls.color = ls.color * ls.shadow * fa_rt_tint;
    }
    // The standard loop takes a light's colour from the table, not from ls.color: the glass's colour goes with the cookie's factor.
    fa_light_tint = fa_light_tint * fa_rt_tint;
    if (read && fa_ct_a.x > 0.5 && ls.attenuation > 0.0) {  // the contact shadow multiplies into the light's own shadow term
        float c = fa_contact_shadow(li, world_pos, gn, ls.direction, ls.type == 0 ? 1.0e9 : ls.distance);
        ls.shadow *= c;
        ls.color = ls.color * c;
    }
    ls.attenuation *= keep;  // a Baked light at the edge of the probes: the part the probes do not hold
    ls.color *= keep;  // a custom light() reads color: it must not get the whole Baked light either
    return ls;
}

#ifdef FA_CUSTOM_LIGHT
// The lighting API of a "custom" material (docs/shaders/SHADERS_LIGHTING.md): usable from light(), ambient() and lighting().
// How many lights reach this fragment: the directional lights and the local lights of its cluster (the engine hands over at most
// 1024 lights per frame, the most relevant ones, directional first).
int fa_light_count() { return fa_cl_ndir + fa_cl_local; }
// Light n (0 .. fa_light_count() - 1) with the shadow applied, as light() receives it. A number outside the range gives a sample
// that lights nothing (color and attenuation 0, shadow 1).
LightSample fa_light(int n, in SurfaceInput i) {
    if (n < 0 || n >= fa_light_count()) { return fa_no_light(); }
    return fa_light_shadowed(fa_cl_light(n), i.world_pos, i.world_normal, i.world_normal, i.world_normal, true);
}
// Light n without the shadow map read: color has no shadow in it and shadow is 1; the way to treat the shadow apart.
LightSample fa_light_unshadowed(int n, in SurfaceInput i) {
    if (n < 0 || n >= fa_light_count()) { return fa_no_light(); }
    int li = fa_cl_light(n);
    float keep = fa_baked_keep(li);
    if (keep <= 0.0) { return fa_no_light(); }  // a baked light on a lightmapped fragment, or inside the probes
    LightSample ls = fa_light_sample_n(li, i.world_pos, i.world_normal);
    ls.attenuation *= keep;
    ls.color *= keep;
    return ls;
}
// The shadow of light n at this fragment: 1 lit, 0 in shadow (a value between at the edge of the shadow). The first light (n = 0) when
// it is directional has the sun's shadow, a point or spot light with a shadow map this frame its own; every other light gives 1. Every
// light with a contact shadow (Light.contactShadowLength) multiplies it in, whether it has a shadow map or not.
float fa_light_shadow(int n, in SurfaceInput i) {
    if (n < 0 || n >= fa_light_count()) { return 1.0; }
    int li = fa_cl_light(n);
    vec3 l;
    float dist = 1.0e9;
    float sh = 1.0;
    if (n == 0 && fa_cl_ndir >= 1) {
        l = normalize(fa_light_texel(0).xyz);
        sh = fa_shadow_factor(i.world_normal, l);
        sh *= dot(fa_rt_tint, vec3(0.2126, 0.7152, 0.0722));  // one number: the brightness the glass lets through
    } else if (li < fa_cl_ndir) {
        l = normalize(fa_light_texel(fa_light_base(li)).xyz);
    } else {
        vec3 lpos = fa_light_texel(fa_light_base(li)).xyz;
        vec3 d = lpos - i.world_pos;
        dist = length(d);
        l = d / max(dist, 1e-4);
        sh = fa_shadow_local_rt(li, lpos, i.world_pos, i.world_normal, l);
        sh *= dot(fa_rt_tint, vec3(0.2126, 0.7152, 0.0722));
    }
    if (fa_ct_a.x > 0.5) { sh *= fa_contact_shadow(li, i.world_pos, i.world_normal, l, dist); }
    return sh;
}
#endif
@end

@block fa_light_hooks_none
int fa_light_count() { return 0; }
LightSample fa_light(int n, in SurfaceInput i) { return fa_no_light(); }
LightSample fa_light_unshadowed(int n, in SurfaceInput i) { return fa_no_light(); }
float fa_light_shadow(int n, in SurfaceInput i) { return 1.0; }
@end

// The area lights (type 3 in the light table, shape in +6.w) of the engine's own standard lighting: the clipped polygon of the light
// integrated over the clamped cosine (the diffuse) and over the specular lobe (the LTC tables of the light atlas), with the point
// light's energy: far away the result is that of the point light of the same colour (ls.color without the LTC), near it grows with the
// angle the light covers up to the colour times 1 (the whole hemisphere). The light's colour is multiplied by s = (pi d^2 + A) / A,
// pi over the solid angle A / (d^2 + A / pi) the shape covers seen from its centre at distance d; the diffuse integral is a form
// factor (0..1, the cosine integral over pi) and the specular one carries the table's magnitude and Fresnel. A rectangle and a
// disc (an octagon of three convex quads of the same area) shine from their front only (the side `axis` points to); a tube
// (a rectangle that turns around its axis toward the shaded point) shines all around.
@block fa_area_light
#ifndef FA_CUSTOM_LIGHT
const float FA_OCT_C = 0.92387953;
const float FA_OCT_S = 0.38268343;

// Vertex j (0..7) of the octagon of a disc, at the angle (2j + 1) pi / 8 in the frame ex, ey around pc.
vec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey) {
    float cx = (j == 0 || j == 7) ? FA_OCT_C : ((j == 3 || j == 4) ? -FA_OCT_C : ((j == 1 || j == 6) ? FA_OCT_S : -FA_OCT_S));
    float sy = (j == 1 || j == 2) ? FA_OCT_C : ((j == 5 || j == 6) ? -FA_OCT_C : ((j == 0 || j == 3) ? FA_OCT_S : -FA_OCT_S));
    return pc + ex * cx + ey * sy;
}

// The two integrals of the shape over the polygon: x through the cosine (the diffuse form factor: the identity lobe), y through
// the lobe m (the specular one). A rectangle or a tube is one quad; the disc is an octagon of the circumscribed radius 1.0539 r
// (the area of the disc), as the fan v0 v1 v2 v3, v0 v3 v4 v5, v0 v5 v6 v7. One fa_ltc_quad in a loop over the lobes and the quads
// rather than a call per quad and per lobe: D3D's compiler inlines every call, and the eight copies of the clipped polygon that
// made took it about 40 s per program.
vec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey) {
    int quads = (shape < 0.5 || shape > 1.5) ? 1 : 3;
    vec2 sum = vec2(0.0);
    for (int k = 0; k < 2 * quads; k++) {
        bool lobe = k >= quads;
        int q = lobe ? k - quads : k;
        vec3 p0 = pc - ex - ey;
        vec3 p1 = pc + ex - ey;
        vec3 p2 = pc + ex + ey;
        vec3 p3 = pc - ex + ey;
        if (quads == 3) {
            p0 = fa_oct_vertex(0, pc, ex, ey);
            p1 = fa_oct_vertex(2 * q + 1, pc, ex, ey);
            p2 = fa_oct_vertex(2 * q + 2, pc, ex, ey);
            p3 = fa_oct_vertex(2 * q + 3, pc, ex, ey);
        }
        float f = fa_ltc_quad(lobe ? m : vec4(1.0, 0.0, 0.0, 1.0), p0, p1, p2, p3);
        if (lobe) {
            sum.y += f;
        } else {
            sum.x += f;
        }
    }
    return abs(sum);
}

// The light of the table li (an area light) shading the surface point: the radiance this light adds, attenuation (window) applied,
// without the shadow.
vec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv,
                   float window) {
    int base = fa_light_base(li);
    vec4 pos = fa_light_texel(base);
    vec3 col = fa_light_texel(base + 1).rgb;
    vec3 axis = normalize(fa_light_texel(base + 2).xyz);
    vec4 e4 = fa_light_texel(base + 4);
    vec4 e5 = fa_light_texel(base + 5);
    float shape = fa_light_texel(base + 6).w;
    vec3 rel = pos.xyz - world_pos;
    if (shape < 1.5 && dot(axis, rel) >= 0.0) { return vec3(0.0); }
    bool disc = shape > 0.5 && shape < 1.5;
    float grow = disc ? 1.0539 : 1.0;
    vec3 right = e4.xyz * (e4.w * grow);
    vec3 up = e5.xyz * (e5.w * grow);
    float area = disc ? FA_PI * e4.w * e4.w : 4.0 * e4.w * e5.w;
    if (shape > 1.5) {
        // A tube: the thickness runs across the axis and the line of sight.
        vec3 perp = cross(e4.xyz, -rel);
        float pl = dot(perp, perp);
        perp = pl > 1e-10 ? perp * inversesqrt(pl) : e5.xyz;
        up = perp * e5.w;
    }
    float scale = (FA_PI * dot(rel, rel) + max(area, 1e-6)) / max(area, 1e-6);
    vec3 t1 = fa_ltc_tangent(n, v);
    vec3 pc = fa_ltc_local(t1, n, rel);
    vec3 ex = fa_ltc_local(t1, n, right);
    vec3 ey = fa_ltc_local(t1, n, up);
    vec2 uv = fa_ltc_uv(roughness, ndv) * FA_LTC_SIZE;
    vec4 m = fa_atlas_fetch(uv);
    vec4 br = fa_atlas_fetch(uv + vec2(FA_LTC_SIZE, 0.0));
    vec2 forms = fa_area_forms(m, shape, pc, ex, ey);
    vec3 spec_color = f0 * br.x + (vec3(f90) - f0) * br.y;
    return (diffuse_color * forms.x + spec_color * forms.y) * col * (scale * window);
}

// The same with the layers of a material on (FaLayers, brdf_layers.glsl): the base layer is `base`, the LTC shading above (fa_area_shade
// with the layer's f90: diffuse and an isotropic GGX specular), scaled by what the coat lets through and by the sheen's albedo scaling;
// the sheen lobe and the coat's lobe are added as the point-light terms of the representative point of the emitter (`l`, the
// direction of fa_light_sample_n: the point of the emitter closest to the reflection ray of the geometric normal) with the point
// light's energy, and anisotropy is not applied. The coat's lobe uses the geometric normal, so the representative point is the right
// one for it.
vec3 fa_area_layers(in FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window) {
    vec3 result = base * (L.keep * (L.sheen_on ? L.sheen_scale : 1.0));
    vec3 h = normalize(l + v);
    float vdh = max(dot(v, h), 0.0);
    vec3 col = fa_light_rgb(li) * window;
    if (L.sheen_on) {
        float ndl = max(dot(n, l), 0.0);
        float ndh = max(dot(n, h), 0.0);
        result += L.sheen * col *
                  (fa_d_charlie(L.sheen_alpha, ndh) * fa_v_ashikhmin(ndl, ndv) * FA_PI * step(0.0001, ndl) * ndl * L.keep);
    }
    if (L.coat > 0.0) { result += col * fa_layers_coat(L, l, h, vdh); }
    return result;
}
#endif
@end

// The normal a light is shadowed with on a leaf (M111.2): the geometric normal `gn` faces the camera, so for a light on its far side the
// shadow lookup would start behind the leaf, in its own shadow. The flipped normal starts it on the near side of the light instead. A
// directional light's direction is the light table's, a local light's the one from the fragment to its position.
@block fa_leaf_shadow
#if !defined(FA_CUSTOM_LIGHT) && !defined(FA_SSS)
vec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn) {
    vec3 p = fa_light_texel(fa_light_base(li)).xyz;
    vec3 l = fa_light_type(li) < 0.5 ? normalize(p) : normalize(p - world_pos);
    return dot(gn, l) < 0.0 ? -gn : gn;
}
#endif
@end

@block fa_light_loop
        int count = fa_cl_ndir + fa_cl_local;
#if !defined(FA_CUSTOM_LIGHT) && !defined(FA_SSS)
        // M125.3b: with no local light left to the loop the image holds every one of them, and the loop does not walk the cluster.
        if (fa_gi_px.z > 1.5) { count = fa_cl_ndir; }
#endif
        for (int ln = 0; ln < count; ln++) {
            int li = fa_cl_light(ln);
            if (fa_baked_keep(li) <= 0.0) { continue; }  // Light.mode Baked on a lightmapped or probe-lit fragment (before any shadow lookup)
#if !defined(FA_CUSTOM_LIGHT) && !defined(FA_SSS)
            // M125.3b: the image of fa_rt_many holds the local lights that no loop has to do (LightData::looped).
            if (fa_gi_px.z > 0.5 && ln >= fa_cl_ndir && !fa_light_looped(li)) { continue; }
#endif
#ifdef FA_CUSTOM_LIGHT
            LightSample ls = fa_light_shadowed(li, i.world_pos, gn, gn, gn, true);
#elif defined(FA_SSS)
            LightSample ls = fa_light_shadowed(li, i.world_pos, gn, n, n, false);  // Lambert of the shading normal only
#else
            // The light through leaves (M111.2): a light behind the surface is shadowed from the near side of the leaf, the one it reaches
            // first (the leaf's own depth in the shadow map would hide the fragment from it otherwise). Only a surface that has
            // fa_leaf_a.x above 0 pays for it; a surface that does not keeps the geometric normal.
            vec3 sgn = gn;
            if (fa_leaf_a.x > 0.0 && fa_light_type(li) < 2.5) { sgn = fa_leaf_shadow_normal(li, i.world_pos, gn); }
            vec3 coat_n = lay.on && lay.coat > 0.0 ? lay.nc : n;
            bool behind = fa_leaf_a.x > 0.0 || (lay.on && lay.hair_on);  // lobes that see a light behind the surface
            LightSample ls = fa_light_shadowed(li, i.world_pos, sgn, n, coat_n, behind);
#endif
#ifdef FA_CUSTOM_LIGHT
            // lighting "custom": the snippet's light() takes the place of the Cook-Torrance term below.
            lit += light(i, s, ls);
#else
            vec3 l = ls.direction;
            float ndl = max(dot(n, l), 0.0);
            float atten = ls.attenuation * ls.shadow;
            vec3 h = normalize(l + v);
            float ndh = max(dot(n, h), 0.0);
            float vdh = max(dot(v, h), 0.0);
#ifdef FA_SSS
            // The subsurface variant (M73.5) keeps the diffuse term only: Lambert for every light kind (an area light through its
            // representative direction and attenuation), without the specular lobe and the material layers.
            lit += diffuse_color * (fa_light_rgb(li) * fa_light_tint) * (ndl * atten);
#else
            if (fa_light_is_area) {
                // An area light (M73.1b): the LTC polygon of the light, diffuse and specular, in place of the point-light terms;
                // on a layered material that is the base layer, with the coat and the sheen from the representative point. One
                // call of fa_area_shade for both (D3D's compiler inlines every call: fa_area_forms).
                vec3 area = fa_area_shade(li, i.world_pos, n, v, diffuse_color, f0, lay.on ? lay.f90 : 1.0, roughness, ndv, atten);
                if (lay.on) { area = fa_area_layers(lay, area, li, n, v, l, ndv, atten); }
                lit += area * fa_rt_tint;  // the LTC terms read the colour themselves
            } else if (lay.on) {
                // A material layer is set (clear coat, sheen, anisotropy, specular, ior): brdf_layers.glsl.
                lit += fa_layers_light(lay, diffuse_color, f0, n, v, l, h, ndl, ndv, ndh, vdh, alpha, a2) *
                       (fa_light_rgb(li) * fa_light_tint * atten);
            } else {
                // Cook-Torrance: GGX distribution, height-correlated Smith visibility (Karis' approximation), Schlick Fresnel.
                float dd = ndh * ndh * (a2 - 1.0) + 1.0;
                float d_ggx = a2 / (FA_PI * dd * dd);
                float vis = 0.5 / max(mix(2.0 * ndl * ndv, ndl + ndv, alpha), 1e-4);
                vec3 fres = f0 + (1.0 - f0) * pow(1.0 - vdh, 5.0);
                // Light colors are not divided by pi (a white light of intensity 1 lights a white diffuse surface to 1),
                // so the specular term carries the matching factor pi.
                vec3 spec = fres * (d_ggx * vis * FA_PI) * step(0.0001, ndl);
                lit += (diffuse_color + spec) * (fa_light_rgb(li) * fa_light_tint) * (ndl * atten);
            }
            if (fa_leaf_a.x > 0.0 && !fa_light_is_area) {
                // The light that passes through a leaf: this light is on the far side of the surface from the camera (n faces the camera),
                // tinted by the albedo and the leaf colour, strongest when the camera looks toward the light (fa_leaf_a.y: how fast it
                // dies off). The light's own shadow and attenuation are in atten.
                float back = clamp(-dot(n, l), 0.0, 1.0);
                if (back > 0.0) {
                    float toward = pow(clamp(dot(v, -l), 1e-4, 1.0), fa_leaf_a.y);
                    lit += diffuse_color * fa_leaf_b.rgb * (fa_light_rgb(li) * fa_light_tint) * (atten * back * toward * fa_leaf_a.x);
                }
            }
#endif
#endif
        }
@end
