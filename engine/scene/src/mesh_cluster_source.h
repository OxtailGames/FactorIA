#pragma once
// What a glTF model gives the cluster builder (mesh_cluster_model.cpp), shared with the displaced files
// (mesh_displacement.cpp) so both see the same geometry.

#include <cstdint>
#include <string>
#include <vector>

#include "fa/scene/gltf_file.h"
#include "fa/scene/mesh_cluster_file.h"
#include "fa/scene/skeleton.h"

namespace fa::clusters::detail {

struct Reason {
    std::string why, fix;
};

// What keeps a model from being drawn as clusters, from its JSON alone. A skinned model can be.
Reason reason_of(const cgltf_data& data);
// The geometry of every node, one part per material; with a skeleton, a skinned model in its bind pose. The buffers
// must be loaded, decoded and checked.
Result<Source> source_of(const cgltf_data& data, const SkeletonAsset* skeleton);
// What a cluster file of the model is made from: the builder, the format and every byte of the model.
Key content_key(const std::vector<std::uint8_t>& bytes, const cgltf_data& data);

}  // namespace fa::clusters::detail
