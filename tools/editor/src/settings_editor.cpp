// The editor's side of the Settings window (settings_window.h): what each page is declared with, what its buttons do,
// and the keyboard shortcuts and menu entries that open it at a page.
#include <memory>

#include "editor_internal.h"
#include "fa/render/renderer.h"
#include "settings_graphics_page.h"
#include "settings_interface_page.h"
#include "settings_window.h"
#include "shell.h"

namespace fa::editor {

struct SettingsDock {
    SettingsWindow window;
    std::string project;  // the one the window was last declared for
};

namespace {

// How often the Graphics page asks the renderer's render.supports table again while it is declared.
constexpr double kGraphicsSupportRefreshS = 10.0;

std::string command_field_doc(const CommandRegistry& commands, const char* command, const char* key) {
    const CommandInfo* info = commands.info(command);
    if (info && info->inputSchema.is_object()) {
        const auto props = info->inputSchema.find("properties");
        if (props != info->inputSchema.end() && props->is_object()) {
            const auto field = props->find(key);
            if (field != props->end() && field->is_object())
                if (const auto d = field->find("description"); d != field->end() && d->is_string())
                    return d->get<std::string>();
        }
    }
    return {};
}

}  // namespace

SettingsDock& Editor::settings_dock() {
    if (settings_) return *settings_;
    settings_ = std::make_shared<SettingsDock>();
    SettingsWindow& window = settings_->window;
    window.set_page(
        "graphics", [this](SettingsForm& form) { settings_graphics_page(form, false); },
        [this](SettingsForm& form) { settings_graphics_page(form, true); });
    window.set_page("interface", [this](SettingsForm& form) { settings_interface_page(form); });
    return *settings_;
}

void Editor::declare_settings_panel() {
    SettingsDock& d = settings_dock();
    if (d.project != projectDir_) {
        d.project = projectDir_;
        d.window.forget();
    }
    d.window.declare(shell_->ui());
}

// After the frame: what the window scrolls to, and its widgets by name for the autotest and agents.
void Editor::update_settings_panel() {
    if (!shell_ || !settings_ || !shell_->shown("settings")) return;
    settings_->window.after_layout(shell_->ui());
    if (!at_recording() || shell_->stage()) return;
    for (const auto& [name, node] : settings_->window.nodes())
        if (shell_->ui().find(node)) at_track_node(name, node);
}

void Editor::open_settings(std::string_view page) {
    settings_dock().window.show(page);
    open_panel("settings");
    wake_in(0.0, "panels");
}

void Editor::settings_interface_page(SettingsForm& form) {
    InterfacePage page{interface_, viewCam_.trackpad};
    page.settings.drawOnDemand = drawOnDemand_;
    page.settings.playFullWindow = playFullWindow_;
    declare_interface_page(form, page);
    if (page.changed) {
        interface_ = page.settings;
        drawOnDemand_ = page.settings.drawOnDemand;
        playFullWindow_ = page.settings.playFullWindow;
        apply_interface();
        keep_log_history();
    }
    if (page.trackpadChanged) view_camera_set_trackpad(page.trackpad);
}

void Editor::graphics_settings_reload() {
    graphicsDir_ = projectDir_;
    graphicsLoadError_.clear();
    graphicsMessage_.clear();
    // Opening and Revert ask the renderer again (what a vendor probe may touch is read once, not every few seconds).
    graphicsSupportStale_ = true;
    wake_in(0.0, "panels");
    if (projectDir_.empty()) return;
    auto s = read_graphics_settings(projectDir_);
    if (s.ok()) {
        graphicsSaved_ = *s;
        graphicsWork_ = *s;
    } else {
        graphicsSaved_ = graphicsWork_ = GraphicsSettings{};
        graphicsLoadError_ = s.error().message + " " + s.error().hint;
    }
}

bool Editor::graphics_settings_save(std::string* error) {
    auto r = write_graphics_settings(projectDir_, graphicsWork_);
    wake_in(0.0, "panels");
    if (!r.ok()) {
        graphicsMessage_ = r.error().message + " " + r.error().hint;
        if (error) *error = graphicsMessage_;
        return false;
    }
    graphicsSaved_ = graphicsWork_;
    graphicsMessage_.clear();
    project_files_changed();
    notify("Graphics settings saved.", 0);
    return true;
}

void Editor::settings_graphics_page(SettingsForm& form, bool footer) {
    const bool open = !projectDir_.empty() && engine_;
    if (open && graphicsDir_ != projectDir_) graphics_settings_reload();
    GraphicsPage page{graphicsWork_, graphicsSaved_, graphicsSupport_, graphicsLoadError_, graphicsMessage_,
                      graphicsLines_};
    page.project = open;
    if (open && !footer) {
        // The renderer's own table (what render.supports answers), not a command call: nothing is logged. A vendor probe
        // behind it may touch the disk, so it is asked when the page opens, on Revert and at most every
        // kGraphicsSupportRefreshS seconds (an SDK installed meanwhile shows up then), never on every frame.
        if (!graphicsSupportPinned_ && (graphicsSupport_.is_null() || graphicsSupportStale_ ||
                                        time_ - graphicsSupportAt_ > kGraphicsSupportRefreshS)) {
            const Renderer* r = engine_->renderer();
            graphicsSupport_ = r ? r->supports_report() : Json::object();
            graphicsSupportAt_ = time_;
            graphicsSupportStale_ = false;
        }
        page.playing = play_state() != PlayState::Edit;
        page.frameGenReadout = engine_->profile_frame_generation();
        page.commandDoc = [this](const char* command, const char* key) {
            return command_field_doc(engine_->commands(), command, key);
        };
    }
    if (footer) {
        declare_graphics_footer(form, page);
        if (page.save) graphics_settings_save();
        if (page.revert) graphics_settings_reload();
    } else {
        declare_graphics_page(form, page);
    }
}

}  // namespace fa::editor
