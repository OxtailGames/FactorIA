// FactorIA mesh template: the source of every mesh program, the engine's own and every custom material's
// (docs/design/CUSTOM_SHADERS.md). Not compiled on its own: a top file defines the @block fa_user (the material's
// uniforms, textures and snippet: void surface(in SurfaceInput i, inout Surface s) and, with FA_HAS_VERTEX defined,
// void vertex(inout VertexData v)), then `@include mesh_common.glsl` and declares the programs:
//   @program mesh vs fs                          (mesh.glsl does exactly this with an empty surface())
//   @program mesh_skin vs_skin fs
//   @program shadow shadow_vs shadow_fs
//   @program shadow_skin shadow_vs_skin shadow_fs
//   @program prepass prepass_vs prepass_fs
//   @program prepass_skin prepass_vs_skin prepass_fs
//
// Metallic-roughness PBR (Cook-Torrance GGX) with normal, metallic-roughness, occlusion and emissive maps, up to 32
// directional/point/spot lights, sky image-based lighting (a procedural environment built from the scene's sky and
// horizon colors, or the sky a sky material draws: its ambient light and reflection come from a baked cube), fog and an optional
// directional shadow map.
// Instanced: the model matrix of every instance comes from vertex buffer 1 (four vec4 columns, locations 5..8; 1..4 in
// the shadow pass, whose attributes must be contiguous). Skinned meshes use the _skin programs: joints and weights come
// from vertex buffer 2 (locations 9, 10; 5, 6 in the shadow pass).
// Vertex colors (glTF COLOR_0, MeshData.colors) are the fourth attribute of vertex buffer 0, four normalized bytes; a mesh
// without colors has white there. They multiply the base color in fa_standard_surface (rgb and alpha).
//
// alphaMode "clip" defines FA_ALPHA_CLIP: fs discards below alphaCutoff after surface(), and the shadow programs run
// surface() too (shadow_vs outputs the varyings, shadow_fs includes the fragment resources) to cut the same holes.
//
// The prepass programs draw the view-space linear depth and normal of the opaque meshes for the depth-based post effects (ambient
// occlusion, depth of field, fog, ...): vertex() and surface() run as in the main pass (a displaced vertex, a cutout, a normal map
// give the depth and normal the camera sees). The pass writes one RGBA float texel per pixel, see prepass_fs. There fa_light_vp
// holds the VIEW matrix (the shadow matrix is not used), fa_view_proj the camera's.
//
// Every engine identifier starts with fa_ (FA_ for constants), so "names starting with fa_ are the engine's" is the one
// rule a snippet follows. Uniform block bindings: vertex 0 fa_mesh_vs_params, 3 fa_skin (the first texel of the joint palette; 4 is left for the material's
// vertex-stage block); fragment 1 fa_mesh_fs_params (5 for the material). Views 0-5 and samplers 0-1 are
// the engine's, and so are views 14-15 and sampler 10 (the baked sky, fa_fs_head). A material texture is bound twice, so both stages can sample it (a sokol view slot belongs to one stage and
// sokol-shdc refuses one name in both): the fragment stage reads it at view 6.. and sampler 2.., the vertex stage at view 10..
// and sampler 6.. under the name fa_vs_<name> (the generator's #define makes the snippet write the plain name in both).
//
// Lighting "custom" defines FA_CUSTOM_LIGHT: the light loop below keeps choosing the lights, their attenuation and the shadow
// and calls the snippet's `vec3 light(in SurfaceInput i, in Surface s, in LightSample l)` once per light instead of
// Cook-Torrance; the ambient term is the snippet's `vec3 ambient(in SurfaceInput i, in Surface s, vec3 ambientColor)` when
// FA_HAS_AMBIENT is defined, else ambientColor * albedo * occlusion; the sky reflection is off unless the snippet adds it with
// fa_sky_light(). With FA_HAS_LIGHTING (the snippet defines `vec3 lighting(in SurfaceInput i, in Surface s)`) the loop and the
// ambient term are the snippet's too: it picks the lights with fa_light_count() and fa_light(n, i) and may add the sky.
// Emission and fog stay. The functions of the contract are declared before the snippet (the block fa_fs_light of the main
// fragment shader; the shadow and prepass fragment shaders get stubs, fa_fs_nolight).
//
// The lighting is split over three files this one @includes (docs/design/ARCHITECTURE_RENDERING_LIGHTING.md): light_data.glsl (the
// light uniform block and the read of one light; the full-shader template includes the same block), shadow_common.glsl (the shadow
// lookup, shared with the full-shader template) and light_loop.glsl (the standard loop and the custom-light hooks). All three are in
// the template hash of the mesh kind.
@include light_data.glsl
@include ltc.glsl
@include shadow_common.glsl
@include light_loop.glsl
@include brdf_layers.glsl
@include pv_read.glsl

// The snippet contract (docs/SHADERS.md).
@block fa_types
struct SurfaceInput {           // read-only, per fragment
    vec3 world_pos;
    vec3 world_normal;          // interpolated geometric normal, normalized, flipped on back faces
    vec4 world_tangent;         // xyz tangent, w handedness
    vec2 uv;                    // after MeshRenderer.uvScale
    vec4 vertex_color;          // the interpolated vertex color (glTF COLOR_0), white for a mesh without; already in the base color
    vec3 view_dir;              // surface -> camera, normalized
    bool front_facing;
};
struct Surface {                // what the lighting reads
    vec3 albedo;
    float alpha;
    vec3 normal;                // world space, normalized by the engine after surface()
    float metallic;
    float roughness;
    float occlusion;
    vec3 emission;
    // The material layers of M73.6 (docs/shaders/SHADERS_LIGHTING.md, "Material layers"): what the standard lighting reads, filled from
    // the MeshRenderer and the glTF material before surface(). The defaults draw as before.
    float clearcoat;            // 0..1 strength of the clear coat; 0 = none
    float clearcoat_roughness;  // 0..1 (the engine clamps it to 0.05..1)
    vec3 sheen_color;           // the cloth sheen's colour; black = none
    float sheen_roughness;      // 0..1 (clamped to 0.1..1)
    float anisotropy;           // -1..1: stretch of the highlight along the tangent (negative: across it); 0 = round
    float anisotropy_rotation;  // radians, turns the stretch direction around the normal
    float specular;             // 0..1 strength of the dielectric specular (1 = the usual 4% reflectance at ior 1.5)
    float ior;                  // 1..3 index of refraction: sets the dielectric reflectance at normal incidence
    vec3 specular_color;        // tint of the dielectric reflectance (KHR_materials_specular), white = none
    // Transmission and volume (M73.6b; glass, liquids): what the engine's own lighting reads; a "custom" lighting does not draw them.
    float transmission;         // 0..1: the share of the diffuse light that passes through the surface (and shows what is behind it); 0 = opaque
    float thickness;            // metres of the volume behind the surface: how far the light travels inside, bending it and tinting it
    vec3 attenuation_color;     // the colour the light has after travelling attenuation_distance inside the volume
    float attenuation_distance; // metres; 0 = the volume does not tint the light
    // Hair (M82; brdf_layers.glsl): two shifted highlights along the strand and a wrapped diffuse. The strand is the tangent turned by
    // anisotropy_rotation, or hair_flow in the tangent frame when that is not zero. 0 = off: the surface is shaded as before.
    float hair;                 // 0..1: how much the hair model replaces the GGX specular
    float hair_shift;           // -1..1: where the primary (white) highlight sits along the strand (negative = toward the root)
    float hair_secondary_shift; // -1..1: the same for the secondary highlight
    vec3 hair_secondary_color;  // linear colour of the secondary highlight
    float hair_wrap;            // 0..1: how far the diffuse light wraps past the terminator
    vec2 hair_flow;             // the strand direction (x along the tangent, y along the bitangent); (0, 0) = along the tangent
};
struct LightSample {            // light(): one light as the engine's light loop selected it (lighting "custom")
    vec3 direction;             // surface -> light, normalized (a directional light: the direction its light comes from)
    vec3 color;                 // the light's color times intensity times attenuation times shadow: what reaches the surface
    float attenuation;          // 1 for a directional light; for a point or spot light the range falloff (times the spot cone)
    float shadow;               // 1 = lit, 0 = in shadow (the shadow map of the first directional light; 1 for every other light)
    float distance;             // surface -> light distance in world units; 0 for a directional light
    int type;                   // 0 directional, 1 point, 2 spot
};
struct VertexData {             // vertex(): world space, after instancing and skinning
    vec3 world_pos;
    vec3 world_normal;
    vec4 world_tangent;
    vec2 uv;
    vec4 color;                 // the vertex color (white for a mesh without)
    vec3 object_pos;            // the model-space position (read-only by convention)
};

// A tangent-space normal (-1..1, e.g. a normal map texel * 2 - 1) to world space. On back faces the frame is built from
// the front-face normal and the result flipped, as the engine's own normal map does.
vec3 fa_tangent_normal(in SurfaceInput i, vec3 m) {
    vec3 gn = i.front_facing ? i.world_normal : -i.world_normal;
    vec3 t = normalize(i.world_tangent.xyz - gn * dot(gn, i.world_tangent.xyz));
    vec3 b = cross(gn, t) * i.world_tangent.w;
    vec3 n = normalize(t * m.x + b * m.y + gn * m.z);
    return i.front_facing ? n : -n;
}
@end

// Per-instance params and declared mesh channels. The generator defines FA_INST_1..3 (the vec4 of per-instance data the
// material's instanced params need) and FA_CH_UV1 / FA_CH_COLOR1 (the "vertexAttributes" it declares); a material with none
// of them gets exactly the attributes it always had. The extra vertex attributes follow the matrix (and the joints) of every
// program that runs vertex() or surface(): FA_X_BASE (9, 11 in the skinned programs) is the first, then the instance data
// (vertex buffer 3, one per instance), then uv1 and color1 (vertex buffers 4 and 5, per vertex). The varyings are `flat`: one
// value per instance reaches surface() unchanged, which loads it into the globals the generator declared (fa_instance_unpack).
@block fa_inst_flags
#if defined(FA_INST_3)
#define FA_NINST 3
#elif defined(FA_INST_2)
#define FA_NINST 2
#elif defined(FA_INST_1)
#define FA_NINST 1
#else
#define FA_NINST 0
#endif
@end

@block fa_inst_out
#if FA_NINST > 0
#define FA_INST_OUT
flat out vec4 fa_inst_v0;
#if FA_NINST > 1
flat out vec4 fa_inst_v1;
#endif
#if FA_NINST > 2
flat out vec4 fa_inst_v2;
#endif
#endif
@end

@block fa_inst_in
#if FA_NINST > 0
flat in vec4 fa_inst_v0;
#if FA_NINST > 1
flat in vec4 fa_inst_v1;
#endif
#if FA_NINST > 2
flat in vec4 fa_inst_v2;
#endif
#endif
@end

// The vertex attributes of the instance data and the declared channels; the vertex shader defines FA_X_BASE first and calls
// fa_inst_begin() before anything reads the params, vertex_uv1 or vertex_color1.
@block fa_extra_attrs
#if FA_NINST > 0
layout(location=FA_X_BASE) in vec4 fa_inst_d0;
#endif
#if FA_NINST > 1
layout(location=FA_X_BASE+1) in vec4 fa_inst_d1;
#endif
#if FA_NINST > 2
layout(location=FA_X_BASE+2) in vec4 fa_inst_d2;
#endif
// The engine's own mesh program (mesh.glsl's fa_user defines FA_LM_BUILTIN, and only the `vs` program defines FA_LM_PASS) always reads
// the uv1 buffer: the lightmap UV of a lightmapped entity, zeros otherwise. A custom material that declares "uv1" reads the same buffer
// (its uv1 is the lightmap UV on a lightmapped entity).
#if defined(FA_CH_UV1) || (defined(FA_LM_BUILTIN) && (defined(FA_LM_PASS) || defined(FA_WIND_VERTEX)))
#define FA_LM_ATTR
layout(location=FA_X_BASE+FA_NINST) in vec2 fa_attr_uv1;
#define FA_NUV1 1
#else
#define FA_NUV1 0
#endif
#ifdef FA_CH_COLOR1
layout(location=FA_X_BASE+FA_NINST+FA_NUV1) in vec4 fa_attr_color1;
#define FA_NCOL1 1
#else
#define FA_NCOL1 0
#endif

void fa_inst_begin() {
    fa_inst_tint = FA_INST_TINT;
#if FA_NINST == 1
    fa_instance_unpack(fa_inst_d0, vec4(0.0), vec4(0.0));
#elif FA_NINST == 2
    fa_instance_unpack(fa_inst_d0, fa_inst_d1, vec4(0.0));
#elif FA_NINST == 3
    fa_instance_unpack(fa_inst_d0, fa_inst_d1, fa_inst_d2);
#endif
#ifdef FA_INST_OUT
    fa_inst_v0 = fa_inst_d0;
#if FA_NINST > 1
    fa_inst_v1 = fa_inst_d1;
#endif
#if FA_NINST > 2
    fa_inst_v2 = fa_inst_d2;
#endif
#endif
#ifdef FA_CH_UV1
    vertex_uv1 = fa_attr_uv1;
#endif
#if defined(FA_LM_BUILTIN) && defined(FA_WIND_VERTEX)
    fa_wind_ch = fa_attr_uv1;  // the wind channel of the part, in the buffer of the lightmap UV (fa_wind_offset)
#ifndef FA_BUFFER_INST
    fa_wind_inst_a = fa_inst_m0.w;
    fa_wind_inst_b = fa_inst_m1.w;
#endif
#endif
#ifdef FA_CH_COLOR1
    vertex_color1 = fa_attr_color1;
#endif
}
@end

// The gust noise and the sway of the wind of the plants (M111.2b), shared by the engine's own plant programs (fa_wind_offset below) and by any
// program that wants the same wind: a material's program asks for them with FA_WIND_NOISE (shells.glsl does, the `// shdc-defines:` line), which
// places them before the snippet so its vertex() can call them. They read fa_wind_b (the gust amount and frequency) of fa_mesh_vs_params. The
// gust noise is the twin of wind_gust_noise of engine/scene/src/wind.cpp, with the same integer hash.
@block fa_wind_noise
float fa_wind_lattice(int i, int j, uint salt) {
    uint h = uint(i + 4194304) * 0x9E3779B1u ^ (uint(j + 4194304) + 0x7F4A7C15u) * 0x85EBCA6Bu ^ salt * 0xC2B2AE35u;
    h ^= h >> 16u;
    h *= 0x7FEB352Du;
    h ^= h >> 15u;
    h *= 0x846CA68Bu;
    h ^= h >> 16u;
    return float(h >> 8u) * (2.0 / 16777216.0) - 1.0;
}
float fa_wind_fade(float t) { return t * t * t * (t * (t * 6.0 - 15.0) + 10.0); }
float fa_wind_value_noise(float u, float v, uint salt) {
    float fu = floor(u), fv = floor(v);
    int iu = int(fu), iv = int(fv);
    float su = fa_wind_fade(u - fu), sv = fa_wind_fade(v - fv);
    float a = fa_wind_lattice(iu, iv, salt), b = fa_wind_lattice(iu + 1, iv, salt);
    float c = fa_wind_lattice(iu, iv + 1, salt), d = fa_wind_lattice(iu + 1, iv + 1, salt);
    float x0 = a + (b - a) * su, x1 = c + (d - c) * su;
    return x0 + (x1 - x0) * sv;
}
float fa_wind_gust_noise(vec3 position, vec3 direction, float time, float gust_frequency) {
    vec3 side = cross(position, direction);
    float u = clamp(time * gust_frequency - dot(position, direction) / 30.0, -1.0e6, 1.0e6);
    float v = clamp((side.y + side.z + 0.5 * side.x) / 20.0, -1.0e6, 1.0e6);
    float n = 0.65 * fa_wind_value_noise(u, v, 1u) + 0.35 * fa_wind_value_noise(2.3 * u + 17.1, 2.3 * v + 3.7, 2u);
    return clamp(n, -1.0, 1.0);
}
// The factor the gusts give the scene's wind `wind` (m/s) at the world position `origin` and the time `t`: 1 without gusts (fa_wind_b.x = 0) or
// without wind, else 1 + gust * noise, never below 0. WindField::at of engine/scene/src/wind.cpp, as the plants' sway reads it.
float fa_wind_gust_k(vec3 origin, vec3 wind, float t) {
    float speed = length(wind);
    if (fa_wind_b.x > 0.0 && speed > 0.0) return max(0.0, 1.0 + fa_wind_b.x * fa_wind_gust_noise(origin, wind / speed, t, fa_wind_b.y));
    return 1.0;
}
// The slow sway of a whole plant at the world position `origin`, -1..1, `freq` swings per second at the time `t` (foliage_sway of the CPU).
float fa_wind_sway(vec3 origin, float freq, float t) {
    float w = 6.2831853 * freq * t;
    float phase = 0.21 * origin.x + 0.17 * origin.z;
    return 0.75 * sin(w + phase) + 0.25 * sin(2.7 * w + 2.3 * phase + 1.0);
}
@end

// What the sway reads of the vertex and of the instance, apart so that the fetch of a cluster's vertex (mesh_cluster_data.glsl)
// can fill them before the sway is declared.
@block fa_wind_globals
vec2 fa_wind_ch = vec2(0.0);
float fa_wind_inst_a = -1.0, fa_wind_inst_b = -1.0;  // the instance's packed values (fa_inst_begin reads them from its matrix)
@end

// The sway itself, apart from the vertex stages' block: the visibility buffer of the mesh clusters (mesh_visbuf.glsl) moves the
// vertices it rasterizes and the corners it rebuilds with it, under its own uniforms. It needs fa_wind_noise before it and reads
// fa_time, fa_wind_a and fa_wind_b.
@block fa_wind_sway
// The wind of the plants (M111.2b), three levels the engine's own vertex stages apply (FA_WIND_VERTEX: `vs`, the shadow and the prepass variants
// of mesh_wind.glsl, the alphaMode "clip" programs of mesh_clip_wind.glsl and the cluster programs; a material's programs do not). The vertex channel (the part's COLOR_1, which the `tree` op fills:
// r = the trunk weight, g = the branch weight, b = the leaf weight, a = the phase of the branch) comes in the uv1 slot, packed by the renderer
// into two floats (r + 256 g, b + 256 a: exact integers); the instance's values (windStrength, windFrequency, windStiffness, sceneWind,
// branchWind, leafWind) come packed in the 4th row of its matrix (render_internal.h, pack_instance_wind). The gust noise is the twin of
// wind_gust_noise of engine/scene/src/wind.cpp, with the same integer hash.
float fa_wind_take(inout float v, float range) {
    float lo = mod(v, range);
    v = floor(v / range);
    return lo;
}
// The world-space displacement of the vertex at `position` of an instance drawn with `model`, at the time fa_time.x (the previous frame's in the
// prepass's second run): the sway of the whole plant (the trunk weight times what foliage_sway and foliage_wind_sway of the CPU give), the
// swing of the branches and the flutter of the leaves (level 2 of fa_wind_a.w). Zero for a draw with level 0 or an instance without the values.
vec3 fa_wind_offset(mat4 model, vec3 position) {
    if (fa_wind_a.w < 0.5) return vec3(0.0);
    float pa = fa_wind_inst_a, pb = fa_wind_inst_b;
    if (pa < 0.0 || pb < 0.0) return vec3(0.0);
    // The steps of pack_instance_wind (render_internal.h): decimal, so 0.35 swings per second and a stiffness of 0.5 are what they were set to.
    float strength = fa_wind_take(pa, 1024.0) / 100.0;
    float freq = pa / 100.0;
    float scene = fa_wind_take(pb, 128.0) / 20.0;
    float branch = fa_wind_take(pb, 64.0) / 10.0;
    float leaf = fa_wind_take(pb, 64.0) / 10.0;
    float stiff = pb / 20.0;
    float cx = fa_wind_ch.x, cy = fa_wind_ch.y;
    float wr = fa_wind_take(cx, 256.0) / 255.0;
    float wg = cx / 255.0;
    float wb = fa_wind_take(cy, 256.0) / 255.0;
    float wa = cy / 255.0;
    vec3 origin = model[3].xyz;
    float t = fa_time.x;
    float s = fa_wind_sway(origin, freq, t);  // -1..1, as foliage_sway
    float amp = strength;  // metres: what the plant moves by in all, which the branches and the leaves follow
    vec2 move = strength * s * vec2(0.894, 0.447);
    vec3 wind = fa_wind_a.xyz;
    if (scene > 0.0 && dot(wind, wind) > 0.0) {
        float k = fa_wind_gust_k(origin, wind, t);
        vec2 sw = wind.xz * (k * scene);
        float sp = length(sw);
        if (sp > 0.0) {  // foliage_wind_sway: the lean along the wind and its flutter
            float lean = min(sp * 0.04, 3.0);
            move += sw / sp * (lean * (1.0 + s / 3.0));
            amp += lean;
        }
    }
    vec2 d = move * wr;
    vec3 flutter = vec3(0.0);
    if (fa_wind_a.w > 1.5 && amp > 0.0) {
        vec2 dir = dot(move, move) > 0.0 ? normalize(move) : vec2(0.894, 0.447);
        float bw = 6.2831853 * freq * 3.1 * t + 6.2831853 * wa;
        d += (dir * sin(bw) + vec2(-dir.y, dir.x) * (0.5 * sin(1.37 * bw + 1.7))) * (amp * 0.35 * branch * wg);
        float lw = 6.2831853 * freq * 7.3 * t + 6.2831853 * wa + dot(position, vec3(7.1, 11.3, 5.7));
        flutter = vec3(sin(lw), 0.5 * sin(1.31 * lw + 0.7), cos(0.93 * lw + 1.9)) * ((0.02 + 0.1 * amp) * leaf * wb);
    }
    return (vec3(d.x, 0.0, d.y) + flutter) * (1.0 - stiff);
}
@end

// The tint and the vertex data on their own, so that the pass that rebuilds a surface from the visibility image (mesh_visbuf.glsl)
// computes them as the vertex stages do.
@block fa_tint
vec3 fa_decode_tint(float enc) {
    if (enc < 0.5) return vec3(1.0);
    int c = 16777215 - clamp(int(enc), 0, 16777215);
    return vec3(float((c >> 16) & 255), float((c >> 8) & 255), float(c & 255)) / 255.0;
}
@end

