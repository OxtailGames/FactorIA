// The editor's side of the Settings window (settings_window.h): what each page is declared with, what its buttons do,
// and the keyboard shortcuts and menu entries that open it at a page.
#include <algorithm>
#include <memory>

#include "editor_internal.h"
#include "editor_strings.h"
#include "reports_panel.h"
#include "fa/render/renderer.h"
#include "settings_dock.h"
#include "settings_graphics_page.h"
#include "settings_interface_page.h"
#include "ui_backend.h"
#include "shell.h"

namespace fa::editor {

using toolui::operator""_k;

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
    window.set_page("setup", [this](SettingsForm& form) { settings_setup_page(form); });
    window.set_page("trust", [this](SettingsForm& form) { settings_trust_page(form); });
    window.set_page("editorfiles", [this](SettingsForm& form) { settings_editor_files_page(form); });
    window.set_page(
        "roles", [this](SettingsForm& form) { settings_roles_page(form, false); },
        [this](SettingsForm& form) { settings_roles_page(form, true); });
    window.set_page(
        "assets", [this](SettingsForm& form) { settings_assets_page(form, false); },
        [this](SettingsForm& form) { settings_assets_page(form, true); });
    window.set_page(
        "extensions", [this](SettingsForm& form) { settings_extensions_page(form, false); },
        [this](SettingsForm& form) { settings_extensions_page(form, true); });
    window.set_page(
        "savers", [this](SettingsForm& form) { settings_savers_page(form, false); },
        [this](SettingsForm& form) { settings_savers_page(form, true); });
    window.set_page("agents", [this](SettingsForm& form) { settings_agents_page(form); });
    window.set_page("memory", [this](SettingsForm& form) { settings_memory_page(form); });
    window.set_page("feedback", [this](SettingsForm& form) { settings_share_page(form); });
    window.set_page(
        "tools", [this](SettingsForm& form) { settings_tools_page(form, false); },
        [this](SettingsForm& form) { settings_tools_page(form, true); });
    for (const char* id : {"general", "windows", "macos", "linux", "android", "ios"})
        window.set_page(
            id, [this, id](SettingsForm& form) { settings_platform_page(form, id, false); },
            [this, id](SettingsForm& form) { settings_platform_page(form, id, true); });
    settings_->icons.set_limits(import_limits());
    settings_->icons.set_textures(
        [](const Image& picture, std::uint32_t& image, std::uint32_t& view) {
            return ui::make_texture(picture.width, picture.height, picture.rgba.data(), image, view);
        },
        [this](std::uint32_t image, std::uint32_t view) { retiredTextures_.push_back({uiFrame_, image, view}); });
    return *settings_;
}

void Editor::declare_settings_panel() {
    SettingsDock& d = settings_dock();
    if (d.project != projectDir_) {
        d.project = projectDir_;
        d.window.forget();
        d.agents = {};
    }
    d.wasOpen = true;
    d.window.set_project(engine_ != nullptr);
    d.window.set_hidden("interface.language", !language_chosen_here());
    d.platformWasSeen = !d.platformPage.empty();
    d.platformPage.clear();
    d.window.declare(shell_->ui());
}

// After the frame: what the window scrolls to, and its widgets by name for the autotest and agents.
void Editor::update_settings_panel() {
    run_platform_acts();
    if (shell_ && settings_) {
        poll_ai_economizer();
        if (AiSettingsDraft::ExtensionsDraft& x = aiSettings_.ext; x.browse) {
            x.browse = false;
            const std::string picked = pick_folder(x.addKind == 1 ? "Skill folder" : "Plugin folder",
                                                   x.addPath.empty() ? home_dir() : x.addPath);
            if (!picked.empty()) x.addPath = picked;
            shell_->ui().invalidate();
        }
    }
    if (!shell_ || !settings_ || !shell_->shown("settings")) return;
    settings_->window.after_layout(shell_->ui());
    graphics_page_ahead();
    if (settings_->window.page() == "extensions") look_at_ai_extensions();
    if (settings_->window.page() == "graphics" && !projectDir_.empty() && graphicsDir_ == projectDir_ &&
        files_due(graphicsPolled_, graphicsSeen_, 0.5))
        graphics_settings_check_disk();
    if (settings_->window.page() == "feedback" && files_due(share_.settingsPolled, share_.settingsSeen, 1.0) &&
        share_refresh_status())
        shell_->ui().invalidate();
    // memory.json is in a folder the engine's watcher skips: only the page's own timer sees another program's change.
    if (settings_->window.page() == "memory" && aiMemory_ && aiMemory_->project_dir() == projectDir_ && in_view()) {
        const FilesDue look = files_look(time_ - memoryPolled_, false, false, 1.0);
        if (look.wakeIn >= 0.0) wake_in(look.wakeIn, "memory");
        if (look.due) {
            memoryPolled_ = time_;
            if (!aiMemory_->tidy_running() && aiMemory_->changed_on_disk()) {
                aiMemory_->refresh_aside();
                shell_->ui().invalidate();
            }
        }
    }
    if (setupScrollToReport_ && settings_->window.page() == "setup") {
        for (const auto& [name, node] : settings_->window.nodes()) {
            if (name != "setup:report" || !shell_->ui().find(node)) continue;
            setupScrollToReport_ = false;
            if (shell_->ui().scroll_into_view(node)) shell_->ui().invalidate();
            break;
        }
    }
    if (!at_recording() || shell_->stage()) return;
    for (const auto& [name, node] : settings_->window.nodes())
        if (shell_->ui().find(node)) at_track_node(name, node);
}

