// Full-screen triangle that copies the game target into the swapchain, encoded for the window's output (hdr_encode.h has the same
// maths on the CPU and the table of the encodes; docs/RENDERING.md, "HDR output").
@module blit

@include color_space.glsl

@block sharp_bilinear
// Sharp bilinear (M80.1): the sampler is Linear, and the uv is moved so that the inside of every texel reads as the texel's own colour and only a
// band of one output pixel around its edge blends with the next texel: an integer prescale with nearest, then bilinear for the fractional remainder,
// in one pass and with no extra image. `scale` is the whole number of output pixels one texel covers (>= 1).
vec2 sharp_bilinear_uv(vec2 uv_in, vec2 size, vec2 scale) {
    vec2 texel = uv_in * size;
    vec2 texel_floored = floor(texel);
    vec2 s = fract(texel);
    vec2 region_range = 0.5 - 0.5 / scale;
    vec2 center_dist = s - 0.5;
    vec2 f = (center_dist - clamp(center_dist, -region_range, region_range)) * scale + 0.5;
    return (texel_floored + f) / size;
}
@end

@vs vs
layout(binding=0) uniform blit_vs_params {
    vec4 flip;      // x = 1 when the source render target has its origin at the bottom (OpenGL)
    vec4 region;    // the part of the source to copy, in uv (xy = origin, zw = size); zw = 0: the whole source (a cookie packed in an
                    // atlas, M74, copies only its own part)
};
layout(location=0) in vec2 pos;
out vec2 uv;
void main() {
    gl_Position = vec4(pos, 0.0, 1.0);
    float v_top_down = 0.5 - pos.y * 0.5;
    float v_bottom_up = 0.5 + pos.y * 0.5;
    uv = vec2(pos.x * 0.5 + 0.5, mix(v_top_down, v_bottom_up, flip.x));
    if (region.z > 0.0) { uv = region.xy + uv * region.zw; }
}
@end

@fs fs
layout(binding=0) uniform texture2D tex;
layout(binding=0) uniform sampler smp;
layout(binding=1) uniform blit_fs_params {
    vec4 encode;    // x = 1: the source holds linear light (SceneSettings.colorSpace "linear", no final pass): an sdr output encodes it
                    // to sRGB, an HDR output uses it as it is; 0: it holds sRGB-encoded display values (the final pass's picture,
                    // extended above 1 when it drew for an HDR output), which an HDR output decodes to linear light first;
                    // y = 1: the source's colour is premultiplied by its alpha (the encode is done on the straight colour)
    vec4 hdr;       // the output (fs only): x = 0 sdr, 1 scRGB, 2 HDR10 (PQ), 3 EDR extended linear sRGB; y = the brightest light
                    // written, in paper whites (the headroom when the final pass drew above white, else 1); z = paper white / 80
                    // nits (scRGB); w = paper white / 10000 nits (PQ)
    vec4 sharp;     // the sharp-bilinear read of a low-resolution picture (M80.1, docs/UPSCALING.md): xy = the source size in texels, zw = the whole
                    // number of output pixels one texel covers on each axis (the prescale); z = 0 (the zero block of every other blit): the plain read
};
in vec2 uv;
out vec4 frag_color;
@include_block color_space
@include_block sharp_bilinear
// SMPTE ST 2084 (PQ), luminance over 10000 nits (0..1) -> the signal.
vec3 pq_encode(vec3 y) {
    const float m1 = 0.1593017578125;
    const float m2 = 78.84375;
    const float c1 = 0.8359375;
    const float c2 = 18.8515625;
    const float c3 = 18.6875;
    vec3 p = pow(clamp(y, 0.0, 1.0), vec3(m1));
    return pow((c1 + c2 * p) / (1.0 + c3 * p), vec3(m2));
}
void main() {
    vec2 read_uv = sharp.z > 0.5 ? sharp_bilinear_uv(uv, sharp.xy, max(sharp.zw, vec2(1.0))) : uv;
    vec4 c = texture(sampler2D(tex, smp), read_uv);
    vec3 rgb = c.rgb;
    if (hdr.x < 0.5) {
        // sdr: sRGB-encoded within white, what an 8-bit swapchain does by itself
        if (encode.x > 0.5) rgb = fa_linear_to_srgb(rgb);
        frag_color = vec4(clamp(rgb, 0.0, 1.0), 1.0);
    } else {
        // An HDR output: linear light, 1.0 = paper white, up to what the final pass may write (the HUD is within 1)
        vec3 l = encode.x > 0.5 ? rgb : fa_srgb_to_linear(rgb);
        l = clamp(l, 0.0, hdr.y);
        if (hdr.x < 1.5) {
            l *= hdr.z;  // scRGB: 1.0 = 80 nits
        } else if (hdr.x < 2.5) {
            // HDR10: Rec.709 -> Rec.2020 (BT.2087; GLSL matrices are column-major: each vec3 is a COLUMN), nits, PQ
            const mat3 to2020 = mat3(vec3(0.627403896, 0.069097289, 0.016391439), vec3(0.329283039, 0.919540395, 0.088013308),
                                     vec3(0.043313066, 0.011362316, 0.895595253));
            l = pq_encode((to2020 * l) * hdr.w);
        }
        // EDR (3): extended linear sRGB as it is, 1.0 = the screen's white
        frag_color = vec4(l, 1.0);
    }
}
@end

