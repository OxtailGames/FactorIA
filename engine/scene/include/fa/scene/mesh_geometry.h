// GPU-free mesh geometry: the positions and triangles of a built-in primitive or a .gltf/.glb model. Physics builds its
// convex hulls and triangle-mesh colliders from this (fa_physics may not include fa_render); the renderer has its own
// loader that also reads normals, UVs and materials. Primitive sizes match the renderer's (fa_render assets.cpp).
#pragma once

#include <cstdint>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa {

struct MeshGeometry {
    std::vector<Vec3> positions;
    std::vector<std::uint32_t> indices;  // three per triangle, indexing `positions`
    Vec3 bmin{}, bmax{};                 // bounding box of `positions`
    // Ranges [first, end) of `indices` that come from glTF nodes with a mirrored transform: the winding there is the file's,
    // so by it those triangles face the other way. Empty for primitives.
    std::vector<std::pair<std::uint32_t, std::uint32_t>> mirrored;
};

// True when a transform turns the winding of a triangle round (a negative determinant: an odd number of mirrored axes).
inline bool mirrors_winding(const Mat4& m) {
    return dot(cross(m.transform_dir({1, 0, 0}), m.transform_dir({0, 1, 0})), m.transform_dir({0, 0, 1})) < 0.0f;
}

// "cube" (1 m), "sphere" (radius 0.5), "plane" (1 x 1 in XZ, y = 0), "quad" (1 x 1 in XY), "cylinder" (radius 0.5,
// height 1), "capsule" (radius 0.5, height 2: hemispheres centred at y = +-0.5), "cone" (radius 0.5, height 1, apex up).
// Anything else is a project-relative .gltf/.glb path (every mesh node, node transforms applied, triangle primitives
// only), read through fa::fs. Results are cached by name. Errors name the mesh, list the primitives and suggest a
// close one. A model over `limits` (the project's importLimits, fa/core/import_limits.h) is refused with the teaching message of
// check_import_limit. A model is cached with the limits it was read under: asked again under other limits (the project's were
// raised or lowered) it is read again, so one that was refused loads once they are raised and one over the lowered ones is refused.
// A glTF that changes on disk (size or modification time) is read again, not served from the cache.
Result<std::shared_ptr<const MeshGeometry>> load_mesh_geometry(const std::string& mesh,
                                                               const ImportLimits& limits = {});

// A name as cgltf gives it (the JSON text between the quotes, escapes and all) decoded to what the JSON means; "" for a
// null pointer, and `raw` unchanged when it is not valid JSON.
std::string gltf_name(const char* raw);

// The names of the materials a .gltf/.glb model uses on its triangle meshes (the names MeshRenderer.materialColors is keyed
// by), in file order, without duplicates; materials without a name are left out. Read through fa::fs.
Result<std::vector<std::string>> gltf_material_names(const std::string& path, const ImportLimits& limits = {});

// The name a mesh is cached under: primitive names lower-cased, paths as written. Use it as a key for per-mesh data.
std::string mesh_key(const std::string& mesh);

}  // namespace fa
