// The real world's depth and light, as XrPlay passes them on (M124; docs/XR_MIXED_REALITY.md): what xr.simulate makes of
// them, the player's hands cut out of a measured depth, and the light changing smoothly. None of it reaches the game's
// simulation, its saves or its recordings: it is drawn and nothing else.
#pragma once

#include <array>
#include <memory>

#include "fa/core/json.h"
#include "fa/platform/xr.h"

namespace fa {

// xr.simulate's "depth": the picture the simulated headset measures, the same for both eyes.
struct SimulatedDepth {
    std::shared_ptr<const real_depth::Picture> picture;  // null: it measures none
    Vec3 offset{};                                       // of its cameras from the eyes, metres in the head's space
};

// Refuses (CommandError "invalid_argument") what is not one; false and null take it away.
SimulatedDepth xr_simulated_depth(const Json& value);
real_light::Estimate xr_simulated_light(const Json& value);

// The depth of the simulated headset this frame: the picture, seen from the two eyes.
real_depth::Frame xr_simulated_depth_frame(const SimulatedDepth& depth, const xr::FrameData& data);

// Takes out of a measured picture (not of a headset's texture) every sample on one of the player's hands: virtual things
// are then drawn over them. Returns `frame` as it is when no hand is near anything measured.
real_depth::Frame xr_without_hands(const real_depth::Frame& frame,
                                   const std::array<xr::HandState, xr::kHandCount>& hands);

// The estimate as it is shown: it changes over about half a second, and fades to the scene's own light (weight 0) when
// it is no longer wanted or the source says nothing.
struct RealLightShown {
    real_light::Estimate light{};
    float weight = 0.0f;  // 0: the scene's light, 1: the estimate's

    void update(const real_light::Estimate& now, bool wanted, double seconds);
};

}  // namespace fa
