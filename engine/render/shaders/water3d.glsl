// The Water component's programs (M109, docs/rendering/RENDERING_3D_WATER.md): the mesh template (mesh_common.glsl) with a vertex() that
// displaces every vertex of a grid, a ribbon or a model by the Gerstner waves of water_waves.glsl, and a surface() that shades the water
// (the colour from the view angle, the sky and probe reflection and the sun glint of the engine's own lighting, foam from the jacobian of the
// waves) and, where the frame has the scene depth, what the water does with what is under it: the depth colour and the absorption of the
// colours, the refraction of the picture behind, the foam of the shore and the caustics on the bottom. Drawn in the blended phase of the mesh
// pass (engine/render/src/renderer_water.h). Compiled with FA_HAS_VERTEX (the `// shdc-defines:` line below; tools/shaders/compile_shaders.sh
// passes it to sokol-shdc).
// shdc-defines: FA_HAS_VERTEX
//
// Per draw (the material block, binding 4 in the vertex stage and 5 in the fragment stage: the SAME layout, 65 + 9 vec4):
//   fa_water_pack[65]  the waves, as pack_water_waves() writes them (water_waves.glsl). The phase of each wave is already moved to the
//                      anchor of the draw (below), and the level (vec4 0, w) is 0: the still level is the vertex's own height
//   fa_w0              x = the clock (water_wrap_time), y = 1 when the surface is flat at the level z (a Water of shape mesh: the model's heights are
//                      ignored and its faces that look down are not drawn), z = the still level in world metres (read when y = 1),
//                      w = how many waves the fragment stage sums (all of them at the full quality tier, fewer on a cheaper one)
//   fa_w1              xy = the anchor: a whole number of metres near the draw. The waves are evaluated at the REST position minus the
//                      anchor, so far from the origin the phase keeps its precision (the wave phases include the anchor's share);
//                      z = Water.reflection, w = Water.foamAmount
//   fa_w2, fa_w3, fa_w4  the shallow colour, the deep colour and the foam colour (rgb, in the colour space of the scene)
//   fa_w5              rgb = Water.absorption (1/m), w = Water.clarity (m)
//   fa_w6              x = Water.shoreFoamWidth (m), y = Water.refraction, z = Water.caustics
//   fa_w7, fa_w8       the sun: the direction toward it (xyz) and the colour of its light times its intensity (rgb; black = no sun), set per
//                      frame by the renderer; the caustics follow it
//
// What is under the water (W2a). The frame gives the fragment stage, only when it could make them (fa_tr_a.w, fa_tr_b.w, below):
//   fa_water_depth_tex (view 6, the first material texture)  the depth prepass: r = the view depth along the camera's axis, a = 1 on a mesh
//   fa_screen_tex (view 28)                                  the atlas of the opaque picture (renderer_xmit.h), level 0 at (0, 0)
//   fa_tr_b.w = 1 when the depth is bound: the surface knows how thick the water is, colours it by that, fades its edge and carries foam on
//                the shore. 0 = the look without depth (also seen from below the surface: the underwater view is not drawn yet)
//   fa_tr_a.w = 1 when the picture is bound too: the surface shows the picture behind it (refracted, tinted by the absorption and lit by
//                the caustics) with the water's own colour over it; 0 = the picture behind shows through the blend alone
@module water3d

@include water_waves.glsl

@block fa_user
#ifdef GL_VERTEX_SHADER
layout(binding=4) uniform fa_material_vs {
    vec4 fa_water_pack[65];
    vec4 fa_w0; vec4 fa_w1; vec4 fa_w2; vec4 fa_w3; vec4 fa_w4; vec4 fa_w5; vec4 fa_w6; vec4 fa_w7; vec4 fa_w8;
};
#else
layout(binding=5) uniform fa_material {
    vec4 fa_water_pack[65];
    vec4 fa_w0; vec4 fa_w1; vec4 fa_w2; vec4 fa_w3; vec4 fa_w4; vec4 fa_w5; vec4 fa_w6; vec4 fa_w7; vec4 fa_w8;
};
layout(binding=6) uniform texture2D fa_water_depth_tex;
@image_sample_type fa_water_depth_tex unfilterable_float
#endif
@include_block fa_water_waves

