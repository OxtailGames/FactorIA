#pragma once
// The renderer's rules for a mesh whose file has no normals or no tangents (engine/render/src/assets.cpp), over flat
// arrays. mesh_store.cpp defines them; the cluster reader (mesh_cluster_model.cpp) uses them too.

#include <cstdint>
#include <vector>

namespace fa::mesh_attributes {

// Area-weighted smooth normals over the triangles that share a vertex: 3 floats per vertex.
void compute_normals(const std::vector<float>& pos, const std::vector<std::uint32_t>& idx, std::vector<float>& out);
// Tangent towards growing u, the sign of the bitangent in w: 4 floats per vertex. `uv` has 2 floats per vertex.
void compute_tangents(const std::vector<float>& pos, const std::vector<float>& nrm, const std::vector<float>& uv,
                      const std::vector<std::uint32_t>& idx, std::vector<float>& out);

}  // namespace fa::mesh_attributes
