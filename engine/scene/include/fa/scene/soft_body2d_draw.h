// How a SoftBody2D is DRAWN: the outline it has this frame and how a picture follows it (docs/SOFT_BODIES_2D.md,
// "Drawing"). The renderer, the bounds, the 2D shadows and the editor share it. It reads what the solver left in
// SoftBody2D::rt and never writes it.
#pragma once

#include <cstddef>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa {

class World;
struct SoftBody2D;

// The outline of a soft body in the entity's local space, counter-clockwise, as soft_body2d_outline() lists it.
struct SoftBody2DPose {
    std::vector<Vec2> rest;  // from the component's fields
    std::vector<Vec2> now;   // the same points where they are drawn
    bool deformed = false;   // false: `now` is `rest`, bit for bit
};

// The outline of `body` (on `e`) to draw with the entity's matrix (world, drawn, with or without parallax): that matrix
// carries the rigid motion, `now` the shape. `blend` is how far from the step before the latest one to the latest (1 =
// latest; InterpState::blend). A Transform written since the last step counts as the teleport the next step will make.
// Without a simulation (edit mode, a disabled body, a shape just changed) `now` is `rest`, plus the body's dents.
// False when the component has no usable outline.
bool soft_body2d_pose(const World& w, Entity e, const SoftBody2D& body, float blend, SoftBody2DPose& out);

// The weight of each point of `outline` (at least 3) for the local point `p`, summing to 1: mean value coordinates inside
// the outline, so an affine deformation is followed exactly, and those of the nearest edge outside it.
void soft_body2d_weights(const std::vector<Vec2>& outline, Vec2 p, float* weights);

// Moves `count` points of the rest picture with the body: each one by the weighted sum of how far the outline points
// went. The weights depend on the rest shape only and are kept between frames. Nothing to do when not deformed.
void soft_body2d_deform(const SoftBody2DPose& pose, Vec2* points, std::size_t count);

}  // namespace fa