#ifdef GL_VERTEX_SHADER
void vertex(inout VertexData v) {
    vec2 rest = v.world_pos.xz - fa_w1.xy;
    FaWaterSum w = fa_water_waves(rest, fa_w0.x);
    float level = fa_w0.y > 0.5 ? fa_w0.z : v.world_pos.y;
    bool down = fa_w0.y > 0.5 && v.world_normal.y < -0.01;  // a face of a flattened model that looks down (the bottom of a box)
    v.world_pos = vec3(v.world_pos.x + w.disp.x, level + w.disp.y, v.world_pos.z + w.disp.z);
    v.world_normal = fa_water_normal(w);
    v.uv = rest;  // the rest position relative to the anchor: the fragment stage evaluates the waves again for its own normal and foam
    v.color = vec4(1.0, 1.0, 1.0, down ? 0.0 : 1.0);  // the fragment stage drops the faces that look down
}
#else
// ---- what is under the water (W2a) ----
// The screen position of a world point as the prepass and the atlas hold it (the same rows as the contact shadows and the transmission use):
// xy = uv in image rows, z = 1 when the point is in front of the camera and on the picture.
vec3 fa_wt_uv(vec3 p) {
    vec4 pw = vec4(p, 1.0);
    float ww = dot(fa_ct_vpw, pw);
    vec2 ndc = vec2(dot(fa_ct_vpx, pw), dot(fa_ct_vpy, pw)) / max(ww, 1e-4);
    vec2 uv = vec2(ndc.x * 0.5 + 0.5, fa_ct_a.y > 0.5 ? ndc.y * 0.5 + 0.5 : 0.5 - ndc.y * 0.5);
    bool inside = ww > 1e-4 && uv.x >= 0.0 && uv.x < 1.0 && uv.y >= 0.0 && uv.y < 1.0;
    return vec3(uv, inside ? 1.0 : 0.0);
}

// The prepass at uv: r = the view depth, a = 1 where an opaque mesh was drawn.
vec4 fa_wt_scene(vec2 uv) {
    ivec2 px = clamp(ivec2(uv * fa_ct_a.zw), ivec2(0), ivec2(fa_ct_a.zw) - 1);
    return texelFetch(sampler2D(fa_water_depth_tex, fa_shadow_smp), px, 0);
}

// The opaque picture (level 0 of the atlas) at uv, bilinear.
vec3 fa_wt_picture(vec2 uv) {
    vec2 p = clamp(uv, vec2(0.0), vec2(1.0)) * fa_ct_a.zw - 0.5;
    vec2 b = floor(p);
    vec2 f = p - b;
    ivec2 hi = ivec2(fa_ct_a.zw) - 1;
    ivec2 q = ivec2(b);
    vec3 a0 = texelFetch(sampler2D(fa_screen_tex, fa_shadow_smp), clamp(q, ivec2(0), hi), 0).rgb;
    vec3 a1 = texelFetch(sampler2D(fa_screen_tex, fa_shadow_smp), clamp(q + ivec2(1, 0), ivec2(0), hi), 0).rgb;
    vec3 a2 = texelFetch(sampler2D(fa_screen_tex, fa_shadow_smp), clamp(q + ivec2(0, 1), ivec2(0), hi), 0).rgb;
    vec3 a3 = texelFetch(sampler2D(fa_screen_tex, fa_shadow_smp), clamp(q + ivec2(1, 1), ivec2(0), hi), 0).rgb;
    return mix(mix(a0, a1, f.x), mix(a2, a3, f.x), f.y);
}

// The light patterns the waves throw on the bottom: a network of bright lines that drifts with the water's clock. 0..1, about 0.13 on average.
float fa_wt_caustics(vec2 p, float t) {
    vec2 q = p * 0.8;
    float c = 0.0;
    for (int k = 0; k < 3; k++) {
        float fk = float(k);
        q += 0.9 * vec2(sin(q.y * 1.3 + t * (0.9 + 0.3 * fk) + fk * 1.7), cos(q.x * 1.1 - t * (0.7 + 0.25 * fk) + fk * 2.3));
        float rx = 1.0 - abs(sin(q.x));
        float ry = 1.0 - abs(sin(q.y));
        c += 0.5 * (pow(rx, 4.0) + pow(ry, 4.0));
    }
    return c * (1.0 / 3.0);
}

