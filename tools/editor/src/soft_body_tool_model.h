// The math behind the soft body tool (Panels > Soft body tool): which point or edge of a SoftBody2D's outline the mouse is over, the
// edits of the outline (move, add, remove a point) and what else moves so that nothing jumps on screen. The outline is drawn centred
// on the mean of its points, so an edit that moves the mean also moves the entity by the same amount (and the Sprite's pivot and the
// children back). No ImGui, renderer or window: soft_body_tool.cpp draws and calls these; soft_body_tool_tests.cpp covers them.
#pragma once

#include <cstddef>
#include <optional>
#include <span>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/scene/components.h"
#include "fa/scene/soft_body2d.h"
#include "fa/scene/world.h"

namespace fa::editor {

// The outline of the SoftBody2D on `e` in world units, as it is drawn now (its points while it is simulated, the fields at
// rest otherwise). Empty without a SoftBody2D or a usable outline.
std::vector<Vec2> soft_body_world_outline(const World& w, Entity e);

// Whether `p` is inside the closed polygon (even-odd, so a concave or crossed outline works).
bool soft_tool_contains(std::span<const Vec2> polygon, Vec2 p);

// The points the tool edits, in the coordinates of `SoftBody2D.points` (the order as written): the polygon's own, or the
// outline of a ready shape, which the first edit turns into a polygon. Empty when a polygon cannot be read.
std::vector<Vec2> soft_tool_points(const SoftBody2D& body);
Vec2 soft_tool_mean(std::span<const Vec2> points);  // the outline is drawn centred on it

enum class SoftToolHitKind { None, Point, Edge };
struct SoftToolHit {
    SoftToolHitKind kind = SoftToolHitKind::None;
    int index = -1;  // the point, or the edge from point `index` to the next
    Vec2 at{};       // on screen: the point, or the nearest place of the edge
    explicit operator bool() const { return kind != SoftToolHitKind::None; }
};
// The point within `radius` of `mouse`, else the edge within it. `screen` is the outline in panel pixels.
SoftToolHit soft_tool_hit(std::span<const Vec2> screen, Vec2 mouse, float radius);

// The edits, rounded to 0.01. None when the outline would be refused: fewer than 3 points, more than 64, no area, or a
// coordinate that is not finite.
std::optional<std::vector<Vec2>> soft_tool_move(std::vector<Vec2> points, std::size_t index, Vec2 to);
std::optional<std::vector<Vec2>> soft_tool_insert(std::vector<Vec2> points, std::size_t edge, Vec2 at);
std::optional<std::vector<Vec2>> soft_tool_remove(std::vector<Vec2> points, std::size_t index);
Json soft_tool_flat(std::span<const Vec2> points);  // [x0, y0, x1, y1, ...]

// What keeps the rest in place when the mean of the points moved by `shift` (local units): the entity goes to
// soft_tool_position, a Sprite of `size` takes soft_tool_pivot, and each child moves by -shift.
Vec3 soft_tool_position(const Transform& start, Vec2 shift);
Vec2 soft_tool_pivot(Vec2 pivot, Vec2 size, Vec2 shift);

}  // namespace fa::editor
