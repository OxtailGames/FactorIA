// What the three parts of the VRM importer share (docs/assets/ASSETS_CHARACTERS.md, "VRM"): assets_vrm.cpp reads the
// file and builds the model (normalised rest pose, meshes, expressions as morph targets), assets_vrm_rig.cpp the
// bones, the springs, the expressions and the look, assets_vrm_look.cpp the materials and the licence.
//
// A VRM is a binary glTF with extensions: VRMC_vrm (1.0, with VRMC_springBone, VRMC_materials_mtoon and
// VRMC_node_constraint) or VRM (0.x). Everything they hold is read from the JSON chunk through the helpers below: a
// hostile or damaged file may put any type and any number anywhere.
#pragma once

#include <map>
#include <string>
#include <string_view>
#include <vector>

#include "assets_internal.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/scene/gltf_file.h"
#include "fa/tooling/gltf_scene.h"

namespace fa::vrm_detail {

struct VrmFile {
    const cgltf_data* data = nullptr;
    Json gltf;         // the whole JSON chunk
    Json vrm;          // extensions.VRMC_vrm (1.0) or extensions.VRM (0.x)
    bool v1 = false;   // VRM 1.0
    std::string name;  // the file's name, for messages
    ImportLimits limits;
    std::vector<std::string> warnings;
    // The nodes, filled before anything else reads them.
    std::vector<std::string> nodeNames;  // one per node, unique and not empty
    std::vector<int> parents;            // -1 = a root
    std::vector<std::vector<int>> children;
    std::vector<Mat4> world;  // at rest, as the file has it

    // Once per message, and never more than kMaxWarnings of them.
    void warn(const std::string& message);
    // VRM 0.x faces -Z and the engine's characters face +Z: a half turn about +Y. VRM 1.0 already does.
    Vec3 turn(Vec3 v) const { return v1 ? v : Vec3{-v.x, v.y, -v.z}; }
    // Where a node is at rest, turned to the engine's front.
    Vec3 position(int node) const { return turn(world[std::size_t(node)].translation()); }
};

// The member or element, or a null value when `j` is not an object or array that has it.
const Json& at(const Json& j, const char* key);
const Json& at(const Json& j, std::size_t i);
std::size_t size_of(const Json& j);  // the elements of an array, else 0
// An integer in 0..count-1, else -1.
int index_of(const Json& j, std::size_t count);
// A finite number clamped to [lo, hi], else `fallback`.
float number(const Json& j, float fallback, float lo, float hi);
// A string without control characters, cut at a character boundary to at most `max` bytes; else "".
std::string text_of(const Json& j, std::size_t max);
// [x, y, z] or {"x", "y", "z"}; a part that is not a number keeps the fallback's.
Vec3 vector3(const Json& j, Vec3 fallback);
// Rounded to `decimals` decimals, never -0.
double rounded(double v, int decimals);
// `base`, or `base` with "_2", "_3"... when it is taken; the result is added to `used` (compared without case).
std::string unique_name(const std::string& base, std::map<std::string, int>& used);

// ---------------------------------------------------------------------------------------------- assets_vrm_rig.cpp --

// The humanoid bones by their VRM 1.0 names ("hips", "leftUpperArm"...), 0.x files included.
std::map<std::string, int> read_humanoid(VrmFile& file);
// Writes each bone's role into the node extras, as rig.bake does (SkelNode::role). `eyes`: tag the eye bones too.
void tag_bones(const std::map<std::string, int>& bones, bool eyes, std::vector<Json>& extras);

struct Expression {
    std::string name;  // the morph target's name ("aa", "blink", "happy", or the file's own)
    struct Bind {
        int node = -1;  // VRM 1.0 binds name a node, 0.x a mesh
        int mesh = -1;
        int target = -1;
        float weight = 0.0f;  // 0..1
    };
    std::vector<Bind> binds;
    bool binary = false;
    int materialBinds = 0;  // colour and texture-transform binds, which morph targets cannot do
    bool overrides =
        false;  // blocks or softens blinking, looking or the mouth while it is on (1.0), which Face does not
};
std::vector<Expression> read_expressions(VrmFile& file);

struct Look {
    bool bones = true;                           // the eyes turn (else the lookUp... expressions move them)
    float yawLimit = 40.0f, pitchLimit = 25.0f;  // Face.lookYawLimit, Face.lookPitchLimit
};
Look read_look(VrmFile& file);

struct Springs {
    Json component;          // a SpringBones component, null when there is no chain
    std::vector<int> nodes;  // the bones of the chains
    int chains = 0, colliders = 0;
};
// Also writes {chain, chainIndex, axis, length} into the node extras of the chain bones.
Springs read_springs(VrmFile& file, std::vector<Json>& extras);

struct Constraints {
    Json component;          // a BoneConstraints component, null when there is none
    std::vector<int> nodes;  // the constrained bones and their sources
    int count = 0;
};
// VRMC_node_constraint of the nodes, with its axes turned into the normalised rest pose (every rest rotation identity).
Constraints read_constraints(VrmFile& file);

// The first-person annotations, written into the node extras ("vrmFirstPerson") and returned as [{node, type}].
Json read_first_person(VrmFile& file, std::vector<Json>& extras);

// --------------------------------------------------------------------------------------------- assets_vrm_look.cpp --

struct Materials {
    std::vector<GltfSceneMaterial> materials;   // one per material of the file, names unique
    std::vector<GltfSceneImage> images;         // the pictures the materials use
    std::vector<assets_detail::OutFile> files;  // those pictures, the *.material.json files and the toon shader
    Json assignment = Json::object();           // MeshRenderer.materials: {glTF material name: material file}
};
// `dir` (the model's folder with its '/', or empty) and `stem` name the files next to the model.
Result<Materials> read_materials(VrmFile& file, const std::string& dir, const std::string& stem);

struct Meta {
    Json provenance = Json::object();  // for assets.json
    Json details = Json::object();
    std::vector<std::uint8_t> thumbnail;  // empty = none
    std::string thumbnailExtension;       // ".png" or ".jpg"
};
Meta read_meta(VrmFile& file);

}  // namespace fa::vrm_detail
