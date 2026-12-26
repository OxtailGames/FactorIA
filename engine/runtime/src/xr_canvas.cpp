#include "xr_canvas.h"

#include <cmath>
#include <optional>

#include "fa/physics/physics.h"
#include "fa/platform/input.h"
#include "fa/scene/world_canvas.h"
#include "fa/scene/xr_interaction.h"
#include "fa/scene/xr_origin.h"
#include "xr_play.h"

namespace fa {

namespace {

constexpr float kPressAt = 0.6f, kReleaseAt = 0.4f;  // of the trigger or the pinch: a value that trembles stays
constexpr float kStickDeadZone = 0.25f;
constexpr float kScrollNotches = 8.0f;  // wheel notches a second with the stick pushed all the way
constexpr float kNoCanvas = 1.0e9f;

// A ray of tracking space in the world, stopped by the first solid thing that is not the player.
std::optional<UiCanvasRay> world_ray(World& world, Physics& physics, const Mat4& space, const xr::Pose& pose,
                                     Entity own) {
    UiCanvasRay ray;
    ray.origin = space.transform_point(pose.position);
    const Vec3 ahead = space.transform_dir(pose.orientation.rotate({0, 0, -1}));
    if (!(length(ahead) > 0.0f)) return std::nullopt;
    ray.direction = normalize(ahead);
    RaycastOptions options;
    options.ignore = own;
    if (const auto hit = physics.raycast3d(world, ray.origin, ray.direction, 1000.0f, options))
        ray.blockedAt = hit->distance;
    return ray;
}

// A hand that has something in it neither points nor pokes.
bool holding(const World& world, int side) {
    const Entity grabber = xr_grabber_of(world, side);
    if (grabber == kNullEntity) return false;
    return world.get<XRGrabber>(grabber)->held != kNullEntity;
}

}  // namespace

std::vector<UiCanvasPointer> xr_canvas_pointers(World& world, const Input& input, Physics& physics, const UiSystem& ui,
                                                float dt) {
    std::vector<UiCanvasPointer> out;
    const xr::Tracking& tracking = input.xr_tracking();
    if (tracking.state == xr::SessionState::Off || !world.any<WorldCanvas>()) return out;
    const Mat4 space = xr_world_from_tracking(world, tracking);
    const Entity own = xr_active_origin(world);
    const bool gazeWasDown = ui.canvas_pressed("gaze") != kNullEntity;
    bool bareHand = false, gazePinch = false;
    for (int side = 0; side < 2; ++side) {
        const xr::HandState& state = tracking.hands[static_cast<std::size_t>(side)];
        if (state.source == xr::HandSource::None || holding(world, side)) continue;
        const XrTrack track = side == 0 ? XrTrack::LeftHand : XrTrack::RightHand;
        UiCanvasPointer pointer;
        pointer.name = side == 0 ? "left" : "right";
        xr::Pose aim, tip;
        // A hand whose system says when it pinches has no ray before it does: nothing hovers from a distance.
        const bool noRay = (state.pinch & xr::kPinchSystem) != 0 && (state.pinch & xr::kPinchRay) == 0;
        if (!noRay && xr_tracked_pose(tracking, track, XrPoint::Aim, aim))
            pointer.ray = world_ray(world, physics, space, aim, own);
        if (xr_tracked_pose(tracking, track, XrPoint::Poke, tip)) pointer.tip = space.transform_point(tip.position);
        const float pull = state.controls.trigger;
        pointer.down = pull >= (ui.canvas_pressed(pointer.name) != kNullEntity ? kReleaseAt : kPressAt);
        if (state.source == xr::HandSource::Controller) {
            const float tilt = state.controls.stick.y;
            if (std::fabs(tilt) > kStickDeadZone) pointer.scroll = tilt * kScrollNotches * dt;
        } else {
            bareHand = true;
            // A pinch of a hand whose own ray is on no canvas presses what the eyes look at.
            const bool onCanvas = pointer.ray && canvas_ray_limit(world, pointer.ray->origin, pointer.ray->direction,
                                                                  kNoCanvas) < kNoCanvas;
            if (!onCanvas && pull >= (gazeWasDown ? kReleaseAt : kPressAt)) gazePinch = true;
        }
        out.push_back(std::move(pointer));
    }
    if (bareHand && tracking.gaze.positionValid && tracking.gaze.orientationValid) {
        UiCanvasPointer eyes;
        eyes.name = "gaze";
        eyes.ray = world_ray(world, physics, space, tracking.gaze, own);
        eyes.down = gazePinch;
        out.push_back(std::move(eyes));
    }
    return out;
}

}  // namespace fa
