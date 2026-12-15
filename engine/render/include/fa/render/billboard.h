// M109: the model matrix of a Billboard (a Sprite drawn as a lit, shadow-casting quad in a 3D scene) for one camera.
//
// The quad mesh (Assets::sprite_quad) spans [0, 1] x [0, 1] at z = 0 facing +Z, so the matrix carries the size, the pivot, the position and the
// turn toward the camera. Pure functions of the entity's matrix and the camera's basis: the same inputs always give the same matrix.
#pragma once

#include <cmath>

#include "fa/core/math.h"
#include "fa/scene/components.h"

namespace fa {

// The camera of a draw as a billboard needs it: where it is and its right and up axes in world space (it looks along -cross(right, up)).
struct BillboardView {
    Vec3 position{0, 0, 0};
    Vec3 right{1, 0, 0};
    Vec3 up{0, 1, 0};
};

// The world size of a Billboard's quad before the entity's scale: Sprite.size, else the region in pixels (the whole texture when the region
// has no size) divided by pixelsPerUnit. A solid sprite (no texture) with no size is passed a 1 x 1 region by the renderer, so it is
// 1 / pixelsPerUnit meters wide (a speck at the default 100): set Sprite.size.
inline Vec2 billboard_base_size(const Vec2& spriteSize, float regionW, float regionH, float pixelsPerUnit) {
    if (spriteSize.x > 0.0f && spriteSize.y > 0.0f) return spriteSize;
    const float ppu = pixelsPerUnit > 0.0f ? pixelsPerUnit : 100.0f;
    return {spriteSize.x > 0.0f ? spriteSize.x : regionW / ppu, spriteSize.y > 0.0f ? spriteSize.y : regionH / ppu};
}

// The axes a billboard of `mode` draws with, as unit vectors: `right` (along the sprite's width), `up` (along its height) and `normal` (the
// side the sprite faces). For none they are the entity's own axes; for spherical the camera's; for cylindrical `up` is the world's +Y and the
// sprite faces the camera's side horizontally. When the camera looks straight along Y the horizontal side is taken from the camera's up
// vector (the direction the sprite was turned to just before), so the sprite never flips at the pole.
struct BillboardAxes {
    Vec3 right{1, 0, 0};
    Vec3 up{0, 1, 0};
    Vec3 normal{0, 0, 1};
};

inline BillboardAxes billboard_axes(BillboardMode mode, const Mat4& entity, const BillboardView& cam) {
    BillboardAxes a;
    auto unit = [](Vec3 v, Vec3 fallback) {
        const float l = length(v);
        return l > 1e-6f && std::isfinite(l) ? v / l : fallback;
    };
    if (mode == BillboardMode::None) {
        a.right = unit({entity.at(0, 0), entity.at(0, 1), entity.at(0, 2)}, {1, 0, 0});
        a.up = unit({entity.at(1, 0), entity.at(1, 1), entity.at(1, 2)}, {0, 1, 0});
        a.normal = unit({entity.at(2, 0), entity.at(2, 1), entity.at(2, 2)}, cross(a.right, a.up));
        return a;
    }
    const Vec3 camRight = unit(cam.right, {1, 0, 0});
    const Vec3 camUp = unit(cam.up, {0, 1, 0});
    const Vec3 back = cross(camRight, camUp);  // from the scene toward the camera
    if (mode == BillboardMode::Spherical) {
        a.right = camRight;
        a.up = camUp;
        a.normal = back;
        return a;
    }
    // Cylindrical: stand on world Y and face the camera's side.
    Vec3 flat{back.x, 0.0f, back.z};
    if (length(flat) < 1e-4f) {
        const float sign =
            back.y > 0.0f ? -1.0f
                          : 1.0f;  // looking down: the camera's up points where the view goes; looking up: the opposite
        flat = {camUp.x * sign, 0.0f, camUp.z * sign};
    }
    a.normal = unit(flat, {0, 0, 1});
    a.up = {0, 1, 0};
    a.right = cross(a.up, a.normal);
    return a;
}

// The model matrix: `size` is the quad's width and height in world units before the entity's scale (the lengths of its first two axes
// multiply it), `pivot` the point of the quad (0,0 = bottom-left, 1,1 = top-right) the entity's position is.
inline Mat4 billboard_model(BillboardMode mode, const Mat4& entity, Vec2 size, Vec2 pivot, const BillboardView& cam) {
    const BillboardAxes ax = billboard_axes(mode, entity, cam);
    const float sx = length(Vec3{entity.at(0, 0), entity.at(0, 1), entity.at(0, 2)});
    const float sy = length(Vec3{entity.at(1, 0), entity.at(1, 1), entity.at(1, 2)});
    const Vec3 w = ax.right * (sx * size.x);
    const Vec3 h = ax.up * (sy * size.y);
    const Vec3 p = entity.translation();
    const Vec3 t = p - w * pivot.x - h * pivot.y;
    Mat4 m;
    m.at(0, 0) = w.x;
    m.at(0, 1) = w.y;
    m.at(0, 2) = w.z;
    m.at(1, 0) = h.x;
    m.at(1, 1) = h.y;
    m.at(1, 2) = h.z;
    m.at(2, 0) = ax.normal.x;
    m.at(2, 1) = ax.normal.y;
    m.at(2, 2) = ax.normal.z;
    m.at(3, 0) = t.x;
    m.at(3, 1) = t.y;
    m.at(3, 2) = t.z;
    return m;
}

}  // namespace fa
