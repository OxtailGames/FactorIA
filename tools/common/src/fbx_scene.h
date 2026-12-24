// The meaning of an FBX document (fbx_document.h) as a GltfScene (fa/tooling/gltf_scene.h). Private to the fbx_*.cpp
// files; assets_fbx.cpp calls build_scene.
//
//   fbx_scene.cpp     objects, connections, properties, the node tree and its transforms, axes, cameras and lights
//   fbx_mesh.cpp      geometry, material slots, skins and blend shapes
//   fbx_material.cpp  materials and textures
//   fbx_anim.cpp      animation stacks
//
// Everything is computed in double and with fa::det, in the order of the file, so the same file gives the same bytes on
// every platform.
#pragma once

#include <array>
#include <cstdint>
#include <filesystem>
#include <map>
#include <optional>
#include <set>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/tooling/gltf_scene.h"
#include "fbx_document.h"

namespace fa::fbx {

struct Options {
    double scale = 1.0;                 // multiplies the file's unit
    std::optional<GltfAxis> up, front;  // override GlobalSettings
    bool meshes = true, materials = true, skins = true, blendShapes = true, animations = true, cameras = true,
         lights = true;
};

struct Built {
    GltfScene scene;  // already in glTF's conventions
    struct File {
        std::string name;  // a file name next to the .glb (GltfSceneImage::uri)
        std::vector<std::uint8_t> bytes;
    };
    std::vector<File> textures;
    std::vector<std::string> warnings;
    Json details;  // counts, conventions, clips, missingTextures
};

// `sourceDir` is the folder textures are looked up in (empty = read no file). `file` names the FBX in errors.
Result<Built> build_scene(const Document& doc, const Options& options, const std::filesystem::path& sourceDir,
                          const ImportLimits& limits, std::string_view file);

// ---- math -----------------------------------------------------------------------------------------------------

struct D3 {
    double x = 0, y = 0, z = 0;
    D3 operator+(D3 o) const { return {x + o.x, y + o.y, z + o.z}; }
    D3 operator-(D3 o) const { return {x - o.x, y - o.y, z - o.z}; }
    D3 operator*(D3 o) const { return {x * o.x, y * o.y, z * o.z}; }
    D3 operator*(double s) const { return {x * s, y * s, z * s}; }
    D3 operator-() const { return {-x, -y, -z}; }
    bool operator==(const D3&) const = default;
    double operator[](int i) const { return i == 0 ? x : i == 1 ? y : z; }
    double& at(int i) { return i == 0 ? x : i == 1 ? y : z; }
    Vec3 vec3() const { return {float(x), float(y), float(z)}; }
};

struct DQuat {
    double x = 0, y = 0, z = 0, w = 1;
    DQuat operator*(const DQuat& q) const {
        return {w * q.x + x * q.w + y * q.z - z * q.y, w * q.y - x * q.z + y * q.w + z * q.x,
                w * q.z + x * q.y - y * q.x + z * q.w, w * q.w - x * q.x - y * q.y - z * q.z};
    }
    DQuat conjugate() const { return {-x, -y, -z, w}; }
    D3 rotate(D3 v) const {
        const D3 u{x, y, z};
        auto cross = [](D3 a, D3 b) { return D3{a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; };
        const D3 t = cross(u, v) * 2.0;
        return v + t * w + cross(u, t);
    }
    Quat quat() const { return {float(x), float(y), float(z), float(w)}; }
};

// Euler angles in degrees, applied in the order an FBX RotationOrder names (0 XYZ = X first, then Y, then Z; 1 XZY,
// 2 YZX, 3 YXZ, 4 ZXY, 5 ZYX).
DQuat euler_quat(D3 degrees, int order);

// A 4x4 affine matrix, column-major like Mat4 (translation in 12..14), in double.
struct DMat {
    std::array<double, 16> m{1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
    static DMat trs(D3 t, const DQuat& r, D3 s);
    DMat operator*(const DMat& o) const;
    D3 point(D3 p) const;
    D3 direction(D3 v) const;
    // The inverse of the upper 3x3, transposed: what normals are turned by. `det` receives the determinant.
    std::array<double, 9> normal_matrix(double& det) const;
    bool inverse(DMat& out) const;         // false when singular
    double distance(const DMat& o) const;  // largest difference of an element
};

// ---- the objects of the file -------------------------------------------------------------------------------------

struct Object {
    std::int64_t id = 0;
    std::string kind;      // Model, Geometry, Material, Texture, Video, Deformer, NodeAttribute, AnimationStack...
    std::string name;      // without its "Kind::" prefix
    std::string subclass;  // Mesh, LimbNode, Camera, Light, Skin, Cluster, BlendShape, BlendShapeChannel, Shape...
    const Node* node = nullptr;
};

struct Link {
    std::int64_t other = 0;
    std::string property;  // "" for an object-object connection
};

// A Model: one node of the tree, with the pieces of its transform (all in the file's units and axes).
struct Model {
    const Object* object = nullptr;
    int parent = -1;  // a model index
    int node = -1;    // the GltfScene node
    D3 t, r, s{1, 1, 1};
    D3 preRotation, postRotation, rotationOffset, rotationPivot, scalingOffset, scalingPivot;
    int rotationOrder = 0;
    bool rotationActive = false;
    int inheritType = 1;
    D3 geometricT, geometricR, geometricS{1, 1, 1};
    double inheritScale = 1.0;  // InheritType "Rrs": the parent's uniform scale, divided out of this node's
    bool visible = true;

