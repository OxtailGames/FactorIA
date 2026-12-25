// What a headset, a browser or a phone measures of the real world around the player (M124; docs/XR_MIXED_REALITY.md):
// how far things are, and the light on them. Neither is part of the simulation, saved, recorded or sent anywhere: they
// change what is drawn and nothing else.
//
// Space: the tracking space of the frame they came with (fa/platform/xr_types.h).
#pragma once

#include <array>
#include <cstdint>
#include <memory>
#include <vector>

#include "fa/core/math.h"
#include "fa/platform/xr_types.h"

namespace fa::real_depth {

// The largest side of a measured picture that is taken (a source that gives a larger one is cut down to it).
inline constexpr int kMaxSide = 1024;

// A headset's own depth image, ready to be read by the renderer: ids of views of the graphics device, made by the
// session's graphics binding. Its values are the window depth of a projection from nearZ to farZ of its Picture.
struct NativeImage {
    std::uint32_t sample = 0;  // a texture view of an array with one layer per view (0: there is no such image)
    // Where the image has to be handed back as a depth attachment (Vulkan): the view of each layer; 0 elsewhere.
    std::array<std::uint32_t, 2> giveBack{};
    bool bottomRow = false;  // its rows go from the bottom (OpenGL)
};

// The distances of one measurement, for each of two views.
struct Picture {
    int width = 0, height = 0;  // of each view
    // Metres along the view's forward axis, rows from the top: width * height of the first view, then of the second.
    // 0 (and anything not finite): not measured. Empty when `image` holds the picture.
    std::vector<float> meters;
    NativeImage image;                // the headset's own image instead
    float nearZ = 0.0f, farZ = 0.0f;  // of `image`'s projection (farZ <= nearZ: no far plane)
    std::uint64_t serial = 0;         // another number for other contents
};

// Where a picture was measured from, and its lens (radians from the forward axis, left and down negative).
struct View {
    xr::Pose pose;
    float left = 0.0f, right = 0.0f, up = 0.0f, down = 0.0f;
};

struct Frame {
    std::shared_ptr<const Picture> picture;  // null: nothing is measured
    std::array<View, 2> views{};
};

}  // namespace fa::real_depth

namespace fa::real_light {

// The light of the place the player is in.
struct Estimate {
    bool valid = false;    // the source says something this frame
    Vec3 ambient{};        // linear light, the average over every direction
    bool hasMain = false;  // one direction is brighter than the rest
    Vec3 toMain{0, 1, 0};  // towards it, unit length
    Vec3 mainColor{};      // linear light: colour times strength
};

// The average of an environment over every direction is its first spherical harmonic times this (Y00).
inline constexpr float kShAverage = 0.28209479f;

// `v` with every part finite, not negative and at most `most`: what a source says is not trusted.
inline Vec3 clamped(Vec3 v, float most = 16.0f) {
    const auto part = [most](float f) { return f > 0.0f ? (f < most ? f : most) : 0.0f; };
    return {part(v.x), part(v.y), part(v.z)};
}

}  // namespace fa::real_light
