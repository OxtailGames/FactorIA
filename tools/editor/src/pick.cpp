// Picking and selection-outline geometry. The footprint of an entity's 2D visuals comes from the ENGINE
// (fa/scene/bounds.h, the same code behind `entity.bounds()` in scripts); this file only adds what an editor needs on top:
//   * a fallback marker for entities that draw nothing (colliders, empty entities),
//   * screen-space visuals, which entity.bounds() deliberately skips: design pixels, origin top-left, local y flipped and
//     the translation moved by the component's `anchor` (exactly what the renderer does),
//   * hit tests in the entity's local space, so a rotated or scaled entity is picked by its real (oriented) box.
// Nothing here touches the window, the renderer or the interface, so tests can call it on a bare World.
#include <algorithm>
#include <cmath>

#include "editor_internal.h"
#include "soft_body_tool_model.h"
#include "fa/scene/sprite_animator.h"
#include "fa/scene/ui_rect.h"

namespace fa::editor {

namespace {

std::array<Vec2, 4> rect_quad(Vec2 center, Vec2 half) {
    return {Vec2{center.x - half.x, center.y - half.y}, Vec2{center.x + half.x, center.y - half.y},
            Vec2{center.x + half.x, center.y + half.y}, Vec2{center.x - half.x, center.y + half.y}};
}

VisualFootprint marker(const char* component, int layer, Vec2 center, Vec2 half) {
    VisualFootprint v;
    v.component = component;
    v.layer = layer;
    v.box = rect_quad(center, half);
    v.hull = v.box;
    return v;
}

// The world matrix the renderer draws a part with (scene/bounds.h).
Mat4 part_matrix(const World& w, Entity e, const VisualFootprint& part, Vec2 designSize) {
    return footprint_matrix(w, e, part, designSize);
}

// Local point (x, y up) of a part -> world xy (world parts) or design pixels (screen parts).
Vec2 to_scene(const Mat4& m, const VisualFootprint& part, Vec2 local) {
    const Vec3 p = m.transform_point({local.x, part.space == RenderSpace::Screen ? -local.y : local.y, 0.0f});
    return {p.x, p.y};
}

}  // namespace

BillboardView billboard_view_of(const World& w, Entity camera) {
    BillboardView v;
    if (camera.is_null()) return v;
    const Mat4 m = w.world_matrix(camera);
    v.position = m.transform_point(Vec3{0, 0, 0});
    const Vec3 right = m.transform_dir(Vec3{1, 0, 0}), up = m.transform_dir(Vec3{0, 1, 0});
    if (length(right) > 1e-6f) v.right = normalize(right);
    if (length(up) > 1e-6f) v.up = normalize(up);
    return v;
}

// The size, pivot and region the renderer gives the quad (RenderScene::add_billboards), from the same components.
bool billboard_quad(const World& w, Entity e, const VisualMeasure& measure, const BillboardView& view,
                    std::array<Vec3, 4>& corners) {
    const Billboard* b = w.get<Billboard>(e);
    const Sprite* s = w.get<Sprite>(e);
    if (!b || !s || s->space != RenderSpace::World || !(s->color.a > 0.0f)) return false;
    Vec2 tex{0, 0};
    if (!s->texture.empty()) tex = measure.textureSize ? measure.textureSize(s->texture) : Vec2{32, 32};
    Rect region = s->region;
    Vec2 pivot = s->pivot;
    if (const SpriteAnimator* anim = w.get<SpriteAnimator>(e)) {
        const SpriteAnimPlan plan = sprite_animator_plan(*anim, s->texture);
        if (tex.x > 0.0f) region = sprite_frame_rect(plan, anim->frame, int(tex.x), int(tex.y));
        pivot = sprite_effective_pivot(*s, *anim, plan);
    }
    const float regionW = region.w > 0.0f ? region.w : (tex.x > 0.0f ? tex.x : 1.0f);
    const float regionH = region.h > 0.0f ? region.h : (tex.y > 0.0f ? tex.y : 1.0f);
    const Vec2 size = billboard_base_size(s->size, regionW, regionH, b->pixelsPerUnit);
    if (!(size.x > 0.0f) || !(size.y > 0.0f) || !std::isfinite(size.x) || !std::isfinite(size.y)) return false;
    const Mat4 m = billboard_model(b->mode, w.world_matrix(e), size, pivot, view);
    corners = {m.transform_point(Vec3{0, 0, 0}), m.transform_point(Vec3{1, 0, 0}), m.transform_point(Vec3{1, 1, 0}),
               m.transform_point(Vec3{0, 1, 0})};
    return true;
}

bool quad_in_front(const std::array<Vec3, 4>& quad, Vec3 eye, Vec3 forward) {
    for (const Vec3& c : quad)
        if (dot(c - eye, forward) <= 1e-3f) return false;
    return true;
}

bool ray_hits_quad(Vec3 o, Vec3 d, const std::array<Vec3, 4>& q, float& t) {
    // Moller-Trumbore on the two triangles, both sides.
    static const int tri[2][3] = {{0, 1, 2}, {0, 2, 3}};
    for (const auto& i : tri) {
        const Vec3 e1 = q[size_t(i[1])] - q[size_t(i[0])], e2 = q[size_t(i[2])] - q[size_t(i[0])];
        const Vec3 p = cross(d, e2);
        const float det = dot(e1, p);
        if (std::fabs(det) < 1e-12f) continue;
        const float inv = 1.0f / det;
        const Vec3 tv = o - q[size_t(i[0])];
        const float u = dot(tv, p) * inv;
        if (u < 0.0f || u > 1.0f) continue;
        const Vec3 qv = cross(tv, e1);
        const float v = dot(d, qv) * inv;
        if (v < 0.0f || u + v > 1.0f) continue;
        const float dist = dot(e2, qv) * inv;
        if (dist > 0.0f) {
            t = dist;
            return true;
        }
    }
    return false;
}

PickBounds pick_bounds(const World& w, Entity e, const VisualMeasure& measure) {
    PickBounds b;
    b.valid = true;
    std::vector<VisualFootprint> all = visual_footprints(w, e, measure, true);
    // An entity with a world-space visual is picked in the world; one that only has screen-space visuals on the screen.
    const bool anyWorld =
        std::any_of(all.begin(), all.end(), [](const VisualFootprint& v) { return v.space == RenderSpace::World; });
    for (VisualFootprint& v : all)
        if (!anyWorld || v.space == RenderSpace::World) b.parts.push_back(v);
    if (!b.parts.empty()) {
        b.screenSpace = !anyWorld;
        b.layer = b.parts.front().layer;
        for (const VisualFootprint& v : b.parts) b.layer = std::max(b.layer, int(v.layer));
        return b;
    }
    if (const SoftBody2D* body = w.get<SoftBody2D>(e)) {
        if (const std::vector<Vec2> outline = soft_body2d_outline(*body); !outline.empty()) {
            Vec2 lo = outline.front(), hi = lo;
            for (const Vec2& p : outline) {
                lo = {std::min(lo.x, p.x), std::min(lo.y, p.y)};
                hi = {std::max(hi.x, p.x), std::max(hi.y, p.y)};
            }
            b.parts.push_back(marker("SoftBody2D", -1000, (lo + hi) * 0.5f, (hi - lo) * 0.5f));
            b.layer = -1000;
            return b;
        }
    }
    if (const Collider2D* c = w.get<Collider2D>(e)) {
        const Vec2 half = c->shape == ColliderShape::Circle ? Vec2{c->radius, c->radius} : c->size * 0.5f;
        b.parts.push_back(marker("Collider2D", -1000, c->offset, half));
        b.layer = -1000;
        return b;
    }
    b.parts.push_back(
        marker("", -2000, {0, 0}, {12, 12}));  // a lone entity (empty, light, camera): a small handle at its origin
    b.layer = -2000;
    return b;
}

PickBounds flat_pick_bounds(const World& w, Entity e, const VisualMeasure& measure, bool& handle) {
    PickBounds b = pick_bounds(w, e, measure);
    const std::string_view first = b.parts.empty() ? "" : b.parts.front().component;
    const bool invisible = first.empty() || first == "Collider2D" || first == "SoftBody2D";
    handle = first.empty();  // the outline of a trigger over a 3D backdrop is still what a click means there
    std::array<Vec3, 4> quad;
    const bool billboard =
        billboard_quad(w, e, measure, BillboardView{}, quad);  // whether, not where: any view will do
    if (!billboard && !w.has<MeshRenderer>(e) && !w.has<GeometryCache>(e)) return b;
    if (invisible) b.parts.clear();
    if (billboard)
        std::erase_if(b.parts, [](const VisualFootprint& v) { return std::string_view(v.component) == "Sprite"; });
    b.valid = !b.parts.empty();
    if (b.valid) {
        b.layer = b.parts.front().layer;
        for (const VisualFootprint& v : b.parts) b.layer = std::max(b.layer, int(v.layer));
    }
    return b;
}

std::vector<PickOutline> pick_outlines(const World& w, Entity e, const PickBounds& b, Vec2 designSize) {
    std::vector<PickOutline> out;
    for (const VisualFootprint& part : b.parts) {
        const Mat4 m = part_matrix(w, e, part, designSize);
        PickOutline o;
        o.screenSpace = part.space == RenderSpace::Screen;
        for (size_t i = 0; i < 4; ++i) {
            o.box[i] = to_scene(m, part, part.box[i]);
            o.hull[i] = to_scene(m, part, part.hull[i]);
        }
        o.hasHull = false;
        for (size_t i = 0; i < 4; ++i)
            if (part.hull[i].x != part.box[i].x || part.hull[i].y != part.box[i].y) o.hasHull = true;
        out.push_back(o);
    }
    return out;
}

Vec2 pick_origin(const World& w, Entity e, const PickBounds& b, Vec2 designSize) {
    if (!b.parts.empty()) {
        const VisualFootprint& part = b.parts.front();
        return to_scene(part_matrix(w, e, part, designSize), part, {0, 0});
    }
    const Vec3 p = w.world_position(e);
    return {p.x, p.y};
}

bool pick_hit(const World& w, Entity e, const PickBounds& b, Vec2 point, Vec2 designSize, int* layerOut) {
    bool hit = false;
    int layer = 0;
    // A soft body is picked inside its outline, not inside the box around it.
    if (!b.screenSpace && w.has<SoftBody2D>(e)) {
        if (const std::vector<Vec2> outline = soft_body_world_outline(w, e); !outline.empty()) {
            if (!soft_tool_contains(outline, point)) return false;
            if (layerOut) *layerOut = b.layer;
            return true;
        }
    }
    for (const VisualFootprint& part : b.parts) {
        if (!footprint_hit(w, e, part, designSize, point)) continue;
        if (!hit || part.layer > layer) layer = part.layer;
        hit = true;
    }
    if (hit && layerOut) *layerOut = layer;
    return hit;
}

}  // namespace fa::editor