void Editor::release_painter_pictures() {
    *sceneCanvas_ = toolui::Canvas{};  // what is over the scene names textures and fonts of the painter
    worldLayer_.clear();               // and the closed project's colliders
    if (settings_) settings_->icons.clear();
    worldMap_ = WorldMapUi{};  // the tiles of its map; its jobs join their threads
    files_.reset();
    if (reports_) reports_->release_pictures();
    toolSections_
        .reset();  // the dress-up's thumbnails, the brushes' pictures; the next frame of the editor makes others
    free_retired_textures(true);
}

void Editor::open_settings(std::string_view page) {
    settings_dock().window.show(page);
    welcomeHelp_ = false;  // of the start screen: Settings is in front
    open_panel("settings");
    wake_in(0.0, "panels");
}

// One language alone leaves nothing to choose. The autotest chooses among all, and so does who wrote another in the file.
bool Editor::language_chosen_here() const {
    if (autotest_ || !language_offered(shell_->strings().language())) return true;
    const std::vector<std::string>& there = shell_->strings().languages();
    return std::count_if(there.begin(), there.end(), [](const std::string& each) { return language_offered(each); }) >
           1;
}

void Editor::settings_interface_page(SettingsForm& form) {
    view_camera_read_settings();
    InterfacePage page{interface_, viewCam_.trackpad};
    page.project = engine_ != nullptr;
    page.settings.drawOnDemand = drawOnDemand_;
    page.settings.playFullWindow = playFullWindow_;
    const toolui::Strings& strings = shell_->strings();
    page.chooseLanguage = language_chosen_here();
    for (const std::string& code : strings.languages())
        if (code != "pseudo") page.languages.emplace_back(code, strings.language_name(code));
    page.systemLanguage = strings.language_name(autotestLanguage_.empty() ? system_language(strings, systemLanguages_)
                                                                          : autotestLanguage_);
#ifdef NDEBUG
    page.pseudo = strings.language() == "pseudo";
#else
    page.pseudo = true;  // a developer's build
#endif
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

void Editor::graphics_settings_check_disk() {
    const auto s = read_graphics_settings(projectDir_);
    // A file that cannot be read (half written) is looked at again next time.
    if (!s.ok() || (*s == graphicsSaved_ && graphicsLoadError_.empty())) return;
    if (graphicsWork_ == graphicsSaved_) {
        graphics_settings_reload();
    } else {
        graphicsMessage_ =
            "factoria.json changed on disk: Save would put these values on top of it, Revert takes the file's.";
    }
    if (shell_) shell_->ui().invalidate();
    wake_in(0.0, "panels");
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
    notify("editor.settings.say.graphicsSettingsSaved"_k, 0);
    return true;
}

bool Editor::graphics_support_unread() const {
    return !graphicsSupportPinned_ && (graphicsSupport_.is_null() || graphicsSupportStale_);
}

void Editor::graphics_support_read() {
    const Renderer* r = engine_->renderer();
    graphicsSupport_ = r ? r->supports_report() : Json::object();
    graphicsSupportAt_ = time_;
    graphicsSupportStale_ = false;
}

// What the Graphics page reads, a frame after its turn comes rather than in the frame of a press: its file and the
// renderer's table while another page is up, so that its first frame only draws, and the table again every
// kGraphicsSupportRefreshS seconds while it is up.
void Editor::graphics_page_ahead() {
    if (!engine_ || projectDir_.empty()) return;
    const bool up = settings_->window.page() == "graphics";
    const bool old = !graphicsSupportPinned_ && time_ - graphicsSupportAt_ > kGraphicsSupportRefreshS;
    const bool wanted = up ? old : graphicsDir_ != projectDir_ || graphics_support_unread();
    if (!wanted || !graphicsAhead_) {
        graphicsAhead_ = wanted;
        if (wanted) wake_in(0.0, "panels");
        return;
    }
    graphicsAhead_ = false;
    if (graphicsDir_ != projectDir_) graphics_settings_reload();
    if (up || graphics_support_unread()) graphics_support_read();
    if (up) shell_->ui().invalidate();
}

void Editor::settings_graphics_page(SettingsForm& form, bool footer) {
    const bool open = !projectDir_.empty() && engine_;
    if (open && graphicsDir_ != projectDir_) graphics_settings_reload();
    GraphicsPage page{graphicsWork_,      graphicsSaved_,   graphicsSupport_,
                      graphicsLoadError_, graphicsMessage_, graphicsLines_};
    page.project = open;
    if (open && !footer) {
        // The renderer's own table (what render.supports answers), not a command call: nothing is logged. A vendor probe
        // behind it may touch the disk, so it is asked before the page is opened (graphics_page_ahead), on Revert and
        // at most every kGraphicsSupportRefreshS seconds (an SDK installed meanwhile shows up then), never on every
        // frame.
        if (graphics_support_unread()) graphics_support_read();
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
