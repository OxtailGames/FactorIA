// shdc-slang: glsl430:metal_macos:metal_ios:metal_sim:hlsl5:spirv_vk
// The skinning of the ray tracing scene (M79 P1k, engine/render/src/rt_scene.cpp, docs/design/ARCHITECTURE_RT_SCENE.md, "Skinned meshes"): one thread
// per vertex of a skinned part writes the skinned position (x, y, z; model space, the instance's transform is applied by the TLAS) into a
// per-instance storage buffer, which the acceleration structure build of that instance reads. With flag 8 (M125: hits that read the
// surface) it also writes the normal and the tangent behind each position, deformed as fa_vertex_data does for the skinned model matrix
// (the normal by the cofactor of the blend, the handedness turned by a mirroring one). It is the vertex shader's maths (mesh_common.glsl,
// fa_skin_matrix and vs_skin): the same palette of 3 rows per joint (a 3x4 matrix) and the same influences: four (SkinVertex, flag 2 of dims.w
// clear: the joint index is the vertex byte, plus 256 when the weight is negative; the weight its magnitude) or eight (SkinVertexWide: 16-bit
// joint indices and unorm16 weights; flag 4 takes the first four, the heaviest, and renormalises). Each palette takes the rows of its own skin's joints. M108.1: a part with morph targets adds the blend of its active targets (the deltas as one storage buffer, the (target, weight) list in
// the parameters) to the position first, like the vertex shader does before the joints; a part with no joints (flag 1 of dims.w clear)
// writes the morphed position as it is. rt_skin.h holds the CPU twin the tests compare with. No GLES3 / WebGL2 version exists (compute shaders), like hiz.glsl: the
// compile script gives this file its own dialect list.
@module rt_skin

@cs cs
layout(local_size_x=64, local_size_y=1, local_size_z=1) in;
struct rt_skin_vertex { float f; };                       // MeshVertex: 13 floats: position, normal, uv, tangent.xyzw, colour
struct rt_skin_influence { uint u; };                     // SkinVertex: 5 words: the four joint bytes, then the four weights as float bits.
                                                          // SkinVertexWide: 8 words: the eight joints in pairs, then the eight weights
struct rt_skin_row { vec4 v; };                           // the palette: 3 rows per joint
struct rt_skin_out { float f; };                          // 3 floats per vertex, or 10: position, normal, tangent.xyzw
struct rt_skin_delta { float f; };                        // the deltas of the morph targets: [target][vertex][xyz of the position,
                                                          // then of the normal (flag 16), then of the tangent (flag 32)]
layout(binding=0) readonly buffer rt_skin_vertices_buf { rt_skin_vertex data[]; } rt_skin_vertices;
layout(binding=1) readonly buffer rt_skin_influences_buf { rt_skin_influence data[]; } rt_skin_influences;
layout(binding=2) readonly buffer rt_skin_palette_buf { rt_skin_row data[]; } rt_skin_palette;
layout(binding=3) writeonly buffer rt_skin_out_buf { rt_skin_out data[]; } rt_skin_dst;
layout(binding=4) readonly buffer rt_skin_deltas_buf { rt_skin_delta data[]; } rt_skin_deltas;
layout(binding=0) uniform rt_skin_params {
    ivec4 dims;     // x = the vertex count of the part, y = the first row of this instance's palette in the palette buffer,
                    // z = the morph targets to blend (0..64), w = flags (1 = the part has joints: binding 1 and the palette are read,
                    // 2 = the influences are SkinVertexWide, 4 = of those only four, 8 = write normals and tangents, 16 / 32 = the
                    // deltas hold normals / tangents) plus the joints of the palette times 256
    vec4 morph[32]; // the active morph targets, two per vec4: (target, weight, target, weight)
};

vec3 rt_skin_read(uint at) {
    return vec3(rt_skin_vertices.data[at].f, rt_skin_vertices.data[at + 1u].f, rt_skin_vertices.data[at + 2u].f);
}
vec3 rt_skin_read_delta(uint at) {
    return vec3(rt_skin_deltas.data[at].f, rt_skin_deltas.data[at + 1u].f, rt_skin_deltas.data[at + 2u].f);
}
void rt_skin_write(uint at, vec3 v) {
    rt_skin_dst.data[at].f = v.x;
    rt_skin_dst.data[at + 1u].f = v.y;
    rt_skin_dst.data[at + 2u].f = v.z;
}

