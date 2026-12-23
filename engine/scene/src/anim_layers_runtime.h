#pragma once
// What a 3D Animator keeps for its layers (docs/animation/ANIMATION_3D_LAYERS.md). Every layer plays on an Animator of its
// own, which no world holds: the same machine, blend spaces, fades and events as the base, stepped by animation.cpp.

#include <memory>
#include <string>
#include <vector>

#include "fa/scene/anim_layers.h"
#include "fa/scene/components.h"

namespace fa {

struct AnimLayer {
    AnimLayerDef def;
    Animator play;  // its sources, machine and time; Animator::rt.layer is the layer's name

    float weight = 0.0f;            // the layer's own weight now (it ramps after setLayerWeight with a fade)
    float rate = 0.0f;              // per second towards the target; 0 = at once
    float overrideWeight = -1.0f;   // of setLayerWeight; < 0: the one the layer declares
    float gain = 1.0f;              // the fade in and out of playLayer, on top of the weight
    float gainRate = 0.0f;          // per second (negative: fading out); 0 = steady
    bool once = false;              // playLayer {once}: it ends when its clip does
    float fadeOut = 0.0f;           // ... and fades back over these seconds
    bool emptied = false;           // playLayer(layer, ""): it plays nothing
    bool live = false;              // it had weight at the last step
    bool posed = false;             // its mask was made for `play.rt.skeleton`
    bool restored = false;          // what a save held of it was taken
    std::vector<float> nodeWeight;  // per node; empty without a mask (every node, 1)

    // What the pose takes of it.
    float share() const { return weight * gain; }
};

struct AnimLayers {
    std::vector<AnimLayer> list;
    Json from;                                   // the inline `layers` the list was made from
    std::shared_ptr<const AnimGraphAsset> file;  // ... and the graph file
    bool built = false;
    bool redraw = false;  // something changed outside a step (a script, the list): the next one builds the pose
};

// The layers of `a` over `pose` (the base graph's, or the matched one), in order. Nothing without layers.
void anim_apply_layers(Animator& a, Pose& pose);

// The layers with `root` replace the root motion of the step (a.rootDelta, a.rootYawDelta) by theirs.
void anim_layers_root(Animator& a);

}  // namespace fa
