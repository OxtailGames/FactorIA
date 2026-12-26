// Autotest section WC: the size handles of a selected WorldCanvas in the viewport (viewport_canvas.cpp). A drag of the
// right edge widens the canvas about its centre in ONE undo step, the height stays, undo puts it back, and Esc during a
// drag of the top edge leaves neither a change nor a step.
#include <memory>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/scene/world_canvas.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

namespace {
const char* kCanvasScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "wc_camera", "components": { "Transform": { "position": [0, 0, 3] },
        "Camera": { "projection": "perspective", "fov": 60, "primary": true } } },
    { "id": "wc_panel", "components": { "Transform": {}, "WorldCanvas": { "size": [1, 0.6] } } }
  ]
})";

struct WCState {
    Vec2 grab{}, to{};
    std::size_t undo0 = 0;
    float width = 0.0f;
};
}  // namespace

void Editor::at_section_WC(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto m = std::make_shared<WCState>();
    auto size_of = [this] {
        const Entity e = world().find_by_id("wc_panel");
        const WorldCanvas* c = e.is_null() ? nullptr : world().get<WorldCanvas>(e);
        return c ? c->size : Vec2{};
    };
    auto wait_until = [this, &step](std::function<bool()> cond, const char* what) {
        step(1, [this, cond, what] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
            atWaitWhat_ = what;
        });
    };
    auto drag = [this, &step, &wait_until, m](const char* handle, Vec2 by) {
        step(2, [this, m, handle, by] {
            m->grab = at_widget(handle);
            m->to = Vec2{m->grab.x + by.x, m->grab.y + by.y};
            m->undo0 = undo_depth();
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->grab);
        });
        step(2, [this] { at_check(canvasHover_ != 0, "the canvas handle is under the mouse"); });
        step(2, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, m->grab); });
        wait_until([this] { return canvasDrag_.active; }, "the canvas drag to start");
        step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->to); });
        wait_until([this] { return canvasDrag_.wrote; }, "the canvas drag to write");
    };
    auto release = [this, &step, &wait_until, m] {
        step(2, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, m->to); });
        wait_until([this] { return !canvasDrag_.active; }, "the canvas drag to end");
        step(3, [] {});
    };

    step(2, [this, project_file] {
        stop();
        write_file(project_file(scenePath_), kCanvasScene);
        reload_scene_from_disk();
        select_id("wc_panel");
        gizmoMode_ = GizmoMode::Move;
        focus_window("###Viewport");
        dirty_ = false;
    });
    step(6, [this] {
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE,
                     Vec2{vpImageMin_.x + vpImageSize_.x * 0.5f, vpImageMin_.y + vpImageSize_.y * 0.1f});
    });
    drag("canvas:width", Vec2{40.0f, 0.0f});
    release();
    step(3, [this, m, size_of] {
        m->width = size_of().x;
        at_check(m->width > 1.01f && size_of().y == 0.6f,
                 "dragging the right edge widens the canvas (" + std::to_string(m->width) + " m)");
        at_check(undo_depth() == m->undo0 + 1, "the drag is one undo step");
        undo();
    });
    step(3, [this, size_of] { at_check(size_of().x == 1.0f, "undo puts the width back"); });
    drag("canvas:height", Vec2{0.0f, -30.0f});
    step(3, [this, size_of] { at_check(size_of().y > 0.61f, "dragging the top edge up makes the canvas taller"); });
    step(3, [this] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_ESCAPE); });
    step(3, [this] { inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_ESCAPE); });
    release();
    step(3, [this, m, size_of] {
        at_check(size_of().y == 0.6f && undo_depth() == m->undo0, "Esc leaves no change and no undo step");
        canvasDrag_ = CanvasDrag{};
        select_id("");
    });
    // A new world panel: hidden by what is in front of it in 3D, on top in a 2D scene (no depth to order it by).
    auto made = [this] {
        const Entity e = selected_id().empty() ? Entity{} : world().find_by_id(selected_id());
        return e.is_null() ? nullptr : world().get<WorldCanvas>(e);
    };
    step(3, [this] { create_world_panel(""); });
    step(3, [this, made] {
        at_check(made() && !made()->onTop, "a world panel made in a 3D scene is not on top");
        undo();
        world().each<Camera>([](Entity, Camera& c) { c.projection = Projection::Orthographic; });
        create_world_panel("");
    });
    step(3, [this, made] {
        at_check(made() && made()->onTop, "a world panel made in a 2D scene is on top");
        undo();
        select_id("");
        reload_scene_from_disk();
    });
}

}  // namespace fa::editor
