// The `XROrigin` component: where in the world a headset's tracking origin is, so where the player stands. Data,
// reflection and the questions about a scene with one; the engine that writes the head into its camera is
// engine/runtime (docs/XR.md, docs/design/XR.md).
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"

namespace fa {

class World;
struct TypeInfo;

enum class XrSpace : std::int32_t { Floor, Stage, Local };
// How the uiDistance panel reaches a headset.
enum class XrUiLayer : std::int32_t { Auto, Off };
enum class XrBackground : std::int32_t { Scene, Passthrough };

// See the doc strings in xr_origin.cpp (they are the documentation AIs read).
struct XROrigin {
    Entity camera;
    XrSpace space = XrSpace::Floor;
    float heightWithoutFloor = 1.6f;
    float heightOffset = 0.0f;  // added to every pose: seated play and height calibration
    float nearClip = 0.0f;
    float farClip = 0.0f;
    float uiDistance = 0.0f;
    XrUiLayer uiLayer = XrUiLayer::Auto;
    bool screenEffects = false;
    XrBackground background = XrBackground::Scene;
    bool realOcclusion = true;
    bool realOcclusionHands = true;
    bool lightEstimation = false;
};

enum class XrTrack : std::int32_t { LeftHand, RightHand, Gaze };
enum class XrPoint : std::int32_t { Grip, Aim, Palm, Poke };
enum class XrWhenLost : std::int32_t { Hold, Hide };

// An entity the engine keeps at a tracked thing (a hand, the gaze). See the doc strings in xr_origin.cpp.
struct XRTracked {
    XrTrack track = XrTrack::RightHand;
    XrPoint pose = XrPoint::Grip;
    XrWhenLost whenLost = XrWhenLost::Hold;
    // runtime, not reflected: whether the last step had its pose, and whether the engine switched the entity off for
    // lack of one (World::set_active forgets it: what the game says wins)
    bool placed = false;
    bool hiddenByXr = false;
};

enum class XrSide : std::int32_t { Left, Right };

// The hand of the player, drawn. See the doc strings in xr_origin.cpp; what it looks like is engine/runtime.
struct XRHand {
    XrSide hand = XrSide::Right;
    XrWhenLost whenLost = XrWhenLost::Hide;
    bool controllers = true;
    Json bones = Json::object();
    // runtime, not reflected: the joints the capsule mesh was last built from, its version then, and one warning
    std::vector<float> laid;
    std::uint64_t meshVersion = 0;
    bool warned = false;
    Json checkedBones;    // the `bones` whose mistakes have been said
    bool placed = false;  // as XRTracked's
    bool hiddenByXr = false;
    // Whether the capsule hand's MeshRenderer is one the engine added, and else the mesh the entity's own one had.
    bool madeRenderer = false;
    std::string ownMesh;
};

// The XROrigin the player stands at: the first active one, in creation order. kNullEntity: the scene has none.
Entity xr_active_origin(const World& world);
// The camera that is the player's head: XROrigin.camera when it is an active Camera below the origin, else the first
// active Camera below it (depth first, children in order). kNullEntity: the origin has none.
Entity xr_head_camera(const World& world, Entity origin);

// From the headset's tracking space to the world: the origin's place, raised by XROrigin.heightWithoutFloor when the
// runtime measures from where the headset started and not from the floor (`floorOrigin` false) and the space is not
// local. `origin`: an entity with XROrigin.
Mat4 xr_tracking_to_world(const World& world, Entity origin, bool floorOrigin);

// What the engine did to an entity for a headset, which no file keeps and no diff counts.
// Whether it is inactive only because the pose it follows is lost.
bool xr_hid(const World& world, Entity entity);
// Whether this component is the MeshRenderer the engine added to draw a hand of capsules.
bool xr_added_component(const World& world, Entity entity, const TypeInfo& type);
// The mesh of the entity's own MeshRenderer while the hand of capsules is in its place; else nullptr.
const std::string* xr_own_mesh(const World& world, Entity entity);

// What is wrong with the XROrigins of a scene (scene load and `validate` report them as warnings).
struct XrOriginProblem {
    std::string entity;  // id
    std::string message;
    std::string hint;
};
std::vector<XrOriginProblem> xr_origin_problems(const World& world);

void register_xr_origin_components(TypeRegistry& registry);

}  // namespace fa
