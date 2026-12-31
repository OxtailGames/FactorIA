// Autotest section FR: the editor's frame used as a person does, with injected clicks and keys: the Panels button, the
// View button over the scene, the field at the bottom and the interface settings (shell_editor.cpp, frame_toolbar.cpp,
// view_button.cpp, quick_field.cpp).
#include <memory>
#include <string>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/platform/app.h"
#include "settings_dock.h"
#include "sokol_app.h"

namespace fa::editor {

void Editor::at_section_FR(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    const std::uint32_t command = menu::kApple ? SAPP_MODIFIER_SUPER : SAPP_MODIFIER_CTRL;
    auto press = [this, &step](int code, std::uint32_t mods) {
        step(4, [this, code, mods] {
            atMods_ = mods;
            inject_key(SAPP_EVENTTYPE_KEY_DOWN, code);
            inject_key(SAPP_EVENTTYPE_KEY_UP, code);
            atMods_ = 0;
            // ...and the modifier's own release, as a keyboard sends it: what the toolkit takes afterwards never
            // reaches the panels' side, which would go on believing it is held, and drawing.
            if (mods == SAPP_MODIFIER_SUPER) inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_LEFT_SUPER);
            if (mods == SAPP_MODIFIER_CTRL) inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_LEFT_CONTROL);
        });
    };
    auto type = [this, &step](const std::string& text) {
        step(6, [this, text] {
            for (char c : text) inject_char(unsigned(static_cast<unsigned char>(c)));
        });
    };

    // ----------------------------------------------------------------------------------- The Panels button
    step(2, [this] { showProfiler_ = false; });
    open_panel_by_name("Performance");
    step(4, [this] {
        at_check(showProfiler_, "the Panels button: a name typed and Enter opens the panel");
        at_check(!toolbar_.panelsOpen, "...and the list closes");
    });
    click("toolbar:panels");
    type("Performance");
    snap("editor_frame_panels.png");
    press(SAPP_KEYCODE_W, command);
    step(4, [this] { at_check(!showProfiler_, "Cmd/Ctrl+W on the row of an open panel closes it"); });
    press(SAPP_KEYCODE_ESCAPE, 0);
    press(SAPP_KEYCODE_ESCAPE, 0);
    step(4, [this] { at_check(!toolbar_.panelsOpen, "Escape closes the Panels list"); });

    // ----------------------------------------------------------------------------------- The View button
    auto before = std::make_shared<bool>(false);
    step(2, [this, before] { *before = showColliders_; });
    click("viewport:camera-menu");
    step(4, [] {});
    snap("editor_frame_view.png");
    click("menu:colliders");
    step(4, [this, before] { at_check(showColliders_ != *before, "the View button switches Show colliders"); });
    click("viewport:camera-menu");
    step(4, [] {});
    click("menu:colliders");
    step(4, [this, before] { at_check(showColliders_ == *before, "...and back"); });

    // ----------------------------------------------------------------------------------- The field at the bottom
    press(SAPP_KEYCODE_K, command);
    step(4, [this] {
        at_check(quick_ && quick_->focused(shell_->ui()), "Cmd/Ctrl+K puts the keyboard in the field at the bottom");
    });
    type("Platform 1");
    step(8, [] {});
    snap("editor_frame_field.png");
    press(SAPP_KEYCODE_ENTER, 0);
    step(6, [this] {
        const Entity e = selected();
        at_check(engine_ && !e.is_null() && world().info(e).name == "Platform 1",
                 "the field finds an object of the scene and Enter selects it");
        at_check(quick_ && !quick_->focused(shell_->ui()), "...and the field gives the keyboard back");
    });
    // A panel's text field has the keyboard again after Escape, with its text and its caret: a name in the Inspector...
    click("insp:EntityInfo.name");
    press(SAPP_KEYCODE_END, 0);
    type("xy");
    press(SAPP_KEYCODE_LEFT, 0);
    press(SAPP_KEYCODE_K, command);
    type("cam");
    press(SAPP_KEYCODE_ESCAPE, 0);
    type("Z");
    press(SAPP_KEYCODE_ENTER, 0);
    step(8, [this] {
        const Entity e = selected();
        at_check(engine_ && !e.is_null() && world().info(e).name == "Platform 1xZy",
                 "Cmd/Ctrl+K and Escape give the keyboard back to a name in the Inspector, the caret where it was");
    });
    // A drag given up with Escape is no change: no undo step, and a saved scene stays saved.
    step(2, [this] { at_check(save_scene_now() && !dirty(), "the scene saves before a drag that is given up"); });
    auto depth = std::make_shared<std::size_t>(0);
    auto grab = std::make_shared<Vec2>();
    step(2, [this, depth, grab] {
        *depth = undo_depth();
        *grab = at_widget("insp:Transform.position.0");
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, *grab);
    });
    step(2, [this, grab] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, *grab); });
    step(2, [this, grab] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{grab->x + 30, grab->y}); });
    step(3, [this] { at_check(dirty(), "...the drag writes while it goes"); });
    press(SAPP_KEYCODE_ESCAPE, 0);
    step(2, [this, grab] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, Vec2{grab->x + 30, grab->y}); });
    step(6, [this, depth] {
        at_check(undo_depth() == *depth && !dirty(),
                 "a drag given up with Escape leaves no undo step and the scene saved");
    });
    // A click that selects another in the same frame it takes the keyboard away: what was typed is the old one's.
    click("insp:EntityInfo.name");
    press(SAPP_KEYCODE_END, 0);
    type("Q");
    click("tree:player");
    step(8, [this] {
        const Entity old = engine_ ? world().find_by_id("platform_1") : kNullEntity;
        const Entity now = engine_ ? world().find_by_id("player") : kNullEntity;
        at_check(!old.is_null() && world().info(old).name == "Platform 1xZyQ",
                 "a name half typed goes to the entity it was typed for when the click selects another");
        at_check(!now.is_null() && selected() == now && world().info(now).name == "Player",
                 "...and never to the one the click selects");
    });
    click("tree:platform_1");
    step(8, [] {});
    press(SAPP_KEYCODE_K, command);
    type("zzz make it rain");
    press(SAPP_KEYCODE_ENTER, 0);
    step(8, [this] {
        at_check(showAi_, "what the field does not find opens the AI Assistant");
        at_check(chat_.current().input == "zzz make it rain", "...with the text in its box");
        at_check(!ai_running(), "...and nothing is sent");
    });
    type(" now");
    step(8, [this] {
        at_check(chat_.current().input == "zzz make it rain now",
                 "...and the keys that follow go after it, in its box");
    });
    snap("editor_frame_ask.png");
    // ...and the assistant's message.
    for (int i = 0; i < 4; ++i) press(SAPP_KEYCODE_LEFT, 0);
    press(SAPP_KEYCODE_K, command);
    press(SAPP_KEYCODE_ESCAPE, 0);
    type("!");
    step(8, [this] {
        at_check(chat_.current().input == "zzz make it rain! now",
                 "Escape gives the keyboard back to the AI Assistant's message, the caret where it was");
    });
    step(2, [this] { chat_.current().input.clear(); });
    click("ask:field");
    type("cam");
    step(4, [this] {
        at_check(quick_ && quick_->search() && quick_->search()->query() == "cam", "a click on the field and typing");
    });
    press(SAPP_KEYCODE_ESCAPE, 0);
    step(6, [this] {
        at_check(quick_ && !quick_->focused(shell_->ui()) && quick_->search()->query().empty(),
                 "Escape empties the field and gives the keyboard back");
        at_check(shell_->ui().text_input().wanted,
                 "...also to a panel's text field that a click in the field had left");
    });
    press(SAPP_KEYCODE_ESCAPE, 0);
    step(4, [this] { at_check(!typing(), "Escape leaves the assistant's box: the shortcuts act again"); });

    // ----------------------------------------------------------------------------------- The interface settings
    press(SAPP_KEYCODE_COMMA, command);
    step(6, [this] {
        at_check(shell_->shown("settings") && settings_dock().window.page() == "interface",
                 "Cmd/Ctrl+comma opens Settings at the editor's interface");
    });
    snap("editor_frame_settings.png");
    click("settings:names");
    step(6, [this] { at_check(!interface_.buttonNames, "the switch hides the names of the buttons at once"); });
    snap("editor_frame_icons.png");
    click("settings:names");
    step(6, [this] { at_check(interface_.buttonNames, "...and shows them again"); });
    step(2, [this] { showSettings_ = false; });
    step(6, [this] { at_check(!shell_->shown("settings"), "the Settings window closes"); });

    // A window with nothing going on draws nothing. The run keeps the file watcher off so that its steps do not depend
    // on a thread; a window a person opens has it on (looking at the files then takes no frame), so the project is
    // opened again with it for this measure.
    auto still = std::make_shared<AtStill>();
    step(2, [this] {
        reload_scene_from_disk();  // what the section edited is dropped: unsaved work would be asked about first
        atWatch_ = true;
        open_project(projectDir_);
    });
    step(4, [this, still] {
        at_check(engine_ && engine_->file_watcher()[0] != '\0', "the project is open again and watches its files");
        atOnDemand_ = true;
        at_hold(still, 11.0);  // the notices leave, and the caret of a field stops blinking 10 s after the last input
    });
    step(1, [this, still] { at_hold(still, 2.0); });
    step(8, [this, still] {
        const std::uint64_t drawn = atFramesDrawn_ - still->frames;
        atOnDemand_ = false;  // a run without draw on demand has nothing to measure
        atWatch_ = false;
        if (app_draws_on_demand()) {
            FA_INFO("autotest", "a settled window, 2 s: {} frames", drawn);
            at_check(drawn <= 2, "a settled window draws nothing (" + std::to_string(drawn) + " frames in 2 s)");
        }
        open_project(projectDir_);
    });

    // The theme and the scale are the person's: they are written to the person's own file (the autotest's folder) and
    // a change of project keeps them.
    step(4, [this] {
        interface_.theme = ThemeChoice::Light;
        interface_.scale = 1.25;
        apply_interface();
    });
    step(2, [this] {
        const std::filesystem::path file = person_settings_file();
        const Result<std::string> text = fs::read_text(fs::path_to_utf8(file));
        const Json saved = text.ok() ? parse_json_lenient(*text) : Json();
        at_check(file.filename() == kPersonSettingsFile && file.parent_path().filename() == "autotest-user",
                 "the person's interface settings go to the autotest's own user folder");
        at_check(at_support::json_at(saved, "/theme") == "light" && at_support::json_at(saved, "/uiScale") == 1.25,
                 "...with the theme and the scale just chosen");
        drop_shell();  // what a change of project does with the frame
    });
    step(6, [this] {
        at_check(shell_ && interface_.theme == ThemeChoice::Light && interface_.scale == 1.25,
                 "a change of project keeps the theme and the scale");
        interface_.theme = ThemeChoice::Dark;
        interface_.scale = 1.0;
        apply_interface();
    });
}

}  // namespace fa::editor
