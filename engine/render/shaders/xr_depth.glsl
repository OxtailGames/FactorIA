// The depth of a headset's eyes (XR_KHR_composition_layer_depth, docs/design/XR.md, "Layers"): the view depth of the
// depth prepass turned into window depth (0 at the near plane, 1 at the far plane and where nothing opaque was drawn)
// in an R32F image, and that image written as the depth of the runtime's image. Texels are read by their place, so the
// rows stay as the backend stores them. The screen UI panel drawn into the eyes adds its own distance to the R32F
// image where its items cover it (program xr_depth_panel).
@module xr_depth

@block params
layout(binding=0) uniform xr_depth_params {
    vec4 planes;    // x = near, y = far (world units; fs_convert only), zw = 0
    vec4 sizes;     // xy = source texels per pixel written, zw = the source's last texel
};
@end

@block source
layout(binding=0) uniform texture2D tex;
layout(binding=0) uniform sampler smp;
@image_sample_type tex unfilterable_float
@sampler_type smp nonfiltering
vec4 source_texel() {
    ivec2 at = ivec2(min(floor(gl_FragCoord.xy * sizes.xy), sizes.zw));
    return texelFetch(sampler2D(tex, smp), at, 0);
}
@end

@vs vs
layout(location=0) in vec2 pos;
void main() {
    gl_Position = vec4(pos, 0.0, 1.0);
}
@end

@fs fs_convert
@include_block params
@include_block source
out vec4 frag_color;
void main() {
    vec4 p = source_texel();    // the prepass: r = view depth, a = 1 on a mesh
    float d = 1.0;
    if (p.a > 0.5) {
        float view = max(p.r, planes.x);
        d = clamp(planes.y / (planes.y - planes.x) * (1.0 - planes.x / view), 0.0, 1.0);
    }
    frag_color = vec4(d, 0.0, 0.0, 1.0);
}
@end

@fs fs_write
@include_block params
@include_block source
void main() {
    gl_FragDepth = source_texel().r;
}
@end

// The panel: its flat picture (the screen items alone over transparent) on the quad the items were drawn on, seen by
// the eye. Writes the window depth of the panel where the picture's alpha reaches the threshold.
@vs vs_panel
layout(binding=0) uniform xr_depth_panel_vs_params {
    mat4 mvp;     // the picture's clip square (-1..1 in x and y) into the eye's clip space
    vec4 rows;    // x = 1 when the picture's first row is its bottom one (OpenGL)
};
layout(location=0) in vec2 pos;
out vec2 uv;
out float view_depth;
void main() {
    gl_Position = mvp * vec4(pos, 0.0, 1.0);
    view_depth = gl_Position.w;
    uv = vec2(pos.x * 0.5 + 0.5, mix(0.5 - pos.y * 0.5, 0.5 + pos.y * 0.5, rows.x));
}
@end

@fs fs_panel
layout(binding=0) uniform texture2D panel_tex;
layout(binding=0) uniform sampler panel_smp;
layout(binding=1) uniform xr_depth_panel_fs_params {
    vec4 limits;    // x = near, y = far (world units), z = the least alpha that covers
};
in vec2 uv;
in float view_depth;
out vec4 frag_color;
void main() {
    // The triangle reaches past the picture.
    if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0 ||
        textureLod(sampler2D(panel_tex, panel_smp), uv, 0.0).a < limits.z) {
        discard;
    }
    float view = max(view_depth, limits.x);
    float d = clamp(limits.y / (limits.y - limits.x) * (1.0 - limits.x / view), 0.0, 1.0);
    frag_color = vec4(d, 0.0, 0.0, 1.0);
}
@end

@program xr_depth_convert vs fs_convert
@program xr_depth_panel vs_panel fs_panel
@program xr_depth_write vs fs_write
