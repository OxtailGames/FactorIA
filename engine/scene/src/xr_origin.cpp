#include "fa/scene/xr_origin.h"

#include <cmath>

#include "fa/scene/components.h"
#include "fa/scene/follow_camera.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/networked.h"
#include "fa/scene/world.h"
#include "fa/scene/xr_interaction.h"

namespace fa {

namespace {

bool usable_camera(const World& world, Entity e) {
    return world.alive(e) && world.get<Camera>(e) && world.active_in_hierarchy(e);
}

bool below(const World& world, Entity e, Entity ancestor) {
    if (!world.alive(e)) return false;
    for (Entity p = world.parent(e); p != kNullEntity; p = world.parent(p))
        if (p == ancestor) return true;
    return false;
}

Entity first_camera_below(const World& world, Entity e) {
    for (Entity child : world.children(e)) {
        if (usable_camera(world, child)) return child;
        if (const Entity found = first_camera_below(world, child); found != kNullEntity) return found;
    }
    return kNullEntity;
}

bool uniform(const Vec3& s) {
    const float tolerance = 1.0e-4f * std::fabs(s.x);
    return s.x > 0 && std::fabs(s.y - s.x) <= tolerance && std::fabs(s.z - s.x) <= tolerance;
}

}  // namespace

Entity xr_active_origin(const World& world) {
    // Asked at every step with a headset: one XROrigin, the usual scene, is found without listing every entity.
    const std::vector<Entity> with = world.entities_with<XROrigin>();
    if (with.empty()) return kNullEntity;
    // In a network session another player's rig is not this machine's.
    const auto mine = [&](Entity e) { return world.active_in_hierarchy(e) && !network_elsewhere(world, e); };
    if (with.size() == 1) return mine(with.front()) ? with.front() : kNullEntity;
    for (Entity e : world.entities())  // two or more: the first in creation order
        if (world.get<XROrigin>(e) && mine(e)) return e;
    return kNullEntity;
}

Mat4 xr_tracking_to_world(const World& world, Entity origin, bool floorOrigin) {
    const XROrigin* o = world.get<XROrigin>(origin);
    const float up =
        (o && o->space != XrSpace::Local && !floorOrigin ? o->heightWithoutFloor : 0.0f) + (o ? o->heightOffset : 0.0f);
    return world.world_matrix(origin) * Mat4::translate(Vec3{0, up, 0});
}

Entity xr_head_camera(const World& world, Entity origin) {
    if (!world.alive(origin)) return kNullEntity;
    const XROrigin* xrOrigin = world.get<XROrigin>(origin);
    if (!xrOrigin) return kNullEntity;
    if (usable_camera(world, xrOrigin->camera) && below(world, xrOrigin->camera, origin)) return xrOrigin->camera;
    return first_camera_below(world, origin);
}

namespace {

// The XRHand of an entity whose MeshRenderer draws the hand of capsules, whose mesh the engine keeps under its index.
const XRHand* capsule_hand_of(const World& world, Entity entity) {
    const XRHand* hand = world.get<XRHand>(entity);
    if (!hand) return nullptr;
    const MeshRenderer* shown = world.get<MeshRenderer>(entity);
    return shown && shown->mesh == MeshStore::keyed_id(entity.index) ? hand : nullptr;
}

}  // namespace

bool xr_hid(const World& world, Entity entity) {
    const XRTracked* tracked = world.get<XRTracked>(entity);
    const XRHand* hand = world.get<XRHand>(entity);
    return (tracked && tracked->hiddenByXr) || (hand && hand->hiddenByXr);
}

bool xr_added_component(const World& world, Entity entity, const TypeInfo& type) {
    if (type.name != "MeshRenderer") return false;
    const XRHand* hand = capsule_hand_of(world, entity);
    return hand && hand->madeRenderer;
}

const std::string* xr_own_mesh(const World& world, Entity entity) {
    const XRHand* hand = capsule_hand_of(world, entity);
    return hand && !hand->madeRenderer ? &hand->ownMesh : nullptr;
}

std::vector<XrOriginProblem> xr_origin_problems(const World& world) {
    std::vector<XrOriginProblem> out;
    if (world.any<XRTracked>() || world.any<XRHand>()) {
        const Entity origin = xr_active_origin(world);
        for (Entity e : world.entities()) {
            const bool tracked = world.get<XRTracked>(e) != nullptr;
            if (!tracked && !world.get<XRHand>(e)) continue;
            bool under = false;
            for (Entity p = world.parent(e); p != kNullEntity; p = world.parent(p))
                under = under || world.get<XROrigin>(p) != nullptr;
            if (!under)
                out.push_back(
                    {world.id_of(e),
                     std::string(tracked ? "XRTracked" : "XRHand") + " is not below an XROrigin, so nothing moves it",
                     origin == kNullEntity
                         ? "Add an entity with an XROrigin and make this one its child."
                         : "Make it a child of '" + world.id_of(origin) + "', the scene's XROrigin."});
        }
    }
    // Lists written as something else: the kit reads them as "nothing matches", never as "anything does".
    for (Entity e : world.entities()) {
        const XRSocket* socket = world.get<XRSocket>(e);
        if (socket && !socket->tags.is_null() && !socket->tags.is_array())
            out.push_back({world.id_of(e), "XRSocket.tags is not a list, so the socket takes nothing",
                           "Write the tags as a list, e.g. [\"ammo\"]; [] takes any grabbable."});
        const XRLocomotion* mover = world.get<XRLocomotion>(e);
        if (mover && !mover->teleportTags.is_null() && !mover->teleportTags.is_array())
            out.push_back({world.id_of(e), "XRLocomotion.teleportTags is not a list, so nothing can be landed on",
                           "Write the tags as a list, e.g. [\"ground\"]; [] allows every surface."});
    }
    if (!world.any<XROrigin>()) return out;
    const Entity active = xr_active_origin(world);
    for (Entity e : world.entities()) {
        const XROrigin* origin = world.get<XROrigin>(e);
        if (!origin) continue;
        const std::string id = world.id_of(e);
        // Two networked rigs are two players': in a session each machine's headset drives its own.
        const bool players = active != kNullEntity && world.get<Networked>(active) && world.get<Networked>(e);
        if (active != kNullEntity && e != active && !players && world.active_in_hierarchy(e))
            out.push_back({id,
                           "a second XROrigin: the player stands at '" + world.id_of(active) + "' and this is not used",
                           "Keep one active XROrigin per scene; to move the player, move that entity's Transform."});
        const Entity head = xr_head_camera(world, e);
        if (head == kNullEntity) {
            out.push_back({id, "XROrigin has no Camera below it, so no camera follows the headset",
                           "Add a child entity with a Camera (projection \"perspective\"): it is the player's head."});
        } else if (origin->camera != kNullEntity && origin->camera != head) {
            out.push_back({id,
                           "XROrigin.camera is not an active Camera below this entity, so '" + world.id_of(head) +
                               "' is used as the head",
                           "Name a child of this entity that has a Camera, or leave `camera` empty."});
        }
        // Every scale between the player and the world: the origin's, its parents' and the head camera's parents'.
        std::vector<Entity> chain;
        for (Entity n = e; n != kNullEntity; n = world.parent(n)) chain.push_back(n);
        for (Entity n = head == kNullEntity ? kNullEntity : world.parent(head); n != kNullEntity && n != e;
             n = world.parent(n))
            chain.push_back(n);
        for (Entity n : chain) {
            const Transform* t = world.get<Transform>(n);
            if (t && !uniform(t->scale)) {
                out.push_back({id, "'" + world.id_of(n) + "' scales the player unevenly (Transform.scale)",
                               "Give it the same positive number in x, y and z: 10 makes a giant, 0.1 an ant."});
                break;
            }
        }
        if (head == kNullEntity) continue;
        if (const Camera* camera = world.get<Camera>(head); camera && camera->projection != Projection::Perspective)
            out.push_back({world.id_of(head), "the head camera of a XROrigin is orthographic: a headset view is not",
                           "Set Camera.projection to \"perspective\"."});
        if (world.get<FollowCamera>(head))
            out.push_back({world.id_of(head),
                           "FollowCamera on the head camera: the engine writes the headset's pose into this Transform",
                           "Put the FollowCamera on the XROrigin entity, so it moves the whole player."});
    }
    return out;
}

void register_xr_origin_components(TypeRegistry& r) {
    r.add<XROrigin>(
         "XROrigin",
         "Where the player of a headset stands: the entity's place is the headset's tracking origin, and its Transform "
         "(and its parents') moves, turns and scales the player (the same number in x, y, z: 10 makes a giant, whose "
         "eyes are also ten times as far apart). Put the Camera on a child entity: while a headset or xr.simulate is "
         "on, the engine writes the head's pose into that child's Transform every simulation step, so scripts, sounds "
         "and physics queries read it there; move the player by moving this entity, never the camera. Without a "
         "headset "
         "nothing is written and the camera is an ordinary camera. docs/XR.md.",
         "XR")
        .field("camera", &XROrigin::camera,
               "The entity (below this one, with a Camera) that is the player's head. Empty = the first active Camera "
               "below.")
        .enum_field("space", &XROrigin::space, {"floor", "stage", "local"},
                    "Where the origin is wanted: floor (on the floor under the player), stage (the middle of the room "
                    "the player marked, on its floor), local (at the height of the head when the session started: a "
                    "seated game, so place this entity where the head should be). A runtime that lacks it gives the "
                    "nearest one (xr.info). Read when a session starts.")
        .field("heightWithoutFloor", &XROrigin::heightWithoutFloor,
               "Metres added to the head's height when the runtime has no floor (space floor or stage), so a standing "
               "game still stands.")
        .range(0, 3)
        .field("heightOffset", &XROrigin::heightOffset,
               "Metres added to the height of the head and hands: seated play of a standing game, or a calibration "
               "(game.xr.calibrate).")
        .range(-3, 3)
        .field("nearClip", &XROrigin::nearClip,
               "Near clip of the two eyes, metres (times the origin's scale), when a headset's views need another than "
               "the head camera's; 0 = the camera's.")
        .range(0, 10)
        .field("farClip", &XROrigin::farClip,
               "Far clip of the two eyes, metres (times the origin's scale); 0 = the camera's.")
        .range(0, 100000)
        .field(
            "uiDistance", &XROrigin::uiDistance,
            "Metres in front of the origin of a flat panel that shows the screen-space UI to both eyes: 1.2 times as "
            "wide as it is far, at heightWithoutFloor (at the origin's height with space local), fixed to the origin "
            "and not to the head. 0 = the eyes get no screen-space UI (the window still shows it).")
        .range(0, 100)
        .enum_field("uiLayer", &XROrigin::uiLayer, {"auto", "off"},
                    "How the uiDistance panel reaches the headset: auto = as a layer of the runtime's own (a quad), "
                    "which the headset samples once instead of twice, where the session takes the engine's images and "
                    "the items can be drawn on their own (no multiply blend or 2D effect among them); off = drawn into "
                    "the two eyes. xr.info uiLayer says which way it went and why.")
        .field("screenEffects", &XROrigin::screenEffects,
               "Also draw on the eyes the effects they leave out by default because the two pictures would not agree: "
               "depth of field, motion blur, film grain, vignette, chromatic aberration, lens distortion, radial blur "
               "and sun shafts.")
        .enum_field(
            "background", &XROrigin::background, {"scene", "passthrough"},
            "What is behind the things of the scene for the player of a headset: scene (the sky or the camera's "
            "clearColor) or passthrough (the real world: no sky is drawn). A headset that cannot see through, "
            "and a game without a headset, draw the scene (xr.info says which). docs/XR_MIXED_REALITY.md.")
        .field("realOcclusion", &XROrigin::realOcclusion,
               "In mixed reality (background \"passthrough\"), real things nearer than a virtual one hide it, where "
               "the headset or browser measures "
               "how far they are (factoria.json \"xr\": {\"depth\": true}; xr.simulate \"depth\"). Elsewhere only "
               "the RealSurfaces of the scene hide things, the RealRoom's among them.")
        .field("realOcclusionHands", &XROrigin::realOcclusionHands,
               "With realOcclusion, the player's own hands hide virtual things too. false cuts them out of the "
               "measured depth, for a game that draws hands or tools in their place. Not every device can (xr.info "
               "environmentDepth.handsCanBeLeftOut): there the hands go on hiding.")
        .field("lightEstimation", &XROrigin::lightEstimation,
               "In mixed reality, light the scene as the room is lit where the headset or browser estimates it: its "
               "ambient colour becomes SceneSettings.ambientLight and its main direction, colour and strength the "
               "scene's directional light. Drawing only: nothing of the scene changes, and its own light is back when "
               "the estimate is lost. A browser gives one with "
               "factoria.json \"xr\": {\"light\": true}; xr.simulate \"light\" gives one anywhere.");
    r.add<XRTracked>(
         "XRTracked",
         "Keeps this entity at a hand (or the gaze) of the headset's player: give it to a child of the XROrigin and "
         "put a controller model, a tool or a pointer on it. Every simulation step the engine writes the tracked pose "
         "into its Transform (position and rotation, never scale), so scripts and physics read it there; drawing uses "
         "the newest pose of the frame. Without a headset nothing is written. -Z of an aim pose is the ray. "
         "docs/XR.md, \"Controllers and hands\".",
         "XR")
        .enum_field(
            "track", &XRTracked::track, {"leftHand", "rightHand", "gaze"},
            "What to follow: the left or right hand (its controller, or the hand itself with hand tracking), or "
            "where the eyes look (factoria.json \"xr\": {\"eyeGaze\": true}).")
        .enum_field(
            "pose", &XRTracked::pose, {"grip", "aim", "palm", "poke"},
            "Which point of the hand: grip (where the hand holds: a tool, a controller model), aim (the pointer "
            "ray), palm (the middle of the palm; grip with a controller), poke (the tip of the index finger; the "
            "aim pose with a controller). Ignored for gaze.")
        .enum_field(
            "whenLost", &XRTracked::whenLost, {"hold", "hide"},
            "While the pose is not known (controller asleep, hand out of sight): hold (it stays where it was) "
            "or hide (inactive until it is back; the engine only switches on what it switched off itself, so an "
            "entity the game made inactive stays so).");
    r.add<XRHand>(
         "XRHand",
         "Shows a hand of the headset's player: give it to a child of the XROrigin, one for each hand. With an "
         "Animator whose model is a skinned hand, its bones follow the 26 tracked joints (told apart by their names, "
         "or by `bones`); the model keeps its own size. Without an Animator the engine draws a hand of capsules it "
         "builds itself, in the entity's MeshRenderer (added if missing; give it one to choose colour and material). "
         "The entity is moved to the wrist every simulation step, and drawn at the newest pose of the frame. "
         "docs/XR.md, \"Controllers and hands\".",
         "XR")
        .enum_field("hand", &XRHand::hand, {"left", "right"}, "Which hand this is.")
        .enum_field("whenLost", &XRHand::whenLost, {"hold", "hide"},
                    "While the hand is not known: hide (inactive until it is back; an entity the game made inactive "
                    "stays so) or hold (it stays where it was).")
        .field("controllers", &XRHand::controllers,
               "Also show a hand while a controller is held: around the grip, closing with the trigger and the grip. "
               "Off: only a hand the headset itself sees (a game that draws its own controller models).")
        .field("bones", &XRHand::bones,
               "For a model whose bone names the engine does not know: an object from joint name (palm, wrist, "
               "thumbMetacarpal, thumbProximal, thumbDistal, thumbTip, and Metacarpal, Proximal, Intermediate, Distal, "
               "Tip of index, middle, ring, little) to the name of the model's bone. Only the ones that differ.")
        .elements("string");
}

}  // namespace fa
