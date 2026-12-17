// The programs of the Shells component (M111.5, docs/OUTDOORS.md "Shells"): fur, short grass and moss as layers of a mesh. The renderer
// (renderer_shells.cpp) draws the entity's mesh again once per layer as ONE instanced draw; each instance carries the layer's share of the
// height (fa_id0.x, 0..1) and the world position of the entity (fa_id0.yzw, where the gusts of the wind are read). vertex() pushes the vertices
// out along the normal by that share of the height (and bends them with the gravity, the curl and the wind); surface() keeps only the pixels
// where a strand passes through the layer, so the stack reads as strands. The mesh template (mesh_common.glsl) does the rest as for any
// MeshRenderer: the prepass, the shadow maps, the lighting, the fog, the clustered lights and the motion vectors (alpha cutout:
// FA_ALPHA_CLIP). A skinned mesh (M111.5b) has the `_skin` variants of the three programs: the layers follow the joints of the entity's
// Animator, with the palette of the frame before for the motion vectors, as the template does for every skinned draw. No texture is read (no
// sampler of its own, no texel loop).
//
// The wind (M111.5b) is the three levels of the plants (mesh_common.glsl fa_wind_offset), with the same gust noise and sway
// (fa_wind_gust_k and fa_wind_sway, which FA_WIND_NOISE asks the template to place before this snippet): the scene's wind (fa_wind_a.xyz, fa_wind_b)
// leans the tips along its horizontal direction (level 1, the whole coat), the tips swing across it (level 2) and flutter (level 2), the
// weights growing with the square of the layer's height so the roots stay put. The level is the graphics preset's vegetationQuality (the CPU
// puts it in fa_s_e.y: cheap = 1, full = 2).
//
// Compiled with FA_HAS_VERTEX, FA_INST_1, FA_ALPHA_CLIP and FA_WIND_NOISE (the `// shdc-defines:` line below).
// shdc-defines: FA_HAS_VERTEX:FA_INST_1:FA_ALPHA_CLIP:FA_WIND_NOISE
//
// Per layer (instance data, one vec4): fa_id0.x = the layer's share of the height, (k + 1) / layers; fa_id0.yzw = the entity's world position.
// Per draw (the material block, binding 4 in the vertex stage and 5 in the fragment stage; the same five vec4):
//   fa_s_a  xyz the root colour (scene colour space), w = height in metres
//   fa_s_b  xyz the tip colour, w = the thickness of a strand at its root (0.05..1)
//   fa_s_c  xyz the gravity (world metres at the tip), w = strands per UV unit
//   fa_s_d  x = the seed, y = curl (0..1), z = windStrength (metres), w = 0
//   fa_s_e  x = Shells.sceneWind (0..4), y = the wind level (0 = none, 1 = the whole coat, 2 = also the swing and the flutter), zw = 0
@module shells

@block fa_user
#ifdef GL_VERTEX_SHADER
layout(binding=4) uniform fa_material_vs {
    vec4 fa_s_a; vec4 fa_s_b; vec4 fa_s_c; vec4 fa_s_d; vec4 fa_s_e;
};
#else
layout(binding=5) uniform fa_material {
    vec4 fa_s_a; vec4 fa_s_b; vec4 fa_s_c; vec4 fa_s_d; vec4 fa_s_e;
};
#endif

const float alphaCutoff = 0.5;

// The per-layer values, set from the instance buffer before vertex() / surface() run.
vec4 fa_id0;
void fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2) {
    fa_id0 = fa_d0;
}

