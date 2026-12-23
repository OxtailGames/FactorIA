#pragma once
// The layers of a 3D Animator (docs/animation/ANIMATION_3D_LAYERS.md): what a `layers` entry and its `mask` say, read and
// checked here for the animation system, the graph files and `validate`.

#include <string>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/anim_graph.h"

namespace fa {

struct SkeletonAsset;

// Which bones a layer drives, and how much. A bone entry is a node name, a name with `*`, or `role:<role>[.L|.R]`.
struct AnimMaskDef {
    std::vector<std::string> bones;                      // empty: every node
    std::vector<std::string> without;                    // taken out of `bones`
    std::vector<std::pair<std::string, float>> weights;  // {entry, 0..1}: its bones get this weight
    std::vector<std::string> morphs;                     // morph targets the layer drives (names, `*`); empty: none
    bool children = true;                                // an entry of `bones` or `without` takes what hangs from it
    int feather = 0;                                     // bones from the start of a chain over which the weight ramps
};

// One entry of `layers`, for a 3D Animator.
struct AnimLayerDef {
    std::string name;
    float weight = 1.0f;      // 0..1
    std::string weightParam;  // non-empty: the parameter that is the weight
    bool additive = false;
    bool modelSpace = false;
    bool root = false;  // its root motion replaces the base's
    std::string clip;
    Json blend;                        // null: none
    Json states = Json::object();      // empty: none
    Json transitions = Json::array();  // of `states`
    std::string state;                 // the start state
    std::string sync;                  // "base" or a layer's name: its time follows that one's
    float speed = 1.0f;
    bool hasLoop = false, loop = true;
    bool masked = false;
    AnimMaskDef mask;

    bool has_content() const { return !clip.empty() || !blend.is_null() || !states.empty(); }
};

// Reads a mask object, or an array of bone entries (= {"bones": [...]}).
std::vector<AnimGraphIssue> read_anim_mask(const Json& mask, const std::string& pointer, AnimMaskDef& out);

// Reads a `layers` array into `out` (entries that are no objects are left out). `masks`: the named masks a `mask` text
// refers to (the graph file's; null or not an object: none). `pointer`: the pointer of the array. `elsewhere`: layers
// declared outside this array (the graph file's, for an Animator's own ones), which `sync` may name too.
std::vector<AnimGraphIssue> read_anim_layers(const Json& layers, const Json& masks, const std::string& pointer,
                                             std::vector<AnimLayerDef>& out,
                                             const std::vector<AnimLayerDef>& elsewhere = {});

// The layers an Animator ends up with: the graph file's, each replaced by the inline one of the same name, then the other
// inline ones.
void merge_anim_layers(const std::vector<AnimLayerDef>& file, const std::vector<AnimLayerDef>& own,
                       std::vector<AnimLayerDef>& out);

// The weight of every node of `sk` under `mask` into `out`. Comes back: the entries that match no bone (and a mask that
// leaves every bone at 0), with did-you-mean.
std::vector<AnimGraphIssue> anim_mask_weights(const SkeletonAsset& sk, const AnimMaskDef& mask,
                                              const std::string& pointer, std::vector<float>& out);

}  // namespace fa
