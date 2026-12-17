// LipSync (M108): the system that turns the visemes of a voice into the mouth of a face. Runs in the fixed step after the Animator
// and before Face and Puppet2D (update_animators -> update_lip_sync -> update_face -> update_puppets2d). GPU-free and free of audio:
// what lives above the scene (reading a track file, the live analysis of a voice) comes in through `LipSyncHooks`.
// docs/animation/ANIMATION_FACES.md explains it for users.
#pragma once

#include <functional>
#include <memory>
#include <string>

#include "fa/core/asset_manifest.h"
#include "fa/scene/components.h"
#include "fa/scene/viseme.h"

namespace fa {

class World;

struct LipSyncHooks {
    // The parsed track of an asset path (LipSync.visemes), or null with `error` saying what is wrong (a missing file, a document the
    // parser refused). Asked every step, so it must be cheap (a cache per path): a new pointer for the same path is a track that
    // was reloaded, and the mouth carries on in it at the same time. Null hook: no track can be read (said once).
    std::function<std::shared_ptr<const VisemeTrack>(const std::string& path, std::string& error)> track;
    // LipSync.mode "live": fills `out` with the weights of the voice playing on `lip.source` right now and returns true, or returns
    // false when nothing is heard (the mouth relaxes). Null hook: always false.
    std::function<bool(World& world, Entity entity, const LipSync& lip, VisemeWeights& out)> live;
    // The sheet entry of a texture (the clips named viseme_<x>); null hook: assets::sheet. Asked every step while a sprite speaks: the same
    // pointer must come back while the sheet is unchanged (a new one is a reloaded sheet, and the frames are read again).
    std::function<std::shared_ptr<const assets::Sheet>(const std::string& texture)> sheet;
};

// One step of `dt` seconds of every active LipSync of `world`, on the engine clock (deterministic: the same track, the same dt
// and the same starts give the same mouth). A track mode LipSync starts at time 0 when `playing` turns true or the AudioSource of
// `source` starts, follows `time` when a script assigns it, and stops (playing = false) at the end of the track or when that
// AudioSource stops. The weights of the visemes follow the track through `smoothing` (exponential, 0 = at once); `viseme` and
// `activity` are written from them. The mouth is written, scaled by `weight`, to the target (MorphWeights, Puppet2D or the frame of
// a SpriteAnimator); a value that a clip or a script wrote since LipSync's last step is the new base, and the base comes back when
// the voice has ended. Problems (no track, no target, a bad frames map) are logged once.
void update_lip_sync(World& world, float dt, const LipSyncHooks& hooks);

// Gives back what the LipSync on `e` took from the entity's MorphWeights, Puppet2D or SpriteAnimator (the base values, the clip and
// frame the animator had), as at the end of a voice. Called right before a LipSync is removed from an entity that stays (the
// engine registers it with World::on_component_removed), so a mouth that was mid-word does not stay open and a sprite is not left
// on the viseme frame. Nothing happens for an entity without a LipSync, or whose LipSync took nothing.
void release_lip_sync(World& world, Entity e);

}  // namespace fa
