// Fitting the collision shapes of `ragdoll.create` to the vertices a bone moves (ragdoll_fit.cpp). Model units, pure maths.
#pragma once

#include <string>
#include <utility>
#include <vector>

#include "fa/core/math.h"

namespace fa::ragdoll_fit {

// A capsule along the body's Y axis (`radius`, `height` tip to tip) or a box of half extents `half`, at `center` in the
// body's frame.
struct Shape {
    bool box = false;
    Vec3 center{};
    Vec3 half{};
    float radius = 0.0f;
    float height = 0.0f;
};

enum class Choice { Capsule, Box, ShapeOfBlock };  // ShapeOfBlock: a box when the section is flat or wider than long

// The shape around `points` (body frame: origin at the bone's head, Y along the bone). Outliers do not move it. Without
// points it comes from the bone's `length`. Nothing is thinner than `smallest`.
Shape fit(const std::vector<Vec3>& points, float length, Choice choice, float smallest);

struct Placed {
    Vec3 origin{};
    Vec3 x{1, 0, 0}, y{0, 1, 0}, z{0, 0, 1};  // orthonormal
    Shape shape;
};

bool overlaps(const Placed& a, const Placed& b, float slack = 0.0f);

// Shrinks the shapes until no pair that is not in `neighbours` overlaps, down to a third of their fitted size. Returns the
// pairs that still do.
std::vector<std::pair<int, int>> separate(std::vector<Placed>& parts,
                                          const std::vector<std::pair<int, int>>& neighbours, float slack);

float volume(const Shape& s);

}  // namespace fa::ragdoll_fit
