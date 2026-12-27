#pragma once
// The cluster file of a model (M129.2; docs/assets/ASSETS_MESH_CLUSTERS.md) as the commands report it.

#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/mesh_cluster_model.h"

namespace fa::assets_detail {

// One model in a report: the triangles, and either the numbers of its clusters or `why` it has none and the `fix`.
Json clusters_json(const clusters::ModelClusters& c);

// Adds details["clusters"] for an imported model (`path` project-relative; nothing for a file that is not glTF). The
// cluster file is made when render.meshClusters of factoria.json is on or the model's "clusters" setting is "on".
// What fails is a warning: the model itself is already in the project.
void report_imported_clusters(const std::string& projectDir, const std::string& path, Json& details,
                              std::vector<std::string>& warnings);

// model.check of a .glb or .gltf: the numbers of its clusters, or why it has none. Writes nothing.
Json check_model_clusters(const std::string& projectDir, const std::string& path);

}  // namespace fa::assets_detail
