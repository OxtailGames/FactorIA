#include "scene_world_layer.h"

#include <algorithm>
#include <cmath>
#include <cstring>

#include "fa/physics/physics.h"
#include "fa/scene/components.h"
#include "fa/scene/soft_body2d.h"
#include "fa/scene/world.h"
#include "soft_body_tool_model.h"

namespace fa::editor {

using toolui::CanvasOp;

namespace {

const Color kSolid = Color::rgba8(80, 255, 120, 150);
const Color kTrigger = Color::rgba8(255, 200, 60, 150);
constexpr float kMinCircle = 2.0f;  // design points: a circle is seen however far it is

// The points of one side of the picture, as a plane of the world: inside where it is not negative.
struct Plane {
    Vec4 p;
    float length = 0.0f;
    explicit Plane(Vec4 v) : p(v), length(std::sqrt(v.x * v.x + v.y * v.y + v.z * v.z)) {}
    bool outside(Vec3 c, float radius) const { return p.x * c.x + p.y * c.y + p.z * c.z + p.w < -radius * length; }
};

Vec4 row(const Mat4& m, int r) { return {m.at(0, r), m.at(1, r), m.at(2, r), m.at(3, r)}; }
Vec4 mix(const Vec4& a, const Vec4& b, float sa, float sb) {
    return {a.x * sa + b.x * sb, a.y * sa + b.y * sb, a.z * sa + b.z * sb, a.w * sa + b.w * sb};
}

}  // namespace

bool SceneProjector::operator==(const SceneProjector& o) const {
    return std::memcmp(viewProj.m, o.viewProj.m, sizeof viewProj.m) == 0 && center.x == o.center.x &&
           center.y == o.center.y && half.x == o.half.x && half.y == o.half.y;
}

Vec2 SceneProjector::at(Vec3 p) const {
    const Vec4 c = viewProj * Vec4{p, 1.0f};
    const float w = std::fabs(c.w) > 1e-8f ? c.w : 1e-8f;
    return {center.x + c.x / w * half.x, center.y - c.y / w * half.y};
}

void SceneWorldLayer::clear() {
    if (!valid_ && items_.empty()) return;
    items_.clear();
    points_.clear();
    colliderOf_.clear();
    softOf_.clear();
    attached_.clear();
    valid_ = false;
    ++version_;
}

void SceneWorldLayer::bound(Item& item) const {
    const Vec3* p = points_.data() + item.first;
    if (item.shape == Shape::Circle) {
        item.centre = p[0];
        item.radius = length(p[1] - p[0]);
        return;
    }
    Vec3 lo = p[0], hi = p[0];
    for (std::uint32_t k = 1; k < item.count; ++k) {
        lo = {std::min(lo.x, p[k].x), std::min(lo.y, p[k].y), std::min(lo.z, p[k].z)};
        hi = {std::max(hi.x, p[k].x), std::max(hi.y, p[k].y), std::max(hi.z, p[k].z)};
    }
    item.centre = (lo + hi) * 0.5f;
    item.radius = length(hi - lo) * 0.5f;
}

void SceneWorldLayer::read_collider(const World& world, Entity e, Item& item) {
    const Collider2D& c = *world.get<Collider2D>(e);
    const Mat4 m = world.world_matrix(e);
    Vec3* p = points_.data() + item.first;
    if (c.shape == ColliderShape::Circle) {
        p[0] = m.transform_point({c.offset.x, c.offset.y, 0});
        p[1] = m.transform_point({c.offset.x + c.radius, c.offset.y, 0});
    } else {
        const Vec2 h = c.size * 0.5f;
        p[0] = m.transform_point({c.offset.x - h.x, c.offset.y - h.y, 0});
        p[1] = m.transform_point({c.offset.x + h.x, c.offset.y - h.y, 0});
        p[2] = m.transform_point({c.offset.x + h.x, c.offset.y + h.y, 0});
        p[3] = m.transform_point({c.offset.x - h.x, c.offset.y + h.y, 0});
    }
    item.trigger = c.isTrigger;
    bound(item);
}

void SceneWorldLayer::put_outline(const std::vector<Vec2>& outline, float z, Item& item) {
    for (std::size_t k = 0; k < outline.size(); ++k) points_[item.first + k] = {outline[k].x, outline[k].y, z};
    bound(item);
}

void SceneWorldLayer::read_all(World& world, const Physics* physics) {
    const World& read = world;
    items_.clear();
    points_.clear();
    colliderOf_.clear();
    softOf_.clear();
    attached_.clear();
    const auto remember = [](std::vector<std::uint32_t>& of, Entity e, std::size_t item) {
        if (e.index >= of.size()) of.resize(std::size_t(e.index) + 1, 0);
        of[e.index] = std::uint32_t(item + 1);
    };
    const auto add = [this](Shape shape, std::size_t count) -> Item& {
        Item& item = items_.emplace_back();
        item.shape = shape;
        item.first = std::uint32_t(points_.size());
        item.count = std::uint32_t(count);
        points_.resize(points_.size() + count);
        return item;
    };
    world.each<Collider2D>([&](Entity e, Collider2D& c) {
        if (!read.active_in_hierarchy(e)) return;
        const bool circle = c.shape == ColliderShape::Circle;
        Item& item = add(circle ? Shape::Circle : Shape::Loop, circle ? 2 : 4);
        read_collider(read, e, item);
        remember(colliderOf_, e, items_.size() - 1);
    });
    // Soft bodies: the outline, as physics reports it while the game runs and from the component's fields otherwise.
    if (physics) {
        for (const Physics::DebugShape& s : physics->debug_shapes(read)) {
            if (s.kind != Physics::DebugShape::Polyline || s.points.empty()) continue;
            Item& item = add(Shape::Loop, s.points.size());
            for (std::size_t k = 0; k < s.points.size(); ++k)
                points_[item.first + k] = {s.points[k].x, s.points[k].y, s.center.z};
            bound(item);
        }
    } else {
        world.each<SoftBody2D>([&](Entity e, SoftBody2D&) {
            if (!read.active_in_hierarchy(e)) return;
            const std::vector<Vec2> outline = soft_body_world_outline(read, e);
            if (outline.empty()) return;
            put_outline(outline, read.world_position(e).z, add(Shape::Loop, outline.size()));
            remember(softOf_, e, items_.size() - 1);
        });
    }
    world.each<BoneAttachment>([&](Entity e, BoneAttachment&) { attached_.push_back(e); });
}

// `e` and what hangs from it, read again in place. False when that cannot be done.
bool SceneWorldLayer::refresh(World& world, Entity e, int depth) {
    const World& read = world;
    if (!read.alive(e) || depth > 256) return false;
    if (e.index < colliderOf_.size() && colliderOf_[e.index]) {
        Item& item = items_[colliderOf_[e.index] - 1];
        const Collider2D* c = read.get<Collider2D>(e);
        if (!c || (c->shape == ColliderShape::Circle) != (item.shape == Shape::Circle)) return false;
        read_collider(read, e, item);
    }
    if (e.index < softOf_.size() && softOf_[e.index]) {
        Item& item = items_[softOf_[e.index] - 1];
        const std::vector<Vec2> outline = soft_body_world_outline(read, e);
        if (outline.size() != item.count) return false;
        put_outline(outline, read.world_position(e).z, item);
    }
    for (const Entity child : read.children(e))
        if (!refresh(world, child, depth + 1)) return false;
    return true;
}

void SceneWorldLayer::update(World& world, const Physics* physics, std::span<const Entity> dragged) {
    const World& read = world;
    const Seen now{read.scene_generation(), read.list_revision(), read.revision(), read.hierarchy_version(),
                   read.entity_count()};
    if (!physics && valid_) {
        if (!dragged.empty() && now.same_entities(read_)) {
            if (now == refreshed_) return;
            bool ok = true;
            for (const Entity e : dragged) ok = ok && refresh(world, e, 0);
            for (const Entity e : attached_) ok = ok && refresh(world, e, 0);
            if (ok) {
                refreshed_ = now;
                ++refreshes_;
                ++version_;
                return;
            }
        } else if (now == read_) {
            return;
        }
    }
    read_all(world, physics);
    read_ = refreshed_ = now;
    valid_ = !physics;  // what a running game showed is read again once it stops
    ++reads_;
    ++version_;
}

const std::shared_ptr<const toolui::Canvas>& SceneWorldLayer::picture(const SceneProjector& camera, Vec2 origin,
                                                                      float scale, Vec2 clipMin, Vec2 clipMax) {
    if (drawn_ == version_ && camera == camera_ && origin.x == origin_.x && origin.y == origin_.y && scale == scale_ &&
        clipMin.x == clipMin_.x && clipMin.y == clipMin_.y && clipMax.x == clipMax_.x && clipMax.y == clipMax_.y)
        return shown_;
    drawn_ = version_;
    camera_ = camera;
    origin_ = origin;
    scale_ = scale;
    clipMin_ = clipMin;
    clipMax_ = clipMax;
    ++pictures_;
    toolui::Canvas& canvas = *canvas_;
    canvas.ops.clear();
    canvas.points.clear();
    triggerEnds_.clear();
    leftOut_ = false;
    segments_ = 0;
    if (camera.half.x == 0.0f || camera.half.y == 0.0f) return shown_;

    // The clip space between the sides of the picture, a little wider than it for the width of a line.
    constexpr float kMargin = 4.0f;
    const float x0 = (clipMin.x - kMargin - camera.center.x) / camera.half.x;
    const float x1 = (clipMax.x + kMargin - camera.center.x) / camera.half.x;
    const float y0 = (camera.center.y - (clipMin.y - kMargin)) / camera.half.y;
    const float y1 = (camera.center.y - (clipMax.y + kMargin)) / camera.half.y;
    const Vec4 rx = row(camera.viewProj, 0), ry = row(camera.viewProj, 1), rw = row(camera.viewProj, 3);
    const Plane planes[5] = {Plane(mix(rx, rw, 1.0f, -std::min(x0, x1))), Plane(mix(rx, rw, -1.0f, std::max(x0, x1))),
                             Plane(mix(ry, rw, 1.0f, -std::min(y0, y1))), Plane(mix(ry, rw, -1.0f, std::max(y0, y1))),
                             Plane(rw)};  // and what is wholly behind the camera
    const auto pixel = [&](Vec2 p) { return Vec2{(p.x - origin.x) * scale, (p.y - origin.y) * scale}; };

    for (const Item& item : items_) {
        bool out = false;
        for (const Plane& plane : planes) out = out || plane.outside(item.centre, item.radius);
        if (out) continue;
        const std::size_t cost = item.shape == Shape::Circle ? kSegmentsPerCircle : item.count;
        if (segments_ + cost > kMaxSegments) {
            leftOut_ = true;
            break;
        }
        segments_ += cost;
        const Vec3* p = points_.data() + item.first;
        const Color color = item.trigger ? kTrigger : kSolid;
        if (item.shape == Shape::Circle) {
            const Vec2 a = camera.at(p[0]), b = camera.at(p[1]);
            CanvasOp& op = canvas.ops.emplace_back();
            op.kind = CanvasOp::Kind::Ring;
            op.color = color;
            op.p[0] = pixel(a);
            op.radius = std::max(0.0f, std::max(kMinCircle, std::hypot(b.x - a.x, b.y - a.y)) - 0.5f) * scale;
            op.width = scale;
            continue;
        }
        std::vector<Vec2>& ends = item.trigger ? triggerEnds_ : canvas.points;
        Vec2 last = pixel(camera.at(p[item.count - 1]));
        for (std::uint32_t k = 0; k < item.count; ++k) {
            const Vec2 next = pixel(camera.at(p[k]));
            ends.push_back(last);
            ends.push_back(next);
            last = next;
        }
    }
    const auto lines = [&](std::size_t first, std::size_t count, Color color) {
        if (count == 0) return;
        CanvasOp& op = canvas.ops.emplace_back();
        op.kind = CanvasOp::Kind::Segments;
        op.color = color;
        op.width = scale;
        op.run = std::uint32_t(first);
        op.count = std::uint32_t(count);
    };
    const std::size_t solid = canvas.points.size();
    canvas.points.insert(canvas.points.end(), triggerEnds_.begin(), triggerEnds_.end());
    lines(0, solid, kSolid);
    lines(solid, triggerEnds_.size(), kTrigger);
    return shown_;
}

}  // namespace fa::editor
