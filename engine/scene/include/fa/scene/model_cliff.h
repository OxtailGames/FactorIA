// The `cliff` operation of a model document (M111.6b): a wall of rock along a polyline, made of one signed-distance box per segment and
// meshed by the sdf mesher (model_sdf_mesh.h), so strata, noise, decimation and the sampling limits behave exactly as in an `sdf` node.
// model_doc.cpp lists the operation in the catalog and model_eval.cpp builds it (docs/modeling/MODELING_SHAPES.md, "Cliffs").
//
// Space: the points are in the node's space; the foot of the wall follows them and the wall rises `height` metres above them (and sinks
// `sink` below, so it meets uneven ground). The wall is `depth` metres thick, centred on the line. Strata heights count from the lowest
// point of `points` along the strata axis, so a wall at any altitude uses the same layers.
#pragma once

#include <optional>
#include <vector>

#include "fa/core/math.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/model_sdf.h"

namespace fa {

inline constexpr std::size_t kModelCliffMaxPoints = 64;

struct ModelCliffOp {
    std::vector<Vec3> points;
    float height = 6;
    float depth = 2;
    float sink = 0.5f;
    float round = 0.3f;
    float smooth = 0.5f;
    float voxelSize = 0.25f;
    std::size_t targetTriangles = 0;  // 0: none
    float maxError = -1;              // < 0: the sdf mesher's rule
    bool hasMaxError = false;
    float noiseAmplitude = 0.3f;
    float noiseFrequency = 0.8f;
    int noiseOctaves = 3;
    int noiseSeed = 0;
    std::vector<ModelSdfStratum> strata;  // heights as written (from the lowest point)
    int strataAxis = 1;
    float strataDepth = 0.08f;
};

// The catalog entry (fields, defaults, ranges and doc strings).
ModelOpInfo model_cliff_op_info();
// The node's `params` (defaults filled in, as ModelNode::params has them).
ModelCliffOp model_cliff_op_read(const Json& params);
// What is wrong in the fields as a whole, each with a pointer relative to the node ("/points/2", "/round", "/voxelSize"): two points in a
// row in the same place, a rounding thicker than the wall, a sampling grid over the limits of the sdf mesher (with the voxel size that fits).
std::vector<ModelIssue> model_cliff_problems(const ModelCliffOp& op);
// The wall as a mesh; `group` and `color` are what every triangle gets (as a primitive's). `info` is the mesher's report (may be null).
Result<ModelMesh> model_cliff_mesh(const ModelCliffOp& op, std::uint32_t group, std::optional<Vec4> color,
                                   ModelSdfMeshInfo* info = nullptr);

}  // namespace fa
