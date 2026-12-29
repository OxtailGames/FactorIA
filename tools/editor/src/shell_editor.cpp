// The Editor's side of its frame (shell.h): the flags of the panels, what closing one undoes, the toolbar and the status
// line, and who gets each event of the window.

#include <imgui_internal.h>
#include <sokol_app.h>

#include <algorithm>
#include <cstdio>
#include <filesystem>
#include <utility>

#include "ai_editor.h"
#include "anim3d_view.h"
#include "anim_clips_panel.h"
#include "editor_internal.h"
#include "log_panel.h"
#include "log_views.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/platform/accessibility.h"
#include "fa/platform/appearance.h"
#include "fa/tooling/user_config.h"
#include "fa/toolui/drag.h"
#include "fa/toolui/widgets/basic.h"
#include "project_windows.h"
#include "ui_backend.h"

namespace fa::editor {

using toolui::operator""_k;
using toolui::literal_text;

std::array<bool*, kShellPanels> Editor::panel_flags() {
    return {&showViewport_, &showHierarchy_, &showInspector_, &showConsole_,   &showProject_,
            &showAi_,       &showFeedback_,  &showProfiler_,  &showAnimation_, &showImage_,
            &showVector_,   &showSound_,     &showMusic_,     &showModeler_,   &showParticle_,
            &showGraph_,    &showSettings_,  &showTimeline_,  &showDialogue_,  &showTable_,
            &showVoxel_,    &showLevel_,     &showReports_,   &showExport_,    &showDevices_};
}

// What a panel leaves behind when it is closed: a preview, a stroke, a sound. Also run on every frame it stays closed,
// since a job or a command may set one of these up afterwards; each does nothing when there is nothing to undo.
void Editor::panel_closed(std::size_t panel) {
    if (!engine_ || panel >= kShellPanels) return;
    const std::string_view id = shell_panels()[panel].id;
    if (id == "animation") {
        if (anim_.posed) anim_unpose();  // the entity goes back to its rest values
        if (animClips_) animClips_->release();
        if (anim3dView_) anim3dView_->release();
    } else if (id == "timeline") {
        const CutscenePreview& p = timeline_.preview;
        if (p.posed || p.active || p.playing || p.sound.running) timeline_close();
    } else if (id == "dialogue") {
        if (dialogue_.voice != 0) dialogue_play_voice("");  // closed: the preview's clip goes quiet
    } else if (id == "table") {
        if (table_.loading.valid() || table_.viewing.valid()) table_.reload = true;  // read again when it is opened
        table_.loading.cancel();
        table_.viewing.cancel();
        table_.panel->give_up();
    } else if (id == "particle") {
        if (particle_.model && particle_.model->field_previewing()) particle_.model->cancel_field_preview();
    } else if (id == "sound") {
        if (sound_.player && sound_.player->playing()) sound_.player->stop();
    } else if (id == "settings") {
        settings_panel_closed();
    } else if (id == "music") {
        if (music_.preview && music_.preview->playing()) music_.preview->stop();
    } else if (id == "voxel") {
        voxel_idle();  // a stroke never outlives the panel it was drawn in
    } else if (id == "level") {
        level_tool_cancel();  // a half drawn shape goes with the panel
    }
}

void Editor::build_shell() {
    std::filesystem::path userFolder;
    if (autotest_) {
        userFolder = fs::path_from_utf8(projectDir_) / ".factoria" / "autotest-user";  // never the user's own
    } else if (const std::string home = home_dir(); !home.empty()) {
        userFolder = fs::path_from_utf8(home) / ".factoria";
    }
    const std::filesystem::path file =
        userFolder.empty() ? std::filesystem::path() : toolui::layout_file(userFolder, fs::path_from_utf8(projectDir_));
    savedPrefs_.reset();  // the new store is written what the switches say
    shell_ = std::make_unique<Shell>(file, fs::path_from_utf8(oldIniPath_),
                                     [this](std::size_t panel) { panel_closed(panel); });
    const std::array<bool*, kShellPanels> flags = panel_flags();
    for (std::size_t i = 0; i < kShellPanels; ++i) *flags[i] = shell_->layout().contains(shell_panels()[i].id);
    shell_->sync(flags);
    // The text fields of the toolkit's copy and paste through the system's clipboard, as ImGui's do.
    shell_->ui().set_clipboard(&toolkit_clipboard());
    shell_->set_scene_canvas(sceneCanvas_);
    // The switches the layout file keeps.
    const Json& s = shell_->store().settings();
    std::vector<std::string> wrong;
    interface_ = read_interface_settings(s, wrong);
    read_person_interface(wrong);
    for (const std::string& line : wrong) FA_WARN("editor", "{}", line);
    apply_interface();
    keep_log_history();  // as the person's file says
    shell_->set_view_header([this] { declare_view_header(); });
    shell_->set_panel_body("hierarchy", [this] { declare_hierarchy_panel(); });
    shell_->set_panel_body("project", [this] { declare_files_panel(); });
    shell_->set_panel_body("inspector", [this] { declare_inspector_panel(); });
    shell_->set_panel_body("console", [this] { declare_log_panel(); });
    shell_->set_panel_body("profiler", [this] { declare_perf_panel(); }, true);
    shell_->set_panel_body("reports", [this] { declare_reports_panel(); }, true);
    shell_->set_panel_body("timeline", [this] { declare_timeline_panel(); });
    shell_->set_panel_body("table", [this] { declare_table_panel(); });
    shell_->set_panel_body("particle", [this] { declare_particle_panel(); });
    shell_->set_panel_body("dialogue", [this] { declare_dialogue_panel(); });
    shell_->set_panel_body("sound", [this] { declare_sound_panel(); });
    shell_->set_panel_body("music", [this] { declare_music_panel(); });
    shell_->set_panel_body("ai", [this] { declare_ai_panel(); });
    shell_->set_panel_body("image", [this] { declare_image_panel(); });
    shell_->set_panel_body("animation", [this] { declare_animation_panel(); }, true);
    shell_->set_panel_body("settings", [this] { declare_settings_panel(); }, true);
    shell_->set_panel_body("vector", [this] { declare_vector_panel(); });
    shell_->set_panel_body("graph", [this] { declare_graph_panel(); });
    shell_->set_panel_body("modeler", [this] { declare_modeler_panel(); });
    shell_->set_panel_body("voxel", [this] { declare_voxel_panel(); }, true);
    shell_->set_panel_body("level", [this] { declare_level_panel(); }, true);
    shell_->set_panel_body("feedback", [this] { declare_help_panel(); }, true);
    shell_->set_panel_body("export", [this] { declare_export_panel(); });
    shell_->set_panel_body("devices", [this] { declare_devices_panel(); });
    if (engine_) {
        projectWindows_ = std::make_unique<ProjectWindows>(*this);
        toolForms_ = std::make_unique<ToolForms>(*this);
    }
    quick_.emplace();
    if (s.contains("drawOnDemand") && s["drawOnDemand"].is_boolean()) drawOnDemand_ = s["drawOnDemand"].get<bool>();
    if (s.contains("playFullWindow") && s["playFullWindow"].is_boolean())
        playFullWindow_ = s["playFullWindow"].get<bool>();
    if (s.contains("aiInputHeight") && s["aiInputHeight"].is_number())
        aiInputH_ = float(std::clamp(s["aiInputHeight"].get<double>(), 0.0, 4096.0));
    if (s.contains("viewportView") && s["viewportView"].is_string())
        viewportView_ = debug_view_from_name(s["viewportView"].get<std::string>()).value_or(DebugView::None);
    if (s.contains("rewind") && s["rewind"].is_object()) {
        const Json& r = s["rewind"];
        if (r.contains("keep") && r["keep"].is_boolean()) timebarPrefs_.keep = r["keep"].get<bool>();
        if (r.contains("seconds") && r["seconds"].is_number())
            timebarPrefs_.seconds = std::clamp(r["seconds"].get<double>(), kTimebarMinSeconds, kTimebarMaxSeconds);
        if (r.contains("memoryMB") && r["memoryMB"].is_number())
            timebarPrefs_.memoryMB = std::clamp(r["memoryMB"].get<double>(), kTimebarMinMB, kTimebarMaxMB);
    }
}

std::filesystem::path Editor::person_settings_file() const {
    // The autotest never touches the user's files.
    if (autotest_)
        return projectDir_.empty()
                   ? std::filesystem::path()
                   : fs::path_from_utf8(projectDir_) / ".factoria" / "autotest-user" / kPersonSettingsFile;
    return fs::path_from_utf8(user_config_dir()) / kPersonSettingsFile;
}

void Editor::read_person_interface(std::vector<std::string>& warnings) {
    read_person_settings(person_settings_file(), interface_, warnings);
    savedPerson_ = interface_;
}

// Once a frame: what changed of the switches goes to the layout file, and the file is written a while after the last
// change of it (the store says when to come back).
void Editor::save_shell() {
    toolui::LayoutStore& store = shell_->store();
    const ShellPrefs now{.drawOnDemand = drawOnDemand_,
                         .playFullWindow = playFullWindow_,
                         .keepRewind = timebarPrefs_.keep,
                         .aiInputHeight = std::round(double(aiInputH_)),
                         .rewindSeconds = timebarPrefs_.seconds,
                         .rewindMB = timebarPrefs_.memoryMB,
                         .viewportView = int(viewportView_),
                         .buttonNames = interface_.buttonNames,
                         .reduceMotion = interface_.reduceMotion};
    if (savedPrefs_ != now) {  // the file's Json is made only when a switch changed
        savedPrefs_ = now;
        const Json iface = interface_settings_json(interface_);
        for (const char* key : {"buttonNames", "reduceMotion"}) store.set_setting(key, iface.at(key));
        store.set_setting("drawOnDemand", drawOnDemand_);
        store.set_setting("playFullWindow", playFullWindow_);
        store.set_setting("aiInputHeight", now.aiInputHeight);
        store.set_setting("viewportView", debug_view_name(viewportView_));
        store.set_setting("rewind", Json{{"keep", timebarPrefs_.keep},
                                         {"seconds", timebarPrefs_.seconds},
                                         {"memoryMB", timebarPrefs_.memoryMB}});
    }
    if (interface_.theme != savedPerson_.theme || interface_.scale != savedPerson_.scale ||
        interface_.logLines != savedPerson_.logLines || interface_.logMemoryMb != savedPerson_.logMemoryMb) {
        const InterfaceSettings was = savedPerson_;
        savedPerson_ = interface_;
        const std::filesystem::path file = person_settings_file();  // none: the autotest with no project
        if (const Result<void> wrote = file.empty() ? Result<void>() : write_person_settings(file, interface_, &was);
            !wrote.ok())
            notify("Cannot save the editor's settings: " + wrote.error().message, 1);
    }
    if (const std::optional<double> in = store.tick(time_)) wake_in(*in, "layout");
    if (const std::string error = store.take_error(); !error.empty()) FA_WARN("editor", "{}", error);
}

void Editor::drop_shell() {
    if (!shell_) return;
    projectWindows_.reset();  // their threads stop, and their panels go with the frame
    toolForms_.reset();
    save_shell();
    if (const Result<void> wrote = shell_->store().flush(); !wrote) FA_WARN("editor", "{}", wrote.error().message);
    shell_.reset();
    aiDock_.reset();  // its pictures and what it remembers go with the frame
    toolbar_ = {};
    viewItems_.clear();  // its words and actions are the dropped frame's
    viewItemsKey_ = 0;
    quick_.reset();
    quickPick_ = {};
    aiFocusInput_ = false;
    // The next project says its own switches; the theme, the scale and the log's history are the person's and stay.
    const InterfaceSettings was = interface_;
    interface_ = {};
    interface_.theme = was.theme;
    interface_.scale = was.scale;
    interface_.logLines = was.logLines;
    interface_.logMemoryMb = was.logMemoryMb;
}

void Editor::apply_interface() {
    if (!shell_) return;
    const bool dark = interface_.theme == ThemeChoice::Dark ||
                      (interface_.theme == ThemeChoice::System && app_system_dark_mode().value_or(true));
    shell_->set_theme(dark ? toolui::Theme::graphite() : toolui::Theme::light());
    toolui::Ui& ui = shell_->ui();
    ui.set_button_names(interface_.buttonNames);
    toolui::InputSettings input = ui.input_settings();
    input.reduceMotion = interface_.reduceMotion || system_accessibility().reduceMotion;
    ui.set_input_settings(input);
    wake_in(0.0, "panels");  // the frame is built again, at its new size
}

void Editor::open_panel(std::string_view id) {
    if (open_tool_section(id) || open_level_section(id)) return;  // a section of the Inspector, not a window
    const std::size_t i = shell_panel_index(id);
    if (i >= kShellPanels) {  // a window of the project
        if (shell_ && shell_->panels().find(id)) {
            shell_->layout().open(shell_->panels(), id);
            shell_->ui().invalidate();
            wake_in(0.0, "panels");
        }
        return;
    }
    *panel_flags()[i] = true;
    focus_window(shell_panels()[i].window);
    wake_in(0.0, "panels");  // a closed panel is opened by the next frame
}

std::size_t Editor::ai_note_signature() {
    std::size_t at = 0;
    const std::hash<std::string> hash;
    for (const auto& r : aiRuns_) {
        if (!r->active()) continue;
        const AiChat* chat = chat_.find(r->chatId);
        at = at * 1000003u + hash(r->chatId);
        at = at * 1000003u + (chat ? hash(chat->title) : 0u);
    }
    return at;
}

void Editor::take_screenshot() {
    if (!engine_) return;
    const std::string path = ".factoria/screenshots/editor_" + std::to_string(engine_->frame_index()) + ".png";
    std::string error;
    if (!engine_->screenshot(path, &error)) {
        notify("Screenshot failed: " + error, 2);
        return;
    }
    const std::string full = projectDir_ + "/" + path;
    notify_action(
        "Screenshot saved: " + path, std::string("Show in ") + file_manager_name(),
        [this, full] {
            if (const std::string why = reveal_in_file_manager(full); !why.empty()) notify(why, 1);
        },
        "toast:screenshot-reveal");
}

void Editor::declare_toolbar() {
    toolui::Ui& ui = shell_->ui();
    const bool editing = play_ == PlayState::Edit;
    const bool aiEditing = editing && ai_running();
    const float scale = dpi_ > 0 ? dpi_ : 1.0f;

    ToolbarModel model;
    model.title = barText_.title(projectName_, scenePath_, has_unsaved_scene());
    model.width = float(sapp_width()) / scale;
    model.height = float(sapp_height()) / scale;
    model.have = engine_ != nullptr;
    model.editing = editing;
    model.playing = play_ == PlayState::Playing;
    model.timebar = model.have && !editing;  // draw_timebar_window: still ImGui's, in the toolbar's middle
    model.mode = gizmoMode_;
    model.canPlay = !aiEditing;
    if (aiEditing) model.playReason = barText_.note(ai_note_signature(), [this] { return ai_editing_note(); });

    const ToolbarResult r = ::fa::editor::declare_toolbar(ui, model, toolbar_, shell_->panels(), shell_->layout());
    if (r.mode) {
        gizmo_end_drag(true);
        gizmoMode_ = *r.mode;
        wake_in(0.0, "panels");
    }
    if (r.exporting) open_export_window();
    if (r.play) play();
    if (r.pause) pause();
    if (r.stop) stop();
    if (r.resetLayout) resetLayout_ = true, wake_in(0.0, "panels");
    if (r.open == ProjectWindows::kNewKey && projectWindows_)
        projectWindows_->ask_new();
    else if (!r.open.empty())
        open_panel(r.open);
    if (const std::size_t i = shell_panel_index(r.close); i < kShellPanels) {
        *panel_flags()[i] = false;
        wake_in(0.0, "panels");
    } else if (!r.close.empty() && shell_->panels().find(r.close)) {
        shell_->layout().close(shell_->panels(), r.close);
        shell_->ui().invalidate();
        wake_in(0.0, "panels");
    }
}

void Editor::declare_status_bar() {
    toolui::Ui& ui = shell_->ui();
    toolui::NodeDesc row;
    row.kind = "status";
    row.layout.direction = toolui::Direction::Row;
    row.layout.height = 30.0f;
    row.layout.shrink = 0.0f;
    row.layout.gap = toolui::Space::X16;
    row.layout.paddingX = toolui::Space::X8;
    row.layout.align = toolui::Align::Center;
    ui.open("status", row);
    auto text = [&ui](const char* key, const toolui::Text& value, float shrink = 0.0f) {
        toolui::LabelProps props;
        props.text = value;
        props.dim = true;
        props.font = toolui::FontStep::Small;
        props.layout.shrink = shrink;
        toolui::label(ui, key, props);
    };
    auto room = [&ui](const char* key) {
        toolui::NodeDesc space;
        space.layout.grow = 1.0f;
        ui.open(key, space);
        ui.close();
    };
    // The field has the middle; in a narrow window what counts least makes way for it.
    const float wide = float(sapp_width()) / (dpi_ > 0 ? dpi_ : 1.0f);
    if (engine_) {
        scriptErrors_ = int(engine_->scripts().errors().size());  // read where they are: no command, no timer
        // While the game runs, the scene it is in (command_scene_path, without its copy).
        const std::string& shown =
            play_ != PlayState::Edit && !world().scene_path().empty() ? world().scene_path() : scenePath_;
        text("scene", barText_.scene(shown, scenePath_, has_unsaved_scene()), 1.0f);
        if (wide >= 760.0f) text("fps", barText_.fps(float(fps_)));
        if (wide >= 900.0f) text("entities", barText_.entities(world().entity_count()));
        toolui::ButtonProps errors;
        errors.name = barText_.errors(scriptErrors_);
        errors.tooltip = "editor.scriptTip"_k;
        errors.layout.height = 20.0f;
        if (toolui::button(ui, "errors", errors).clicked) {
            LogQuery query = log_panel().query();
            query.level = LogLevel::Error;
            log_panel().set_query(query);
            show_log();
        }
    }
    if (projectWindows_) projectWindows_->declare_actions_status();
    room("before");
    if (quick_) {
        toolui::Layout field;
        field.width = 440.0f;
        field.minWidth = 200.0f;
        quickPick_ = quick_->declare(ui, quick_host(), field);
    }
    room("after");
    if (engine_) {
        if (play_ != PlayState::Edit)
            text("mode", play_ == PlayState::Playing ? barText_.playing() : barText_.paused());
        if (Renderer* r = engine_->renderer(); r && r->target_width() > 0 && wide >= 900.0f) {
            text("view", barText_.view(int(r->target_width()), int(r->target_height()), vpScale_));
        }
        if (play_ == PlayState::Playing && wide >= 1200.0f) text("hint", barText_.report_hint(), 1.0f);
    }
    ui.close();
}

void Editor::declare_play_overlay() {
    toolui::Ui& ui = shell_->ui();
    const float scale = dpi_ > 0 ? dpi_ : 1.0f;
    toolui::NodeDesc bar;
    bar.kind = "playbar";
    bar.layout.direction = toolui::Direction::Row;
    bar.layout.gap = toolui::Space::X4;
    bar.layout.paddingX = bar.layout.paddingY = toolui::Space::X4;
    bar.layout.align = toolui::Align::Center;
    bar.decor.skin = toolui::Skin::Popup;
    toolui::Overlay where;
    where.rect = Rect{float(sapp_width()) * 0.5f, 8.0f * scale, 0.0f, 0.0f};
    where.align = toolui::Align::Center;
    bar.overlay = where;
    ui.open("playbar", bar);

    // A button pressed here hands the keyboard back to the game: Space must not press it again.
    bool used = false;
    toolui::ButtonProps run;
    if (play_ == PlayState::Playing) {
        run.name = "editor.pause"_k;
        run.icon = toolui::Icon::Pause;
        run.tooltip = "editor.pauseTip"_k;
        if (toolui::button(ui, "pause", run).clicked) {
            pause();
            used = true;
        }
    } else {
        run.name = "editor.play"_k;
        run.icon = toolui::Icon::Play;
        run.tooltip = "editor.playTip"_k;
        run.style = toolui::ButtonStyle::Primary;
        if (toolui::button(ui, "play", run).clicked) {
            play();
            used = true;
        }
    }
    toolui::ButtonProps end;
    end.name = "editor.stop"_k;
    end.icon = toolui::Icon::Stop;
    end.tooltip = "editor.stopTip"_k;
    if (toolui::button(ui, "stop", end).clicked) stop();
    // The Console is out of sight: say that there is something in it.
    scriptErrors_ = engine_ ? int(engine_->scripts().errors().size()) : 0;
    if (scriptErrors_ > 0) {
        toolui::LabelProps errors;
        errors.text = barText_.errors(scriptErrors_);
        errors.dim = true;
        errors.font = toolui::FontStep::Small;
        toolui::label(ui, "errors", errors);
    }
    ui.close();
    if (used) ui.set_focus(Shell::kStage);
}

void Editor::draw_timebar_window() {
    if (play_ == PlayState::Edit) return;
    ImVec2 pos, size;
    if (shell_->stage()) {
        // In the whole window the past is offered while the game is paused, under Pause and Stop.
        if (play_ != PlayState::Paused) return;
        const toolui::Node* bar = shell_->ui().find("editor/playbar");
        if (!bar) return;
        const float window = float(sapp_width()) / dpi_;
        size = ImVec2(std::clamp(window - 24.0f, 1.0f, 760.0f), ImGui::GetFrameHeight() + 8.0f);
        pos = ImVec2(std::floor((window - size.x) * 0.5f), std::floor((bar->rect.y + bar->rect.h) / dpi_ + 6.0f));
    } else {
        const toolui::Node* area = shell_->ui().find("editor/toolbar/timebar");
        if (!area || area->rect.w < 1.0f) return;
        pos = ImVec2(area->rect.x / dpi_, area->rect.y / dpi_);
        size = ImVec2(area->rect.w / dpi_, area->rect.h / dpi_);
    }
    ImGui::SetNextWindowPos(pos);
    ImGui::SetNextWindowSize(size);
    ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, ImVec2(4, 2));
    ImGui::PushStyleVar(ImGuiStyleVar_WindowBorderSize, 0.0f);
    ImGui::PushStyleVar(ImGuiStyleVar_WindowMinSize, ImVec2(1, 1));
    // Over the scene it is another window: one made to stay behind would be behind the scene.
    const ImGuiWindowFlags over =
        shell_->stage() ? 0 : ImGuiWindowFlags_NoBackground | ImGuiWindowFlags_NoBringToFrontOnFocus;
    ImGui::Begin(shell_->stage() ? "##timebarOver" : "##timebar", nullptr,
                 ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_NoDocking | ImGuiWindowFlags_NoMove |
                     ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_NoScrollbar |
                     ImGuiWindowFlags_NoFocusOnAppearing | over);  // the keyboard stays with the game
    timebarRestW_ = 0.0f;
    draw_timebar();
    ImGui::End();
    ImGui::PopStyleVar(3);
}