@block fa_vertex_data
// World space from the model matrix: the VertexData vertex() receives.
VertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color) {
    VertexData v;
    v.world_pos = (model * vec4(position, 1.0)).xyz;
#if defined(FA_WIND_VERTEX) && (defined(FA_LM_BUILTIN) || defined(FA_MC_WIND))
    v.world_pos += fa_wind_offset(model, position);
#endif
    // Normal matrix = cofactor matrix of the upper 3x3 (inverse transpose up to a positive scale), so one
    // 64-byte matrix per instance is enough. s flips the handedness of mirrored instances.
    vec3 c0 = model[0].xyz;
    vec3 c1 = model[1].xyz;
    vec3 c2 = model[2].xyz;
    float s = dot(c0, cross(c1, c2)) < 0.0 ? -1.0 : 1.0;
    v.world_normal = (cross(c1, c2) * normal.x + cross(c2, c0) * normal.y + cross(c0, c1) * normal.z) * s;
    v.world_tangent = vec4(c0 * tangent.x + c1 * tangent.y + c2 * tangent.z, tangent.w * s);
    v.uv = texcoord0 * fa_uv_scale.xy;
    v.color = vec4(color.rgb * fa_inst_tint, color.a);
    v.object_pos = position;
    return v;
}
@end

@block fa_vs_common
layout(binding=0) uniform fa_mesh_vs_params {
    mat4 fa_view_proj;
    mat4 fa_light_vp;           // the matrix of the shadow pass being drawn (a cascade of the sun; the view matrix in the prepass)
    vec4 fa_uv_scale;           // xy
    vec4 fa_time;               // x = seconds of game time since the scene started
    vec4 fa_lm_so;              // the lightmap rectangle of the entity drawn: page uv = lightmap uv * xy + zw; x = 0 = not lightmapped
    vec4 fa_retro;              // the retro 3D look of the draw (M80.4): x = the vertex snap grid's height in pixels (0 = off), y = the picture's
                                // aspect (width / height), z = 1 for affine texture mapping (the fragment stage undoes the perspective), w = 0
    vec4 fa_weather;            // the weather (M109, docs/SHADERS.md): x = wetness, y = snow cover (the vertex stage gets them as they are: only the fragment stage's are times the draw's weatherResponse), z = lightning flash, w = puddles
    vec4 fa_weather2;           // the rain and the snow (M109): x = rain rate, y = snow rate (how hard it falls, 0..1, 0 for the other kind), zw = the steady wind's x and z in m/s
    vec4 fa_wind_a;             // the wind of the plants (M111.2b): xyz = the scene's wind in m/s (SceneSettings.wind), w = what this draw does with it: 0 = nothing (every draw
                                // that is not a part with the wind channel drawn by the engine's own program), 1 = the trunk level only, 2 = trunk, branches and leaves
    vec4 fa_wind_b;             // x = the gust amount 0..1 (SceneSettings.windGust), y = the gusts per second (SceneSettings.windGustFrequency), z = 1 for the
                                // outline draw of a material with "outline" (FA_OUTLINE, fa_outline_hull), w not used
    mat4 fa_view_proj_r;        // two eyes in one pass (M124, docs/design/XR.md): the right eye's view-projection; fa_view_proj is the left's
    vec4 fa_stereo;             // x = 1: this draw is one pass for both eyes (every instance twice, parity = the eye), y..w not used
};

// Two eyes in one pass: the dialects that clip by gl_ClipDistance (Metal, D3D11, D3D12, Vulkan). GL, GLES3, WebGL2 and WebGPU draw
// two passes, so their vertex stage is the plain one.
#if !defined(SOKOL_GLSL) && !defined(SOKOL_WGSL)
#define FA_STEREO_CLIP
// The view-projection of the eye this vertex is drawn for, under the one name everything reads: in one pass the outline's hull
// and a snippet's vertex() get the right eye's matrix for the right eye's copy. A full shader is drawn once per eye and keeps
// the uniform itself (mesh_full_common.glsl undefines the name).
mat4 fa_view_proj_eye() {
    bool right = fa_stereo.x > 0.5 && (gl_InstanceIndex & 1) != 0;
    return right ? fa_view_proj_r : fa_view_proj;
}
#define fa_view_proj fa_view_proj_eye()
#endif

// Retro 3D (M80.4): the clip-space position of a vertex snapped to a grid of screen pixels (the grid is fa_retro.x pixels high, fa_retro.x *
// aspect wide); the position of a vertex behind the camera is left as it is. Free when fa_retro.x is 0.
vec4 fa_retro_snap(vec4 p) {
    if (fa_retro.x > 0.0 && p.w > 0.0) {
        vec2 g = vec2(fa_retro.x * fa_retro.y, fa_retro.x) * 0.5;
        p.xy = floor(p.xy / p.w * g + 0.5) / g * p.w;
    }
    return p;
}
// Affine texture mapping without `noperspective` (GLSL ES 3.00 has none): the texture coordinates leave the vertex stage times w, the
// perspective-correct interpolation of that value times the interpolation of 1 / w (gl_FragCoord.w, fa_retro_uv in the fragment stage) is the
// screen-space linear interpolation of the coordinates.
vec2 fa_retro_uv_out(vec2 uv, vec4 p) {
    return fa_retro.z > 0.5 ? uv * p.w : uv;
}

// Drawing from a storage buffer (M72.4): a material with "buffers" defines FA_BUFFER_INST. Its entity is drawn as
// MeshRenderer.instances GPU instances, so the model matrix is one value per draw, a uniform block (binding 6,
// kMeshInstanceBaseUniform in fa/tooling/shaders.h), not the per-instance vertex buffer (which holds one matrix and would be
// read past its end); vertex() finds its instance in fa_instance_index (0 .. instances - 1).
#define fa_instance_index (fa_stereo.x > 0.5 ? gl_InstanceIndex >> 1 : gl_InstanceIndex)
#ifdef FA_BUFFER_INST
layout(binding=6) uniform fa_inst_base {
    mat4 fa_base_model;
};
#define FA_INST_MODEL fa_base_model
// The instance's own skin and tint are not in its attributes here (they point at the mesh's vertex buffer): a skinned part is posed by the
// palette of skin 0 whose first texel the draw's uniform block fa_skin holds in w (the same pose for every instance), with no previous
// palette (no motion of its own) and no tint.
#define FA_INST_SKIN_BASE int(fa_skin_info.w)
#define FA_INST_PREV_BASE (-1)
#define FA_INST_TINT vec3(1.0)
#else
// The 4th row of the per-instance matrix is not the model's (render_internal.h, "The 4th row of the per-instance Mat4"): the matrix is built
// with 0 0 0 1 there, and the row carries the instance's palette base (m0.w), previous palette base (m1.w) and tint (m2.w, the complement of
// 0xRRGGBB as an exact float, so 0 = white).
#define FA_INST_MODEL mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0))
#define FA_INST_SKIN_BASE int(fa_inst_m0.w)
#define FA_INST_PREV_BASE int(fa_inst_m1.w)
#define FA_INST_TINT fa_decode_tint(fa_inst_m2.w)
#endif
// The tint of the instance being drawn (fa_inst_begin() sets it; white until then and for a draw from buffers), multiplied into the vertex
// colour of fa_vertex_data, so vertex() sees it in v.color and the standard surface (fa_base_color * i.vertex_color) applies it.
vec3 fa_inst_tint = vec3(1.0);
@include_block fa_tint
@include_block fa_inst_flags
@include_block fa_types
#ifdef FA_PREPASS_VS
// The motion vectors (M76-P1b): the prepass runs vertex() a second time for the previous frame, so what vertex() reads as fa_time
// is a copy that the prepass sets to the game time of that frame. fa_time_now() is the real uniform for the engine's own code.
vec4 fa_time_now() { return fa_time; }
vec4 fa_vtime = vec4(0.0);
#define fa_time fa_vtime
#endif
#ifdef FA_WIND_NOISE
@include_block fa_wind_noise
#endif
@include_block fa_user

#if defined(FA_WIND_VERTEX) && (defined(FA_LM_BUILTIN) || defined(FA_MC_WIND))
#ifndef FA_WIND_NOISE
@include_block fa_wind_noise
#endif
@include_block fa_wind_globals
@include_block fa_wind_sway
#endif

@include_block fa_vertex_data

#ifdef FA_OUTLINE
// The inverted hull of a material with "outline": the vertex pushed out along its normal, by outlineWidth metres or, with
// FA_OUTLINE_SCREEN, by that fraction of the picture's height. Only the draw that culls the near side asks for it (the main pass and
// the depth, normal and velocity prepass). `world` goes in as the surface point and comes out pushed too for a width in metres.
vec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world) {
    float width = max(outlineWidth, 0.0);
#ifdef FA_OUTLINE_MASK
    width *= textureLod(sampler2D(fa_vs_outlineMask, fa_vs_outlineMask_smp), v.uv, 0.0).g;
#endif
    float len = length(v.world_normal);
    if (width <= 0.0 || len < 1e-6) return clip;
    vec3 n = v.world_normal / len;
#ifdef FA_OUTLINE_SCREEN
    vec4 nc = fa_view_proj * vec4(n, 0.0);
    vec2 d = nc.xy * clip.w - clip.xy * nc.w;   // the normal's direction on the screen
    float aspect = max(fa_retro.y, 1e-3);
    d.x *= aspect;
    float l = length(d);
    if (l > 1e-8) {
        vec2 off = d / l * width * 2.0;
        off.x /= aspect;
        clip.xy += off * clip.w;
    }
    return clip;
#else
    world = v.world_pos + n * width;
    return fa_view_proj * vec4(world, 1.0);
#endif
}
#endif
@end

// The joint palette of a skinned draw is read from an RGBA32F image with texelFetch in the vertex stage (view 30, sampler 11): a joint is
// three texels (the three rows of its 3x4 skinning matrix) and a palette is 3 texels per joint of its skin (at most 512 joints). The image holds
// the palettes of the frame one after the other as a stream of texels in rows of 1024; the first texel of an instance's palette (texel t is at
// (t & 1023, t >> 10)) is in its own instance data (FA_INST_SKIN_BASE: the 4th row of the instance matrix), -1 when it has none (the part is
// drawn in its bind pose), and fa_skin_info.x is the offset of the palette of the part's skin from it. The uniform is two vec4, so the
// number of joints is not limited by the vertex uniforms of GLES3 / WebGL2. Sampler 11 is shared with fa_prev_palette (the previous palette
// of the motion vectors, view 29).
@block fa_skin_common
layout(binding=3) uniform fa_skin {
    vec4 fa_skin_info;          // x = texels from the instance's first palette (skin 0) to the part's skin's, y = first texel of the morph
                                // header in fa_pal_tex (-1: none), z = of the previous frame's morph header (-1: the same weights as this
                                // frame's), w = the first texel of skin 0's palette for a draw from buffers (FA_BUFFER_INST: no per-instance data)
    vec4 fa_skin_layout;        // x = what fa_joints and fa_weights hold: 0 = four influences (SkinVertex), 8 or 4 = the eight of a
                                // SkinVertexWide part, of which that many are blended
};
layout(binding=30) uniform texture2D fa_pal_tex;
layout(binding=11) uniform sampler fa_pal_smp;
@image_sample_type fa_pal_tex unfilterable_float
@sampler_type fa_pal_smp nonfiltering
vec4 fa_pal_texel(int t) {
    return texelFetch(sampler2D(fa_pal_tex, fa_pal_smp), ivec2(t & 1023, t >> 10), 0);
}

// Influence i (0..7) of a SkinVertexWide vertex: 16-bit joint indices and unorm16 weights, two in each uint, the heaviest first.
float fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint) {
    uint shift = uint(i & 1) * 16u;
    joint = int((joints[i >> 1] >> shift) & 65535u);
    return float((weights[i >> 1] >> shift) & 65535u) / 65535.0;
}

// The blend of the joint matrices of a vertex, four or eight. A vertex of at most four joints (SkinVertex in render_internal.h,
// fa_skin_layout.x = 0) has 9-bit joint indices (up to 512 joints a skin): the low 8 in the vertex byte and the ninth in the sign of its weight
// (negative = 256 more; the weight is the magnitude; fa_weights holds the bits of the floats). An influence of weight 0 still reads three
// texels there, and 0 times a finite value adds nothing. A vertex of a SkinVertexWide part stops at its first weight 0; blending fewer than
// the eight it may have, it renormalises.
// `base` is the first texel of the instance's palette of skin 0 (FA_INST_SKIN_BASE: its own, per instance; -1 = none), and the draw's part
// adds fa_skin_info.x, the offset of the palette of its skin from that one (0 for skin 0).
mat4 fa_skin_matrix(uvec4 joints, uvec4 weights, int base) {
    if (base < 0) return mat4(1.0);
    base += int(fa_skin_info.x);
    vec4 r0 = vec4(0.0), r1 = vec4(0.0), r2 = vec4(0.0);
    int count = int(fa_skin_layout.x);
    if (count == 0) {
        for (int i = 0; i < 4; ++i) {
            float s = uintBitsToFloat(weights[i]);
            int t = base + (int(joints[i]) + (s < 0.0 ? 256 : 0)) * 3;
            float w = abs(s);
            r0 += fa_pal_texel(t) * w;
            r1 += fa_pal_texel(t + 1) * w;
            r2 += fa_pal_texel(t + 2) * w;
        }
    } else {
        float total = 0.0;
        for (int i = 0; i < 8; ++i) {
            if (i >= count) break;
            int joint;
            float w = fa_skin_wide(joints, weights, i, joint);
            if (w == 0.0) break;
            int t = base + joint * 3;
            total += w;
            r0 += fa_pal_texel(t) * w;
            r1 += fa_pal_texel(t + 1) * w;
            r2 += fa_pal_texel(t + 2) * w;
        }
        if (count < 8 && total > 0.0) {
            r0 /= total;
            r1 /= total;
            r2 /= total;
        }
    }
    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0),
                vec4(r0.w, r1.w, r2.w, 1.0));
}
@end

// The palette of the frame before for the motion vectors (M76-P1c), read by prepass_vs_skin only (vertex stage, view 29, sampler 11 of
// fa_skin_common, read with texelFetch through a nearest sampler). One RGBA32F image of 1024-texel rows that holds a stream of texels: a joint
// is three texels (the three rows of its 3x4 matrix, as fa_skin), a palette is 3 texels per joint and starts at texel `base` of the stream
// (FA_INST_PREV_BASE: the 4th row of the instance matrix, plus fa_skin_info.x for the part's skin). `base` -> texel t is at
// (t & 1023, t >> 10). Included after fa_skin_common (it declares the sampler).
@block fa_prev_palette
layout(binding=29) uniform texture2D fa_prev_pal_tex;
@image_sample_type fa_prev_pal_tex unfilterable_float
vec4 fa_prev_pal_texel(int t) {
    return texelFetch(sampler2D(fa_prev_pal_tex, fa_pal_smp), ivec2(t & 1023, t >> 10), 0);
}
mat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, int base) {
    base += int(fa_skin_info.x);
    vec4 r0 = vec4(0.0), r1 = vec4(0.0), r2 = vec4(0.0);
    int count = int(fa_skin_layout.x);
    if (count == 0) {
        for (int i = 0; i < 4; ++i) {
            float s = uintBitsToFloat(weights[i]);
            int t = base + (int(joints[i]) + (s < 0.0 ? 256 : 0)) * 3;
            float w = abs(s);
            r0 += fa_prev_pal_texel(t) * w;
            r1 += fa_prev_pal_texel(t + 1) * w;
            r2 += fa_prev_pal_texel(t + 2) * w;
        }
    } else {
        float total = 0.0;
        for (int i = 0; i < 8; ++i) {
            if (i >= count) break;
            int joint;
            float w = fa_skin_wide(joints, weights, i, joint);
            if (w == 0.0) break;
            int t = base + joint * 3;
            total += w;
            r0 += fa_prev_pal_texel(t) * w;
            r1 += fa_prev_pal_texel(t + 1) * w;
            r2 += fa_prev_pal_texel(t + 2) * w;
        }
        if (count < 8 && total > 0.0) {
            r0 /= total;
            r1 /= total;
            r2 /= total;
        }
    }
    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0),
                vec4(r0.w, r1.w, r2.w, 1.0));
}
@end

// Morph targets (M108.1; engine/render/src/morph.h has the layout). Included after fa_skin_common: the header of the draw is in the palette
// image (texel fa_skin_info.y, -1 = nothing to blend): (count, vertices, width of the delta image, flags 1 = normal deltas, 2 = tangent
// deltas), then the (target, weight) pairs, two per texel. The deltas are in fa_morph_tex (vertex view 31, through the palette's nearest
// sampler 11): texel (target * vertices + vertex) * stride + attribute, stride = 1 + the normal and tangent flags. The vertex is
// gl_VertexIndex: the draw binds the part's own vertex buffer at offset 0, base vertex 0. A vertex shader calls fa_morph (or
// fa_morph_position, for the depth-only passes) on the model-space attributes before anything else, the skin matrix included.
@block fa_morph_common
layout(binding=31) uniform texture2D fa_morph_tex;
@image_sample_type fa_morph_tex unfilterable_float
vec4 fa_morph_texel(int t, int width) {
    return texelFetch(sampler2D(fa_morph_tex, fa_pal_smp), ivec2(t % width, t / width), 0);
}
// A GeometryCache that plays from the GPU is a morphed mesh whose entities draw instanced, each at its own time:
// fa_skin_info.y (and .z) = -2 says the header texel is in the INSTANCE data, where the palettes of a skinned instance
// are. The vertex shader's main sets these two from it before anything reads them. The records of the GPU scene draw
// instanced too, and carry the first texel of their palettes and headers there (renderer_gpu_skin.h).
int fa_anim_header = -1;
int fa_anim_prev = -1;
// fa_skin_info.y or .z as a texel: -1 none, -2 the instance's own, -3 and below that many texels (-3 - h) past the
// instance's (a record of the GPU scene, whose headers follow its palettes).
int fa_morph_at(int h) {
    if (h == -2) return fa_anim_header;
    return h <= -3 ? fa_anim_header + (-3 - h) : h;
}
int fa_morph_header() { return fa_morph_at(int(fa_skin_info.y)); }
void fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading) {
    int h = fa_morph_header();
    if (h < 0) return;
    vec4 info = fa_pal_texel(h);
    int count = min(int(info.x), 64);
    int verts = int(info.y);
    int width = max(int(info.z), 1);
    int flags = int(info.w);
    int stride = 1 + (flags & 1) + ((flags >> 1) & 1);
    int tangentAt = 1 + (flags & 1);
    int v = gl_VertexIndex;
    if (v >= verts) return;
    vec3 dp = vec3(0.0);
    vec3 dn = vec3(0.0);
    vec3 dt = vec3(0.0);
    for (int i = 0; i < count; ++i) {
        vec4 pair = fa_pal_texel(h + 1 + (i >> 1));
        vec2 tw = (i & 1) == 0 ? pair.xy : pair.zw;
        int t = (int(tw.x) * verts + v) * stride;
        dp += fa_morph_texel(t, width).xyz * tw.y;
        if (shading) {
            if ((flags & 1) != 0) dn += fa_morph_texel(t + 1, width).xyz * tw.y;
            if ((flags & 2) != 0) dt += fa_morph_texel(t + tangentAt, width).xyz * tw.y;
        }
    }
    position += dp;
    normal += dn;
    tangent.xyz += dt;
    // A geometry cache's picture is the streamed one's, which makes unit vectors of the blend of two frames.
    if (shading && int(fa_skin_info.y) == -2) {
        normal *= inversesqrt(max(dot(normal, normal), 1e-20));
        if ((flags & 2) != 0) tangent.xyz *= inversesqrt(max(dot(tangent.xyz, tangent.xyz), 1e-20));
    }
}
void fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent) {
    fa_morph_blend(position, normal, tangent, true);
}
void fa_morph_position(inout vec3 position) {
    vec3 n = vec3(0.0);
    vec4 t = vec4(0.0);
    fa_morph_blend(position, n, t, false);
}
@end

@block fa_mesh_vs
@include_block fa_inst_out
out vec3 fa_world_pos;
out vec3 fa_world_normal;
out vec4 fa_world_tangent;
out vec2 fa_uv;
out vec4 fa_vertex_color;
out vec3 fa_lm;                 // xy = the page uv of the lightmap, z = 1 when the entity is lightmapped (fa_lm_so.x > 0); last, as fa_lm of the fragment stage

// Everything after the model matrix is known: shared by the instanced and the skinned vertex shader.
void fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color) {
    VertexData v = fa_vertex_data(model, position, normal, tangent, texcoord0, color);
#ifdef FA_HAS_VERTEX
    vertex(v);
#endif
    vec4 wp = vec4(v.world_pos, 1.0);
    fa_world_pos = v.world_pos;
    fa_world_normal = v.world_normal;
    fa_world_tangent = v.world_tangent;
    fa_vertex_color = v.color;
    vec4 clip = fa_view_proj * wp;  // the eye's own in one pass (fa_view_proj_eye)
#ifdef FA_OUTLINE
    if (fa_wind_b.z > 0.5) {
        vec3 pushed = v.world_pos;  // fog and lights keep the surface point (the hull is flat colour)
        clip = fa_outline_hull(v, clip, pushed);
        fa_vertex_color = vec4(outlineColor.rgb, -1.0);  // the alpha tells the fragment stage that this is the hull
    }
#endif
    clip = fa_retro_snap(clip);
    fa_uv = fa_retro_uv_out(v.uv, clip);
#ifdef FA_STEREO_CLIP
    // The eye's clip volume squeezed into its half of the double-wide target. Only the edge at the middle needs a clip plane (the outer
    // one is the viewport's): no pixel of one half ever takes a triangle of the other eye.
    float inside = 1.0;
    if (fa_stereo.x > 0.5) {
        // Instance 2k is the left eye's copy of instance k, 2k + 1 the right eye's.
        float side = (gl_InstanceIndex & 1) != 0 ? 1.0 : -1.0;
        inside = clip.w + side * clip.x;
        clip.x = 0.5 * clip.x + 0.5 * side * clip.w;
    }
    gl_ClipDistance[0] = inside;
#endif
    gl_Position = clip;
}
@end

