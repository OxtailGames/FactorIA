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

// What a file is and asks for, as one sentence.
toolui::TextKey what_key(SourceKind kind, bool targets) {
    switch (kind) {
        case SourceKind::Window:
            return targets ? "editor.settings.editorfiles.whatFor.window"_k
                           : "editor.settings.editorfiles.what.window"_k;
        case SourceKind::Control:
            return targets ? "editor.settings.editorfiles.whatFor.control"_k
                           : "editor.settings.editorfiles.what.control"_k;
        case SourceKind::Action:
            return targets ? "editor.settings.editorfiles.whatFor.action"_k
                           : "editor.settings.editorfiles.what.action"_k;
        case SourceKind::Scene:
            return targets ? "editor.settings.editorfiles.whatFor.scene"_k : "editor.settings.editorfiles.what.scene"_k;
        case SourceKind::Editor:
            return targets ? "editor.settings.editorfiles.whatFor.editor"_k
                           : "editor.settings.editorfiles.what.editor"_k;
        default:
            return targets ? "editor.settings.editorfiles.whatFor.file"_k : "editor.settings.editorfiles.what.file"_k;
    }
}

toolui::Text state_words(const Listed& row) {
    if (row.state == "off") return "editor.settings.editorfiles.state.off"_k;
    if (row.state == "failed") return {"editor.settings.editorfiles.state.failed"_k, Json{{"why", row.problem}}};
    if (row.state == "untrusted") return "editor.settings.editorfiles.state.untrusted"_k;
    if (row.state == "needsAllow") return "editor.settings.editorfiles.state.needsAllow"_k;
    if (row.state == "replaced") return "editor.settings.editorfiles.state.replaced"_k;
    return "editor.settings.editorfiles.state.on"_k;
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
            props.text = {"editor.settings.editorfiles.count"_k, Json{{"count", files.size()}}};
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
        const Json said{{"key", c.key}, {"names", joined(names)}, {"used", c.used}};
        form.note("says", c.chosen ? toolui::Text("editor.settings.editorfiles.twoFilesChosen"_k, said)
                                   : toolui::Text("editor.settings.editorfiles.twoFiles"_k, said));
        ui.row("choose", button_row());
        for (const std::string& name : c.names) {
            if (name == c.used) continue;
            ButtonProps use;
            use.name = {"editor.settings.editorfiles.use"_k, Json{{"name", name}}};
            if (form.button(name, "xfiles:use:" + flat(c.group + "." + c.key) + ":" + name, use))
                host->choose(c.group, c.key, name);
        }
        ui.close();
        ui.close();
    }

    for (const Listed& row : files) {
        ui.keyed(flat(row.id));
        form.heading("title", toolui::Text::literal(row.title));
        const Json what{{"path", row.path}, {"targets", joined(row.targets)}, {"rights", joined(row.rights)}};
        form.note("what", toolui::Text(what_key(row.kind, !row.targets.empty()), what));
        form.note("state", state_words(row), row.state == "failed");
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
            if (const toolui::Text why = host->set_off(row.id, !off); !why.empty()) notify(why, 1);
        ui.close();
        ui.close();
    }
}

}  // namespace fa::editor
