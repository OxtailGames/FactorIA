// The Water component's programs (M109, docs/rendering/RENDERING_3D_WATER.md): the mesh template (mesh_common.glsl) with a vertex() that
// displaces every vertex of a grid, a ribbon or a model by the Gerstner waves of water_waves.glsl, and a surface() that shades the water
// (the colour from the view angle, the sky and probe reflection and the sun glint of the engine's own lighting, foam from the jacobian of the
// waves). Drawn in the blended phase of the mesh pass (engine/render/src/renderer_water.h). Compiled with FA_HAS_VERTEX (the `// shdc-defines:`
// line below; tools/shaders/compile_shaders.sh passes it to sokol-shdc).
// shdc-defines: FA_HAS_VERTEX
//
// Per draw (the material block, binding 4 in the vertex stage and 5 in the fragment stage: the SAME layout, 65 + 5 vec4):
//   fa_water_pack[65]  the waves, as pack_water_waves() writes them (water_waves.glsl). The phase of each wave is already moved to the
//                      anchor of the draw (below), and the level (vec4 0, w) is 0: the still level is the vertex's own height
//   fa_w0              x = the clock (water_wrap_time), y = 1 when the surface is flat at the level z (a Water of shape mesh: the model's heights are
//                      ignored and its faces that look down are not drawn), z = the still level in world metres (read when y = 1),
//                      w = how many waves the fragment stage sums (all of them at the full quality tier, fewer on a cheaper one)
//   fa_w1              xy = the anchor: a whole number of metres near the draw. The waves are evaluated at the REST position minus the
//                      anchor, so far from the origin the phase keeps its precision (the wave phases include the anchor's share);
//                      z = Water.reflection, w = Water.foamAmount
//   fa_w2, fa_w3, fa_w4  the shallow colour, the deep colour and the foam colour (rgb, in the colour space of the scene)
// Nothing here reads the depth or the colour behind the water: the blended pass leaves that to a later pass (renderer_draw.cpp,
// "the water's second pass").
@module water3d

@include water_waves.glsl

@block fa_user
#ifdef GL_VERTEX_SHADER
layout(binding=4) uniform fa_material_vs {
    vec4 fa_water_pack[65];
    vec4 fa_w0; vec4 fa_w1; vec4 fa_w2; vec4 fa_w3; vec4 fa_w4;
};
#else
layout(binding=5) uniform fa_material {
    vec4 fa_water_pack[65];
    vec4 fa_w0; vec4 fa_w1; vec4 fa_w2; vec4 fa_w3; vec4 fa_w4;
};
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
    float foam = fa_water_foam(fa_water_jacobian(w)) * fa_w1.w;
    s.albedo = mix(colour, fa_w4.rgb, foam);
    s.alpha = mix(mix(0.7, 0.97, t), 1.0, foam);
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