@vs vs
#define FA_WIND_VERTEX
@include_block fa_vs_common
@include_block fa_mesh_vs
layout(location=0) in vec3 fa_position;
layout(location=1) in vec3 fa_normal;
layout(location=2) in vec2 fa_texcoord0;
layout(location=3) in vec4 fa_tangent;     // xyz tangent, w = handedness (+1 / -1)
layout(location=4) in vec4 fa_color;       // vertex color, normalized bytes (white without)
layout(location=5) in vec4 fa_inst_m0;     // per-instance model matrix, one column each
layout(location=6) in vec4 fa_inst_m1;
layout(location=7) in vec4 fa_inst_m2;
layout(location=8) in vec4 fa_inst_m3;
#define FA_X_BASE 9
#define FA_LM_PASS
@include_block fa_extra_attrs

void main() {
    fa_inst_begin();
    fa_shade_vertex(FA_INST_MODEL, fa_position, fa_normal, fa_tangent, fa_texcoord0, fa_color);
#ifdef FA_LM_ATTR
    fa_lm = vec3(fa_attr_uv1 * fa_lm_so.xy + fa_lm_so.zw, fa_lm_so.x > 0.0 ? 1.0 : 0.0);
#else
    fa_lm = vec3(0.0);
#endif
}
@end

// Skinned variant: the same outputs (so the same fragment shader), with the model matrix of the (single) instance
// times the joint blend.
@vs vs_skin
@include_block fa_vs_common
@include_block fa_skin_common
@include_block fa_mesh_vs
layout(location=0) in vec3 fa_position;
layout(location=1) in vec3 fa_normal;
layout(location=2) in vec2 fa_texcoord0;
layout(location=3) in vec4 fa_tangent;
layout(location=4) in vec4 fa_color;
layout(location=5) in vec4 fa_inst_m0;
layout(location=6) in vec4 fa_inst_m1;
layout(location=7) in vec4 fa_inst_m2;
layout(location=8) in vec4 fa_inst_m3;
layout(location=9) in uvec4 fa_joints;
layout(location=10) in uvec4 fa_weights;
#define FA_X_BASE 11
@include_block fa_extra_attrs

void main() {
    fa_inst_begin();
    fa_shade_vertex(FA_INST_MODEL * fa_skin_matrix(fa_joints, fa_weights, FA_INST_SKIN_BASE),
                    fa_position, fa_normal, fa_tangent, fa_texcoord0, fa_color);
    fa_lm = vec3(0.0);  // a skinned mesh is never lightmapped
}
@end

// The fragment resources, up to the types of the contract (fa_fs_head), then the snippet and the standard surface
// (fa_fs_rest). Blocks must be defined before they are included, so the order below is the order of use: the shadow and prepass
// fragment shaders of an alphaMode "clip" material include fa_fs_surface = head + fa_fs_nolight + snippet + rest (they must run
// surface() to know what to discard); the main fragment shader includes fa_fs_head, fa_fs_light (the lights, the shadow and
// the sky), the snippet and fa_fs_rest, so the snippet's light(), ambient() and lighting() see the lights.
// Virtual textures (M128.2; docs/design/ARCHITECTURE_RENDERING_VIRTUAL.md). The map's view holds the atlas of pages;
// `info` (fa_mesh_fs_params fa_vt) says where its page table is in the light data texture (x = first texel), the
// picture's size (yz, z = 0 for a texture that is not virtual) and the atlas's side in texels (w). Table: 8 texels of
// (first page, pages across) per level, two levels to a texel, then one value per page, four to a texel:
// 1 + slot x + 64 slot y + 4096 level of the finest resident page over it. No loops (Direct3D's WARP).
@block fa_virtual
vec4 fa_vt_texel(int t) {
    return texelFetch(sampler2D(FA_LIGHT_TEX, FA_LIGHT_SMP), ivec2(t & 1023, t >> 10), 0);
}
// Where the picture's uv is in the atlas at mip `level` (or at the finest level resident over it): xy = the
// coordinates, zw = atlas units per unit of uv.
vec4 fa_vt_page(vec4 info, vec2 uv, int level) {
    int base = int(info.x < 0.0 ? -info.x - 1.0 : info.x);
    vec4 head = fa_vt_texel(base + (level >> 1));
    vec2 first_across = (level & 1) == 0 ? head.xy : head.zw;
    // Whole numbers: exp2 need not be exact (a GPU that gives 0.49999997 for exp2(-1.0) makes a level one texel smaller,
    // and every page of it lands off its place).
    vec2 size = vec2(max(ivec2(info.yz + 0.5) >> level, ivec2(1)));
    vec2 at_uv = fract(uv);
    vec2 page = min(floor(at_uv * size / 128.0), ceil(size / 128.0) - 1.0);
    int index = int(first_across.x) + int(page.y) * int(first_across.y) + int(page.x);
    vec4 four = fa_vt_texel(base + 8 + (index >> 2));
    int c = index & 3;
    float value = c == 0 ? four.x : (c == 1 ? four.y : (c == 2 ? four.z : four.w));
    float entry = max(value - 1.0, 0.0);
    float held = floor(entry / 4096.0);
    float rest = entry - held * 4096.0;
    float slot_y = floor(rest / 64.0);
    vec2 slot = vec2(rest - slot_y * 64.0, slot_y);
    int held_level = int(held);
    vec2 held_size = vec2(max(ivec2(info.yz + 0.5) >> held_level, ivec2(1)));
    vec2 held_page = min(vec2(ivec2(page + 0.5) >> max(held_level - level, 0)), ceil(held_size / 128.0) - 1.0);
    vec2 inside = clamp(at_uv * held_size - held_page * 128.0, vec2(-3.5), vec2(131.5));
    return vec4((slot * 136.0 + 4.0 + inside) / info.w, held_size / info.w);
}
// The two levels around the one the footprint wants (the level of the minor axis, no more than 4 to 1 finer than the
// major one: the anisotropy of the samplers) and their weight.
void fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight) {
    vec2 a = dx * info.yz;
    vec2 b = dy * info.yz;
    float la = dot(a, a);
    float lb = dot(b, b);
    float footprint = max(min(la, lb), max(la, lb) / 16.0);
    float top = max(floor(log2(max(info.y, info.z) / 129.0)) + 1.0, 0.0);
    float level = clamp(0.5 * log2(max(footprint, 1.0e-8)) + bias, 0.0, top);
    float low = floor(level);
    weight = level - low;
    fine = fa_vt_page(info, uv, int(low));
    coarse = fa_vt_page(info, uv, int(min(low + 1.0, top)));
}
// The derivatives of the atlas coordinates of one tap, no longer than 4 atlas texels (the border of a page).
vec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side) {
    vec2 gx = dx * tap.zw;
    vec2 gy = dy * tap.zw;
    float longest = max(length(gx), length(gy)) * side;
    float scale = longest > 4.0 ? 4.0 / longest : 1.0;
    return vec4(gx * scale, gy * scale);
}
// The virtualPages debug view: the colour of the level `tap` reads, black along the edges of its page.
vec4 fa_vt_tint(vec4 info, vec4 tap, float alpha) {
    float held = floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5);
    vec2 inside = mod(tap.xy * info.w - 4.0, 136.0);
    vec2 to_edge = min(inside, 128.0 - inside);
    vec3 hue = 0.5 + 0.5 * cos(6.2831853 * (vec3(0.0, 0.33, 0.67) + held * 0.19));
    return vec4(min(to_edge.x, to_edge.y) < 2.0 ? vec3(0.0) : hue, alpha);
}
// `result` = the map `tex` at `uv`, from its pages when it is virtual. The derivatives are taken outside the branch,
// which stays a branch (`[branch]` in the HLSL; its condition is a uniform, so the implicit-gradient sample of the other
// side is allowed there): a plain map does not pay for the page lookups and the two extra samples.
#extension GL_EXT_control_flow_attributes : enable
#ifdef FA_VIS_RESOLVE
// No 2 x 2 quad on a full tile: the gradients of the triangle, computed by the resolve (mip bias applied).
#define FA_VT_READ(result, tex, info, uv) { result = textureGrad(sampler2D(tex, fa_smp), uv, fa_vis_ddx_uv, fa_vis_ddy_uv); }
#else
#define FA_VT_READ(result, tex, info, uv) \
    { \
        vec2 fa_vdx = dFdx(uv); \
        vec2 fa_vdy = dFdy(uv); \
        [[dont_flatten]] if (info.z > 0.5) { \
            vec4 fa_va; vec4 fa_vb; float fa_vf; \
            fa_vt_taps(info, uv, fa_vdx, fa_vdy, fa_mip_bias, fa_va, fa_vb, fa_vf); \
            vec4 fa_ga = fa_vt_grad(fa_vdx, fa_vdy, fa_va, info.w); \
            vec4 fa_gb = fa_vt_grad(fa_vdx, fa_vdy, fa_vb, info.w); \
            result = mix(textureGrad(sampler2D(tex, fa_smp), fa_va.xy, fa_ga.xy, fa_ga.zw), \
                         textureGrad(sampler2D(tex, fa_smp), fa_vb.xy, fa_gb.xy, fa_gb.zw), fa_vf); \
            if (info.x < 0.0) result = fa_vt_tint(info, fa_va, result.a); \
        } else { \
            result = texture(sampler2D(tex, fa_smp), uv, fa_mip_bias); \
        } \
    }
#endif
@end

@block fa_fs_head
float fa_water_see = 0.0;  // Water over the real world (water3d.glsl): the share of it that shows through this fragment
layout(binding=0) uniform texture2D fa_tex;             // base color
layout(binding=1) uniform texture2D fa_shadow_tex;
layout(binding=2) uniform texture2D fa_normal_tex;      // tangent-space normal map
layout(binding=3) uniform texture2D fa_mr_tex;          // glTF metallicRoughnessTexture: g = roughness, b = metallic
layout(binding=4) uniform texture2D fa_occlusion_tex;   // r = ambient occlusion
layout(binding=5) uniform texture2D fa_emissive_tex;
layout(binding=0) uniform sampler fa_smp;
layout(binding=1) uniform sampler fa_shadow_smp;
@image_sample_type fa_shadow_tex unfilterable_float
@sampler_type fa_shadow_smp nonfiltering
// What fa_shadow_sun (shadow_common.glsl) samples; the full-shader template names its own shadow map differently.
#define FA_SHADOW_TEX fa_shadow_tex
#define FA_SHADOW_SMP fa_shadow_smp
// The light data texture (light_data.glsl; view 24), read with texelFetch through the shadow map's nearest sampler.
layout(binding=24) uniform texture2D fa_light_tex;
@image_sample_type fa_light_tex unfilterable_float
#define FA_LIGHT_TEX fa_light_tex
#define FA_LIGHT_SMP fa_shadow_smp
// The light atlas (light_data.glsl, src/light_atlas.h; view 25): the LTC tables of the area lights, the light cookies and the IES
// profiles in one RGBA16F image, read bilinearly through the sky's linear clamp sampler (10, declared below). While no light needs it
// the renderer binds the 1 x 1 white texture and the shader never reads it.
layout(binding=25) uniform texture2D fa_light_atlas;
#define FA_ATLAS_TEX fa_light_atlas
#define FA_ATLAS_SMP fa_env_smp
// The decal atlas (light_data.glsl, block fa_decals; view 27): the albedo and normal textures of the Decal components, RGBA8 with mips,
// read with textureLod through the linear clamped sampler 10. Bound with the main pass's other views (a white image while the view has no
// decals, which no fragment then reads).
layout(binding=27) uniform texture2D fa_decal_tex;
#define FA_DECAL_TEX fa_decal_tex
#define FA_DECAL_SMP fa_env_smp
// The probe atlas (M73-P3c; renderer_probes.h, docs/design/ARCHITECTURE_PROBES.md): one 2D image, view 14, sampler 10 (after the material's
// textures and their vertex-stage copies), that holds the sky (the tile at fa_atlas.zw, the sky material's prefiltered radiance and its nine
// spherical-harmonics coefficients, written by the renderer from the baked sky) and the tile of every ReflectionProbe, each an octahedral map
// with its levels of roughness and its SH row (probe.h). Bound whenever the sky or a probe exists (a white image otherwise, never read).
layout(binding=14) uniform texture2D fa_probe_atlas;
// This template knows the fragment's world position, so a probe's box corrects the reflection (the full-shader template does not).
#define FA_ENV_PARALLAX 1
layout(binding=10) uniform sampler fa_env_smp;
// The screen slot (view 28, read with texelFetch through the nearest sampler 1; M73.2c): in the opaque phase the prepass image (r = linear
// view depth, a = 1 on an opaque mesh), the source of the contact shadows. Bound by every draw (a white image when none takes contact
// shadows, which no fragment then reads). In the blended phase of a frame that has a transmissive draw it holds the refraction atlas instead
// (M73.6b, block fa_transmission of brdf_layers.glsl): the opaque picture of the camera's rectangle and its reduced copies, read by the
// transmissive draws, which have no contact shadows.
layout(binding=28) uniform texture2D fa_screen_tex;
@image_sample_type fa_screen_tex unfilterable_float

layout(binding=1) uniform fa_mesh_fs_params {
    vec4 fa_camera_pos;         // xyz
    vec4 fa_ambient;            // rgb; w = texels per light of the light table (4, or 8 while a light of the view has an area, a cookie
                                // or an IES profile; 0 = 4: M73.1b, light_data.glsl)
    vec4 fa_base_color;
    vec4 fa_emissive;           // rgb MeshRenderer.emissive, w = 1 when unlit
    vec4 fa_model_emissive;     // rgb glTF emissiveFactor (multiplies fa_emissive_tex)
    vec4 fa_pbr;                // x metallic, y roughness, z receive shadow (0/1), w shadow depth bias
    vec4 fa_maps;               // x normal scale, y occlusion strength, z = 1 when a normal map is bound, w = the colour space
                                // fixes of the textures (SceneSettings.colorSpace, see fa_tex_fix): base + 4 * emissive +
                                // 16 * normal + 64 * metallic-roughness + 256 * occlusion, each 0, 1 or 2; 0 in a gamma scene with 8-bit images
    vec4 fa_fog;                // rgb color, w density (exponential squared, SceneSettings.fogDensity or the stack's fogDensity)
    vec4 fa_fog_b;              // the stack's fog (PostProcess.fog*) on a blended mesh: x = fogStart, y = height density,
                                // z = height base (world y), w = height falloff; all 0 for the scene's own fog
    vec4 fa_fog_c;              // xyz = the camera's forward axis in the world, w = 1 for an orthographic camera (0 otherwise)
    vec4 fa_counts;             // x = light count, y = first texel of the decal region (0 = no decals), z = 1 on OpenGL backends,
                                // w = what this mesh takes of the decals: 0 = none, else 1 + MeshRenderer.decalLayer
    vec4 fa_env_sky;            // rgb sky color (top of the environment); w = 1 when the sky's tile of the probe atlas holds the baked sky
    vec4 fa_env_horizon;        // rgb horizon color; w = the texture LOD bias of the frame (fa_mip_bias below; 0 = none)
    vec4 fa_time;               // x = seconds of game time since the scene started
    // Clustered lighting (M73.1; src/light_clusters.h): the rows of the view-projection matrix that give a fragment's tile, the
    // camera's forward depth and the grid; all zero (fa_cl_info.x = -1) while the frame has no local lights.
    vec4 fa_cl_vpx;             // row 0 of the view-projection matrix: clip x of a world position
    vec4 fa_cl_vpy;             // row 1: clip y
    vec4 fa_cl_vpw;             // row 3: clip w
    vec4 fa_cl_fwd;             // xyz = the camera's forward axis, w = -dot(forward, position): depth = dot(xyz, world) + w
    vec4 fa_cl_grid;            // x = tiles across, y = tiles down, z = depth slices per octave (slices / log2(far / near)), w = near
    vec4 fa_cl_info;            // x = first texel of the cluster table (-1 = no clusters), y = depth slices, z = directional lights,
                                // w = clusters (tiles x * tiles y * slices)
    vec4 fa_layers_a;           // x clearcoat, y clearcoat roughness, z anisotropy, w anisotropy rotation (radians)
    vec4 fa_layers_b;           // rgb sheen colour, w sheen roughness
    vec4 fa_layers_c;           // x specular, y ior, z = the layer data packed in the maps: 1 = the occlusion map holds the clear coat
                                // in g, its roughness in b and the sheen roughness in a; 2 = the metallic-roughness map holds the
                                // anisotropy strength in r and the specular in a (the importer packs them, see brdf_layers.glsl);
                                // w = 1 when the pipeline has alpha to coverage on (mesh_clip.glsl, fa_alpha_clip), else 0
    vec4 fa_layers_d;           // rgb specular colour (KHR_materials_specular), w = alphaCutoff (mesh_clip.glsl: the alpha below which a
                                // fragment of a material with alphaMode "clip" is cut away)
    // Contact shadows (M73.2c; light_loop.glsl, block fa_contact). A draw that takes none has fa_ct_a.x = 0 and the rest is not read.
    vec4 fa_ct_a;               // x = 1 when this draw takes contact shadows (an opaque mesh that receives shadows, view 28 holds the prepass),
                                // y = 1 when images are bottom-up (OpenGL), zw = the prepass's size in pixels
    vec4 fa_ct_b;               // x = the camera distance where the contact shadows are gone (they fade over its last half); y = 1 when view 28 holds
                                // the image of the ray traced shadows kernel and the sun's shadow of this draw is read from it (fa_shadow_factor);
                                // z = 1 when the scene has casters the rays do not see: the sun's shadow is then the darker of the mask and the cascades
                                // (and the traced lights' shadow the darker of the mask and their map), w = 1 when view 28 holds the ray traced
                                // visibility of up to three point, spot and area lights (fa_shadow_local_rt; M79-P2a-3); y or w = 2: the image is
                                // twice as wide and its right half holds what the glass lets through (M125, fa_rt_unpack)
    vec4 fa_ct_vpx;             // row 0 of the view-projection matrix: clip x of a world position
    vec4 fa_ct_vpy;             // row 1: clip y
    vec4 fa_ct_vpw;             // row 3: clip w
    vec4 fa_ct_fwd;             // xyz = the camera's forward axis, w = -dot(forward, position): depth = dot(xyz, world) + w
    // Transmission and volume (M73.6b; brdf_layers.glsl, block fa_transmission). fa_ct_vp*, fa_ct_a.yzw hold the camera's view of the frame
    // for a transmissive draw too (the atlas has the prepass's size, the camera's rectangle).
    vec4 fa_tr_a;               // x transmission, y thickness (metres), z attenuation distance (metres, 0 = no tint), w = how the draw is
                                // made: 0 not transmissive, 1 refracts the atlas bound at view 28, 2 a plain blend (no atlas),
                                // 3 as 1 and level 0 of the atlas also holds what the ray traced translucency saw (alpha 1 where it traced)
    vec4 fa_tr_b;               // rgb attenuation colour, w = the levels of the atlas (1 = the picture only)
    vec4 fa_probe_sh[9];        // baked light probes (M73.4d) of a mesh without a lightmap: coefficient k of the SH in [k].xyz (the order of
                                // ShL2), [0].w = the coverage (0 = no probe reaches the mesh: the sky's ambient, nothing else changes)
    // The reflection probes (M73-P3c; fa_env_funcs): the atlas and the up to two probes this draw reflects, chosen on the CPU from the
    // mesh's position (render_scene.cpp). The shares add up to at most 1, the rest is the sky; all zero = the sky alone.
    vec4 fa_atlas;              // x = the atlas' width in texels (the shader reads the size from the image), y = 1 when it is RGBA8 (its SH row is coded), zw = the sky's tile origin (texels)
    vec4 fa_rpa_tile;           // probe A: xy = its tile's origin in the atlas (texels), z = its resolution, w = its share of the light
    vec4 fa_rpa_pos;            // xyz = where it captured (world), w = 1 when its box corrects the reflection (box projection)
    vec4 fa_rpa_bx;             // its box: row i = how the unit box coordinate i grows with the world position (xyz) plus its offset (w);
    vec4 fa_rpa_by;             // the box is where all three are in [-1, 1]
    vec4 fa_rpa_bz;
    vec4 fa_rpb_tile;           // probe B, likewise
    vec4 fa_rpb_pos;
    vec4 fa_rpb_bx;
    vec4 fa_rpb_by;
    vec4 fa_rpb_bz;
    // The realtime GI grids (RealtimeGI; fa_gi_light below): their records are in the light data texture.
    vec4 fa_gi;                 // x = the first texel of the grid records (4 texels each), y = how many grids are ready (0 = none: nothing
                                // below runs), z = 1 when the draw belongs to a capture of the grid's own probes (the grid's light is times its bounce),
                                // w = the LOD cross-fade of the draw (fa_lod_dither): 0 = none, +a = the level fading in, -a = the level fading out
    vec4 fa_gi_px;              // x = 1 when view 26 (fa_lightmap) holds the per-pixel ray traced GI of the camera (M79-P4b-1; fa_indirect_diffuse reads it
                                // at the pixel the fragment's world position projects to, with the fa_ct_vp* rows and size), 0 = not. y = 1 +
                                // the mesh's light channels, 0 = every light of the view reaches it (fa_light_reaches). z = 1 when view 28 holds
                                // the light of the local lights for this draw (M125.3b, fa_rt_many), 2 when besides no local light is left to the
                                // light loop (it ends at the directional ones); w = 0
    vec4 fa_pv;                 // the ProbeVolumes of the view (pv_read.glsl): x = the first texel of their region in the light data texture, y = how
                                // many there are (0 = none: nothing of them is read), z = 1 in the debug view probeVolumes, w = 0
    vec4 fa_retro;              // the retro 3D look of the draw (M80.4): x = bits per colour channel of the lit colour (0 = off), y = 1 for the 4x4
                                // ordered dither, z = 1 when the scene is linear (the quantising is done on the sRGB-encoded colour), w = 1 for the
                                // linear fog (the scene's own fog from fa_retro_b.x to fa_retro_b.y; the exp2 fog of fa_fog.w is not used then)
    vec4 fa_retro_b;            // x = the linear fog's start in metres, y = its end, z = 1 for affine texture mapping (see fa_retro of the vertex stage), w = the terrain record of MeshRenderer.groundBlend (fa_ground_blend), 0 = none
    vec4 fa_layers_e;           // the hair shading (M82; brdf_layers.glsl): x strength, y shift, z secondary shift, w wrap
    vec4 fa_layers_f;           // rgb the secondary highlight's colour, w = 1 when the normal map's RG is the strand direction
    vec4 fa_leaf_a;             // the light through leaves (M111.2; light_loop.glsl, block fa_light_loop): x transmission (0 = off: nothing of it runs), y the falloff of the glow off the light's axis
    vec4 fa_leaf_b;             // rgb the tint of the transmitted light (times the albedo), w = MeshRenderer.groundBlend in metres
    vec4 fa_weather;            // the weather (M109, docs/SHADERS.md): x = wetness, y = snow cover (both times the draw's weatherResponse), z = lightning flash, w = puddles
    vec4 fa_weather2;           // the rain and the snow (M109): x = rain rate, y = snow rate (how hard it falls, 0..1, 0 for the other kind), zw = the steady wind's x and z in m/s
    vec4 fa_vt[5];              // virtual textures (fa_virtual): base, normal, mr, occlusion, emissive; z = 0 = a plain one
    vec4 fa_weather3;           // the roof map of the weather look (internal, M109; fa_shelter): x = the first texel of its region of the light data texture, -1 = none, yz = the lowest cell of its window (x, z), w unused
    vec4 fa_weather4;           // the world origin the puddles and the ripples are placed by (internal, M109; fa_weather_origin): xy = the x and z of World::origin() in whole metres modulo 1280, 0 at the origin
    vec4 fa_camera_pos_r;       // two eyes in one pass (M124): the right eye's position (fa_camera_pos is the left's)
    vec4 fa_stereo_px;          // x = the first pixel column of the right eye's half (0 = not one pass), y..w not used
};

