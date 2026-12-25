// Where the editor's viewport, or a screenshot asked "from there", looks from instead of the game's camera. It is a value the
// renderer is given (Renderer::set_view, Renderer::begin_capture_view), never a component: nothing in the World changes, nothing
// is saved, and every question the game asks of its cameras (scripts, Interactable, parallax layers, the pointer over world-space
// UI) keeps the answer the game's own camera gives.
#pragma once

#include <cstdint>

#include "fa/core/math.h"

namespace fa {

struct ViewCamera {
    DVec3 position{};      // scene coordinates (World::to_absolute): a floating-origin rebase does not move the view
    Quat rotation{};       // the camera looks down its -Z with +Y up
    bool orthographic = true;
    float fov = 60.0f;          // perspective: vertical degrees
    float halfHeight = 360.0f;  // orthographic: half of the visible height, in world units
    float nearPlane = 0.1f;     // perspective
    float farPlane = 1000.0f;   // perspective: the far plane; orthographic: drawn from -farPlane to +farPlane around position
    bool hud = true;            // the screen-space items (the HUD) are drawn flat over the picture
    std::uint32_t cut = 0;      // a new number restarts what is kept from frame to frame: a jump, not a movement
};

}  // namespace fa