void Editor::at_track_node(const std::string& name, const std::string& nodeId) {
    if (!at_recording() || !shell_) return;
    agent_record_node(name, nodeId);
    const toolui::Node* node = shell_->ui().find(nodeId);
    if (!node) return;
    const float x = node->rect.x + node->rect.w * 0.5f, y = node->rect.y + node->rect.h * 0.5f;
    atWidgets_[name] = Vec2{x / dpi_, y / dpi_};
    atWidgetFrame_[name] = uiFrame_;
    atWidgetEnabled_[name] = node->enabled;
    atWidgetShown_[name] = node->shown && x >= node->clip.x && y >= node->clip.y && x < node->clip.x + node->clip.w &&
                           y < node->clip.y + node->clip.h;
    // The script waits for it (at_widget), or an agent asked: scroll what is around it until it can be seen.
    if (!atWidgetShown_[name] && (name == atScrollTo_ || agent_wants_scroll(name))) {
        toolui::NodeIndex clipped = toolui::kNoNode;
        if (shell_->ui().scroll_into_view(nodeId, &clipped) && clipped == toolui::kNoNode) shell_->ui().invalidate();
    }
}

void Editor::at_track_rect(const std::string& name, const Rect& px, const std::string& nodeId) {
    if (!at_recording() || !shell_) return;
    const toolui::Node* node = shell_->ui().find(nodeId);
    if (!node) return;
    const float x = px.x + px.w * 0.5f, y = px.y + px.h * 0.5f;
    const bool shown = node->shown && x >= node->clip.x && y >= node->clip.y && x < node->clip.x + node->clip.w &&
                       y < node->clip.y + node->clip.h;
    atWidgets_[name] = Vec2{x / dpi_, y / dpi_};
    atWidgetFrame_[name] = uiFrame_;
    atWidgetEnabled_[name] = node->enabled;
    atWidgetShown_[name] = shown;
    agent_record(name, Vec2{px.x / dpi_, px.y / dpi_}, Vec2{(px.x + px.w) / dpi_, (px.y + px.h) / dpi_}, node->enabled,
                 shown);
    if (!shown && (name == atScrollTo_ || agent_wants_scroll(name))) {
        toolui::NodeIndex clipped = toolui::kNoNode;
        if (shell_->ui().scroll_into_view(nodeId, &clipped) && clipped == toolui::kNoNode) shell_->ui().invalidate();
    }
}

