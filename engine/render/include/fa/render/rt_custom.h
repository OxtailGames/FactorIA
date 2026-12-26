// What a ray hit of a custom material and the pass that runs its surface() agree on (docs/design/ARCHITECTURE_RT_SCENE.md,
// "Custom materials at a hit"). The kernels write one record per pixel (rt_custom.msli / .hlsli), the material's compute
// shader (tools/common/src/shaders_generate_rt.cpp) reads it and writes the surface back.
#pragma once

#include <cstdint>

namespace fa::render {

// A material twin with this suffix on its dialect ("metal_macos.rt") is the compute shader of its surface() at a hit;
// an export writes it as "<material>.<dialect>.rt.shader".
inline constexpr const char* kRtCustomDialectSuffix = ".rt";
// The twin's "rtSurface": a change of the record layout or of the bindings below bumps it.
inline constexpr int kRtCustomTwinVersion = 1;
// Words (uint) of one hit record. The hit buffer is `capacity` words with the material slot + 1 of each pixel (0 = no
// custom hit), then `capacity` records of this many words.
inline constexpr std::uint32_t kRtCustomRecordWords = 26;
// The threads of a group of a material pass, and the groups of one row of its dispatch.
inline constexpr std::uint32_t kRtCustomGroupSize = 64;
inline constexpr std::uint32_t kRtCustomGroupsPerRow = 1024;

}  // namespace fa::render
