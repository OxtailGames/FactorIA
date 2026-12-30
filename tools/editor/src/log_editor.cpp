// The editor's side of the Log panel (log_panel.cpp, docs/editor/EDITOR_LOG.md): what the panel asks of the engine and
// of the project, and what wakes an editor that draws on demand when the log grows.
#include "editor_internal.h"
#include "log_panel.h"
#include "log_views.h"

namespace fa::editor {

using toolui::operator""_k;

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
        if (!error.empty()) notify(toolui::literal_text(error), 2);
    };
    host.askAi = [this](const std::string& text) {
        const AiRun* run = ai_run_of(chat_.current().id);
        // A tab whose run is going takes no message.
        if (run && run->active()) chat_.add(static_cast<i64>(std::time(nullptr)));
        close_review();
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

ConsoleViews& Editor::console_views() {
    if (!views_) views_ = std::make_shared<ConsoleViews>();
    return *views_;
}

bool Editor::audio_view_shown() {
    return views_ && views_->view == ConsoleView::Audio && shell_ && shell_->shown("console");
}

void Editor::start_validation() {
    ConsoleViews& views = console_views();
    if (!engine_ || views.check.running()) return;
    // In a child process: the check loads every scene and sets the process's project root while it works.
    views.check.start(fs::path_from_utf8(projectDir_), "project.validate", Json::object(), 600.0);
    wake_in(0.0, "panels");
}

void Editor::validate_now() {
    console_views().view = ConsoleView::Validation;
    open_panel("console");
    start_validation();
}

void Editor::take_validation() {
    if (!views_) return;
    std::optional<ChildCommandOutcome> done = views_->check.take_result();
    if (!done) return;
    if (done->cancelled) {
        FA_INFO("editor", "validate: stopped");
    } else if (done->ok) {
        views_->validation.set_report(done->value);
        FA_INFO("editor", "validate: {} error(s), {} warning(s)", views_->validation.errors(),
                views_->validation.warnings());
    } else {
        views_->validation.set_failure(done->error, done->hint);
        FA_WARN("editor", "validate: {}", done->error);
    }
    wake_in(0.0, "panels");
}

void Editor::declare_log_panel() {
    toolui::Ui& ui = shell_->ui();
    ConsoleViews& views = console_views();
    LogPanel& panel = log_panel();
    if (shell_->take_keys("console") && views.view == ConsoleView::Log && !ui.focus().starts_with(ui.child_id("")))
        panel.focus_input();
    views.tabs = ui.child_id("views");
    if (const ConsoleView now = console_tabs(ui, views.view); now != views.view) {
        views.view = now;
        ui.invalidate();
    }
    if (views.view == ConsoleView::Log) {
        panel.declare(ui, log_host());
    } else if (views.view == ConsoleView::Audio) {
        AudioHost audio;
        audio.live = play_ != PlayState::Edit;
        audio.poll = [this] {
            if (engine_) poll_audio_log(engine_->commands(), audioLog_);
        };
        views.audio.declare(ui, audioLog_, audio);
    } else {
        const LogHost log = log_host();
        ValidationHost check;
        check.running = views.check.running();
        check.root = log.root;
        check.run = [this] { start_validation(); };
        check.cancel = [this] { console_views().check.cancel(); };
        check.canOpen = log.canOpen;
        check.open = log.open;
        check.showInFolder = log.showInFolder;
        check.hasEntity = log.hasEntity;
        check.selectEntity = log.selectEntity;
        views.validation.declare(ui, check);
    }
}

// Once a frame, whether or not the panel is in front.
void Editor::update_log_panel() {
    take_validation();
    if (!log_ || !shell_) return;
    if (!shell_->shown("console") || console_views().view != ConsoleView::Log) {
        log_->menu().clear();
        static const LogHost none;  // idle() asks only for the history, the process's here
        log_->idle(none);
        return;
    }
    // Lines logged by this thread during the frame ask for the next one (other threads wake the loop themselves).
    if (log_->behind(log_last_seq())) wake_in(0.1, "log");
}

void Editor::track_log() {
    if (!at_recording() || !shell_ || !log_ || !views_ || shell_->stage()) return;
    toolui::Ui& ui = shell_->ui();
    for (const char* view : {"log", "audio", "validation"})
        if (const std::string id = views_->tabs + "/strip/tab:" + view; ui.find(id))
            at_track_node(std::string("console:tab:") + view, id);
    const auto& nodes = views_->view == ConsoleView::Log     ? log_->nodes()
                        : views_->view == ConsoleView::Audio ? views_->audio.nodes()
                                                             : views_->validation.nodes();
    for (const auto& [name, node] : nodes)
        if (ui.find(node)) at_track_node(name, node);
    if (views_->view == ConsoleView::Log) at_track_menu(log_->menu());
}

}  // namespace fa::editor
