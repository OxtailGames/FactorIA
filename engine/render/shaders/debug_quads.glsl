// The 2D quads of the world in the debug views overdraw and cost (M88, Renderer::set_debug_view; renderer_draw.cpp, debug_view_pass): sprites,
// shapes, tiles, text and the CPU particles, drawn again from the main pass's vertices (the engine's Vertex2D, the world position only)
// into the image of counts the mesh program debug_fs (mesh.glsl) fills. Every fragment the rasteriser makes counts once, the transparent
// texels of a sprite too (the GPU shades them all the same); the pipeline adds them up (no depth test, the blending One + One). A quad's
// material vertex() is not run: its footprint is the quad's own.
@module debug_quads

@vs vs
layout(binding=0) uniform debug_quads_vs_params {
    mat4 view_proj;     // the matrix the picture is drawn with (the jitter included): the same pixels as the colour
};
layout(location=0) in vec3 position;
void main() {
    gl_Position = view_proj * vec4(position, 1.0);
}
@end

@fs fs
layout(binding=1) uniform debug_quads_fs_params {
    vec4 unit;          // x = what one count is worth in the image (1, or 8 / 255 in the RGBA8 image of a GPU that cannot blend floats)
};
out vec4 frag_color;
void main() {
    frag_color = vec4(unit.x, 0.0, 0.0, 0.0);
}
@end

@program debug_quads vs fs
