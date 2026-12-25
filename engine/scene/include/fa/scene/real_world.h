// The real world inside a game (M124; docs/XR_MIXED_REALITY.md): surfaces that show it through the picture. Names are
// about the thing, not the device, so a phone's augmented reality can use the same ones.
#pragma once

#include <cstdint>

namespace fa {

class TypeRegistry;

enum class RealSurfaceShow : std::int32_t { Hole, Shadows };

// See the doc strings in real_world.cpp.
struct RealSurface {
    RealSurfaceShow show = RealSurfaceShow::Hole;
    float shadowStrength = 0.6f;
};

void register_real_world_components(TypeRegistry& registry);

}  // namespace fa
