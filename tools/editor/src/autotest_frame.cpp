// Autotest section FR: the editor's frame used as a person does, with injected clicks and keys: the Panels button, the
// View button over the scene, the field at the bottom and the interface settings (shell_editor.cpp, frame_toolbar.cpp,
// view_button.cpp, quick_field.cpp).
#include <atomic>
#include <chrono>
#include <memory>
#include <string>
#include <thread>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/core/jobs.h"
#include "fa/platform/app.h"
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
    step(2, [this] { showAudio_ = false; });
    open_panel_by_name("Audio");
    step(4, [this] {
        at_check(showAudio_, "the Panels button: a name typed and Enter opens the panel");
        at_check(!toolbar_.panelsOpen, "...and the list closes");
    });
    click("toolbar:panels");
    type("Audio");
    snap("editor_frame_panels.png");
    press(SAPP_KEYCODE_W, command);
    step(4, [this] { at_check(!showAudio_, "Cmd/Ctrl+W on the row of an open panel closes it"); });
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
        at_check(ImGui::GetIO().WantTextInput, "...also to a panel's text field that a click in the field had left");
    });
    press(SAPP_KEYCODE_ESCAPE, 0);  // out of that box: the shortcuts act again
    step(4, [] {});

    // ----------------------------------------------------------------------------------- The interface settings
    press(SAPP_KEYCODE_COMMA, command);
    step(6, [this] { at_check(showInterface_, "Cmd/Ctrl+comma opens the interface settings"); });
    snap("editor_frame_settings.png");
    click("settings:names");
    step(6, [this] { at_check(!interface_.buttonNames, "the switch hides the names of the buttons at once"); });
    snap("editor_frame_icons.png");
    click("settings:names");
    step(6, [this] { at_check(interface_.buttonNames, "...and shows them again"); });
    press(SAPP_KEYCODE_ESCAPE, 0);
    step(6, [this] { at_check(!showInterface_, "Escape closes the interface settings"); });

    // With the field and the menus closed the window has next to nothing to draw (the same bound as section DR: the wake
    // that ends the wait and what is still settling; that the field itself asks for no frame is a test of its own).
    struct Still {
        std::uint64_t frames = 0;
        std::atomic<bool> held{false};
        std::thread timer;
        ~Still() {
            if (timer.joinable()) timer.join();
        }
    };
    auto still = std::make_shared<Still>();
    const auto hold = [this, still](double seconds) {
        if (still->timer.joinable()) still->timer.join();
        still->frames = atFramesDrawn_;
        still->held = false;
        still->timer = std::thread([s = still.get(), seconds] {  // `still` joins it before it goes
            std::this_thread::sleep_for(std::chrono::duration<double>(seconds));
            s->held = true;
            app_wake("autotest");
        });
        atWaitUntil_ = [this, still] {  // and for the work on other threads, which draws while it runs
            const jobs::Info pool = jobs::info();
            return still->held.load() && !running_job() && pool.pending == 0 && pool.mainTasksQueued == 0;
        };
    };
    step(1, [this, hold] {
        atOnDemand_ = true;
        hold(6.0);  // the notices of the steps above leave
    });
    step(1, [hold] { hold(2.0); });
    step(1, [this, still] {
        atOnDemand_ = false;
        if (!app_draws_on_demand()) return;
        const std::uint64_t drawn = atFramesDrawn_ - still->frames;
        FA_INFO("autotest", "field and menus closed, 2 s: {} frames", drawn);
        at_check(drawn <= 10, "the window draws next to nothing once the field and the menus are closed (" +
                                  std::to_string(drawn) + " frames in 2 s)");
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
