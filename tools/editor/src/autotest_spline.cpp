// Autotest section SP: the spline tool (View > Spline tool, spline_tool.cpp). A 3D scene (perspective camera, a Spline of four smooth points)
// and a 2D one (orthographic camera, a "2d" Spline); the mouse is injected over the viewport at the screen points of the handles and of
// the curve. In each: a drag of a point is ONE undo step (several mouse moves, one entry) and Undo / Redo give back the exact component
// JSON; Esc puts the start back with no undo step; Ctrl+click on the curve inserts a point on it; Delete removes the picked point; M
// changes its mode; a dragged tangent handle makes the point bezier; the panel's Closed checkbox is one undo step; a plain click on the
// curve of a Spline with no mesh selects its entity.
#include <algorithm>
#include <cmath>
#include <memory>

#include "autotest_common.h"
#include "editor_internal.h"
#include "imgui.h"
#include "imgui_internal.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

namespace {

const char* kSpline3dScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "sp_camera", "components": { "Transform": { "position": [0, 0, 12] },
        "Camera": { "projection": "perspective", "fov": 60, "primary": true } } },
    { "id": "sp_3d", "name": "Road", "components": { "Transform": { "position": [0, 0, 0] }, "Spline": { "space": "3d", "points": [
        { "position": [-6, -2, 0] }, { "position": [-2, 2, 0] }, { "position": [2, -2, 0] }, { "position": [6, 2, 0] } ] } } }
  ]
})";

const char* kSpline2dScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "sp_camera", "components": { "Transform": { "position": [0, 0, 0] },
        "Camera": { "projection": "orthographic", "orthoSize": 100, "primary": true } } },
    { "id": "sp_2d", "name": "Path", "components": { "Transform": { "position": [0, 0, 0] }, "Spline": { "space": "2d", "points": [
        { "position": [-60, -20] }, { "position": [-20, 30] }, { "position": [20, -20] }, { "position": [60, 30] } ] } } }
  ]
})";

struct SpState {
    Vec2 grab{}, cur{};
    Json before, after;
    std::size_t undo0 = 0, redo0 = 0, count0 = 0;
    double distance = 0;
};

}  // namespace