// ---- Events ----------------------------------------------------------------------------------------------------------

namespace {

void append_utf8(std::string& out, char32_t c) {
    if (c < 0x80) {
        out += char(c);
    } else if (c < 0x800) {
        out += char(0xC0 | (c >> 6));
        out += char(0x80 | (c & 0x3F));
    } else if (c < 0x10000) {
        out += char(0xE0 | (c >> 12));
        out += char(0x80 | ((c >> 6) & 0x3F));
        out += char(0x80 | (c & 0x3F));
    } else {
        out += char(0xF0 | ((c >> 18) & 0x07));
        out += char(0x80 | ((c >> 12) & 0x3F));
        out += char(0x80 | ((c >> 6) & 0x3F));
        out += char(0x80 | (c & 0x3F));
    }
}

}  // namespace

std::optional<toolui::InputEvent> to_toolkit(const sapp_event& e, double time) {
    using toolui::InputEvent;
    const std::uint8_t mods = std::uint8_t(e.modifiers & 0xF);  // shift, ctrl, alt, super: the same bits
    const toolui::PointerButton button = e.mouse_button == SAPP_MOUSEBUTTON_RIGHT    ? toolui::PointerButton::Secondary
                                         : e.mouse_button == SAPP_MOUSEBUTTON_MIDDLE ? toolui::PointerButton::Middle
                                                                                     : toolui::PointerButton::Primary;
    switch (e.type) {
        case SAPP_EVENTTYPE_MOUSE_MOVE: return InputEvent::move(e.mouse_x, e.mouse_y, time, mods);
        case SAPP_EVENTTYPE_MOUSE_DOWN: return InputEvent::down(e.mouse_x, e.mouse_y, time, button, mods);
        case SAPP_EVENTTYPE_MOUSE_UP: return InputEvent::up(e.mouse_x, e.mouse_y, time, button, mods);
        case SAPP_EVENTTYPE_MOUSE_LEAVE: return InputEvent::leave(time);
        case SAPP_EVENTTYPE_TOUCHES_CANCELLED: return InputEvent::cancel(time);
        case SAPP_EVENTTYPE_MOUSE_SCROLL:
            return InputEvent::wheel(e.mouse_x, e.mouse_y, -e.scroll_x, -e.scroll_y, false, time, mods);
        case SAPP_EVENTTYPE_KEY_DOWN:
        case SAPP_EVENTTYPE_KEY_UP: {
            // The engine has no name for the menu key: games do not read it.
            const auto key = e.key_code == SAPP_KEYCODE_MENU
                                 ? std::optional<toolui::UiKey>(toolui::UiKey::Menu)
                                 : toolui::ui_key_from_name(key_name(engine_key(int(e.key_code))));
            if (!key) return std::nullopt;
            return e.type == SAPP_EVENTTYPE_KEY_DOWN ? InputEvent::key_down(*key, mods, time, e.key_repeat)
                                                     : InputEvent::key_up(*key, mods, time);
        }
        case SAPP_EVENTTYPE_CHAR: {
            if (e.char_code < 32 || e.char_code == 127) return std::nullopt;
            std::string text;
            append_utf8(text, char32_t(e.char_code));
            return InputEvent::typed(std::move(text), time);
        }
        case SAPP_EVENTTYPE_FOCUSED: return InputEvent::window_focus(true, time);
        case SAPP_EVENTTYPE_UNFOCUSED: return InputEvent::window_focus(false, time);
        default: return std::nullopt;
    }
}

