#include "soft_body_tool_model.h"

#include <algorithm>
#include <cmath>

#include "fa/scene/bounds.h"
#include "fa/scene/soft_body2d_draw.h"

namespace fa::editor {

namespace {

float rounded(float v, float steps) { return std::round(v * steps) / steps; }

// The list as it will be written, if the component accepts it.
std::optional<std::vector<Vec2>> usable(std::vector<Vec2> points) {
    if (points.size() < std::size_t(kSoftBody2DMinPoints) || points.size() > std::size_t(kSoftBody2DMaxPoints))
        return std::nullopt;
    for (Vec2& p : points) {
        if (!(std::fabs(p.x) <= 1e6f) || !(std::fabs(p.y) <= 1e6f)) return std::nullopt;
        p = {rounded(p.x, 100.0f), rounded(p.y, 100.0f)};
    }
    const Vec2 mean = soft_tool_mean(points);
    std::vector<Vec2> centred = points;
    for (Vec2& p : centred) p -= mean;
    if (!(std::fabs(soft_body2d_area(centred)) >= 1.0f)) return std::nullopt;
    return points;
}

}  // namespace

std::vector<Vec2> soft_body_world_outline(const World& w, Entity e) {
    const SoftBody2D* body = w.get<SoftBody2D>(e);
    SoftBody2DPose pose;
    if (!body || !soft_body2d_pose(w, e, *body, 1.0f, pose)) return {};
    const Mat4 m = visual_world_matrix(w, e);
    std::vector<Vec2> out;
    out.reserve(pose.now.size());
    for (const Vec2& p : pose.now) {
        const Vec3 q = m.transform_point({p.x, p.y, 0.0f});
        out.push_back({q.x, q.y});
    }
    return out;
}

bool soft_tool_contains(std::span<const Vec2> polygon, Vec2 p) {
    bool inside = false;
    for (std::size_t i = 0, j = polygon.empty() ? 0 : polygon.size() - 1; i < polygon.size(); j = i++) {
        const Vec2 a = polygon[i], b = polygon[j];
        if ((a.y > p.y) != (b.y > p.y) && p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x) inside = !inside;
    }
    return inside;
}

std::vector<Vec2> soft_tool_points(const SoftBody2D& body) {
    if (body.shape != SoftBody2DShape::Polygon) return soft_body2d_outline(body);
    std::vector<Vec2> out;
    const std::size_t n = body.points.size() / 2;
    if (body.points.size() % 2 != 0 || n > std::size_t(kSoftBody2DMaxPoints)) return out;
    for (std::size_t i = 0; i < n; ++i) out.push_back({body.points.data()[2 * i], body.points.data()[2 * i + 1]});
    return out;
}

Vec2 soft_tool_mean(std::span<const Vec2> points) {
    Vec2 sum{};
    for (const Vec2& p : points) sum += p;
    return points.empty() ? sum : sum / float(points.size());
}

SoftToolHit soft_tool_hit(std::span<const Vec2> screen, Vec2 mouse, float radius) {
    SoftToolHit hit;
    float best = radius;
    for (std::size_t i = 0; i < screen.size(); ++i)
        if (const float d = length(screen[i] - mouse); d <= best) {
            best = d;
            hit = {SoftToolHitKind::Point, int(i), screen[i]};
        }
    if (hit) return hit;
    best = radius;
    for (std::size_t i = 0; i < screen.size(); ++i) {
        const Vec2 a = screen[i], edge = screen[(i + 1) % screen.size()] - a;
        const float len2 = dot(edge, edge);
        const float t = len2 > 0.0f ? std::clamp(dot(mouse - a, edge) / len2, 0.0f, 1.0f) : 0.0f;
        const Vec2 q = a + edge * t;
        if (const float d = length(q - mouse); d <= best) {
            best = d;
            hit = {SoftToolHitKind::Edge, int(i), q};
        }
    }
    return hit;
}

std::optional<std::vector<Vec2>> soft_tool_move(std::vector<Vec2> points, std::size_t index, Vec2 to) {
    if (index >= points.size()) return std::nullopt;
    points[index] = to;
    return usable(std::move(points));
}

std::optional<std::vector<Vec2>> soft_tool_insert(std::vector<Vec2> points, std::size_t edge, Vec2 at) {
    if (edge >= points.size()) return std::nullopt;
    points.insert(points.begin() + std::ptrdiff_t(edge) + 1, at);
    return usable(std::move(points));
}

std::optional<std::vector<Vec2>> soft_tool_remove(std::vector<Vec2> points, std::size_t index) {
    if (index >= points.size()) return std::nullopt;
    points.erase(points.begin() + std::ptrdiff_t(index));
    return usable(std::move(points));
}

Json soft_tool_flat(std::span<const Vec2> points) {
    Json out = Json::array();
    for (const Vec2& p : points) {
        out.push_back(double(rounded(p.x, 100.0f)));
        out.push_back(double(rounded(p.y, 100.0f)));
    }
    return out;
}

Vec3 soft_tool_position(const Transform& start, Vec2 shift) {
    const float a = start.rotation.z * 3.14159265358979323846f / 180.0f;
    const float c = std::cos(a), s = std::sin(a);
    const float x = shift.x * start.scale.x, y = shift.y * start.scale.y;
    return {rounded(start.position.x + c * x - s * y, 1000.0f), rounded(start.position.y + s * x + c * y, 1000.0f),
            start.position.z};
}

Vec2 soft_tool_pivot(Vec2 pivot, Vec2 size, Vec2 shift) {
    return {size.x > 0.0f ? rounded(pivot.x + shift.x / size.x, 100000.0f) : pivot.x,
            size.y > 0.0f ? rounded(pivot.y + shift.y / size.y, 100000.0f) : pivot.y};
}

}  // namespace fa::editor
