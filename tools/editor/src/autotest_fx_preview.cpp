// Autotest section U3: the Inspector's motion previews (docs/editor/EDITOR_ANIMATION.md, "Previews in the Inspector (UiMotion, Text reveal, SpriteFx)").
// Editor::at_section_U3(AtScript&) adds its steps to the script, called by at_build_tools_script in the order of the full run
// (autotest_sections.h).
#include <cmath>
#include <filesystem>
#include <memory>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/render/text_reveal.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

void Editor::at_section_U3(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    // ------------------------------------------------------------------------------------------ U3. Inspector previews
    // A button with a UiMotion (appear: slideUp), a menu panel with two such buttons and a stagger, and a Text with a reveal. The
    // Preview button of a transition moves the selected element in the edit view (a pose, not the scene), a second click puts it
    // back, a selection change too, "Preview all appear" poses the whole panel, and "Preview reveal" types the text out and gives
    // Text.revealElapsed back. None of them marks the scene changed or adds an undo step, and a save during a reveal preview writes
    // the scene's own value.
    struct Us {
        std::size_t undo = 0;
        Vec2 position{};
    };
    auto u = std::make_shared<Us>();
    auto click_widget = [this, &step](const std::string& name, int button = 0) {
        step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(name)); });
        step(2, [this, name, button] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget(name), button); });
        step(4, [this, name, button] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget(name), button); });
    };
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    auto posed = [this](const char* id) {
        const Entity e = world().find_by_id(id);
        return !e.is_null() && !world().ui_motion_pose(e).identity();
    };
    auto text_of = [this]() -> Text* {
        const Entity e = world().find_by_id("title");
        return e.is_null() ? nullptr : world().get<Text>(e);
    };
    auto show = [this, &step](const std::string& id, const std::string& scrollTo, const std::string& widget) {
        step(2, [this, id, scrollTo] {
            select_id(id);
            focus_window("###Inspector");
            inspScrollTo_ = scrollTo;
        });
        step(3, [] {});
        step(1, [this, widget] {
            atWaitCount_ = 0;
            atWaitUntil_ = [this, widget] { return at_visible(widget); };
        });
    };

    step(2, [this, project_file] {
        stop();
        write_file(project_file(scenePath_), R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "camera", "name": "Main Camera", "components": { "Camera": { "primary": true } } },
    { "id": "play_btn", "name": "Play", "components": { "Transform": { "position": [0, 100, 0] },
        "Button": { "text": "Play", "size": [120, 40] },
        "UiMotion": { "appear": "slideUp", "appearDuration": 1.5, "appearAmount": 64 } } },
    { "id": "menu", "name": "Menu", "components": { "Transform": { "position": [0, -40, 0] }, "Panel": { "size": [200, 120] },
        "UiMotion": { "stagger": 0.5 } },
      "children": [
        { "id": "row_a", "name": "Row A", "components": { "Button": { "text": "A", "size": [120, 30] },
            "UiMotion": { "appear": "slideLeft", "appearDuration": 1.5 } } },
        { "id": "row_b", "name": "Row B", "components": { "Button": { "text": "B", "size": [120, 30] },
            "UiMotion": { "appear": "fade", "appearDuration": 1.5 } } } ] },
    { "id": "title", "name": "Title", "components": { "Transform": { "position": [0, 160, 0] },
        "Text": { "text": "Hello brave new world", "revealSpeed": 6, "revealStyle": "fade" } } }
  ]
})");
        reload_scene_from_disk();
        showInspector_ = showHierarchy_ = true;
    });
    // ---- UiMotion: the Preview of `appear` on the selected button
    show("play_btn", "UiMotion.appear", "insp:motion:preview:appear");
    step(2, [this, u] {
        const Entity e = world().find_by_id("play_btn");
        at_check(!e.is_null() && world().has<UiMotion>(e), "the scene has the button with a UiMotion");
        at_check(at_visible("insp:motion:preview:appear"), "the appear preset has its Preview button");
        dirty_ = false;  // from here on the checks ask whether a preview touches the scene
        u->undo = undo_depth();
        u->position = Vec2{world().get<Transform>(e)->position.x, world().get<Transform>(e)->position.y};
    });
    click_widget("insp:motion:preview:appear");
    wait_until([posed] { return posed("play_btn"); });
    step(2, [this, u] {
        at_check(fxPreview_.kind == FxPreview::Kind::Motion, "a click on Preview starts a motion preview");
        const Entity e = world().find_by_id("play_btn");
        at_check(std::fabs(world().ui_motion_pose(e).offset.y) > 0.0f, "the element is moved by the slide");
        at_check(!dirty_, "...the scene is not marked changed");
        at_check(undo_depth() == u->undo, "...and no undo step was added");
        const Transform* t = world().get<Transform>(e);
        at_check(t->position.x == u->position.x && t->position.y == u->position.y,
                 "...and its Transform is the authored one");
    });
    // A second click on the same button (now "Stop preview") puts the element back.
    click_widget("insp:motion:preview:appear");
    step(2, [this, posed] {
        at_check(fxPreview_.kind == FxPreview::Kind::None, "a second click stops the preview");
        at_check(!posed("play_btn"), "...and the element is back at rest");
    });
    // Another selection stops it too.
    click_widget("insp:motion:preview:appear");
    wait_until([posed] { return posed("play_btn"); });
    step(2, [this] { select_id("title"); });
    step(3, [this, u, posed] {
        at_check(fxPreview_.kind == FxPreview::Kind::None, "selecting another entity stops the preview");
        at_check(!posed("play_btn"), "...and puts the pose back");
        at_check(!dirty_ && undo_depth() == u->undo, "...with the scene unchanged and no undo step");
    });
    // ---- Preview all appear on the panel: both rows move at once (the second one waits its stagger at the away pose)
    show("menu", "UiMotion.onLeave", "insp:motion:previewall:appear");
    click_widget("insp:motion:previewall:appear");
    wait_until([posed] { return posed("row_a") && posed("row_b"); });
    step(2, [this, u, posed] {
        at_check(fxPreview_.kind == FxPreview::Kind::Motion && fxPreview_.all, "Preview all starts a preview of the panel");
        at_check(posed("row_a") && posed("row_b"), "...both rows are posed");
        at_check(!posed("menu"), "...and the panel itself, which has no preset, is not");
        at_check(!dirty_ && undo_depth() == u->undo, "...with the scene unchanged and no undo step");
    });
    click_widget("insp:motion:previewall:appear");
    step(2, [this, posed] {
        at_check(fxPreview_.kind == FxPreview::Kind::None && !posed("row_a") && !posed("row_b"),
                 "a second click puts the rows back");
    });
    // ---- Text: Preview reveal types the text out and gives revealElapsed back
    show("title", "Text.materialParams", "insp:text:previewreveal");
    click_widget("insp:text:previewreveal");
    wait_until([this, text_of] {
        const Text* t = text_of();
        return fxPreview_.kind == FxPreview::Kind::Reveal && t && t->revealElapsed > 0.0f;
    });
    step(2, [this, u, text_of] {
        const Text* t = text_of();
        float elapsed = 0.0f;
        at_check(t && text_reveal_draw_time(*t, elapsed), "during the preview the text is drawn partly revealed");
        at_check(!dirty_ && undo_depth() == u->undo, "...the scene is not marked changed and no undo step was added");
    });
    wait_until([this] { return fxPreview_.kind == FxPreview::Kind::None; });
    step(2, [this, u, text_of] {
        const Text* t = text_of();
        float elapsed = 0.0f;
        at_check(t && t->revealElapsed == 0.0f && t->revealSeen == 0,
                 "when the preview ends Text.revealElapsed and revealSeen are what the scene had");
        at_check(t && !text_reveal_draw_time(*t, elapsed), "...and the edit view shows the whole text again");
        at_check(!dirty_ && undo_depth() == u->undo, "...with the scene unchanged and no undo step");
    });
    // A save during the preview stops it first: the file holds the scene's own revealElapsed.
    click_widget("insp:text:previewreveal");
    wait_until([this, text_of] {
        const Text* t = text_of();
        return fxPreview_.kind == FxPreview::Kind::Reveal && t && t->revealElapsed > 0.0f;
    });
    step(2, [this, text_of] {
        (void)save_scene_now();
        const Text* t = text_of();
        at_check(fxPreview_.kind == FxPreview::Kind::None, "a save stops the reveal preview");
        at_check(t && t->revealElapsed == 0.0f, "...before it writes the scene (revealElapsed is 0)");
    });
    step(2, [this, project_file] {
        const std::string saved = read_file(project_file(scenePath_));
        at_check(saved.find("revealElapsed") == std::string::npos || saved.find("\"revealElapsed\": 0") != std::string::npos,
                 "the saved scene holds no revealElapsed of a preview");
        select_id("");
    });
}

}  // namespace fa::editor
