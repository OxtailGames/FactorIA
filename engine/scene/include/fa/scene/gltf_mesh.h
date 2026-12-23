// Reads a glTF/.glb file into a MeshData (every mesh node, placed by its world transform, merged into one mesh with a submesh per material and
// part). This is what a model document's `mesh` operation (model_doc.h) and `model.import_clean` (docs/MODELING.md, "Cleaning an imported mesh")
// start from. GPU-free; the file and its buffers are read through fa::fs, so a project path works.
//
// What is read: POSITION, NORMAL, TEXCOORD_0, COLOR_0 and the indices of triangle primitives (other primitive types are skipped with a warning),
// and per material its name, base colour, metallic, roughness, emissive, double-sided, alpha mode and its textures (base colour,
// metallic-roughness, normal and its scale, occlusion and its strength, emissive; all but the base colour one only on the first uv set). Tangents are made
// again; skins, morph targets (their deltas are returned in GltfMesh::targets, and the mesh itself is the base shape), animations and texture transforms are ignored (the mesh is in its bind pose). The part of a submesh is the
// primitive's `extras.part` (what mesh.save and model.bake write), else "".
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/types.h"
#include "fa/scene/mesh_store.h"

namespace fa {

// An image that is inside the file (a .glb buffer view or a data: URI) used by material `material` (an index into the submeshes'
// materials by order of first use: GltfMesh::materials). The caller writes it to a project file and names it with
// set_gltf_image_path. A material has one entry per picture, with every map that uses it.
struct GltfEmbeddedImage {
    std::size_t material = 0;
    std::string extension;  // "png" or "jpg"
    std::vector<std::uint8_t> bytes;
    std::vector<MeshMap> maps;  // in the order of MeshMap; never empty
    bool is(MeshMap map) const;
};

struct GltfMesh {
    MeshData data;  // one submesh per (material, part), in order of first use
    std::vector<MeshMaterial>
        materials;  // the distinct materials in the order of `data.submeshes`' first use; names are unique ("material_1" when the file names none)
    std::vector<std::size_t>
        submeshMaterial;  // for each of data.submeshes: its index into `materials`, or SIZE_MAX for the default (no material)
    std::vector<GltfEmbeddedImage> embedded;
    std::vector<std::string> warnings;
    std::size_t meshNodes = 0;  // nodes that carried a mesh
    MorphSummary morphs;        // the morph targets the file has (data keeps none of them)
    MeshMorphs
        targets;  // the same targets with their deltas, one per vertex of `data` (the first mesh's target set; a primitive that
    // has another number of targets, or no targets, contributes zero deltas); empty when the file has none
};

// Sets `path` as every map of `image` in its material, in `mesh.materials` and in the submeshes that use it.
void set_gltf_image_path(GltfMesh& mesh, const GltfEmbeddedImage& image, const std::string& path);

// One node of a glTF file, for a tool that takes a model apart (vehicle.create).
struct GltfNode {
    std::string name;          // decoded; "" when the file gives none
    int parent = -1;           // index in the list, -1 = no parent
    std::vector<Vec3> points;  // the positions of its own triangle primitives, placed by the node's world transform
};
// Every node of the file in file order: the index `keep` of read_gltf_mesh takes. A file that places more than
// kMaxProceduralVertices positions is refused, as read_gltf_mesh refuses it; `limits` and the other errors are its too.
Result<std::vector<GltfNode>> read_gltf_nodes(const std::string& path, const ImportLimits& limits = {});

// `path` is project-relative (or absolute) and ends in .glb or .gltf. Errors name the file and say what is wrong. A file over `limits` (the
// project's importLimits, fa/core/import_limits.h) is refused with the teaching message of check_import_limit.
// `keep`, when given, places only the nodes whose entry is not 0 (one per node of read_gltf_nodes; a node past its end
// is left out): the other nodes add no triangles, materials, pictures or morph targets.
Result<GltfMesh> read_gltf_mesh(const std::string& path, const ImportLimits& limits = {},
                                const std::vector<std::uint8_t>* keep = nullptr);
// The same on a file already in memory (a .glb, or a .gltf whose buffers are embedded; an external .bin is looked up through fa::fs
// next to `path`, which names the file in the errors and is not read). The fuzz target `gltf` and tests call it.
Result<GltfMesh> read_gltf_mesh_bytes(const std::vector<std::uint8_t>& bytes, const std::string& path,
                                      const ImportLimits& limits = {},
                                      const std::vector<std::uint8_t>* keep = nullptr);

// The bounding box of the model (every mesh node placed by its world transform, like read_gltf_mesh) from the min/max of the POSITION
// accessors, with no buffer decoded and no mesh built. The file is still read whole (fa::fs has no ranged read, and the file may live in a
// pack), so the first call on a big model costs one file read: callers keep the answer. An error when a POSITION accessor has no min/max
// (the spec requires them), is not float32 (KHR_mesh_quantization or a normalised accessor: its min/max are not metres) or the file has no
// triangles: the caller then falls back to read_gltf_mesh.
struct GltfBounds {
    Vec3 lo{};
    Vec3 hi{};
};
Result<GltfBounds> read_gltf_bounds(const std::string& path, const ImportLimits& limits = {});

}  // namespace fa
