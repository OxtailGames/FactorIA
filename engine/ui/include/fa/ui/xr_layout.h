#pragma once

// What a headset player would not read, hit or see of a scene's interface (docs/UI_WORLD.md, "Layout checks").
// ui.check_layout and project.validate report it.

#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/scene/world.h"

namespace fa {

struct XrUiFinding {
    std::string kind;    // "xrTextSize", "xrTargetSize", "xrDistance", "xrOutOfView" or "xrHud"
    std::string entity;  // id
    float value = 0.0f;  // what was measured, rounded: degrees, centimetres or metres, as `message` says
    std::string message, fix;
};

// The rules of thumb. A headset shows about 20 pixels per degree, so text one degree tall is 20 of its pixels; a finger
// tip is nearly 2 cm wide; a pointing hand shakes by about half a degree.
inline constexpr float kXrMinTextDegrees = 1.0f;
inline constexpr float kXrMinPokeCentimetres = 2.0f;
inline constexpr float kXrMinRayDegrees = 1.5f;
inline constexpr float kXrReachMetres = 0.7f;     // nearer than this a finger pokes, further a ray points
inline constexpr float kXrNearestMetres = 0.35f;  // nearer than this the eyes do not focus comfortably

// Nothing without an XROrigin in the scene. The world must be laid out (UiSystem::layout) with the same `design`, the
// screen's size in design pixels.
std::vector<XrUiFinding> xr_ui_findings(const World& world, Vec2 design);

}  // namespace fa
