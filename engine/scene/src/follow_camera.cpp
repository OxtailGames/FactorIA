#include "fa/scene/follow_camera.h"

#include "fa/scene/world.h"

namespace fa {

void register_follow_camera_components(TypeRegistry& r) {
    r.add<FollowCamera>(
         "FollowCamera",
         "A 3D camera that follows `target`: put it on the entity that has the Camera (with no parent is simplest). It "
         "keeps `offset` from the target on springs, looks ahead by speed, widens the fov by speed and comes closer "
         "instead of passing through colliders. Updated in the fixed step and drawn interpolated like its target, so "
         "move the target from physics or fixedUpdate. It writes this entity's Transform and Camera.fov. "
         "docs/VEHICLES_CAMERA.md.",
         "3D")
        .field("target", &FollowCamera::target,
               "The entity to follow (its id). Empty = the camera stays. Another one puts the camera in place at once, "
               "without springs.")
        .enum_field("mode", &FollowCamera::mode, {"chase", "orbit", "fixed"},
                    "chase: behind the target, turning with it. orbit: at `yaw` and `pitch` in world space, which "
                    "inputActions and scripts change. fixed: the offset in world axes, never turning.")
        .field("offset", &FollowCamera::offset,
               "Where the camera sits from the target, metres: [right, up, back] in the target's heading (chase), in "
               "the orbit's (orbit) or in world x, y, z (fixed).")
        .field("lookOffset", &FollowCamera::lookOffset, "The point looked at, from the target, in world axes.")
        .field("smoothing", &FollowCamera::smoothing,
               "Seconds of the spring that lets the target pull ahead when it speeds up, brakes or turns sharply (at a "
               "steady speed the camera never trails); 0 = rigid.")
        .range(0, 5)
        .field("turnSmoothing", &FollowCamera::turnSmoothing,
               "Seconds the camera takes to turn behind the target; 0 = at once.")
        .range(0, 5)
        .field("heightSmoothing", &FollowCamera::heightSmoothing,
               "The same spring for the height, which hides bumps; 0 = rigid.")
        .range(0, 5)
        .field("lookAhead", &FollowCamera::lookAhead,
               "Looks at where the target will be in this many seconds (horizontal).")
        .range(0, 2)
        .field("maxLookAhead", &FollowCamera::maxLookAhead, "The most it looks ahead, metres.")
        .range(0, 100)
        .field("speedFov", &FollowCamera::speedFov, "Degrees added to the Camera's fov at speedFovAt; 0 = none.")
        .range(-30, 60)
        .field("speedFovAt", &FollowCamera::speedFovAt, "The target speed, m/s, at which the whole speedFov is added.")
        .range(1, 1000)
        .field("followPitch", &FollowCamera::followPitch,
               "Chase: also tilt with the target (a plane). Off: stays level.")
        .field("velocityHeading", &FollowCamera::velocityHeading,
               "Chase: 0 looks where the target points, 1 where it moves (a drifting car or boat); between, a blend. "
               "Below 2 m/s the target's own direction counts.")
        .range(0, 1)
        .field("yaw", &FollowCamera::yaw,
               "Degrees the camera is turned round the target: added to chase, all of orbit.")
        .field("pitch", &FollowCamera::pitch, "Orbit: degrees the camera looks down (positive is from above), -80..80.")
        .range(-80, 80)
        .field("inputActions", &FollowCamera::inputActions,
               "Orbit: actions that turn it, e.g. {\"left\": \"lookLeft\", \"right\": \"lookRight\", \"up\": "
               "\"lookUp\", \"down\": \"lookDown\"}, and \"player\" (0..3) for that player's device.")
        .elements("string")
        .field("orbitSpeed", &FollowCamera::orbitSpeed, "Degrees per second an action fully pressed turns the orbit.")
        .range(0, 720)
        .field("avoidObstacles", &FollowCamera::avoidObstacles,
               "Sphere cast from the look point to the camera and come closer when something is in the way.")
        .field("radius", &FollowCamera::radius, "Radius of that sphere, metres: how far it stays from walls.")
        .range(0.01f, 5)
        .field("collisionMask", &FollowCamera::collisionMask, "Physics layers the cast hits (bit mask); -1 = all.")
        .field("returnSmoothing", &FollowCamera::returnSmoothing,
               "Seconds it takes to move back out once the way is clear.")
        .range(0, 5)
        .field("started", &FollowCamera::started,
               "State: whether it is following; the first step puts it in place without springs.")
        .read_only()
        .field("followed", &FollowCamera::followed, "State: the target of the step before.")
        .read_only()
        .field("arm", &FollowCamera::arm, "State: how far the followed point trails the target.")
        .read_only()
        .field("armSpeed", &FollowCamera::armSpeed, "State: of arm's spring.")
        .read_only()
        .field("angles", &FollowCamera::angles, "State: heading, pitch and obstacle distance.")
        .read_only()
        .field("angleSpeed", &FollowCamera::angleSpeed, "State: of the angles' springs.")
        .read_only()
        .field("lead", &FollowCamera::lead, "State: the smoothed look-ahead.")
        .read_only()
        .field("leadSpeed", &FollowCamera::leadSpeed, "State: of lead's spring.")
        .read_only()
        .field("lastTarget", &FollowCamera::lastTarget, "State: the target's position a step before.")
        .read_only()
        .field("velocity", &FollowCamera::velocity, "State: the target's velocity, m/s.")
        .read_only()
        .field("baseFov", &FollowCamera::baseFov, "State: the Camera's own fov, read at the first step.")
        .read_only();
}

}  // namespace fa
