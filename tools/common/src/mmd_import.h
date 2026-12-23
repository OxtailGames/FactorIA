// What the parts of the MikuMikuDance model importer share (assets_mmd.cpp builds the model, its materials are in
// mmd_look.cpp) and what a .vmd import reads back from a model it made (docs/assets/ASSETS_CHARACTERS.md, "MMD").
#pragma once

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
