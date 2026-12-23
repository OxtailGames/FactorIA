// The usual Japanese names of a MikuMikuDance model's bones and morphs: their ASCII names for the engine, and which
// bones are the humanoid's. A name the table lacks keeps its English or ASCII name, else gets its number. Tooling only.
#pragma once

#include <cstddef>
#include <map>
#include <string>
#include <string_view>

#include "mmd_model.h"

namespace fa::mmd {

// The table's name of a bone or a morph ("" = not in the table). Full width letters and digits count as ASCII ones.
std::string known_bone_name(std::string_view japanese);
std::string known_morph_name(std::string_view japanese);
// The name the engine uses: the table's, else the English one or the file's own when plain ASCII, else
// "<kind>_<index>". Not made unique.
std::string engine_bone_name(const Bone& bone, std::size_t index);
std::string engine_morph_name(const Morph& morph, std::size_t index);
// The humanoid bones by their VRM 1.0 names ("hips", "leftUpperArm"...) to bone indices; empty when the model has no
// legs or no upper body by the usual names. A leg takes the "D" bones when the model has them: they carry the weights.
std::map<std::string, int> humanoid_bones(const Model& model);

}  // namespace fa::mmd
