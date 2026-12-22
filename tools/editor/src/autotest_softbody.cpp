// Autotest section SB: soft bodies in the editor (soft_body_tool.cpp, View > Soft body tool, and the Hierarchy's "Create soft
// body"). The mouse is injected over the viewport at the screen points of the outline. A drag of a point is ONE undo step that
// leaves the other points where they are on screen, Undo / Redo restore exactly, Esc puts the start back with no step,
// Ctrl+click on an edge adds a point, Delete removes it, a ready circle becomes a polygon with its first edit, the panel
// traces the outline of a sprite, a click inside an outline selects its entity, and a ready jelly is made from the menu.
#include <algorithm>
#include <cmath>
#include <memory>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/core/image.h"
#include "imgui.h"
#include "imgui_internal.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

namespace {

const char* kSoftScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "sb_camera", "components": { "Transform": { "position": [0, 0, 0] },
        "Camera": { "projection": "orthographic", "orthoSize": 100, "primary": true } } },
    { "id": "sb_blob", "name": "Blob", "components": { "Transform": { "position": [-50, 0, 0] },
        "SoftBody2D": { "shape": "polygon", "points": [-25, -25, 25, -25, 25, 25, -25, 25] },
        "Shape2D": { "color": "#59d98cff" } } },
    { "id": "sb_ball", "name": "Ball", "components": { "Transform": { "position": [40, 30, 0] },
        "SoftBody2D": { "preset": "balloon", "shape": "circle", "radius": 25, "pointCount": 10 },
        "Shape2D": { "color": "#f25966ff" } } },
    { "id": "sb_leaf", "name": "Leaf", "components": { "Transform": { "position": [40, -40, 0] },
        "SoftBody2D": {}, "Sprite": { "texture": "assets/sb_disc.png" } } }
  ]
})";

struct SbState {
    Vec2 grab{}, cur{};
    std::vector<Vec2> world0, world1;
    std::vector<float> points0, points1;
    Vec3 position0{}, position1{};
    std::size_t undo0 = 0, redo0 = 0;
};

}  // namespace

