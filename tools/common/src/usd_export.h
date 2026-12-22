// scene.export_usd: a World (a scene or a prefab) written as USD text. Private to the usd_export*.cpp files.
//
//   usd_export_model.cpp    a .gltf/.glb or a built-in primitive as nodes, meshes, materials, skins and clips
//   usd_export_scene.cpp    the entities of a World as a Document
//   usd_export_write.cpp    a Document as .usda text
//   usd_export_command.cpp  the command: its arguments, the files it writes (.usda and textures, or .usdz)
//
// Everything is in the order of the world and of the files it reads, so the same input gives the same bytes.
#pragma once

#include <array>
#include <cstdint>
#include <map>
#include <memory>
#include <optional>
#include <set>
#include <string>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/skeleton.h"

namespace fa {
class World;
class CommandRegistry;
}  // namespace fa

namespace fa::usdx {

// What one export may write, so that a huge scene fails with a message instead of filling memory and disk.
inline constexpr std::size_t kMaxVertices = 4'000'000;
inline constexpr std::size_t kMaxPrims = 100'000;
inline constexpr std::size_t kMaxPoseSamples = 3'000'000;  // joints (or nodes) times the key times of their clips
inline constexpr double kTimeCodesPerSecond = 30.0;

struct Trs {
    Vec3 t{0, 0, 0};
    Quat r{};
    Vec3 s{1, 1, 1};
};

// ---- a model read for export -------------------------------------------------------------------------------------

struct BlendShape {
    std::string name;
    std::vector<float> positions, normals;  // offsets, one per vertex; normals may be empty
};

struct Geometry {
    std::vector<float> positions, normals, uvs, uvs1, colors;  // colours are RGBA; the last three may be empty
    std::vector<std::uint32_t> indices;                        // three per triangle
};

struct Primitive {
    Geometry geometry;
    int material = -1;
    int influences = 0;  // 0 = not skinned
    std::vector<std::uint32_t> joints;
    std::vector<float> weights;
    std::vector<BlendShape> shapes;
};

struct ModelMesh {
    std::string name;
    std::vector<Primitive> primitives;
    std::vector<float> shapeWeights;  // the defaults, one per blend shape of the first primitive
};

struct ModelMaterial {
    std::string name;
    std::array<float, 4> baseColor{1, 1, 1, 1};  // linear
    std::array<float, 3> emissive{0, 0, 0};      // linear, already times its strength
    bool hasPbr = false;
    float metallic = 0, roughness = 0.5f;
    int alphaMode = 0;  // 0 opaque, 1 mask, 2 blend
    float alphaCutoff = 0.5f;
    bool doubleSided = false;
    float clearcoat = 0, clearcoatRoughness = 0.03f, ior = 1.5f;
    float normalScale = 1, occlusionStrength = 1;
    int base = -1, metalRough = -1, normal = -1, occlusion = -1, emissiveMap = -1;  // images
    std::vector<std::string> unsupported;                                           // what the glTF material also says
};

struct ModelImage {
    std::string key;   // what makes two of them the same file
    std::string stem;  // the name its file takes
    std::vector<std::uint8_t> bytes;
};

struct ModelNode {
    std::string name;
    int parent = -1;
    Trs local;
    int mesh = -1, skin = -1;
};

struct ModelSkin {
    std::string name;
    std::vector<int> joints;  // nodes
    std::vector<Mat4> inverseBind;
};

struct Model {
    std::vector<ModelNode> nodes;  // the glTF's, in its order
    std::vector<ModelMesh> meshes;
    std::vector<ModelMaterial> materials;
    std::vector<ModelImage> images;
    std::vector<ModelSkin> skins;
    std::vector<AnimClip> clips;  // their channels name nodes of `nodes`
    std::vector<std::string> notes;
};

// Any picture the engine decodes as PNG or JPEG bytes (those two are kept as they are); false when it cannot be read.
bool to_png_or_jpeg(std::vector<std::uint8_t>& bytes, const ImportLimits& limits);
// `path` is project-relative (the VFS project root is set). The Error names the file.
Result<Model> read_model(const std::string& path, const ImportLimits& limits);
// cube, sphere, plane, cylinder, capsule, cone or quad as a model of one node; nullopt for any other name.
std::optional<Model> primitive_model(const std::string& name);

// ---- the document ------------------------------------------------------------------------------------------------

struct Material {
    std::string name;  // a prim name, unique among the materials
    std::array<float, 4> baseColor{1, 1, 1, 1};
    std::array<float, 3> emissive{0, 0, 0};
    float metallic = 0, roughness = 0.5f;
    int alphaMode = 0;
    float alphaCutoff = 0.5f;
    float clearcoat = 0, clearcoatRoughness = 0.03f, ior = 1.5f;
    float normalScale = 1;
    int base = -1, metalRough = -1, normal = -1, occlusion = -1, emissiveMap = -1;  // Document::images
    std::array<float, 2> uvScale{1, 1};
};

struct Image {
    std::string file;  // a file name, unique whatever the case
    std::vector<std::uint8_t> bytes;
};

struct Subset {
    std::uint32_t start = 0, count = 0;  // in triangles
    int material = -1;                   // Document::materials
};

struct Mesh {
    Geometry geometry;
    std::vector<Subset> subsets;  // they cover every triangle, in order
    bool doubleSided = false;
    std::vector<BlendShape> shapes;
    std::string skeleton;   // the Skeleton prim's path ("" = not skinned)
    std::string animation;  // the SkelAnimation prim's path its blend shape weights come from ("" = none)
    int influences = 0;
    bool rigid = false;  // one set of `influences` joints for the whole mesh
    std::vector<std::uint32_t> joints;
    std::vector<float> weights;
};

struct Animation {
    std::vector<std::string> joints;      // empty: blend shape weights only
    std::vector<double> times;            // time codes, ascending; empty = one value, not sampled
    std::vector<std::vector<Trs>> poses;  // [time][joint]
    std::vector<std::string> shapes;
    std::vector<std::vector<float>> weights;  // [time][shape]
};

struct Skeleton {
    std::vector<std::string> joints;  // paths inside the skeleton, parents first
    std::vector<Mat4> bind;           // skeleton space
    std::vector<Trs> rest;            // local
    std::string animation;            // the SkelAnimation prim that plays ("" = none)
};

struct Camera {
    bool orthographic = false;
    float fov = 60, size = 5, nearPlane = 0.1f, farPlane = 1000, aspect = 16.0f / 9.0f;
};

struct Light {
    Color color{1, 1, 1, 1};  // linear
    float intensity = 1;
    float angle = 0, softness = 0;  // a spot's cone (half angle, degrees); 0 = not a spot
    float width = 1, height = 1;    // an area light
};

enum class PrimKind : std::uint8_t {
    Xform,
    SkelRoot,
    Mesh,
    Skeleton,
    SkelAnimation,
    Camera,
    DistantLight,
    SphereLight,
    RectLight,
    DiskLight,
    CylinderLight,
};

struct Prim {
    PrimKind kind = PrimKind::Xform;
    std::string name, displayName;  // displayName: the entity's or node's own name when `name` had to differ
    std::optional<Trs> local;
    bool visible = true;
    std::vector<double> times;  // the node is animated: its transform at these time codes
    std::vector<Trs> samples;
    int index = -1;  // into the Document's list for this kind
    std::vector<Prim> children;
};

struct Document {
    std::string root;         // the name of the default prim
    std::vector<Prim> prims;  // below it
    std::vector<Mesh> meshes;
    std::vector<Material> materials;
    std::vector<Image> images;
    std::vector<Skeleton> skeletons;
    std::vector<Animation> animations;
    std::vector<Camera> cameras;
    std::vector<Light> lights;
    double endTime = 0;  // time codes; 0 = nothing moves
    std::vector<std::string> notExpressed;
    std::size_t entities = 0;
};

struct BuildOptions {
    std::string rootName;
    ImportLimits limits;
    float aspect = 16.0f / 9.0f;  // the project's design size, for cameras
    float designHeight = 720;     // for an orthographic camera of orthoSize 0
};

// `sources` gets the project-relative path of every file the export reads.
Result<Document> build_document(const World& world, const BuildOptions& options, std::set<std::string>& sources);

// The .usda text. `textureFolder` is what comes before an image's file name ("textures/").
std::string write_usda(const Document& document, const std::string& textureFolder);

// A USD identifier out of any name.
std::string identifier(const std::string& name, const char* fallback);

void register_usd_export_command(CommandRegistry& registry, const std::string& projectDir);

}  // namespace fa::usdx
