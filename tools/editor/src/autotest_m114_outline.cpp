// Autotest section M9: drawing an outline in the Model panel.
// Each section is an Editor::at_section_<id>(AtScript&) that adds its steps to the script, called by at_build_tools_script in the order of
// the full run (autotest_sections.h).
#include <filesystem>
#include <functional>
#include <memory>

#include "autotest_common.h"
#include "editor_internal.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

void Editor::at_section_M9(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    // The Model panel's Draw mode (docs/editor/EDITOR_MODELING.md, "Drawing an outline"): clicks on the front view make an
    // `outline` node with one model.edit, its points are dragged, a crossing drawing cannot be closed, and Escape leaves.
    struct Os {
        std::size_t undo = 0;
        std::string before, drawn;
    };
    auto os = std::make_shared<Os>();
    const std::string dir = "assets/at-outline";
    const std::string doc = dir + "/shape.model.json";
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    auto click_widget = [this, &step](const std::string& name) {
        step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(name)); });
        step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget(name)); });
        step(4, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget(name)); });
    };
    auto key = [this, &step](sapp_keycode code) {
        step(2, [this, code] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, code); });
        step(4, [this, code] { inject_key(SAPP_EVENTTYPE_KEY_UP, code); });
    };
    // Where a point of the outline's plane is on the screen.
    auto on_view = [this](double x, double y) {
        double sx = 0, sy = 0;
        modeler_.outline.tool.screen({x, y}, sx, sy);
        const Rect& r = modeler_.viewRect;
        return Vec2{(r.x + static_cast<float>(sx) * modeler_.viewK) / dpi_,
                    (r.y + static_cast<float>(sy) * modeler_.viewK) / dpi_};
    };
    auto mouse = [this, &step, on_view](int type, double x, double y) {
        step(2, [this, on_view, type, x, y] { inject_mouse(type, on_view(x, y)); });
    };
    auto click_point = [mouse](double x, double y) {
        mouse(SAPP_EVENTTYPE_MOUSE_MOVE, x, y);
        mouse(SAPP_EVENTTYPE_MOUSE_DOWN, x, y);
        mouse(SAPP_EVENTTYPE_MOUSE_UP, x, y);
    };
    auto settled = [this] {
        const ModelerModel* m = modeler_.model.get();
        return m && m->is_open() && m->valid() && !m->busy() && m->build_is_fresh() && modeler_.hasPicture &&
               !modeler_drawing();
    };

    step(2, [this, doc] {
        write_file(projectDir_ + "/" + doc, R"({
  "format": "factoria.model/1",
  "nodes": [{"op": "box", "id": "base", "size": [0.4, 0.2, 0.4], "align": "bottom"}]
}
)");
        modeler_.outline = {};
        showModeler_ = true;
        open_model_document(doc);
    });
    wait_until([this, settled] { return at_visible("mod:draw") && settled(); });
    click_widget("mod:draw");
    wait_until([this, settled] { return at_visible("mod:outline:view") && settled(); });
    step(4, [this, os, doc, on_view] {
        os->undo = undo_depth();
        os->before = read_file(projectDir_ + "/" + doc);
        // The canvas holds the points the next steps click, also in a small window.
        bool inside = true;
        const Rect& r = modeler_.viewRect;
        for (const Vec2 p : {on_view(-0.5, 0.5), on_view(0.5, 1.2)})
            inside = inside && p.x * dpi_ > r.x && p.x * dpi_ < r.x + r.w && p.y * dpi_ > r.y &&
                     p.y * dpi_ < r.y + r.h && p.y < at_widget("mod:view").y * 2;
        at_check(modeler_.outline.on && inside, "Draw shows the front view with room to draw");
    });
    click_point(-0.5, 0.5);
    click_point(0.5, 0.5);
    click_point(0.5, 1.2);
    click_point(0.2, 1.4);
    key(SAPP_KEYCODE_BACKSPACE);
    step(2, [this, os, doc] {
        at_check(modeler_.outline.tool.draft().size() == 3 && read_file(projectDir_ + "/" + doc) == os->before &&
                     at_visible("mod:outline:close"),
                 "three clicks are three points, Backspace takes the fourth back and nothing is written yet");
    });
    click_point(-0.5, 1.2);
    click_point(-0.5, 0.5);
    wait_until(settled);
    step(4, [this, os, doc] {
        const ModelerModel& m = *modeler_.model;
        const Json* node = modeler_.selected.empty() ? nullptr : modeler_.model->node(modeler_.selected);
        os->drawn = read_file(projectDir_ + "/" + doc);
        at_check(node && node->value("op", std::string()) == "outline" && node->contains("points") &&
                     (*node)["points"].size() == 4 && undo_depth() == os->undo + 1 && m.valid() &&
                     modeler_.outline.tool.draft().empty() && modeler_.outline.tool.editing(),
                 "a click on the first point writes the outline as one undo step and leaves its points to edit");
    });
    snap("editor_model_outline.png");
    // A point of the outline (the top right one, local (0.5, 0.3) around the node's middle) is dragged.
    mouse(SAPP_EVENTTYPE_MOUSE_MOVE, 0.5, 0.3);
    mouse(SAPP_EVENTTYPE_MOUSE_DOWN, 0.5, 0.3);
    mouse(SAPP_EVENTTYPE_MOUSE_MOVE, 0.6, 0.5);
    mouse(SAPP_EVENTTYPE_MOUSE_MOVE, 0.7, 0.6);
    mouse(SAPP_EVENTTYPE_MOUSE_UP, 0.7, 0.6);
    wait_until(settled);
    step(4, [this, os] {
        const OutlineLoops& loops = modeler_.outline.tool.loops();
        const bool moved = !loops.empty() && loops[0].size() == 4 && loops[0][2] == OutlinePoint{0.7, 0.6};
        at_check(moved && undo_depth() == os->undo + 2, "dragging a point is one undo step");
    });
    step(2, [this] { undo(); });
    wait_until(settled);
    step(4, [this, os, doc] {
        at_check(read_file(projectDir_ + "/" + doc) == os->drawn && modeler_.outline.tool.editing(),
                 "Undo puts the point back");
    });
    click_widget("mod:outline:new");
    step(4, [this] { at_check(!modeler_.outline.tool.editing(), "New outline lets go of the node"); });
    click_point(-0.4, 0.1);
    click_point(0.4, 0.5);
    click_point(0.4, 0.1);
    click_point(-0.4, 0.5);
    key(SAPP_KEYCODE_ENTER);
    step(4, [this, os, doc] {
        at_check(modeler_.outline.tool.draft().size() == 4 && undo_depth() == os->undo + 1 &&
                     read_file(projectDir_ + "/" + doc) == os->drawn &&
                     modeler_.outline.tool.message().find("crosses") != std::string::npos,
                 "a crossing outline says so and cannot be closed");
    });
    snap("editor_model_outline_cross.png");
    key(SAPP_KEYCODE_ESCAPE);
    step(2, [this] {
        at_check(modeler_.outline.on && modeler_.outline.tool.draft().empty(), "Escape drops the drawing");
    });
    key(SAPP_KEYCODE_ESCAPE);
    step(4,
         [this] { at_check(!modeler_.outline.on && at_visible("mod:reset_view"), "another Escape leaves Draw mode"); });

    step(2, [this, dir] {
        showModeler_ = false;
        modeler_close_document();
        std::error_code ec;
        std::filesystem::remove_all(projectDir_ + "/" + dir, ec);
        project_files_changed();
    });
}

}  // namespace fa::editor
