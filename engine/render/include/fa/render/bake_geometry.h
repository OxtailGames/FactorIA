// The CPU side of a MeshRenderer's vertices, for tools that record them (`model.bake_cache`, M119): what the renderer's vertex
// stage does to a mesh, done in memory. A mesh is read once (BakeModel::load), then posed for any entity state: its morph
// targets first, then the skin of its Animator, with the same selection of targets and the same blend of joints as the draw and
// the ray tracing scene (morph.h, rt_skin.h). GPU-free: reads glTF files through fa::fs.
//
// Every submesh has a vertex range of its own (a vertex two submeshes of a procedural mesh share is repeated), so a caller may
// give each its own vertex colour.
#pragma once

#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa {
class World;
struct Animator;
struct MorphWeights;
}  // namespace fa

namespace fa::render {

struct BakeSubmesh {
    std::string material;  // the glTF or procedural material name, "" when it has none
    Color baseColor{1, 1, 1,
                    1};  // the model's base colour factor (linear; MeshRenderer.materialColors replaces it by name)
    std::optional<float> metallic, roughness;  // the model's factors, when it has a material with them
    bool ownTexture = false;                   // the model brings a base colour or normal picture for it
    bool ownFinish = false;                    // emissive, double sided or blended / clipped by the model
    std::uint32_t firstVertex = 0, vertexCount = 0;
    std::uint32_t firstIndex = 0, indexCount = 0;
};

class BakeModel {
public:
    struct Data;  // opaque: what load() read

    // `mesh` is a MeshRenderer.mesh value: "" or a primitive name, a procedural "mesh:N" of `world`, or a .gltf/.glb path. Fails,
    // saying what to change, for a voxel volume, a missing or unreadable file and a mesh without triangles.
    static Result<BakeModel> load(const World& world, const std::string& mesh, const ImportLimits& limits = {});

    std::size_t vertex_count() const;
    const std::vector<BakeSubmesh>& submeshes() const;
    const std::vector<float>& uvs() const;              // 2 per vertex
    const std::vector<float>& colors() const;           // 4 per vertex: COLOR_0 as stored, white when the mesh has none
    const std::vector<std::uint32_t>& indices() const;  // three per triangle, into the whole vertex list
    bool wind_data() const;                             // the mesh carries the vertex wind channel (COLOR_1)

    // Positions and unit normals (3 per vertex, in the entity's own space) as the renderer draws them for an entity with these
    // components; either may be null.
    void pose(const Animator* animator, const MorphWeights* weights, std::vector<float>& positions,
              std::vector<float>& normals) const;

private:
    std::shared_ptr<const Data> data_;
};

}  // namespace fa::render