void surface(in SurfaceInput i, inout Surface s) {
    if (fa_w0.y > 0.5 && i.vertex_color.a < 0.5) discard;
    FaWaterSum w = fa_water_waves_n(i.uv, fa_w0.x, int(fa_w0.w));
    vec3 n = fa_water_normal(w);
    if (!i.front_facing) n = -n;
    float ndv = clamp(dot(n, normalize(i.view_dir)), 0.0, 1.0);
    // Looking down through the water shows its shallow colour, along the surface the deep one; the sky and the sun come from the
    // lighting (the surface is a smooth dielectric of index 1.33, so the reflection grows toward the horizon by itself).
    float t = smoothstep(0.0, 1.0, 1.0 - ndv);
    vec3 colour = mix(fa_w2.rgb, fa_w3.rgb, t);
    float alpha = mix(0.7, 0.97, t);
    float foam = fa_water_foam(fa_water_jacobian(w)) * fa_w1.w;
    vec3 emission = vec3(0.0);
    // With the scene depth (the frame made the prepass; from below the surface the depth says nothing about the water).
    if (fa_tr_b.w > 0.5 && i.front_facing) {
        vec3 p = i.world_pos;
        bool ortho = dot(fa_ct_vpw.xyz, fa_ct_vpw.xyz) < 1e-8;
        vec3 rd = ortho ? fa_ct_fwd.xyz : normalize(p - fa_camera_pos.xyz);  // the view ray, from the camera through this fragment
        float cosz = max(dot(rd, fa_ct_fwd.xyz), 0.05);
        vec3 uvq = fa_wt_uv(p);
        float zs = dot(fa_ct_fwd.xyz, p) + fa_ct_fwd.w;  // the depth of the surface itself
        vec4 sc = uvq.z > 0.5 ? fa_wt_scene(uvq.xy) : vec4(0.0);
        bool hit = sc.a > 0.5;
        // The water between the surface and what is behind it: along the view ray, and straight down. Nothing behind (the sky, the edge of
        // the picture) is as deep as it gets.
        float len = hit ? max(sc.r - zs, 0.0) / cosz : 10000.0;
        vec3 pb = p + rd * min(len, 8.0);
        float below = hit ? max(-rd.y * len, 0.0) : 10000.0;
        float clarity = max(fa_w5.w, 0.05);
        float vis = exp(-3.0 * min(len, 1000.0) / clarity);       // how much of the bottom the water lets through
        vec3 absorbed = exp(-fa_w5.rgb * min(len, 1000.0));       // Beer-Lambert: each colour fades at its own rate
        float mixDeep = clamp(max(1.0 - vis, 0.6 * t), 0.0, 1.0);
        colour = mix(fa_w2.rgb, fa_w3.rgb, mixDeep);
        // The foam of the shore: a band of Water.shoreFoamWidth metres where the water thins out, pulsing with the waves.
        float width = fa_w6.x;
        float shore = 0.0;
        if (hit && width > 0.001) {
            float band = 1.0 - smoothstep(0.0, width, below);
            float pulse = 0.65 + 0.35 * sin(below * (12.566 / max(width, 0.05)) - fa_w0.x * 2.0 + w.disp.y * 4.0);
            shore = clamp(band * pulse * 1.3, 0.0, 1.0);
        }
        foam = max(foam, shore);
        float edge = hit ? smoothstep(0.0, 0.08, below) : 1.0;  // the water thins to nothing where it meets the shore
        if (fa_tr_a.w > 0.5) {
            // The picture behind, displaced by the slope of the surface (stylised: in metres the bottom point moves sideways by the normal's
            // horizontal part times Water.refraction times the water's thickness, at most 4 m). A sample that lands on something in front of
            // the water, outside the picture or on another kind of pixel than the straight one (a mesh against the sky) keeps the straight uv.
            float bend = fa_w6.y * min(len, 4.0);
            vec3 uvr = fa_wt_uv(pb + vec3(n.x, 0.0, n.z) * bend);
            vec2 uv = uvq.xy;
            if (uvr.z > 0.5 && bend > 0.0) {
                vec4 sr = fa_wt_scene(uvr.xy);
                bool inFront = sr.a > 0.5 && sr.r < zs - 0.05;
                if (!inFront && (sr.a > 0.5) == hit) uv = uvr.xy;
            }
            vec3 bottom = fa_wt_picture(uv);
            // Caustics: light patterns on the bottom, from the sun through the waves; they fade with the depth.
            float sunUp = clamp(fa_w7.y, 0.0, 1.0);
            float sunLum = clamp(dot(fa_w8.rgb, vec3(0.2126, 0.7152, 0.0722)), 0.0, 1.5);
            if (hit && fa_w6.z > 0.0 && sunUp > 0.0) {
                float pattern = fa_wt_caustics(pb.xz, fa_w0.x);
                float fade = exp(-0.25 * below);
                bottom *= 1.0 + fa_w6.z * 3.0 * pattern * sunLum * sunUp * fade;
            }
            float f0 = 0.02 + 0.98 * pow(1.0 - ndv, 5.0);
            emission = bottom * absorbed * vis * (1.0 - f0);
            colour *= 1.0 - vis;
            alpha = edge;
        } else {
            alpha = mix(1.0 - vis * dot(absorbed, vec3(1.0 / 3.0)), 0.97, 0.5 * t) * edge;
            alpha = clamp(alpha, 0.05 * edge, 0.97);
        }
        alpha = mix(alpha, 1.0, shore);
        emission *= 1.0 - foam;
    }
    s.albedo = mix(colour, fa_w4.rgb, foam);
    s.alpha = mix(alpha, 1.0, foam);
    s.emission += emission;
    s.metallic = 0.0;
    s.roughness = mix(0.05, 0.7, foam);
    s.specular = clamp(fa_w1.z, 0.0, 1.0) * (1.0 - foam);
    s.ior = 1.33;
    s.occlusion = 1.0;
    s.normal = n;
}
#endif
@end

@include mesh_common.glsl

@program water vs fs
@program shadow shadow_vs shadow_fs
