// The system behind the Ragdoll component (docs/animation/ANIMATION_RAGDOLL.md): it lets a character's bodies go, poses
// its model from them, moves its entity with its pelvis, and stands it up again. Part of the fixed step; deterministic.
#pragma once

#include "fa/physics/physics.h"
#include "fa/scene/world.h"

namespace fa {

// Before physics.step: acts on a `Ragdoll.state` or `impulse` written since the last step (lets the bodies go, or puts
// them back on their bones), keeps the bodies where they are when something else moved the character, and does what
// hits, grabs and `physicalFrom` ask of an animated one. `dt` as in ragdoll_update.
void ragdoll_apply(World& world, Physics& physics, float dt);
// After the Animators and IK3D: moves each physical character with its pelvis, poses it from its bodies, counts how
// long it has been at rest, gets it up, and puts to sleep what is over SceneSettings.ragdollBudget. `dt` is the fixed
// step already multiplied by the time scale.
void ragdoll_update(World& world, Physics& physics, float dt);

// `e` is about to be destroyed, to lose its Ragdoll or has been made inactive: its grabs end (the lent joints go, the
// helpers are destroyed, ragdoll.released is sent), joints and bodies get back what the muscles took and the parts of
// a partial ragdoll are held again. Nothing for an entity whose Ragdoll.reactions is empty.
void ragdoll_let_go(World& world, Entity e);

}  // namespace fa
