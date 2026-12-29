// All of the project's extensions of the editor together (docs/EXTENDING_EDITOR.md, "The list, and two for one"):
// what each file is and how it is, what two files answer and which of them is used, and what this person turned off.
// One rule for every kind: among the files that are on, the one factoria.json editor.chosenExtensions.<group>.<key>
// names; without it, the first by name. The groups are "inspector" (a text of `for`), "actions" and "scene" (a title)
// and "editors" (an ending).
#include <algorithm>
#include <set>

#include "fa/editor/agent_ui.h"
#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/tooling/json_patch.h"
#include "fa/toolui/widgets/basic.h"
#include "project_file_editors.h"
#include "project_windows.h"
#include "shell.h"

namespace fa::editor {

namespace {

constexpr const char* kOffSetting = "extensionsOff";  // {project folder: [ids]}, the person's

toolui::Text said(std::string en, std::string es) {
    return toolui::Text::localized(Json{{"en", std::move(en)}, {"es", std::move(es)}});
}

std::string name_of(std::string_view id) { return std::string(id.substr(id.find('/') + 1)); }

std::string target_key(const ControlTarget& t) {
    if (t.is_script()) return t.prop.empty() ? t.script : t.script + "#" + t.prop;
    return t.field.empty() ? t.component : t.component + "." + t.field;
}

void add_once(std::vector<std::string>& list, const std::string& value) {
    if (std::find(list.begin(), list.end(), value) == list.end()) list.push_back(value);
}

}  // namespace

bool ProjectWindows::off(std::string_view id) const {
    const Json& settings = editor_.shell_->store().settings();
    const auto all = settings.find(kOffSetting);
    if (all == settings.end() || !all->is_object()) return false;
    const auto here = all->find(editor_.projectDir_);
    if (here == all->end() || !here->is_array()) return false;
    return std::any_of(here->begin(), here->end(),
                       [id](const Json& v) { return v.is_string() && v.get_ref<const std::string&>() == id; });
}

std::string ProjectWindows::why_not_turn_on() const {
    const std::optional<Actor> actor = acting();
    if (!actor || actor->caps.has(Capability::WriteAnywhere)) return {};
    return "The person turned this off: turning it on again needs writeAnywhere, or the person's own press.";
}

std::string ProjectWindows::set_off(const std::string& id, bool turn) {
    if (!turn && off(id))
        if (std::string why = why_not_turn_on(); !why.empty()) return why;
    if (turn)
        for (const auto& [key, w] : windows_)
            if (w.tab && w.file == id && w.tab->loaded && w.tab->document.dirty())
                return w.path + " holds changes of " + w.tab->file + " that are not saved: save or undo them first.";
    const Json& settings = editor_.shell_->store().settings();
    const auto was = settings.find(kOffSetting);
    Json all = was != settings.end() && was->is_object() ? *was : Json::object();
    Json list = Json::array();
    if (const auto here = all.find(editor_.projectDir_); here != all.end() && here->is_array())
        for (const Json& v : *here)
            if (v.is_string() && v.get<std::string>() != id) list.push_back(v);
    if (turn) list.push_back(id);
    all[editor_.projectDir_] = std::move(list);
    editor_.shell_->store().set_setting(kOffSetting, std::move(all));
    ++extensionsRevision_;
    reconcile_ = true;  // what runs is stopped at the next frame, not while the dock is being declared
    editor_.shell_->ui().invalidate();
    return {};
}

void ProjectWindows::reload_file(const std::string& id) {
    reload_.push_back(id);
    reconcile_ = true;
    look_again();
    editor_.shell_->ui().invalidate();
}

void ProjectWindows::open_source(const std::string& path) {
    // Another program is the person's to open.
    if (editor_.pressed_by_agent() || editor_.heldCaps_ || (editor_.autotest_ && !editor_.openText_)) return;
    const std::string full = fs::path_to_utf8(fs::path_from_utf8(editor_.projectDir_) / fs::path_from_utf8(path));
    const std::string why = editor_.openText_ ? editor_.openText_(full) : open_in_text_editor(full);
    if (!why.empty()) editor_.notify(why, 1);
}

void ProjectWindows::reconcile() {
    const std::vector<std::string> again = std::exchange(reload_, {});
    for (auto it = windows_.begin(); it != windows_.end();) {
        Window& w = it->second;
        const std::string id = w.kind == SourceKind::Window ? "windows/" + w.id : w.file;
        const bool stop = off(id);
        if (!stop && std::find(again.begin(), again.end(), id) == again.end()) {
            ++it;
            continue;
        }
        if (w.tab && stop) closing_.push_back(it->first);
        close(w);
        // A control and an action are made again when they are next asked for. The scene's go by their own frame.
        if (w.kind == SourceKind::Control || w.kind == SourceKind::Action)
            it = windows_.erase(it);
        else
            ++it;
    }
    register_editor_kinds();
    for (const auto& [tab, editor] : std::exchange(reopen_, {})) {
        const auto found = windows_.find(tab);
        if (found == windows_.end() || !found->second.tab) continue;
        const std::string file = found->second.tab->file;
        close_tab(tab);
        open_file(editor, file);
    }
}

std::string ProjectWindows::winner(std::string_view group, std::string_view key,
                                   const std::vector<std::string>& names) const {
    if (names.empty()) return {};
    const auto choice = chosen_.find(std::string(group) + "/" + std::string(key));
    if (choice != chosen_.end() && std::find(names.begin(), names.end(), choice->second) != names.end())
        return choice->second;
    return names.front();
}

bool ProjectWindows::choice_made(std::string_view group, std::string_view key,
                                 const std::vector<std::string>& names) const {
    const auto choice = chosen_.find(std::string(group) + "/" + std::string(key));
    return choice != chosen_.end() && std::find(names.begin(), names.end(), choice->second) != names.end();
}

std::string ProjectWindows::title_key(const File& file) {
    const Json title = file.extension ? file.extension->title : Json();
    if (title.is_string()) return title.get<std::string>();
    if (title.is_object()) {
        if (const auto en = title.find("en"); en != title.end() && en->is_string()) return en->get<std::string>();
        for (const auto& each : title.items())
            if (each.value().is_string()) return each.value().get<std::string>();
    }
    return name_of(file.id);
}

bool ProjectWindows::usable(const File& file) const {
    if (!file.text || !file.problem.empty() || off(file.id)) return false;
    return file.kind == SourceKind::Editor ? file.editor != nullptr : file.extension != nullptr;
}

std::vector<std::string> ProjectWindows::claimants(std::string_view group, std::string_view key) const {
    std::vector<std::string> out;
    if (group == "editors") {
        for (const auto& [id, f] : editors_)
            if (usable(f) &&
                std::find(f.editor->endings.begin(), f.editor->endings.end(), key) != f.editor->endings.end())
                out.push_back(name_of(id));
        return out;
    }
    const SourceKind kind = group == "scene" ? SourceKind::Scene : SourceKind::Action;
    for (const auto& [id, f] : extensions_)
        if (f.kind == kind && usable(f) && title_key(f) == key) out.push_back(name_of(id));
    return out;
}

std::vector<ProjectWindows::Conflict> ProjectWindows::conflicts() const {
    using Claims = std::map<std::string, std::vector<std::string>>;
    Claims controls, scenes, endings;
    std::map<std::string, std::vector<std::pair<std::string, std::vector<std::string>>>>
        actions;  // by title: name, where
    for (const auto& [id, f] : extensions_) {
        if (!usable(f)) continue;
        if (f.kind == SourceKind::Control) {
            for (const ControlTarget& t : f.extension->targets) add_once(controls[target_key(t)], name_of(id));
        } else if (f.kind == SourceKind::Scene) {
            scenes[title_key(f)].push_back(name_of(id));
        } else {
            actions[title_key(f)].emplace_back(name_of(id), f.extension->where);
        }
    }
    for (const auto& [id, f] : editors_)
        if (usable(f))
            for (const std::string& ending : f.editor->endings) add_once(endings[ending], name_of(id));
    std::vector<Conflict> out;
    const auto take = [this, &out](const char* group, const Claims& claims) {
        for (const auto& [key, names] : claims)
            if (names.size() > 1)
                out.push_back({group, key, winner(group, key, names), names, choice_made(group, key, names), {}});
    };
    take("inspector", controls);
    // Two actions of one title are two only in a place that offers both, so it is said of those alone. `when` would
    // take running the file's test against a selection: it is not looked at.
    for (const auto& [title, files] : actions) {
        if (files.size() < 2) continue;
        const std::size_t first = out.size();
        std::vector<std::string> everywhere;
        for (const auto& [name, where] : files)
            for (const std::string& place : where) add_once(everywhere, place);
        for (const std::string& place : everywhere) {
            std::vector<std::string> names;
            for (const auto& [name, where] : files)
                if (std::find(where.begin(), where.end(), place) != where.end()) names.push_back(name);
            if (names.size() < 2) continue;
            const auto same = std::find_if(out.begin() + std::ptrdiff_t(first), out.end(),
                                           [&names](const Conflict& c) { return c.names == names; });
            if (same != out.end())
                same->places.push_back(place);
            else
                out.push_back({"actions",
                               title,
                               winner("actions", title, names),
                               names,
                               choice_made("actions", title, names),
                               {place}});
        }
    }
    take("scene", scenes);
    take("editors", endings);
    return out;
}

std::vector<ProjectWindows::Listed> ProjectWindows::listed() const {
    // What a file lost: the things another one answers instead of it (of an action, the places).
    std::map<std::string, std::set<std::string>> lost;
    for (const Conflict& c : conflicts()) {
        const std::string folder = c.group + "/";
        for (const std::string& name : c.names) {
            if (name == c.used) continue;
            std::set<std::string>& of = lost[folder + name];
            if (c.group == "actions")
                of.insert(c.places.begin(), c.places.end());
            else
                of.insert(c.key);
        }
    }
    const auto resolve = [this](const Json& title, const std::string& otherwise) {
        if (title.is_string()) return title.get<std::string>();
        if (title.is_object()) return std::string(editor_.shell_->strings().resolve(toolui::Text::localized(title)));
        return otherwise;
    };
    const auto rights = [](const DeclaredCapabilities& declared) {
        if (declared.source == "unknown") return std::vector<std::string>{"unknown"};
        if (!declared.names.empty()) return declared.names;
        return capability_sets::test_script().names();
    };
    const auto asks = [](const DeclaredCapabilities& declared) {
        CapabilitySet out = capability_sets::test_script();
        if (declared.source == "unknown") return out;
        Json names = Json::array();
        for (const std::string& n : declared.names) names.push_back(n);
        if (const Result<CapabilitySet> parsed = CapabilitySet::parse(names, "/capabilities"); parsed.ok())
            out = parsed.value();
        return out;
    };
    // The state a file has once its own problem is known; `every`: all it is for.
    const auto state = [&](Listed& row, const DeclaredCapabilities& declared, const std::string& key,
                           std::size_t every) {
        const auto losses = lost.find(row.id);
        if (off(row.id))
            row.state = "off";
        else if (!row.problem.empty())
            row.state = "failed";
        else if (!verified())
            row.state = "untrusted";
        else if (editor_.file_needs_allow(row.kind == SourceKind::Window ? name_of(row.id) : row.id, asks(declared),
                                          key))
            row.state = "needsAllow";
        else if (losses != lost.end() && losses->second.size() >= std::max<std::size_t>(every, 1))
            row.state = "replaced";
        else
            row.state = "on";
    };
    const auto fault = [this](Listed& row) {
        for (const auto& [id, w] : windows_) {
            const std::string of = w.kind == SourceKind::Window ? "windows/" + w.id : w.file;
            if (row.problem.empty() && of == row.id && w.state.fault) row.problem = w.state.fault->message;
        }
    };
    std::vector<Listed> out;
    for (const auto& [id, w] : windows_) {
        if (w.kind != SourceKind::Window || (!w.text && w.problem.empty())) continue;
        Listed row;
        row.id = "windows/" + w.id;
        row.path = w.path;
        row.kind = w.kind;
        row.title = resolve(w.title.is_null() ? w.head.title : w.title, w.id);
        row.problem = w.problem;
        row.rights = rights(w.declared);
        fault(row);
        state(row, w.declared, w.key, 1);
        out.push_back(std::move(row));
    }
    for (const auto& [id, f] : extensions_) {
        Listed row;
        row.id = id;
        row.path = "tools/" + id + ".js";
        row.kind = f.kind;
        row.problem = f.problem;
        row.rights = rights(f.declared);
        std::size_t every = 1;
        if (f.extension) {
            row.title = resolve(f.extension->title, name_of(id));
            if (f.kind == SourceKind::Action) {
                row.targets = f.extension->where;
                every = std::set<std::string>(row.targets.begin(), row.targets.end()).size();
            } else {
                for (const ControlTarget& t : f.extension->targets) add_once(row.targets, target_key(t));
                if (f.kind == SourceKind::Control) every = row.targets.size();
            }
        }
        if (row.title.empty()) row.title = name_of(id);
        fault(row);
        state(row, f.declared, f.key, every);
        out.push_back(std::move(row));
    }
    for (const auto& [id, f] : editors_) {
        Listed row;
        row.id = id;
        row.path = "tools/" + id + ".js";
        row.kind = f.kind;
        row.problem = f.problem;
        if (const auto refused = kindProblems_.find(id); row.problem.empty() && refused != kindProblems_.end())
            row.problem = refused->second;
        row.rights = rights(f.declared);
        if (f.editor) {
            row.title = resolve(f.editor->title, f.editor->name);
            row.targets = f.editor->endings;
        }
        if (row.title.empty()) row.title = name_of(id);
        fault(row);
        state(row, f.declared, f.key, row.targets.size());
        out.push_back(std::move(row));
    }
    std::sort(out.begin(), out.end(), [](const Listed& a, const Listed& b) { return a.path < b.path; });
    return out;
}

std::uint64_t ProjectWindows::list_revision() const {
    // The files, on and off and the choices move extensionsRevision_. The rest moves on its own, and is looked at here
    // without building anything.
    const std::hash<std::string> text;
    std::uint64_t key = extensionsRevision_;
    const auto mix = [&key](std::uint64_t value) { key ^= value + 0x9e3779b97f4a7c15ull + (key << 6) + (key >> 2); };
    mix(text(editor_.projectDir_));
    mix(std::uint64_t(verified()));
    mix(editor_.shell_->strings().generation());
    if (const auto let = editor_.windowAllowances_.find(editor_.projectDir_); let != editor_.windowAllowances_.end())
        for (const auto& [id, allowed] : let->second.keys) {
            mix(text(id));
            mix(text(allowed));
        }
    for (const auto& [id, w] : windows_) {
        mix(std::hash<Json>{}(w.title));
        if (!w.state.fault) continue;
        mix(text(id));
        mix(text(w.state.fault->message));
    }
    for (const auto& [id, why] : kindProblems_) {
        mix(text(id));
        mix(text(why));
    }
    return key;
}

const ProjectWindows::Overview& ProjectWindows::overview() {
    if (const std::uint64_t now = list_revision(); overviewAt_ != now) {
        overviewAt_ = now;
        overview_ = {listed(), conflicts()};
    }
    return overview_;
}

const std::map<std::string, std::vector<std::string>, std::less<>>& ProjectWindows::contested_endings() {
    if (contestedAt_ != extensionsRevision_) {
        contestedAt_ = extensionsRevision_;
        contested_.clear();
        for (const auto& [id, f] : editors_)
            if (usable(f))
                for (const std::string& ending : f.editor->endings) add_once(contested_[ending], name_of(id));
        std::erase_if(contested_, [](const auto& each) { return each.second.size() < 2; });
    }
    return contested_;
}

bool ProjectWindows::choose(const std::string& group, const std::string& key, const std::string& name) {
    // It writes factoria.json: an agent needs the right to.
    if (const std::optional<Actor> by = acting(); by && !by->caps.has(Capability::WriteProject)) {
        editor_.notify("Choosing which file is used writes factoria.json, which this agent may not.", 2);
        return false;
    }
    const std::string path = fs::path_to_utf8(fs::path_from_utf8(editor_.projectDir_) / "factoria.json");
    const auto failed = [this](const std::string& why) {
        editor_.notify("The choice was not saved: " + why, 2);
        return false;
    };
    const auto bytes = fs::read_bytes(path);
    if (!bytes.ok()) return failed(bytes.error().message);
    const std::string raw(bytes->begin(), bytes->end());
    const bool bom = raw.starts_with("\xEF\xBB\xBF");
    const auto patched =
        patch_json_text(bom ? raw.substr(3) : raw, {{{"editor", "chosenExtensions", group, key}, Json(name)}}, path);
    if (!patched.ok()) return failed(patched.error().message);
    const std::string out = (bom ? std::string("\xEF\xBB\xBF") : std::string()) + *patched;
    if (const auto written = fs::write_bytes(path, out.data(), out.size()); !written.ok())
        return failed(written.error().message);
    chosen_[group + "/" + key] = name;
    ++extensionsRevision_;
    if (group == "editors") {
        // A tab with nothing unsaved goes to the editor that opens its file now.
        for (const auto& [id, w] : windows_)
            if (w.tab && w.tab->name != name && !(w.tab->loaded && w.tab->document.dirty()) &&
                to_lower(w.tab->file).ends_with(key))
                reopen_.emplace_back(id, name);
        reconcile_ = true;
    }
    editor_.project_files_changed();
    look_again();
    editor_.shell_->ui().invalidate();
    return true;
}

void ProjectWindows::declare_choice(const std::string& group, const std::string& key,
                                    const std::vector<std::string>& names, const toolui::Text& says) {
    if (names.size() < 2 || choice_made(group, key, names)) return;
    toolui::Ui& ui = editor_.shell_->ui();
    std::string node = "two-" + group + "-" + key;
    std::replace(node.begin(), node.end(), '/', '.');  // '/' ends a step of a node's id
    ui.keyed(node);
    toolui::LabelProps words;
    words.text = says;
    words.wrap = true;
    words.dim = true;
    toolui::label(ui, "says", words);
    toolui::Layout row;
    row.direction = toolui::Direction::Row;
    row.gap = toolui::Space::X4;
    row.wrap = true;
    ui.row("choose", row);
    for (const std::string& name : names) {
        toolui::ButtonProps use;
        use.name = said("Use " + name, "Usar " + name);
        if (toolui::button(ui, name, use).clicked) choose(group, key, name);
    }
    ui.close();
    ui.close();
}

void register_editor_extensions_command(CommandRegistry& registry, Editor* editor) {
    CommandInfo info;
    info.name = "editor.extensions";
    info.category = "editor";
    info.readOnly = true;
    info.summary = "What the project adds to the editor (tools/), how each file is and which of two is used.";
    info.description =
        "Returns {trusted, extensions: [{id, kind, file, title, for, state, problem?, rights}], conflicts: [{group, "
        "key, files, used, chosen}]}. kind: window, control (Inspector), action, drawing (scene), fileEditor. state: "
        "on, off (turned off by the person), failed (problem says why), untrusted, needsAllow (runs with what an agent "
        "gets until the person allows it), replaced (another file answers what it is for). Two files for one thing: "
        "the "
        "one factoria.json editor.chosenExtensions.<group>.<key> names is used, else the first by name; group is "
        "inspector, actions, scene or editors. Press Reload, Turn off and Use in Settings > Editor extensions with "
        "editor.ui.press. Example: editor.extensions {}.";
    info.inputSchema = Json::parse(R"({"type":"object","properties":{},"additionalProperties":false})");
    registry.add(info, [editor](const Json&) -> Json {
        if (!editor)
            throw CommandError("unavailable", "editor.extensions works on an open editor window: there is none here.",
                               "Open the editor (`factoria edit`) and call it from its AI chat.");
        return editor->editor_extensions();
    });
    declare_command_capabilities(registry, {{"editor.extensions", CapabilitySet{Capability::Read}}});
}

Json Editor::editor_extensions() {
    Json files = Json::array(), conflicts = Json::array();
    ProjectWindows* host = projectDir_.empty() ? nullptr : projectWindows_.get();
    if (host) {
        for (const ProjectWindows::Listed& row : host->listed()) {
            const char* kind = row.kind == SourceKind::Window    ? "window"
                               : row.kind == SourceKind::Control ? "control"
                               : row.kind == SourceKind::Action  ? "action"
                               : row.kind == SourceKind::Scene   ? "drawing"
                                                                 : "fileEditor";
            Json out = {{"id", row.id},       {"kind", kind},       {"file", row.path},    {"title", row.title},
                        {"for", row.targets}, {"state", row.state}, {"rights", row.rights}};
            if (!row.problem.empty()) out["problem"] = row.problem;
            files.push_back(std::move(out));
        }
        for (const ProjectWindows::Conflict& c : host->conflicts())
            conflicts.push_back(
                {{"group", c.group}, {"key", c.key}, {"files", c.names}, {"used", c.used}, {"chosen", c.chosen}});
    }
    return Json{
        {"trusted", host && host->verified()}, {"extensions", std::move(files)}, {"conflicts", std::move(conflicts)}};
}

}  // namespace fa::editor
