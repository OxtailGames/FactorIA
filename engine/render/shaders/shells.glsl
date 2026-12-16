// The programs of the Shells component (M111.5, docs/OUTDOORS.md "Shells"): fur, short grass and moss as layers of a mesh. The renderer
// (renderer_shells.cpp) draws the entity's mesh again once per layer as ONE instanced draw; each instance carries the layer's share of the
// height (fa_id0.x, 0..1). vertex() pushes the vertices out along the normal by that share of the height (and bends them with the gravity, the
// curl and the wind); surface() keeps only the pixels where a strand passes through the layer, so the stack reads as strands. The mesh template
// (mesh_common.glsl) does the rest as for any MeshRenderer: the prepass, the shadow maps, the lighting, the fog, the clustered lights and the
// motion vectors (alpha cutout: FA_ALPHA_CLIP). No texture is read (no sampler of its own, no texel loop).
//
// Compiled with FA_HAS_VERTEX, FA_INST_1 and FA_ALPHA_CLIP (the `// shdc-defines:` line below).
// shdc-defines: FA_HAS_VERTEX:FA_INST_1:FA_ALPHA_CLIP
//
// Per layer (instance data, one vec4): fa_id0.x = the layer's share of the height, (k + 1) / layers.
// Per draw (the material block, binding 4 in the vertex stage and 5 in the fragment stage; the same five vec4):
//   fa_s_a  xyz the root colour (scene colour space), w = height in metres
//   fa_s_b  xyz the tip colour, w = the thickness of a strand at its root (0.05..1)
//   fa_s_c  xyz the gravity (world metres at the tip), w = strands per UV unit
//   fa_s_d  x = the seed, y = curl (0..1), z = windStrength (metres), w = 0
//   fa_s_e  xyz the lean the scene's wind gives the tip (world metres, from the CPU), w = 0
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
    p += fa_s_e.xyz * ((1.0 + 0.15 * sin(tm * 3.1 + ph)) * t2);                                // the scene's wind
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
@program shadow shadow_vs shadow_fs
@program prepass prepass_vs prepass_fs