void main() {
    uint i = gl_GlobalInvocationID.x;
    if (i >= uint(dims.x)) return;
    bool shaded = (dims.w & 8) != 0;
    uint outStride = shaded ? 10u : 3u;
    uint deltaNormal = (dims.w & 16) != 0 ? 3u : 0u;    // words from a vertex's position delta to its normal delta (0 = none)
    uint deltaTangent = (dims.w & 32) != 0 ? 3u + deltaNormal : 0u;
    uint deltaWords = 3u + deltaNormal + ((dims.w & 32) != 0 ? 3u : 0u);
    vec3 p = rt_skin_read(i * 13u);
    vec3 n = vec3(0.0);
    vec3 t = vec3(0.0);
    float side = 1.0;
    if (shaded) {
        n = rt_skin_read(i * 13u + 3u);
        t = rt_skin_read(i * 13u + 8u);
        side = rt_skin_vertices.data[i * 13u + 11u].f;
    }
    uint morphs = uint(clamp(dims.z, 0, 64));
    for (uint k = 0u; k < morphs; ++k) {
        vec4 m = morph[k >> 1];
        bool odd = (k & 1u) != 0u;
        uint target = uint(odd ? m.z : m.x);
        float w = odd ? m.w : m.y;
        uint at = (target * uint(dims.x) + i) * deltaWords;
        p += w * rt_skin_read_delta(at);
        if (shaded && deltaNormal != 0u) n += w * rt_skin_read_delta(at + deltaNormal);
        if (shaded && deltaTangent != 0u) t += w * rt_skin_read_delta(at + deltaTangent);
    }
    if ((dims.w & 1) == 0) {   // no joints: the morphed position is the result
        rt_skin_write(i * outStride, p);
        if (shaded) {
            rt_skin_write(i * outStride + 3u, n);
            rt_skin_write(i * outStride + 6u, t);
            rt_skin_dst.data[i * outStride + 9u].f = side;
        }
        return;
    }
    uint joints = uint(dims.w) >> 8u;
    bool wide = (dims.w & 2) != 0;
    bool cut = wide && (dims.w & 4) != 0;
    uint count = wide && !cut ? 8u : 4u;
    uint packed_joints = wide ? 0u : rt_skin_influences.data[i * 5u].u;
    vec4 r0 = vec4(0.0), r1 = vec4(0.0), r2 = vec4(0.0);
    float total = 0.0;
    for (uint k = 0u; k < count; ++k) {
        uint j;
        float w;
        if (wide) {
            uint shift = (k & 1u) * 16u;
            j = (rt_skin_influences.data[i * 8u + (k >> 1u)].u >> shift) & 65535u;
            w = float((rt_skin_influences.data[i * 8u + 4u + (k >> 1u)].u >> shift) & 65535u) / 65535.0;
        } else {
            j = (packed_joints >> (8u * k)) & 255u;
            w = uintBitsToFloat(rt_skin_influences.data[i * 5u + 1u + k].u);
            if (w < 0.0) { j += 256u; w = -w; }   // the ninth bit of the joint index
        }
        total += w;
        if (j < joints) {
            uint row = uint(dims.y) + j * 3u;
            r0 += rt_skin_palette.data[row].v * w;
            r1 += rt_skin_palette.data[row + 1u].v * w;
            r2 += rt_skin_palette.data[row + 2u].v * w;
        } else {   // past the palette: the identity, never a read out of range
            r0 += vec4(1.0, 0.0, 0.0, 0.0) * w;
            r1 += vec4(0.0, 1.0, 0.0, 0.0) * w;
            r2 += vec4(0.0, 0.0, 1.0, 0.0) * w;
        }
    }
    if (cut && total > 0.0) {
        r0 /= total;
        r1 /= total;
        r2 /= total;
    }
    vec4 q = vec4(p, 1.0);
    rt_skin_write(i * outStride, vec3(dot(r0, q), dot(r1, q), dot(r2, q)));
    if (shaded) {
        vec3 c0 = cross(r1.xyz, r2.xyz);
        vec3 c1 = cross(r2.xyz, r0.xyz);
        vec3 c2 = cross(r0.xyz, r1.xyz);
        float mirror = dot(r0.xyz, c0) < 0.0 ? -1.0 : 1.0;
        rt_skin_write(i * outStride + 3u, vec3(dot(c0, n), dot(c1, n), dot(c2, n)) * mirror);
        rt_skin_write(i * outStride + 6u, vec3(dot(r0.xyz, t), dot(r1.xyz, t), dot(r2.xyz, t)));
        rt_skin_dst.data[i * outStride + 9u].f = side * mirror;
    }
}
@end

@program rt_skin cs
