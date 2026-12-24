// The `FollowCamera` component: a camera that follows any entity in 3D (a character, a car, a boat, a plane). Data and
// reflection; the system that moves it is fa/runtime/follow_camera_system.h. docs/VEHICLES_CAMERA.md.
#pragma once

#include <cstdint>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"

namespace fa {

enum class FollowMode : std::int32_t { Chase, Orbit, Fixed };

// See the doc strings in follow_camera.cpp (they are the documentation AIs read).
struct FollowCamera {
    Entity target;
    FollowMode mode = FollowMode::Chase;
    Vec3 offset{0.0f, 2.2f, 6.0f};  // right, up, back
    Vec3 lookOffset{0.0f, 1.0f, 0.0f};
    float smoothing = 0.15f;
    float turnSmoothing = 0.3f;
    float heightSmoothing = 0.1f;
    float lookAhead = 0.15f;
    float maxLookAhead = 3.0f;
    float speedFov = 0.0f;
    float speedFovAt = 40.0f;
    bool followPitch = false;
    float velocityHeading = 0.0f;
    float yaw = 0.0f;
    float pitch = 0.0f;
    Json inputActions = Json::object();
    float orbitSpeed = 120.0f;
    bool avoidObstacles = true;
    float radius = 0.25f;
    std::int32_t collisionMask = -1;
    float returnSmoothing = 0.4f;
    // State (everything the next step depends on)
    bool started = false;
    Entity followed;  // what it was following at the step before
    Vec3 arm;         // how far the followed point trails the target
    Vec3 armSpeed;    // ... and how fast it moves against it
    Vec3 angles;      // heading (deg), pitch (deg), distance kept by the obstacle test (m)
    Vec3 angleSpeed;
    Vec3 lead;  // the smoothed look-ahead
    Vec3 leadSpeed;
    Vec3 lastTarget;       // the target's position at the step before
    Vec3 velocity;         // the target's velocity
    float baseFov = 0.0f;  // the camera's own fov, 0 = not read yet
};

void register_follow_camera_components(TypeRegistry& registry);

}  // namespace fa