// The eye of this pixel in one pass (M124): every read of the camera below takes its eye's position, and every pattern that is a
// function of the pixel starts again at the right eye's half, so both halves dither as two separate pictures do.
#define fa_camera_pos (fa_stereo_px.x > 0.0 && gl_FragCoord.x >= fa_stereo_px.x ? fa_camera_pos_r : fa_camera_pos)
#define FA_FRAG_XY (gl_FragCoord.xy - vec2(gl_FragCoord.x >= fa_stereo_px.x ? fa_stereo_px.x : 0.0, 0.0))

// The texture LOD bias of the frame (M76-P4b, docs/UPSCALING.md "Texture mip bias"): negative while the temporal upscaler or the temporal
// antialiasing accumulates jittered frames, so the textures keep the detail of the accumulated picture; 0 everywhere else (an image drawn
// without them is the same bit for bit). The scene's texture reads add it: texture(sampler2D(t, t_smp), uv, fa_mip_bias). Fragment stage only.
#define fa_mip_bias (fa_env_horizon.w)
#ifndef FA_FRONT_FACING
#define FA_FRONT_FACING gl_FrontFacing
#endif

// The varyings are declared in the order of the vertex stage's outputs (the instance values first): sokol-shdc matches them
// by that order.
@include_block fa_inst_flags
@include_block fa_inst_in
// The resolve of the visibility image (mesh_visbuf.glsl) rebuilds these from the triangle: globals there, not varyings.
#ifdef FA_VIS_RESOLVE
vec3 fa_world_pos;
vec3 fa_world_normal;
vec4 fa_world_tangent;
vec2 fa_uv;
vec4 fa_vertex_color;
#else
in vec3 fa_world_pos;
in vec3 fa_world_normal;
in vec4 fa_world_tangent;
in vec2 fa_uv;
in vec4 fa_vertex_color;
#endif

@include_block fa_types
@include_block fa_pv_globals

// The dithered cross-fade between two levels of detail (MeshRenderer.lodCrossFade, LodGroup.crossFade): the renderer draws both levels
// for a few frames, the one fading in with fa_gi.w = +a and the one fading out with -a (0 < a < 1). A screen-space pattern (interleaved
// gradient noise, no texture) picks the pixels: the level fading in keeps those where it is below a, the other those where it is not, so
// the two levels cover every pixel exactly once. A draw with fa_gi.w = 0 returns at once.
// Only the programs that already may discard have it: a program with FA_LOD_DITHER (the engine's own mesh and prepass programs a
// fading draw uses: mesh_lod, mesh_skin_lod, prepass_lod, prepass_skin_lod) and a material with alphaMode "clip" (FA_ALPHA_CLIP). The
// others (every draw that does not fade) have no discard at all, so a tile-based GPU keeps its early depth test and hidden surface
// removal for them.
#if defined(FA_LOD_DITHER) || defined(FA_ALPHA_CLIP)
// The ordered pattern (interleaved gradient noise of the pixel, 0..1): stable in screen space, so a temporal resolve keeps it.
float fa_dither_noise() {
    highp float n = fract(52.9829189 * fract(dot(FA_FRAG_XY, vec2(0.06711056, 0.00583715))));
    return n;
}

void fa_lod_dither() {
    float a = fa_gi.w;
    if (a != 0.0) {
        float n = fa_dither_noise();
        if (a > 0.0 ? n >= a : n < -a) { discard; }
    }
}
#endif
// A colour as params give it (sRGB, like every colour picked) in the space the scene shades in: linear light in a linear
// scene. Part of the snippet contract (docs/SHADERS.md, "Engine values").
vec3 fa_param_color(vec3 c) {
    vec3 v = max(c, vec3(0.0));
    vec3 lin = mix(pow((v + 0.055) / 1.055, vec3(2.4)), v / 12.92, step(v, vec3(0.04045)));
    return fa_retro.z > 0.5 ? lin : c;
}
@end

@block fa_fs_rest
@include_block fa_virtual
#ifdef FA_ALPHA_CLIP
// The cutout of the main and the prepass fragment stages (the shadow stage cuts at alphaCutoff alone, so its holes do not shimmer).
// A material of its own and the impostors cut hard: a fragment below alphaCutoff is discarded. The engine's clip program
// (FA_CLIP_BAND, mesh_clip.glsl: a MeshRenderer whose material has alphaMode "clip") also softens the edge: where the camera has
// multisampling (fa_layers_c.w = 1) the coverage of the pixel is the sharpened alpha (the pipeline has alpha to coverage on, and
// reads the returned value); otherwise the band of alpha just above alphaCutoff (as wide as the alpha changes over one pixel, at
// least 0.02) keeps a share of its pixels, picked by the ordered pattern of fa_lod_dither. Returns the alpha to write.
float fa_alpha_clip(float alpha) {
#ifdef FA_CLIP_BAND
    float w = fwidth(alpha);  // before any discard: it takes a derivative
    if (fa_layers_c.w > 0.5) {
        float cover = clamp((alpha - alphaCutoff) / max(w, 1e-3) + 0.5, 0.0, 1.0);
        if (cover <= 0.0) { discard; }
        return cover;
    }
    if (alpha < alphaCutoff) { discard; }
    float band = (alpha - alphaCutoff) / clamp(w, 0.02, 0.25);
    if (band < 1.0 && fa_dither_noise() >= band) { discard; }
    return alpha;
#else
    if (alpha < alphaCutoff) { discard; }
    return alpha;
#endif
}
#endif

// Loads the instanced params the vertex stage passed on into the globals the generator declared (surface() reads them).
void fa_inst_load() {
#if FA_NINST == 1
    fa_instance_unpack(fa_inst_v0, vec4(0.0), vec4(0.0));
#elif FA_NINST == 2
    fa_instance_unpack(fa_inst_v0, fa_inst_v1, vec4(0.0));
#elif FA_NINST == 3
    fa_instance_unpack(fa_inst_v0, fa_inst_v1, fa_inst_v2);
#endif
}

// The sRGB transfer functions (the CPU side is engine/render/src/color_space.h) and the fix of one texture sample: 0 = as
// sampled, 1 = sRGB-encoded values -> linear (a colour texture the GPU did not decode), 2 = linear -> sRGB-encoded (a data
// texture the GPU decoded as sRGB, or any texture in a gamma scene).
vec3 fa_srgb_to_linear(vec3 c) {
    c = max(c, vec3(0.0));
    return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, step(c, vec3(0.04045)));
}
vec3 fa_linear_to_srgb(vec3 c) {
    c = max(c, vec3(0.0));
    return mix(1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, c * 12.92, step(c, vec3(0.0031308)));
}
vec3 fa_tex_fix(vec3 c, float mode) {
    // Explicit branches on a uniform: a gamma scene (mode 0) skips both pow() blocks instead of computing and discarding them.
    if (mode > 1.5) {
        c = fa_linear_to_srgb(c);
    } else if (mode > 0.5) {
        c = fa_srgb_to_linear(c);
    }
    return c;
}

// Retro 3D (M80.4). The texture coordinates of an affine draw left the vertex stage times w (fa_retro_uv_out): times gl_FragCoord.w (the
// interpolated 1 / w) they are the screen-space linear coordinates.
vec2 fa_retro_uv(vec2 uv) {
    return fa_retro_b.z > 0.5 ? uv * gl_FragCoord.w : uv;
}
// The 4x4 Bayer matrix at the pixel, in (0, 1) with the mean 0.5.
float fa_bayer4(vec2 frag) {
    ivec2 p = ivec2(frag) & 3;
    int a = 2 * ((p.x & 1) ^ (p.y & 1)) + (p.y & 1);
    int b = 2 * ((p.x >> 1) ^ (p.y >> 1)) + (p.y >> 1);
    return (float(4 * a + b) + 0.5) / 16.0;
}
// The lit colour quantised to fa_retro.x bits per channel (rounded to the nearest level, or with the ordered dither added before the floor).
vec3 fa_retro_depth(vec3 c) {
    c = clamp(c, 0.0, 1.0);
    if (fa_retro.z > 0.5) { c = fa_linear_to_srgb(c); }
    float levels = exp2(fa_retro.x) - 1.0;
    float t = fa_retro.y > 0.5 ? fa_bayer4(FA_FRAG_XY) : 0.5;
    c = floor(c * levels + t) / levels;
    if (fa_retro.z > 0.5) { c = fa_srgb_to_linear(c); }
    return c;
}
float fa_fix_of(float packed, float scale) { return mod(floor(packed / scale + 0.01), 4.0); }

// Where the standard maps are read. A program whose surface() replaces them defines it (terrain.glsl).
#ifndef FA_STD_UV
#define FA_STD_UV(uv) (uv)
#endif

// What a MeshRenderer without a material draws: texture * color, normal map, metallic/roughness maps, occlusion,
// emissive. surface() starts from it.
Surface fa_standard_surface(in SurfaceInput i) {
    Surface s;
    vec4 base_t;
    FA_VT_READ(base_t, fa_tex, fa_vt[0], FA_STD_UV(i.uv))
    base_t.rgb = fa_tex_fix(base_t.rgb, fa_fix_of(fa_maps.w, 1.0));
    vec4 albedo4 = base_t * fa_base_color * i.vertex_color;
    s.albedo = albedo4.rgb;
    s.alpha = albedo4.a;
    s.normal = i.world_normal;
    s.hair_flow = vec2(0.0);
    if (fa_maps.z > 0.5) {
        vec4 normal_t;
        FA_VT_READ(normal_t, fa_normal_tex, fa_vt[1], i.uv)
        vec3 m = fa_tex_fix(normal_t.xyz, fa_fix_of(fa_maps.w, 16.0)) * 2.0 - 1.0;
        if (fa_layers_f.w > 0.5 && fa_layers_e.x > 0.0) {
            s.hair_flow = m.xy;  // hair with a flow map: the normal map's RG is the strand direction, not a bump
        } else {
            m.xy *= fa_maps.x;
            s.normal = fa_tangent_normal(i, m);
        }
    }
    vec4 mrt;
    FA_VT_READ(mrt, fa_mr_tex, fa_vt[2], FA_STD_UV(i.uv))
    mrt.rgb = fa_tex_fix(mrt.rgb, fa_fix_of(fa_maps.w, 64.0));
    s.metallic = clamp(fa_pbr.x * mrt.b, 0.0, 1.0);
    s.roughness = clamp(fa_pbr.y * mrt.g, 0.05, 1.0);
    vec4 occ_t;
    FA_VT_READ(occ_t, fa_occlusion_tex, fa_vt[3], i.uv)
    vec3 occ_f = fa_tex_fix(occ_t.rgb, fa_fix_of(fa_maps.w, 256.0));
    s.occlusion = 1.0 + fa_maps.y * (occ_f.r - 1.0);
    vec4 emissive_t;
    FA_VT_READ(emissive_t, fa_emissive_tex, fa_vt[4], i.uv)
    if (fa_retro_b.w > 0.0) { emissive_t = vec4(1.0); }  // the slot holds the ground's atlas (fa_ground_blend)
    s.emission = fa_emissive.rgb + fa_model_emissive.rgb * fa_tex_fix(emissive_t.rgb, fa_fix_of(fa_maps.w, 4.0));
    // The material layers: the factors of the MeshRenderer / glTF material, times the textures the importer packed into the maps.
    s.clearcoat = fa_layers_a.x;
    s.clearcoat_roughness = fa_layers_a.y;
    s.anisotropy = fa_layers_a.z;
    s.anisotropy_rotation = fa_layers_a.w;
    s.sheen_color = fa_layers_b.rgb;
    s.sheen_roughness = fa_layers_b.w;
    s.specular = fa_layers_c.x;
    s.ior = fa_layers_c.y;
    s.specular_color = fa_layers_d.rgb;
    s.transmission = fa_tr_a.x;
    s.thickness = fa_tr_a.y;
    s.attenuation_distance = fa_tr_a.z;
    s.attenuation_color = fa_tr_b.rgb;
    s.hair = fa_layers_e.x;
    s.hair_shift = fa_layers_e.y;
    s.hair_secondary_shift = fa_layers_e.z;
    s.hair_wrap = fa_layers_e.w;
    s.hair_secondary_color = fa_layers_f.rgb;
    float packed_maps = fa_layers_c.z;
    if (packed_maps > 0.5) {
        if (mod(packed_maps, 2.0) > 0.5) {
            s.clearcoat *= occ_f.g;
            s.clearcoat_roughness *= occ_f.b;
            s.sheen_roughness *= occ_t.a;
        }
        if (packed_maps > 1.5) {
            s.anisotropy *= mrt.r;
            s.specular *= mrt.a;
        }
    }
    return s;
}

// A hash of a 2D cell to 0..1 and the value noise built on it (the stable mask of the puddles and the drops of the ripples: the hash is of the
// integer cell, never of the time, so a puddle stays where it is).
float fa_hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}
// The value noise of a lattice that wraps after `period` cells: the pattern repeats every `period` cells, so a position far from the origin gets
// the same value as the position a whole number of periods nearer (fa_weather_origin).
float fa_vnoise(vec2 p, float period) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    vec2 a = mod(i, period);
    vec2 b = mod(i + 1.0, period);
    return mix(mix(fa_hash21(a), fa_hash21(vec2(b.x, a.y)), f.x), mix(fa_hash21(vec2(a.x, b.y)), fa_hash21(b), f.x), f.y);
}

// Where the puddles and the ripples stand does not move when the world origin does (a floating-origin rebase shifts every local position, M75.4): they
// are placed by the absolute position, with the origin taken modulo 1280 metres. 1280 is a whole number of cells of every pattern below (0.4 * 1280 = 512 cells of
// the puddles' first octave, 1.3 * 1280 = 1664 of the second, 3 * 1280 = 3840 of the ripples), whose lattices wrap after those counts, so the
// modulo changes nothing but the size of the numbers: a float keeps its millimetres. The CPU hands the origin's x and z in whole metres in
// fa_weather4.xy (Frame::weatherOrigin; the origin is rounded to whole metres, so a rebase by a fraction of a metre would move them by less than
// one, and the engine's rebases are whole steps). Two plain floats, not one packed number: the Metal compiler of the Apple GPUs fails on the
// clip program when this is decoded in the shader.
vec2 fa_weather_origin() {
    return fa_weather4.xy;
}

// The metres one pixel covers on the ground (the derivatives of the world position: every pixel of the 2 x 2 quad must run it).
float fa_world_footprint() {
#ifdef FA_VIS_RESOLVE
    vec3 spread = abs(fa_vis_ddx_world) + abs(fa_vis_ddy_world);  // fwidth, from the triangle: a quad here spans others
    return max(spread.x, spread.z);
#else
    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));
#endif
}
// The footprint of this fragment, taken once at the start of main() (fa_world_footprint() is a derivative: it runs where every pixel of the quad does,
// before any branch, discard or early return, like fa_rt_slope).
float fa_footprint = 0.0;

// The rain ripples on the water of a puddle (M109): a grid of 0.33 m cells, each with one drop whose ring grows from the drop's place (up to
// 0.15 of a cell, 5 cm, off the cell's middle) to a radius of 0.35 of a cell (12 cm) over 4/3 of a second, then the drop starts again; each cell
// has a phase of its own. The ring is clipped by the cell, so its slope is faded to 0 over the last 0.15 of a cell before the edge (a ring that
// reaches the edge does not end in a straight line). The speed of the rings does not depend on the rain: the rain rate only decides how many cells
// have a drop (0.3 of them in a drizzle, all in a downpour), so a changing rain never jumps the phase. The result is the slope the rings give
// the water, in x and z: 0 where no ring runs. `xz` is the local position plus fa_weather_origin(), `footprint` the metres one
// pixel covers on the ground. The rings are a sine of a wavelength of 3 cm: the amplitude fades to 0 as a wavelength gets down to 2 pixels (from 4),
// so the water does not shimmer far away or at a grazing angle.
vec2 fa_ripples(vec2 xz, float rain, float footprint) {
    float px = footprint * 3.0;  // in cells (the wavelength is 2 pi / 70 = 0.09 of one)
    float aa = 1.0 - smoothstep(0.0225, 0.045, px);
    if (aa <= 0.0) { return vec2(0.0); }
    vec2 uv = xz * 3.0;
    vec2 cell = mod(floor(uv), 3840.0);
    if (fa_hash21(cell + 71.0) > 0.3 + 0.7 * rain) { return vec2(0.0); }
    vec2 f = fract(uv) - 0.5;
    vec2 d = f - (vec2(fa_hash21(cell + 3.0), fa_hash21(cell + 29.0)) - 0.5) * 0.3;
    float t = fract(fa_time.x * 0.75 + fa_hash21(cell + 17.0));
    float r = length(d);
    float ring = r - t * 0.35;
    float edge = smoothstep(0.0, 0.15, 0.5 - max(abs(f.x), abs(f.y)));
    float fade = (1.0 - t) * (1.0 - smoothstep(0.0, 0.14, abs(ring))) * edge;
    return d / max(r, 1.0e-4) * (sin(ring * 70.0) * fade * aa);
}

// The roof map of the weather look (M109, docs/OUTDOORS.md "Roofs: the cover map"): the CPU's PrecipitationCover, a window of 32 x 32 cells of 1 m (the 32 and
// the 31 below are kPrecipGridSide: light_clusters.h static_asserts that kCoverCells is its square),
// is in the light data texture from the texel fa_weather3.x on (four cells to a texel: ring slot (ix & 31) * 32 + (iz & 31) is component slot & 3 of
// texel slot >> 2; the height of the roof over the cell, -1e30 = open or unknown). Read with texelFetch straight from the texture (the block that
// declares fa_light_texel is not part of every program that has this function). 1 when a point at height y is under the roof of cell (ix, iz); a
// cell outside the window (org = its lowest cell) is open.
float fa_cover_cell(int ix, int iz, float y, int base, ivec2 org) {
    if (ix < org.x || ix >= org.x + 32 || iz < org.y || iz >= org.y + 32) { return 0.0; }
    int slot = (ix & 31) * 32 + (iz & 31);
    int t = base + (slot >> 2);
    vec4 v = texelFetch(sampler2D(FA_LIGHT_TEX, FA_LIGHT_SMP), ivec2(t & 1023, t >> 10), 0);
    int c = slot & 3;
    float roof = c == 0 ? v.x : (c == 1 ? v.y : (c == 2 ? v.z : v.w));
    return y < roof - 0.05 ? 1.0 : 0.0;
}

// How much of the weather look a surface is spared by a roof, 0..1 (1 = under one): the fragment's position pushed 0.3 m along its geometric normal
// (the inner face of a wall lands in the covered cell, its outer face in the open one, the floor 0.3 m above itself) is under the roof of its cell,
// the four cells around it blended bilinearly (written out, never a loop: a texelFetch loop made the WARP of Windows lose the device) and the
// blend sharpened with a smoothstep, so the 1 m cells do not show as steps. 0 without a map (fa_weather3.x < 0).
float fa_shelter(vec3 geo_n) {
    if (fa_weather3.x < 0.0) { return 0.0; }
    vec3 p = fa_world_pos + normalize(geo_n) * 0.3;
    vec2 q = p.xz - 0.5;
    vec2 b = floor(q);
    vec2 f = q - b;
    int ix = int(b.x);
    int iz = int(b.y);
    int base = int(fa_weather3.x);
    ivec2 org = ivec2(int(fa_weather3.y), int(fa_weather3.z));
    float s00 = fa_cover_cell(ix, iz, p.y, base, org);
    float s10 = fa_cover_cell(ix + 1, iz, p.y, base, org);
    float s01 = fa_cover_cell(ix, iz + 1, p.y, base, org);
    float s11 = fa_cover_cell(ix + 1, iz + 1, p.y, base, org);
    return smoothstep(0.25, 0.75, mix(mix(s00, s10, f.x), mix(s01, s11, f.x), f.y));
}