std::optional<toolui::InputEvent> to_scene_tools(const sapp_event& e, double time) {
    if (auto event = to_toolkit(e, time)) return event;
    if (e.type != SAPP_EVENTTYPE_KEY_DOWN && e.type != SAPP_EVENTTYPE_KEY_UP) return std::nullopt;
    return toolui::InputEvent::key_down(toolui::UiKey::None, std::uint8_t(e.modifiers & 0xF), time);
}

void Editor::note_panel_field() {
    const ImGuiContext& g = *ImGui::GetCurrentContext();
    const bool inField = ImGui::GetIO().WantTextInput && g.ActiveId != 0;
    panelField_ = inField ? g.ActiveId : 0;
    panelFieldNumber_ = inField && g.TempInputId == g.ActiveId;
}

void Editor::return_panel_field() {
    if (panelField_ == 0) return;
    ImGui::ActivateItemByID(panelField_);
    // The caret and the selection as they were, not the whole text selected.
    ImGui::GetCurrentContext()->NavNextActivateFlags =
        ImGuiActivateFlags_TryToPreserveState |
        (panelFieldNumber_ ? ImGuiActivateFlags_PreferInput : ImGuiActivateFlags_None);
    panelField_ = 0;
    panelFieldReturning_ = 2;  // the frame that draws it, and the one in which ImGui says text is wanted
    wake_in(0.0, "panels");
}

