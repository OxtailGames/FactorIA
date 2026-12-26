// Autotest section V2: View button > Viewport view (viewport_view.h, docs/EDITOR.md). Overdraw is picked with real
// clicks on the menu: the viewport's picture is not the lit one any more, the renderer itself keeps no debug view between frames (the view
// holds for the editor's own frame only), a screenshot taken through the engine (what the toolbar's button and game.screenshot take) is the
// lit picture, the choice is written to the layout file, Play shows the game as it is and Stop gives the view back, and Lit puts the lit
// picture back. Pictures are compared over the viewport's rectangle, as a mean difference per channel (0..255).
#include <algorithm>
#include <cstdlib>
#include <memory>

#include "autotest_common.h"
#include "editor_internal.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

namespace {

// Its own 3D scene (the section must not depend on what an earlier one left in the world): a perspective camera, a sun and two cubes, one
// in front of the other, so overdraw counts 2 where they overlap and the view differs from the lit picture.
const char* const kViewsScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "v2_camera", "components": { "Transform": { "position": [0, 1, 6] },
        "Camera": { "projection": "perspective", "fov": 60, "primary": true } } },
    { "id": "v2_sun", "components": { "Transform": { "rotation": [-50, 30, 0] }, "Light": { "intensity": 0.8 } } },
    { "id": "v2_back", "components": { "Transform": { "position": [0, 0.5, -1], "scale": [2, 2, 2] },
        "MeshRenderer": { "mesh": "cube", "color": [0.8, 0.4, 0.2, 1] } } },
    { "id": "v2_front", "components": { "Transform": { "position": [0.5, 0.5, 1] },
        "MeshRenderer": { "mesh": "cube", "color": [0.3, 0.6, 0.9, 1] } } }
  ]
})";

}  // namespace

