// Skeleton data of a glTF file: the node hierarchy with rest poses, skins (joints + inverse bind matrices),
// animation clips and the per-vertex joints/weights of skinned meshes. GPU-free on purpose: tests, the animation
// system (animation.h) and the renderer all read the same plain data. Loading goes through fa::fs (so packed games
// work) and cgltf.
#pragma once

#include <array>
#include <cstdint>
#include <algorithm>
#include <memory>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa {

// A glTF node: parent index (-1 = scene root) and the rest pose it has without animation.
struct SkelNode {
    std::string name;
    int parent = -1;
    Vec3 translation{0, 0, 0};
    Quat rotation{};
    Vec3 scale{1, 1, 1};
    // From the node's `extras` (a rig.bake .glb writes them, docs/RIGGING.md): which bone of a template this is, and where
    // it points at rest. `role` is "" for a node that is not a rig bone.
    std::string role;
    int roleIndex = 0;  // 1-based among the bones of the role and side; 0 = the only one
    std::string side;   // "", "l" or "r"
    std::string
        chain;  // the chain of swinging bones this node belongs to (hair, tail, cape: extras "chain"); "" = not in a chain
    int chainIndex =
        0;  // which strand of the chain this node is on (extras "chainIndex"; the strands of a chain with count > 1 or mirror)
    Vec3 axis{0, 0, 0};   // unit vector from the bone's head to its tail in the model's rest pose; (0,0,0) = not stored
    float length = 0.0f;  // distance from the head to the tail at rest; 0 = not stored
    int morphTargets =
        0;  // the morph targets of the mesh on this node (its first primitive's count); 0 = no mesh or none
    bool socket = false;  // a named place for things to hang from (extras "socket", bone_attachment.h), not a bone
};

// A skin: joints are node indices; inverseBind[i] belongs to joints[i] (identity when the file has none).
struct SkelSkin {
    std::string name;
    std::vector<int> joints;
    std::vector<Mat4> inverseBind;
    std::string rigTemplate;  // the template of a rig.bake skin (extras.factoriaRig.template), "" for any other skin
};

// The most joints of a skin the renderer skins; a skin with more is drawn in its bind pose. The one source of the number: the renderer
// (kMaxSkinJoints) and the baked crowd palettes (kBakeMaxJoints) are made from it. The renderer's vertex holds a joint index in 9 bits.
inline constexpr int kSkinMaxJoints = 512;

// `Weights` animates the morph target weights of a mesh (M108): the channel's `node` is the node that has the mesh.
enum class AnimPath : std::uint8_t { Translation, Rotation, Scale, Weights };
enum class AnimInterp : std::uint8_t { Linear, Step, CubicSpline };

// One animated property of one node. `values` holds 3 floats (translation, scale) or 4 (rotation x y z w) per key;
// CubicSpline stores (in tangent, value, out tangent) per key, i.e. three times as many. A Weights channel holds `width` floats per
// key (3 * width for CubicSpline), one per morph target of the mesh, named by `targetNames`.
struct AnimChannel {
    int node = -1;
    AnimPath path = AnimPath::Translation;
    AnimInterp interp = AnimInterp::Linear;
    std::vector<float> times;
    std::vector<float> values;
    int width = 1;                         // Weights: the number of morph targets (floats per key); other paths: 1
    std::vector<std::string> targetNames;  // Weights: the mesh's target names, so a clip can write weights by name
};

// A game event a clip sends when its time passes `time` (the clip files of anim3d.h carry them; glTF animations have none).
struct AnimClipEvent {
    float time = 0.0f;
    std::string name;  // "" = the event only runs its `feel` actions
    Json data = Json::object();
    std::vector<Json> feel;   // game feel actions (feel.h), already checked
    bool everyBlend = false;  // in a blend state it fires from any clip that weighs enough, not only the heaviest one
};

// A named moment of a clip ("footL", "footR"): what the phase sync of a blend state lines its clips up by (anim_blend.h).
struct AnimMarker {
    float time = 0.0f;
    std::string name;
};

struct AnimClip {
    std::string name;
    float duration = 0.0f;  // the largest key time over all channels (a clip file may make it longer)
    std::vector<AnimChannel> channels;
    std::vector<AnimClipEvent> events;  // ascending in time
    int loop = -1;  // -1 = the Animator's `loop` decides, 0 = plays once, 1 = repeats (a clip file's `loop`)
    std::vector<AnimMarker> markers;  // ascending in time (a clip file's `markers`, else its contacts)
    // Its channels are the rest pose plus differences (a clip file marked `additive`): an additive layer takes the rest pose
    // as its reference instead of the first frame.
    bool additive = false;
};

