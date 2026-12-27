// The last kernel of rayTracing.localShadows "many" (M125, docs/design/ARCHITECTURE_RT_MANY_LIGHTS.md): the image the lit
// pass reads. Three screen widths: the shadow mask as the lit pass reads it today (view depth, the sun's visibility, the
// local lights' bytes all lit, valid), the glass's tint of the sun beside the specular light, and the diffuse light. `g_src`
// is the sun's final image (user1.x 1; twice as wide with the glass's tint, user1.y 1) or the prepass.
// rt_many_pack.metal is the Metal twin.
[[vk::binding(1, 0)]] [[vk::image_format("rgba32f")]] RWTexture2D<float4> g_out : register(u0);

// BEGIN RtEffectParams
struct RtEffectParams {
    float4 camera;    // xyz: the camera's position (the renderer's space); w: 1 for an orthographic camera
    float4 lightDir;  // xyz: the unit vector from a surface toward the light; w: 0
    float4 image;     // xy: the size of the image in pixels; zw: 1 / size
    uint4 frame;      // x: the frame serial; y: the seed of the frame; z: rays per pixel; w: 0
    // The camera the prepass was drawn with (jittered). The world position of pixel (x, y), with ndc = (2 (x + 0.5) / w - 1, 1 - 2 (y + 0.5) / h)
    // and d the linear view depth: rayO0 + ndc.x rayOX + ndc.y rayOY + (rayD0 + ndc.x rayDX + ndc.y rayDY) d.
    float4 rayO0, rayOX, rayOY, rayD0, rayDX, rayDY;
    // The same for the unjittered camera (what history and reprojection use).
    float4 uRayO0, uRayOX, uRayOY, uRayD0, uRayDX, uRayDY;
    float4 viewRight, viewUp, viewBack;  // xyz: the camera's axes in the renderer's space; a view-space normal (x, y, z) is right x + up y + back z
    float4 viewProj0, viewProj1, viewProj2, viewProj3;  // the rows of the unjittered view-projection matrix
    float4 user0, user1;                                // the effect's own numbers
};
// END RtEffectParams
[[vk::binding(2, 0)]] ConstantBuffer<RtEffectParams> g_params : register(b0);
[[vk::binding(3, 0)]] Texture2D<float4> g_src : register(t1);
[[vk::binding(9, 0)]] Texture2D<float4> g_diffuse : register(t5);
[[vk::binding(25, 0)]] Texture2D<float4> g_specular : register(t15);

[numthreads(8, 8, 1)]
void main(uint3 id : SV_DispatchThreadID) {
    const uint width = uint(g_params.image.x);
    if (id.x >= width || id.y >= uint(g_params.image.y)) return;
    const uint2 beside = uint2(id.x + width, id.y);
    const uint2 third = uint2(id.x + 2u * width, id.y);
    const float4 s = g_src.Load(int3(id.xy, 0));
    const bool sun = g_params.user1.x > 0.5;
    const float white = 16777215.0;
    if (s.a < 0.5) {  // the sky
        g_out[id.xy] = float4(s.r, 1.0, white, 0.0);
        g_out[beside] = float4(white, 0.0, 0.0, 0.0);
        g_out[third] = float4(0.0, 0.0, 0.0, 0.0);
        return;
    }
    const float tint = g_params.user1.y > 0.5 ? g_src.Load(int3(beside, 0)).r : white;
    g_out[id.xy] = float4(s.r, sun ? s.g : 1.0, white, 1.0);
    g_out[beside] = float4(tint, max(g_specular.Load(int3(id.xy, 0)).rgb, 0.0));
    g_out[third] = float4(max(g_diffuse.Load(int3(id.xy, 0)).rgb, 0.0), 1.0);
}
