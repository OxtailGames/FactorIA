// Tracked vehicles: the `Tracks` component, on the entity with the Vehicle. The Wheel children of each side turn as one
// under a track, and the vehicle steers by the difference of the two speeds (engine/runtime/src/vehicle_tracks.cpp).
// Data and the pure formulas, in fa::det maths. docs/VEHICLES.md, "Tracked vehicles".
#pragma once

#include <cstdint>
#include <span>
#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/math.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"
#include "fa/scene/vehicle.h"  // VehicleSceneProblem
#include "fa/scene/world.h"

namespace fa {

// How a tracked vehicle steers: by turning one side faster than the other, or by braking the inner side.
enum class TrackSteering : std::int32_t { Difference, Brake };

// See the doc strings in tracks.cpp (they are the documentation AIs read).
struct Tracks {
    TrackSteering steering = TrackSteering::Difference;
    float turnRate = 45.0f;
    float steerTorque = 0.0f;
    float lateralGrip = 1.0f;
    float turnGrip = 0.5f;
    bool hold = true;
    bool draw = true;
    float width = 0.0f;
    float linkLength = 0.2f;
    float thickness = 0.05f;
    Color color{0.13f, 0.13f, 0.14f, 1.0f};
    std::string texture;
    std::string linkMesh;
};

// The yaw rate (rad/s, positive to the right) that `steer` (-1..1) asks for at `speed` m/s: turnRate degrees a second at
// full lock, less when it goes so fast that the turn would pull more than 5 m/s^2 sideways.
float track_yaw_rate(float steer, float turnRate, float speed);
// How much faster (rad/s) the left wheels of `radius` turn than the right ones, `width` m apart, to yaw at `yawRate`.
float track_wheel_difference(float yawRate, float width, float radius);
// What multiplies the tyre's side friction: lateralGrip going straight, lateralGrip * turnGrip at full steer.
float track_side_grip(float lateralGrip, float turnGrip, float steer);

// A wheel under a track, seen from the side: how far ahead, how high, and its radius (m).
struct TrackWheel {
    float along = 0.0f, up = 0.0f, radius = 0.0f;
};
// The closed line the middle of a track of `thickness` runs on, as (along, up) points in the way it moves when the vehicle
// drives forwards: along the top to the front, round the front wheel, back under every wheel and up round the rear one.
// `wheels` from the rearmost to the frontmost; empty without wheels.
std::vector<Vec2> track_outline(std::span<const TrackWheel> wheels, float thickness);
float track_length(std::span<const Vec2> outline);
struct TrackPoint {
    Vec2 at, direction{1.0f, 0.0f};  // direction: unit, the way the track moves there
};
// The point `distance` m round the closed outline (any distance: it wraps).
TrackPoint track_point(std::span<const Vec2> outline, float distance);

// Appends what is wrong with the Tracks of a scene; vehicle_scene_problems calls it.
void track_scene_problems(std::vector<VehicleSceneProblem>& out, const World& world);

// Registers Tracks (Feature::Physics3D) when the profile has it.
void register_track_components(TypeRegistry& r, FeatureSet fs);

}  // namespace fa
