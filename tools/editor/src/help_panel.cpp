// The Help window: the documentation (help_docs.h) and the Engine Feedback of the project (feedback_panel.cpp), in two
// tabs. With no project open it stands alone over the start screen (welcome_settings.cpp).
#include "editor_internal.h"
#include "help_docs.h"
#include "panel_parts.h"

#include "fa/toolui/widgets/tabs.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;

HelpDocs& Editor::help_docs() {
    if (!help_) help_ = std::make_shared<HelpDocs>();
    return *help_;
}

void Editor::open_help(std::string_view page) {
    helpTab_ = "docs";
    if (!page.empty()) help_docs().show(page);
    show_help_window();
}

void Editor::open_feedback() {
    helpTab_ = "feedback";
    show_help_window();
}

void Editor::show_help_window() {
    if (engine_) {
        open_panel("feedback");
    } else {  // alone over the start screen; no flag of a project's panels is touched
        welcomeHelp_ = true;
        wake_in(0.0, "panels");
    }
}

void Editor::declare_help_panel() {
    toolui::Ui& ui = shell_->ui();
    helpNodes_.clear();
    toolui::NodeDesc column;
    column.layout = panel_filling();
    column.layout.gap = toolui::Space::X6;
    ui.open("help", column);

    const toolui::TabItem items[] = {{"docs", "editor.help.docsTab"_k}, {"feedback", "editor.help.feedbackTab"_k}};
    toolui::TabsProps tabs;
    tabs.name = "editor.help.tabs"_k;
    tabs.tabs = items;
    tabs.value = helpTab_;
    const std::string bar = ui.child_id("tabs");
    helpNodes_.push_back({"help:tab:docs", bar + "/tab:docs"});
    helpNodes_.push_back({"help:tab:feedback", bar + "/tab:feedback"});
    const toolui::TabsResult chosen = toolui::tabs(ui, "tabs", tabs);
    if (chosen.changed) {
        helpTab_ = chosen.value;
        wake_in(0.0, "panels");
    }

    if (helpTab_ == "feedback") {
        declare_feedback_tab();
    } else {
        HelpDocsHost host;
        host.openWeb = [this](const std::string& url) {
            if (const std::string error = open_url(url); !error.empty()) notify(toolui::literal_text(error), 2);
        };
        host.mark = [this](const std::string& name, const std::string& node) { helpNodes_.push_back({name, node}); };
        help_docs().declare(ui, host);
    }
    ui.close();
}

// After the frame: its widgets by name for the autotest and agents.
void Editor::update_help_panel() {
    if (!shell_ || !shell_->shown("feedback") || !at_recording() || shell_->stage()) return;
    for (const auto& [name, node] : helpNodes_)
        if (shell_->ui().find(node)) at_track_node(name, node);
}

}  // namespace fa::editor
