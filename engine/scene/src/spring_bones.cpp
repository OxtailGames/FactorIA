#include "fa/scene/spring_bones.h"

#include "fa/core/reflect.h"
#include "fa/scene/world.h"

namespace fa {

// The pure step and the systems are implemented by the packages that own them (milestone M82: C1c for the 3D runtime and the
// step, C1d for SpringBones2D). Until then they leave the pose as the animation and the solvers made it.
void step_spring_chain(SpringChainState& state, const SpringChainInput& in, float /*dt*/) {
    if (!state.started) {
        state.position = in.rest;
        state.previous = in.rest;
        state.started = true;
    }
}

void update_spring_bones(World& /*world*/, float /*dt*/) {}
void update_spring_bones2d(World& /*world*/, float /*dt*/) {}

void register_spring_bones_components(TypeRegistry& r) {
    r.add<SpringBones>(
         "SpringBones",
         "Secondary motion for the skinned model of the Animator on the same entity "
         "(docs/animation/ANIMATION_3D.md): the chains of bones the skeleton marks (hair, a tail, a cape, a skirt, "
         "ears, made by rig.add_chain or the tail and chain templates of rig.create) swing after the body without a "
         "clip. Every fixed "
         "step, after the Animator and IK3D have posed the bones, each chain is simulated as a string of particles: a "
         "bone's tail is pulled back to where the animated pose puts it (stiffness), loses speed (damping), falls "
         "(gravity), keeps the bone's length and stays out of the colliders; the bones are turned to follow and the "
         "model is drawn with the result, also while the clip is still. The entity's own motion makes the chains lag "
         "and swing. Deterministic; the animated pose is never changed, the springs start from it every step.",
         "3D")
        .field("enabled", &SpringBones::enabled, "false: the animated pose is drawn untouched.")
        .field("stiffness", &SpringBones::stiffness,
               "0 to 1. How hard a chain returns to the pose the animation gives it: 0 hangs loose, 1 is rigid. A "
               "chain of `chains` can set its own.")
        .range(0, 1)
        .field("damping", &SpringBones::damping,
               "0 to 1. The share of its speed a bone loses in 1/60 of a second: 0 swings for a long time, 1 stops "
               "at once. A chain of `chains` can set its own.")
        .range(0, 1)
        .field("gravity", &SpringBones::gravity,
               "World acceleration of the chains, units per second squared. The default is the pull of the earth "
               "(0, -9.8, 0); a stiff chain barely sags under it, a loose one hangs. (0, 0, 0) = chains that do not "
               "sag. A chain of `chains` can set its own.")
        .field(
            "chains", &SpringBones::chains,
            "Which chains spring and how. An array of objects {root, stiffness, damping, gravity, radius}: `root` "
            "is the chain's name (the \"chain\" of the skeleton's bones, e.g. \"hair\", \"tail\") or the name of its "
            "first bone; `stiffness`, `damping` and `gravity` (an [x, y, z] array) override the component's; "
            "`radius` (model units, default 0) is how far from a collider a bone's tail stays. An empty array = "
            "every chain the skeleton marks, with the component's values. A chain not listed does not spring when "
            "the array has entries.")
        .field("colliders", &SpringBones::colliders,
               "Spheres the chains stay out of, so hair does not go through the head or a cape through the back. An "
               "array of objects {bone, offset, radius}: the sphere is fixed to `bone` (canonical rig.bake name), its "
               "centre `offset` ([x, y, z], model units, in the bone's own frame) from the bone's head, `radius` in "
               "model units (default 0.05).")
        .field("status", &SpringBones::status,
               "Runtime state: one object per simulated chain, {name, bones, active}. Empty while there is no skinned "
               "model or the skeleton marks no chain.")
        .runtime_only()
        .read_only();

    r.add<SpringBones2D>(
         "SpringBones2D",
         "Secondary motion for a chain of Bone2D entities (docs/ANIMATION.md, \"Bones and IK\"): a tail, a scarf, "
         "hair or an antenna swings after the character without a clip. Put it on the entity of the chain's first "
         "bone; the bones below it (the first Bone2D child of each) follow the same rules as SpringBones: pulled back "
         "to the pose the clips and IK2D gave them (stiffness), losing speed (damping), falling (gravity), keeping "
         "their length. The result is written to each bone's Transform.rotation.z within its Bone2D minAngle and "
         "maxAngle, every fixed step after IK2D. The editor's bone tools do not run it. Deterministic.",
         "2D")
        .field("enabled", &SpringBones2D::enabled, "false: the bones keep the pose the clips and IK2D gave them.")
        .field("root", &SpringBones2D::root,
               "The first bone of the chain: the name or id of a Bone2D entity. Empty = the entity this component is "
               "on.")
        .field("stiffness", &SpringBones2D::stiffness,
               "0 to 1. How hard the chain returns to the animated pose: 0 hangs loose, 1 is rigid.")
        .range(0, 1)
        .field("damping", &SpringBones2D::damping,
               "0 to 1. The share of its speed a bone tip loses in 1/60 of a second: 0 swings for a long time, 1 "
               "stops at once.")
        .range(0, 1)
        .field("gravity", &SpringBones2D::gravity,
               "World acceleration of the chain, units per second squared (pixels for 2D; the default, (0, -980), is "
               "the scene's own gravity2D). (0, 0) = a chain that does not sag.")
        .field("status", &SpringBones2D::status,
               "Runtime state: {bones, active}: how many Bone2D entities the chain has and whether it is springing.")
        .runtime_only()
        .read_only();
}

}  // namespace fa