// The look of the weather on a lit surface (M109, docs/OUTDOORS.md "The weather look"): fa_weather.x is the wetness, .y the snow cover and
// .w the puddles, all already times the draw's weatherResponse (MeshRenderer, Terrain3D), so a draw that opts out never gets here. `geo_n`
// is the geometric normal (SurfaceInput.world_normal). Runs after surface() and the decals, so it reads the final normal. Snow lies where the
// normal faces up (smoothstep(0.35, 0.75, n.y)) and covers the wetness and the puddles there.
// Wet: a porous (1 - metallic) surface darkens by up to 40 %, its roughness falls toward 0.25 and a thin clear coat (0.3, roughness 0.1)
// appears unless the material has a stronger one. Snow: albedo toward white (0.85 in a linear scene, 0.92 otherwise), roughness toward 0.9,
// no metal, no coat. Puddles: only where the geometric normal is within about 20 degrees of up. The ground's own noise (two octaves of value
// noise of the absolute x and z, no texture) is the depth: the water stands where the noise is below puddles * 0.5, so the low spots fill first
// and half the flat ground is under water at 1. Water: albedo down by up to 45 %, no metal, roughness 0.02, the normal flattened toward up
// and a clear coat of roughness 0.03; while it rains (fa_weather2.x > 0) the normal also gets the ripples (fa_ripples). All of them at 0
// return at once: the surface is untouched. A surface under a roof (fa_shelter) gets the three times (1 - its shelter): the ripples go with the puddles.
void fa_apply_weather(inout Surface s, vec3 geo_n) {
    float wet = clamp(fa_weather.x, 0.0, 1.0);
    float snow = clamp(fa_weather.y, 0.0, 1.0);
    float pud = clamp(fa_weather.w, 0.0, 1.0);
    if (wet <= 0.0 && snow <= 0.0 && pud <= 0.0) { return; }
    // The ground a pixel covers, in metres, for the ripples (taken at the start of main()).
    float footprint = fa_footprint;
    // Under a roof (fa_shelter) none of it falls: the surface keeps what it has.
    float open_sky = 1.0 - fa_shelter(geo_n);
    wet *= open_sky;
    snow *= open_sky;
    pud *= open_sky;
    if (wet <= 0.0 && snow <= 0.0 && pud <= 0.0) { return; }
    float cover = snow * smoothstep(0.35, 0.75, normalize(s.normal).y);
    float porous = 1.0 - clamp(s.metallic, 0.0, 1.0);
    float w = wet * (1.0 - cover);
    s.albedo *= 1.0 - 0.4 * w * porous;
    s.roughness = mix(s.roughness, min(s.roughness, 0.25), w);
    float coat = 0.3 * w * porous;
    if (coat > s.clearcoat) {
        s.clearcoat = coat;
        s.clearcoat_roughness = 0.1;
    }
    float flat_up = pud > 0.0 ? smoothstep(0.93, 0.985, geo_n.y) : 0.0;
    if (flat_up > 0.0) {
        vec2 xz = fa_world_pos.xz + fa_weather_origin();  // not the local position: a rebase of the world origin moves no puddle
        float depth = smoothstep(0.25, 0.75, fa_vnoise(xz * 0.4, 512.0) * 0.65 + fa_vnoise(xz * 1.3 + 7.1, 1664.0) * 0.35);
        float a = smoothstep(0.0, 0.08, pud * 0.5 - depth) * flat_up * (1.0 - cover);
        if (a > 0.0) {
            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), a);
            float rain = clamp(fa_weather2.x, 0.0, 1.0);
            if (rain > 0.0) {
                vec2 g = fa_ripples(xz, rain, footprint);
                n += vec3(g.x, 0.0, g.y) * a;
            }
            s.normal = normalize(n);
            s.albedo *= 1.0 - 0.45 * a;
            s.metallic *= 1.0 - a;
            s.roughness = mix(s.roughness, 0.02, a);
            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.03, a);
            s.clearcoat = max(s.clearcoat, a);
        }
    }
    float white = fa_retro.z > 0.5 ? 0.85 : 0.92;
    s.albedo = mix(s.albedo, vec3(white), cover * 0.95);
    s.metallic *= 1.0 - cover;
    s.roughness = mix(s.roughness, 0.9, cover);
    s.clearcoat *= 1.0 - cover;
}
@end

// The sky the surface reflects, shared with the full-shader template (mesh_full_common.glsl includes this block after it has
// declared fa_env_sky, fa_env_horizon, fa_atlas and the probe parameters).
@block fa_env_funcs
@include_block fa_sh
// ---- the probe atlas (M73-P3c) ----
// Each map is octahedral (probe.cpp oct_encode, whose operations these are): the half of the sphere around +Y is the inner diamond, the
// other half the four corners, y down the image. A tile is laid out as probe_layout (probe.h) says: level 0 (resolution texels and a
// one-texel border all round) at the origin, level k >= 1 in a column to its right, the SH row last. Level k holds the scene convolved with
// the GGX lobe of roughness k / (levels - 1). The border holds the texel across the edge, so a bilinear tap at the edge of a level never
// reads a neighbour's texels.
vec2 fa_oct_encode(vec3 d) {
    float s = abs(d.x) + abs(d.y) + abs(d.z);
    vec3 p = d / max(s, 1.0e-12);
    vec2 e = vec2(p.x, p.z);
    if (p.y < 0.0) {
        e = vec2((1.0 - abs(p.z)) * (p.x < 0.0 ? -1.0 : 1.0), (1.0 - abs(p.x)) * (p.z < 0.0 ? -1.0 : 1.0));
    }
    return e;
}

// The atlas' size in texels, read from the image: it is square, or taller than wide while a RealtimeGI's band of blocks is in it (every lookup divides
// by this, never by a single number).
vec2 fa_atlas_size() {
    return vec2(textureSize(sampler2D(fa_probe_atlas, fa_env_smp), 0));
}

// Level `lv` (0, 1, ...) of the tile at `origin` with `res` texels per side, read in direction coordinate e.
vec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e) {
    float size = res / float(1 << lv);
    float lx = lv == 0 ? 0.0 : res + 2.0;
    float ly = lv == 0 ? 0.0 : res - res / float(1 << max(lv - 1, 0)) + 2.0 * float(lv - 1);  // (max: no negative shift in the branch not taken)
    vec2 px = origin + vec2(lx, ly) + vec2(1.0) + (e * 0.5 + vec2(0.5)) * size;
    return textureLod(sampler2D(fa_probe_atlas, fa_env_smp), px / fa_atlas_size(), 0.0).rgb;
}

// The light the tile sends toward direction d to a surface of the given roughness: the two nearest levels, blended.
vec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough) {
    float levels = res > 64.5 ? 5.0 : (res > 32.5 ? 4.0 : 3.0);
    float f = clamp(rough, 0.0, 1.0) * (levels - 1.0);
    int k = int(min(floor(f), levels - 2.0));
    float t = f - float(k);
    vec2 e = fa_oct_encode(d);
    vec3 a = fa_probe_level(origin, res, k, e);
    if (t < 0.002) { return a; }
    return mix(a, fa_probe_level(origin, res, k + 1, e), t);
}

// Coefficient k (0..8, the order of ShL2) of the tile's spherical harmonics: the texel k of its last row, read at its centre (no filtering).
vec3 fa_probe_sh_coef(vec2 origin, float res, int k) {
    vec2 px = origin + vec2(float(k) + 0.5, res + 2.5);
    vec3 v = textureLod(sampler2D(fa_probe_atlas, fa_env_smp), px / fa_atlas_size(), 0.0).rgb;
    if (fa_atlas.y > 0.5) { v = (v * 255.0 - 128.0) * (4.0 / 127.0); }  // RGBA8: clamp(c / 4, -1, 1) * 127 / 255 + 128 / 255 (0 is the byte 128)
    return v;
}

#ifdef FA_ENV_PARALLAX
// Box projection (parallax): the reflection ray from the surface point, followed to the probe's box and read from the probe's own position.
vec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz) {
    if (posw.w < 0.5) { return d; }
    vec3 pu = vec3(dot(bx.xyz, fa_world_pos) + bx.w, dot(by.xyz, fa_world_pos) + by.w, dot(bz.xyz, fa_world_pos) + bz.w);
    vec3 du = vec3(dot(bx.xyz, d), dot(by.xyz, d), dot(bz.xyz, d));
    float tx = du.x > 1.0e-6 ? (1.0 - pu.x) / du.x : (du.x < -1.0e-6 ? (-1.0 - pu.x) / du.x : 1.0e30);
    float ty = du.y > 1.0e-6 ? (1.0 - pu.y) / du.y : (du.y < -1.0e-6 ? (-1.0 - pu.y) / du.y : 1.0e30);
    float tz = du.z > 1.0e-6 ? (1.0 - pu.z) / du.z : (du.z < -1.0e-6 ? (-1.0 - pu.z) / du.z : 1.0e30);
    tx = tx > 0.0 ? tx : 1.0e30;
    ty = ty > 0.0 ? ty : 1.0e30;
    tz = tz > 0.0 ? tz : 1.0e30;
    float t = min(tx, min(ty, tz));
    if (t > 1.0e29) { return d; }
    vec3 r = fa_world_pos + d * t - posw.xyz;
    return dot(r, r) > 1.0e-10 ? normalize(r) : d;
}
#endif

// The lightning flash (M109, fa_weather.z, 0..1): it multiplies the ambient light and the reflected environment by 1 + 3 * flash (the visible
// sky by the same, sky.glsl and the CPU side). 1 exactly at 0: a scene without lightning is drawn as before.
float fa_flash_gain() { return 1.0 + 3.0 * clamp(fa_weather.z, 0.0, 1.0); }

// The environment the surface reflects. The base is the sky: with a sky material (fa_env_sky.w = 1) its tile of the probe atlas, written
// from the sky the material draws and prefiltered by roughness (roughness 0 reads the first level, 1 the last); without one the gradient
// of skyColor and horizonColor (the horizon color, darker, below the horizon), rougher surfaces seeing a blurrier, flatter version of it
// (a cheap stand-in for a prefiltered cubemap). The reflection probes that reach the draw (at most two, with their shares, fa_rpa_tile.w
// and fa_rpb_tile.w; the sky keeps the rest) replace their share of it. The sky's tile and the two probes are the three turns of one
// loop: ONE call of fa_probe_radiance, a probe's direction projected on its box first (FA_ENV_PARALLAX).
vec3 fa_environment(vec3 d, float rough) {
    float sky = 1.0 - fa_rpa_tile.w - fa_rpb_tile.w;
    vec3 outc = vec3(0.0);
    if (sky > 0.0005 && fa_env_sky.w < 0.5) {
        float blur = rough * rough;
        float h = clamp(d.y * (1.0 - 0.7 * blur), 0.0, 1.0);
        vec3 up = mix(fa_env_horizon.rgb, fa_env_sky.rgb, pow(h, 0.55));
        vec3 down = fa_env_horizon.rgb * 0.55;
        float k = smoothstep(-0.05 - 0.6 * blur, 0.05 + 0.6 * blur, d.y);
        vec3 e = mix(down, up, k);
        outc = mix(e, 0.5 * (fa_env_sky.rgb + fa_env_horizon.rgb) * 0.8, blur * 0.6) * sky;
    }
    for (int t = 0; t < 3; t++) {
        vec2 origin = fa_atlas.zw;  // t = 0: the sky's tile (fa_env_sky.w = 1)
        float res = 128.0;
        float wgt = sky;
        bool run = sky > 0.0005 && fa_env_sky.w > 0.5;
        vec3 dd = d;
        if (t > 0) {  // t = 1, 2: the reflection probe a and b
            vec4 tile = t == 1 ? fa_rpa_tile : fa_rpb_tile;
            origin = tile.xy;
            res = tile.z;
            wgt = tile.w;
            run = tile.w > 0.0;
#ifdef FA_ENV_PARALLAX
            vec4 pw = t == 1 ? fa_rpa_pos : fa_rpb_pos;
            vec4 bx = t == 1 ? fa_rpa_bx : fa_rpb_bx;
            vec4 by = t == 1 ? fa_rpa_by : fa_rpb_by;
            vec4 bz = t == 1 ? fa_rpa_bz : fa_rpb_bz;
            if (run) { dd = fa_probe_box_dir(d, pw, bx, by, bz); }
#endif
        }
        if (run) { outc += fa_probe_radiance(origin, res, dd, rough) * wgt; }
    }
    return outc * fa_flash_gain();
}

// The ambient light a surface facing n receives: SceneSettings.ambientLight, or with a sky material (and with a physical sky or an HDRI
// environment) the light of that sky toward n: its radiance as nine spherical-harmonics coefficients (L2, the SH row of the sky's tile),
// convolved with the clamped cosine and divided by pi (fa_sh_eval), which replaces ambientLight. A sky of one color gives that color
// from every side; a sky with a bright sun or a bright horizon is smooth (three bands) and never negative. A reflection probe that
// reaches the draw gives the SH row of its own tile for its share (the coefficients are blended, the light is one evaluation). The
// same value the `ambient()` hook of a custom material receives as `ambientColor` (fa_indirect_diffuse: a baked lightmap texel or the
// light probes of a covered fragment take its place).
vec3 fa_ambient_light(vec3 n) {
    float sa = fa_rpa_tile.w, sb = fa_rpb_tile.w;
    float sky = 1.0 - sa - sb;
    vec3 amb = vec3(0.0);
    bool tile = fa_env_sky.w > 0.5;
    vec3 c[9];
    for (int k = 0; k < 9; ++k) { c[k] = vec3(0.0); }
    if (sky > 0.0005) {
        if (tile) {
            for (int k = 0; k < 9; ++k) { c[k] = fa_probe_sh_coef(fa_atlas.zw, 128.0, k) * sky; }
        } else {
            amb = fa_ambient.rgb * sky;
        }
    }
    if (sa > 0.0) {
        for (int k = 0; k < 9; ++k) { c[k] += fa_probe_sh_coef(fa_rpa_tile.xy, fa_rpa_tile.z, k) * sa; }
    }
    if (sb > 0.0) {
        for (int k = 0; k < 9; ++k) { c[k] += fa_probe_sh_coef(fa_rpb_tile.xy, fa_rpb_tile.z, k) * sb; }
    }
    if (tile || sa > 0.0 || sb > 0.0) { amb += fa_sh_eval(c, n); }
    return amb * fa_flash_gain();
}

// Analytic split-sum environment BRDF (Karis, "Physically Based Shading on Mobile"): scale and bias of F0.
vec2 fa_env_brdf(float rough, float ndv) {
    vec4 c0 = vec4(-1.0, -0.0275, -0.572, 0.022);
    vec4 c1 = vec4(1.0, 0.0425, 1.04, -0.04);
    vec4 r = rough * c0 + c1;
    float a004 = min(r.x * r.x, exp2(-9.28 * ndv)) * r.x + r.y;
    return vec2(-1.04, 1.04) * a004 + r.zw;
}

// Image-based lighting: the sky reflected in a surface with normal n seen from direction v (surface -> eye), weighted by the
// environment BRDF. f0 is the reflectance at normal incidence (0.04 for a dielectric, the albedo for a metal).
vec3 fa_sky_reflection(vec3 n, vec3 v, vec3 f0, float roughness) {
    float ndv = max(dot(n, v), 1e-4);
    vec3 r = reflect(-v, n);
    vec2 ab = fa_env_brdf(roughness, ndv);
    return fa_environment(r, roughness) * (f0 * ab.x + ab.y);
}
@end

// What a "custom" material's helpers may call in every fragment program, not only the main one: the shadow and prepass fragment
// shaders (fa_fs_surface) also compile the snippet, whose light(), ambient(), lighting() and helpers are never run there. The sky
// functions are real, the light functions answer "no lights" so the snippet compiles.
@block fa_light_shared
#ifdef FA_CUSTOM_LIGHT
// A sample that lights nothing (what a light number outside the range gives).
LightSample fa_no_light() {
    LightSample none;
    none.direction = vec3(0.0, 1.0, 0.0);
    none.color = vec3(0.0);
    none.attenuation = 0.0;
    none.shadow = 1.0;
    none.distance = 0.0;
    none.type = 0;
    return none;
}
// What the engine's own lighting adds for the sky: its reflection weighted by the environment BRDF of this surface (s.metallic,
// s.roughness, s.albedo, s.normal) times s.occlusion, with the material layers (clear coat, sheen, anisotropy, specular and ior of
// the Surface) when they are set.
vec3 fa_sky_light(in SurfaceInput i, in Surface s) {
    float metallic = clamp(s.metallic, 0.0, 1.0);
    float roughness = clamp(s.roughness, 0.05, 1.0);
    vec3 f0 = mix(vec3(0.04), s.albedo, metallic);
    vec3 n = normalize(s.normal);
    FaLayers lay = fa_layers_setup(i, s, n, i.view_dir, metallic, roughness, f0);
    return fa_layers_ibl(lay, n, i.view_dir, f0, roughness, s.occlusion);  // without a layer the same as fa_sky_reflection(...) * occlusion
}
#endif
@end

// What only the main fragment shader has (the snippet's light(), ambient() and lighting() call these, so the block comes before
// the snippet): the light array (light_data.glsl), the shadow coordinate and lookup (shadow_common.glsl), the sky, and the light
// samples and the custom-light hooks (light_loop.glsl).
@block fa_fs_light
// The lightmap varying of the vertex stage (M73.4a, declared last there too: the varyings of the two stages match by order). Declared
// here, before the light functions, because a baked light is skipped on a lightmapped fragment (fa_light_baked, light_data.glsl).
#ifdef FA_VIS_RESOLVE
vec3 fa_lm = vec3(0.0);  // a clustered mesh is never lightmapped
#else
in vec3 fa_lm;
#endif
@include_block fa_cube_face
@include_block fa_light_data
@include_block fa_decals

const float FA_PI = 3.14159265;

@include_block fa_shadow_common

// What a pixel covers of depth along this surface (M79 POLISH-RC): a surface seen at a grazing angle changes depth fast from one pixel to the next,
// and the sample of a multisampled fragment or of the jittered camera sits up to a pixel from the texel read, so the depth tolerance of the traced
// mask grows with it. Taken ONCE per fragment, by fa_cluster_begin at the start of main() (light_loop.glsl), where the four pixels of the 2x2 quad
// run together: a derivative needs them, and the shadow functions below run in the light loop (after a `continue` for a baked light that a lightmapped
// fragment takes and its neighbour may not, and once per light of a cluster that differs between neighbours). 0 until fa_cluster_begin runs.
float fa_rt_slope = 0.0;

// The directional shadow of the fragment: 1 lit, 0 in shadow (the cascaded shadow of shadow_common.glsl at the fragment's world position).
//
// M79-P2a-1: with ray traced shadows (fa_ct_b.y = 1: an opaque mesh that receives shadows, view 28 holds the image of the shadow kernel) the sun's
// shadow is the kernel's visibility of this pixel (docs/design/ARCHITECTURE_RT_EFFECTS.md): the texel the fragment's world position projects to, read
// when it holds the same surface (its depth, in g, is the fragment's within what a pixel covers). Where it does not (the edge of a silhouette, a
// pixel the camera's jitter moved) the cascades answer, as they do for every draw that takes no mask.
// M79-P2a-2: casters the rays do not see (terrain, impostors, GPU-driven meshes, cutouts, instances over the cap...) are only in the cascades, so
// when the scene has any (fa_ct_b.z = 1) the shadow is the darker of the two: nothing loses its shadow, and a traced caster is shadowed by both
// with the cascades' resolution at its edge (the trade-off of "No caster loses its shadow").
//
// ONE call site of fa_shadow_sun, here and in every function below (D3D's compiler inlines each call: a second call site of a big helper
// costs a full copy and the compile time grows about quadratically with the size, "The shader files of the mesh program" in ARCHITECTURE_RENDERING_LIGHTING.md):
// the traced visibility is read first, the cascades are asked once afterwards, when they are needed.
//
// Glass (M125): the traced rays do not see the casters that let light through; their colour is in the image's right half
// (rt_shadow_tint.hlsl) and lands in fa_rt_tint, which the caller multiplies into the light. While the image holds it the
// renderer leaves that glass out of the maps of the traced lights (shadow_pass), so the map of fa_ct_b.z holds only what
// no ray sees of the rest. What reads no colour is lit as if the glass were not there: a draw with no mask, a texel that
// does not match, and the programs with the engine's discard (FA_ALPHA_CLIP, and FA_LOD_DITHER while a level of detail
// cross-fades): Apple's pipeline compiler fails on them with the extra code.
vec3 fa_rt_tint = vec3(1.0);  // of the light the last fa_shadow_factor / fa_shadow_local_rt answered for
vec3 fa_rt_unpack(float v) { return vec3(mod(v, 256.0), mod(floor(v / 256.0), 256.0), floor(v / 65536.0)) / 255.0; }

float fa_shadow_factor(vec3 n, vec3 l) {
    bool rt_hit = false;
    float rt_vis = 1.0;
    fa_rt_tint = vec3(1.0);
    float mode = fa_ct_b.y;  // 0 no mask, 1 the mask, 2 the mask with the glass's colour beside it
    if (mode > 0.5 && fa_pbr.z > 0.5) {
        float d = dot(fa_ct_fwd.xyz, fa_world_pos) + fa_ct_fwd.w;
        float slope = fa_rt_slope;
        vec4 pv = vec4(fa_world_pos, 1.0);
        float w = dot(fa_ct_vpw, pv);
        if (w > 1e-4) {
            vec2 ndc = vec2(dot(fa_ct_vpx, pv), dot(fa_ct_vpy, pv)) / w;
            vec2 uv = vec2(ndc.x * 0.5 + 0.5, fa_ct_a.y > 0.5 ? ndc.y * 0.5 + 0.5 : 0.5 - ndc.y * 0.5);
            if (uv.x >= 0.0 && uv.x < 1.0 && uv.y >= 0.0 && uv.y < 1.0) {
                ivec2 px = clamp(ivec2(uv * fa_ct_a.zw), ivec2(0), ivec2(fa_ct_a.zw) - 1);
                vec4 rt = texelFetch(sampler2D(fa_screen_tex, fa_shadow_smp), px, 0);
                if (rt.a > 0.5 && abs(d - rt.r) <= 0.002 * d + 0.01 + slope) {
                    rt_hit = true;
                    rt_vis = rt.g;
#if !defined(FA_ALPHA_CLIP) && !defined(FA_LOD_DITHER)
                    if (mode > 1.5) {
                        float packed = texelFetch(sampler2D(fa_screen_tex, fa_shadow_smp), px + ivec2(int(fa_ct_a.z), 0), 0).r;
                        if (packed < 16777214.5) { fa_rt_tint = fa_rt_unpack(packed); }
                    }
#endif
                }
            }
        }
    }
    float sun = 1.0;
    bool both = fa_ct_b.z > 0.5;  // casters the rays do not see: the darker of the two
    if (!rt_hit || both) { sun = fa_shadow_sun(fa_world_pos, n, l); }  // the cascades: no traced answer, or those casters
    if (rt_hit) { return both ? min(rt_vis, sun) : rt_vis; }
    return sun;
}

