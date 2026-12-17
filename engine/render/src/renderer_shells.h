// The Shells component drawn (M111.5, docs/OUTDOORS.md "Shells"): fur, short grass and moss as layers of a mesh. For every MeshItem of an
// entity that has a Shells, gather() appends one copy per layer (the item itself is the base, layer 0, and is drawn as ever). The copies are
// ordinary items of the mesh pipeline, so the prepass, the shadow maps, the clustered lights, the fog and the motion vectors treat them as they
// treat any MeshRenderer; what makes a copy a layer is the in-memory material (shaders/shells.glsl) and one float of instance data, the
// layer's share of the height. All the layers of an entity are one instanced draw (they differ only in that float).
//
// The material is the same route as the impostor cards (renderer_impostor.h): an in-memory MaterialAsset with the programs of a built-in
// shader and one vec4 of instance data. Because the copies are items of the entity's own mesh, a skinned entity carries them the same way
// (M111.5b: they keep the item's Animator, so every pass poses them with its palette, and the prepass reads the palette of the frame before
// for the motion vectors); an entity that blends morph targets gets none yet.
#pragma once

#include <cstdint>
#include <map>
#include <memory>
#include <set>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "mesh_batch.h"
#include "render_internal.h"

namespace fa {
class World;
}

namespace fa::render {

// The sort key of every layer of a Shells (renderer_shells.cpp): after the scene's items and the foliage's, just below it. Keyed, so the frame
// keeps the fast sort path; the layers of one entity stay together (the sort is stable) and are drawn after the opaque meshes they sit on.
inline constexpr std::uint64_t kShellsSortKey = ~std::uint64_t(0) - 2;

// The most layer items one camera makes over every Shells together (a deterministic work count: past it the entities later in the world's
// order get none, said once). 64 layers on 256 entities.
inline constexpr int kShellsMaxItems = 16384;

class ShellsRenderer {
public:
    ShellsRenderer() = default;
    ShellsRenderer(const ShellsRenderer&) = delete;
    ShellsRenderer& operator=(const ShellsRenderer&) = delete;
    ~ShellsRenderer() { destroy(); }

    // What gather() needs of one camera of one frame.
    struct View {
        World* world = nullptr;
        gpu::Device* device = nullptr;  // the programs are made on it the first time a Shells is drawn
        Mat4 viewProj;
        bool z01 = false;
        bool linear = false;       // the scene is linear: the colours of the component are converted
        double time = 0.0;         // World::time(): the clock of the wind
        std::uint64_t serial = 0;  // Renderer::Impl::frameSerial
        float layerScale =
            1.0f;  // the share of the layers the quality asks for (1 = as authored): QualityLimits::shellLayers
        // QualityLimits::vegetationQuality: Off draws no layers at all, Cheap moves the coat with the whole wind only, Full adds the swing and the flutter.
        VegetationQuality vegetation = VegetationQuality::Full;
    };
    struct Counts {
        int entities = 0;  // entities that got layers
        int layers = 0;    // layer items appended
    };
    // Appends the layers of every item of `meshes` whose entity has a Shells, to `meshes` (and a flag per item to `blended`, kept in step: 0).
    // Call it after the culling: a layer is visible when its entity is, or when the raised box (the height, the gravity and the wind) is in the
    // view while the entity's own box is not (never when the entity was hidden by an occluder).
    Counts gather(const View& view, std::vector<MeshItem>& meshes, std::vector<char>& blended);

    // Frees every GPU resource and forgets every entry (the context is going away or the world was replaced).
    void destroy();
    std::size_t size() const { return entries_.size(); }
    // The layer items the last gather() appended (a test looks at it).
    int last_layers() const { return lastLayers_; }
    // The program was built on this GPU (false before the first Shells is drawn).
    bool program_ok() const { return matState_ > 0; }

private:
    struct Entry {
        MeshRenderer mr;               // the copy of the entity's MeshRenderer the layers point at, made once a frame
        Json params = Json::object();  // its materialParams (the draw's block, in the order of the material's params)
        std::uint64_t copiedAt = ~std::uint64_t(0);  // the frame serial `mr` was made in
        std::uint64_t seen = 0;
        std::size_t paramsHash = 0;
        bool morphWarned = false;
    };
    MaterialAsset* material(gpu::Device& device);

    std::map<std::pair<const void*, std::uint64_t>, std::unique_ptr<Entry>> entries_;  // by (world, Entity::bits())
    std::uint64_t pruned_ = ~std::uint64_t(0);
    std::unique_ptr<MaterialAsset> material_;
    gpu::Shader shaders_[6]{};  // shells, shells_skin, shadow, shadow_skin, prepass, prepass_skin
    gpu::Device* device_ = nullptr;
    int matState_ = 0;  // 0 = not tried, 1 = built, -1 = failed (said once)
    int lastLayers_ = 0;
    bool capWarned_ = false;
};

}  // namespace fa::render
