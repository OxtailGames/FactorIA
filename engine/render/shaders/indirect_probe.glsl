// shdc-slang: glsl430:metal_macos:metal_ios:metal_sim:hlsl5:spirv_vk
// Programs of the render tests of indirect draws and dispatches (engine/render/tests/indirect_draw_tests.cpp); the engine
// draws nothing with them. `draw`: a shape of 2D vertices placed and coloured by per-instance attributes, which every
// backend reads from the draw's first instance. `copy`: one word per thread from a source buffer into a destination (the
// arguments of an indirect draw or dispatch, written by the GPU; the buffers hold a multiple of 32 words). `mark`:
// one word per thread, its own index plus one.
@module indirect_probe

@vs vs
layout(location=0) in vec2 pos;
layout(location=1) in vec4 place;  // per instance: x, y, half size
layout(location=2) in vec4 tint;   // per instance
out vec4 vtint;
void main() {
    vtint = tint;
    gl_Position = vec4(place.xy + pos * place.z, 0.5, 1.0);
}
@end

@fs fs
in vec4 vtint;
out vec4 frag_color;
void main() {
    frag_color = vtint;
}
@end

@program draw vs fs

@cs copy_cs
layout(local_size_x=32, local_size_y=1, local_size_z=1) in;
struct probe_word { uint v; };
layout(std430, binding=0) readonly buffer probe_src { probe_word src[]; };
layout(std430, binding=1) buffer probe_dst { probe_word dst[]; };
void main() {
    uint i = gl_GlobalInvocationID.x;
    dst[i].v = src[i].v;
}
@end

@program copy copy_cs

@cs mark_cs
layout(local_size_x=32, local_size_y=1, local_size_z=1) in;
struct mark_word { uint v; };
layout(std430, binding=0) buffer mark_dst { mark_word marks[]; };
void main() {
    uint i = gl_GlobalInvocationID.x + gl_GlobalInvocationID.y * 128u + gl_GlobalInvocationID.z * 512u;
    marks[i].v = i + 1u;
}
@end

@program mark mark_cs
