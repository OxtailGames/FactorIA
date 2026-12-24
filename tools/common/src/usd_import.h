// The meaning of a composed USD stage (usd_stage.h) as a GltfScene (fa/tooling/gltf_scene.h). Private to the usd_*.cpp
// files; assets_usd.cpp calls build_scene.
//
//   usd_scene.cpp     the traversal, transforms, cameras, lights, instancers, units and axes
//   usd_mesh.cpp      geometry, subsets as material slots, skin weights and blend shapes
//   usd_material.cpp  UsdPreviewSurface materials and their textures
//   usd_anim.cpp      skeletons and the clip
//
// Everything is computed in double and with fa::det, in the order of the stage, so the same files give the same bytes on
// every platform.
#pragma once

#include <array>
#include <cstdint>
#include <map>
#include <memory>
#include <optional>
#include <set>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/tooling/gltf_scene.h"
#include "fbx_scene.h"
#include "usd_stage.h"

namespace fa::usd {

// The vector, quaternion and matrix types of the FBX reader: plain math in double.
using fbx::D3;
using fbx::DMat;
using fbx::DQuat;

struct Options {
    double scale = 1.0;                 // multiplies the stage's metersPerUnit
    std::optional<GltfAxis> up, front;  // override the stage's upAxis
    bool meshes = true, materials = true, skins = true, blendShapes = true, animations = true, cameras = true,
         lights = true;
    std::map<std::string, std::string> variants;  // set name or "/Prim{set}" -> variant
    std::string clipName;                         // the name of the clip
};

struct Built {
    GltfScene scene;  // already in glTF's conventions
    struct File {
        std::string name;  // a file name next to the .glb (GltfSceneImage::uri)
        std::vector<std::uint8_t> bytes;
    };
    std::vector<File> textures;
    std::vector<std::string> warnings;
    Json details;
};

// `root` is the source's layer, `files` reads what it names. `name` is the source file in errors.
Result<Built> build_scene(Files& files, Budget& budget, const Loaded& root, const Options& options,
                          const std::string& name);

// ---- shared by the parts ---------------------------------------------------------------------------------------

struct Binding {
    std::string material;  // the bound Material prim, a stage path ("" = none)
    bool stronger = false;
};

// One copy a PointInstancer makes of a prototype, and the copy that one is inside of.
struct CopyScope {
    std::string prototype;   // its path
    std::uint32_t copy = 0;  // the number of the copy
    std::shared_ptr<const CopyScope> outer;
};

// What a prim inherits from the prims above it.
struct Context {
    Binding material;
    std::string skeleton, animation;        // skel:skeleton, skel:animationSource: stage paths
    std::string purpose;                    // the nearest one a prim or one above it declares
    std::shared_ptr<const CopyScope> copy;  // the innermost copy it is in (null = none)
};

// The copy that brings its own `path`: the innermost whose prototype holds it. Null when it is outside all of them.
inline const CopyScope* copy_of(const std::string& path, const Context& context) {
    const CopyScope* scope = context.copy.get();
    while (scope && !path_within(path, scope->prototype)) scope = scope->outer.get();
    return scope;
}

// How a material moves the texture coordinates: u' = a u + b v + tx, v' = c u + d v + ty (before v is flipped).
struct UvMap {
    double a = 1, b = 0, c = 0, d = 1, tx = 0, ty = 0;
    bool operator==(const UvMap&) const = default;
};

struct MaterialRef {
    int index = -1;  // the GltfScene material
    UvMap uv;
    std::string uvSet;  // the primvar its textures read ("" = the mesh's default set)
};

// A texture's file: PNG or JPEG bytes (other formats are converted to PNG).
struct Picture {
    std::string key, stem;  // where it was found, and the name of its sidecar
    bool jpeg = false;
    std::vector<std::uint8_t> bytes;
};

struct MeshJob {
    Prim* prim = nullptr;
    int node = -1;
    Context context;
};

// One morph target, for the weights of a clip.
struct MorphUse {
    int node = -1;  // the node that holds the mesh
    int mesh = -1;
    std::vector<std::string> names;  // of the targets, in order
    std::string animation;           // the SkelAnimation prim
};

struct Skeleton {
    int node = -1;  // the Skeleton prim's node
    std::vector<std::string> joints;
    std::vector<int> nodes;  // one per joint
    std::vector<DMat> bind;  // skeleton space
    std::string animation;   // the SkelAnimation prim ("" = none found yet)
};

inline constexpr std::size_t kMaxWarnings = 400;

struct Importer {
    Stage& stage;
    Files& files;
    Budget& budget;
    const Options& options;
    std::string file;

