// The editor's side of the Export panel (export_panel.h): what it is shown, what its buttons do, and the export's report
// when it ends, whether the panel is open or not.
#include <filesystem>
#include <system_error>

#include "editor_internal.h"
#include "fa/platform/clipboard.h"
#include "settings_dock.h"

namespace fa::editor {

void Editor::open_export_window() {
    export_.invalidate();   // check every platform again: a player may have been built meanwhile
    forget_script_check();  // and the scripts: they may have been edited outside the editor
    showExport_ = true;
    open_panel("export");
    wake_in(0.0, "panels");
}

void Editor::reset_export_state() {
    export_.reset();
    showExport_ = false;
}

void Editor::poll_export() {
    std::optional<ExportOutcome> done = export_.take_finished();
    if (!done) return;
    notify(toolui::literal_text(export_summary(*done)), done->ok ? (done->report.warnings.empty() ? 0 : 1) : 2);
    exportPanel_.show_report();
    if (shell_) shell_->ui().invalidate();
}

void Editor::declare_export_panel() {
    if (const std::uint64_t revision = files_revision(); revision != exportSeen_) {
        exportSeen_ = revision;
        export_.invalidate();  // a save, or a change outside the editor
    }
    if (engine_) export_.refresh(projectDir_, time_);
    ExportViewState view;
    view.model = &export_;
    view.hasProject = engine_ != nullptr;
    view.canSaveScene = play_ == PlayState::Edit;
    view.sceneUnsaved = engine_ && has_unsaved_scene();
    view.settingsUnsaved = platformSettings_.loaded() && platformSettings_.dirty();
    view.setupBusy = setupJob_.running();
    view.projectName = projectName_;
    if (engine_) view.parent = export_parent_dir(projectDir_, export_.settings);
    view.fileManager = file_manager_name();
    view.setupActions = [this](const std::string& platform, const ExportStatus& row) {
        return setupStatus_.has() ? setup_actions_for_row(platform, row, setupStatus_.status())
                                  : std::vector<SetupAction>{};
    };
    exportPanel_.declare(shell_->ui(), view);
}

// After the frame: what the panel asked for (a dialog opens outside the build), a finished look, and its widgets by name
// for the autotest and agents.
void Editor::update_export_panel() {
    if (!shell_) return;
    run_export_act();
    if (export_.poll()) shell_->ui().invalidate();
    if (!shell_->shown("export")) return;
    exportPanel_.after_layout(shell_->ui());
    if (!at_recording() || shell_->stage()) return;
    for (const auto& [name, node] : exportPanel_.nodes())
        if (shell_->ui().find(node)) at_track_node(name, node);
}

void Editor::run_export_act() {
    const ExportAct act = exportPanel_.take_act();
    if (act == ExportAct::None || !engine_) return;
    (void)finish_aside_writes();  // an export packs what was typed
    const std::string arg = exportPanel_.arg();
    auto shown = [this](const std::string& why) {
        if (!why.empty()) notify(toolui::literal_text(why), 1);
    };
    switch (act) {
        case ExportAct::None: break;
        case ExportAct::PlatformSettings: open_platform_settings(SettingsTab::General); break;
        case ExportAct::Settings:
            if (const std::optional<SettingsTab> tab = settings_tab_for_platform(arg)) open_platform_settings(*tab);
            break;
        case ExportAct::Setting:
            open_settings("");
            settings_dock().window.go_to(arg);
            break;
        case ExportAct::SaveScene: save_scene_now(); break;
        case ExportAct::ChooseFolder: {
            const std::string parent = export_parent_dir(projectDir_, export_.settings);
            const std::string picked =
                pick_folder("Export the game into", export_.found.folderExists ? parent : projectDir_);
            if (!picked.empty()) {
                export_.settings.outDir = picked;
                export_.invalidate();
            }
            break;
        }
        case ExportAct::ShowFolder:
            shown(open_in_file_manager(export_parent_dir(projectDir_, export_.settings)));
            break;
        case ExportAct::Export:
            if (export_.start(projectDir_, arg)) {
                exportPanel_.show_report();
                const ExportStatus* row = export_.row(arg);
                FA_INFO("editor", "exporting for {} into {}", arg, row ? row->plan.outputDir : std::string());
            }
            break;
        case ExportAct::PlayOnPhone: open_phone_window(); break;
        case ExportAct::ChoosePlayer: {
            const ExportTarget* target = find_export_target(arg);
            const std::string picked = pick_file(
                std::string("factoria_player built for ") + (target ? target->label : arg.c_str()), home_dir(),
                "factoria_player", arg == "windows" ? std::vector<std::string>{"exe"} : std::vector<std::string>{});
            if (!picked.empty()) {
                export_.settings.players[arg] = picked;
                export_.invalidate();
            }
            break;
        }
        case ExportAct::Format: {
            const std::size_t colon = arg.find(':');
            if (arg.substr(0, colon) == "windows")
                set_windows_format(arg.substr(colon + 1));
            else
                set_android_format(arg.substr(colon + 1));
            break;
        }
        case ExportAct::Setup:
            if (exportPanel_.setup()) request_setup(*exportPanel_.setup());
            break;
        case ExportAct::Cancel: export_.job.cancel(); break;
        case ExportAct::RevealArtifact:
            if (export_.last) shown(reveal_in_file_manager(export_.last->report.artifact));
            break;
        case ExportAct::OpenOutput:
            if (export_.last) shown(open_in_file_manager(export_.last->report.outputDir));
            break;
        case ExportAct::Copy: shell_->ui().clipboard().set(arg); break;
    }
    shell_->ui().invalidate();
}

}  // namespace fa::editor