void Editor::at_section_SB(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto m = std::make_shared<SbState>();
    auto body_of = [this](const std::string& id) -> const SoftBody2D* {
        const Entity e = world().find_by_id(id);
        return e.is_null() ? nullptr : world().get<SoftBody2D>(e);
    };
    auto points_of = [body_of](const std::string& id) {
        const SoftBody2D* b = body_of(id);
        return b ? std::vector<float>(b->points.begin(), b->points.end()) : std::vector<float>{};
    };
    auto position_of = [this](const std::string& id) {
        const Entity e = world().find_by_id(id);
        const Transform* t = e.is_null() ? nullptr : world().get<Transform>(e);
        return t ? t->position : Vec3{1e9f, 1e9f, 1e9f};
    };
    auto outline_of = [this](const std::string& id) {
        const Entity e = world().find_by_id(id);
        return e.is_null() ? std::vector<Vec2>{} : soft_body_world_outline(world(), e);
    };
    auto wait_until = [this, &step](std::function<bool()> cond, const char* what) {
        step(1, [this, cond, what] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
            atWaitWhat_ = what;
        });
    };
    auto press = [this, &step](int keyCode) {
        step(3, [this, keyCode] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, keyCode); });
        step(3, [this, keyCode] { inject_key(SAPP_EVENTTYPE_KEY_UP, keyCode); });
    };
    auto hold_ctrl = [this, &step](bool down) {
        step(2, [this, down] {
#if defined(__APPLE__)
            atMods_ = down ? SAPP_MODIFIER_SUPER : 0;  // Dear ImGui swaps Cmd and Ctrl on macOS: io.KeyCtrl is Cmd
            inject_key(down ? SAPP_EVENTTYPE_KEY_DOWN : SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_LEFT_SUPER);
#else
            atMods_ = down ? SAPP_MODIFIER_CTRL : 0;
            inject_key(down ? SAPP_EVENTTYPE_KEY_DOWN : SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_LEFT_CONTROL);
#endif
        });
    };
    auto click_at = [this, &step](std::function<Vec2()> where, int button) {
        step(2, [this, where] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, where()); });
        step(3, [this, where, button] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, where(), button); });
        step(3, [this, where, button] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, where(), button); });
        step(3, [] {});
    };
    // Grab the tracked outline point `handle` and move the mouse by (dx, dy) in two steps.
    auto drag_by = [this, &step, &wait_until, m](const std::string& handle, float dx, float dy) {
        step(2, [this, m, handle] {
            m->grab = m->cur = at_widget(handle);
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->grab);
        });
        step(2, [this] { at_check(vpHovered_, "the mouse is over the viewport (no panel covers it)"); });
        step(2, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, m->grab); });
        wait_until([this] { return softTool_.drag.active; }, "the soft body drag to start");
        for (const float t : {0.5f, 1.0f})
            step(3, [this, m, dx, dy, t] {
                m->cur = Vec2{m->grab.x + dx * t, m->grab.y + dy * t};
                inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->cur);
            });
        wait_until([this] { return softTool_.drag.wrote; }, "the soft body drag to write");
    };
    auto release = [this, &step, &wait_until, m] {
        step(2, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, m->cur); });
        wait_until([this] { return !softTool_.drag.active; }, "the soft body drag to end");
        step(3, [] {});
    };
    auto remember = [this, m, points_of, position_of, outline_of](const std::string& id) {
        m->points0 = points_of(id);
        m->position0 = position_of(id);
        m->world0 = outline_of(id);
        m->undo0 = undo_depth();
    };

    // ---- the scene, the tool and "Show colliders" on
    step(2, [this, project_file] {
        stop();
        Image disc;
        disc.width = disc.height = 32;
        disc.rgba.assign(32 * 32 * 4, 0);
        for (int y = 0; y < 32; ++y)
            for (int x = 0; x < 32; ++x) {
                std::uint8_t* p = &disc.rgba[(std::size_t(y) * 32 + std::size_t(x)) * 4];
                p[0] = p[1] = 200, p[2] = 60;
                p[3] = std::hypot(x + 0.5 - 16, y + 0.5 - 16) <= 14 ? 255 : 0;
            }
        const std::vector<std::uint8_t> png = encode_png(disc);
        write_file(project_file("assets/sb_disc.png"), std::string(png.begin(), png.end()));
        write_file(project_file(scenePath_), kSoftScene);
        reload_scene_from_disk();
        select_id("sb_blob");
        softTool_ = SoftBodyUi{};
        showSoftTool_ = true;
        showOverlay_ = true;
        showColliders_ = true;
        pendingFocus_ = "Soft body tool";
        dirty_ = false;
    });
    step(4, [this] { pendingFocus_ = "Soft body tool"; });
    // A panel that is floating over the viewport image moves to the left column.
    step(3, [this] {
        ImGuiWindow* w = ImGui::FindWindowByName("Soft body tool");
        at_check(w != nullptr, "the Soft body tool window exists");
        if (!w || w->DockId != 0 || w->DockNode != nullptr) return;
        const bool over = w->Pos.x < vpImageMin_.x + vpImageSize_.x && w->Pos.x + w->Size.x > vpImageMin_.x &&
                          w->Pos.y < vpImageMin_.y + vpImageSize_.y && w->Pos.y + w->Size.y > vpImageMin_.y;
        if (!over) return;
        ImGui::SetWindowPos(w, ImVec2(8, 28));
        ImGui::SetWindowSize(w, ImVec2(std::max(120.0f, std::min(340.0f, vpImageMin_.x - 16.0f)), 420));
    });
    step(3, [this] {
        at_check(soft_tool_active(), "the tool is on: the panel is open and a SoftBody2D is selected");
        at_check(at_visible("softbody:edit") && at_visible("softbody:delete"), "the panel has its toggle and button");
        at_check(at_visible("softbody:point:0") && at_visible("softbody:point:3"),
                 "the viewport shows the four points");
    });

    // ---- drag a point: ONE undo step, the other points stay where they are
    step(2, [remember] { remember("sb_blob"); });
    drag_by("softbody:point:2", 24, -16);
    release();
    snap("editor_softbody_tool");
    step(3, [this, m, points_of, position_of, outline_of] {
        m->points1 = points_of("sb_blob");
        m->position1 = position_of("sb_blob");
        m->world1 = outline_of("sb_blob");
        at_check(m->points1.size() == 8 && m->points1 != m->points0, "the drag changed SoftBody2D.points");
        at_check(undo_depth() == m->undo0 + 1, "...as ONE undo step");
        at_check(dirty() && softTool_.selected == 2, "...the scene is dirty and the point is picked");
        at_check(m->position1.x > m->position0.x && m->position1.y > m->position0.y,
                 "...the entity follows the mean of the points");
        at_check(m->world1.size() == 4 && m->world0.size() == 4, "...four points before and after");
        if (m->world1.size() != 4 || m->world0.size() != 4) return;
        at_check(m->world1[2].x > m->world0[2].x + 1 && m->world1[2].y > m->world0[2].y + 1,
                 "...the point went up and right");
        for (std::size_t i : {std::size_t(0), std::size_t(1), std::size_t(3)})
            at_check(length(m->world1[i] - m->world0[i]) < 0.05f, "...and the other points did not move");
        m->redo0 = redo_depth();
        undo();
    });
    step(3, [this, m, points_of, position_of] {
        at_check(points_of("sb_blob") == m->points0, "Undo gives back the exact points");
        at_check(position_of("sb_blob") == m->position0, "...and the exact position");
        at_check(undo_depth() == m->undo0 && redo_depth() == m->redo0 + 1, "...with the one entry moved to Redo");
        redo();
    });
    step(3, [this, m, points_of, position_of] {
        at_check(points_of("sb_blob") == m->points1 && position_of("sb_blob") == m->position1, "Redo gives it back");
    });

    // ---- Esc during a drag: nothing
    step(2, [this, remember] {
        remember("sb_blob");
        dirty_ = false;
    });
    drag_by("softbody:point:0", -20, 12);
    press(SAPP_KEYCODE_ESCAPE);
    step(2, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, m->cur); });
    step(3, [this, m, points_of, position_of] {
        at_check(!softTool_.drag.active, "Esc ends the drag");
        at_check(points_of("sb_blob") == m->points0 && position_of("sb_blob") == m->position0,
                 "...and puts the start back");
        at_check(undo_depth() == m->undo0 && !dirty(), "...with no undo step and a clean scene");
    });

    // ---- Ctrl+click on an edge adds a point, Delete removes it
    step(2, [remember] { remember("sb_blob"); });
    hold_ctrl(true);
    click_at([this] { return at_widget("softbody:edge:0"); }, 0);
    hold_ctrl(false);
    step(3, [this, m, points_of, outline_of] {
        at_check(points_of("sb_blob").size() == 10, "Ctrl+click on an edge adds a point");
        at_check(undo_depth() == m->undo0 + 1 && softTool_.selected == 1, "...one step, the new point picked");
        const std::vector<Vec2> now = outline_of("sb_blob");
        at_check(now.size() == 5 && m->world0.size() == 4 && length(now[0] - m->world0[0]) < 0.6f,
                 "...the old points stay where they are");
    });
    press(SAPP_KEYCODE_DELETE);
    step(3, [this, m, points_of] {
        at_check(points_of("sb_blob").size() == 8, "Delete removes the picked point");
        at_check(undo_depth() == m->undo0 + 2, "...as one step");
    });

    // ---- a click inside another outline selects its entity
    click_at(
        [this, outline_of] {
            Vec2 centre{};
            const std::vector<Vec2> ring = outline_of("sb_ball");
            for (const Vec2& p : ring) centre += p;
            if (!ring.empty()) centre /= float(ring.size());
            Renderer* r = engine_->renderer();
            const Vec2 d = r->world_to_screen(Vec3{centre.x, centre.y, 0});
            return Vec2{vpImageMin_.x + d.x / float(r->target_width()) * vpImageSize_.x,
                        vpImageMin_.y + d.y / float(r->target_height()) * vpImageSize_.y};
        },
        0);
    step(3, [this, remember] {
        at_check(world().id_of(selected()) == "sb_ball", "a click inside an outline selects the soft body");
        remember("sb_ball");
    });

    // ---- a ready circle becomes a polygon with its first edit
    drag_by("softbody:point:0", 14, 0);
    release();
    step(3, [this, m, body_of, points_of] {
        const SoftBody2D* b = body_of("sb_ball");
        at_check(b && b->shape == SoftBody2DShape::Polygon && points_of("sb_ball").size() == 20,
                 "the circle became a polygon of its 10 points");
        at_check(undo_depth() == m->undo0 + 1, "...in one step");
        undo();
    });
    step(3, [this, m, body_of, points_of, position_of] {
        const SoftBody2D* b = body_of("sb_ball");
        at_check(b && b->shape == SoftBody2DShape::Circle && points_of("sb_ball").empty() &&
                     position_of("sb_ball") == m->position0,
                 "Undo gives back the circle");
    });

    // ---- the outline of a sprite, from the panel
    step(3, [this, remember] {
        select_id("sb_leaf");
        remember("sb_leaf");
    });
    step(3, [] {});
    click("softbody:alpha");
    step(3, [this, m, body_of, points_of] {
        const SoftBody2D* b = body_of("sb_leaf");
        at_check(b && b->shape == SoftBody2DShape::Polygon && points_of("sb_leaf").size() == 48,
                 "the panel traced 24 points around the sprite");
        at_check(undo_depth() == m->undo0 + 1, "...in one step");
        undo();
    });
    step(3, [this, m, body_of, points_of] {
        const SoftBody2D* b = body_of("sb_leaf");
        at_check(b && b->shape == SoftBody2DShape::Circle && points_of("sb_leaf").empty(), "Undo takes it back");
    });

    // ---- "Create soft body" in the Hierarchy
    step(3, [this] {
        select_id("");
        pendingFocus_ = "Hierarchy";
    });
    step(4, [this, m] { m->undo0 = undo_depth(); });
    click_at([this] { return at_widget("tree:empty"); }, 1);
    step(3, [this] {
        at_check(at_visible("tree:ctx:softbody"), "the menu of the empty tree offers Create soft body");
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget("tree:ctx:softbody"));
    });
    step(8, [this] { at_check(at_visible("tree:ctx:softbody:jelly"), "its submenu lists the ready bodies"); });
    click("tree:ctx:softbody:jelly");
    step(3, [this, m] {
        const Entity e = selected();
        const SoftBody2D* b = e.is_null() ? nullptr : world().get<SoftBody2D>(e);
        at_check(b && b->preset == SoftBody2DPreset::Jelly && world().has<Shape2D>(e),
                 "Jelly makes a selected entity with a SoftBody2D and a Shape2D");
        at_check(undo_depth() == m->undo0 + 1, "...in one step");
        undo();
    });
    step(3, [this] {
        showSoftTool_ = false;
        showColliders_ = false;
        softTool_ = SoftBodyUi{};
    });
}

}  // namespace fa::editor
