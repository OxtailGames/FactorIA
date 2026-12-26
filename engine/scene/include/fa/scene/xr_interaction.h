// The interaction kit (docs/XR_INTERACTION.md): grabbing, sockets, mechanisms and moving around, in a headset or in a
// flat game. Plain data; the engine works it in the fixed step (engine/runtime, xr_interaction.h). Everything that a
// snapshot, a rewind or a save must bring back is in the fields: entity references and offsets, never pointers.
#pragma once

#include <cstdint>
#include <string>

#include "fa/core/typed_array.h"
#include "fa/scene/xr_origin.h"

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"

namespace fa {

enum class XrGrabHand : std::int32_t { Auto, Left, Right, None };
enum class XrPointer : std::int32_t { Auto, Aim, Mouse, Forward };
enum class XrFarGrab : std::int32_t { Pull, Hold };

struct XRGrabber {
    bool enabled = true;
    XrGrabHand hand = XrGrabHand::Auto;
    std::string action;
    XrPointer pointer = XrPointer::Auto;
    bool toggle = false;
    float radius = 0.12f;
    float distance = 3.0f;
    float angle = 6.0f;
    XrFarGrab farGrab = XrFarGrab::Pull;
    float strength = 800.0f;
    float torque = 60.0f;
    float throwScale = 1.0f;
    float breakDistance = 0.8f;
    float haptics = 0.3f;
    // What it holds: a reference and the object's place in the hand's frame.
    Entity held = kNullEntity;
    Vec3 heldPosition{0, 0, 0};
    Vec3 heldRotation{0, 0, 0};
    ArrayF32 memory;  // the engine's working numbers for the hold (two hands, the throw, the button's edge)
    Entity released = kNullEntity;  // just let go and still inside the holder's body: they pass until they part
    // Requests of scripts, taken at the next step.
    Entity give = kNullEntity;
    bool drop = false;
    // This step.
    Entity hovered = kNullEntity;
};

enum class XrGrabMode : std::int32_t { Auto, Physics, Kinematic, Climb };
enum class XrSecondHand : std::int32_t { HandOver, Steer, Scale, None };

struct XRGrabbable {
    bool enabled = true;
    XrGrabMode mode = XrGrabMode::Auto;
    bool nearGrab = true;
    bool farGrab = true;
    bool attach = false;
    Vec3 attachPosition{0, 0, 0};
    Vec3 attachRotation{0, 0, 0};
    bool leftAttach = false;
    Vec3 leftAttachPosition{0, 0, 0};
    Vec3 leftAttachRotation{0, 0, 0};
    XrSecondHand secondHand = XrSecondHand::HandOver;
    float minScale = 0.25f;
    float maxScale = 4.0f;
    float throwScale = 1.0f;
    bool highlight = true;
    float originalScale = 0.0f;  // the engine's: Transform.scale.x before two hands first scaled it (0 = never)
};

struct XRSocket {
    bool enabled = true;
    float radius = 0.1f;
    Json tags = Json::array();
    std::int32_t layer = -1;
    Entity only = kNullEntity;
    float snapTime = 0.15f;
    bool locked = false;
    Entity preview = kNullEntity;
    Entity holds = kNullEntity;
    float progress = 0.0f;  // 0..1: how far the snap is
    Vec3 fromPosition{0, 0, 0};
    Vec3 fromRotation{0, 0, 0};
    Entity captured = kNullEntity;  // the thing `from*` were taken from; another one in `holds` was written
    Entity released =
        kNullEntity;      // just taken out and still inside what carries the socket: they pass until they part
    float away = 0.0f;    // seconds what another machine places has been shown elsewhere (a session)
    Vec3 wasAt{0, 0, 0};  // where the socket was a step ago, and the metres it has gone lately (the older, the less)
    float went = 0.0f;
};

enum class XrMechanismKind : std::int32_t { Lever, Wheel, Slider, Door, Button, Dial };

struct XRMechanism {
    bool enabled = true;
    XrMechanismKind kind = XrMechanismKind::Lever;
    float value = -1.0f;  // -1 before the first step = where the joint is
    std::int32_t steps = 0;
    bool returns = false;
    float rest = 0.0f;
    float friction = 5.0f;
    float strength = 50.0f;
    float speed = 3.0f;
    float pressAt = 0.7f;
    float releaseAt = 0.3f;
    float tick = 0.1f;
    float haptics = 0.2f;
    std::int32_t step = 0;
    bool pressed = false;
    // The engine's: the value it last wrote (a different `value` was written by someone else) and where it drives to.
    float shown = -1000.0f;
    float target = 0.0f;
    bool driving = false;
    bool motorOn = false;  // the engine drives the joint's motor, which it stops when the mechanism is switched off
};

enum class XrMove : std::int32_t { None, Smooth };
enum class XrMoveDirection : std::int32_t { Head, Hand };
enum class XrTurn : std::int32_t { None, Snap, Smooth };
enum class XrWall : std::int32_t { Push, Fade };

struct XRLocomotion {
    bool enabled = true;
    XrMove move = XrMove::None;
    XrMoveDirection direction = XrMoveDirection::Head;
    XrSide moveHand = XrSide::Left;
    float speed = 2.0f;
    bool teleport = true;
    XrSide teleportHand = XrSide::Right;
    float arcSpeed = 7.0f;
    float maxSlope = 30.0f;
    std::int32_t teleportMask = -1;
    Json teleportTags = Json::array();
    bool navMesh = false;
    float fade = 0.2f;
    Entity marker = kNullEntity;
    XrTurn turn = XrTurn::Snap;
    XrSide turnHand = XrSide::Right;
    float snapAngle = 45.0f;
    float turnSpeed = 90.0f;
    XrWall wall = XrWall::Push;
    bool climb = true;
    float vignette = 0.6f;
    // Requests of scripts, taken at the next step.
    bool teleportRequest = false;
    Vec3 teleportTo{0, 0, 0};
    float teleportYaw = 0.0f;
    bool teleportTurn = false;
    float turnBy = 0.0f;
    Vec3 moveBy{0, 0, 0};
    bool recentre = false;
    // The engine's.
    bool aiming = false;
    bool aimValid = false;
    Vec3 aimPoint{0, 0, 0};
    float aimYaw = 0.0f;
    bool turnLatched = false;
    float fallSpeed = 0.0f;
    bool blocked = false;  // the head is past a wall the body could not follow through
    float vignetteNow = 0.0f;
    Entity darkened = kNullEntity;  // the camera faded to black while blocked
    Entity climbing = kNullEntity;  // the grabber that climbs now
    bool navWarned = false;
};

// Where XRGrabber.memory keeps the world point the hand asked for last (3 floats): the floating origin moves it.
inline constexpr std::size_t kXrGrabberWorldPoint = 6;

// The headset hand of a grabber (0 left, 1 right): said, or the one of the XRHand or XRTracked on it or above it; -1 none.
int xr_grabber_side(const World& world, Entity entity, const XRGrabber& grabber);
// The first active and enabled grabber of a hand, or kNullEntity.
Entity xr_grabber_of(const World& world, int side);
// The XRLocomotion that moves the player: the active XROrigin's, else the first one; kNullEntity without.
Entity xr_mover(const World& world);

// Adds XRGrabber, XRGrabbable, XRSocket, XRMechanism and XRLocomotion to the registry.
void register_xr_interaction_components(TypeRegistry& registry);

}  // namespace fa
