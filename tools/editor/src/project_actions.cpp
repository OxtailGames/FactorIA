// A project's own actions (tools/actions/<name>.js): which of them are offered for what is selected, and running one.
// The file, its runtime, its rights and its Undo are those of the project's windows (project_windows.h).
#include <algorithm>
#include <functional>

#include "editor_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "project_windows.h"

namespace fa::editor {

using toolui::operator""_k;
namespace menus = toolui::menus;

namespace {

constexpr double kBusyAfter = 0.5;   // seconds before the status bar says an action is still at it
constexpr double kUnusedFor = 60.0;  // seconds after which the runtime of an action that does nothing ends

std::string_view stem_of_action(std::string_view id) { return id.substr(id.find('/') + 1); }

toolui::Text words(const char* en, const char* es) { return toolui::Text::localized(Json{{"en", en}, {"es", es}}); }

bool contains(const std::vector<std::string>& list, std::string_view value) {
    return std::find(list.begin(), list.end(), value) != list.end();
}

// Every part of a `when` that is given holds for `target`.
bool matches(const ActionWhen& when, const ActionTarget& target, bool playing, const World& world) {
    if (when.playing && *when.playing != playing) return false;
    const std::size_t count = when.of_files() || target.files ? target.paths.size() : target.ids.size();
    if (when.countMin && count < std::size_t(*when.countMin)) return false;
    if (when.countMax && count > std::size_t(*when.countMax)) return false;
    if (when.of_files()) {
        if (target.paths.empty()) return false;
        const std::shared_ptr<const FileKinds> kinds = file_kinds();
        for (const std::string& path : target.paths) {
            if (!when.fileKinds.empty() && !contains(when.fileKinds, file_type_of(*kinds, path))) return false;
            if (!when.path.empty() && !glob_match(when.path, path)) return false;
        }
    }
    if (!when.of_entities()) return true;
    if (target.ids.empty()) return false;
    std::vector<const TypeInfo*> all, any;
    for (const std::string& name : when.all) all.push_back(TypeRegistry::global().find(name));
    for (const std::string& name : when.any) any.push_back(TypeRegistry::global().find(name));
    for (const std::string& id : target.ids) {
        const Entity e = world.find_by_id(id);
        if (e.is_null()) return false;
        const auto has = [&](const TypeInfo* type) { return type && world.get(e, *type); };
        if (!std::all_of(all.begin(), all.end(), has)) return false;
        if (!any.empty() && std::none_of(any.begin(), any.end(), has)) return false;
        if (!when.script.empty()) {
            const Script* script = world.get<Script>(e);
            if (!script || script->path != when.script) return false;
        }
    }
    return true;
}

}  // namespace

std::string ProjectWindows::action_title(const Window& w) const {
    const std::string_view stem = stem_of_action(w.file);
    const auto file = extensions_.find(w.file);
    if (file == extensions_.end() || !file->second.extension || file->second.extension->title.is_null())
        return std::string(stem);
    const Json& title = file->second.extension->title;
    return std::string(editor_.shell_->strings().resolve(
        title.is_string() ? toolui::Text::literal(title.get<std::string>()) : toolui::Text::localized(title)));
}

ActionTarget ProjectWindows::selection_target() const {
    ActionTarget out;
    out.ids = editor_.selection().ids();
    if (!editor_.projBrowser_.selected.empty()) out.paths = {editor_.projBrowser_.selected};
    return out;
}

const std::vector<std::string>& ProjectWindows::offered(std::string_view where, const ActionTarget& target) {
    // Worked out again only when what it depends on is another: a menu or a search that is drawn reads the answer.
    std::uint64_t key = 1469598103934665603ull;
    const auto mix = [&key](std::uint64_t value) { key = (key ^ value) * 1099511628211ull; };
    mix(extensionsRevision_);
    mix(editor_.selection_.revision());
    mix(editor_.world().scene_generation());
    mix(editor_.world().revision());
    mix(editor_.world().entity_count());
    mix(std::uint64_t(editor_.play_state()));
    mix(file_kinds_revision());
    mix(target.files ? 1 : 2);
    mix(target.ids.size());
    for (const std::string& id : target.ids) mix(std::hash<std::string>{}(id));
    for (const std::string& path : target.paths) mix(std::hash<std::string>{}(path));
    Offered& out = offered_[std::string(where)];
    if (out.key == key) return out.ids;
    out.key = key;
    out.ids.clear();
    for (const auto& [id, file] : extensions_) {
        if (file.kind != SourceKind::Action || !usable(file)) continue;
        if (contains(file.extension->where, where) &&
            matches(file.extension->when, target, editor_.play_state() != PlayState::Edit, editor_.world()))
            out.ids.push_back(id);
    }
    // Of two with one title offered together, the chosen one, or the first by name.
    std::map<std::string, std::vector<std::string>> titled;
    for (const std::string& id : out.ids)
        titled[title_key(extensions_.find(id)->second)].emplace_back(stem_of_action(id));
    out.rivals.clear();
    for (const auto& [title, names] : titled) {
        if (names.size() < 2) continue;
        const std::string used = winner("actions", title, names);
        const bool chosen = choice_made("actions", title, names);
        for (const std::string& name : names) {
            if (name == used) continue;
            std::erase(out.ids, "actions/" + name);
            if (!chosen) out.rivals["actions/" + used].push_back(name);
        }
    }
    return out.ids;
}

std::vector<menus::Item> ProjectWindows::action_items(std::string_view where, const ActionTarget& target) {
    std::vector<menus::Item> out;
    if (extensions_.empty() || !editor_.engine_) return out;
    for (const std::string& id : offered(where, target)) {
        const std::string name = "action:" + std::string(stem_of_action(id));
        const auto going = windows_.find(id);
        const bool runs = going != windows_.end() && going->second.runtime && !going->second.runtime->idle();
        Window named;
        named.file = id;
        menus::Item item =
            menus::action(action_title(named), [this, id, target] { run_action(id, target); }, !runs && verified());
        item.key = item.atName = name;
        if (runs)
            item.reason = std::string(editor_.shell_->strings().resolve(words("It is still running.", "Aún sigue.")));
        else if (!item.enabled)
            item.reason = std::string(editor_.shell_->strings().resolve(
                words("The project is not trusted.", "El proyecto no es de confianza.")));
        out.push_back(std::move(item));
        // Two with its title and none chosen: said under it, with an entry to take each other one instead.
        const auto& rivals = offered_[std::string(where)].rivals;
        const auto others = rivals.find(id);
        if (others == rivals.end()) continue;
        const std::string title = title_key(extensions_.find(id)->second);
        for (const std::string& other : others->second) {
            menus::Item use = menus::action(std::string(editor_.shell_->strings().resolve(toolui::Text::localized(
                                                Json{{"en", "Two called \"" + title + "\": use " + other + ".js"},
                                                     {"es", "Dos se llaman «" + title + "»: usar " + other + ".js"}}))),
                                            [this, title, other] { choose("actions", title, other); });
            use.key = use.atName = "action-use:" + other;
            out.push_back(std::move(use));
        }
    }
    return out;
}

void ProjectWindows::run_action(const std::string& id, ActionTarget target) {
    const auto file = extensions_.find(id);
    if (file == extensions_.end() || !file->second.text || !file->second.problem.empty() || !verified() || off(id))
        return;
    Window& w = windows_[id];
    if (w.id.empty()) {
        w.id = w.file = id;
        w.kind = SourceKind::Action;
        w.path = "tools/" + id + ".js";
    }
    if (w.runtime && !w.runtime->idle()) return;
    if (!w.runtime || !w.text || w.key != file->second.key) {
        File copy = file->second;
        apply(w, copy);
        close(w);
        start(w);
    }
    if (needs_allow(w)) ask_.insert(id);
    Json value{{"ids", std::move(target.ids)}, {"paths", std::move(target.paths)}};
    w.runtime->send({"", "run", std::move(value), false, cause(w, ++steps_, acting())});
    w.busySince = w.ranAt = editor_.time_;
    editor_.wake_in(kBusyAfter, "project windows");  // to say so if it is still at it then
    editor_.shell_->ui().invalidate();
}

void ProjectWindows::actions_frame() {
    for (auto it = windows_.begin(); it != windows_.end();) {
        Window& w = it->second;
        if (w.kind != SourceKind::Action) {
            ++it;
            continue;
        }
        if (w.runtime && w.state.fault) {
            // The log has where; the person who pressed is told what.
            if (!w.state.fault->stoppedByPerson) editor_.notify(action_title(w) + ": " + w.state.fault->message, 2);
            close(w);
            editor_.shell_->ui().invalidate();
        }
        if ((!w.runtime || w.runtime->idle()) && editor_.time_ - w.ranAt > kUnusedFor) {
            close(w);
            ask_.erase(w.id);
            it = windows_.erase(it);
            continue;
        }
        ++it;
    }
}

void ProjectWindows::declare_actions_status() {
    toolui::Ui& ui = editor_.shell_->ui();
    const auto button = [&ui](const std::string& key, toolui::Text name) {
        toolui::ButtonProps props;
        props.name = std::move(name);
        props.layout.height = 20.0f;
        return toolui::button(ui, key, props).clicked;
    };
    const auto label = [&ui](const std::string& key, toolui::Text text) {
        toolui::LabelProps props;
        props.text = std::move(text);
        props.font = toolui::FontStep::Small;
        props.layout.shrink = 1.0f;
        toolui::label(ui, key, props);
    };
    for (auto& [id, w] : windows_) {
        if (w.kind != SourceKind::Action) continue;
        const std::string stem(stem_of_action(id));
        if (w.runtime && w.busySince >= 0.0 && editor_.time_ - w.busySince >= kBusyAfter) {
            const std::string title = action_title(w);
            label("busy-" + stem,
                  toolui::Text::localized(Json{{"en", title + ": working..."}, {"es", title + ": trabajando..."}}));
            if (button("stop-" + stem, words("Stop", "Parar"))) w.runtime->stop();
        }
        if (ask_.contains(id) && w.text && needs_allow(w)) {
            const std::string title = action_title(w);
            label("asks-" + stem,
                  toolui::Text::localized(Json{{"en", title + " changed and asks for more than an agent gets."},
                                               {"es", title + " ha cambiado y pide más de lo que tiene un agente."}}));
            if (button("allow-" + stem, words("Allow", "Permitir"))) {
                if (acting()) continue;  // only a person says yes, and the question stays for them
                allow(w);
                ask_.erase(id);
                break;
            }
        }
    }
}

}  // namespace fa::editor
