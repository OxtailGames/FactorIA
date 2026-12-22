// 9-slice borders, shared by the UI backgrounds (ui2d.cpp, Panel.slice), Sprite.slice (scene2d.cpp), the mesh of a soft body's
// sprite (bones2d.cpp) and the outline traced from a sprite (softbody.outline_from_sprite).
#pragma once

#include <algorithm>
#include <utility>

#include "fa/core/math.h"

namespace fa {

// Fits the borders `slice` = [left, top, right, bottom] (source pixels) of a source picture srcW x srcH drawn into a
// target of dstW x dstH (any unit; one source pixel = one target unit). The corners keep their size; borders that do not
// fit shrink together, so they never cover more than the picture or the target.
//   border: the four borders in target units, order left, top, right, bottom
//   uvBorder: the same as a fraction of the source picture
inline void nine_slice_fit(const Vec4& slice, float srcW, float srcH, float dstW, float dstH, float border[4],
                           float uvBorder[4]) {
    const float size[2] = {srcW, srcH};
    const float want[4] = {std::max(0.0f, slice.x), std::max(0.0f, slice.y), std::max(0.0f, slice.z),
                           std::max(0.0f, slice.w)};
    for (int axis = 0; axis < 2; ++axis) {  // 0: left + right against the width, 1: top + bottom against the height
        const float a = want[axis], z = want[axis + 2];
        const float sum = a + z, limit = std::min(size[axis], axis == 0 ? dstW : dstH);
        const float k = sum > limit && sum > 0 ? limit / sum : 1.0f;
        border[axis] = a * k;
        border[axis + 2] = z * k;
        uvBorder[axis] = a * k / size[axis];
        uvBorder[axis + 2] = z * k / size[axis];
    }
}

// The same fit along one axis as breakpoints, for a grid of vertices: at[k] is a fraction of the drawn box and uv[k] the
// fraction of the picture shown there, linear in between.
struct NineSliceAxis {
    float at[4];
    float uv[4];
};

struct NineSliceMap {
    NineSliceAxis x;  // from the left
    NineSliceAxis y;  // from the top
};

// A flip mirrors the borders: `uv` is then the fraction before the renderer swaps the texture coordinates.
inline NineSliceMap nine_slice_map(Vec4 slice, float srcW, float srcH, float dstW, float dstH, bool flipX, bool flipY) {
    if (flipX) std::swap(slice.x, slice.z);
    if (flipY) std::swap(slice.y, slice.w);
    float border[4], uvBorder[4];
    nine_slice_fit(slice, srcW, srcH, dstW, dstH, border, uvBorder);
    auto axis = [&](int i, float dst) {
        const float a = dst != 0 ? border[i] / dst : 0.0f, z = dst != 0 ? border[i + 2] / dst : 0.0f;
        return NineSliceAxis{{0, a, 1 - z, 1}, {0, uvBorder[i], 1 - uvBorder[i + 2], 1}};
    };
    return {axis(0, dstW), axis(1, dstH)};
}

// Where in the box the fraction `uv` of the picture is drawn (the inverse of the axis).
inline float nine_slice_at(const NineSliceAxis& a, float uv) {
    const int k = uv < a.uv[1] ? 0 : uv < a.uv[2] ? 1 : 2;
    const float span = a.uv[k + 1] - a.uv[k];
    return span > 0 ? a.at[k] + (a.at[k + 1] - a.at[k]) * (uv - a.uv[k]) / span : a.at[k];
}

}  // namespace fa