// Local transform of every node of a SkeletonAsset (same indices as SkeletonAsset::nodes), plus the morph target weights the
// clips drive. `weights` holds only the targets some sampled clip animates (by target name, ascending: deterministic); a target
// that is not in it is left as the game set it (the Animator writes only these into MorphWeights, animation.h).
struct Pose {
    std::vector<Vec3> translation;
    std::vector<Quat> rotation;
    std::vector<Vec3> scale;
    // Sorted by target name, so the order never depends on how the poses were made; a vector, so a pose without weights allocates nothing.
    std::vector<std::pair<std::string, float>> weights;

    // The weight of `name`, or nullptr when no sampled clip drives it.
    const float* find_weight(std::string_view name) const {
        auto it =
            std::lower_bound(weights.begin(), weights.end(), name,
                             [](const std::pair<std::string, float>& w, std::string_view n) { return w.first < n; });
        return it != weights.end() && it->first == name ? &it->second : nullptr;
    }
    void set_weight(std::string_view name, float value) {
        auto it =
            std::lower_bound(weights.begin(), weights.end(), name,
                             [](const std::pair<std::string, float>& w, std::string_view n) { return w.first < n; });
        if (it != weights.end() && it->first == name)
            it->second = value;
        else
            weights.insert(it, {std::string(name), value});
    }
};

// The most joints one vertex follows. The reader keeps the heaviest of a file that binds a vertex to more.
inline constexpr int kSkinMaxInfluences = 8;
// The most JOINTS_n / WEIGHTS_n pairs of a primitive the reader looks at (16 influences).
inline constexpr int kSkinReadSets = 4;

// The joint influences (JOINTS_n / WEIGHTS_n) of one triangle primitive of a skinned mesh node. `node` and `primitive`
// (index in the mesh's primitive list) identify it the way the renderer's loader walks the file (nodes in order, then
// primitives), one entry per vertex in POSITION order. Joint indices index SkelSkin::joints of `skin`; the weights of a
// vertex (both halves) are normalized to sum 1. A vertex with weights only in the first set of the file keeps the file's
// order; one that also uses further sets is sorted heaviest first (ties: the lower joint index first), so its first four
// influences are always its heaviest four.
struct SkinVertices {
    int node = -1;
    int primitive = 0;
    int skin = 0;
    bool rigid = false;  // a mesh with no skin of its own that follows an animated node: one synthetic joint, weight 1
    std::vector<std::array<std::uint16_t, 4>> joints;
    std::vector<std::array<float, 4>> weights;
    // Influences 5 to 8. Both are empty when no vertex of the primitive follows more than four joints.
    std::vector<std::array<std::uint16_t, 4>> joints1;
    std::vector<std::array<float, 4>> weights1;

    // Some vertex of this primitive follows more than four joints.
    bool wide() const { return !weights1.empty(); }
    // Influence `k` (0..kSkinMaxInfluences-1) of vertex `v`; `v` < weights.size().
    std::uint16_t joint(std::size_t v, int k) const {
        if (k < 4) return joints[v][std::size_t(k)];
        return v < joints1.size() ? joints1[v][std::size_t(k - 4)] : std::uint16_t(0);
    }
    float weight(std::size_t v, int k) const {
        if (k < 4) return weights[v][std::size_t(k)];
        return v < weights1.size() ? weights1[v][std::size_t(k - 4)] : 0.0f;
    }
    // How many influences a loop over this primitive must visit: 4 or 8.
    int influence_count() const { return wide() ? kSkinMaxInfluences : 4; }
};

// `skins` has the file's skins first, then "rigid" skins (up to 64 joints each: kRigidSkinJoints) made by the importer for meshes that
// follow animated nodes without a skin of their own (SkinVertices::rigid).
struct SkeletonAsset {
    std::string path;
    std::vector<SkelNode> nodes;
    std::vector<int> order;  // node indices, every parent before its children
    std::vector<SkelSkin> skins;
    std::vector<AnimClip> clips;
    std::vector<SkinVertices> skinVertices;

    // Index of the clip called `name`, or -1.
    int find_clip(std::string_view name) const;
    std::vector<std::string> clip_names() const;
    // Index of the node called `name`, or -1.
    int find_node(std::string_view name) const;
};

// Reads the skeleton data of a .gltf/.glb (project-relative path). The result is cached per path, file size, modification
// time and `limits`, so every animator on the same model shares it; under other limits (the project's were raised or lowered) the
// file is read again, and refused when it is over them. A file written again within the clock step of its last write (and
// cached in the two seconds after it) is told apart by its content hash.
Result<std::shared_ptr<const SkeletonAsset>> load_skeleton(std::string_view path, const ImportLimits& limits = {});
// Same, from bytes already in memory (tests, generated data). The file may reference only embedded buffers. Both refuse a
// file over `limits` (the project's importLimits, fa/core/import_limits.h) with the teaching message of check_import_limit.
Result<SkeletonAsset> parse_skeleton(const std::vector<std::uint8_t>& bytes, std::string_view pathForErrors,
                                     const ImportLimits& limits = {});

}  // namespace fa