    // The local transform for these values of Lcl Translation / Rotation / Scaling.
    D3 translation_at(D3 lclT, D3 lclR, D3 lclS) const;
    DQuat rotation_at(D3 lclR) const;
    D3 scale_at(D3 lclS) const { return lclS * (1.0 / inheritScale); }
    // True when the translation does not depend on the rotation or the scaling (no pivot or offset needs them).
    bool translation_is_independent() const;
};

// One BlendShapeChannel of a mesh: its shapes in the order of their full weights and the morph target of each.
struct MorphChannel {
    std::int64_t id = 0;
    double percent = 0.0;  // the rest DeformPercent
    std::vector<double> fullWeights;
    std::vector<int> targets;
    // The weight of target `at` (a position in `targets`) for a DeformPercent: linear between the in-between shapes.
    double weight(std::size_t at, double deformPercent) const;
};

// A texture's file as it was found: PNG or JPEG bytes (other formats are converted to PNG).
struct Picture {
    std::string stem, extension;  // ".png" or ".jpg"
    std::vector<std::uint8_t> bytes;
};

struct Importer {
    const Document& doc;
    const Options& options;
    const std::filesystem::path& sourceDir;
    const ImportLimits& limits;
    std::string file;

    Built out;
    std::vector<const Object*> order;                            // every object, in file order
    std::map<std::int64_t, Object> objects;                      // by id
    std::map<std::int64_t, std::vector<Link>> sources, targets;  // what connects into / from an id, in file order
    std::map<std::string, std::vector<const Node*>> templates;   // ObjectType -> its templates' Properties70
    std::vector<Model> models;
    std::map<std::int64_t, int> modelOf;  // object id -> model index
    double frameRate = 30.0;
    double ticksPerSecond = 46186158000.0;                 // of KeyTime and of the stacks' LocalStart / LocalStop
    std::vector<std::vector<MorphChannel>> morphChannels;  // per GltfScene mesh
    std::map<int, int> meshNodeOf;                         // model index -> the node that holds its mesh
    std::set<std::string> warned;
    std::vector<int> topological;  // the model indices, parents before children
    std::vector<DMat> restGlobal;  // each model's rest transform in the scene
    std::uint64_t earWork = 0;     // the ear clipping done so far (fbx_mesh.cpp has its budget)

    // Each distinct text once.
    void warn(const std::string& text) {
        if (warned.insert(text).second) out.warnings.push_back(text);
    }
    Error error(const std::string& what, const std::string& hint = kExportAgain) const;

    // Properties70: the `P` record of `name` on the object, or in the template of its kind; null = not set.
    const Node* property(const Object& object, std::string_view name) const;
    double number(const Object& object, std::string_view name, double fallback) const;
    D3 vector(const Object& object, std::string_view name, D3 fallback) const;
    std::string string(const Object& object, std::string_view name) const;

    // The objects connected into `id` whose kind (and, when not empty, subclass) match, in file order.
    std::vector<const Object*> connected(std::int64_t id, std::string_view kind, std::string_view subclass = {}) const;
    const Object* find(std::int64_t id) const;

    Result<void> read_objects();
    Result<void> read_models();
    Result<void> build_meshes();         // fbx_mesh.cpp
    int material(const Object& object);  // fbx_material.cpp: the GltfScene material of a Material object
    Result<void> build_animations();     // fbx_anim.cpp

    std::map<std::int64_t, int> materialOf;
    std::map<std::string, std::optional<Picture>> pictures;  // by source; empty = missing or unreadable
    std::map<std::string, int> imageOf;                      // source (or packed pair) -> GltfScene image
    std::set<std::string> fileNames;                         // lower case: the sidecars written so far
    std::map<std::string, int> nextFileName;                 // unique_name's memory for `fileNames`
    std::multimap<std::size_t, int> imageByHash;             // of its bytes -> GltfScene image
    std::uint64_t textureBytes = 0;
};

// `base`, or base_2, base_3... when `used` already holds it. `next` remembers where each base got to, so that many equal
// names cost no more than distinct ones.
inline std::string unique_name(std::set<std::string>& used, std::map<std::string, int>& next, const std::string& base) {
    std::string name = base;
    int& n = next[base];
    while (!used.insert(name).second) {
        n = n < 2 ? 2 : n + 1;
        name = base + "_" + std::to_string(n);
    }
    return name;
}

// A number of a list that was read as integers or reals.
inline std::size_t array_size(const Value* v) { return v ? (v->ints.empty() ? v->reals.size() : v->ints.size()) : 0; }
inline double array_number(const Value& v, std::size_t i) { return v.ints.empty() ? v.reals[i] : double(v.ints[i]); }
// The array of the child record `name` ("Vertices": the one array value), or null.
const Value* child_array(const Node& node, std::string_view name);
// The array as ints (reals are refused: false) and as finite doubles (false on NaN or infinity).
bool read_ints(const Value* v, std::vector<std::int64_t>& out);
bool read_doubles(const Value* v, std::vector<double>& out);
// 16 numbers in the child record `name`; nothing when they are not there or not finite.
std::optional<DMat> child_matrix(const Node& node, std::string_view name);
// A float that is zero when the double is not finite or out of a float's range.
float to_float(double v);

}  // namespace fa::fbx
