// Autotest section EN: the editor's language is chosen with the mouse in Settings, and the menus, the settings page and
// the start screen change at once while what was typed stays.
#include <memory>
#include <string>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/platform/app.h"
#include "fa/toolui/tree.h"
#include "sokol_app.h"

namespace fa::editor {

void Editor::at_section_EN(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    const std::uint32_t command = menu::kApple ? SAPP_MODIFIER_SUPER : SAPP_MODIFIER_CTRL;
    auto press = [this, &step](int code, std::uint32_t mods) {
        step(4, [this, code, mods] {
            atMods_ = mods;
            inject_key(SAPP_EVENTTYPE_KEY_DOWN, code);
            inject_key(SAPP_EVENTTYPE_KEY_UP, code);
            atMods_ = 0;
            if (mods == SAPP_MODIFIER_SUPER) inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_LEFT_SUPER);
            if (mods == SAPP_MODIFIER_CTRL) inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_LEFT_CONTROL);
        });
    };
    // Whether something on screen says exactly `words`.
    auto says = [this](std::string_view words) {
        for (const toolui::Node& node : shell_->ui().nodes())
            if (node.shown && (node.name == words || node.text == words)) return true;
        return false;
    };
    // A row of an open list of choices has no widget name of its own: it is found by the end of its node's id.
    auto option_at = [this](const std::string& key) {
        const std::string tail = "o:" + key;
        for (const toolui::Node& node : shell_->ui().nodes())
            if (node.shown && node.id.ends_with(tail))
                return Vec2{(node.rect.x + node.rect.w * 0.5f) / dpi_, (node.rect.y + node.rect.h * 0.5f) / dpi_};
        at_check(false, "the list of languages offers \"" + key + "\"");
        return Vec2{-100, -100};
    };
    auto choose = [this, &step, &click, option_at](const std::string& key) {
        click("set:user:language");
        step(2, [this, option_at, key] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, option_at(key)); });
        step(2, [this, option_at, key] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, option_at(key)); });
        step(6, [this, option_at, key] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, option_at(key)); });
    };
    // Whether a field on screen holds `text`.
    auto holds = [this](std::string_view text) {
        for (const toolui::Node& node : shell_->ui().nodes())
            if (node.shown && node.value.is_string() && node.value.get_ref<const std::string&>() == text) return true;
        return false;
    };

    // Typed and not entered in the console's command line, which stays on screen beside Settings.
    click("log:command");
    step(6, [this] {
        for (char c : std::string("half typed")) inject_char(unsigned(static_cast<unsigned char>(c)));
    });
    press(SAPP_KEYCODE_COMMA, command);
    step(4, [] {});
    choose("en");
    step(2, [this, says] {
        at_check(says("Language") && !says("Idioma"), "Settings: English chosen says the row in English");
    });
    choose("es");
    step(4, [this, says, holds] {
        at_check(says("Idioma"), "...Spanish chosen says it in Spanish at once");
        at_check(holds("half typed"), "...and what was typed elsewhere is still there");
        at_check(menu_words().resolve("editor.menu.item.file"_k) == "Archivo", "...the menus are in Spanish");
        if constexpr (!menu::kApple) at_check(says("Archivo"), "...and the menu bar shows it");
    });
    snap("editor_language_es.png");

    auto left = std::make_shared<std::string>();
    step(2, [this, left] {
        *left = fs::path_to_utf8(projectDir_);
        close_project();
    });
    step(8, [this, says] {
        at_check(!engine_ && says("Bienvenido a FactorIA"), "the start screen is in Spanish");
    });
    snap("editor_language_start.png");
    click("project:settings");
    step(4, [] {});
    choose("system");
    step(4, [this] { at_check(interface_.language.empty(), "...where the system's language can be chosen again"); });
    choose("en");
    click("welcome:back");
    step(6, [this, says] { at_check(says("Welcome to FactorIA"), "...and in English after choosing it there"); });
    step(2, [this, left] { open_project(*left); });
    step(1, [this] {
        atWaitCount_ = 0;
        atWaitUntil_ = [this] { return engine_ && pendingOpen_.empty() && !pendingWelcome_ && atReopenIn_ == 0; };
        atWaitWhat_ = "the project to open again after the start screen";
    });
    step(4, [] {});
    press(SAPP_KEYCODE_COMMA, command);
    step(4, [] {});
    choose("system");
    press(SAPP_KEYCODE_ESCAPE, 0);
    step(4, [] {});
}

}  // namespace fa::editor