// The toolkit's drag as ImGui's own, so that the panels still drawn with ImGui take a file from the Project panel
// without knowing where it comes from. The router sends ImGui the pointer and the button meanwhile
// (FrameRouter::carrying). All of it goes with the last of those panels (M165.8).
void Editor::carry_panel_drag() {
    if (const toolui::DragData* data = shell_->ui().drag_data())
        if (auto payload = toolui::panel_payload(*data)) panelDrag_ = std::move(*payload);
    if (!panelDrag_) return;
    if (!ImGui::IsMouseDown(ImGuiMouseButton_Left)) {
        if (shell_->router().carrying())
            wake_in(0.0, "panels");  // ImGui has not read the press yet
        else
            panelDrag_.reset();
        return;
    }
    if (ImGui::BeginDragDropSource(ImGuiDragDropFlags_SourceExtern | ImGuiDragDropFlags_SourceNoPreviewTooltip)) {
        ImGui::SetDragDropPayload(panelDrag_->type.c_str(), panelDrag_->bytes.data(), panelDrag_->bytes.size());
        ImGui::EndDragDropSource();
    }
}

bool Editor::route_event(const sapp_event& e) {
    if (!shell_) {
        ui::handle_event(&e);
        return true;
    }
    // Ctrl/Cmd+V comes from sokol_app as the key and then as CLIPBOARD_PASTED: a text box of the toolkit pastes on the
    // key, ImGui's side on the second one.
    const std::optional<toolui::InputEvent> event = to_toolkit(e, clock_now());
    if (!event) {
        ui::handle_event(&e);  // pasted text, dropped files, a resize: ImGui's side as before
        // Shift, Ctrl, Alt or Cmd on its own: a tool of the scene follows it with the pointer still.
        if (const auto held = to_scene_tools(e, clock_now())) sceneInput_.push(*held, dpi_);
        return true;
    }
    // Cmd/Ctrl+K: the field at the bottom, from wherever the keyboard is. Escape there gives it back.
    if (e.type == SAPP_EVENTTYPE_KEY_DOWN && quick_ && !full_play()) {
        const auto mods =
            e.modifiers & (SAPP_MODIFIER_SHIFT | SAPP_MODIFIER_CTRL | SAPP_MODIFIER_ALT | SAPP_MODIFIER_SUPER);
        if (e.key_code == SAPP_KEYCODE_K && mods == (menu::kApple ? SAPP_MODIFIER_SUPER : SAPP_MODIFIER_CTRL) &&
            !ImGui::IsPopupOpen(nullptr, ImGuiPopupFlags_AnyPopup)) {
            if (!quick_->focused(shell_->ui())) note_panel_field();
            ImGui::ClearActiveID();
            quick_->focus();
            wake_in(0.0, "ask");
            return false;
        }
        if (e.key_code == SAPP_KEYCODE_ESCAPE && mods == 0 && quick_->focused(shell_->ui())) {
            quick_->escape(shell_->ui());
            return_panel_field();
            wake_in(0.0, "ask");
            return false;
        }
    }
    PanelSide side;
    side.popupOpen = ImGui::IsPopupOpen(nullptr, ImGuiPopupFlags_AnyPopup);
    side.textActive = ImGui::GetIO().WantTextInput || panelFieldReturning_ > 0;
    const bool chorded = (e.modifiers & (SAPP_MODIFIER_CTRL | SAPP_MODIFIER_ALT | SAPP_MODIFIER_SUPER)) != 0;
    if (e.type == SAPP_EVENTTYPE_KEY_DOWN && vpHovered_ && !chorded) {
        const auto drawn = [this](std::uint64_t frame) { return frame != 0 && frame + 1 >= uiFrame_; };
        side.toolDelete = drawn(spline_.pickedFrame) || drawn(softTool_.pickedFrame);
        side.toolBackspace =
            side.toolDelete || (level_.gesture.active && level_.gesture.mode == LevelToolMode::Polygon);
    }
    if (e.type == SAPP_EVENTTYPE_MOUSE_MOVE || e.type == SAPP_EVENTTYPE_MOUSE_DOWN ||
        e.type == SAPP_EVENTTYPE_MOUSE_SCROLL) {
        ImGuiWindow *hovered = nullptr, *under = nullptr;
        ImGui::FindHoveredWindowEx(ImVec2(e.mouse_x / dpi_, e.mouse_y / dpi_), false, &hovered, &under);
        if (hovered) {
            const char* root = hovered->RootWindow->Name;
            side.over = shell_window_index(root) >= kShellPanels && std::string_view(root) != "##timebar";
        }
    }
    const bool inField = quick_ && quick_->focused(shell_->ui());
    const Routed to = shell_->router().route(shell_->ui(), *event, side);
    // ImGui and the tools of the scene are told the same things.
    const auto to_panels = [this](const sapp_event& s) {
        ui::handle_event(&s);
        if (const auto t = to_scene_tools(s, clock_now())) sceneInput_.push(*t, dpi_);
    };
    // A click in the field at the bottom takes the keyboard from a panel's text field as Ctrl+K does.
    // Tab can bring the keyboard to it as well: a panel's field of an earlier visit is not the one to go back to.
    const bool tab = e.type == SAPP_EVENTTYPE_KEY_DOWN && e.key_code == SAPP_KEYCODE_TAB;
    if ((e.type == SAPP_EVENTTYPE_MOUSE_DOWN || tab) && !to.toPanels && !inField) note_panel_field();
    if (to.dropPanelFocus) ImGui::ClearActiveID();
    if (to.pressPanels || to.releasePanels) {
        if (to.releasePanels) ImGui::ClearDragDrop();
        sapp_event button = e;
        button.type = to.pressPanels ? SAPP_EVENTTYPE_MOUSE_DOWN : SAPP_EVENTTYPE_MOUSE_UP;
        button.mouse_button = SAPP_MOUSEBUTTON_LEFT;
        button.mouse_x = button.mouse_y = -1.0e7f;
        to_panels(button);
    }
    if (to.leavePanels) {
        sapp_event away = e;
        away.mouse_x = away.mouse_y = -1.0e7f;
        to_panels(away);
    } else if (to.toPanels) {
        to_panels(e);
    }
    return to.toPanels;
}

void Editor::show_log() {
    console_views().view = ConsoleView::Log;
    showConsole_ = true;
    focus_window("Console");
    wake_in(0.0, "panels");  // a closed Console is opened by the next frame
}

}  // namespace fa::editor
