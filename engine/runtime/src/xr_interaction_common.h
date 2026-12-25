// Private helpers of the interaction kit (fa/runtime/xr_interaction.h).
#pragma once

#include <cmath>
#include <utility>
#include <vector>

#include "fa/runtime/xr_interaction.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "fa/scene/xr_interaction.h"

namespace fa::xrkit {

// XRGrabber.memory: the working numbers of a hold (empty = nothing; one number = only the control's edge).
namespace memory {
inline constexpr std::size_t kWasDown = 0;      // the grab control was held the step before
inline constexpr std::size_t kFlags = 1;        // kArrived, kSecond, kAsking, kFresh, kRegrip, kFar
inline constexpr std::size_t kDistance = 2;     // between the hands when the second one came
inline constexpr std::size_t kScale = 3;        // the thing's scale then; on a mechanism, the hand's value before
inline constexpr std::size_t kJointOffset = 4;  // a mechanism: its value minus the hand's
inline constexpr std::size_t kHasPrevious = 5, kPreviousAt = kXrGrabberWorldPoint,
                             kPreviousTurn = 9;  // the pose asked for before
inline constexpr std::size_t kCount = 13;        // samples gathered; climbing, the steps held
inline constexpr std::size_t kSamples = 14, kSampleCount = 8, kSize = kSamples + kSampleCount * 6;
inline constexpr int kArrived = 1, kSecond = 2, kAsking = 4, kFresh = 8, kRegrip = 16, kFar = 32;
}  // namespace memory

// A number of XRGrabber.memory as it may be used: a save can carry anything.
inline float memory_value(const XRGrabber& g, std::size_t i) {
    const float v = i < g.memory.size() ? g.memory[i] : 0.0f;
    return std::isfinite(v) ? v : 0.0f;
}
inline int grabber_flags(const XRGrabber& g) {
    return static_cast<int>(clamp(memory_value(g, memory::kFlags), 0.0f, 63.0f));
}
// The grabber has `thing` in its hand: not merely asked for it.
inline bool holds(const XRGrabber& g, Entity thing) {
    return g.held == thing && thing != kNullEntity && (grabber_flags(g) & memory::kAsking) == 0;
}

// What one grabber's hand says this step, in the world.
struct Hand {
    bool present = false;  // there is a pose
    int side = -1;         // 0 left, 1 right; -1 = no headset hand (nothing buzzes)
    Vec3 position{};       // where it holds
    Quat rotation{};
    Vec3 rayOrigin{}, rayDirection{0, 0, -1};
    Vec3 poke{};                 // the finger tip
    Vec3 velocity{}, angular{};  // m/s, rad/s
    bool velocityValid = false;
    bool down = false;  // the grab control is held
    bool far = true;    // it has a ray: false for a hand that points at nothing until it pinches (visionOS)
};

struct Frame {
    XrInteractionContext& ctx;
    std::vector<std::pair<Entity, Entity>> ignored;  // pairs that pass through each other this step
    std::vector<std::pair<Entity, Hand>> hands;      // every grabber and its hand, in entity order
    Vec3 carried{};                                  // m/s the player is moved at, which a throw keeps
};

Quat world_rotation(const World& world, Entity e);
Vec3 world_scale(const World& world, Entity e);
// The same rotation up to the noise of floats (a quaternion and its negative are one).
bool same_turn(Quat a, Quat b);
// What the holder's own collisions belong to: the nearest capsule above, else the XROrigin, else `e`.
Entity body_of(const World& world, Entity e);
void set_world_rotation(World& world, Entity e, Quat rotation);
// Writes the pose only when it changes, so a thing held still is not an edit every step.
void set_world_pose(World& world, Entity e, Vec3 position, Quat rotation);
// The centre of its collider (else its origin), and the distance from `point` to the shape (0 inside).
Vec3 centre_of(const World& world, Entity e);
float distance_to(const World& world, Entity e, Vec3 point);
float radius_of(const World& world, Entity e);
// How far a finger at `point` has pushed past the near face of the shape along `axis`, the shape moved back by
// `travelled` along it; below 0 = not there or beside it.
float finger_depth(const World& world, Entity e, Vec3 axis, float travelled, Vec3 point);
bool is_below(const World& world, Entity e, Entity ancestor);
// Whether `thing` is still inside the shape of `body` (a capsule, or the ball around its collider).
bool overlaps(const World& world, Entity body, Entity thing);

// A behaviour callback on `self` and the game event "xr.<name>" for game.on.
void notify(World& world, const char* method, const char* name, Entity self, Entity other, Json value = Json());
void buzz(Input& input, int side, float amplitude, float seconds);

// Where the headset's hand (0 left, 1 right) aims, in the world; false without a pose.
bool hand_ray(const Frame& frame, int side, Vec3& origin, Vec3& direction);

// The stages of the step.
void read_hands(Frame& frame);
void step_locomotion(Frame& frame);
void step_grab(Frame& frame);
void step_sockets(Frame& frame);
void step_mechanisms(Frame& frame);

// The grabber that holds `thing` (the first one, not a second hand), leaving `except` out, or null.
Entity holder_of(const World& world, Entity thing, Entity except = kNullEntity);
// A locked socket keeps `thing`: no hand can have it.
bool kept_by_socket(const World& world, Entity thing);
// Takes `thing` out of the socket that has it; false when a locked one keeps it.
bool take_from_socket(World& world, Entity thing);

inline float round_to(float v, float unit) {
    return static_cast<float>(std::round(static_cast<double>(v) / unit) * unit);
}
inline Vec3 capped(Vec3 v, float limit) {
    const float l = length(v);
    return l > limit && l > 0.0f ? v * (limit / l) : v;
}

}  // namespace fa::xrkit
