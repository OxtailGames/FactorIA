// Metal twin of rt_many_pack.hlsl: the last kernel of rayTracing.localShadows "many" (M125,
// docs/design/ARCHITECTURE_RT_MANY_LIGHTS.md): the image the lit pass reads. Three screen widths: the shadow mask as the
// lit pass reads it today (view depth, the sun's visibility, the local lights' bytes all lit, valid), the glass's tint of the
// sun beside the specular light, and the diffuse light. `src` is the sun's final image (user1.x 1; twice as wide with
// the glass's tint, user1.y 1) or the prepass.
#include <metal_stdlib>
using namespace metal;

// BEGIN RtEffectParams
struct RtEffectParams {
    float4 camera;
    float4 lightDir;
    float4 image;
    uint4 frame;
    float4 rayO0, rayOX, rayOY, rayD0, rayDX, rayDY;
    float4 uRayO0, uRayOX, uRayOY, uRayD0, uRayDX, uRayDY;
    float4 viewRight, viewUp, viewBack;
    float4 viewProj0, viewProj1, viewProj2, viewProj3;
    float4 user0, user1;
};
// END RtEffectParams

kernel void rt_many_pack(texture2d<float, access::write> out_img [[texture(0)]],
                         constant RtEffectParams& params [[buffer(1)]],
                         texture2d<float, access::read> src [[texture(1)]],
                         texture2d<float, access::read> diffuse [[texture(4)]],
                         texture2d<float, access::read> specular [[texture(7)]],
                         uint2 id [[thread_position_in_grid]]) {
    const uint width = uint(params.image.x);
    if (id.x >= width || id.y >= uint(params.image.y)) return;
    const uint2 beside = uint2(id.x + width, id.y);
    const uint2 third = uint2(id.x + 2u * width, id.y);
    const float4 s = src.read(id);
    const bool sun = params.user1.x > 0.5;
    const float white = 16777215.0;
    if (s.a < 0.5) {  // the sky
        out_img.write(float4(s.r, 1.0, white, 0.0), id);
        out_img.write(float4(white, 0.0, 0.0, 0.0), beside);
        out_img.write(float4(0.0, 0.0, 0.0, 0.0), third);
        return;
    }
    const float tint = params.user1.y > 0.5 ? src.read(beside).r : white;
    out_img.write(float4(s.r, sun ? s.g : 1.0, white, 1.0), id);
    out_img.write(float4(tint, max(specular.read(id).rgb, 0.0)), beside);
    out_img.write(float4(max(diffuse.read(id).rgb, 0.0), 1.0), third);
}