// One texel of the 3 x 3 block around the fragment's own, for fa_shadow_local_rt: `best` darkened by this texel's visibility of the light (the byte
// of the integer in b that `div` selects) when the texel shows the fragment's surface. A function called eight times, not a loop: a `for` over
// the nine texels with a texelFetch in it made the in-box WARP of Windows Server 2022 (D3D12 10.0.20348) lose the device on its first use.
ivec2 fa_rt_tap_px = ivec2(0);  // the last texel that showed the surface (the glass's colour is read there)
float fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, float best) {
    ivec2 at = clamp(p, ivec2(0), size - 1);
    vec4 rt = texelFetch(sampler2D(fa_screen_tex, fa_shadow_smp), at, 0);
    if (rt.a > 0.5 && abs(d - rt.r) <= tol) {
        best = min(best, mod(floor(rt.b / div), 256.0) / 255.0);
        fa_rt_tap_px = at;
    }
    return best;
}

// M125.3b (rayTracing.localShadows "many", ARCHITECTURE_RT_MANY_LIGHTS.md): what every point, spot and area light that is not baked
// (and the emissive meshes) give this fragment, shadows included: the light loop leaves those lights out. View 28 is then three images wide:
// the sun's (as above), then the glass's colour with the specular light in gba (divided by max(f0, 0.04)), then the diffuse light divided by the
// diffuse colour. The texel read is the fragment's own when it shows the same surface; where it does not, the one of its eight neighbours whose
// depth is nearest. Written out tap by tap, as fa_rt_local_tap.
ivec2 fa_rt_many_px = ivec2(-1);  // the best texel found (x < 0 = none)
float fa_rt_many_err = 1e20;
void fa_rt_many_tap(ivec2 p, ivec2 size, float d) {
    ivec2 at = clamp(p, ivec2(0), size - 1);
    vec4 rt = texelFetch(sampler2D(fa_screen_tex, fa_shadow_smp), at, 0);
    float err = abs(d - rt.r);
    if (rt.a > 0.5 && err < fa_rt_many_err) {
        fa_rt_many_err = err;
        fa_rt_many_px = at;
    }
}
vec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color) {
    vec4 pv = vec4(world, 1.0);
    float w = max(dot(fa_ct_vpw, pv), 1e-4);
    vec2 ndc = vec2(dot(fa_ct_vpx, pv), dot(fa_ct_vpy, pv)) / w;
    vec2 uv = vec2(ndc.x * 0.5 + 0.5, fa_ct_a.y > 0.5 ? ndc.y * 0.5 + 0.5 : 0.5 - ndc.y * 0.5);
    ivec2 size = ivec2(fa_ct_a.zw);
    ivec2 px = clamp(ivec2(uv * fa_ct_a.zw), ivec2(0), size - 1);
    float d = dot(fa_ct_fwd.xyz, world) + fa_ct_fwd.w;
    fa_rt_many_px = ivec2(-1);
    fa_rt_many_err = 1e20;
    fa_rt_many_tap(px, size, d);
    if (fa_rt_many_err > 0.01 + 0.004 * d) {
        fa_rt_many_tap(px + ivec2(-1, 0), size, d);
        fa_rt_many_tap(px + ivec2(1, 0), size, d);
        fa_rt_many_tap(px + ivec2(0, -1), size, d);
        fa_rt_many_tap(px + ivec2(0, 1), size, d);
        fa_rt_many_tap(px + ivec2(-1, -1), size, d);
        fa_rt_many_tap(px + ivec2(1, -1), size, d);
        fa_rt_many_tap(px + ivec2(-1, 1), size, d);
        fa_rt_many_tap(px + ivec2(1, 1), size, d);
    }
    // None of the nine shows a surface (a wire thinner than a pixel against the sky, under MSAA): further out, to three
    // texels, the nearest in depth that has light.
    if (fa_rt_many_px.x < 0) {
        fa_rt_many_tap(px + ivec2(-2, 0), size, d);
        fa_rt_many_tap(px + ivec2(2, 0), size, d);
        fa_rt_many_tap(px + ivec2(0, -2), size, d);
        fa_rt_many_tap(px + ivec2(0, 2), size, d);
        fa_rt_many_tap(px + ivec2(-2, -2), size, d);
        fa_rt_many_tap(px + ivec2(2, -2), size, d);
        fa_rt_many_tap(px + ivec2(-2, 2), size, d);
        fa_rt_many_tap(px + ivec2(2, 2), size, d);
        fa_rt_many_tap(px + ivec2(-3, 0), size, d);
        fa_rt_many_tap(px + ivec2(3, 0), size, d);
        fa_rt_many_tap(px + ivec2(0, -3), size, d);
        fa_rt_many_tap(px + ivec2(0, 3), size, d);
    }
    if (fa_rt_many_px.x < 0) { return vec3(0.0); }
    vec3 diffuse = texelFetch(sampler2D(fa_screen_tex, fa_shadow_smp), fa_rt_many_px + ivec2(2 * size.x, 0), 0).rgb;
    vec3 specular = texelFetch(sampler2D(fa_screen_tex, fa_shadow_smp), fa_rt_many_px + ivec2(size.x, 0), 0).gba;
    return diffuse_color * diffuse + spec_color * specular;
}

// M79-P2a-3: the shadow of a point, spot or area light. A light the renderer traced this frame (its texel of the shadow region has z = 1 + its slot,
// light_data.glsl) takes its visibility from the same image view 28 holds for the sun's: b packs the three traced lights as three bytes of one
// integer below 2^24 (light s: 255 v * 256^s), exact in a float, read here with floor and mod (no bit operations: legacy targets have none).
// The texel read is the fragment's own when it shows the same surface (its depth in r, the same test as the sun's); where it does not (the edge of a
// silhouette, a pixel the camera's jitter moved) the eight texels around it are tried and the DARKEST of those that show the same surface answers (a
// thin caster or a silhouette's edge then keeps its shadow from one frame to the next instead of flickering to "lit" when the jitter moves the
// fragment off the one texel that matched). When none does the cascades' counterpart is the map when the scene has casters the rays do not see
// (fa_ct_b.z = 1: the maps were drawn, the answer is the darker of the two as for the sun) and "lit" otherwise (the maps of the traced lights were
// not drawn: nothing to fall back to). The depth slope is fa_rt_slope, taken once per fragment outside the light loop.
float fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l) {
    bool traced = false;  // the light has a traced slot this frame (its visibility is in view 28, the maps may or may not have been drawn)
    float best = 2.0;     // the darkest visibility among the texels that show this surface (2 = none does)
    fa_rt_tint = vec3(1.0);
    if (fa_ct_b.w > 0.5 && fa_pbr.z > 0.5 && fa_shadow_lcfg.x > 0.5) {
        float slot = fa_light_texel(int(fa_shadow_lcfg.x + 0.5) - 1 + li).z;
        if (slot > 0.5) {
            traced = true;
            float d = dot(fa_ct_fwd.xyz, world) + fa_ct_fwd.w;
            float tol = 0.002 * d + 0.01 + fa_rt_slope;
            vec4 pv = vec4(world, 1.0);
            float w = dot(fa_ct_vpw, pv);
            if (w > 1e-4) {
                vec2 ndc = vec2(dot(fa_ct_vpx, pv), dot(fa_ct_vpy, pv)) / w;
                vec2 uv = vec2(ndc.x * 0.5 + 0.5, fa_ct_a.y > 0.5 ? ndc.y * 0.5 + 0.5 : 0.5 - ndc.y * 0.5);
                if (uv.x >= 0.0 && uv.x < 1.0 && uv.y >= 0.0 && uv.y < 1.0) {
                    ivec2 size = ivec2(fa_ct_a.zw);
                    ivec2 px0 = clamp(ivec2(uv * fa_ct_a.zw), ivec2(0), size - 1);
                    float div = slot < 1.5 ? 1.0 : (slot < 2.5 ? 256.0 : 65536.0);
                    // The fragment's own texel first: when it shows this surface it answers alone.
                    vec4 rt0 = texelFetch(sampler2D(fa_screen_tex, fa_shadow_smp), px0, 0);
                    if (rt0.a > 0.5 && abs(d - rt0.r) <= tol) {
                        best = mod(floor(rt0.b / div), 256.0) / 255.0;
                        fa_rt_tap_px = px0;
                    } else {
                        // Else the eight around it, written out (a loop here made the Windows Server 2022 WARP lose the device).
                        best = fa_rt_local_tap(px0 + ivec2(-1, -1), size, d, tol, div, best);
                        best = fa_rt_local_tap(px0 + ivec2(0, -1), size, d, tol, div, best);
                        best = fa_rt_local_tap(px0 + ivec2(1, -1), size, d, tol, div, best);
                        best = fa_rt_local_tap(px0 + ivec2(-1, 0), size, d, tol, div, best);
                        best = fa_rt_local_tap(px0 + ivec2(1, 0), size, d, tol, div, best);
                        best = fa_rt_local_tap(px0 + ivec2(-1, 1), size, d, tol, div, best);
                        best = fa_rt_local_tap(px0 + ivec2(0, 1), size, d, tol, div, best);
                        best = fa_rt_local_tap(px0 + ivec2(1, 1), size, d, tol, div, best);
                    }
#if !defined(FA_ALPHA_CLIP) && !defined(FA_LOD_DITHER)
                    // The glass's colour, beside the texel that answered. One load at whole coordinates in a dynamic branch,
                    // the kind rt0 above and the eight taps already are: no derivative, no sampler state and no loop of its
                    // own, which is what the WARP of the comment above fails on.
                    if (fa_ct_b.w > 1.5 && best <= 1.0) {
                        vec4 glass = texelFetch(sampler2D(fa_screen_tex, fa_shadow_smp), fa_rt_tap_px + ivec2(size.x, 0), 0);
                        float packed = slot < 1.5 ? glass.g : (slot < 2.5 ? glass.b : glass.a);
                        if (packed < 16777214.5) { fa_rt_tint = fa_rt_unpack(packed); }
                    }
#endif
                }
            }
        }
    }
    // ONE call site of fa_shadow_local (see fa_shadow_factor): asked when the light is not traced, or when the scene has casters the rays do
    // not see (fa_ct_b.z = 1: the answer is the darker of the two); a traced light in a scene without those never reads the maps.
    float m = 1.0;
    if (!traced || fa_ct_b.z > 0.5) { m = fa_shadow_local(li, lpos, world, n, l); }
    if (traced && best <= 1.0) { return min(best, m); }
    return m;
}

@include_block fa_env_funcs
@include_block fa_layers_env
@include_block fa_layers_light
@include_block fa_light_shared
@include_block fa_contact
@include_block fa_transmission
@include_block fa_light_hooks
@include_block fa_leaf_shadow
@include_block fa_ltc
@include_block fa_area_light
@end

@block fa_fs_nolight
#ifdef FA_CUSTOM_LIGHT
@include_block fa_env_funcs
@include_block fa_layers_env
@include_block fa_light_shared
@include_block fa_light_hooks_none
#endif
@end

@block fa_fs_surface
@include_block fa_fs_head
@include_block fa_fs_nolight
@include_block fa_user
@include_block fa_fs_rest
@end

// The body of the main fragment shader, shared by `fs` and by `fs_sss` (the subsurface variant, which defines FA_SSS first, M73.5).
@block fa_fs_main
@include_block fa_fs_head
@include_block fa_fs_light
@include_block fa_user
@include_block fa_fs_rest

// The baked lightmap (M73.4a): the page of the entity drawn, an irradiance/pi texel like ambientLight is, read at the lightmap UV the
// vertex stage passed (fa_lm, declared in fa_fs_light). Bound (a white texel) on every draw of the engine's program, so a mesh without
// a lightmap costs one branch on a varying.
layout(binding=26) uniform texture2D fa_lightmap;

// ---- the realtime GI grids (RealtimeGI; docs/design/ARCHITECTURE_PROBES.md, "Realtime GI: the shading") ----
// The records of the ready grids are in the light data texture from texel fa_gi.x, four texels each (gi.h, gi_pack_record): [0] origin.xyz and
// spacing, [1] the probe counts per axis and their product, [2] the first block, blocks per band row, maxDistance and intensity, [3] bounce,
// backface tolerance and ready. A probe's block is in the band of the probe atlas under its 1024 square (10 x 11 texels): the depth map (the
// mean and the mean square of d / maxDistance, an octahedral map with a border), the nine coefficients of the SH of the light that reaches
// it, and the meta texel (the share of back faces hit, 1 once captured).
vec4 fa_gi_fetch(vec2 texel) {
    return textureLod(sampler2D(fa_probe_atlas, fa_env_smp), texel / fa_atlas_size(), 0.0);
}

// The light of the grid whose record starts at texel `rec`, for a surface facing n at the fragment (v: toward the camera), as the light a sky
// gives (irradiance / pi). `cover` is how much of the fragment the grid answers for: 1 inside its probes, fading to 0 over the half spacing
// around them (the grid's box), and 0 where the eight probes around the point cannot see it.
vec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover) {
    cover = 0.0;
    vec4 r0 = fa_light_texel(rec);
    vec4 r1 = fa_light_texel(rec + 1);
    vec4 r2 = fa_light_texel(rec + 2);
    vec4 r3 = fa_light_texel(rec + 3);
    if (r3.z < 0.5 || fa_atlas_size().y < 1155.0) { return vec3(0.0); }  // not ready, or an atlas without the band
    float spacing = max(r0.w, 1.0e-4);
    vec3 cnt = r1.xyz;
    vec3 rel = (fa_world_pos - r0.xyz) / spacing;                         // in probe units
    vec3 inner = min(rel + vec3(0.5), cnt - vec3(0.5) - rel);             // the distance to the box's faces, in spacings
    float edge = min(inner.x, min(inner.y, inner.z));
    if (!(edge > 0.0)) { return vec3(0.0); }
    float box = smoothstep(0.0, 1.0, clamp(edge * 2.0, 0.0, 1.0));
    // The eight probes around the point and their trilinear weights (gi_neighbours).
    vec3 g = clamp(rel, vec3(0.0), cnt - vec3(1.0));
    vec3 i0 = min(floor(g), max(cnt - vec3(2.0), vec3(0.0)));
    vec3 f = g - i0;
    // The point seen from the probes: pushed along the normal (and a little toward the camera) so a surface does not see itself through
    // the probe's own depth map.
    vec3 pb = fa_world_pos + (n * 0.8 + v * 0.2) * (0.2 * spacing);
    int bpr = int(r2.y + 0.5);
    // The cosine-convolved SH basis toward n (fa_sh_eval's constants): the irradiance of a probe is the sum of its nine coefficients times
    // these, so the probes are blended after the product and no array of coefficients is kept.
    float b0 = 0.282094792;
    float b1 = 0.325735008 * n.y;
    float b2 = 0.325735008 * n.z;
    float b3 = 0.325735008 * n.x;
    float b4 = 0.273137108 * n.x * n.y;
    float b5 = 0.273137108 * n.y * n.z;
    float b6 = 0.078847891 * (3.0 * n.z * n.z - 1.0);
    float b7 = 0.273137108 * n.x * n.z;
    float b8 = 0.136568554 * (n.x * n.x - n.y * n.y);
    vec3 acc = vec3(0.0);
    float wsum = 0.0;
    // The bound comes from the record (its last texel is 0), not from a constant: a driver that unrolled the eight probes made a shader
    // with a discard (a clip material) too big for the Metal compiler.
    int nProbes = 8 + int(r3.w);
    for (int k = 0; k < nProbes; ++k) {
        vec3 d = vec3(float(k & 1), float((k >> 1) & 1), float((k >> 2) & 1));
        float tri = (d.x > 0.5 ? f.x : 1.0 - f.x) * (d.y > 0.5 ? f.y : 1.0 - f.y) * (d.z > 0.5 ? f.z : 1.0 - f.z);
        if (!(tri > 0.0)) { continue; }
        vec3 pr = min(i0 + d, cnt - vec3(1.0));
        int blk = int(r2.x + pr.x + cnt.x * (pr.y + cnt.y * pr.z) + 0.5);
        vec2 org = vec2(float(blk % bpr) * 10.0, 1024.0 + float(blk / bpr) * 11.0);
        vec4 meta = fa_gi_fetch(org + vec2(9.5, 10.5));
        if (meta.g < 0.5 || meta.r > r3.y) { continue; }  // not captured yet, or inside geometry
        vec3 toPoint = pb - (r0.xyz + pr * spacing);
        float dist = length(toPoint);
        vec3 dir = toPoint / max(dist, 1.0e-4);
        float w = tri;
        // A probe behind the surface (it is on the other side of the normal) counts less.
        float back = max(0.0001, (dot(-dir, n) + 1.0) * 0.5);
        w *= back * back;
        // Chebyshev's visibility test on the depth map: the moments are of d / maxDistance, so is the point's distance.
        vec2 e = fa_oct_encode(dir);
        vec2 mom = fa_gi_fetch(org + vec2(1.0) + (e * 0.5 + vec2(0.5)) * 8.0).rg;
        float dn = dist / max(r2.z, 1.0e-4);
        if (dn > mom.x) {
            float variance = max(mom.y - mom.x * mom.x, 0.0);
            float dd = dn - mom.x;
            float cheb = variance / max(variance + dd * dd, 1.0e-12);
            w *= cheb * cheb * cheb;
        }
        if (!(w > 0.0)) { continue; }
        vec2 shRow = org + vec2(0.5, 10.5);
        vec3 irr = fa_gi_fetch(shRow).rgb * b0 + fa_gi_fetch(shRow + vec2(1.0, 0.0)).rgb * b1 + fa_gi_fetch(shRow + vec2(2.0, 0.0)).rgb * b2 +
                   fa_gi_fetch(shRow + vec2(3.0, 0.0)).rgb * b3 + fa_gi_fetch(shRow + vec2(4.0, 0.0)).rgb * b4 +
                   fa_gi_fetch(shRow + vec2(5.0, 0.0)).rgb * b5 + fa_gi_fetch(shRow + vec2(6.0, 0.0)).rgb * b6 +
                   fa_gi_fetch(shRow + vec2(7.0, 0.0)).rgb * b7 + fa_gi_fetch(shRow + vec2(8.0, 0.0)).rgb * b8;
        acc += irr * w;
        wsum += w;
    }
    if (!(wsum > 1.0e-5)) { return vec3(0.0); }
    // Every probe that sees the point little leaves the sky to the rest: the grid's say fades with the weight it found.
    cover = box * smoothstep(0.0, 0.02, wsum);
    float gain = r2.w * (fa_gi.z > 0.5 ? r3.x : 1.0);  // intensity, times bounce in a capture of the grid's probes
    return max(acc / wsum, vec3(0.0)) * gain;
}

// The light of the ready grids at the fragment, added to `acc`, the light already there: `left` comes in as the part of the fragment
// that light does not answer for and goes out as what the grids do not answer for either (1 = none reaches it). The first grid that
// reaches the fragment takes its cover, the next ones what is left.
vec3 fa_gi_light(vec3 n, vec3 acc, inout float left) {
    vec3 v = normalize(fa_camera_pos.xyz - fa_world_pos);
    int first = int(fa_gi.x + 0.5);
    int count = int(fa_gi.y + 0.5);
    for (int k = 0; k < count && k < 8; ++k) {
        float c;
        vec3 l = fa_gi_grid(first + 4 * k, n, v, c);
        float share = c * left;
        acc += l * share;
        left -= share;
        if (left < 0.001) { left = 0.0; break; }
    }
    return acc;
}

@include_block fa_pv_find
@include_block fa_pv_read

// The diffuse light of a fragment no mesh's baked data reaches: the ProbeVolumes where they cover it (fa_pv_apply), the realtime GI
// where a ready grid covers what is left, the ambient light (the reflection probes' SH and the sky's) for the rest.
vec3 fa_realtime_or_ambient(vec3 n) {
    vec3 gi = fa_pv_light;
    float left = 1.0 - fa_pv_cover;
    if (fa_gi.y > 0.5 && left > 0.0) { gi = fa_gi_light(n, gi, left); }
    if (left <= 0.0) { return gi; }
    return gi + fa_ambient_light(n) * left;
}

