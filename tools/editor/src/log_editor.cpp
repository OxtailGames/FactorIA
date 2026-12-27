// The editor's side of the Log panel (log_panel.cpp, docs/editor/EDITOR_LOG.md): what the panel asks of the engine and
// of the project, and what wakes an editor that draws on demand when the log grows.
#include "editor_internal.h"
#include "log_panel.h"

namespace fa::editor {

LogPanel& Editor::log_panel() {
    if (!log_) log_ = std::make_shared<LogPanel>();
    return *log_;
}

void Editor::keep_log_history() {
    set_log_history({static_cast<std::size_t>(interface_.logLines),
                     static_cast<std::size_t>(interface_.logMemoryMb) * (std::size_t(1) << 20)});
}

LogHost Editor::log_host() {
    LogHost host;
    host.playing = play_ == PlayState::Playing;
    host.run = [this](const std::string& line) { run_console_line(line); };
    host.commands = [this] { return engine_ ? log_commands(engine_->commands()) : std::vector<LogCommand>(); };
    if (!engine_) return host;
    host.root = fs::path_from_utf8(projectDir_);
    const auto entity = [this](const std::string& name) { return world().find(name); };
    host.hasEntity = [entity](const std::string& name) { return !entity(name).is_null(); };
    host.selectEntity = [this, entity](const std::string& name) {
        const Entity e = entity(name);
        if (e.is_null()) return;
        select_id(world().id_of(e));
        hierRevealId_ = world().id_of(e);
    };
    // Files of the project by the path the project knows them under; only what the editor itself can open.
    const auto relative = [this](const std::filesystem::path& file) {
        std::error_code ec;
        return fs::path_to_utf8(std::filesystem::relative(file, fs::path_from_utf8(projectDir_), ec));
    };
    host.canOpen = [](const std::filesystem::path& file) {
        // Scenes open here; other kinds only when the editor has a window for them (a script has none).
        const std::string name = fs::path_to_utf8(file.filename());
        return name.ends_with(".scene.json");
    };
    host.open = [this, relative](const std::filesystem::path& file) { open_project_file(relative(file), "scene"); };
    host.showInFolder = [this](const std::filesystem::path& file) {
        const std::string error = reveal_in_file_manager(fs::path_to_utf8(file));
        if (!error.empty()) notify(error, 2);
    };
    host.askAi = [this](const std::string& text) {
        const AiRun* run = ai_run_of(chat_.current().id);
        // A tab whose run is going takes no message.
        if (run && run->active()) chat_.add(static_cast<i64>(std::time(nullptr)));
        std::string& input = chat_.current().input;
        if (!input.empty()) input += '\n';  // what was waiting to be sent stays
        input += text;
        aiFocusInput_ = true;
        open_panel("ai");
        shell_->ui().set_focus("");  // the keys are the message's: Enter there sends it
        wake_in(0.0, "panels");
    };
    return host;
}

void Editor::declare_log_panel() {
    toolui::Ui& ui = shell_->ui();
    LogPanel& panel = log_panel();
    if (shell_->take_keys("console") && !ui.focus().starts_with(ui.child_id(""))) panel.focus_input();
    panel.declare(ui, log_host());
}

// Once a frame, whether or not the panel is in front.
void Editor::update_log_panel() {
    if (!log_ || !shell_) return;
    if (!shell_->shown("console")) {
        log_->menu().clear();
        log_->idle(log_host());
        return;
    }
    // Lines logged by this thread during the frame ask for the next one (other threads wake the loop themselves).
    if (log_->behind(log_last_seq())) wake_in(0.1, "log");
}

void Editor::track_log() {
    if (!at_recording() || !shell_ || !log_ || shell_->stage()) return;
    toolui::Ui& ui = shell_->ui();
    for (const auto& [name, node] : log_->nodes())
        if (ui.find(node)) at_track_node(name, node);
    at_track_menu(log_->menu());
}

}  // namespace fa::editor
