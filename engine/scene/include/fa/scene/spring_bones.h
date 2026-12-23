// Secondary motion: chains of bones that swing after the body (hair, a tail, a cape, a skirt, ears, a scarf) without a clip.
//
//   SpringBones     3D, on the entity of the Animator (skinned model). Every chain the skeleton marks (the glTF node extras
//                   "chain", SkelNode::chain; rig.add_chain and the `tail` / `chain` templates write them) is simulated as a
//                   string of particles: each bone's tail is pulled back to where the animated pose puts it (stiffness), loses
//                   speed (damping), falls with gravity, keeps its length, and stays out of the colliders. The result is turned
//                   into bone rotations and the palettes are rewritten every fixed step. Runs after update_ik3d.
//   SpringBones2D   2D, on the first entity of a chain of Bone2D entities (docs/ANIMATION.md, "Bones and IK"): the same
//                   parameters, written to Transform.rotation.z within the bones' min and max angle. Runs after update_ik2d.
//
// Everything here is deterministic: the engine's fixed step, `fa::det` math where a result is recorded, no wall clock and no
// random numbers. step_spring_chain() is the one pure step all of them share: the runtime, the settling of anim3d.preview and
// SpringBones2D call it, so a preview and the game move a chain the same way.
//
// This header holds the data and the signatures; the step and the systems are implemented by the packages of milestone M82 that
// own them (their bodies are empty until then and a scene with these components runs and draws as without them).
#pragma once

#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/rig3d.h"
#include "fa/scene/skeleton.h"

namespace fa {

class TypeRegistry;
class World;

// ---------------------------------------------------------------------------------------------------------- settings --
// One chain of a SpringBones component, read from an element of `SpringBones::chains`. A field the element leaves out takes the
// component's own value (the std::optional is empty).
struct SpringChainSettings {
    std::string root;  // the chain's name (SkelNode::chain) or the name of its first bone; the whole chain springs
    std::optional<float> stiffness;  // 0..1, how hard the chain returns to the animated pose
    std::optional<float> damping;    // 0..1, the share of its speed a particle loses in 1/60 s
    std::optional<Vec3> gravity;     // world acceleration, units per second squared
    float radius = 0.0f;             // the particles' radius for the colliders, model units; 0 = none (a point)
};

// A sphere or a capsule the chains stay out of: it follows one bone of the model (the head and the shoulders for hair and a
// cape, the spine or a leg for a skirt).
struct SpringCollider {
    std::string bone;            // the bone it is fixed to (canonical rig.bake name)
    Vec3 offset{0, 0, 0};        // its centre from the bone's head, in the bone's own frame, model units
    float radius = 0.05f;        // model units
    std::optional<Vec3> tail{};  // the other end of a capsule, like `offset`; empty = a sphere
};

// One collider in world space, as a step reads it: a sphere, or a capsule around the segment centre..tail when `tail` is set.
struct SpringColliderShape {
    Vec3 centre{};
    float radius = 0.0f;
    std::optional<Vec3> tail{};
};

// ---------------------------------------------------------------------------------------------------- runtime state --
// The particles of one chain. Particle i is the tail of bone i of the chain, in world space; the root of the chain is not a particle
// (the animated pose moves it).
struct SpringChainState {
    std::vector<Vec3> position;  // where each particle is now
    std::vector<Vec3> previous;  // where it was one fixed step ago (the velocity is the difference)
    bool started = false;        // the particles were put on the animated pose; false = the next step does it
};

// What one step of a chain reads. All positions are world space; the animated pose is the solved one (clip, then IK). The inertia
// of an entity that moves comes from simulating in world space: the rest places move with the entity and the particles lag.
struct SpringChainInput {
    Vec3 root{};                      // the head of the chain's first bone, from the animated pose
    std::vector<Vec3> rest;           // where the animated pose puts each bone's tail
    std::vector<float> length;        // each bone's length, world units (kept by the step)
    float stiffness = 0.5f;           // 0..1
    float damping = 0.2f;             // 0..1
    Vec3 gravity{0.0f, -9.8f, 0.0f};  // acceleration
    Vec3 wind{};                      // the scene wind's pull as an acceleration (world space), added to gravity
    float radius = 0.0f;              // particle radius
    std::vector<SpringColliderShape> colliders;  // spheres and capsules, world space
};

// Moves the particles of one chain one fixed step of `dt` seconds. A state that is not `started` is put on `in.rest` first.
void step_spring_chain(SpringChainState& state, const SpringChainInput& in, float dt);

// True when no particle of the chain moved more than `epsilon` (world units) in its last step: the chain hangs still.
bool spring_chain_settled(const SpringChainState& state, float epsilon = 1e-5f);

// One bone path of a chain that springs (a "strand": a chain of count 3 has three), found in the skeleton when the component first
// runs and again when its settings or the model change.
struct SpringStrand {
    std::string chain;  // the chain's name (SkelNode::chain) or the root the component names
    std::vector<int>
        nodes;  // skeleton nodes of the bones, first bone first; each is the only chain child of the one before
    std::vector<Vec3> localDir;  // each bone's rest direction head -> tail, in the bone's own frame
    float tipLength = 0.0f;      // the last bone's length, model units
    float stiffness = 0.5f;      // resolved from the component and the `chains` entry
    float damping = 0.2f;
    Vec3 gravity{0.0f, -9.8f, 0.0f};
    float radius = 0.0f;
    SpringChainInput input;  // scratch, refilled every step
};

// A collider of the component bound to a node of the skeleton.
struct SpringColliderBinding {
    int node = -1;
    Vec3 offset{0, 0, 0};
    float radius = 0.05f;
    std::optional<Vec3> tail{};  // set: a capsule from `offset` to `tail`
};

// What update_spring_bones keeps per SpringBones between steps. Never serialized; copying a component copies it.
struct SpringBonesRuntime {
    std::vector<SpringChainState> chains;  // one per strand, in the order of `strands`
    std::vector<std::string> chainNames;   // the chain name of each strand
    Vec3 lastOrigin{};                     // the entity's world position at the last step (the teleport test)
    Vec3
        windAccel{};  // the scene wind's pull on the chains this step (zero without wind); a chain in wind never sleeps
    bool started = false;  // the first step ran (the palettes were written by the springs)
    bool warned = false;   // a problem was already logged (once per component)

