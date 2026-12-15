// The `spline` operation of a model document (M110): a mesh along a curve, the baked form of a SplineMesh (fa/scene/spline_mesh.h). Its
// fields are the ones of a `Spline` and a `SplineMesh` with the same names and defaults, read by the same code (spline_mesh_options) and
// made by the same kernels (model_spline.h), so a document that holds the values of an entity gives the mesh the entity draws, vertex for
// vertex. This file is the part of the operation that lives next to the kernels; model_doc.cpp lists it in the catalog and model_eval.cpp
// builds it.
#pragma once

#include <vector>

#include "fa/scene/model_doc.h"
#include "fa/scene/spline_mesh.h"

namespace fa {

// A Spline and a SplineMesh read from the fields of a `spline` node.
struct ModelSplineOp {
    Spline spline;
    SplineMesh mesh;
};

// The catalog entry (fields, defaults, ranges and doc strings).
ModelOpInfo model_spline_op_info();

// The node's `params` (every field with its default filled in, as ModelNode::params has them) as the two components.
ModelSplineOp model_spline_op_read(const Json& params);

// What is wrong in the fields of a node, each with a pointer relative to the node ("/points/2/mode", "/profilePoints/1", "/piece"):
// the points, the options of the kind, a `piece` that is not a model file. Everything model_eval would refuse before reading a file.
std::vector<WorldProblem> model_spline_op_problems(const ModelSplineOp& op);

// The mesh of the operation: the same kernel call the runtime system makes. `piece` is the model a `repeat` tiles (read by the caller
// from `mesh.piece`); null for the other kinds. Errors teach, as in spline_mesh_options.
Result<MeshData> model_spline_op_mesh(const ModelSplineOp& op, const MeshData* piece);

// The keys of a SplineMesh or Spline entity JSON the operation takes (the rest of the components' fields do nothing to the mesh:
// `material`, `collider`, `enabled`, `spline`, `pieceLength`...).
bool model_spline_op_has_field(const std::string& key);

}  // namespace fa
