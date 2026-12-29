// Settings and Help with no project open: what needs none, alone in the window over the start screen.
#include "editor_internal.h"
#include "imgui.h"
#include "settings_dock.h"
#include "sokol_app.h"

#include "fa/core/log.h"

namespace fa::editor {

using toolui::operator""_k;

void Editor::build_welcome_shell() {
    savedPrefs_.reset();
    // No layout of its own: nothing of it is read or written.
    shell_ = std::make_unique<Shell>(std::filesystem::path(), std::filesystem::path(), [](std::size_t) {});
    shell_->ui().set_clipboard(&toolkit_clipboard());
    std::vector<std::string> wrong;
    interface_ = read_interface_settings(Json::object(), wrong);  // not the last project's switches
    read_person_interface(wrong);
    for (const std::string& line : wrong) FA_WARN("editor", "{}", line);
    apply_interface();
    keep_log_history();
    shell_->set_panel_body("settings", [this] { declare_settings_panel(); }, true);
    shell_->set_panel_body("feedback", [this] { declare_help_panel(); }, true);
    quick_.emplace();
    SettingsWindow& window = settings_dock().window;
    if (const SettingsPage* page = settings_page(window.page()); page && SettingsWindow::needs_project(*page))
        window.show("roles");
}

void Editor::open_welcome_settings() { open_settings(settings_dock().window.page()); }

void Editor::welcome_settings_step(int width, int height, float scale, float top) {
    if (!welcome_settings_open()) {
        drop_shell();
        welcomeAsk_ = false;
        return;
    }
    if (!shell_) build_welcome_shell();
    toolui::Ui& ui = shell_->ui();
    shell_->begin(width, height, scale, top);
    if (std::exchange(welcomeAsk_, false)) quick_->focus();
    std::string back, ask;
    shell_->declare_alone(welcomeHelp_ ? "feedback" : "settings", [this, &ui, &back, &ask] {
        toolui::NodeDesc row;
        row.layout.direction = toolui::Direction::Row;
        row.layout.align = toolui::Align::Center;
        row.layout.gap = toolui::Space::X12;
        row.layout.padding(toolui::Space::X8);
        row.layout.shrink = 0.0f;
        ui.open("header", row);
        toolui::ButtonProps props;
        props.name = "editor.settings.back"_k;
        if (toolui::button(ui, "back", props).clicked) welcomeBack_ = true;
        back = ui.child_id("back");
        toolui::NodeDesc room;
        room.layout.grow = 1.0f;
        ui.open("room", room);
        ui.close();
        toolui::Layout field;
        field.width = 440.0f;
        field.minWidth = 160.0f;
        quickPick_ = quick_->declare(ui, quick_host(), field);
        ask = ui.child_id("ask");
        ui.close();
    });
    declare_settings_dialogs();
    shell_->end({});
    quick_pick(std::exchange(quickPick_, {}));
    at_track_node("welcome:back", back);
    at_track_node("ask:field", ask);
    update_settings_panel();
    update_help_panel();
    save_shell();
    pendingFocus_ = nullptr;  // there is one panel, and it is in front
    if (std::exchange(welcomeBack_, false)) {
        // Help over Settings: Back shows Settings again.
        if (welcomeHelp_ && showSettings_) {
            welcomeHelp_ = false;
            wake_in(0.0, "panels");
        } else {
            leave_welcome_settings();
        }
    }
}

void Editor::leave_welcome_settings() {
    if (engine_) return;
    if (std::exchange(welcomeHelp_, false)) wake_in(0.0, "panels");
    if (!showSettings_) return;
    showSettings_ = false;
    settings_panel_closed();  // unsaved AI pages are asked about, and the window stays for the answer
    wake_in(0.0, "panels");
}

// Cmd/Ctrl+, and Cmd/Ctrl+K on the start screen (with the window open the field takes Cmd/Ctrl+K itself).
void Editor::welcome_keys() {
    const ImGuiIO& io = ImGui::GetIO();
    if (!io.KeyCtrl || io.KeyShift || io.KeyAlt) return;
    if (!nativeMenu_ && ImGui::IsKeyPressed(ImGuiKey_Comma, false)) open_interface_settings();
    if (!shell_ && ImGui::IsKeyPressed(ImGuiKey_K, false)) {
        welcomeAsk_ = true;
        open_welcome_settings();
    }
}

}  // namespace fa::editor
