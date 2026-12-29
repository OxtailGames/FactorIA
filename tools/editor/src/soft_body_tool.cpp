// The soft body tool in the viewport: the outline of a SoftBody2D, edited where it is drawn. While it is armed (its section
// of the Inspector, soft_body_section.h) and an entity with a SoftBody2D is selected the tool owns the viewport's clicks on
// the outline (P hands them back to the transform gizmos, W / E / R / Q too): drag a point, Ctrl+click an edge to add one,
// Delete removes the picked one. A ready shape becomes a polygon with its first edit. Every change is a scene.set_component
// through Editor::edit_command with one merge key per gesture, so a drag is ONE undo step. The outline is drawn centred on
// the mean of its points, so the tool also moves the entity (and takes the Sprite's pivot and the children back) by what an
// edit moves the mean: nothing else moves on screen. The maths is in soft_body_tool_model.h.
#include <algorithm>
#include <cmath>
#include <format>

#include "editor_internal.h"
#include "fa/scene/bounds.h"
#include "fa/scene/sprite_animator.h"
#include "inspector_view.h"
#include "shell.h"
#include "tool_sections.h"
#include "ui_backend.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

constexpr float kHitPx = 7.0f;   // how close to a point or an edge the mouse has to be
constexpr float kDragPx = 3.0f;  // how far a press has to move to become a drag

Vec2 im(Vec2 p) { return Vec2(p.x, p.y); }

// The viewport's mapping between the world and the panel.
struct SoftView {
    Renderer* r = nullptr;
    Vec2 imgMin{0, 0}, size{1, 1};
    float z = 0;
    Vec2 to_panel(Vec2 world) const {
        const Vec2 d = r->view_world_to_screen(Vec3{world.x, world.y, z});
        return {imgMin.x + d.x / float(r->target_width()) * size.x,
                imgMin.y + d.y / float(r->target_height()) * size.y};
    }
    Vec2 to_world(Vec2 m) const {
        const Vec2 d{(m.x - imgMin.x) / size.x * float(r->target_width()),
                     (m.y - imgMin.y) / size.y * float(r->target_height())};
        const Vec3 p = r->view_screen_to_world(d, z);
        return {p.x, p.y};
    }
};

// The outline as the tool shows it: the authored points, centred on their mean, where the entity is drawn.
std::vector<Vec2> tool_outline(const World& w, Entity e, const std::vector<Vec2>& points, const SoftView& view) {
    const Mat4 m = visual_world_matrix(w, e);
    const Vec2 mean = soft_tool_mean(points);
    std::vector<Vec2> out;
    out.reserve(points.size());
    for (const Vec2& p : points) {
        const Vec3 q = m.transform_point({p.x - mean.x, p.y - mean.y, 0.0f});
        out.push_back(view.to_panel({q.x, q.y}));
    }
    return out;
}

}  // namespace

bool Editor::soft_tool_active() {
    if (!showInspector_ || !softTool_.editing || !engine_ || play_ != PlayState::Edit) return false;
    const Entity e = selected();
    return !e.is_null() && world().has<SoftBody2D>(e);
}

SoftToolStart Editor::soft_tool_state(Entity e) {
    World& w = world();
    SoftToolStart s;
    s.id = w.id_of(e);
    if (const SoftBody2D* body = w.get<SoftBody2D>(e)) s.points = soft_tool_points(*body);
    if (const Transform* t = w.get<Transform>(e)) s.transform = *t;
    if (const Sprite* sp = w.get<Sprite>(e)) {
        s.hasSprite = true;
        s.pivot = sp->pivot;
        s.spriteSize = sp->size;
        if (const SpriteAnimator* anim = w.get<SpriteAnimator>(e); anim && !sp->texture.empty())
            s.pivot = sprite_effective_pivot(*sp, *anim, sprite_animator_plan(*anim, sp->texture));  // the one drawn
        if (s.spriteSize.x <= 0 || s.spriteSize.y <= 0) {
            Vec2 natural{sp->region.w, sp->region.h};
            if (natural.x <= 0 || natural.y <= 0)
                natural = sp->texture.empty() ? Vec2{32, 32} : image_size_of(sp->texture);
            if (s.spriteSize.x <= 0) s.spriteSize.x = natural.x;
            if (s.spriteSize.y <= 0) s.spriteSize.y = natural.y;
        }
    }
    for (Entity c : w.children(e))
        if (const Transform* t = w.get<Transform>(c)) s.children.push_back({w.id_of(c), t->position});
    return s;
}