// The diffuse indirect light toward n, by order: the baked texel of a lightmapped surface; else the ProbeVolumes where they cover the
// pixel (main calls fa_pv_apply), and for the rest: the baked light probes of a LightProbeGroup where they cover
// the point (blended with the ambient light by their coverage: the part they do not cover gets the ambient light, not the realtime GI
// grid, a known deviation, docs/design/ARCHITECTURE_PROBES.md); else the realtime GI grid where a ready one covers it (blended with the
// ambient over the half spacing outside its probes); else the ambient light or the sky's irradiance (with the SH of a reflection probe
// that reaches the draw). It replaces fa_ambient_light in every diffuse ambient term, with or without material layers (the layers'
// base_scale darkens it as it does the ambient light). The specular IBL (fa_sky_reflection, fa_layers_ibl) is not part of it and stays
// the reflection probes' and the sky's: a lightmap holds no direction, so the ambient is never counted twice (the texel replaces the
// diffuse ambient only) and never missing.
// The grid's code is inlined at ONE call site: Apple's Metal compiler crashes on a clip material (graph with a discard) that has it at
// two, or that blends its result with the baked SH after the fact (also when the blend is made inside the one function: tried).
vec3 fa_indirect_diffuse(vec3 n) {
    if (fa_lm.z > 0.5) {
        return textureLod(sampler2D(fa_lightmap, fa_env_smp), fa_lm.xy, 0.0).rgb;
    }
    if (fa_gi_px.x > 0.5) {
        // The ray traced per-pixel GI (M79-P4b-1): the denoised irradiance / pi of the camera's image (view 26 holds it on a draw with no lightmap)
        // at this fragment's pixel, in place of the probes and the ambient light below. It is bound only on opaque draws of the main camera's pass that the prepass drew
        // and that have no baked light probes (fill_fs sets fa_gi_px).
        vec4 pv = vec4(fa_world_pos, 1.0);
        float w = max(dot(fa_ct_vpw, pv), 1e-4);
        vec2 ndc = vec2(dot(fa_ct_vpx, pv), dot(fa_ct_vpy, pv)) / w;
        vec2 uv = vec2(ndc.x * 0.5 + 0.5, fa_ct_a.y > 0.5 ? ndc.y * 0.5 + 0.5 : 0.5 - ndc.y * 0.5);
        ivec2 px = clamp(ivec2(uv * fa_ct_a.zw), ivec2(0), ivec2(fa_ct_a.zw) - 1);
        // (RGBA16F, or RGBA32F on a device that filters it, main_pass; a new sampler pair would pass the 16 of WebGL2)
        return fa_pv_light + texelFetch(sampler2D(fa_lightmap, fa_env_smp), px, 0).rgb * (1.0 - fa_pv_cover);
    }
    if (fa_probe_sh[0].w > 0.0) {
        // Baked light probes (M73.4d): a mesh without a lightmap reads the SH its position got on the CPU, blended into the ambient
        // light where the probes only partly reach it.
        vec3 c[9];
        for (int k = 0; k < 9; k++) { c[k] = fa_probe_sh[k].xyz; }
        vec3 group = mix(fa_ambient_light(n), fa_sh_eval(c, n), clamp(fa_probe_sh[0].w, 0.0, 1.0));
        return fa_pv_light + group * (1.0 - fa_pv_cover);
    }
    return fa_realtime_or_ambient(n);
}

// A mesh that fades into the ground at its base (M128.3, MeshRenderer.groundBlend): the ground texture of the terrain under
// it (renderer_ground.cpp), whose atlas of colour, normal, roughness and height is bound in the place of the emissive map (no
// unit is free; a mesh with an emissive map does not blend). fa_leaf_b.w is the metres of the fade and fa_retro_b.w is 1 +
// the first of the six texels of the terrain's record in the light data texture, 0 = none. Out of line in Metal: one call.
vec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level) {
    int at = base_levels + (level >> 1);
    vec4 head = fa_light_texel(at);
    vec2 first_across = (level & 1) == 0 ? head.xy : head.zw;
    vec2 size = vec2(max(ivec2(g0.yz + 0.5) >> level, ivec2(1)));  // whole numbers, as fa_vt_page
    vec2 page = min(floor(uv * size / 128.0), ceil(size / 128.0) - 1.0);
    int index = int(first_across.x) + int(page.y) * int(first_across.y) + int(page.x);
    vec4 four = fa_light_texel(base_levels + 8 + (index >> 2));
    int c = index & 3;
    float value = c == 0 ? four.x : (c == 1 ? four.y : (c == 2 ? four.z : four.w));
    float entry = max(value - 1.0, 0.0);
    float held = floor(entry / 4096.0);
    float rest = entry - held * 4096.0;
    float slot_y = floor(rest / 64.0);
    vec2 slot = vec2(rest - slot_y * 64.0, slot_y);
    int held_level = int(held);
    vec2 held_size = vec2(max(ivec2(g0.yz + 0.5) >> held_level, ivec2(1)));
    vec2 held_page = min(vec2(ivec2(page + 0.5) >> max(held_level - level, 0)), ceil(held_size / 128.0) - 1.0);
    vec2 inside = clamp(uv * held_size - held_page * 128.0, vec2(-3.0), vec2(131.0));
    return vec4(slot * 136.0 + 4.0 + inside, held_size);  // xy = the texel of the atlas, zw = texels of that level
}
void fa_ground_blend(vec3 world, inout Surface s) {
    int rec = int(fa_retro_b.w + 0.5) - 1;
    vec4 rx = fa_light_texel(rec), ry = fa_light_texel(rec + 1), rz = fa_light_texel(rec + 2);
    vec4 g0 = fa_light_texel(rec + 3), g1 = fa_light_texel(rec + 4), g2 = fa_light_texel(rec + 5);
    vec4 w = vec4(world, 1.0);
    vec3 p = vec3(dot(rx, w), dot(ry, w), dot(rz, w));
    vec3 dpx = dFdx(world), dpy = dFdy(world);
    vec2 uv = p.xz * g1.xy + 0.5;
    if (any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0)))) { return; }
    vec2 a = vec2(dot(rx.xyz, dpx), dot(rz.xyz, dpx)) * g1.xy * g0.yz;
    vec2 b = vec2(dot(rx.xyz, dpy), dot(rz.xyz, dpy)) * g1.xy * g0.yz;
    float la = dot(a, a), lb = dot(b, b);
    float level = 0.5 * log2(max(max(min(la, lb), max(la, lb) / 16.0), 1.0e-8));
    int l = int(clamp(level + 0.5, 0.0, g1.z - 1.0));
    vec4 at = fa_ground_page(g0, int(g0.x + 0.5), uv, l);
    vec2 t = at.xy - 0.5;
    ivec2 i = ivec2(floor(t)), right = ivec2(int(g0.w + 0.5), 0);
    vec2 f = t - floor(t);
    vec4 a00 = texelFetch(sampler2D(fa_emissive_tex, fa_smp), i, 0);
    vec4 a10 = texelFetch(sampler2D(fa_emissive_tex, fa_smp), i + ivec2(1, 0), 0);
    vec4 a01 = texelFetch(sampler2D(fa_emissive_tex, fa_smp), i + ivec2(0, 1), 0);
    vec4 a11 = texelFetch(sampler2D(fa_emissive_tex, fa_smp), i + ivec2(1, 1), 0);
    vec4 b00 = texelFetch(sampler2D(fa_emissive_tex, fa_smp), i + right, 0);
    vec4 b10 = texelFetch(sampler2D(fa_emissive_tex, fa_smp), i + right + ivec2(1, 0), 0);
    vec4 b01 = texelFetch(sampler2D(fa_emissive_tex, fa_smp), i + right + ivec2(0, 1), 0);
    vec4 b11 = texelFetch(sampler2D(fa_emissive_tex, fa_smp), i + right + ivec2(1, 1), 0);
    // The heights are 16 bits in two bytes: 65280 = 255 * 256.
    float h00 = (a00.a * 65280.0 + b00.a * 255.0) / 65535.0, h10 = (a10.a * 65280.0 + b10.a * 255.0) / 65535.0;
    float h01 = (a01.a * 65280.0 + b01.a * 255.0) / 65535.0, h11 = (a11.a * 65280.0 + b11.a * 255.0) / 65535.0;
    float height = g2.x + mix(mix(h00, h10, f.x), mix(h01, h11, f.x), f.y) * g2.y;
    float k = 1.0 - smoothstep(0.0, fa_leaf_b.w, (p.y - height) * g2.z);
    if (k <= 0.0) { return; }
    vec4 albedo = mix(mix(a00, a10, f.x), mix(a01, a11, f.x), f.y);
    vec4 surf = mix(mix(b00, b10, f.x), mix(b01, b11, f.x), f.y);
    // The slope from the same four heights (metres of a texel of the level that holds the point), then the detail normal on it.
    vec2 texel = 1.0 / max(g1.xy * at.zw, vec2(1.0e-6));
    float dhdx = mix(h10 - h00, h11 - h01, f.y) * g2.y / texel.x;
    float dhdz = mix(h01 - h00, h11 - h10, f.x) * g2.y / texel.y;
    vec2 n = surf.xy * 2.0 - 1.0;
    vec3 local = normalize(vec3(-dhdx, 1.0, -dhdz)) * sqrt(max(1.0 - dot(n, n), 0.0)) + vec3(n.x, 0.0, n.y);
    vec3 ground_n = normalize(rx.xyz * local.x + ry.xyz * local.y + rz.xyz * local.z);
    s.albedo = mix(s.albedo, g1.w > 0.5 ? fa_tex_fix(albedo.rgb, 1.0) : albedo.rgb, k);
    s.normal = normalize(mix(s.normal, ground_n, k));
    s.roughness = mix(s.roughness, surf.z, k);
}

#ifdef FA_SSS
// The subsurface variant (M73.5, docs/design/ARCHITECTURE_SUBSURFACE.md): two outputs instead of the lit colour. Target 0: rgb = the DIFFUSE
// light the surface sends toward the camera (no specular, no sky reflection, no emission), a = the linear view depth of the fragment (what the
// prepass holds; 0 where the fragment does not scatter). Target 1: rgb = the scatter radius of each colour channel in metres, a = the strength,
// 0 where the fragment does not scatter (an unlit mesh, or a surface the camera does not see: the prepass is at view 28).
layout(binding=2) uniform fa_sss_params {
    vec4 fa_sss;                // rgb = radius in metres per colour channel (subsurfaceRadius * subsurfaceColor), a = subsurface (0..1)
};
layout(location=0) out vec4 fa_frag_color;
layout(location=1) out vec4 fa_sss_b;
#else
out vec4 fa_frag_color;
#endif

void main() {
    fa_inst_load();
    fa_footprint = fa_world_footprint();
    SurfaceInput i;
    i.world_pos = fa_world_pos;
    i.front_facing = FA_FRONT_FACING;
    i.world_normal = normalize(fa_world_normal);
    if (!i.front_facing) { i.world_normal = -i.world_normal; }
    i.world_tangent = fa_world_tangent;
    i.uv = fa_retro_uv(fa_uv);
    i.vertex_color = fa_vertex_color;
#ifdef FA_OUTLINE
    bool fa_outline = fa_vertex_color.a < -0.5;  // the hull (fa_shade_vertex): flat, in the colour the varying carries
    if (fa_outline) { i.vertex_color = vec4(1.0); }
#endif
    i.view_dir = normalize(fa_camera_pos.xyz - fa_world_pos);
    fa_cluster_begin(fa_world_pos);
    Surface s = fa_standard_surface(i);
    surface(i, s);
    if (fa_retro_b.w > 0.0) { fa_ground_blend(i.world_pos, s); }  // MeshRenderer.groundBlend
    // The projected decals of the cluster paint the surface before the lights see it (before the discard: it takes derivatives).
    fa_apply_decals(i.world_pos, i.world_normal, s.albedo, s.normal);
    if (fa_emissive.w < 0.5) { fa_apply_weather(s, i.world_normal); }  // an unlit surface shows its colour as it is
#ifdef FA_ALPHA_CLIP
    s.alpha = fa_alpha_clip(s.alpha);
#endif
#if defined(FA_LOD_DITHER) || defined(FA_ALPHA_CLIP)
    fa_lod_dither();
#endif

    vec3 result;
    float fa_tr_blend = 0.0;  // fallback draw of a transmissive surface (no atlas): how much of the picture behind the plain blend lets through
#ifdef FA_SSS
    float fa_sss_on = fa_sss.w;
    float fa_sss_depth = 0.0;
    {
        // Only the surface the camera sees scatters: the fragment's linear depth must be the prepass's at its pixel (view 28 holds it in this
        // pass), so a mesh behind another one, or behind a wall of the scene, leaves nothing in the image the blur reads.
        vec4 pv = vec4(i.world_pos, 1.0);
        float w = max(dot(fa_ct_vpw, pv), 1e-4);
        vec2 ndc = vec2(dot(fa_ct_vpx, pv), dot(fa_ct_vpy, pv)) / w;
        vec2 uv = vec2(ndc.x * 0.5 + 0.5, fa_ct_a.y > 0.5 ? ndc.y * 0.5 + 0.5 : 0.5 - ndc.y * 0.5);
        ivec2 px = clamp(ivec2(uv * fa_ct_a.zw), ivec2(0), ivec2(fa_ct_a.zw) - 1);
        vec4 scene = texelFetch(sampler2D(fa_screen_tex, fa_shadow_smp), px, 0);
        fa_sss_depth = dot(fa_ct_fwd.xyz, i.world_pos) + fa_ct_fwd.w;
        if (scene.a < 0.5 || abs(fa_sss_depth - scene.r) > 0.02 + 0.01 * fa_sss_depth) { fa_sss_on = 0.0; }
    }
#endif
#ifdef FA_OUTLINE
    if (fa_outline) {
        result = fa_retro.z > 0.5 ? fa_srgb_to_linear(fa_vertex_color.rgb) : fa_vertex_color.rgb;  // z: a linear scene
    } else
#endif
    if (fa_emissive.w > 0.5) {
#ifdef FA_SSS
        result = vec3(0.0);  // an unlit surface has no diffuse light to scatter
        fa_sss_on = 0.0;
#else
        result = s.albedo;
#endif
    } else {
        vec3 gn = i.world_normal;
        vec3 n = normalize(s.normal);
        vec3 v = i.view_dir;
        // The ProbeVolumes, before anything asks for the indirect light or what a Baked light still adds (a lightmap goes first).
        if (fa_pv.y > 0.5 && fa_lm.z <= 0.5) { fa_pv_apply(n, v); }
#ifdef FA_HAS_LIGHTING
        // lighting "custom" with the snippet's lighting(): it writes the light loop and the ambient and sky terms itself.
        s.normal = n;
        vec3 lit = lighting(i, s);
#else
#ifdef FA_CUSTOM_LIGHT
        s.normal = n;
#ifdef FA_HAS_AMBIENT
        vec3 lit = ambient(i, s, fa_indirect_diffuse(n));
#else
        vec3 lit = fa_indirect_diffuse(n) * s.albedo * s.occlusion;
#endif
#else
        float metallic = clamp(s.metallic, 0.0, 1.0);
        float roughness = clamp(s.roughness, 0.05, 1.0);
        float alpha = roughness * roughness;
        float a2 = alpha * alpha;
        float ndv = max(dot(n, v), 1e-4);
        // A transmissive surface lets this share of its diffuse light through (a metal lets none): what shows behind it is added below.
        float tr = clamp(s.transmission, 0.0, 1.0) * (1.0 - metallic);
        vec3 diffuse_color = s.albedo * (1.0 - metallic) * (1.0 - tr);
        vec3 f0 = mix(vec3(0.04), s.albedo, metallic);
        FaLayers lay = fa_layers_setup(i, s, n, v, metallic, roughness, f0);
        vec3 lit = fa_indirect_diffuse(n) * diffuse_color * s.occlusion;
        if (lay.on) { lit *= lay.base_scale; }
#endif
@include_block fa_light_loop
#if !defined(FA_CUSTOM_LIGHT) && !defined(FA_SSS)
        if (fa_gi_px.z > 0.5) { lit += fa_rt_many(i.world_pos, diffuse_color, max(f0, vec3(0.04))); }
        // Image-based lighting: the sky reflected, weighted by the environment BRDF (fa_layers_ibl; a fragment without layers has the neutral
        // FaLayers of fa_layers_setup and gets the plain term, fa_sky_reflection * occlusion, from the same code: ONE call site of fa_environment).
        lit += fa_layers_ibl(lay, n, v, f0, roughness, s.occlusion) * fa_pv_reflect(n, roughness);
        if (tr > 0.0) {
            lit += fa_transmitted(s, n, v, roughness, f0, lay.on ? lay.f90 : 1.0, lay.on ? lay.base_scale : 1.0, tr, fa_tr_blend);
        }
#endif
#endif
        result = lit;
    }
#ifndef FA_SSS
#ifdef FA_OUTLINE
    if (!fa_outline)
#endif
    result += s.emission;
    result = fa_shadow_debug(result, i.world_pos);
    result = fa_pv_debug(result);
#endif
    if (fa_fog.w > 0.0 || fa_fog_b.y > 0.0) {
        // The same formula as the fog of the post stack (fog.glsl): from fogStart along the view ray, the distance fog
        // (density * length)^2 plus the integral of the height density; the scene's own fog is the case start = 0, no height.
        vec3 rel = i.world_pos - fa_camera_pos.xyz;
        float dep = dot(rel, fa_fog_c.xyz);
        float dist = fa_fog_c.w > 0.5 ? dep : length(rel);
        float len = dist - fa_fog_b.x;
        if (len > 0.0) {
            float tau = fa_fog.w * len;
            tau *= tau;
            if (fa_fog_b.y > 0.0) {
                float py = i.world_pos.y;
                float ey = fa_fog_c.w > 0.5 ? py - fa_fog_c.y * dep : fa_camera_pos.y;
                float ya = mix(ey, py, clamp(fa_fog_b.x / dist, 0.0, 1.0));
                float dy = py - ya;
                float ka = ya - fa_fog_b.z;
                float kb = py - fa_fog_b.z;
                float ha = (ka <= 0.0 || fa_fog_b.w < 1e-4) ? fa_fog_b.y : fa_fog_b.y * exp(-min(fa_fog_b.w * ka, 80.0));
                float ia = (ka <= 0.0 || fa_fog_b.w < 1e-4) ? fa_fog_b.y * ka : fa_fog_b.y * (1.0 - exp(-min(fa_fog_b.w * ka, 80.0))) / fa_fog_b.w;
                float ib = (kb <= 0.0 || fa_fog_b.w < 1e-4) ? fa_fog_b.y * kb : fa_fog_b.y * (1.0 - exp(-min(fa_fog_b.w * kb, 80.0))) / fa_fog_b.w;
                float avg = abs(dy) < 1e-3 ? ha : (ib - ia) / dy;
                tau += len * max(avg, 0.0);
            }
            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));
            if (fa_retro.w > 0.5) { f = clamp((dist - fa_retro_b.x) / max(fa_retro_b.y - fa_retro_b.x, 1e-4), 0.0, 1.0); }
#ifdef FA_SSS
            result *= 1.0 - clamp(f, 0.0, 1.0);  // the fog colour is not diffuse light of the surface: only what the fog lets through
#else
            result = mix(result, fa_fog.rgb, clamp(f, 0.0, 1.0));
#endif
        }
    }
    fa_tr_blend = max(fa_tr_blend, min(fa_water_see, 0.98));
    if (fa_tr_blend > 0.0) {
        // A plain blend where the picture behind is not available: the surface covers it by 1 - the share that passes through.
        result /= 1.0 - fa_tr_blend;
        s.alpha *= 1.0 - fa_tr_blend;
    }
#ifdef FA_SSS
    if (fa_sss_on <= 0.0) { result = vec3(0.0); fa_sss_depth = 0.0; }
    fa_frag_color = vec4(result, fa_sss_depth);
    fa_sss_b = vec4(fa_sss.rgb, fa_sss_on);
#else
    if (fa_retro.x > 0.0) { result = fa_retro_depth(result); }
    fa_frag_color = vec4(result, s.alpha);
#endif
}
@end

@fs fs
@include_block fa_fs_main
@end

// The subsurface variant of `fs` (only the engine's own mesh program has it: mesh.glsl, programs mesh_sss and mesh_skin_sss).
@fs fs_sss
#define FA_SSS
@include_block fa_fs_main
@end

// The variant of `fs` a draw that cross-fades between two levels of detail uses (programs mesh_lod and mesh_skin_lod): the only one
// with the dither's discard (fa_lod_dither), so the programs of every other draw keep their early depth test.
@fs fs_lod
#define FA_LOD_DITHER
@include_block fa_fs_main
@end

// Depth-only pass for the directional shadow map. With FA_HAS_VERTEX the material's vertex() runs here too (a wave
// casts the shadow of the wave): normal, uv and tangent then follow the instance (or skin) attributes.
@vs shadow_vs
@include_block fa_vs_common
layout(location=0) in vec3 fa_position;
layout(location=1) in vec4 fa_inst_m0;
layout(location=2) in vec4 fa_inst_m1;
layout(location=3) in vec4 fa_inst_m2;
layout(location=4) in vec4 fa_inst_m3;
#if defined(FA_HAS_VERTEX) || defined(FA_ALPHA_CLIP)
layout(location=5) in vec3 fa_normal;
layout(location=6) in vec2 fa_texcoord0;
layout(location=7) in vec4 fa_tangent;
layout(location=8) in vec4 fa_color;
#ifdef FA_ALPHA_CLIP
@include_block fa_inst_out
#endif
#define FA_X_BASE 9
@include_block fa_extra_attrs
#endif
#ifdef FA_ALPHA_CLIP
out vec3 fa_world_pos;
out vec3 fa_world_normal;
out vec4 fa_world_tangent;
out vec2 fa_uv;
out vec4 fa_vertex_color;
out vec3 fa_hash_pos;  // object space, for the soft cut-out shadow (shadow_fs)
#endif
void main() {
    mat4 model = FA_INST_MODEL;
#if defined(FA_HAS_VERTEX) || defined(FA_ALPHA_CLIP)
    fa_inst_begin();
    VertexData v = fa_vertex_data(model, fa_position, fa_normal, fa_tangent, fa_texcoord0, fa_color);
#ifdef FA_HAS_VERTEX
    vertex(v);
#endif
#ifdef FA_ALPHA_CLIP
    fa_world_pos = v.world_pos;
    fa_world_normal = v.world_normal;
    fa_world_tangent = v.world_tangent;
    fa_uv = v.uv;
    fa_vertex_color = v.color;
    fa_hash_pos = fa_position;
#endif
    gl_Position = fa_light_vp * vec4(v.world_pos, 1.0);
#else
    gl_Position = fa_light_vp * (model * vec4(fa_position, 1.0));
#endif
}
@end

