// Private: what the kernels that shade a ray hit read besides the sun and the surfaces (rt_scene_light.msli / .hlsli): the
// world light grid, the light atlas (cookies, IES), the sky's entry of the probe atlas, the realtime GI probes and the fog.
// Only the `_full` twins of rt_reflect, rt_refract, rt_gi, rt_gi_pixel and rt_pathtrace take it.
#pragma once

#include <cstdint>
#include <functional>
#include <string_view>

#include "gpu/device.h"
#include "light_grid.h"

namespace fa::render {

// The constants block at uniform slot RtEffectBindings::kUniformSceneLight: the same struct in the shaders between
// `// BEGIN RtSceneLightParams` and `// END RtSceneLightParams` (a test compares the field names).
struct RtSceneLightParams {
    RtGridParams grid;     // of the buffers bound with it (LightGridScene::params)
    std::uint32_t cfg[4];  // x: shadow rays per hit, y: kRtScene* flags, z: the noise seed, w: the sun's grid index + 1
    float sky[4];          // xy: the sky's tile in the probe atlas, z: its size in texels, w: the lightning's gain
    float camera[4];       // xyz: the camera's position
    float forward[4];      // xyz: the camera's forward axis
    float fog[4];          // rgb: the fog's colour, w: its density
    float fogHeight[4];    // x: start, y: heightDensity, z: heightBase, w: heightFalloff
    float fogLinear[4];    // x: start, y: end (linear fog)
    std::uint32_t gi[4];   // x: the realtime GI grids below (0: the next bounce is the ambient light)
    float grid0[4][4], grid1[4][4], grid2[4][4], grid3[4][4];  // RtGiPixelTail's rows
};
static_assert(sizeof(RtSceneLightParams) == 28 * 16,
              "RtSceneLightParams is 28 float4 (rt_scene_light.msli and .hlsli say the same)");
inline constexpr std::string_view kRtSceneLightParamNames[] = {"grid",  "cfg",       "sky",       "camera", "forward",
                                                               "fog",   "fogHeight", "fogLinear", "gi",     "grid0",
                                                               "grid1", "grid2",     "grid3"};

inline constexpr std::uint32_t kRtSceneSkyTile = 1u << 0, kRtSceneAtlasRgba8 = 1u << 1, kRtSceneLightAtlas = 1u << 2,
                               kRtSceneFog = 1u << 3, kRtSceneFogLinear = 1u << 4, kRtSceneFogOrtho = 1u << 5,
                               kRtSceneLights = 1u << 6;

// The resources of the block, as they are when the pass runs. A buffer or view that is not there is bound as an empty
// one (and `params.grid` is all zero, or the flag of the image clear, so no kernel reads it).
struct RtSceneLightFrame {
    RtSceneLightParams params{};
    gpu::Buffer lights{}, triangles{}, cells{}, entries{};
    gpu::View lightAtlas{}, probes{};
};

class RtSceneLight {
public:
    // The four grid buffers (t8..t11 / bindings 16..19 / buffer 9, 10, 11, 14), the two images (t12, t13 / bindings 20, 21
    // / texture 5, 6) and the constants (b3 / binding 22 / buffer(5)).
    static void declare(gpu::ShaderDesc& d, gpu::Backend backend);
    // Binds what declare() declared into `b` (the constants go with CommandList::set_uniforms). False: no memory.
    bool bind(gpu::Device& device, gpu::Bindings& b, const RtSceneLightFrame& frame);
    void release(gpu::Device& device);

private:
    struct Stream {
        gpu::Buffer buffer{}, empty{};
        gpu::View view{};
    };
    Stream streams_[4];
    gpu::Image blank_{};  // one texel, bound where the light atlas or the probe atlas is not there
    gpu::View blankView_{};
};

}  // namespace fa::render