void Editor::at_section_SP(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto m = std::make_shared<SpState>();
    auto points_of = [this](const std::string& id) -> Json {
        const Entity e = world().find_by_id(id);
        const Spline* s = e.is_null() ? nullptr : world().get<Spline>(e);
        return s ? s->points : Json();
    };
    auto spline_of = [this](const std::string& id) -> const Spline* {
        const Entity e = world().find_by_id(id);
        return e.is_null() ? nullptr : world().get<Spline>(e);
    };
    auto position_of = [points_of](const std::string& id, std::size_t i) {
        const std::vector<SplinePoint> p = spline_points_from_json(points_of(id), 4.0f);
        return i < p.size() ? p[i].position : Vec3{1e9f, 1e9f, 1e9f};
    };
    // The panel position of a local point of the (identity-placed) spline.
    auto panel_of = [this](Vec3 world) {
        Renderer* r = engine_->renderer();
        const Vec2 d = r->world_to_screen(world);
        return Vec2{vpImageMin_.x + d.x / float(r->target_width()) * vpImageSize_.x,
                    vpImageMin_.y + d.y / float(r->target_height()) * vpImageSize_.y};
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
    // Grab the handle `name` (a tracked widget of the viewport overlay), move the mouse by (dx, dy) in two steps, optionally let go.
    auto grab = [this, &step, &wait_until, m](const std::string& handle) {
        step(2, [this, m, handle] {
            m->grab = m->cur = at_widget(handle);
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->grab);
        });
        step(2, [this, m] { at_check(vpHovered_, "the mouse is over the viewport (no panel covers it)"); });
        step(2, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, m->grab); });
        wait_until([this] { return spline_.drag.active; }, "the spline drag to start");
    };
    auto move_by = [this, &step, &wait_until, m](float dx, float dy) {
        step(2, [this, m, dx, dy] {
            m->cur = Vec2{m->grab.x + dx, m->grab.y + dy};
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->cur);
        });
        wait_until([this] { return spline_.drag.wrote; }, "the spline drag to write");
        step(3, [] {});
    };
    auto release = [this, &step, &wait_until, m] {
        step(2, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, m->cur); });
        wait_until([this] { return !spline_.drag.active; }, "the spline drag to end");
        step(3, [] {});
    };
    // Ctrl+click at a panel position, then let go of Ctrl.
    auto ctrl_click_at = [this, &step, &hold_ctrl](std::function<Vec2()> where) {
        hold_ctrl(true);
        step(2, [this, where] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, where()); });
        step(3, [this, where] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, where()); });
        step(3, [this, where] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, where()); });
        hold_ctrl(false);
        step(3, [] {});
    };

    // One phase per space: the same checks with a different scene.
    auto phase = [&, this](const char* sceneText, const std::string& id, bool twoD) {
        // ---- the scene, the tool on
        step(2, [this, project_file, sceneText, id] {
            stop();
            write_file(project_file(scenePath_), sceneText);
            reload_scene_from_disk();
            select_id(id);
            spline_ = SplineUi{};
            showSplineTool_ = true;
            showOverlay_ = true;
            pendingFocus_ = "Spline tool";
            dirty_ = false;
        });
        step(4, [this] { pendingFocus_ = "Spline tool"; });
        // A panel that is floating over the viewport image moves to the left column (it docks next to the Inspector on a first run).
        step(3, [this] {
            ImGuiWindow* w = ImGui::FindWindowByName("Spline tool");
            at_check(w != nullptr, "the Spline tool window exists");
            if (!w || w->DockId != 0 || w->DockNode != nullptr) return;
            const bool over = w->Pos.x < vpImageMin_.x + vpImageSize_.x && w->Pos.x + w->Size.x > vpImageMin_.x &&
                              w->Pos.y < vpImageMin_.y + vpImageSize_.y && w->Pos.y + w->Size.y > vpImageMin_.y;
            if (!over) return;
            ImGui::SetWindowPos(w, ImVec2(8, 28));
            ImGui::SetWindowSize(w, ImVec2(std::max(120.0f, std::min(340.0f, vpImageMin_.x - 16.0f)), 520));
        });
        step(3, [this, id, twoD] {
            at_check(spline_tool_active(), "the tool is on: the panel is open and a Spline is selected");
            at_check(at_visible("spline:editing") && at_visible("spline:closed") && at_visible("spline:row:0"),
                     "the panel lists the toggles and the points");
            at_check(at_visible("spline:point:0") && at_visible("spline:point:3"),
                     "the viewport shows the four point handles");
            at_check(spline_cached(world().find_by_id(id)) != nullptr && spline_.drawn >= 1, "the curve is drawn");
            (void)twoD;
        });

        // ---- drag a point: several mouse moves, ONE undo step
        step(2, [this, m, id, points_of] {
            m->before = points_of(id);
            m->undo0 = undo_depth();
            m->count0 = m->before.size();
        });
        grab("spline:point:1");
        move_by(24, 10);
        move_by(48, 20);
        release();
        step(3, [this, m, id, twoD, points_of, position_of] {
            m->after = points_of(id);
            const Vec3 p0 = position_of(id, 1);
            at_check(m->after != m->before, "the drag changed Spline.points");
            at_check(m->after.size() == m->count0, "...and kept the number of points");
            at_check(undo_depth() == m->undo0 + 1, "...as ONE undo step (depth " + std::to_string(undo_depth()) +
                                                       " from " + std::to_string(m->undo0) + ")");
            at_check(spline_.drags >= 1 && spline_.selected == 1, "...and the dragged point is the selected one");
            at_check(dirty(), "...and the scene is dirty");
            at_check(position_of(id, 1).x > (twoD ? -20.0f : -2.0f) + 0.01f, "...to the right (+x)");
            at_check(position_of(id, 1).y < (twoD ? 30.0f : 2.0f) - 0.01f,
                     "...and down (-y): the mouse went down on the screen");
            at_check(twoD || std::fabs(p0.z) < 0.05f, "...staying on the plane that faces the camera (z unchanged)");
            if (twoD) {
                const Json& pos = m->after[1]["position"];
                at_check(pos.is_array() && pos.size() == 2, "...a 2D point keeps two numbers");
            }
            for (std::size_t i : {std::size_t(0), std::size_t(2), std::size_t(3)})
                at_check(m->after[i] == m->before[i], "...the other points are unchanged");
            m->redo0 = redo_depth();
            undo();
        });
        step(3, [this, m, id, points_of] {
            at_check(points_of(id) == m->before, "Undo gives back the exact points");
            at_check(undo_depth() == m->undo0, "...with the one entry gone");
            redo();
        });
        step(3, [this, m, id, points_of] {
            at_check(points_of(id) == m->after, "Redo gives back the dragged points");
            at_check(undo_depth() == m->undo0 + 1, "...and the one entry");
        });

        // ---- Esc during a drag puts the start back and leaves no undo step
        step(2, [this, m, id, points_of] {
            m->before = points_of(id);
            m->undo0 = undo_depth();
        });
        grab("spline:point:2");
        move_by(-20, 14);
        step(3, [this, m, id, points_of] {
            at_check(points_of(id) != m->before, "the point follows the mouse before Esc");
        });
        press(SAPP_KEYCODE_ESCAPE);
        step(3, [this, m, id, points_of] {
            at_check(!spline_.drag.active, "Esc ends the drag");
            at_check(points_of(id) == m->before, "...and puts the start points back");
            at_check(undo_depth() == m->undo0,
                     "...with no undo step left (depth " + std::to_string(undo_depth()) + ")");
        });
        step(2, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, m->cur); });
        step(3, [] {});

        // ---- Ctrl+click on the curve inserts a point there
        step(2, [this, m, id, points_of, spline_of] {
            m->before = points_of(id);
            m->undo0 = undo_depth();
            const SplineUi::Cached* c = spline_cached(world().find_by_id(id));
            m->distance = c ? c->curve.length * 0.5 : 0.0;
            (void)spline_of;
        });
        ctrl_click_at([this, m, id, panel_of] {
            const SplineUi::Cached* c = spline_cached(world().find_by_id(id));
            return c ? panel_of(spline_sample(c->curve, m->distance).position) : Vec2{};
        });
        step(3, [this, m, id, points_of, position_of] {
            const Json now = points_of(id);
            at_check(now.size() == m->before.size() + 1,
                     "Ctrl+click on the curve inserted a point (" + std::to_string(now.size()) + ")");
            at_check(undo_depth() == m->undo0 + 1, "...as ONE undo step");
            at_check(spline_.selected >= 1 && spline_.selected <= 3,
                     "...and the new point is the selected one (" + std::to_string(spline_.selected) + ")");
            (void)position_of;
            m->after = now;
            undo();
        });
        step(3, [this, m, id, points_of] {
            at_check(points_of(id) == m->before, "Undo takes the inserted point away");
            redo();
        });
        step(3, [this, m, id, points_of] { at_check(points_of(id) == m->after, "Redo puts it back"); });

        // ---- Delete removes the selected point
        step(2, [this, m, id, points_of] {
            m->before = points_of(id);
            m->undo0 = undo_depth();
            at_check(spline_.selected >= 0, "a point is selected before Delete");
        });
        press(SAPP_KEYCODE_DELETE);
        step(3, [this, m, id, points_of] {
            const Json now = points_of(id);
            at_check(now.size() + 1 == m->before.size(),
                     "Delete removed the selected point (" + std::to_string(now.size()) + ")");
            at_check(undo_depth() == m->undo0 + 1, "...as ONE undo step");
            m->after = now;
            undo();
        });
        step(3, [this, m, id, points_of] {
            at_check(points_of(id) == m->before, "Undo brings the point back");
            redo();
        });
        step(3, [this, m, id, points_of] { at_check(points_of(id) == m->after, "Redo removes it again"); });

        // ---- M changes the mode of the selected point (smooth -> bezier), one undo step
        step(2, [this, m, id, points_of] {
            spline_.selected = 1;
            m->before = points_of(id);
            m->undo0 = undo_depth();
        });
        press(SAPP_KEYCODE_M);
        step(3, [this, m, id, points_of] {
            const Json now = points_of(id);
            at_check(now.size() == m->before.size() && now[1].value("mode", "") == "bezier",
                     "M turned point 1 into a bezier point: " + now[1].dump());
            at_check(undo_depth() == m->undo0 + 1, "...as ONE undo step");
            at_check(now[1].contains("tangentOut") && now[1].contains("tangentIn"),
                     "...with the handles it had on screen written");
            m->after = now;
        });

        // ---- drag a tangent handle: the point stays bezier, one undo step
        step(2, [this, m, id, points_of] {
            m->before = points_of(id);
            m->undo0 = undo_depth();
            at_check(at_visible("spline:tangent:out:1"), "the bezier point shows its leaving handle");
        });
        grab("spline:tangent:out:1");
        move_by(10, -30);
        move_by(20, -40);
        release();
        step(3, [this, m, id, points_of] {
            const Json now = points_of(id);
            at_check(now != m->before && now[1].value("mode", "") == "bezier",
                     "dragging the handle changed the bezier point");
            at_check(undo_depth() == m->undo0 + 1, "...as ONE undo step");
            at_check(now[0] == m->before[0] && now[2] == m->before[2], "...the other points are unchanged");
            undo();
        });
        step(3, [this, m, id, points_of] { at_check(points_of(id) == m->before, "Undo puts the handle back"); });

        // ---- the panel: Closed is one undo step
        step(2, [this, m, id, spline_of] {
            m->undo0 = undo_depth();
            at_check(spline_of(id) && !spline_of(id)->closed, "the spline starts open");
        });
        click("spline:closed");
        step(3, [this, m, id, spline_of] {
            at_check(spline_of(id) && spline_of(id)->closed, "the Closed checkbox closes the spline");
            at_check(undo_depth() == m->undo0 + 1, "...as ONE undo step");
            undo();
        });
        step(3, [this, id, spline_of] { at_check(spline_of(id) && !spline_of(id)->closed, "Undo opens it again"); });

        // ---- a plain click on the curve of an unselected Spline (no mesh) selects its entity
        step(2, [this, m, id] {
            selection_.clear();
            m->undo0 = undo_depth();
            m->distance = 0.0;
            const SplineUi::Cached* c = spline_cached(world().find_by_id(id));
            m->distance = c ? c->curve.length * 0.8 : 0.0;
        });
        step(3, [this, id, m] {
            at_check(selected().is_null(), "nothing is selected before the click");
            const SplineUi::Cached* c = spline_cached(world().find_by_id(id));
            if (!c) return;
            Renderer* r = engine_->renderer();
            const Vec2 d = r->world_to_screen(spline_sample(c->curve, m->distance).position);
            m->grab = Vec2{vpImageMin_.x + d.x / float(r->target_width()) * vpImageSize_.x,
                           vpImageMin_.y + d.y / float(r->target_height()) * vpImageSize_.y};
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->grab);
        });
        step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, m->grab); });
        step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, m->grab); });
        step(4, [this, id, m] {
            at_check(!selected().is_null() && world().id_of(selected()) == id,
                     "a click on the curve selects the Spline entity");
            at_check(undo_depth() == m->undo0, "...and writes nothing");
        });
    };

    phase(kSpline3dScene, "sp_3d", false);
    phase(kSpline2dScene, "sp_2d", true);

    step(2, [this] {
        showSplineTool_ = false;
        spline_ = SplineUi{};
        selection_.clear();
        atMods_ = 0;
    });
}

}  // namespace fa::editor