#ifdef GL_VERTEX_SHADER
void vertex(inout VertexData v) {
    float t = fa_id0.x;
    float t2 = t * t;  // the strands bend more toward their tips: the roots stay put
    vec3 n = normalize(v.world_normal);
    vec3 tg = cross(n, vec3(0.0, 1.0, 0.0));
    if (dot(tg, tg) < 1e-4) tg = cross(n, vec3(1.0, 0.0, 0.0));
    tg = normalize(tg);
    vec3 bt = cross(n, tg);
    // A phase that follows the surface, so neighbouring strands move together.
    float ph = dot(v.object_pos, vec3(7.1, 3.7, 5.3));
    float tm = fa_time.x;
    vec3 p = v.world_pos + n * (fa_s_a.w * t) + fa_s_c.xyz * t2;
    p += tg * (sin(t * 9.4248 + ph) * fa_s_d.y * fa_s_a.w * 0.35 * t);                          // curl
    p += (tg * sin(tm * 1.7 + ph) + bt * (0.5 * cos(tm * 1.3 + ph * 1.3))) * (fa_s_d.z * t2);  // the component's own breeze
    // The scene's wind, as the plants read it: the lean along the wind with the gusts, the swing across it and the flutter of the tips.
    float amp = fa_s_d.z;  // metres: what moves the coat in all, which the swing and the flutter follow
    vec3 wind = fa_wind_a.xyz;
    vec2 dir = vec2(0.894, 0.447);
    if (fa_s_e.y > 0.5 && fa_s_e.x > 0.0 && dot(wind, wind) > 0.0) {
        vec3 origin = fa_id0.yzw;
        vec2 sw = wind.xz * (fa_wind_gust_k(origin, wind, tm) * fa_s_e.x);
        float sp = length(sw);
        if (sp > 0.0) {
            float s = fa_wind_sway(origin, 0.6, tm);
            float lean = min(sp * 0.02 * (1.0 + s / 3.0), 0.6 * fa_s_a.w);  // 0.02 m per m/s, at most 60% of the height
            dir = sw / sp;
            p += vec3(dir.x, 0.0, dir.y) * (lean * t2);
            amp += lean;
        }
    }
    if (fa_s_e.y > 1.5 && amp > 0.0) {
        float bw = 6.2831853 * 1.9 * tm + ph;  // the swing: across and along the lean, a medium frequency, the phase follows the surface
        p += vec3(dir.x * sin(bw) - dir.y * (0.5 * sin(1.37 * bw + 1.7)), 0.0, dir.y * sin(bw) + dir.x * (0.5 * sin(1.37 * bw + 1.7))) * (amp * 0.35 * t2);
        float lw = 6.2831853 * 4.4 * tm + dot(v.object_pos, vec3(7.1, 11.3, 5.7));  // the flutter: small and fast, a phase per vertex
        p += vec3(sin(lw), 0.5 * sin(1.31 * lw + 0.7), cos(0.93 * lw + 1.9)) * (0.1 * amp * t2);
    }
    v.world_pos = p;
}
#else
// Precision: `i.uv * density` reaches thousands and the hash multiplies and dots them, far beyond what fp16 holds (mediump, the default
// of a GLSL ES 3.00 fragment shader on Mali and Adreno): fract would be quantised and the strands would repeat or turn to noise. Every
// declaration of the hash and of surface() is highp; a test of shells_render_tests.cpp scans the generated glsl300es source and fails
// if one loses it. Do not write mediump or lowp here.
// Three hashes in 0..1 of a point (a cell and the seed).
highp vec3 fa_s_hash(highp vec3 p3) {
    p3 = fract(p3 * vec3(0.1031, 0.1030, 0.0973));
    p3 += dot(p3, p3.yxz + 33.33);
    return fract((p3.xxy + p3.yxx) * p3.zyx);
}

void surface(in SurfaceInput i, inout Surface s) {
    highp float t = fa_id0.x;
    highp vec2 g = i.uv * fa_s_c.w;
    highp vec2 cell = floor(g);
    highp vec2 f = fract(g) - vec2(0.5);
    highp vec3 h = fa_s_hash(vec3(cell, fa_s_d.x * 0.0137));
    highp float len = mix(0.35, 1.0, h.x);                   // each strand has its own length
    highp float r0 = fa_s_b.w * 0.5;                         // the radius at the root, in cells
    highp vec2 centre = (h.yz - vec2(0.5)) * (1.0 - fa_s_b.w);  // the strand stays inside its cell
    highp float r = r0 * (1.0 - t / len);                    // tapering to a point at its tip
    bool alive = t < len && length(f - centre) < r;
    s.alpha = alive ? 1.0 : 0.0;
    highp float shade = 0.85 + 0.3 * h.z;                    // a slight shade of its own
    s.albedo = mix(fa_s_a.rgb, fa_s_b.rgb, t) * shade;
    s.occlusion = mix(0.35, 1.0, t);                   // the light hardly reaches the roots
    s.normal = normalize(i.world_normal);
    s.roughness = 0.8;
    s.metallic = 0.0;
}
#endif
@end

@include mesh_common.glsl

@program shells vs fs
@program shells_skin vs_skin fs
@program shadow shadow_vs shadow_fs
@program shadow_skin shadow_vs_skin shadow_fs
@program prepass prepass_vs prepass_fs
@program prepass_skin prepass_vs_skin prepass_fs