    std::shared_ptr<const SkeletonAsset> skeleton;  // the model the layout below was made for
    std::vector<SpringStrand> strands;
    std::vector<SpringColliderBinding> colliderBindings;
    bool layoutBuilt = false;
    float keyStiffness = 0, keyDamping = 0;  // the component's values the layout was made with
    Vec3 keyGravity{};
    Json keyChains, keyColliders;
    Pose pose;                                        // scratch: the solved pose with the chains turned
    PoseFrame frame;                                  // scratch: global frames of `pose`
    std::vector<SpringColliderShape> worldColliders;  // scratch
    bool asleep =
        false;  // every chain hung still and nothing moved: the next step does nothing until something changes
    std::uint64_t serial = 0;  // AnimatorRuntime::poseSerial after this system's own write (another write wakes it)
    std::uint64_t input = 0;   // the BoneConstraints write the pose of that write started from; 0 = none
    Mat4 world;                // the entity's world matrix at the last step
};

// A problem found in the `chains` or `colliders` of a SpringBones: a JSON pointer under the field ("/chains/0/root"), what is wrong
// and how to fix it.
struct SpringIssue {
    std::string pointer, message, hint;
};

// Checks `chains` and `colliders` the way the system reads them: their shape, ranges and, when `skeleton` is given, that every
// `root` is a chain or a bone of the model and every collider bone exists (with "did you mean").
std::vector<SpringIssue> spring_bones_check(const Json& chains, const Json& colliders, const SkeletonAsset* skeleton);

// The colliders of the SpringBones of `e` in world space, where its model is now: on the pose of its Animator, or on the
// model's rest pose while nothing has posed it (the editor, not playing). For drawing them; empty without a SpringBones with
// colliders on a skinned glTF model. Reads the model through the skeleton cache the first time.
std::vector<SpringColliderShape> spring_bones_world_colliders(World& world, Entity e);

// What update_spring_bones2d keeps per SpringBones2D. Never serialized.
struct SpringBones2DRuntime {
    std::vector<Entity> bones;  // the Bone2D entities of the chain, root first
    std::vector<float>
        restAngle;  // each bone's Transform.rotation.z as the clips and IK2D gave it (what the spring pulls back to)
    std::vector<float>
        written;  // the angle this system wrote last step: a bone that still has it was not moved by anything else
    SpringChainState chain;                // the particles, world space (z = 0): the tip of each bone
    SpringChainInput input;                // scratch, refilled every step
    std::vector<Entity> colliderEntities;  // the entity of each `colliders` element (kNullEntity where it is missing)
    std::string keyRoot;                   // the settings the lists above were made with
    Json keyColliders;
    bool layoutBuilt = false;
    Vec2 lastOrigin{};     // the root bone's world position at the last step
    bool started = false;  // the bones were written by the springs (rest angles are known)
    bool warned = false;   // a problem was already logged (once per component)
    // The status written last (set_status): the Json is rebuilt only when one of these changes.
    std::size_t statusBones = 0;
    int statusActive = -1;  // -1: none written yet
    // A collider whose entity is missing is looked up again when the scene gained or lost an entity, or after a second of
    // simulated time (a rename or a replaced entity do not change the count), not every step.
    std::size_t sceneEntities = 0;
    float sinceLookup = 0.0f;
};

// ---------------------------------------------------------------------------------------------------------- components --
// Secondary motion of the skinned model of the Animator on the same entity (docs/animation/ANIMATION_3D.md). Reflected under the
// type name "SpringBones".
struct SpringBones {
    bool enabled = true;     // false: the solved pose is drawn untouched
    float stiffness = 0.5f;  // 0..1: how hard a chain returns to the animated pose (0 = hangs loose, 1 = rigid)
    float damping = 0.2f;    // 0..1: the share of its speed a particle loses in 1/60 s (0 = swings for long, 1 = stops)
    Vec3 gravity{0.0f, -9.8f, 0.0f};  // world acceleration, units per second squared; (0,0,0) = chains that do not sag
    float sceneWind = 1.0f;           // how much the scene's wind (SceneSettings.wind) pulls the chains; 0 = ignores it
    Json chains = Json::
        array();  // [{"root": "hair", "stiffness": 0.6, "damping": 0.3, "gravity": [0,-4,0], "radius": 0.03}]; [] = every chain
    Json colliders =
        Json::array();  // [{"bone": "head", "offset": [0, 0.05, 0], "radius": 0.11, "tail": [0, 0.2, 0]}]: what the
                        // chains stay out of, spheres and (with `tail`) capsules
    Json status = Json::array();  // runtime: one object per chain {name, bones, active}
    SpringBonesRuntime rt;
};

// The same for a chain of Bone2D entities. Put it on the entity of the chain's first bone. Reflected as "SpringBones2D".
struct SpringBones2D {
    bool enabled = true;  // false: the bones keep the pose the clips and IK2D gave them
    std::string
        root;  // the first bone of the chain: an entity name or id; the Bone2D entities below it (first child each) spring. "" = this entity
    float stiffness = 0.5f;       // 0..1: how hard the chain returns to the animated pose
    float damping = 0.2f;         // 0..1: the share of its speed a bone tip loses in 1/60 s
    Vec2 gravity{0.0f, -980.0f};  // world acceleration, units per second squared (pixels for 2D)
    float sceneWind = 1.0f;       // how much the scene's wind (SceneSettings.wind) pulls the chain; 0 = ignores it
    Json colliders =
        Json::array();  // [{"entity": "head", "offset": [0, 4], "radius": 12}]: circles the chain stays out of
    Json status = Json::object();  // runtime: {bones, active}
    SpringBones2DRuntime rt;
};

// Runs one fixed step of `sb` without a World, for tools that draw a spring pose (anim3d.preview): `sb` holds the settings and keeps
// its runtime between calls, `skeleton` is the model, `solved` the pose the clip gave it this step, `toWorld` the entity's matrix
// (identity for a model standing still). Returns the pose with the chains swung (a copy of `solved` when no chain springs); the
// reference stays valid until the next call. The first call puts the chains on the pose they are given, so a settling pose is
// held for a while before the clip is run. The same step update_spring_bones takes: a preview and a game move a chain the same way.
const Pose& spring_bones_step_pose(SpringBones& sb, const std::shared_ptr<const SkeletonAsset>& skeleton,
                                   const Pose& solved, const Mat4& toWorld, float dt);

// ---------------------------------------------------------------------------------------------------------- systems --
// Both run on the engine's fixed step (engine.cpp) after the solvers: update_spring_bones after update_ik3d, update_spring_bones2d
// after update_ik2d. Empty until the packages that implement them land.
void update_spring_bones(World& world, float dt);
void update_spring_bones2d(World& world, float dt);

// Registers SpringBones and SpringBones2D (components.cpp, next to the other component groups).
void register_spring_bones_components(TypeRegistry& registry, FeatureSet fs = player_features());

}  // namespace fa
