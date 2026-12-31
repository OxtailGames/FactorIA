// Reflection of the interaction kit's components: the doc strings are what editors and AIs read.
#include "fa/scene/xr_interaction.h"

#include "fa/scene/components.h"
#include "fa/scene/networked.h"
#include "fa/scene/world.h"

namespace fa {

void register_xr_interaction_components(TypeRegistry& r) {
    r.add<XRGrabber>(
         "XRGrabber",
         "Lets this entity grab XRGrabbable and XRMechanism things: on a hand of the headset (an XRTracked or XRHand "
         "child of the XROrigin) or, in a flat game, on a camera or player with a mouse or forward ray. "
         "docs/XR_INTERACTION.md.",
         "XR")
        .field("enabled", &XRGrabber::enabled, "False = it grabs nothing and lets go of what it holds.")
        .enum_field("hand", &XRGrabber::hand, {"auto", "left", "right", "none"},
                    "The headset hand that drives it. auto = the hand of the XRTracked or XRHand on this entity or "
                    "above it; none = no headset hand (the entity's own pose and `action` or the left mouse button).")
        .field("action", &XRGrabber::action,
               "Input action that grabs (input.actions). Empty = the controller's grip button, or a pinch or fist of a "
               "bare hand; without a headset hand, the left mouse button.")
        .enum_field("pointer", &XRGrabber::pointer, {"auto", "aim", "mouse", "forward"},
                    "Where the far ray goes: the hand's aim, the mouse through the camera, or this entity's forward "
                    "(-Z). auto = aim with a headset hand, else mouse.")
        .field("toggle", &XRGrabber::toggle,
               "True = one press takes and the next lets go (nothing has to be held down). False = holds while down.")
        .field("radius", &XRGrabber::radius, "Reach of a near grab around the hand, metres.")
        .range(0, 5)
        .field("distance", &XRGrabber::distance, "Length of the far ray, metres. 0 = near grabs only.")
        .range(0, 1000)
        .field("angle", &XRGrabber::angle, "Half angle of the far ray's cone, degrees: how exactly one must point.")
        .range(0, 45)
        .enum_field("farGrab", &XRGrabber::farGrab, {"pull", "hold"},
                    "What a far grab does: pull the thing to the hand, or hold it where it is and move it from there.")
        .field(
            "strength", &XRGrabber::strength,
            "Force of the hand on a body it holds, newtons (never more than 8 g of acceleration): a heavy body lags, "
            "one too heavy is not lifted and barely changes its motion when thrown.")
        .range(0, 100000)
        .field("torque", &XRGrabber::torque, "Torque of the hand on a body it holds, newton metres.")
        .range(0, 100000)
        .field("throwScale", &XRGrabber::throwScale, "Speed of a throw, times the hand's speed. 0 = drops.")
        .range(0, 10)
        .field("breakDistance", &XRGrabber::breakDistance,
               "A held body that stays this far from where it should be (stuck behind a wall) is let go, metres. 0 = "
               "never.")
        .range(0, 100)
        .field("haptics", &XRGrabber::haptics, "Strength of the buzz on grab and hover (0 = none).")
        .range(0, 1)
        .field("held", &XRGrabber::held, "The thing it holds now (empty = nothing). Set `give` or `drop` to change it.")
        .read_only()
        .field("heldPosition", &XRGrabber::heldPosition, "Where the held thing is in the hand's frame, metres.")
        .read_only()
        .field("heldRotation", &XRGrabber::heldRotation, "How the held thing is turned in the hand's frame, degrees.")
        .read_only()
        .field("memory", &XRGrabber::memory, "Working numbers of the hold, kept for snapshots and saves.")
        .read_only()
        .field("released", &XRGrabber::released,
               "A thing just let go that still overlaps the player's body: the two pass through each other until "
               "they part.")
        .read_only()
        .field("give", &XRGrabber::give, "Write an entity here to put it in this grabber at the next step.")
        .field("drop", &XRGrabber::drop, "Write true to let go at the next step (no throw).")
        .field("hovered", &XRGrabber::hovered, "What a grab now would take.")
        .runtime_only()
        .read_only();

    r.add<XRGrabbable>(
         "XRGrabbable",
         "A thing that XRGrabber hands can take. With a dynamic RigidBody3D it is pulled by a limited force, stops at "
         "walls and is thrown on release; without one it follows the hand exactly. docs/XR_INTERACTION.md.",
         "XR")
        .field("enabled", &XRGrabbable::enabled, "False = it cannot be taken.")
        .enum_field(
            "mode", &XRGrabbable::mode, {"auto", "physics", "kinematic", "climb"},
            "auto = physics with a dynamic body, else kinematic. climb = it does not move: holding it moves the "
            "player (a hold on a wall, a ladder rung).")
        .field("nearGrab", &XRGrabbable::nearGrab, "Can be taken by hand (within the grabber's radius).")
        .field("farGrab", &XRGrabbable::farGrab, "Can be taken with the far ray.")
        .field("attach", &XRGrabbable::attach,
               "True = it sits in the hand at the attach point below (a tool, a weapon); false = as it was taken.")
        .field("attachPosition", &XRGrabbable::attachPosition,
               "The point of this thing that goes to the hand, in its own space (right hand, and the left one unless "
               "leftAttach).")
        .field("attachRotation", &XRGrabbable::attachRotation,
               "How the hand is turned at that point, in this thing's space, degrees.")
        .field("leftAttach", &XRGrabbable::leftAttach,
               "True = the left hand uses the two fields below; false = the right hand's, mirrored in X.")
        .field("leftAttachPosition", &XRGrabbable::leftAttachPosition, "attachPosition for the left hand.")
        .field("leftAttachRotation", &XRGrabbable::leftAttachRotation, "attachRotation for the left hand.")
        .enum_field("secondHand", &XRGrabbable::secondHand, {"handOver", "steer", "scale", "none"},
                    "What a second hand does: takes it over, steers it (rifle, bat, wheel: the first hand holds, the "
                    "line between the hands turns it), scales it by the distance of the hands, or nothing.")
        .field("minScale", &XRGrabbable::minScale,
               "Smallest scale two hands can give, times the scale it had before they first scaled it.")
        .range(0.01f, 1000)
        .field("maxScale", &XRGrabbable::maxScale,
               "Largest scale two hands can give, times the scale it had before they first scaled it.")
        .range(0.01f, 1000)
        .field("throwScale", &XRGrabbable::throwScale, "Speed of a throw of this thing, times the grabber's.")
        .range(0, 10)
        .field("highlight", &XRGrabbable::highlight, "Draw it lighter while a hand could take it.")
        .field("originalScale", &XRGrabbable::originalScale,
               "Transform.scale.x before two hands first scaled it, which minScale and maxScale are times (0 = never).")
        .read_only();

    r.add<XRSocket>(
         "XRSocket",
         "A place that takes a thing: a holster, a slot, a lock for a key. An XRGrabbable that is let go (or flies) "
         "into it and matches is moved into place and stays until a hand takes it. docs/XR_INTERACTION.md.",
         "XR")
        .field("enabled", &XRSocket::enabled, "False = takes nothing and lets go of what it has.")
        .field("radius", &XRSocket::radius, "How close the thing's origin has to come, metres.")
        .range(0, 100)
        .field("tags", &XRSocket::tags,
               "Takes only things with one of these tags, e.g. [\"ammo\"]. [] = any; not a list = none.")
        .elements("string")
        .field("layer", &XRSocket::layer, "Takes only things whose Collider3D.layer is this number. -1 = any.")
        .range(-1, 31)
        .field("only", &XRSocket::only, "Takes only this thing (the one key of this lock). Empty = any.")
        .field("snapTime", &XRSocket::snapTime, "Seconds it takes to move the thing into place.")
        .range(0, 10)
        .field("locked", &XRSocket::locked, "True = what is in it cannot be taken out.")
        .field("preview", &XRSocket::preview,
               "Entity switched on while a hand holds a thing that would go in (a ghost of it), else off.")
        .field("holds", &XRSocket::holds, "The thing in it now; saved with the scene and save games.")
        .field("progress", &XRSocket::progress, "0..1: how far the thing has moved into place.")
        .read_only()
        .field("fromPosition", &XRSocket::fromPosition, "Where the thing entered, for the move into place.")
        .read_only()
        .field("fromRotation", &XRSocket::fromRotation, "How it was turned when it entered, degrees.")
        .read_only()
        .field("captured", &XRSocket::captured,
               "The thing fromPosition was taken from: a `holds` written by a script moves in from where it is.")
        .read_only()
        .field("released", &XRSocket::released,
               "A thing just taken out that still overlaps what carries the socket: they pass through each other until "
               "they part.")
        .read_only();

    r.add<XRMechanism>(
         "XRMechanism",
         "A lever, wheel, slider, door, push button or dial that hands move within real limits: put it on a body with "
         "a Joint3D (hinge for lever, wheel, door and dial; slider for slider and button). It gives `value` 0..1 and "
         "`step`, and a script that writes `value` moves it. docs/XR_INTERACTION.md.",
         "XR")
        .field("enabled", &XRMechanism::enabled, "False = hands and `value` do not move it.")
        .enum_field("kind", &XRMechanism::kind, {"lever", "wheel", "slider", "door", "button", "dial"},
                    "What it is. button = pressed by a finger (or a use ray), not grabbed, and springs back; dial = "
                    "settles on a step when let go.")
        .field("value", &XRMechanism::value,
               "0 at the joint's lowerLimit, 1 at its upperLimit (without limits: turns for a hinge, metres for a "
               "slider). Write it to move the mechanism there; -1 before the first step = it starts where the joint "
               "is.")
        .field("steps", &XRMechanism::steps, "Number of positions (2 or more) for `step`; 0 = continuous.")
        .range(0, 10000)
        .field("returns", &XRMechanism::returns, "True = goes back to `rest` when nothing holds it (a button does).")
        .field("rest", &XRMechanism::rest, "The value it returns to.")
        .field("friction", &XRMechanism::friction,
               "Force (N m for a hinge, N for a slider) that keeps it where it was left, so it does not drift or "
               "shake; of a button or with returns, the spring's.")
        .range(0, 100000)
        .field("strength", &XRMechanism::strength, "Force with which a hand or a written value moves it.")
        .range(0, 100000)
        .field("speed", &XRMechanism::speed, "How fast a written value or the spring moves it, value per second.")
        .range(0, 1000)
        .field("pressAt", &XRMechanism::pressAt, "value at which `pressed` becomes true.")
        .range(0, 1)
        .field("releaseAt", &XRMechanism::releaseAt,
               "value at which `pressed` becomes false again (below pressAt; above it, it counts as pressAt).")
        .range(0, 1)
        .field("tick", &XRMechanism::tick, "A buzz in the hand every this much value, when steps is 0 (0 = none).")
        .range(0, 100)
        .field("haptics", &XRMechanism::haptics, "Strength of those buzzes (0 = none).")
        .range(0, 1)
        .field("step", &XRMechanism::step, "The step it is at (0..steps-1).")
        .read_only()
        .field("pressed", &XRMechanism::pressed, "True between pressAt and releaseAt, with hysteresis.")
        .read_only()
        .field("shown", &XRMechanism::shown, "The value the engine last wrote.")
        .read_only()
        .field("target", &XRMechanism::target, "Where a written value drives it.")
        .read_only()
        .field("driving", &XRMechanism::driving, "True while a written value is moving it.")
        .read_only()
        .field("motorOn", &XRMechanism::motorOn, "The engine drives the joint's motor.")
        .read_only();

    r.add<XRLocomotion>(
         "XRLocomotion",
         "Moving the player, on the XROrigin entity: teleport, smooth movement, snap or smooth turn, climbing and the "
         "comfort vignette. With a CharacterController3D on the same entity the player collides: the capsule follows "
         "the head. The defaults are the comfortable ones. docs/XR_INTERACTION.md.",
         "XR")
        .field("enabled", &XRLocomotion::enabled, "False = nothing moves the origin.")
        .enum_field("move", &XRLocomotion::move, {"none", "smooth"},
                    "Smooth movement with the stick of moveHand. none = off (the comfortable choice).")
        .enum_field("direction", &XRLocomotion::direction, {"head", "hand"}, "Forward is where this points.")
        .enum_field("moveHand", &XRLocomotion::moveHand, {"left", "right"}, "Whose stick moves.")
        .field("speed", &XRLocomotion::speed, "Metres per second of smooth movement.")
        .range(0, 100)
        .field("teleport", &XRLocomotion::teleport,
               "Teleport: push the stick of teleportHand forward to aim an arc, let go to move there.")
        .enum_field("teleportHand", &XRLocomotion::teleportHand, {"left", "right"}, "Whose stick teleports.")
        .field("arcSpeed", &XRLocomotion::arcSpeed, "Launch speed of the arc, m/s: how far it reaches.")
        .range(1, 100)
        .field("maxSlope", &XRLocomotion::maxSlope, "Steepest ground one can land on, degrees.")
        .range(0, 90)
        .field("teleportMask", &XRLocomotion::teleportMask,
               "Land only on colliders of these layers (a bit mask, like Collider3D.mask). -1 = any.")
        .field("teleportTags", &XRLocomotion::teleportTags,
               "Land only on entities with one of these tags. [] = any; not a list = nowhere.")
        .elements("string")
        .field("navMesh", &XRLocomotion::navMesh, "Land only where the navigation mesh has a path to.")
        .field("fade", &XRLocomotion::fade, "Seconds of fade from black after a teleport (0 = none).")
        .range(0, 5)
        .field("marker", &XRLocomotion::marker, "Entity shown at the aimed landing place, turned as one will face.")
        .enum_field("turn", &XRLocomotion::turn, {"none", "snap", "smooth"},
                    "Turning about the head with the stick of turnHand: in steps (comfortable) or smoothly.")
        .enum_field("turnHand", &XRLocomotion::turnHand, {"left", "right"}, "Whose stick turns.")
        .field("snapAngle", &XRLocomotion::snapAngle, "Degrees of one snap turn.")
        .range(1, 180)
        .field("turnSpeed", &XRLocomotion::turnSpeed, "Degrees per second of a smooth turn.")
        .range(0, 720)
        .enum_field("wall", &XRLocomotion::wall, {"push", "fade"},
                    "Head leaning into a wall (needs a CharacterController3D): push the player back, or fade to black.")
        .field("climb", &XRLocomotion::climb, "Allows climbing XRGrabbable things of mode climb.")
        .field("vignette", &XRLocomotion::vignette,
               "Strength of the vignette that closes while the stick or a climb moves or turns the player (0 = off).")
        .range(0, 1)
        .field("teleportRequest", &XRLocomotion::teleportRequest, "Write true to teleport to teleportTo now.")
        .field("teleportTo", &XRLocomotion::teleportTo, "Where the player's feet go, world metres.")
        .field("teleportYaw", &XRLocomotion::teleportYaw, "Yaw the player faces after it, degrees (teleportTurn).")
        .field("teleportTurn", &XRLocomotion::teleportTurn, "Also turn the player to teleportYaw.")
        .field("turnBy", &XRLocomotion::turnBy, "Write degrees to turn the player about the head (+ = left).")
        .field("moveBy", &XRLocomotion::moveBy, "Write metres to move the player (with collisions) at the next step.")
        .field("recentre", &XRLocomotion::recentre,
               "Write true: the head comes back over the origin's place, facing the origin's forward.")
        .field("aiming", &XRLocomotion::aiming, "A teleport arc is out.")
        .read_only()
        .field("aimValid", &XRLocomotion::aimValid, "The arc ends where one can land.")
        .read_only()
        .field("aimPoint", &XRLocomotion::aimPoint, "Where the arc ends.")
        .read_only()
        .field("aimYaw", &XRLocomotion::aimYaw, "The yaw one will face.")
        .read_only()
        .field("turnLatched", &XRLocomotion::turnLatched, "A snap turn was made and the stick is still pushed.")
        .read_only()
        .field("fallSpeed", &XRLocomotion::fallSpeed, "Speed of the fall, m/s.")
        .read_only()
        .field("blocked", &XRLocomotion::blocked, "The head is past a wall the body cannot cross.")
        .read_only()
        .field("vignetteNow", &XRLocomotion::vignetteNow, "The vignette drawn now, 0..1.")
        .read_only()
        .field("darkened", &XRLocomotion::darkened, "The camera faded to black while blocked.")
        .read_only()
        .field("climbing", &XRLocomotion::climbing, "The grabber that climbs now.")
        .read_only()
        .field("navWarned", &XRLocomotion::navWarned, "The missing navigation mesh was reported.")
        .runtime_only()
        .read_only();
}

int xr_grabber_side(const World& world, Entity entity, const XRGrabber& grabber) {
    if (grabber.hand == XrGrabHand::Left) return 0;
    if (grabber.hand == XrGrabHand::Right) return 1;
    if (grabber.hand == XrGrabHand::None) return -1;
    for (Entity p = entity; p != kNullEntity; p = world.parent(p)) {
        if (const XRHand* hand = world.get<XRHand>(p)) return static_cast<int>(hand->hand);
        if (const XRTracked* tracked = world.get<XRTracked>(p)) {
            if (tracked->track == XrTrack::LeftHand) return 0;
            if (tracked->track == XrTrack::RightHand) return 1;
        }
    }
    return -1;
}

Entity xr_grabber_of(const World& world, int side) {
    for (const Entity e : world.entities_with<XRGrabber>()) {
        const XRGrabber* g = world.get<XRGrabber>(e);
        if (g->enabled && world.active_in_hierarchy(e) && !network_elsewhere(world, e) &&
            xr_grabber_side(world, e, *g) == side)
            return e;
    }
    return kNullEntity;
}

Entity xr_mover(const World& world) {
    const Entity origin = xr_active_origin(world);
    if (origin != kNullEntity && world.get<XRLocomotion>(origin)) return origin;
    for (const Entity e : world.entities_with<XRLocomotion>())
        if (world.active_in_hierarchy(e) && !network_elsewhere(world, e)) return e;
    return kNullEntity;
}

}  // namespace fa
