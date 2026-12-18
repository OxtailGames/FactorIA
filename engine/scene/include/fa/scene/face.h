// Face (M108): the system that gives a face its mood, its blinks and its look. Runs in the fixed step right after LipSync and before
// Puppet2D (update_animators -> update_lip_sync -> update_face -> update_puppets2d); the 3D eye bones are turned at the IK3D stage
// (update_face_eyes, after update_ik3d and before the spring bones). GPU-free and deterministic: the blink times come from the
// world's seeded generator. What lives above the scene (reading a moods document) comes in through `FaceHooks`.
// docs/animation/ANIMATION_FACES.md explains it for users.
#pragma once

#include <functional>
#include <memory>
#include <string>

#include "fa/scene/components.h"
#include "fa/scene/moods.h"

namespace fa {

class World;

struct FaceHooks {
    // The parsed moods document of an asset path (Face.moods), or null with `*error` saying what is wrong (a missing file, a
    // document the parser refused). Asked every step, so it must be cheap (a cache per path, no copy of a message): a new pointer
    // for the same path is a document that was reloaded. `error` is null when the caller has said that problem already and does
    // not need the text. Null hook: no document can be read (said once; the built-in moods still work).
    std::function<std::shared_ptr<const MoodsDoc>(const std::string& path, std::string* error)> moods;
};

// Gives back what the last update_face wrote: every field that still holds Face's value gets the value it had before (the one the
// Animator or LipSync left), so the systems that run before Face see their own values and the base rule of LipSync holds. A field
// a clip or a script rewrote since is left alone. Run it after update_animators and before update_lip_sync.
void face_begin_step(World& world);

// The same for one entity, for a Face that is about to be removed from an entity that stays (the engine registers it with
// World::on_component_removed): the blink and mood values it wrote go back to what the animation left, so a half-closed blink does
// not stay closed. Nothing happens for an entity without a Face.
void release_face(World& world, Entity e);

// One step of `dt` seconds of every active Face of `world`: blends the mood (`moodBlend`, scaled by `moodWeight`), draws and plays
// the blinks, turns the look target into `lookX` and `lookY`, and writes the face channels, on top of what the animation and
// LipSync left, to the entity's MorphWeights (by target name, `resolve_face_morphs`) and Puppet2D. The mouth channels are scaled by
// `1 - activity` of a LipSync on the entity. With `eye_l`/`eye_r` bones (a skeleton from rig.bake of a model with a face) the look
// goes to update_face_eyes instead of the `lookX`/`lookY` morph targets. Problems (an unknown mood, nothing to drive) are logged once.
void update_face(World& world, float dt, const FaceHooks& hooks);

// Turns the `eye_l` and `eye_r` bones of every active Face with an Animator towards its look target (solve_look_at, within
// `lookYawLimit` and `lookPitchLimit`, scaled by `lookWeight`) on top of the pose IK3D left, and rewrites the palettes. Run it after
// update_ik3d and before update_spring_bones.
void update_face_eyes(World& world, float dt);

}  // namespace fa
