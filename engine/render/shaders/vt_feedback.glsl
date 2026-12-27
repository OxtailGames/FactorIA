// shdc-slang: glsl430:metal_macos:metal_ios:metal_sim:hlsl5:spirv_vk
// Virtual textures (M128.2, engine/render/src/renderer_vt.cpp): the image of the feedback pass (mesh.glsl debug_fs, view 4: a texel is
// (u, v, level, draw set) of the surface it shows) copied into a storage buffer, which the CPU reads back without waiting. No GLES3 /
// WebGL2 version exists (compute shaders): those draw whole textures.
@module vt_feedback

@cs cs
layout(local_size_x=8, local_size_y=8, local_size_z=1) in;
struct vt_texel { vec4 v; };
layout(binding=0) writeonly buffer vt_cells_buf { vt_texel data[]; } vt_cells;
layout(binding=1) uniform texture2D vt_image;
layout(binding=0) uniform sampler vt_smp;
@image_sample_type vt_image unfilterable_float
@sampler_type vt_smp nonfiltering
layout(binding=0) uniform vt_copy_params {
    vec4 vt_size;   // x, y = the image's size in pixels
};

void main() {
    ivec2 p = ivec2(gl_GlobalInvocationID.xy);
    ivec2 n = ivec2(vt_size.xy);
    if (p.x >= n.x || p.y >= n.y) return;
    vt_cells.data[p.y * n.x + p.x].v = texelFetch(sampler2D(vt_image, vt_smp), p, 0);
}
@end

@program copy cs
