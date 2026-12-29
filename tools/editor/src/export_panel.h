// The Export panel on the tools' toolkit (docs/editor/EDITOR_WORKFLOW.md, "Exporting"): the output folder, one part per
// platform with what an export there would do or why it cannot run (and the way to the setting that says so), and the
// report of the last export. The state is export_model.h; what needs the editor (dialogs, other windows, the clipboard)
// comes back as the one act of a build.
#pragma once

#include <cstdint>
#include <functional>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "export_model.h"
#include "fa/toolui/tree.h"
#include "setup_job.h"

namespace fa::editor {

Json export_panel_strings();  // the texts of the panel (export_strings.cpp)

enum class ExportAct : std::uint8_t {
    None,
    PlatformSettings,  // the General page
    SaveScene,
    ChooseFolder,
    ShowFolder,      // the output folder of the exports, in the file manager
    Export,          // `arg`: the platform
    Settings,        // `arg`: the platform whose page to open
    Setting,         // `arg`: the row of the Settings window a problem names
    PlayOnPhone,
    ChoosePlayer,    // `arg`: the platform
    Format,          // `arg`: "<platform>:<format>", saved in factoria.json
    Setup,           // `setup`
    Cancel,
    RevealArtifact,  // the built file of the last export
    OpenOutput,      // the folder of the last export
    Copy,            // `arg`: the text
};

// What the editor knows that the model does not.
struct ExportViewState {
    ExportModel* model = nullptr;
    bool hasProject = false;
    bool canSaveScene = true;      // the game is not running
    bool sceneUnsaved = false;
    bool settingsUnsaved = false;  // the Settings window holds changes to the platform settings
    bool setupBusy = false;
    std::string projectName;
    std::string parent;  // the folder the exports go into
    std::string fileManager;
    std::function<std::vector<SetupAction>(const std::string& platform, const ExportStatus&)> setupActions;
};

// The row of the Settings window that edits what `text` (an error or a warning of an export) names with
// "factoria.json#/...", "" when it names none.
std::string export_problem_row(const std::string& text);
// "850 ms", "12.3 s", "4m 05s".
std::string export_time_text(double seconds);

class ExportPanel {
public:
    void declare(toolui::Ui& ui, const ExportViewState& view);
    // After the frame: what the report and the build's output scroll to.
    void after_layout(toolui::Ui& ui);
    void show_report() { showReport_ = 2; }  // an export started or ended: the report is scrolled into sight

    // What the last build asked of the editor (None once taken).
    ExportAct take_act() { return std::exchange(act_, ExportAct::None); }
    const std::string& arg() const { return arg_; }
    const std::optional<SetupAction>& setup() const { return setup_; }

    // The controls of the last build by the names tools click them by.
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }

private:
    void declare_folder(toolui::Ui& ui, const ExportViewState& view);
    void declare_platform(toolui::Ui& ui, const ExportViewState& view, std::size_t index);
    void declare_report(toolui::Ui& ui, const ExportViewState& view);
    void declare_success(toolui::Ui& ui, const ExportViewState& view, const ExportOutcome& done);
    // A button known to tools as `name`, by `key` among its siblings.
    bool press(toolui::Ui& ui, std::string name, std::string_view key, const toolui::Text& label, bool enabled = true,
               const toolui::Text& reason = {}, const toolui::Text& tip = {});
    void mark(std::string name, std::string_view id) { nodes_.emplace_back(std::move(name), std::string(id)); }
    void act(ExportAct what, std::string arg = {}) {
        act_ = what;
        arg_ = std::move(arg);
    }

    std::vector<std::pair<std::string, std::string>> nodes_;
    ExportAct act_ = ExportAct::None;
    std::string arg_;
    std::optional<SetupAction> setup_;
    std::string outputId_, reportId_;
    std::size_t outputLines_ = 0;
    std::string outputLast_;
    bool outputAtEnd_ = true, outputMoved_ = false;
    int showReport_ = 0;  // builds left to scroll to the report
};

}  // namespace fa::editor
