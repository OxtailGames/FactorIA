// Settings > Project > Editor extensions: every file of the project's tools/ that adds to the editor, how it is, what two
// of them answer, and Open file, Reload and Turn off (docs/EXTENDING_EDITOR.md). editor.extensions says the same to an
// agent. What is behind it is project_list.cpp.
#include <algorithm>
#include <map>

#include "editor_internal.h"
#include "project_windows.h"
#include "settings_window.h"
#include "shell.h"

namespace fa::editor {

namespace {

using Listed = ProjectWindows::Listed;

std::string joined(const std::vector<std::string>& list) {
    std::string out;
    for (const std::string& each : list) out += (out.empty() ? "" : ", ") + each;
    return out;
}

const char* kind_words(SourceKind kind) {
    switch (kind) {
        case SourceKind::Window: return "Window";
        case SourceKind::Control: return "Inspector control";
        case SourceKind::Action: return "Action";
        case SourceKind::Scene: return "Scene drawing";
        case SourceKind::Editor: return "File editor";
        default: return "File";
    }
}

std::string state_words(const Listed& row) {
    if (row.state == "off") return "Turned off by you: it does not run.";
    if (row.state == "failed") return "Failed: " + row.problem;
    if (row.state == "untrusted") return "Waiting for trust: it does not run until you trust the project.";
    if (row.state == "needsAllow")
        return "Waiting for Allow: it runs with what an agent gets. Allow it where it shows (the bar of its window or "
               "control, View > Project drawings, the status bar for an action).";
    if (row.state == "replaced") return "Replaced: another file answers what it is for.";
    return "On.";
}

// A part of a mark and of a node's id: '/' ends a step of an id.
std::string flat(std::string id) {
    std::replace(id.begin(), id.end(), '/', '.');
    return id;
}

toolui::Layout button_row() {
    toolui::Layout row;
    row.direction = toolui::Direction::Row;
    row.gap = toolui::Space::X8;
    row.wrap = true;
    row.shrink = 0.0f;
    return row;
}

}  // namespace

void Editor::settings_editor_files_page(SettingsForm& form) {
    using namespace toolui;
    Ui& ui = form.ui;
    ProjectWindows* host = projectDir_.empty() ? nullptr : projectWindows_.get();
    static const ProjectWindows::Overview kNone;
    const ProjectWindows::Overview& all = host ? host->overview() : kNone;
    const std::vector<Listed>& files = all.files;
    form.row("editorfiles.list", [&] {
        LabelProps props;
        props.wrap = true;
        props.layout.grow = 1.0f;
        if (!host)
            props.text = "editor.settings.editorfiles.noProject"_k;
        else if (files.empty())
            props.text = "editor.settings.editorfiles.none"_k;
        else
            props.text = toolui::Text::literal(std::to_string(files.size()) + (files.size() == 1 ? " file" : " files") +
                                               " of tools/");
        label(ui, "count", props);
    });
    form.mark("xfiles:list", "row:editorfiles.list");
    if (!host) return;

    std::map<std::string, int> said;  // actions of one title can meet in two places as two sets of files
    for (const ProjectWindows::Conflict& c : all.conflicts) {
        const std::string node = flat("two-" + c.group + "-" + c.key);
        const int nth = ++said[node];
        ui.keyed(nth == 1 ? node : node + "-" + std::to_string(nth));
        std::vector<std::string> names;
        for (const std::string& name : c.names) names.push_back(name + ".js");
        form.note("says", toolui::Text::literal("Two files for " + c.key + " (" + joined(names) + "): " + c.used +
                                                ".js is used" + (c.chosen ? ", as chosen in factoria.json." : ".")));
        ui.row("choose", button_row());
        for (const std::string& name : c.names) {
            if (name == c.used) continue;
            ButtonProps use;
            use.name = toolui::Text::literal("Use " + name);
            if (form.button(name, "xfiles:use:" + flat(c.group + "." + c.key) + ":" + name, use))
                host->choose(c.group, c.key, name);
        }
        ui.close();
        ui.close();
    }

    for (const Listed& row : files) {
        ui.keyed(flat(row.id));
        form.heading("title", toolui::Text::literal(row.title));
        std::string what = std::string(kind_words(row.kind)) + ", " + row.path;
        if (!row.targets.empty()) what += ". For: " + joined(row.targets);
        what += ". Asks to: " + joined(row.rights) + ".";
        form.note("what", toolui::Text::literal(what));
        form.note("state", toolui::Text::literal(state_words(row)), row.state == "failed");
        form.mark("xfiles:state:" + flat(row.id), "state");
        ui.row("buttons", button_row());
        ButtonProps open;
        open.name = "editor.settings.editorfiles.open"_k;
        if (form.button("open", "xfiles:open:" + flat(row.id), open)) host->open_source(row.path);
        ButtonProps reload;
        reload.name = "editor.settings.editorfiles.reload"_k;
        if (form.button("reload", "xfiles:reload:" + flat(row.id), reload)) host->reload_file(row.id);
        const bool off = row.state == "off";
        ButtonProps turn;
        turn.name = off ? "editor.settings.editorfiles.turnOn"_k : "editor.settings.editorfiles.turnOff"_k;
        if (form.button("turn", std::string(off ? "xfiles:on:" : "xfiles:off:") + flat(row.id), turn))
            if (const std::string why = host->set_off(row.id, !off); !why.empty()) notify(why, 1);
        ui.close();
        ui.close();
    }
}

}  // namespace fa::editor