// Writes `points` to the body of `start` and moves what has to move with them. Every call has the same merge `key`.
bool Editor::soft_tool_write(const SoftToolStart& start, const std::vector<Vec2>& points, const std::string& key) {
    World& w = world();
    const Entity e = w.find_by_id(start.id);
    const SoftBody2D* body = e.is_null() ? nullptr : w.get<SoftBody2D>(e);
    if (!body) return false;
    auto set = [&](const std::string& id, const char* component, const char* field, const Json& value) {
        std::string err;
        const CommandResult res =
            edit_command(key, "scene.set_component", field_edit_args(id, component, field, value), &err, false, false);
        if (!res.ok)
            notify(err.empty() ? toolui::Text("editor.softBody.say.couldNotChangeFailed"_k)
                               : toolui::Text("editor.softBody.say.couldNotChange"_k, Json{{"error", err}}),
                   2);
        return res.ok;
    };
    const bool toPolygon = body->shape != SoftBody2DShape::Polygon;
    // The dents belong to the points they were made on.
    const bool dropDents = points.size() != start.points.size() && body->dents.size() > 0;
    if (!set(start.id, "SoftBody2D", "points", soft_tool_flat(points))) return false;
    if (toPolygon && !set(start.id, "SoftBody2D", "shape", "polygon")) return false;
    if (dropDents && !set(start.id, "SoftBody2D", "dents", Json::array())) return false;
    const Vec2 shift = soft_tool_mean(points) - soft_tool_mean(start.points);
    const Vec3 at = soft_tool_position(start.transform, shift);
    if (!set(start.id, "Transform", "position", Json::array({at.x, at.y, at.z}))) return false;
    if (start.hasSprite) {
        const Vec2 pivot = soft_tool_pivot(start.pivot, start.spriteSize, shift);
        if (!set(start.id, "Sprite", "pivot", Json::array({pivot.x, pivot.y}))) return false;
    }
    for (const auto& [child, position] : start.children)
        if (!set(child, "Transform", "position", Json::array({position.x - shift.x, position.y - shift.y, position.z})))
            return false;
    return true;
}

// A one-step edit of the picked body (never the key of an earlier edit, so it does not merge into one).
bool Editor::soft_tool_step(Entity e, const std::optional<std::vector<Vec2>>& points, const char* what) {
    if (!points) return false;
    const SoftToolStart start = soft_tool_state(e);
    if (!soft_tool_write(start, *points,
                         "softbody:" + start.id + ":" + what + ":" + std::to_string(++softTool_.serial)))
        return false;
    ++softTool_.edits;
    return true;
}

void Editor::soft_tool_delete_point(Entity e) {
    const SoftBody2D* body = world().get<SoftBody2D>(e);
    if (!body || softTool_.selected < 0) return;
    const std::vector<Vec2> points = soft_tool_points(*body);
    if (!soft_tool_step(e, soft_tool_remove(points, std::size_t(softTool_.selected)), "delete")) {
        notify("editor.soft_body.say.anOutlineKeepsAtLeast"_k, 1);
        return;
    }
    softTool_.selected = std::min(softTool_.selected, int(points.size()) - 2);
}

void Editor::soft_tool_end_drag(bool cancel) {
    SoftBodyUi::Drag& d = softTool_.drag;
    if (!d.active) return;
    d.active = false;
    if (d.wrote && !cancel) ++softTool_.drags;
    if (!cancel || !d.wrote || !engine_ || play_ != PlayState::Edit || undo_.empty()) return;
    // Esc: take the whole drag back and leave nothing behind, neither an undo step, a redo step nor a dirty scene.
    step_scene(false);
    redo_ = std::move(d.redoBefore);
    dirty_ = d.dirtyBefore;
    lastEditKey_.clear();
}

