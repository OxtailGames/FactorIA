// The project's controls of the Inspector (tools/inspector/<name>.js, docs/EXTENDING_EDITOR.md): which file answers a
// component of the selection, what it is given, what stands while it has no tree, and its writes, which are the
// Inspector's own edit. The files, the trust, the rights and the runtime are those of the project's windows
// (project_windows.cpp); a control is one more of their entries, "inspector/<name>@<target>", with no panel.
#include <algorithm>
#include <cmath>
#include <set>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/platform/app.h"
#include "fa/scene/components.h"
#include "fa/tooling/json_patch.h"
#include "fa/toolui/data.h"
#include "fa/toolui/widgets/basic.h"
#include "inspector_model.h"
#include "project_windows.h"
#include "shell.h"

namespace fa::editor {

namespace {

constexpr double kControlLate = 0.1;     // a tree of the last selection stands this long while the next one is made
constexpr double kControlUnused = 60.0;  // a control nothing declared for this long is stopped
constexpr std::size_t kMaxControls = 8;
constexpr double kBusy = 0.5;               // "still working" and Stop after this
constexpr std::size_t kWholeValues = 4096;  // a longer array or map stays the summary the Inspector reads
constexpr std::size_t kMaxProps = 1000;     // properties of a script compared across a selection
constexpr const char* kPlainSetting = "inspectorPlain";
constexpr std::string_view kKeyPrefix = "insp:ctl:";

toolui::Text said(std::string en, std::string es) {
    return toolui::Text::localized(Json{{"en", std::move(en)}, {"es", std::move(es)}});
}

std::string stem_of(const std::string& fileId) { return fileId.substr(fileId.find('/') + 1); }

// A key of `for` as part of a node id and of a name: no '/', which ends a step of an id.
std::string flat(std::string key) {
    std::replace(key.begin(), key.end(), '/', '.');
    return key;
}

// The default drawer of the field a "field" node names, while a control's tree is declared (the kinds are function
// pointers).
thread_local const std::function<void(std::string_view)>* drawingField = nullptr;

void declare_field(toolui::DataNode& node) {
    toolui::Layout stacked;
    stacked.gap = toolui::Space::X4;
    node.ui.column(node.key, stacked);
    const bool data = node.ui.declaring_data();
    node.ui.set_declaring_data(false);  // what happens in a default drawer is the Inspector's, not the code's
    if (drawingField) (*drawingField)(node.key);
    node.ui.set_declaring_data(data);
    node.ui.close();
}

const toolui::KindTable& control_kinds() {
    static const toolui::KindTable table = [] {
        toolui::KindTable out = toolui::KindTable::standard();
        toolui::KindSpec field;
        field.name = "field";
        field.doc = "The Inspector's own editor of one field (or script property): \"id\" is its name.";
        field.declare = &declare_field;
        out.add(std::move(field));
        return out;
    }();
    return table;
}

InspectorRow* row_of_field(InspectorBlock& block, std::string_view name) {
    for (InspectorRow& row : block.rows)
        if (row.field->name == name) return &row;
    return nullptr;
}

// The script every selected entity runs, "": the block is not Script's or they run different ones.
std::string one_script(ControlSurface& surface, InspectorBlock& block, const World& world) {
    if (block.type->name != "Script") return {};
    InspectorRow* row = row_of_field(block, "path");
    if (!row) return {};
    surface.control_model().read(world, block, *row);
    return !row->mix.mixed && row->value.is_string() ? row->value.get<std::string>() : std::string();
}

// How many entries the summary of a long array or a big map says it has, 0: it is the value.
std::size_t summarised(const Json& value) {
    if (!value.is_object() || value.size() != 1) return 0;
    const auto it = value.find("$elements") != value.end() ? value.find("$elements") : value.find("$keys");
    return it != value.end() && it->is_number_unsigned() ? it->get<std::size_t>() : 0;
}

const Json* props_of(const World& world, Entity e) {
    const Script* script = world.get<Script>(e);
    return script && script->props.is_object() ? &script->props : nullptr;
}

std::uint64_t mixed_in(std::uint64_t seed, std::uint64_t value) {
    return seed ^ (value + 0x9e3779b97f4a7c15ull + (seed << 6) + (seed >> 2));
}

}  // namespace

bool ProjectWindows::plain(const std::string& component) const {
    const Json& settings = editor_.shell_->store().settings();
    const auto list = settings.find(kPlainSetting);
    if (list == settings.end() || !list->is_array()) return false;
    return std::any_of(list->begin(), list->end(),
                       [&](const Json& v) { return v.is_string() && v.get<std::string>() == component; });
}

void ProjectWindows::show_plain(const std::string& component, bool on) {
    const Json& settings = editor_.shell_->store().settings();
    Json list = Json::array();
    if (const auto was = settings.find(kPlainSetting); was != settings.end() && was->is_array())
        for (const Json& v : *was)
            if (v.is_string() && v.get<std::string>() != component) list.push_back(v);
    if (on) list.push_back(component);
    editor_.shell_->store().set_setting(kPlainSetting, std::move(list));
    editor_.shell_->ui().invalidate();
}

ProjectWindows::Candidates ProjectWindows::controls_of(ControlSurface& surface, InspectorBlock& block) const {
    Candidates out;
    const std::string& type = block.type->name;
    std::optional<std::string> script;
    for (const auto& [id, file] : extensions_) {
        if (file.kind != SourceKind::Control || !file.text || !file.problem.empty() || !file.extension) continue;
        for (const ControlTarget& target : file.extension->targets) {
            std::string key;
            if (!target.is_script()) {
                if (target.component != type) continue;
                key = target.field.empty() ? type : type + "." + target.field;
            } else {
                if (type != "Script") continue;
                if (!script) script = one_script(surface, block, editor_.world());
                if (target.script != *script) continue;
                key = target.prop.empty() ? target.script : target.script + "#" + target.prop;
            }
            std::vector<const File*>& files = out[key];
            if (files.empty() || files.back() != &file) files.push_back(&file);
        }
    }
    return out;
}

std::string ProjectWindows::control_menu(ControlSurface& surface, InspectorBlock& block) const {
    if (extensions_.empty() || controls_of(surface, block).empty()) return {};
    return plain(block.type->name) ? "project" : "plain";
}

ProjectWindows::Window& ProjectWindows::control_for(const std::string& component, const std::string& target,
                                                    bool script, const std::vector<const File*>& files) {
    const File* pick = files.front();
    if (const auto choice = chosen_.find(target); choice != chosen_.end())
        for (const File* f : files)
            if (stem_of(f->id) == choice->second) pick = f;
    const std::string id = pick->id + "@" + target;
    Window& w = windows_[id];
    if (!w.control) {
        w.id = id;
        w.file = pick->id;
        w.kind = SourceKind::Control;
        w.path = "tools/" + pick->id + ".js";
        w.control = std::make_unique<ControlState>();
        w.control->component = component;
        w.control->target = target;
        w.control->script = script;
        const std::size_t at = script ? target.find('#') : target.find('.');
        if (at != std::string::npos) w.control->field = target.substr(at + 1);
        File copy = *pick;
        apply(w, copy);
    }
    return w;
}

void ProjectWindows::declare_choice(const std::string& target, const std::vector<const File*>& files) {
    if (files.size() < 2) return;
    const auto choice = chosen_.find(target);
    if (choice != chosen_.end() &&
        std::any_of(files.begin(), files.end(), [&](const File* f) { return stem_of(f->id) == choice->second; }))
        return;
    toolui::Ui& ui = editor_.shell_->ui();
    ui.keyed("two-" + flat(target));
    std::string names;
    for (const File* f : files) names += (names.empty() ? "" : ", ") + stem_of(f->id) + ".js";
    toolui::LabelProps says;
    says.text = said("Two controls for " + target + " (" + names + "): the first by name is used.",
                     "Hay varios controles para " + target + " (" + names + "): se usa el primero por nombre.");
    says.wrap = true;
    says.dim = true;
    toolui::label(ui, "says", says);
    toolui::Layout row;
    row.direction = toolui::Direction::Row;
    row.gap = toolui::Space::X4;
    row.wrap = true;
    ui.row("choose", row);
    for (const File* f : files) {
        const std::string name = stem_of(f->id);
        toolui::ButtonProps use;
        use.name = said("Use " + name, "Usar " + name);
        if (toolui::button(ui, name, use).clicked) choose_control(target, name);
    }
    ui.close();
    ui.close();
}

void ProjectWindows::choose_control(const std::string& target, const std::string& name) {
    // It writes factoria.json: an agent needs the right to.
    if (const std::optional<Actor> by = acting(); by && !by->caps.has(Capability::WriteProject)) {
        editor_.notify("Choosing between two controls writes factoria.json, which this agent may not.", 2);
        return;
    }
    const std::string path = fs::path_to_utf8(fs::path_from_utf8(editor_.projectDir_) / "factoria.json");
    const auto failed = [&](const std::string& why) { editor_.notify("The choice was not saved: " + why, 2); };
    const auto bytes = fs::read_bytes(path);
    if (!bytes.ok()) return failed(bytes.error().message);
    const std::string raw(bytes->begin(), bytes->end());
    const bool bom = raw.starts_with("\xEF\xBB\xBF");
    const auto patched =
        patch_json_text(bom ? raw.substr(3) : raw, {{{"editor", "inspectorControls", target}, Json(name)}}, path);
    if (!patched.ok()) return failed(patched.error().message);
    const std::string out = (bom ? std::string("\xEF\xBB\xBF") : std::string()) + *patched;
    if (const auto written = fs::write_bytes(path, out.data(), out.size()); !written.ok())
        return failed(written.error().message);
    chosen_[target] = name;
    editor_.project_files_changed();
    look_again();
    editor_.shell_->ui().invalidate();
}

void ProjectWindows::control_context(ControlSurface& surface, InspectorBlock& block, Window& w) {
    ControlState& c = *w.control;
    InspectorModel& model = surface.control_model();
    const World& world = editor_.world();
    std::uint64_t signature = model.rebuilds();
    for (InspectorRow& row : block.rows) {
        model.read(world, block, row);
        signature = mixed_in(mixed_in(signature, row.readAt), row.mixAt);
    }
    const bool gesture = surface.control_gesture().starts_with(kKeyPrefix);
    const bool other = c.of != model.target();
    if (c.context && !other && !c.resend && signature == c.signature) return;
    c.signature = signature;
    c.resend = false;
    if (!c.schema) c.schema = std::make_shared<const Json>(type_json_schema(*block.type));

    Json values = Json::object(), mixed = Json::array(), ids = Json::array();
    const std::vector<Entity>& entities = model.entities();
    const Entity primary = entities.empty() ? kNullEntity : entities.front();
    if (c.script) {
        const Json* first = primary ? props_of(world, primary) : nullptr;
        if (first) values = *first;
        std::set<std::string> differ;
        const std::size_t count = std::min(entities.size(), kInspectorMixSlice);
        for (std::size_t i = 1; i < count && differ.size() < kMaxProps; ++i) {
            const Json* props = props_of(world, entities[i]);
            for (const auto& item : values.items())
                if (!props || !props->contains(item.key()) || (*props)[item.key()] != item.value())
                    differ.insert(item.key());
            if (!props) continue;
            for (const auto& item : props->items())
                if (!values.contains(item.key()) && differ.size() < kMaxProps) differ.insert(item.key());
        }
        for (const std::string& name : differ) mixed.push_back(name);
    } else {
        const void* data = primary ? world.get(primary, *block.type) : nullptr;
        for (const InspectorRow& row : block.rows) {
            const std::size_t count = summarised(row.value);
            values[row.field->name] =
                data && count > 0 && count <= kWholeValues ? field_to_json(*row.field, data) : row.value;
            if (row.mix.mixed) mixed.push_back(row.field->name);
        }
    }
    for (std::size_t i = 0; i < model.ids().size() && i < kInspectorMixSlice; ++i) ids.push_back(model.ids()[i]);
    Json body = {{"component", c.component}, {"values", std::move(values)}, {"mixed", std::move(mixed)},
                 {"ids", std::move(ids)},    {"schema", *c.schema},         {"gesture", gesture}};
    if (c.context && !other) {
        Json was = *c.context;
        was.erase("seq");
        if (was == body) return;
    }
    const std::uint64_t seq = ++contexts_;
    if (other || !c.context) {
        // A selection passed over before its tree was made was never on screen: the one that is stays the one before.
        if (c.context && c.shownContext >= c.since)
            c.before = {std::move(c.ids), c.context, editor_.scene_path(), c.since};
        c.since = seq;
        c.of = model.target();
        c.ids = model.ids();
        c.pendingSince = -1.0;
        c.previewKey.clear();
    }
    body["seq"] = seq;
    c.context = std::make_shared<const Json>(std::move(body));
    if (!w.runtime) return;  // it is given what there is when it starts
    w.runtime->send({"", "context", *c.context, false, load_cause(w)});
    if (w.busySince < 0.0) w.busySince = editor_.time_;
    editor_.wake_in(kBusy, "project windows");
}

bool ProjectWindows::control_declare(ControlSurface& surface, InspectorBlock& block, Window& w,
                                     const DrawField& field) {
    toolui::Ui& ui = editor_.shell_->ui();
    ControlState& c = *w.control;
    c.usedAt = editor_.time_;
    w.node.clear();
    const std::string key = "ctl-" + stem_of(w.file) + "-" + flat(c.target);
    const auto line = [&ui](const char* id, toolui::Text text) {
        toolui::LabelProps props;
        props.text = std::move(text);
        props.wrap = true;
        props.dim = true;
        toolui::label(ui, id, props);
    };
    toolui::Layout stacked;
    stacked.gap = toolui::Space::X4;
    bool stands = false;
    ui.column(key, stacked);
    const std::string name = "insp:ctl:" + c.target;
    surface.control_named(name, ui.child_id("tree"));
    if (!verified()) {
        close(w);
        line("untrusted", said(w.path + " does not run: this project is not trusted.",
                               w.path + " no corre: este proyecto no es de confianza."));
    } else {
        if (needs_allow(w)) declare_allow(w);
        control_context(surface, block, w);
        if (!w.runtime) {
            start(w);
            w.busySince = editor_.time_;
            editor_.wake_in(kBusy, "project windows");
        }
        const double now = editor_.time_;
        if (w.state.fault) {
            c.shown.reset();
            line("fault", toolui::Text::literal(w.state.fault->text()));
            toolui::ButtonProps again;
            again.name = said("Start again", "Empezar de nuevo");
            again.icon = toolui::Icon::Refresh;
            surface.control_named(name + ":restart", ui.child_id("restart"));
            if (toolui::button(ui, "restart", again).clicked) w.runtime->reload(source(w), load_cause(w));
        } else {
            if (w.state.tree && w.state.context >= c.since) {
                c.shown = w.state.tree;
                c.shownRevision = (w.generation << 40) + w.state.revision + 1;
                c.shownContext = w.state.context;
            }
            const bool fresh = c.shown && c.shownContext >= c.since;
            if (fresh)
                c.pendingSince = -1.0;
            else if (c.pendingSince < 0.0)
                c.pendingSince = now;
            const bool busy = w.busySince >= 0.0 && now - w.busySince >= kBusy;
            if (busy) {
                line("working", said("The control is still working...", "El control sigue trabajando..."));
                toolui::ButtonProps stop;
                stop.name = said("Stop", "Parar");
                stop.icon = toolui::Icon::Stop;
                surface.control_named(name + ":stop", ui.child_id("stop"));
                if (toolui::button(ui, "stop", stop).clicked) w.runtime->stop();
            }
            const bool late = !fresh && now - c.pendingSince >= kControlLate;
            if (c.shown && !late) {
                // The last tree while the next one is made, so that moving through a selection does not flash.
                w.node = ui.child_id("tree");
                ui.column("tree", stacked);
                drawingField = &field;
                toolui::build_from_data(ui, *c.shown, control_kinds(), c.shownRevision);
                drawingField = nullptr;
                ui.close();
                stands = true;
                if (!fresh) editor_.wake_in(c.pendingSince + kControlLate - now, "project windows");
            } else if (c.shown && !busy) {
                line("late", said("The control has not answered yet: the plain fields meanwhile.",
                                  "El control aún no ha respondido: mientras, los campos normales."));
            }
        }
    }
    ui.close();
    return stands;
}

bool ProjectWindows::inspector_rows(ControlSurface& surface, InspectorBlock& block, std::span<InspectorRow* const> rows,
                                    const DrawRow& draw) {
    if (extensions_.empty()) return false;  // a project with no control costs the Inspector this
    const std::string type = block.type->name;
    const Candidates found = controls_of(surface, block);
    if (found.empty() || plain(type)) return false;
    const std::string script = one_script(surface, block, editor_.world());
    const bool scripted = !script.empty() && std::any_of(found.begin(), found.end(), [&](const auto& f) {
        return f.first == script || f.first.starts_with(script + "#");
    });
    // The controls of one field (or property of the script), by its name, and the one of the whole.
    std::map<std::string, std::string, std::less<>> single;  // name -> key
    std::string whole;
    for (const auto& [key, files] : found) {
        if (key == type) {
            if (whole.empty()) whole = key;
        } else if (!script.empty() && key == script) {
            whole = key;
        } else if (!script.empty() && key.starts_with(script + "#")) {
            single.emplace(key.substr(script.size() + 1), key);
        } else if (key.starts_with(type + ".")) {
            single.emplace(key.substr(type.size() + 1), key);
        }
    }
    const bool wholeIsScript = !script.empty() && whole == script;
    const DrawField field = [&](std::string_view name) {
        if (scripted)
            if (InspectorRow* props = row_of_field(block, "props"); props && !row_of_field(block, name)) {
                draw(*props, [name](std::string_view k) { return k == name; });
                return;
            }
        if (InspectorRow* row = row_of_field(block, name)) draw(*row, {});
    };
    const auto control = [&](const std::string& key) {
        const std::vector<const File*>& files = found.at(key);
        const bool isScript = !script.empty() && key.starts_with(script);
        declare_choice(key, files);
        return control_declare(surface, block, control_for(type, key, isScript, files), field);
    };

    // The whole first; what it covers goes, the rest is drawn under it as always.
    std::set<std::string, std::less<>> covered;
    bool everything = false;
    if (!whole.empty() && control(whole)) {
        const Window& w = control_for(type, whole, wholeIsScript, found.at(whole));
        const auto file = extensions_.find(w.file);
        if (file != extensions_.end() && file->second.extension && file->second.extension->fields)
            covered.insert(file->second.extension->fields->begin(), file->second.extension->fields->end());
        else
            everything = true;
    }
    for (InspectorRow* row : rows) {
        const std::string& name = row->field->name;
        if (wholeIsScript && name == "props") {
            std::set<std::string, std::less<>> taken = covered;
            for (const auto& [prop, key] : single)
                if (control(key)) taken.insert(prop);
            if (everything) continue;
            if (taken.empty())
                draw(*row, {});
            else
                draw(*row, [&taken](std::string_view k) { return !taken.contains(k); });
            continue;
        }
        if (!wholeIsScript) {
            if (everything || covered.contains(name)) continue;
            if (scripted && name == "props") {
                std::set<std::string, std::less<>> taken;
                for (const auto& [prop, key] : single)
                    if (!row_of_field(block, prop) && control(key)) taken.insert(prop);
                if (taken.empty())
                    draw(*row, {});
                else
                    draw(*row, [&taken](std::string_view k) { return !taken.contains(k); });
                continue;
            }
        }
        if (const auto one = single.find(name); !wholeIsScript && one != single.end() && control(one->second)) continue;
        draw(*row, {});
    }
    return true;
}

bool ProjectWindows::control_event(Window& w, const std::string& path, const std::string& event) {
    ControlState& c = *w.control;
    ControlSurface* surface = editor_.control_surface();
    if (!surface) return false;
    if (c.shownContext < c.since || surface->control_model().target() != c.of) {
        // A tree of the selection before: what was typed in it is written where it was typed, and the rest is of
        // nothing that is selected.
        const bool known = c.shownContext >= c.since || (c.before.context && c.shownContext >= c.before.since);
        if (event == "commit" && known) return true;
        if (event == "commit" || event == "cancel") w.gestures.erase(path);
        return false;
    }
    if (event == "commit") c.previewOver = true;
    if (event == "cancel") {
        if (const auto going = w.gestures.find(path); going != w.gestures.end()) c.cancelled = going->second;
        if (!c.wroteKey.empty() && surface->control_gesture() == c.wroteKey) surface->control_done(c.wroteKey, true);
        c.wroteKey.clear();
        c.previewKey.clear();
        c.resend = true;
    }
    return true;
}

void ProjectWindows::end_control_gesture(Window& w) {
    ControlState& c = *w.control;
    ControlSurface* surface = editor_.engine_ ? editor_.control_surface() : nullptr;
    if (surface && !c.wroteKey.empty() && surface->control_gesture() == c.wroteKey)
        surface->control_done(c.wroteKey, !c.previewKey.empty());
    c.wroteKey.clear();
    c.previewKey.clear();
    c.previewOver = false;
    c.resend = true;
}

CommandResult ProjectWindows::control_command(Window& w, std::uint64_t step, std::size_t actor, const Json& args) {
    CommandResult r;
    const auto refuse = [&r](const char* code, std::string message, std::string hint) {
        r.error = Json{{"code", code}, {"message", std::move(message)}, {"hint", std::move(hint)}};
        return r;
    };
    ControlState& c = *w.control;
    ControlSurface* surface = editor_.control_surface();
    // What came too late or at a bad moment is no mistake of the code: nothing is written, and the control goes on.
    const auto drop = [&r](const char* why) {
        r.ok = true;
        r.result = Json{{"dropped", why}};
        return r;
    };
    if (step == c.cancelled) return drop("cancelled");
    const auto seqAt = args.find("context");
    const std::uint64_t seq =
        seqAt != args.end() && seqAt->is_number_unsigned() ? seqAt->get<std::uint64_t>() : std::uint64_t(0);
    const auto previewAt = args.find("preview");
    const bool preview = previewAt != args.end() && previewAt->is_boolean() && previewAt->get<bool>();
    if (!surface) return drop("selection_changed");
    const auto field = args.find("field");
    if (field == args.end() || !field->is_string() || field->get<std::string>().empty())
        return refuse("bad_args", "ctx.set takes the name of a field and its value", "Write ctx.set(\"speed\", 3).");
    const std::string name = field->get<std::string>();
    std::string target = name, prop;
    const auto value = args.find("value");
    if (seq < c.since || surface->control_model().target() != c.of) {
        // Its entities are no longer the selection: a write is still of them, a preview has nothing to show.
        const bool here = seq >= c.since;
        if (preview || (!here && (!c.before.context || seq < c.before.since || c.before.scene != editor_.scene_path())))
            return drop("selection_changed");
        const TypeInfo* type = TypeRegistry::global().find(c.component);
        if (type && !type->field(name)) {
            if (!c.script) {
                std::vector<std::string> names;
                for (const FieldInfo& each : type->fields) names.push_back(each.name);
                return refuse("unknown_field", c.component + " has no field \"" + name + "\"",
                              did_you_mean(name, names));
            }
            target = "props";
            prop = name;
        }
        const ScriptCodeScope code;  // the project's code writes, never the person
        const std::string why =
            surface->control_write_to(here ? c.ids : c.before.ids, std::string(kKeyPrefix) + std::to_string(step),
                                      c.component, target, prop, value == args.end() ? Json() : *value);
        if (!why.empty()) return refuse("refused", why, "");
        r.ok = true;
        r.result = Json::object();
        return r;
    }
    InspectorBlock* block = nullptr;
    for (InspectorBlock& b : surface->control_model().blocks())
        if (b.type->name == c.component) block = &b;
    if (!block) return refuse("selection_changed", "the selection has no " + c.component, "Select one that has it.");
    if (c.script && !row_of_field(*block, name)) {
        target = "props";
        prop = name;
    }
    const InspectorRow* row = row_of_field(*block, target);
    if (!row) {
        std::vector<std::string> names;
        for (const InspectorRow& each : block->rows) names.push_back(each.field->name);
        return refuse("unknown_field", c.component + " has no field \"" + name + "\"", did_you_mean(name, names));
    }
    if (!row->readOnly.empty()) return refuse("read_only", name + " cannot be edited: " + row->readOnly, "");
    const std::string going = surface->control_gesture();
    if (c.previewKey != going) c.previewKey.clear();
    // A person's gesture is never cut by an agent, nor made longer: a preview of theirs is theirs.
    const bool theirs = !c.previewKey.empty() && !c.agentPreview;
    if (actor > 0 && theirs) return drop("busy");
    if (actor == 0 && c.agentPreview) c.previewKey.clear();
    const std::string key = c.previewKey.empty() ? std::string(kKeyPrefix) + std::to_string(step) : c.previewKey;
    if (actor > 0 && !going.empty() && going != key) return drop("busy");
    std::string why;
    {
        const ScriptCodeScope code;  // the project's code writes, never the person
        why = surface->control_write(key, c.component, target, prop, value == args.end() ? Json() : *value);
    }
    c.wroteKey = key;
    c.previewKey = preview ? key : std::string();
    c.agentPreview = preview && actor > 0;
    if (!preview) c.previewOver = false;
    c.resend = true;
    editor_.shell_->ui().invalidate();
    if (!why.empty()) return refuse("refused", why, "");
    r.ok = true;
    r.result = Json::object();
    return r;
}

void ProjectWindows::controls_frame() {
    ControlSurface* surface = editor_.control_surface();
    std::size_t count = 0;
    for (auto it = windows_.begin(); it != windows_.end();) {
        Window& w = it->second;
        if (!w.control) {
            ++it;
            continue;
        }
        ControlState& c = *w.control;
        if (w.state.fault) {
            w.gestures.clear();  // its tree is gone, and what was going on in it
            if (!c.wroteKey.empty()) end_control_gesture(w);
        }
        // A drag that previewed and ended with no write leaves what there was.
        if (c.previewOver && (!w.runtime || w.runtime->idle()) && w.gestures.empty()) {
            if (!c.previewKey.empty()) end_control_gesture(w);
            c.previewOver = false;
        }
        // The gesture of its writes is over once its code is done and no drag or typing goes on in its tree.
        if (surface && !c.wroteKey.empty() && c.previewKey.empty() && surface->control_gesture() == c.wroteKey &&
            (!w.runtime || w.runtime->idle()) && w.gestures.empty()) {
            surface->control_done(c.wroteKey, false);
            c.wroteKey.clear();
        }
        if (editor_.time_ - c.usedAt > kControlUnused) {
            close(w);
            it = windows_.erase(it);
            continue;
        }
        ++count;
        ++it;
    }
    while (count > kMaxControls) {
        auto oldest = windows_.end();
        for (auto it = windows_.begin(); it != windows_.end(); ++it)
            if (it->second.control &&
                (oldest == windows_.end() || it->second.control->usedAt < oldest->second.control->usedAt))
                oldest = it;
        // What the Inspector just declared stays: more than the cap on screen is not thrashed.
        if (oldest == windows_.end() || editor_.time_ - oldest->second.control->usedAt < 1.0) break;
        close(oldest->second);
        windows_.erase(oldest);
        --count;
    }
}

}  // namespace fa::editor
