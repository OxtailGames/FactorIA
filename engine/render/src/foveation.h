// Foveated shading of the two eyes (docs/XR.md, "Foveation"): the shading rate image a headset's eye passes are drawn
// with, coarser away from where each eye looks. Pure functions; renderer_foveation.cpp puts them on the GPU.
#pragma once

#include "fa/render/renderer.h"

#include <cstdint>
#include <optional>
#include <span>
#include <vector>

namespace fa::render {

// Where `eye` looks in its own picture, in 0..1 (x right, y down): along `gaze` (a direction in the head camera's axes),
// or straight ahead of the eye when there is none or it points behind.
Vec2 foveation_centre(const StereoEye& eye, const std::optional<Vec3>& gaze);

// The rate of each tile of `tile` x `tile` pixels of an image of width x height, as gpu::kShadingRate* values, row by
// row from the top: ceil(width / tile) x ceil(height / tile) of them. `centres` in pixels: one for one eye's picture, two
// for the two halves of a picture of both eyes (left half first). `level` 1 (low), 2 (medium) or 3 (high); 0 is every
// pixel. `maxSide` 4 lets the outer ring shade 4x4 blocks, 2 keeps it at 2x2.
void foveation_rates(int level, int width, int height, int tile, int maxSide, std::span<const Vec2> centres,
                     std::vector<std::uint8_t>& out);

}  // namespace fa::render
