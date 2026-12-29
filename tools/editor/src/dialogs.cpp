// The editor's own dialogs and notices: the project window (open, new from a template, examples), the update, the notice
// of an update on disk, the toasts, and which of the questions is asked when several wait.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <filesystem>

#include "app_dialogs.h"
#include "fa/core/engine_version.h"
#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/platform/app.h"
#include "fa/tooling/project_trust.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/tabs.h"
#include "sokol_app.h"

namespace fa::editor {

namespace stdfs = std::filesystem;

using toolui::operator""_k;

static void scan_projects(std::vector<std::string>& out) {
    out.clear();
    std::error_code ec;
    // The current folder: itself a project, or holding projects (here or in an examples/ folder of a clone of the
    // repository). The downloaded examples are in the Examples tab, not in a folder this scans.
    const stdfs::path root = stdfs::current_path(ec);
    if (!stdfs::exists(root / kProjectFileName, ec)) {
        for (auto sub : {root, root / "examples"}) {
            if (!stdfs::is_directory(sub, ec)) continue;
            int n = 0;
            for (auto& d : stdfs::directory_iterator(sub, ec)) {
                if (++n > 200) break;
                if (d.is_directory(ec) && stdfs::exists(d.path() / kProjectFileName, ec))
                    out.push_back(fs::path_to_utf8(d.path()));
            }
        }
    } else {
        out.push_back(fs::path_to_utf8(root));
    }
    std::sort(out.begin(), out.end());
    out.erase(std::unique(out.begin(), out.end()), out.end());
}

// Deletes a project folder from disk. Only a folder with factoria.json: a typed path cannot wipe anything else. Returns
// "" or what went wrong.
static std::string delete_project_folder(const std::string& dir) {
    std::error_code ec;
    if (!stdfs::exists(fs::path_from_utf8(dir) / kProjectFileName, ec))
        return "'" + dir + "' is not a FactorIA project (no " + std::string(kProjectFileName) +
               "); nothing was deleted.";
    if (fs::remove_tree(fs::path_from_utf8(dir), ec) == static_cast<std::uintmax_t>(-1) || ec) {
        // Read-only files (a .git folder's objects) stop remove_all on Windows: make them writable and try again.
        std::error_code ec2;
        for (auto it = stdfs::recursive_directory_iterator(fs::path_from_utf8(dir), ec2);
             !ec2 && it != stdfs::recursive_directory_iterator(); it.increment(ec2))
            stdfs::permissions(it->path(), stdfs::perms::owner_write, stdfs::perm_options::add, ec2);
        ec.clear();
        fs::remove_tree(fs::path_from_utf8(dir), ec);
    }
    if (ec)
        return "Could not delete everything in '" + dir + "': " + ec.message() +
               ". Close the programs using files in it (a terminal, an editor, the game) and delete it again.";
    return {};
}

toolui::NodeIndex dialog_line(toolui::Ui& ui, std::string_view key, const toolui::Text& text, toolui::ColorRole ink,
                              bool bold) {
    toolui::NodeDesc line;
    line.kind = "text";
    line.role = toolui::Role::Text;
    line.text = text;
    line.look.wrap = true;
    line.look.bold = bold;
    line.decor.ink = ink;
    line.layout.shrink = 0.0f;
    return ui.leaf(key, line);
}

void open_row(toolui::Ui& ui, std::string_view key, bool wrap) {
    toolui::NodeDesc row;
    row.kind = "box";
    row.layout.direction = toolui::Direction::Row;
    row.layout.align = toolui::Align::Center;
    row.layout.gap = toolui::Space::X8;
    row.layout.wrap = wrap;
    row.layout.shrink = 0.0f;
    ui.open(key, row);
}

void Editor::name_node(std::string name, toolui::NodeIndex node) {
    if (node == toolui::kNoNode || !at_recording() || !shell_) return;
    appNodes_.emplace_back(std::move(name), std::string(shell_->ui().node(node).id));
}

void Editor::name_buttons(const toolui::DialogResult& dialog,
                          std::initializer_list<std::pair<std::string_view, std::string_view>> names) {
    if (dialog.node == toolui::kNoNode || !at_recording() || !shell_) return;
    const std::string buttons = std::string(shell_->ui().node(dialog.node).id) + "/buttons/";
    for (const auto& [name, key] : names) appNodes_.emplace_back(std::string(name), buttons + std::string(key));
}

void Editor::track_app_dialogs() {
    for (const auto& [name, id] : appNodes_) at_track_node(name, id);
}

// ---- the Examples tab (examples_browser.h) -----------------------------------------------------------------------------------

SetupContext Editor::make_examples_context() { return examples_context(); }

void Editor::close_examples_tab() {
    examples_.close();
    dlgExampleSel_.clear();
    dlgExampleNameKey_.clear();
    dlgExampleNameEdited_ = false;
    dlgExampleError_.clear();
}

void Editor::poll_examples_tab() {
    examples_.poll();
    if (auto done = examples_.take_created()) {
        if (done->ok) {
            dlgExampleError_.clear();
            dlgError_.clear();
            open_project(done->dir);  // as New project does
        } else if (done->cancelled) {
            dlgExampleError_ = "Cancelled: no project was created.";
        } else {
            dlgExampleError_ = done->error + (done->hint.empty() ? "" : "\n" + done->hint);
        }
    }
}

void Editor::declare_examples_tab() {
    using toolui::ColorRole;
    toolui::Ui& ui = shell_->ui();
    examples_.show(make_examples_context());  // the saved list now, the refresh on a worker thread
    const bool loading = examples_.loading();
    const bool creating = examples_.creating();
    const std::optional<ExamplesList>& list = examples_.list();
    const auto words = [](const std::string& text) { return toolui::literal_text(text); };

    // What the list is and where it came from.
    bool retry = false;
    const auto line = [&](std::string_view key, const toolui::Text& text, ColorRole ink, const char* name) {
        toolui::LabelProps props;
        props.text = text;
        props.wrap = true;
        props.dim = ink == ColorRole::TextDim;
        if (ink == ColorRole::Danger) {
            const toolui::NodeIndex node = dialog_line(ui, key, text, ink);
            if (name) name_node(name, node);
            return;
        }
        const toolui::WidgetResult r = toolui::label(ui, key, props);
        if (name) name_node(name, r.node);
    };
    if (list && !examples_.error().empty()) {
        line("failed", words(examples_.error()), ColorRole::Danger, nullptr);
        retry = true;
    }
    if (list) {
        const Json version = Json::object({{"version", list->manifest.engineVersion}});
        if (loading)
            line("state", toolui::Text("editor.app.examples.loadingSaved"_k, version), ColorRole::TextDim, nullptr);
        else if (!list->stale)
            line("state", toolui::Text("editor.app.examples.current"_k, version), ColorRole::TextDim, nullptr);
        if (!loading && list->stale) {
            line("stale", toolui::Text("editor.app.examples.stale"_k, Json::object({{"why", list->staleReason}})),
                 ColorRole::Text, "examples:stale");
            retry = true;
        }
    } else if (loading) {
        line("loading", "editor.app.examples.loading"_k, ColorRole::TextDim, "examples:loading");
    } else if (!examples_.error().empty()) {
        line("error", words(examples_.error()), ColorRole::Danger, "examples:error");
        if (!examples_.hint().empty()) line("hint", words(examples_.hint()), ColorRole::Text, nullptr);
        retry = true;
    }
    if (retry) {
        toolui::ButtonProps again;
        again.name = "editor.app.examples.retry"_k;
        again.tooltip = "editor.app.examples.retryTip"_k;
        again.enabled = !loading;
        again.reason = "editor.app.examples.loading"_k;
        again.layout.alignSelf = toolui::Align::Start;
        const toolui::WidgetResult r = toolui::button(ui, "retry", again);
        name_node("examples:retry", r.node);
        if (r.clicked) examples_.refresh(make_examples_context());
    }

    // The games.
    if (list) {
        if (!dlgExampleSel_.empty() && !list->manifest.find(dlgExampleSel_).ok()) dlgExampleSel_.clear();
        toolui::ScrollAreaProps area;
        area.name = "editor.app.examples.list"_k;
        area.layout.height =
            std::clamp(float(ui.frame_size().height) / std::max(ui.scale(), 0.1f) * 0.22f, 130.0f, 220.0f);
        area.layout.shrink = 0.0f;
        area.layout.gap = toolui::Space::X4;
        toolui::scroll_area_begin(ui, "games", area);
        for (const ExampleInfo& ex : list->manifest.examples) {
            const bool downloaded =
                std::find(list->downloaded.begin(), list->downloaded.end(), ex.name) != list->downloaded.end();
            const bool chosen = dlgExampleSel_ == ex.name;
            std::string tip = ex.title;
            for (const std::string& d : ex.readFirst) tip += "\n\u2022 " + d;
            toolui::NodeDesc row;
            row.kind = "box";
            row.role = toolui::Role::ListItem;
            row.name = words(ex.title);
            row.value = chosen;
            row.selected = chosen;
            row.tooltip = words(tip);
            row.input.click = row.input.focus = row.input.hover = true;
            row.layout.direction = toolui::Direction::Column;
            row.layout.paddingX = toolui::Space::X8;
            row.layout.paddingY = toolui::Space::X4;
            row.layout.shrink = 0.0f;
            row.decor.skin = toolui::Skin::Row;
            row.decor.ring = true;
            const std::string key = "row:" + ex.name;
            const toolui::Response response = ui.response(ui.child_id(key));
            const toolui::NodeIndex node = ui.open(key, row);
            name_node("examples:row:" + ex.name, node);
            open_row(ui, "head");
            toolui::LabelProps title;
            title.text = words(ex.title);
            title.layout.grow = 1.0f;
            toolui::label(ui, "title", title);
            if (downloaded) {
                toolui::LabelProps mark;
                mark.text = "editor.app.examples.downloaded"_k;
                mark.dim = true;
                toolui::label(ui, "mark", mark);
            }
            toolui::LabelProps size;
            size.text = words(example_size_text(ex.size));
            size.dim = true;
            toolui::label(ui, "size", size);
            ui.close();
            dialog_line(ui, "shows", words(ex.shows));
            if (const std::string first = example_read_first_text(ex.readFirst); !first.empty())
                dialog_line(ui, "first",
                            toolui::Text("editor.app.examples.readFirst"_k, Json::object({{"text", first}})),
                            ColorRole::TextDim);
            ui.close();
            if (response.clicks > 0 && !chosen) {
                dlgExampleSel_ = ex.name;
                dlgExampleNameEdited_ = false;
                dlgExampleNameKey_.clear();
                dlgExampleError_.clear();
                ui.invalidate();
            }
        }
        toolui::scroll_area_end(ui);
    }

    // Create: the folder like New project's (<Folder>/<Name>, Folder shared with it), then the download on a worker thread.
    const ExampleInfo* picked = nullptr;
    if (list)
        for (const ExampleInfo& ex : list->manifest.examples)
            if (ex.name == dlgExampleSel_) picked = &ex;
    if (picked) {
        const std::string key = picked->name + "|" + dlgNewParent_;
        if (key != dlgExampleNameKey_) {
            dlgExampleNameKey_ = key;
            if (!dlgExampleNameEdited_)
                dlgExampleName_ = example_folder_name(picked->name, fs::path_from_utf8(dlgNewParent_));
        }
        const toolui::Text busy = "editor.app.examples.progress"_k;
        toolui::FormRowProps nameRow;
        nameRow.name = "editor.app.name"_k;
        toolui::form_row(ui, "name-row", nameRow, [&] {
            toolui::TextFieldProps field;
            field.name = "editor.app.name"_k;
            field.value = dlgExampleName_;
            field.enabled = !creating;
            field.reason = busy;
            const toolui::TextFieldResult r = toolui::text_field(ui, "example-name", field);
            name_node("examples:name", r.node);
            if (r.changed || r.committed) {
                dlgExampleName_ = r.value;
                dlgExampleNameEdited_ = true;
            }
        });
        toolui::FormRowProps folderRow;
        folderRow.name = "editor.app.folder"_k;
        toolui::form_row(ui, "folder-row", folderRow, [&] {
            open_row(ui, "path");
            toolui::TextFieldProps field;
            field.name = "editor.app.folder"_k;
            field.value = dlgNewParent_;
            field.tooltip = "editor.app.folderTip"_k;
            field.enabled = !creating;
            field.reason = busy;
            field.layout.grow = 1.0f;
            const toolui::TextFieldResult r = toolui::text_field(ui, "example-folder", field);
            name_node("examples:folder", r.node);
            if (r.changed || r.committed) {
                dlgNewParent_ = r.value;
                dlgExampleNameKey_.clear();
            }
            toolui::ButtonProps browse;
            browse.name = "editor.app.browse"_k;
            browse.enabled = !creating;
            browse.reason = busy;
            if (toolui::button(ui, "example-browse", browse).clicked) {
                std::string p = pick_folder("Folder for the new project", dlgNewParent_);
                if (!p.empty()) dlgNewParent_ = p;
                ui.invalidate();
            }
            ui.close();
        });
        const std::string problem = example_target_problem(dlgNewParent_, dlgExampleName_);
        if (!problem.empty()) dialog_line(ui, "problem", words(problem), ColorRole::Danger);
        toolui::ButtonProps make;
        make.name = "editor.app.createProject"_k;
        make.enabled = !creating && problem.empty();
        make.reason = creating ? busy : words(problem);
        make.tooltip = toolui::Text("editor.app.examples.createTip"_k,
                                    Json::object({{"title", picked->title}, {"size", example_size_text(picked->size)}}));
        make.layout.alignSelf = toolui::Align::Start;
        const toolui::WidgetResult r = toolui::button(ui, "example-create", make);
        name_node("examples:create", r.node);
        if (r.clicked) {
            dlgExampleError_.clear();
            const std::string target =
                fs::path_to_utf8(fs::path_from_utf8(dlgNewParent_) / fs::path_from_utf8(dlgExampleName_));
            ScaffoldOptions so;
            so.name = dlgExampleName_;
            examples_.create(make_examples_context(), picked->name, target, so);
            ui.invalidate();
        }
    } else if (list) {
        dialog_line(ui, "pick", "editor.app.examples.pick"_k, ColorRole::TextDim);
    }
    if (creating) {
        const Json which = Json::object({{"example", examples_.creating_example()}});
        dialog_line(ui, "creating",
                    examples_.cancelling() ? toolui::Text("editor.app.examples.cancelling"_k, which)
                                           : toolui::Text("editor.app.examples.creating"_k, which));
        const double fraction = examples_.fraction();
        wake_in(0.1, "examples");
        if (fraction >= 0.0) {
            toolui::ProgressProps bar;
            bar.name = "editor.app.examples.progress"_k;
            bar.value = float(fraction);
            name_node("examples:progress", toolui::progress(ui, "progress", bar).node);
        } else {
            toolui::BusyProps spin;
            spin.name = "editor.app.examples.progress"_k;
            spin.showName = true;
            name_node("examples:progress", toolui::busy(ui, "progress", spin).node);
        }
        if (const std::string state = examples_.progress_line(); !state.empty())
            dialog_line(ui, "progress-line", words(state), ColorRole::TextDim);
        toolui::ButtonProps stop;
        stop.name = "editor.app.cancel"_k;
        stop.tooltip = "editor.app.examples.stopTip"_k;
        stop.enabled = !examples_.cancelling();
        stop.reason = toolui::Text("editor.app.examples.cancelling"_k, which);
        stop.layout.alignSelf = toolui::Align::Start;
        const toolui::WidgetResult r = toolui::button(ui, "example-cancel", stop);
        name_node("examples:cancel", r.node);
        if (r.clicked) {
            examples_.cancel_create();
            ui.invalidate();
        }
    }
    if (!dlgExampleError_.empty()) {
        name_node("examples:create-error",
                  dialog_line(ui, "create-error", words(dlgExampleError_), ColorRole::Danger));
    }
}

// ---- the project window ---------------------------------------------------------------------------------------------

void Editor::declare_projects_tab() {
    using toolui::ColorRole;
    toolui::Ui& ui = shell_->ui();
    const auto words = [](const std::string& text) { return toolui::literal_text(text); };

    toolui::heading(ui, "open-head", {.text = "editor.app.openSection"_k});
    open_row(ui, "open", true);
    bool openNow = false;
    {
        toolui::TextFieldProps field;
        field.name = "editor.app.openPath"_k;
        field.value = dlgOpenPath_;
        field.placeholder = "editor.app.openHint"_k;
        field.layout.grow = 1.0f;
        field.layout.minWidth = 220.0f;
        const toolui::TextFieldResult r = toolui::text_field(ui, "path", field);
        name_node("project:path", r.node);
        if (r.changed || r.committed) dlgOpenPath_ = r.value;
        openNow = r.submitted;
    }
    {
        toolui::ButtonProps browse;
        browse.name = "editor.app.browse"_k;
        if (toolui::button(ui, "browse-open", browse).clicked) {
            std::string p = pick_folder("Open a FactorIA project (the folder with factoria.json)", dlgOpenPath_);
            if (!p.empty()) {
                dlgOpenPath_ = p;
                openNow = true;
            }
        }
        toolui::ButtonProps open;
        open.name = "editor.app.open"_k;
        const toolui::WidgetResult r = toolui::button(ui, "open", open);
        name_node("project:open", r.node);
        openNow = openNow || r.clicked;
    }
    if (openNow) {
        std::string dir = dlgOpenPath_;
        std::error_code ec;
        if (!stdfs::exists(fs::path_from_utf8(dir) / kProjectFileName, ec)) {
            std::string root = find_project_root(dir);
            if (!root.empty()) dir = root;
        }
        if (!stdfs::exists(fs::path_from_utf8(dir) / kProjectFileName, ec))
            dlgError_ = "No " + std::string(kProjectFileName) + " in '" + dir +
                        "'. Pick the project's root folder, or create a new project below.";
        else {
            dlgError_.clear();
            open_project(dir);
        }
        ui.invalidate();
    }
    {
        std::error_code ec;
        const bool isOpen =
            engine_ && stdfs::equivalent(fs::path_from_utf8(dlgOpenPath_), fs::path_from_utf8(projectDir_), ec);
        const bool there = stdfs::exists(fs::path_from_utf8(dlgOpenPath_) / kProjectFileName, ec);
        toolui::ButtonProps remove;
        remove.name = "editor.app.delete"_k;
        remove.style = toolui::ButtonStyle::Danger;
        remove.enabled = !isOpen && there;
        remove.reason = isOpen ? "editor.app.deleteOpenTip"_k : "editor.app.deleteNoneTip"_k;
        remove.tooltip = "editor.app.deleteTip"_k;
        const toolui::WidgetResult r = toolui::button(ui, "delete", remove);
        name_node("project:delete", r.node);
        if (r.clicked) {
            dlgDelete_ = dlgOpenPath_;
            ui.invalidate();
        }
    }
    ui.close();

    if (!recentProjects_.empty() || !detectedProjects_.empty()) {
        // The folder name; the full path in the tooltip.
        std::vector<const std::string*> paths;
        for (const std::string& r : recentProjects_) paths.push_back(&r);
        for (const std::string& r : detectedProjects_)
            if (std::find(recentProjects_.begin(), recentProjects_.end(), r) == recentProjects_.end())
                paths.push_back(&r);
        bool same = dlgRecentModel_.items.size() == paths.size();
        for (std::size_t i = 0; same && i < paths.size(); ++i) same = dlgRecentModel_.items[i].key == *paths[i];
        if (!same) {
            dlgRecentModel_.items.clear();
            for (const std::string* r : paths)
                dlgRecentModel_.items.push_back(
                    {*r, fs::path_to_utf8(fs::path_from_utf8(*r).filename()), std::nullopt});
            dlgRecentModel_.changed();
        }
        if (dlgRecentSel_.cursor != dlgOpenPath_) {
            if (std::any_of(paths.begin(), paths.end(), [&](const std::string* r) { return *r == dlgOpenPath_; }))
                dlgRecentSel_.select(dlgOpenPath_);
            else
                dlgRecentSel_.clear();
        }
        toolui::ListProps recent;
        recent.name = "editor.app.recent"_k;
        recent.model = &dlgRecentModel_;
        recent.selection = &dlgRecentSel_;
        recent.multiple = false;
        recent.content = [](toolui::Ui& u, const toolui::RowInfo& info) {
            toolui::LabelProps name;
            name.text = toolui::literal_text(info.text);
            name.tooltip = toolui::literal_text(info.key);
            name.layout.grow = 1.0f;
            toolui::label(u, "name", name);
        };
        recent.layout.height = 96.0f;
        recent.layout.shrink = 0.0f;
        const toolui::ListResult r = toolui::list(ui, "recent", recent);
        name_node("project:recent", r.node);
        if (r.changed && !dlgRecentSel_.cursor.empty()) {
            dlgOpenPath_ = dlgRecentSel_.cursor;
            ui.invalidate();
        }
        if (r.activated) {
            dlgOpenPath_ = *r.activated;
            open_project(*r.activated);
            ui.invalidate();
        }
    }

    toolui::heading(ui, "new-head", {.text = "editor.app.newSection"_k});
    static const std::vector<TemplateInfo> templates = list_templates();
    if (templates.empty())
        dialog_line(ui, "no-templates", "editor.app.noTemplates"_k, ColorRole::TextDim);
    else {
        dlgTemplate_ = std::clamp(dlgTemplate_, 0, int(templates.size()) - 1);
        std::vector<toolui::DropOption> options;
        for (const TemplateInfo& t : templates)
            options.push_back({.key = t.name, .name = words(t.name), .tooltip = words(t.description)});
        toolui::FormRowProps row;
        row.name = "editor.app.template"_k;
        toolui::form_row(ui, "template-row", row, [&] {
            toolui::DropDownProps drop;
            drop.name = "editor.app.template"_k;
            drop.options = options;
            drop.value = templates[std::size_t(dlgTemplate_)].name;
            const toolui::DropDownResult r = toolui::drop_down(ui, "template", drop);
            name_node("project:template", r.node);
            if (r.changed)
                for (int i = 0; i < int(templates.size()); ++i)
                    if (templates[std::size_t(i)].name == r.value) dlgTemplate_ = i;
        });
        dialog_line(ui, "template-about", words(templates[std::size_t(dlgTemplate_)].description), ColorRole::TextDim);
    }
    toolui::FormRowProps nameRow;
    nameRow.name = "editor.app.name"_k;
    toolui::form_row(ui, "new-name-row", nameRow, [&] {
        toolui::TextFieldProps field;
        field.name = "editor.app.name"_k;
        field.value = dlgNewName_;
        const toolui::TextFieldResult r = toolui::text_field(ui, "new-name", field);
        name_node("project:name", r.node);
        if (r.changed || r.committed) dlgNewName_ = r.value;
    });
    toolui::FormRowProps folderRow;
    folderRow.name = "editor.app.folder"_k;
    toolui::form_row(ui, "new-folder-row", folderRow, [&] {
        open_row(ui, "path");
        toolui::TextFieldProps field;
        field.name = "editor.app.folder"_k;
        field.value = dlgNewParent_;
        field.tooltip = "editor.app.folderTip"_k;
        field.layout.grow = 1.0f;
        const toolui::TextFieldResult r = toolui::text_field(ui, "new-folder", field);
        name_node("project:folder", r.node);
        if (r.changed || r.committed) dlgNewParent_ = r.value;
        toolui::ButtonProps browse;
        browse.name = "editor.app.browse"_k;
        if (toolui::button(ui, "browse-new", browse).clicked) {
            std::string p = pick_folder("Folder for the new project", dlgNewParent_);
            if (!p.empty()) dlgNewParent_ = p;
            ui.invalidate();
        }
        ui.close();
    });
    toolui::ButtonProps create;
    create.name = "editor.app.createProject"_k;
    create.enabled = !templates.empty() && !dlgNewName_.empty();
    create.reason = templates.empty() ? "editor.app.noTemplates"_k : "editor.app.createNoneTip"_k;
    create.layout.alignSelf = toolui::Align::Start;
    const toolui::WidgetResult made = toolui::button(ui, "create", create);
    name_node("project:create", made.node);
    if (made.clicked) {
        // UTF-8 in and out: a folder with accents or CJK characters never goes through the ANSI code page
        const stdfs::path target = fs::path_from_utf8(dlgNewParent_) / fs::path_from_utf8(dlgNewName_);
        ScaffoldOptions so;
        so.name = dlgNewName_;
        auto r = create_project(fs::path_to_utf8(target), templates[std::size_t(dlgTemplate_)].name, so);
        if (!r)
            dlgError_ = r.error().to_string();
        else {
            dlgError_.clear();
            trust_created_project(
                fs::path_from_utf8(r->dir));  // made here, so it is the user's own (fa/tooling/project_trust.h)
            open_project(r->dir);
        }
        ui.invalidate();
    }
}

void Editor::declare_delete_project_ask() {
    if (dlgDelete_.empty() || !shell_) return;
    toolui::Ui& ui = shell_->ui();
    toolui::DialogProps ask;
    ask.title = "editor.app.deleteTitle"_k;
    ask.message = toolui::Text(
        "editor.app.deleteAsk"_k,
        Json::object({{"name", fs::path_to_utf8(fs::path_from_utf8(dlgDelete_).filename())}}));
    ask.buttons = {{.key = "cancel", .name = "editor.app.cancel"_k, .cancel = true},
                   {.key = "delete", .name = "editor.app.deleteButton"_k, .danger = true}};
    ask.layout.width = 460.0f;
    toolui::DialogResult answer = toolui::dialog_begin(ui, "editor/project-delete", ask);
    dialog_line(ui, "path", toolui::literal_text(dlgDelete_), toolui::ColorRole::TextDim);
    dialog_line(ui, "forever", "editor.app.deleteForever"_k, toolui::ColorRole::Danger);
    toolui::dialog_end(ui, ask, answer);
    name_buttons(answer, {{"project:delete-cancel", "cancel"}, {"project:delete-confirm", "delete"}});
    if (answer.chosen.empty()) return;
    if (answer.chosen == "delete") {
        dlgError_ = delete_project_folder(dlgDelete_);
        forget_recent_project(dlgDelete_);
        std::erase(detectedProjects_, dlgDelete_);
        wallStale_ = true;
        if (dlgOpenPath_ == dlgDelete_) dlgOpenPath_.clear();
        if (dlgError_.empty()) notify("Deleted project " + dlgDelete_, 0);
    }
    dlgDelete_.clear();
    ui.invalidate();
}

void Editor::declare_project_dialog() {
    appNodes_.clear();  // the first of the editor's own dialogs a build declares
    const bool forced = !engine_;
    if (!showProjectDialog_ && !forced) {
        close_examples_tab();  // a refresh or a create still running is cancelled and its result ignored
        wall_release_textures();
        return;
    }
    if (forced) showProjectDialog_ = true;
    poll_examples_tab();
    if (forced && welcome_settings_open()) return;  // Settings has the window until Back
    if (!dlgScanned_) {
        dlgScanned_ = true;
        scan_projects(detectedProjects_);
        std::error_code ec;
        // New projects go to Documents by default, not to the working directory (factoria's own folder when the
        // editor was started from Explorer).
        if (std::string h = home_dir(); dlgNewParent_.empty()) {
            stdfs::path docs = fs::path_from_utf8(h) / "Documents";
            dlgNewParent_ = !h.empty() && stdfs::is_directory(docs, ec) ? fs::path_to_utf8(docs)
                                                                        : fs::path_to_utf8(stdfs::current_path(ec));
        }
        if (dlgOpenPath_.empty() && !recentProjects_.empty()) dlgOpenPath_ = recentProjects_.front();
        wallStale_ = true;
        rebuild_wall();
        dlgSelectTab_ =
            wall_.empty() ? 1 : 0;  // nothing to show yet: start on Projects (open, new) instead of an empty wall
    }
    if (dlgSelectTab_ >= 0) {
        dlgTab_ = dlgSelectTab_ == 0 ? "games" : "projects";
        dlgSelectTab_ = -1;
    }

    toolui::Ui& ui = shell_->ui();
    toolui::DialogProps props;
    props.title = forced ? "editor.app.welcomeTitle"_k : "editor.app.openTitle"_k;
    if (!forced) props.buttons = {{.key = "close", .name = "editor.app.close"_k, .cancel = true}};
    props.layout.width = 620.0f;
    toolui::DialogResult dialog = toolui::dialog_begin(ui, "editor/project", props);
    if (forced) {
        dialog_line(ui, "welcome", "editor.app.welcomeText"_k);
        toolui::ButtonProps settings;
        settings.name = "editor.app.settings"_k;
        settings.layout.alignSelf = toolui::Align::Start;
        const toolui::WidgetResult r = toolui::button(ui, "settings", settings);
        name_node("project:settings", r.node);
        if (r.clicked) {
            open_welcome_settings();
            ui.invalidate();
        }
    }
    if (!dlgError_.empty()) {
        name_node("project:error",
                  dialog_line(ui, "error", toolui::literal_text(dlgError_), toolui::ColorRole::Danger));
    }
    const toolui::TabItem items[] = {{.key = "games", .name = "editor.app.tabGames"_k},
                                     {.key = "projects", .name = "editor.app.tabProjects"_k},
                                     {.key = "examples", .name = "editor.app.tabExamples"_k}};
    toolui::TabsProps bar;
    bar.name = "editor.app.projectTabs"_k;
    bar.tabs = items;
    bar.value = dlgTab_;
    const toolui::TabsResult tabs = toolui::tabs(ui, "tabs", bar);
    if (at_recording())
        for (const toolui::TabPlace& place : tabs.places)
            appNodes_.emplace_back("project:tab-" + place.key, place.id);
    if (tabs.changed) {
        dlgTab_ = tabs.value;
        ui.invalidate();
    }
    if (dlgTab_ == "games")
        declare_wall_tab();
    else if (dlgTab_ == "examples")
        declare_examples_tab();
    else
        declare_projects_tab();
    toolui::dialog_end(ui, props, dialog);
    name_buttons(dialog, {{"project:close", "close"}});
    declare_delete_project_ask();
    if (dialog.chosen == "close") {
        showProjectDialog_ = false;
        if (pendingOpen_.empty()) dlgScanned_ = false;
        ui.invalidate();
    }
}

// ---- the update -----------------------------------------------------------------------------------------------------

void Editor::start_update_check(bool manual) {
    if (updateChecking_.exchange(true)) return;
    if (updateThread_.joinable()) updateThread_.join();  // the previous check ended (updateChecking_ was false)
    updateThread_ = std::thread([this, manual] {
        const AppWakeOnExit wake("update check");
        try {
            auto r = check_for_update();
            if (!r) {
                FA_WARN("editor", "update check: {}", r.error().to_string());
                if (manual) {
                    updateNote_ = "Update check failed: " + r.error().to_string();
                    updateNoteLevel_ = 1;
                }
            } else if (r->available()) {
                update_ = std::move(*r);
                updateStage_ = UpdateStage::Offer;
            } else if (manual) {
                updateNote_ = std::string("FactorIA ") + FA_ENGINE_VERSION + " is the newest version.";
                updateNoteLevel_ = 0;
            }
        } catch (const std::exception& e) {
            FA_WARN("editor", "update check: {}", e.what());
        }
        updateChecking_ = false;
    });
}

bool Editor::declare_update_dialog() {
    const UpdateStage stage = updateStage_;
    if (stage == UpdateStage::Idle || stage == UpdateStage::Installed) return false;
    toolui::Ui& ui = shell_->ui();
    const bool offer = stage == UpdateStage::Offer;
    const bool installable = offer && update_.verifiable();
    toolui::DialogProps props;
    props.title = "editor.app.update.title"_k;
    props.message = toolui::Text("editor.app.update.available"_k,
                                 Json::object({{"latest", update_.latest}, {"current", update_.current}}));
    if (offer || stage == UpdateStage::Failed) {
        if (!installable) props.buttons.push_back({.key = "releases", .name = "editor.app.update.releases"_k});
        props.buttons.push_back({.key = "notnow",
                                 .name = offer ? "editor.app.notNow"_k : "editor.app.close"_k,
                                 .cancel = true});
        if (installable) props.buttons.push_back({.key = "install", .name = "editor.app.update.install"_k});
    }
    props.layout.width = 660.0f;
    toolui::DialogResult dialog = toolui::dialog_begin(ui, "editor/update", props);
    if (updateDocOf_ != update_.notes || !updateDoc_) {
        updateDocOf_ = update_.notes;
        updateDoc_ = toolui::MarkdownDoc::parse(updateDocOf_);
        updatePlace_ = {};
    }
    toolui::MarkdownProps notes;
    notes.doc = updateDoc_;
    notes.place = &updatePlace_;
    notes.name = "editor.app.update.notes"_k;
    notes.layout.height = 340.0f;
    notes.layout.shrink = 1.0f;
    const toolui::MarkdownResult read = toolui::markdown(ui, "notes", notes);
    if (read.link && (read.link->starts_with("https://") || read.link->starts_with("http://")))
        if (std::string why = open_url(*read.link); !why.empty()) notify(why, 1);
    if (offer && !installable) {
        // Without its signed list or its RELEASE_VERSION the editor cannot check what it would download, so it never
        // installs it.
        dialog_line(ui, "unverifiable", "editor.app.update.unverifiable"_k, toolui::ColorRole::Danger);
        dialog_line(ui, "how", "editor.app.update.unverifiableHow"_k, toolui::ColorRole::TextDim);
    } else if (installable) {
        dialog_line(ui, "what", "editor.app.update.what"_k, toolui::ColorRole::TextDim);
    } else if (stage == UpdateStage::Installing) {
        toolui::ProgressProps bar;
        bar.name = toolui::Text("editor.app.update.downloading"_k, Json::object({{"latest", update_.latest}}));
        bar.value = updateProgress_;
        dialog_line(ui, "downloading", bar.name);
        toolui::progress(ui, "progress", bar);
        wake_in(0.1, "update");
    } else {
        dialog_line(ui, "failed", toolui::literal_text(updateError_), toolui::ColorRole::Danger);
    }
    toolui::dialog_end(ui, props, dialog);
    name_buttons(dialog, {{"update:releases", "releases"}, {"update:notnow", "notnow"}, {"update:install", "install"}});
    if (dialog.chosen == "releases") {
        if (std::string why = open_url(update_.releasesUrl.empty() ? update_releases_url() : update_.releasesUrl);
            !why.empty())
            notify(why, 1);
    } else if (dialog.chosen == "notnow") {
        updateStage_ = UpdateStage::Idle;
    } else if (dialog.chosen == "install") {
        updateProgress_ = 0;
        updateStage_ = UpdateStage::Installing;
        if (updateThread_.joinable()) updateThread_.join();  // the check: already done
        updateThread_ = std::thread([this] {
            const AppWakeOnExit wake("update install");
            UpdateStage end = UpdateStage::Failed;
            try {
                auto r = install_update(update_, executable_dir(), [this](double p) { updateProgress_ = float(p); });
                if (!r)
                    updateError_ = r.error().to_string();
                else
                    end = UpdateStage::Installed;
            } catch (const std::exception& e) {
                updateError_ = e.what();
            }
            updateStage_ = end;
        });
    }
    if (!dialog.chosen.empty()) ui.invalidate();
    return true;
}

// ---- which question ---------------------------------------------------------------------------------------------------

void Editor::declare_app_dialogs() {
    if (!shell_) return;
    if (const int level = updateNoteLevel_.exchange(-1); level >= 0) notify(updateNote_, level);
    // Installed: quit (the unsaved-changes question still asks), on_cleanup starts the new editor.
    if (updateStage_ == UpdateStage::Installed) {
        restartAfterQuit_ = true;
        updateStage_ = UpdateStage::Idle;
        sapp_request_quit();
    }
    // One at a time, what would be lost first: the others wait until it is answered.
    if (declare_quit_ask() || declare_project_switch_ask() || declare_scene_ask() || declare_reload_ask() ||
        declare_mark_ask() || declare_share_consent() || declare_send_window())
        return;
    declare_update_dialog();
}

// ---- toasts ---------------------------------------------------------------------------------------------------------

void Editor::declare_toasts() {
    if (toasts_.empty() || !shell_) return;
    toolui::Ui& ui = shell_->ui();
    std::function<void()> fired;
    std::vector<std::uint64_t> gone;
    const toolui::ToastsResult all = toolui::toasts(ui, "editor/toasts", [&] {
        for (std::size_t n = 0; n < toasts_.size(); ++n) {  // the newest first
            Toast& t = toasts_[toasts_.size() - 1 - n];
            toolui::ToastProps props;
            props.text = toolui::literal_text(t.text);
            props.tone = t.level >= 2   ? toolui::Tone::Error
                         : t.level == 1 ? toolui::Tone::Warning
                                        : toolui::Tone::Neutral;
            if (!t.actionLabel.empty()) props.action = toolui::literal_text(t.actionLabel);
            props.seconds = t.seconds;
            props.count = t.count;
            const std::string key = "toast:" + std::to_string(t.id);
            const std::string id = ui.child_id(key);
            const toolui::ToastResult r = toolui::toast(ui, key, props);
            if (!t.actionLabel.empty() && !t.actionId.empty() && at_recording())
                appNodes_.emplace_back(t.actionId, id + "/action");
            if (r.action) {
                fired = std::move(t.action);
                t.actionLabel.clear();
                gone.push_back(t.id);
            } else if (r.dismissed) {
                gone.push_back(t.id);
            }
        }
        if (at_recording()) appNodes_.emplace_back("toasts:more", ui.child_id("older"));
    });
    std::erase_if(toasts_, [&](const Toast& t) { return std::find(gone.begin(), gone.end(), t.id) != gone.end(); });
    if (all.more) {
        // The log has them: only the ones with a button stay.
        const std::size_t folded = std::min(toasts_.size(), std::size_t(std::max(all.folded, 0)));
        std::size_t at = 0;
        std::erase_if(toasts_, [&](const Toast& t) { return at++ < folded && t.actionLabel.empty(); });
        show_log();
    }
    if (fired) fired();  // after the loop: the action may notify(), which grows toasts_
    if (all.more || !gone.empty()) ui.invalidate();
}

// ------------------------------------------------------------------------------------------------ updated on disk
void Editor::poll_disk_update() {
    // The in-app updater is replacing the files itself (and quits and reopens when it is done): no second notice.
    if (updateStage_ != UpdateStage::Idle || restartAfterQuit_) return;
    UpdateWatch& watch = disk_watch();
    if (!diskFile_ && !autotest_ && !watch.executable().empty()) {
        // A thread looks at the program every few seconds and only a change wakes the loop: a still editor draws nothing
        // for it.
        WatchOptions o;
        o.files = {watch.executable()};
        o.filePollSeconds = 5.0;
        o.wake = [] { app_wake("update"); };
        diskFile_ = FileWatcher::start(std::move(o));
    }
    if (diskFile_ && !diskFile_->take().empty()) diskPollNow_ = true;
    const double every = diskSettling_ ? 1.0 : 5.0;
    if (diskPollNow_ || time_ - diskPolled_ >= every) {
        diskPollNow_ = false;
        diskPolled_ = time_;
        diskSettling_ =
            watch.check() == UpdateCheck::Settling;  // a copy that is still going on is looked at again soon
    }
    if (diskSettling_) wake_in(1.0, "update");
}

bool Editor::disk_update_due() {
    UpdateWatch& watch = disk_watch();
    if (!watch.updated() || updateStage_ != UpdateStage::Idle || restartAfterQuit_) return false;
    return !diskDismissedSet_ || watch.examined_stamp() != diskDismissed_;
}

std::string Editor::disk_restart_blocker() {
    // Nothing is stopped silently: what cannot be picked up again on the other side keeps the button off, with the reason.
    if (ai_busy() || ai_running())
        return "An AI run is in progress. Restarting would stop it: wait for it to finish, or stop it from the AI "
               "Assistant.";
    if (play_ != PlayState::Edit) return "A play session is running. Stop it first.";
    if (export_.job.running()) return "An export is running. Wait for it to finish or cancel it from the Export panel.";
    if (setupJob_.running()) return "An installation of Set Up This Computer is running. Wait for it to finish.";
    if (keystoreJob_.running()) return "A keystore is being created. Wait for it to finish.";
    return {};
}

void Editor::request_disk_restart() {
    if (autotest_) {  // the autotest must not quit and reopen itself
        diskRestartRequested_ = true;
        return;
    }
    restartAfterQuit_ = true;  // on_cleanup reopens the editor on this project (open chats are saved by ai_stop)
    sapp_request_quit();
}

void Editor::declare_disk_update_notice() {
    if (!shell_ || !disk_update_due()) return;
    UpdateWatch& watch = disk_watch();
    const std::string blocker = disk_restart_blocker();
    toolui::Ui& ui = shell_->ui();
    toolui::NodeDesc box;
    box.kind = "box";
    box.role = toolui::Role::Group;
    box.name = "editor.app.update.onDiskName"_k;
    toolui::Overlay where;
    where.rect = Rect{float(ui.frame_size().width) * 0.5f,
                              float(ui.frame_size().height) - 34.0f * ui.scale(), 0.0f, 0.0f};
    where.side = toolui::Side::Above;
    where.align = toolui::Align::Center;
    box.overlay = where;
    box.layout.gap = toolui::Space::X8;
    box.layout.paddingX = toolui::Space::X12;
    box.layout.paddingY = toolui::Space::X8;
    box.layout.width = 580.0f;
    box.decor.skin = toolui::Skin::Popup;
    box.input.hover = true;
    ui.open("editor/disk-update", box);
    name_node("update:disk",
              dialog_line(ui, "what",
                          toolui::Text("editor.app.update.onDisk"_k, Json::object({{"old", watch.running().label()},
                                                                                    {"new", watch.on_disk().label()}}))));
    open_row(ui, "buttons", true);
    toolui::ButtonProps restart;
    restart.name = "editor.app.update.restart"_k;
    restart.enabled = blocker.empty();
    restart.reason = toolui::literal_text(blocker);
    const toolui::WidgetResult again = toolui::button(ui, "restart", restart);
    name_node("update:restart", again.node);
    toolui::ButtonProps later;
    later.name = "editor.app.notNow"_k;
    const toolui::WidgetResult quiet = toolui::button(ui, "not-now", later);
    name_node("update:disknotnow", quiet.node);
    if (!blocker.empty()) {
        toolui::LabelProps off;
        off.text = "editor.app.update.restartOff"_k;
        off.dim = true;
        off.tooltip = toolui::literal_text(blocker);
        toolui::label(ui, "off", off);
    }
    ui.close();
    ui.close();
    if (again.clicked) request_disk_restart();
    if (quiet.clicked) {  // quiet until the file changes again
        diskDismissed_ = watch.examined_stamp();
        diskDismissedSet_ = true;
        ui.invalidate();
    }
}

}  // namespace fa::editor