void Editor::at_section_V2(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    struct Vs {
        Image lit, over, play, back, litAgain, shotLit, shotOver;
    };
    auto vs = std::make_shared<Vs>();
    // The mean absolute difference of two window captures over the viewport's image; -1 when they cannot be compared.
    auto diff = [this](const Image& a, const Image& b) {
        if (a.rgba.empty() || a.width != b.width || a.height != b.height) return -1.0;
        const int x0 = std::clamp(int(vpImageMin_.x * dpi_), 0, a.width),
                  x1 = std::clamp(int((vpImageMin_.x + vpImageSize_.x) * dpi_), 0, a.width);
        const int y0 = std::clamp(int(vpImageMin_.y * dpi_), 0, a.height),
                  y1 = std::clamp(int((vpImageMin_.y + vpImageSize_.y) * dpi_), 0, a.height);
        double sum = 0;
        long long n = 0;
        for (int y = y0; y < y1; ++y)
            for (int x = x0; x < x1; ++x) {
                const size_t i = (size_t(y) * size_t(a.width) + size_t(x)) * 4;
                for (int c = 0; c < 3; ++c) sum += std::abs(int(a.rgba[i + size_t(c)]) - int(b.rgba[i + size_t(c)]));
                n += 3;
            }
        return n ? sum / double(n) : -1.0;
    };
    auto wait_until = [this, &step](std::function<bool()> cond, const std::string& what) {
        step(1, [this, cond, what] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
            atWaitWhat_ = what;
        });
    };
    // The menu path: View, then Viewport view, then the item (the submenu opens on hover).
    auto pick_view = [this, &step, &click, wait_until](const std::string& name) {
        click("viewport:camera-menu");
        step(3, [] {});
        click("menu:viewport-view");
        wait_until([this, name] { return at_visible("menu:viewport-view:" + name); }, "the Viewport view submenu");
        click("menu:viewport-view:" + name);
        step(3, [this] {
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{900, 884});
        });  // off the menu and off the viewport's tooltip
    };
    auto capture_into = [this, &step](Image Vs::* slot, std::shared_ptr<Vs> state, const char* what) {
        step(3, [this, slot, state, what] {
            toasts_.clear();
            atPostFrame_.push_back([this, slot, state, what] { at_check(capture_window((*state).*slot), what); });
        });
        step(2, [] {});
    };

    // ---- the lit picture, as the window and as the engine's own screenshot
    step(2, [this, project_file] {
        stop();
        write_file(project_file(scenePath_), kViewsScene);
        reload_scene_from_disk();
        select_id("");
        showViewport_ = true;
        viewportView_ = DebugView::None;
    });
    step(4, [this] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{900, 884}); });
    capture_into(&Vs::lit, vs, "captured the window with the lit viewport");
    step(2, [this, vs] {
        std::string err;
        at_check(engine_->capture_frame(vs->shotLit, &err), "the engine's screenshot of the lit scene: " + err);
    });

    // ---- Overdraw from the menu
    pick_view("overdraw");
    step(3, [this] {
        at_check(viewportView_ == DebugView::Overdraw,
                 "View button > Viewport view > Overdraw chooses the overdraw view");
        at_check(viewport_view_shown() == DebugView::Overdraw, "...and the viewport shows it while editing");
        at_check(engine_->renderer() && engine_->renderer()->debug_view() == DebugView::None,
                 "...but the renderer keeps no debug view between frames: only the editor's own frame draws it");
        at_check(shell_->store().settings().value("viewportView", std::string()) == "overdraw",
                 "...and the layout file records the choice");
    });
    capture_into(&Vs::over, vs, "captured the window with the overdraw view");
    snap("editor_viewport_view.png");
    step(2, [this, vs, diff] {
        const double d = diff(vs->lit, vs->over);
        FA_INFO("autotest", "viewport difference lit/overdraw: {:.1f}", d);
        at_check(d > 6.0, "the viewport frame with Overdraw differs from the lit one (mean difference " +
                              std::to_string(d) + ")");
        std::string err;
        at_check(engine_->capture_frame(vs->shotOver, &err), "the engine's screenshot with the view on: " + err);
        const double s = diff(vs->shotLit, vs->shotOver);
        at_check(s >= 0 && s < 1.0,
                 "a screenshot taken while editing with the view on is the lit picture (mean difference " +
                     std::to_string(s) + ")");
    });

    // ---- Play shows the game as it is, Stop gives the view back
    step(2, [this] { play(); });
    wait_until([this] { return play_ == PlayState::Playing; }, "Play");
    step(8, [this] {
        at_check(viewportView_ == DebugView::Overdraw, "Play keeps the choice");
        at_check(viewport_view_shown() == DebugView::None,
                 "...but the viewport shows the game's own picture while it plays");
    });
    capture_into(&Vs::play, vs, "captured the window while the game plays");
    step(2, [this, vs, diff] {
        const double d = diff(vs->over, vs->play);
        at_check(d > 6.0,
                 "the viewport while playing is not the overdraw picture (mean difference " + std::to_string(d) + ")");
        stop();
    });
    step(8, [this] { at_check(viewport_view_shown() == DebugView::Overdraw, "Stop applies the chosen view again"); });
    capture_into(&Vs::back, vs, "captured the window after Stop");
    step(2, [this, vs, diff] {
        const double d = diff(vs->over, vs->back);
        at_check(d >= 0 && d < 3.0,
                 "after Stop the viewport is the overdraw picture again (mean difference " + std::to_string(d) + ")");
    });

    // ---- Lit again from the menu
    pick_view("none");
    step(3, [this] {
        at_check(viewportView_ == DebugView::None, "Lit puts the lit view back");
        at_check(viewport_view_shown() == DebugView::None, "...and the corner label goes");
    });
    capture_into(&Vs::litAgain, vs, "captured the window with Lit chosen again");
    step(2, [this, vs, diff] {
        const double d = diff(vs->lit, vs->litAgain);
        at_check(d >= 0 && d < 3.0, "Lit again is the lit picture (mean difference " + std::to_string(d) + ")");
    });

    // ---- back to the fixture the other sections expect
    step(2, [this, project_file] {
        stop();
        write_file(project_file(scenePath_), kFixtureScene);
        reload_scene_from_disk();
        select_id("");
    });
}

}  // namespace fa::editor
