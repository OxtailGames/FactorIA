// The `outline` operation of a model document: a drawn closed outline (with holes) becomes a closed solid. The height of the surface
// over each point is a profile curve of the exact distance from that point to the border, so a disc with the round profile is an
// ellipsoid and a star is a puffy star. model_doc.cpp lists the operation in the catalog and model_eval.cpp builds it
// (docs/modeling/MODELING_SHAPES.md, "Outlines").
//
// Space: the outline lies in the node's XY plane in metres and the front of the solid faces +Z. With the back "mirror" or a curve of
// its own the solid is centred on z = 0; with the back "flat" the back face is the plane z = 0.
//
// The mesh is closed and manifold: a constrained Delaunay triangulation of the polygon (border vertices lie on the polygon), no
// edge inside it joining two border vertices (front and back would share it), and a minimum height, so that front and back never
// meet anywhere but on the border. A drawing whose parts nearly touch may keep a triangle too thin for a model check, which then
// drops it and reports the mesh open: the model evaluation warns when that happens.
#pragma once

#include <array>
#include <cstddef>
#include <string>
#include <vector>

#include "fa/scene/model_doc.h"
#include "fa/scene/model_kernel.h"

namespace fa {

inline constexpr std::size_t kModelOutlineMaxPoints = 4096;  // outline and holes together
inline constexpr std::size_t kModelOutlineMaxHoles = 256;
inline constexpr std::size_t kModelOutlineMaxBorderPoints = 40000;  // after cutting the edges to the resolution
inline constexpr std::size_t kModelOutlineMaxProfilePoints = 16;
inline constexpr int kModelOutlineMaxResolution = 384;

using ModelOutlineLoop = std::vector<std::array<double, 2>>;

// The height of one side over the distance from the border, as a share (0..1) of the side's depth.
struct ModelOutlineProfile {
    enum class Kind { Round, Cone, Smooth, Flat, Curve, Mirror, Plane };
    Kind kind = Kind::Round;
    std::vector<std::array<double, 2>> curve;  // Kind::Curve: [t, h], t from 0 to 1
};

struct ModelOutlineOp {
    ModelOutlineLoop points;
    std::vector<ModelOutlineLoop> holes;
    double thickness = 0.2;
    ModelOutlineProfile front;
    ModelOutlineProfile back{ModelOutlineProfile::Kind::Mirror, {}};
    double width =
        0;  // the distance from the border at which the profile ends; 0: the largest distance inside the outline
    int resolution = 64;
};

ModelOpInfo model_outline_op_info();
// The node's normalised parameters (every value already type checked by the catalog).
ModelOutlineOp model_outline_op_read(const Json& params);
// What the catalog cannot check: crossing and touching edges, repeated points, holes outside, no area, sizes and counts. Pointers
// are relative to the node ("/points/3"). Empty: `model_outline_mesh` can build it.
std::vector<ModelIssue> model_outline_problems(const ModelOutlineOp& op);
// Whether an outline whose longest side is `longest` metres, reaching `away` metres from (0, 0) along x or y, is too far out to
// keep its shape in the 32-bit positions of a mesh (`model_outline_problems` refuses it).
bool model_outline_too_far(double longest, double away);
// Whether the edges a-b and c-d pass through each other, as `model_outline_problems` tests it in an outline `longest` metres
// long and `thickness` thick (they set the smallest gap that counts). Edges that only touch or share an end do not: for a
// drawing in progress, the whole check is `model_outline_problems`.
bool model_outline_edges_cross(const std::array<double, 2>& a, const std::array<double, 2>& b,
                               const std::array<double, 2>& c, const std::array<double, 2>& d, double longest,
                               double thickness);
// The solid. The operation must be valid (`model_outline_problems` empty); empty when the outline cannot be triangulated.
// `slivers`, when given, gets the number of triangles that stayed too thin for a model check after every cut was tried (0 in
// all but odd drawings); the model evaluation warns about them.
ModelMesh model_outline_mesh(const ModelOutlineOp& op, std::size_t* slivers = nullptr);

}  // namespace fa