    Built out;
    double startTime = 0.0;  // the stage's startTimeCode, when it authors one
    bool hasStartTime = false;
    double timeCodesPerSecond = 24.0;
    double metersPerUnit = 0.01;

    std::set<std::string> warned, missingTextures;
    void warn(const std::string& text) {
        // Capped: a file can make one per prim.
        if (warned.size() > kMaxWarnings || !warned.insert(text).second) return;
        out.warnings.push_back(warned.size() <= kMaxWarnings ? text : "Further warnings are left out.");
    }
    Error error(const std::string& where, const std::string& what,
                const std::string& hint = "Fix it in the program that wrote the file and export it again.") const {
        return Error{file + ": " + where + ": " + what, hint};
    }

    // usd_scene.cpp
    std::vector<MeshJob> meshJobs;
    std::map<std::string, int> nodeOfPath;
    std::map<int, Prim*> animatedNodes;  // node -> the prim whose xform ops change in time
    std::size_t instances = 0;
    std::uint32_t copies = 0;

    Result<int> add_node(const std::string& name, int parent);
    Result<void> visit(Prim& prim, int parent, Context context, int instancerDepth);
    // The prim's local transform at a time (no time: at rest). `reset`: it does not inherit its parents'.
    DMat local_transform(const Prim& prim, const double* time, bool& reset);
    void place(GltfSceneNode& node, const DMat& matrix, const std::string& path);
    void bind_context(const Prim& prim, Context& context);

    // The value of an attribute at rest; null when the prim does not give it.
    ValuePtr value(const Prim& prim, std::string_view name) const { return stage.attribute(prim, name).rest(); }
    // USD hands some properties down the hierarchy: the prim that gives `name` to `prim` is itself, else the nearest one
    // above that authors it. Of the primvars only a constant one is handed down (no interpolation is constant), and a
    // nearer one with another interpolation blocks those above it.
    const Prim& holder(const Prim& prim, std::string_view name) const {
        if (stage.attribute(prim, name)) return prim;
        for (const Prim* p = prim.parent; p; p = p->parent) {
            if (!stage.attribute(*p, name)) continue;
            const std::string interpolation = stage.interpolation(*p, name);
            return interpolation.empty() || interpolation == "constant" ? *p : prim;
        }
        return prim;
    }
    ValuePtr inherited(const Prim& prim, std::string_view name) const { return value(holder(prim, name), name); }
    double number(const Prim& prim, std::string_view name, double fallback) const;
    std::string token(const Prim& prim, std::string_view name) const;

    // usd_mesh.cpp
    std::map<std::vector<std::uintptr_t>, int> meshCache;
    std::map<std::string, int> skinCache;  // skeleton node and geomBindTransform -> GltfScene skin
    std::size_t totalVertices = 0, totalCorners = 0;
    std::uint64_t earWork = 0;
    std::vector<MorphUse> morphUses;

    Result<void> build_mesh(const MeshJob& job);

    // usd_material.cpp
    std::map<std::string, MaterialRef> materialCache;
    std::map<std::string, int> materialBySignature;
    std::map<std::string, int> imageCache;  // a source picture or a packed pair -> GltfScene image
    std::map<std::string, std::shared_ptr<const Picture>> pictures;  // by source; null = missing or unreadable
    std::set<std::string> fileNames;                                 // lower case: the sidecars written so far
    std::uint64_t textureBytes = 0;

    Result<MaterialRef> material(const std::string& path, bool doubleSided);
    // What a mesh without a material shows: its constant displayColor.
    int plain_material(const std::array<double, 4>& color, bool doubleSided, bool translucent);
    int add_material(GltfSceneMaterial material);

    // usd_anim.cpp
    std::map<std::string, Skeleton> skeletons;

    Result<Skeleton*> skeleton(const std::string& path, int parent, const Context& context);
    Result<void> build_clip();
};

}  // namespace fa::usd