// The same copy with the source's alpha: the readback of a float game target into RGBA8 (alpha matters for a CameraView).
@fs fs_keep
layout(binding=0) uniform texture2D tex;
layout(binding=0) uniform sampler smp;
layout(binding=1) uniform blit_fs_params {
    vec4 encode;    // as in fs (the readback of a final pass picture, x = 0, copies its display values as they are); x = -1 decodes
                    // them, x = -2 decodes a premultiplied picture; y = 2: a premultiplied picture is stored as straight alpha
    vec4 hdr;       // as in fs (not read here: the copy keeps the source's range)
    vec4 sharp;     // as in fs (the sharp-bilinear read of the low-resolution stage image)
};
in vec2 uv;
out vec4 frag_color;
@include_block color_space
@include_block sharp_bilinear
void main() {
    vec2 read_uv = sharp.z > 0.5 ? sharp_bilinear_uv(uv, sharp.xy, max(sharp.zw, vec2(1.0))) : uv;
    vec4 c = texture(sampler2D(tex, smp), read_uv);
    if (encode.y > 1.5) {
        // A WorldCanvas's picture (renderer_canvas.cpp), premultiplied, stored as straight alpha. An additive item adds
        // colour with no alpha: it counts as covering as much as its brightest channel.
        c.a = max(c.a, max(c.r, max(c.g, c.b)));
        c.rgb /= max(c.a, 1e-5);
    } else if (encode.x > 0.5) {
        // Premultiplied (a world capture drawn on a transparent background): encode the straight colour, then multiply back.
        float a = encode.y > 0.5 ? max(c.a, 1e-5) : 1.0;
        c.rgb = fa_linear_to_srgb(c.rgb / a) * a;
    } else if (encode.x < -1.5) {
        // Premultiplied in display values (the screen-space items over a transparent picture) into an sRGB target:
        // premultiplied in linear light, which a headset's compositor blends. What is brighter than the alpha says
        // (additive items) stays as light that adds.
        float a = max(c.a, 1e-5);
        c.rgb = fa_srgb_to_linear(min(c.rgb, vec3(c.a)) / a) * c.a + fa_srgb_to_linear(max(c.rgb - vec3(c.a), 0.0));
    } else if (encode.x < -0.5) {
        // The target encodes what is written to it (an sRGB format): the display values are decoded here, so that the
        // target holds the same bytes as the source (an eye into a headset's image, design/XR.md, "Images").
        c.rgb = fa_srgb_to_linear(c.rgb);
    }
    frag_color = c;
}
@end

@program blit vs fs
@program blit_keep vs fs_keep
