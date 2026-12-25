#include "foveation.h"

#include "gpu/types.h"

#include <algorithm>
#include <cmath>

namespace fa::render {

namespace {

// The rings of each level: full rate inside `full`, then 2x1, 2x2 up to `half`, and the coarsest beyond. Distances are in
// halves of the image's height from where the eye looks.
struct Rings {
    float full, wide, half;
};
constexpr Rings kRings[3] = {{0.70f, 1.00f, 1e9f},    // low: nothing coarser than 2x2
                             {0.55f, 0.80f, 1.15f},   // medium
                             {0.40f, 0.40f, 0.85f}};  // high: no 2x1 step

std::uint8_t rate_at(const Rings& r, float d, int maxSide) {
    if (d < r.full) return gpu::kShadingRate1x1;
    if (d < r.wide) return gpu::kShadingRate2x1;
    if (d < r.half || maxSide < 4) return gpu::kShadingRate2x2;
    return gpu::kShadingRate4x4;
}

}  // namespace

Vec2 foveation_centre(const StereoEye& eye, const std::optional<Vec3>& gaze) {
    const float left = std::tan(eye.left), right = std::tan(eye.right), up = std::tan(eye.up),
                down = std::tan(eye.down);
    const float width = right - left, height = up - down;
    if (!(width > 0.0f) || !(height > 0.0f)) return Vec2{0.5f, 0.5f};
    float x = 0.0f, y = 0.0f;  // the tangents of the direction looked at, in the eye's own axes
    if (gaze) {
        const Vec3 d = eye.turn.conjugate().rotate(*gaze);
        if (d.z < -0.05f) {
            x = d.x / -d.z;
            y = d.y / -d.z;
        }
    }
    return Vec2{std::clamp((x - left) / width, 0.0f, 1.0f), std::clamp((up - y) / height, 0.0f, 1.0f)};
}

void foveation_rates(int level, int width, int height, int tile, int maxSide, std::span<const Vec2> centres,
                     std::vector<std::uint8_t>& out) {
    out.clear();
    if (width <= 0 || height <= 0 || tile <= 0 || centres.empty()) return;
    const int across = (width + tile - 1) / tile, down = (height + tile - 1) / tile;
    out.assign(std::size_t(across) * std::size_t(down), gpu::kShadingRate1x1);
    if (level <= 0) return;
    const Rings& rings = kRings[std::min(level, 3) - 1];
    const bool both = centres.size() > 1;
    const float halfHeight = 0.5f * float(height);
    for (int row = 0; row < down; ++row) {
        const float y = (float(row) + 0.5f) * float(tile);
        for (int column = 0; column < across; ++column) {
            const float x = (float(column) + 0.5f) * float(tile);
            const Vec2 c = centres[both && x >= 0.5f * float(width) ? 1 : 0];
            const float dx = x - c.x, dy = y - c.y;
            const float d = std::sqrt(dx * dx + dy * dy) / halfHeight;
            out[std::size_t(row) * std::size_t(across) + std::size_t(column)] = rate_at(rings, d, maxSide);
        }
    }
}

}  // namespace fa::render