@vs shadow_vs_skin
@include_block fa_vs_common
@include_block fa_skin_common
layout(location=0) in vec3 fa_position;
layout(location=1) in vec4 fa_inst_m0;
layout(location=2) in vec4 fa_inst_m1;
layout(location=3) in vec4 fa_inst_m2;
layout(location=4) in vec4 fa_inst_m3;
layout(location=5) in uvec4 fa_joints;
layout(location=6) in uvec4 fa_weights;
#if defined(FA_HAS_VERTEX) || defined(FA_ALPHA_CLIP)
layout(location=7) in vec3 fa_normal;
layout(location=8) in vec2 fa_texcoord0;
layout(location=9) in vec4 fa_tangent;
layout(location=10) in vec4 fa_color;
#ifdef FA_ALPHA_CLIP
@include_block fa_inst_out
#endif
#define FA_X_BASE 11
@include_block fa_extra_attrs
#endif
#ifdef FA_ALPHA_CLIP
out vec3 fa_world_pos;
out vec3 fa_world_normal;
out vec4 fa_world_tangent;
out vec2 fa_uv;
out vec4 fa_vertex_color;
out vec3 fa_hash_pos;  // object space, for the soft cut-out shadow (shadow_fs)
#endif
void main() {
    mat4 model = FA_INST_MODEL * fa_skin_matrix(fa_joints, fa_weights, FA_INST_SKIN_BASE);
#if defined(FA_HAS_VERTEX) || defined(FA_ALPHA_CLIP)
    fa_inst_begin();
    VertexData v = fa_vertex_data(model, fa_position, fa_normal, fa_tangent, fa_texcoord0, fa_color);
#ifdef FA_HAS_VERTEX
    vertex(v);
#endif
#ifdef FA_ALPHA_CLIP
    fa_world_pos = v.world_pos;
    fa_world_normal = v.world_normal;
    fa_world_tangent = v.world_tangent;
    fa_uv = v.uv;
    fa_vertex_color = v.color;
    fa_hash_pos = fa_position;
#endif
    gl_Position = fa_light_vp * vec4(v.world_pos, 1.0);
#else
    gl_Position = fa_light_vp * (model * vec4(fa_position, 1.0));
#endif
}
@end

// With alphaMode "clip" this also runs the material's surface() and discards below alphaCutoff, so the shadow has the
// cutout's holes; without it the pass writes depth only and none of the material is part of the program.
// MeshRenderer.cutoutShadow "soft" (M127.2; the renderer sets fa_layers_c.w = 2 in the shadow pass) replaces the hard cut
// with a threshold that varies over the caster's surface, so the shadow's filter averages kept and dropped texels into
// a soft shadow that follows the alpha.
@fs shadow_fs
#ifdef FA_ALPHA_CLIP
@include_block fa_fs_surface
in vec3 fa_hash_pos;
float fa_shadow_hash3(highp vec3 p) {
    p = fract(p * 0.1031);
    p += dot(p, p.zyx + 31.32);
    return fract((p.x + p.y) * p.z);
}
// 0..1, uniform, fixed to the caster's surface (object space): neither the camera nor the light carries the pattern with
// it. Its cell is the size of one shadow-map texel on the surface, taken between the two powers of two around that size
// and blended, so a change of the map's resolution does not jump from one pattern to another.
float fa_shadow_threshold() {
    highp vec3 p = fa_hash_pos;
    float level = log2(max(max(length(dFdx(p)), length(dFdy(p))), 1e-6));
    float blend = fract(level);
    float fine = exp2(-floor(level));
    // 0.37: a flat card at a whole coordinate is in the middle of its cells, not on their border.
    float x = mix(fa_shadow_hash3(floor(p * fine + 0.37)), fa_shadow_hash3(floor(p * fine * 0.5 + 0.37)), blend);
    // The blend of two uniform values is not uniform: put it back (its cumulative distribution).
    float a = clamp(min(blend, 1.0 - blend), 1e-4, 0.5);
    if (x < a) { return x * x / (2.0 * a * (1.0 - a)); }
    if (x < 1.0 - a) { return (x - 0.5 * a) / (1.0 - a); }
    return 1.0 - (1.0 - x) * (1.0 - x) / (2.0 * a * (1.0 - a));
}
#endif
out vec4 fa_frag_color;
void main() {
#ifdef FA_ALPHA_CLIP
    fa_inst_load();
    SurfaceInput i;
    i.world_pos = fa_world_pos;
    i.front_facing = gl_FrontFacing;
    i.world_normal = normalize(fa_world_normal);
    if (!i.front_facing) { i.world_normal = -i.world_normal; }
    i.world_tangent = fa_world_tangent;
    i.uv = fa_uv;
    i.vertex_color = fa_vertex_color;
    i.view_dir = normalize(fa_camera_pos.xyz - fa_world_pos);
    Surface s = fa_standard_surface(i);
    surface(i, s);
    float threshold = alphaCutoff;
    float varied = fa_shadow_threshold();  // outside the branch: it takes derivatives
    // Around alphaCutoff, as wide as it can be without cutting alpha 0 or keeping alpha 1: at 0.5 the shadow's coverage
    // is the alpha itself.
    if (fa_layers_c.w > 1.5) {
        threshold += (varied * 0.998 + 0.001 - 0.5) * 2.0 * min(alphaCutoff, 1.0 - alphaCutoff);
    }
    if (s.alpha < threshold) { discard; }
#endif
    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);
}
@end

// ---- the depth and normal prepass (M71) ----
// Both vertex shaders have the attributes of the main program (vs, vs_skin), so the engine's mesh pipeline layout serves them.
// The vertex outputs of the prepass: what surface() reads (as the shadow programs of an alphaMode "clip" material), the linear view
// depth, and the rotation of the view matrix as three rows (the fragment shader turns the surface normal, which surface() may have
// changed, into view space; a varying that is the same at every vertex is exact after interpolation).
@block fa_prepass_vs
@include_block fa_inst_out
out vec3 fa_world_pos;
out vec3 fa_world_normal;
out vec4 fa_world_tangent;
out vec2 fa_uv;
out vec4 fa_vertex_color;
out float fa_pre_depth;
out vec3 fa_pre_r0;
out vec3 fa_pre_r1;
out vec3 fa_pre_r2;

// The motion vectors (M76): the camera's UNJITTERED view-projection of this frame and of the frame before, and in fa_vel_on: x = 1 when
// the prepass draws the velocity image (the renderer binds the block always; without the image the vertex stage skips the work),
// y = the game time of the frame before in seconds (what vertex() reads as fa_time.x in its second run); z and w are not used (the previous
// palette of a skinned instance is in its own instance data, FA_INST_PREV_BASE).
layout(binding=2) uniform fa_vel_params {
    mat4 fa_vel_vp;
    mat4 fa_vel_prev_vp;
    vec4 fa_vel_on;
};
// The clip position (x, y, w) of the surface point now and in the previous frame, interpolated; the fragment stage turns them into
// uv. w <= 0 in fa_vel_prev: "this program cannot say where the point was" (a skinned draw without a previous palette, a draw without the previous model):
// the fragment writes the sentinel and the temporal passes reproject with the camera alone.
out vec3 fa_vel_cur;
out vec3 fa_vel_prev;

// The three rows of an affine matrix (a vec4 each) as a matrix.
mat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2) {
    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0),
                vec4(r0.w, r1.w, r2.w, 1.0));
}

// fa_prev_model() is the model matrix of the instance in the frame before (the previous palette included for a skinned mesh), defined by
// each prepass program after its attributes and called only when the draw has a previous model (a draw without velocity reads nothing for
// it); `has_prev` false when the program has none. The previous world position of the point is where the SAME vertex shader puts it with that matrix and
// with the game time of that frame: vertex() of a material runs a second time, so wind, a wave or any displacement that moves with
// the time moves the pixel's vector too, and a displacement that does not change gives none. (The instance data and the material's
// values are the ones of this frame in both runs.) The engine's terrain and impostor programs define FA_VEL_STATIC_VERTEX: their
// vertex() places the vertex from the instance data and ignores the model matrix, so the previous position is the position now plus
// what the model matrix alone moved the point by.
mat4 fa_prev_model();
void fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color,
                       bool has_prev) {
    bool want_prev = has_prev && fa_vel_on.x > 0.5;
#ifdef FA_PREPASS_VS
    fa_vtime = fa_time_now();
#endif
    VertexData v = fa_vertex_data(model, position, normal, tangent, texcoord0, color);
#ifdef FA_HAS_VERTEX
    vertex(v);
#endif
    mat4 view = fa_light_vp;
    vec4 wp = vec4(v.world_pos, 1.0);
    fa_world_pos = v.world_pos;
    fa_world_normal = v.world_normal;
    fa_world_tangent = v.world_tangent;
    fa_vertex_color = v.color;
    vec4 clip = fa_view_proj * wp;
    vec3 seen = v.world_pos;  // the point whose depth the pixel gets
#ifdef FA_OUTLINE
    if (fa_wind_b.z > 0.5) {  // the hull of the main pass, so its pixels have its depth and not what is behind it
        clip = fa_outline_hull(v, clip, seen);
        fa_vertex_color = vec4(1.0);  // as the colour pass gives surface() for the hull (alpha clip)
    }
#endif
    clip = fa_retro_snap(clip);  // the same snap as the colour pass, so the depth matches
    fa_uv = fa_retro_uv_out(v.uv, clip);
    // The camera looks down -z in view space: the depth is the distance along the view axis, positive in front.
    fa_pre_depth = -(view * vec4(seen, 1.0)).z;
    fa_pre_r0 = vec3(view[0].x, view[1].x, view[2].x);
    fa_pre_r1 = vec3(view[0].y, view[1].y, view[2].y);
    fa_pre_r2 = vec3(view[0].z, view[1].z, view[2].z);
    gl_Position = clip;
    fa_vel_cur = vec3(0.0, 0.0, 1.0);
    fa_vel_prev = vec3(0.0);
    if (want_prev) {
        mat4 prev_model = fa_prev_model();
        vec3 prev_world;
#if defined(FA_HAS_VERTEX) && !defined(FA_VEL_STATIC_VERTEX)
        fa_vtime.x = fa_vel_on.y;
        VertexData pv = fa_vertex_data(prev_model, position, normal, tangent, texcoord0, color);
        vertex(pv);
        prev_world = pv.world_pos;
#elif defined(FA_WIND_VERTEX) && (defined(FA_LM_BUILTIN) || defined(FA_MC_WIND))
        // the engine's plants (mesh_wind.glsl): the wind of the frame before moves the pixel's vector too
        fa_vtime.x = fa_vel_on.y;
        prev_world = (prev_model * vec4(position, 1.0)).xyz + fa_wind_offset(prev_model, position);
#else
        vec4 lp = vec4(position, 1.0);
        prev_world = v.world_pos + (prev_model * lp).xyz - (model * lp).xyz;
#endif
        vec4 cur = fa_vel_vp * wp;
        vec4 prev = fa_vel_prev_vp * vec4(prev_world, 1.0);
        fa_vel_cur = vec3(cur.x, cur.y, cur.w);
        fa_vel_prev = vec3(prev.x, prev.y, prev.w);
    }
}
@end

@vs prepass_vs
#define FA_PREPASS_VS
@include_block fa_vs_common
@include_block fa_prepass_vs
layout(location=0) in vec3 fa_position;
layout(location=1) in vec3 fa_normal;
layout(location=2) in vec2 fa_texcoord0;
layout(location=3) in vec4 fa_tangent;
layout(location=4) in vec4 fa_color;
layout(location=5) in vec4 fa_inst_m0;
layout(location=6) in vec4 fa_inst_m1;
layout(location=7) in vec4 fa_inst_m2;
layout(location=8) in vec4 fa_inst_m3;
#define FA_X_BASE 9
@include_block fa_extra_attrs
// The previous model matrix of the instance (vertex buffer 6, an affine matrix as three rows), right after the extra attributes
// (Gpu::prepass_pipeline lays them out the same way, render_internal.h prepass_prev_attr). A program without room for them (a
// material that declares every extra attribute) or drawn from storage buffers has none: its fragments write the sentinel.
#if !defined(FA_BUFFER_INST) && (FA_X_BASE + FA_NINST + FA_NUV1 + FA_NCOL1 + 3) <= 16
#define FA_PREV_BASE (FA_X_BASE + FA_NINST + FA_NUV1 + FA_NCOL1)
layout(location=FA_PREV_BASE) in vec4 fa_prev_r0;
layout(location=FA_PREV_BASE+1) in vec4 fa_prev_r1;
layout(location=FA_PREV_BASE+2) in vec4 fa_prev_r2;
mat4 fa_prev_model() { return fa_rows_to_mat4(fa_prev_r0, fa_prev_r1, fa_prev_r2); }
#define FA_HAS_PREV true
#else
mat4 fa_prev_model() { return mat4(1.0); }
#define FA_HAS_PREV false
#endif
void main() {
    fa_inst_begin();
    fa_prepass_vertex(FA_INST_MODEL, fa_position, fa_normal, fa_tangent, fa_texcoord0, fa_color, FA_HAS_PREV);
}
@end

@vs prepass_vs_skin
#define FA_PREPASS_VS
@include_block fa_vs_common
@include_block fa_skin_common
@include_block fa_prev_palette
@include_block fa_prepass_vs
layout(location=0) in vec3 fa_position;
layout(location=1) in vec3 fa_normal;
layout(location=2) in vec2 fa_texcoord0;
layout(location=3) in vec4 fa_tangent;
layout(location=4) in vec4 fa_color;
layout(location=5) in vec4 fa_inst_m0;
layout(location=6) in vec4 fa_inst_m1;
layout(location=7) in vec4 fa_inst_m2;
layout(location=8) in vec4 fa_inst_m3;
layout(location=9) in uvec4 fa_joints;
layout(location=10) in uvec4 fa_weights;
#define FA_X_BASE 11
@include_block fa_extra_attrs
// The previous model matrix as in prepass_vs, after the extras at FA_X_BASE 11 (so room for 2 extra attributes), times the skinning of
// the frame before, read from the palette image at the texel the instance carries (FA_INST_PREV_BASE; -1 = none) when it has one, else the
// draw writes the sentinel. The previous matrix is evaluated only for a draw that wants it (fa_prepass_vertex), so a frame without velocity
// reads none of it.
#if !defined(FA_BUFFER_INST) && (FA_X_BASE + FA_NINST + FA_NUV1 + FA_NCOL1 + 3) <= 16
#define FA_PREV_BASE (FA_X_BASE + FA_NINST + FA_NUV1 + FA_NCOL1)
layout(location=FA_PREV_BASE) in vec4 fa_prev_r0;
layout(location=FA_PREV_BASE+1) in vec4 fa_prev_r1;
layout(location=FA_PREV_BASE+2) in vec4 fa_prev_r2;
mat4 fa_prev_model() {
    return fa_rows_to_mat4(fa_prev_r0, fa_prev_r1, fa_prev_r2) * fa_prev_skin_matrix(fa_joints, fa_weights, FA_INST_PREV_BASE);
}
#define FA_HAS_PREV (FA_INST_PREV_BASE >= 0)
#else
mat4 fa_prev_model() { return mat4(1.0); }
#define FA_HAS_PREV false
#endif
void main() {
    fa_inst_begin();
    fa_prepass_vertex(FA_INST_MODEL * fa_skin_matrix(fa_joints, fa_weights, FA_INST_SKIN_BASE), fa_position,
                      fa_normal, fa_tangent, fa_texcoord0, fa_color, FA_HAS_PREV);
}
@end

// One texel per pixel of the prepass target (an RGBA float image, cleared to r = far, a = 0 where nothing is drawn):
//   r  the linear view depth in world units (the distance along the camera's axis, so the same for a perspective and an
//      orthographic camera and in every graphics API); far (60000) where nothing was drawn, and never more than that where
//      something was (clamped, so an RGBA16F fallback never stores Inf)
//   gb the surface normal in view space (x right, y up, z toward the camera), octahedral encoded in -1..1 (decode below); 0 0 where
//      nothing was drawn
//   a  1 where an opaque mesh was drawn, 0 where not: the truth about coverage (a drawn surface at 60000 or more has r = 60000 too)
// A second output (location 1) is the motion vector of the pixel (M76): uvPrev - uvCurr, in uv units (y down), from the UNJITTERED
// matrices of this frame and the one before; 1024 in both channels (VelocityRef::kNone) where this program cannot say (a skinned
// mesh, a draw without a previous model, a point behind the previous camera). The renderer attaches a second image to the pass only
// when a temporal effect, the debug view "motionVectors" or a test asks; without the attachment the output is dropped.
// The normal is the one the main pass lights with (a normal map and surface() included); a cutout (alphaMode "clip") leaves holes.
//
// With FA_GBUFFER (the programs `gbuffer` of mesh.glsl, terrain.glsl and impostor.glsl, M79-P0c: the thin G-buffer the renderer draws only when
// something asks for it, see docs/design/ARCHITECTURE_RENDERING_GBUFFER.md) the same vertex stage and the same surface() write other outputs:
//   location 0 (RGBA8)  rgb = the albedo of the surface (the base colour times the texture and the vertex colour, linear, clamped to 0..1;
//                       a metal's base colour is its albedo here too), a = 1 where a mesh was drawn (0.5: its light is baked)
//   location 1 (RGBA8)  r = the roughness (0.05..1), g = the metalness (0..1), b = 1 for an unlit surface, else half of what the
//                       material's occlusion takes away (0.5 * (1 - occlusion), 0..0.5), a = 1 where a mesh was drawn
// With FA_GBUFFER_VIS (the mesh programs) a fragment that is not the surface the prepass kept at its pixel is dropped (the prepass is at view 28):
// an alpha-tested cutout leaves its holes and a mesh behind another one writes nothing, so the engine's own program serves a material whose
// surface() it does not run.
@block fa_prepass_fs_main
@include_block fa_fs_surface
in float fa_pre_depth;
in vec3 fa_pre_r0;
in vec3 fa_pre_r1;
in vec3 fa_pre_r2;
in vec3 fa_vel_cur;
in vec3 fa_vel_prev;
#ifdef FA_GBUFFER
layout(location=0) out vec4 fa_frag_albedo;
layout(location=1) out vec4 fa_frag_material;
#else
layout(location=0) out vec4 fa_frag_color;
layout(location=1) out vec2 fa_frag_velocity;
#endif
void main() {
    fa_inst_load();
    fa_footprint = fa_world_footprint();
    SurfaceInput i;
    i.world_pos = fa_world_pos;
    i.front_facing = gl_FrontFacing;
    i.world_normal = normalize(fa_world_normal);
    if (!i.front_facing) { i.world_normal = -i.world_normal; }
    i.world_tangent = fa_world_tangent;
    i.uv = fa_retro_uv(fa_uv);
    i.vertex_color = fa_vertex_color;
    i.view_dir = normalize(fa_camera_pos.xyz - fa_world_pos);
    Surface s = fa_standard_surface(i);
    surface(i, s);
#ifdef FA_GBUFFER
    if (fa_emissive.w < 0.5) { fa_apply_weather(s, i.world_normal); }  // the G-buffer holds the surface the main pass lights
#endif
#ifdef FA_ALPHA_CLIP
    s.alpha = fa_alpha_clip(s.alpha);
#endif
#if defined(FA_LOD_DITHER) || defined(FA_ALPHA_CLIP)
    fa_lod_dither();
#endif
#ifdef FA_GBUFFER
#ifdef FA_GBUFFER_VIS
    {
        // The pixel of this fragment in the image of the prepass (same size, same rows): the surface the camera sees there.
        vec4 seen = texelFetch(sampler2D(fa_screen_tex, fa_shadow_smp), ivec2(gl_FragCoord.xy), 0);
        if (seen.a < 0.5 || abs(fa_pre_depth - seen.r) > 0.02 + 0.01 * fa_pre_depth) { discard; }
    }
#endif
    // a = 0.5 where the light of the surface is baked (fill_fs, fa_gi_px.w): "gather" adds nothing there.
    fa_frag_albedo = vec4(clamp(s.albedo, vec3(0.0), vec3(1.0)), fa_gi_px.w > 0.5 ? 0.5 : 1.0);
    // b = 1 for an unlit surface (it takes no light: the screen-space global illumination leaves it alone), else 0.5 * (1 - occlusion): the
    // material's occlusion, by which the lit shader weighs the ambient light (ssgi.glsl reads both). The channel also reads the
    // varyings of the prepass's vertex stage (all finite) so that this fragment stage declares the same inputs as that stage writes: on the
    // backends that number the stage interface by position (HLSL, Metal) both must list the same.
    fa_frag_material = vec4(clamp(s.roughness, 0.0, 1.0), clamp(s.metallic, 0.0, 1.0),
                            (fa_emissive.w > 0.5 ? 1.0 : 0.5 * (1.0 - clamp(s.occlusion, 0.0, 1.0))) +
                                0.0 * (fa_pre_r0.x + fa_pre_r1.x + fa_pre_r2.x + fa_vel_cur.x + fa_vel_prev.x),
                            1.0);
#else
    vec3 n = normalize(s.normal);
    vec3 nv = normalize(vec3(dot(fa_pre_r0, n), dot(fa_pre_r1, n), dot(fa_pre_r2, n)));
    // Octahedral encoding: the sphere folded onto the square -1..1 (decode: n = (e.x, e.y, 1 - |e.x| - |e.y|); where n.z < 0,
    // e = (1 - |e.yx|) * sign(e) first; normalize).
    vec2 e = nv.xy / (abs(nv.x) + abs(nv.y) + abs(nv.z));
    if (nv.z < 0.0) { e = (1.0 - abs(e.yx)) * vec2(e.x >= 0.0 ? 1.0 : -1.0, e.y >= 0.0 ? 1.0 : -1.0); }
    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);
    vec2 motion = vec2(1024.0);
    if (fa_vel_cur.z > 1.0e-5 && fa_vel_prev.z > 1.0e-5) {
        vec2 uv_cur = vec2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z * 0.5;
        vec2 uv_prev = vec2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z * 0.5;
        motion = clamp(uv_prev - uv_cur, vec2(-4.0), vec2(4.0));
    }
    fa_frag_velocity = motion;
#endif
}
@end

@fs prepass_fs
@include_block fa_prepass_fs_main
@end

// The thin G-buffer's fragment stage (M79-P0c): `gbuffer_fs` for the meshes (programs gbuffer and gbuffer_skin of mesh.glsl: they test their
// fragment against the prepass, so an alpha-tested cutout leaves holes), `gbuffer_fs_plain` for the terrain and the impostors, which are opaque
// by construction (their own alpha clip, when they have one, is in surface()) and whose fragment stage has no room for another texture.
@fs gbuffer_fs
#define FA_GBUFFER
#define FA_GBUFFER_VIS
@include_block fa_prepass_fs_main
@end

@fs gbuffer_fs_plain
#define FA_GBUFFER
@include_block fa_prepass_fs_main
@end

// The prepass of a draw that cross-fades between two levels of detail (prepass_lod, prepass_skin_lod): `prepass_fs` with the dither.
@fs prepass_fs_lod
#define FA_LOD_DITHER
@include_block fa_prepass_fs_main
@end
