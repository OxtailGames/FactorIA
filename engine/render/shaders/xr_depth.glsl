// The depth of a headset's eyes (XR_KHR_composition_layer_depth, docs/design/XR.md, "Layers"): the view depth of the
// depth prepass turned into window depth (0 at the near plane, 1 at the far plane and where nothing opaque was drawn)
// in an R32F image, and that image written as the depth of the runtime's image. Texels are read by their place, so the
// rows stay as the backend stores them.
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

@program xr_depth_convert vs fs_convert
@program xr_depth_write vs fs_write