// P hands the viewport back to the transform gizmos and takes it again; W / E / R / Q do the first. The keys count over
// the viewport and on the section's controls.
void Editor::soft_tool_keys() {
    if (!showInspector_ || !engine_ || play_ != PlayState::Edit) return;
    const Entity e = selected();
    if (e.is_null() || !world().has<SoftBody2D>(e)) return;
    if (!(vpHovered_ || vpFocused_ || tool_section_has_keys("softbody")) || typing() || sceneInput_.ctrl ||
        sceneInput_.alt || sceneInput_.super)
        return;
    if (sceneInput_.pressed(toolui::UiKey::P)) {
        set_soft_editing(!softTool_.editing);
        return;
    }
    if (softTool_.editing && (sceneInput_.pressed(toolui::UiKey::W) || sceneInput_.pressed(toolui::UiKey::E) ||
                              sceneInput_.pressed(toolui::UiKey::R) || sceneInput_.pressed(toolui::UiKey::Q))) {
        set_soft_editing(false);
    }
}

bool Editor::soft_tool_frame(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered) {
    SoftBodyUi& u = softTool_;
    SoftBodyUi::Drag& d = u.drag;
    u.hover = SoftToolHit{};
    if (!engine_ || r.target_width() <= 0) return false;
    World& w = world();
    const Entity e = selected();
    const SoftBody2D* body = e.is_null() ? nullptr : w.get<SoftBody2D>(e);
    if (!body) {
        soft_tool_end_drag(false);
        return false;
    }
    const std::string id = w.id_of(e);
    u.select_owner(id);
    if (d.active && d.start.id != id) soft_tool_end_drag(false);
    const SoftView view{&r, imgMin, size, w.world_position(e).z};
    const std::vector<Vec2> points = soft_tool_points(*body);
    if (points.size() < std::size_t(kSoftBody2DMinPoints)) return false;
    const std::vector<Vec2> screen = tool_outline(w, e, points, view);
    if (u.selected >= int(points.size())) u.selected = -1;
    for (std::size_t i = 0; i < screen.size(); ++i) {
        at_track_scene("sb:point:" + std::to_string(i), screen[i]);
        at_track_scene("sb:edge:" + std::to_string(i), (screen[i] + screen[(i + 1) % screen.size()]) * 0.5f);
    }
    const Vec2 mouse{sceneInput_.mouse.x, sceneInput_.mouse.y};
    if (!d.active && hovered) u.hover = soft_tool_hit(screen, mouse, kHitPx);

    const bool keys = (vpHovered_ || vpFocused_ || tool_section_has_keys("softbody")) && !typing() &&
                      !sceneInput_.ctrl && !sceneInput_.alt && !sceneInput_.super;
    if (u.selected >= 0) u.pickedFrame = uiFrame_;
    if (keys && !d.active && u.selected >= 0) {
        if (sceneInput_.pressed(toolui::UiKey::Delete) || sceneInput_.pressed(toolui::UiKey::Backspace)) {
            soft_tool_delete_point(e);
            return true;
        }
    }

    if (!d.active && hovered && sceneInput_.clicked[0]) {
        const SoftToolHit h = u.hover;
        const Mat4 inverse = visual_world_matrix(w, e).inverse();
        if (h.kind == SoftToolHitKind::Point) {
            u.selected = h.index;
            d = SoftBodyUi::Drag{};
            d.active = true;
            d.point = h.index;
            d.key = "softbody:" + id + ":drag:" + std::to_string(++u.serial);
            d.start = soft_tool_state(e);
            d.last = points;
            d.inverse = inverse;
            d.mouseStart = mouse;
            d.grab = h.at - mouse;
            d.redoBefore = redo_;
            d.dirtyBefore = dirty_;
            return true;
        }
        if (h.kind == SoftToolHitKind::Edge && sceneInput_.ctrl) {  // a new point where the edge was clicked
            const Vec2 at = view.to_world(h.at);
            const Vec3 local = inverse.transform_point({at.x, at.y, 0.0f});
            const Vec2 authored = Vec2{local.x, local.y} + soft_tool_mean(points);
            if (soft_tool_step(e, soft_tool_insert(points, std::size_t(h.index), authored), "insert"))
                u.selected = h.index + 1;
            else
                notify("editor.soft_body.say.anOutlineHasAtMost"_k, 1);
            return true;
        }
        return false;
    }

    if (d.active) {
        if (lastEditKey_ == d.key) lastEditTime_ = time_;  // one drag, one undo step, however long the mouse rests
        if (sceneInput_.cancelled()) {
            soft_tool_end_drag(true);
        } else if (!sceneInput_.down[0]) {
            soft_tool_end_drag(false);
        } else if (d.wrote || length(mouse - d.mouseStart) >= kDragPx) {
            const Vec2 at = view.to_world(mouse + d.grab);
            const Vec3 local = d.inverse.transform_point({at.x, at.y, 0.0f});
            const Vec2 authored = Vec2{local.x, local.y} + soft_tool_mean(d.start.points);
            const auto next = soft_tool_move(d.start.points, std::size_t(d.point), authored);
            if (next && *next != d.last) {
                if (soft_tool_write(d.start, *next, d.key)) {
                    d.last = *next;
                    d.wrote = true;
                } else {
                    d.active = false;
                }
            }
        }
        return true;
    }
    return false;
}

