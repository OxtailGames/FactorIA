// What the parts of the MikuMikuDance model importer share (assets_mmd.cpp builds the model, its materials are in
// mmd_look.cpp) and what a .vmd import reads back from a model it made (docs/assets/ASSETS_CHARACTERS.md, "MMD").
#pragma once

#include <set>
#include <string>
#include <vector>

#include "assets_internal.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/tooling/gltf_scene.h"
#include "mmd_model.h"

namespace fa::mmd {

// Metres per unit of the file when the import is not told: a character 20 units tall stands 1.6 m.
inline constexpr double kDefaultScale = 0.08;
// The node extras of the mesh that hold what a motion is evaluated against, in the file's own space.
inline constexpr const char* kRigExtras = "factoriaMmd";

// `scale`, the metres per unit of the file (the message and the range of an .abc).
inline Result<void> check_scale(double scale) {
    if (!(scale > 0.0) || !(scale <= 1e6))
        return make_error("/scale: the scale is a number above 0, up to 1000000.", "Leave `scale` out for 0.08.");
    return {};
}

struct Look {
    std::vector<GltfSceneMaterial> materials;  // one per material of the model, names unique
    std::vector<GltfSceneImage> images;
    std::vector<assets_detail::OutFile> files;  // the pictures, the *.material.json files and the toon shader
    Json assignment = Json::object();           // MeshRenderer.materials
    std::vector<std::string> missing;           // textures the model names that were not used
    std::vector<std::string> warnings;
};
// `folder` is the model's own (empty = no file is read); `dir` and `stem` name the files that go next to the .glb.
Result<Look> read_look(const Model& model, const assets_detail::stdfs::path& folder, const std::string& dir,
                       const std::string& stem, const std::string& file, const ImportLimits& limits);

}  // namespace fa::mmd

namespace fa::mmd {

// The rigid bodies and joints as far as SpringBones can play them (mmd_physics.cpp): an approximation.
struct Physics {
    Json component;          // SpringBones; null when nothing hangs
    Json raw;                // the bodies and joints as the file has them, for the mesh node's extras; null if none
    std::vector<int> bones;  // the bones of the chains: joints of the skin whether or not they have weights
    std::size_t chains = 0, colliders = 0;
    std::vector<std::string> warnings;
};
// `extras` (one per bone) get {chain, chainIndex, axis, length} on the bones of each chain; `keep` are bones that never
// swing (the humanoid's). `nodes` are the bones' node names, `scale` metres per unit. Every bone of a chain is a joint of
// the skin: when those and the ones `keep` and `weight` (the skin weight of each bone) hold pass the renderer's count,
// the chains with the least weight are left still.
// The bones without a parent that are, or have below them, a marked bone.
std::vector<int> roots_of(const Model& model, const std::vector<char>& marked);

Physics read_physics(const Model& model, const std::vector<std::string>& nodes, const std::set<int>& keep,
                     const std::vector<double>& weight, float scale, std::vector<Json>& extras);

}  // namespace fa::mmd