void Editor::soft_tool_draw(SceneOverlay& dl, Renderer& r, Vec2 imgMin, Vec2 size) {
    if (!soft_tool_active() || r.target_width() <= 0) return;
    draw_tool_status(dl, imgMin, size, "Soft body tool - drag points, Ctrl+click an edge adds one (Esc leaves it)");
    if (!showOverlay_) return;
    World& w = world();
    const Entity e = selected();
    const std::vector<Vec2> points = soft_tool_points(*w.get<SoftBody2D>(e));
    if (points.size() < std::size_t(kSoftBody2DMinPoints)) return;
    const SoftView view{&r, imgMin, size, w.world_position(e).z};
    const std::vector<Vec2> screen = tool_outline(w, e, points, view);
    const SoftBodyUi& u = softTool_;
    for (std::size_t i = 0; i < screen.size(); ++i) {
        const bool hot = u.hover.kind == SoftToolHitKind::Edge && u.hover.index == int(i);
        dl.line(im(screen[i]), im(screen[(i + 1) % screen.size()]),
                hot ? Color::rgba8(255, 205, 60, 255) : Color::rgba8(120, 255, 170, 220), hot ? 2.5f : 1.5f);
    }
    for (std::size_t i = 0; i < screen.size(); ++i) {
        const bool picked = u.selected == int(i);
        const bool hot = u.hover.kind == SoftToolHitKind::Point && u.hover.index == int(i);
        const float half = hot ? 5.5f : 4.0f;
        dl.circle_filled(im(screen[i]), half, picked ? Color::rgba8(255, 205, 60, 255) : Color::rgba8(40, 40, 40, 230));
        dl.circle(im(screen[i]), half, Color::rgba8(230, 255, 240, 255), 1.5f);
    }
}

void Editor::set_soft_editing(bool on) {
    soft_tool_end_drag(true);
    if (!on) {
        disarm_tool(ToolKind::SoftBody);
        return;
    }
    arm_tool(ToolKind::SoftBody);
    softTool_.editing = true;
}

// "Outline from sprite alpha": the whole outline replaced, one undo step.
void Editor::soft_tool_from_sprite(const std::string& id) {
    if (play_ != PlayState::Edit) return;
    soft_tool_end_drag(false);
    std::string err;
    const CommandResult res = edit_command("softbody:" + id + ":alpha:" + std::to_string(++softTool_.serial),
                                           "softbody.outline_from_sprite", Json{{"entity", id}}, &err);
    if (!res.ok) {
        notify(err.empty() ? toolui::Text("editor.softBody.say.notMade"_k) : toolui::literal_text(err), 2);
        return;
    }
    softTool_.selected = -1;
    ++softTool_.edits;
}

void Editor::declare_soft_body_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing) {
    if (!toolSections_) return;
    World& w = world();
    const Entity e = w.find_by_id(id);
    const SoftBody2D* body = e.is_null() ? nullptr : w.get<SoftBody2D>(e);
    if (!body) return;
    softTool_.select_owner(id);
    SoftBodyHost h;
    h.state = &softTool_;
    h.playing = playing;
    h.id = id;
    h.shape = static_cast<int>(body->shape);
    h.points = soft_tool_points(*body).size();
    h.hasSprite = w.has<Sprite>(e);
    // The lambdas run during this build, while `id` stands.
    h.setEditing = [this](bool on) {
        set_soft_editing(on);
        shell_->ui().invalidate();
    };
    h.removePoint = [this, &id] {
        soft_tool_end_drag(false);
        soft_tool_delete_point(world().find_by_id(id));
        shell_->ui().invalidate();
    };
    h.fromSprite = [this, &id] {
        soft_tool_from_sprite(id);
        shell_->ui().invalidate();
    };
    h.named = [&host](std::string_view name, std::string_view node) { host.named(std::string(name), node, true); };
    toolSections_->softBody.declare(ui, h);
}

}  // namespace fa::editor
