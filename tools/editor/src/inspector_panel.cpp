// Inspector panel: the selection, built from reflection on the engine's own toolkit. What is shown is InspectorModel's,
// how it looks is declare_inspector's (inspector_view.h) and each value's widget is a drawer's (inspector_drawers.h); this
// file is what they ask the editor. A change is a `scene.set_component` call through Editor::edit_command, the path the
// Console and the AI use: one undo step per gesture, none when the gesture left everything as it was, and a value the
// command refuses (out of range...) changes nothing and its message shows under the field.
#include <algorithm>
#include <cmath>
#include <format>

#include "editor_internal.h"
#include "fa/core/palette.h"
#include "fa/core/strings.h"
#include "fa/scene/bone_attachment.h"
#include "fa/scene/mesh_store.h"
#include "fa/tooling/material_presets.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/ui/ui.h"
#include "inspector_view.h"
#include "project_browser_model.h"
#include "project_windows.h"
#include "shell.h"

namespace fa::editor {

namespace {

using toolui::literal_text;
using toolui::operator""_k;

const toolui::TextLook kSmall{.font = toolui::FontStep::Small, .wrap = true};

toolui::Layout stacked() {
    toolui::Layout l;
    l.gap = toolui::Space::X4;
    l.grow = 1.0f;
    l.minWidth = 0.0f;
    return l;
}

toolui::Layout wrapped_row() {
    toolui::Layout l;
    l.direction = toolui::Direction::Row;
    l.gap = toolui::Space::X4;
    l.wrap = true;
    l.align = toolui::Align::Center;
    return l;
}

// What the panel shows of a number: compared with what a widget gives back, so that a number the user did not touch does
// not count as edited.
Json as_shown(Json v) {
    if (v.is_array())
        for (Json& n : v)
            if (n.is_number_float()) n = inspector_number(n.get<double>(), false);
    return v;
}

}  // namespace

// The toolkit's Inspector: what it remembers, and the editor as the view and the drawers ask it.
struct InspectorPanel final : InspectorViewHost, ControlSurface {
    explicit InspectorPanel(Editor& editor) : ed(editor) {
        add_builtin_drawers(drawers);
        add_drawers();
        add_sections();
    }

    Editor& ed;
    InspectorModel model;
    InspectorViewState view;
    InspectorDrawers drawers;

    // The selection, primary first, read again when it changes.
    std::vector<std::string> ids;
    std::uint64_t idsAt = ~std::uint64_t{0};
    std::string target;  // InspectorModel::target() of what is shown
    std::uint64_t syncedFrame = ~std::uint64_t{0};
    // In Play the world changes every frame: it is read ten times a second, and at once after an edit.
    double readAt = -1e9;
    std::uint64_t listAt = 0, generationAt = 0;
    std::uint64_t overridesAt = ~std::uint64_t{0}, overridesRebuild = 0;
    bool overridesOn = false;

    // What the last build declared, for the autotest and the agents.
    struct Named {
        std::string name, node;
        bool enabled = true;  // false: shown to be read, whatever its node takes (the entity's id)
    };
    std::vector<Named> names;
    std::vector<toolui::menus::Item> menus;

    // What a field of an entity held before the edit that is going on.
    struct Held {
        std::string id, component, field;
        Json value;
    };

    // The edit that is going on: from the first change of a value to the widget saying it is over.
    struct Gesture {
        std::string key;  // of edit_command; "": none
        std::string component, field;
        std::optional<std::size_t> element;  // of an array: that one alone is written
        std::size_t depth = 0;               // undo_depth() before it
        // What tells whether the scene is unsaved by this gesture alone: the mark before it, the edit count after its
        // last write, and whether anything else edited or saved the scene in between.
        bool dirtyBefore = false, others = false, wrote = false;
        std::uint64_t edits = 0;
        std::vector<Held> before;
    };
    Gesture gesture;

    std::pair<std::string, Json> clipboard;  // (component, its values)

    AssetChoices assets;

    EntityChoices entityChoices;

    std::string bonesFor;
    double bonesAt = -1e9;
    std::vector<toolui::DropOption> boneOptions;
    std::string bonesError;
    std::uint64_t bonesRevision = 0;

    std::uint64_t physicalAt = ~std::uint64_t{0};
    std::string physicalNote;

    bool recording() const { return ed.at_recording() || !ed.inspScrollTo_.empty(); }
    bool wants_names() const override { return recording(); }

    Entity primary() const { return model.ids().empty() ? kNullEntity : ed.world().find_by_id(model.ids().front()); }
    bool single() const { return model.ids().size() == 1; }

    void redraw() {
        readAt = -1e9;
        model.stale();
        ed.shell_->ui().invalidate();
    }

    // ---- what is read before the view is declared

    void sync() {
        World& w = ed.world();
        // One gesture is one undo step however long the pointer rests in the middle of it.
        if (!gesture.key.empty() && ed.lastEditKey_ == gesture.key) ed.lastEditTime_ = ed.time_;
        const Selection& selection = ed.selection_peek();
        if (idsAt != selection.revision()) {
            idsAt = selection.revision();
            end_gesture();
            ids.clear();
            if (!selection.primary().empty()) ids.push_back(selection.primary());
            for (const std::string& id : selection.ids())
                if (id != selection.primary()) ids.push_back(id);
            ed.inspEntity_ = ids.empty()       ? std::string()
                             : ids.size() == 1 ? ids.front()
                                               : "multi:" + ids.front() + ":" + std::to_string(ids.size());
            readAt = -1e9;
        }
        const bool live = ed.play_ != PlayState::Edit;
        const bool due = !live || ed.time_ - readAt >= 0.1 || ed.time_ < readAt || listAt != w.list_revision() ||
                         generationAt != w.scene_generation();
        if (!due) return;
        readAt = ed.time_;
        listAt = w.list_revision();
        generationAt = w.scene_generation();
        model.sync(w, ids, generationAt);
        model.tick(ed.time_, live);
        if (model.target() !=
            target) {  // other entities or another scene: what was of the last ones does not carry over
            end_gesture();
            target = model.target();
            ed.inspErrors_.clear();
            ed.inspJson_.clear();
        }
    }

    // prefab.overrides of the one selected entity, when it may have changed; not while a value is being dragged.
    void overrides() {
        const Entity e = single() ? primary() : kNullEntity;
        if (e && gesture.key.empty()) ed.inspector_prefab_refresh(e);
        const bool on = e && !ed.inspOvRoot_.empty() && ed.inspOvId_ == model.ids().front() && ed.inspOvWhy_.empty();
        if (overridesAt == ed.inspOvAnswers_ && overridesRebuild == model.rebuilds() && overridesOn == on) return;
        overridesAt = ed.inspOvAnswers_;
        overridesRebuild = model.rebuilds();
        overridesOn = on;
        model.set_overrides(on ? ed.inspOv_ : Json());
    }

    // ---- what the drawers ask

    std::span<const toolui::DropOption> asset_options(const std::string& type, bool looked,
                                                      std::uint64_t& revision) override {
        return assets.read(type, ed.projBrowser_, looked, revision);
    }

    std::span<const toolui::DropOption> entities(std::uint64_t& revision) override {
        return entityChoices.read(ed.world(), ed.time_, revision);
    }

    std::string entity_label(const std::string& id) override {
        const World& w = ed.world();
        const Entity e = w.find_by_id(id);
        return e ? tree_label(w.info(e).name, id) : id + " (missing)";
    }

    void show_entity(const std::string& id) override {
        if (ed.world().find_by_id(id)) ed.select_id(id);
    }

    toolui::ColorAt dropper() override { return ed.color_dropper(); }

    void show_asset(const std::string& path) override { ed.show_in_files(path); }

    std::string asset_note(const std::string& type, const std::string& path) override {
        if (type == "mesh" && MeshStore::is_id(path)) {
            const auto* mesh = std::as_const(ed.world()).meshes().find(path);
            if (!mesh)
                return "This procedural mesh no longer exists (destroyed, or its scene was unloaded): a placeholder "
                       "box "
                       "is drawn.";
            return std::format(
                "Procedural mesh: {} vertices, {} triangles, {} submeshes (mesh.save writes it as a .glb)",
                mesh->data.vertex_count(), mesh->data.triangle_count(), mesh->data.submeshes.size());
        }
        if (type != "material") return {};
        if (ed.assetReportAt_ + 0.5 < ed.time_ || ed.assetReport_.is_null()) {
            ed.assetReportAt_ = ed.time_;
            ed.assetReport_ = ed.engine_->renderer() ? ed.engine_->renderer()->asset_report() : Json::object();
        } else if (ed.shell_ && ed.assetReportAt_ < ed.time_) {
            // What the last half second brought is not in it: one more build when it is due, and then none.
            ed.shell_->ui().wake_in(ed.assetReportAt_ + 0.55 - ed.time_);
        }
        const std::string error = material_build_error(ed.assetReport_, path);
        return error.empty() ? error : "Build error: " + error;
    }

    Json full_value(const std::string& component, const std::string& field) override {
        const World& w = ed.world();
        const Entity e = primary();
        const TypeInfo* type = TypeRegistry::global().find(component);
        const void* data = e && type ? w.get(e, *type) : nullptr;
        const FieldInfo* info = data ? type->field(field) : nullptr;
        return info ? field_to_json(*info, data) : Json();
    }

    FieldRange range(const std::string& component, const std::string& field, std::size_t from,
                     std::size_t count) override {
        const World& w = ed.world();
        const Entity e = primary();
        const TypeInfo* type = TypeRegistry::global().find(component);
        const void* data = e && type ? w.get(e, *type) : nullptr;
        const FieldInfo* info = data ? type->field(field) : nullptr;
        return info ? field_range(*info, data, from, count) : FieldRange{};
    }

    Result<Json> material_info(const std::string& path) override {
        const auto& entry = ed.material_info_for(path);
        if (!entry.error.empty()) return Error{entry.error, ""};
        return entry.info;
    }

    void named(const std::string& name, std::string_view node, bool enabled) override {
        if (!recording()) return;
        names.push_back({name, std::string(node), enabled});
        // The note under a Transform that a bone places has a name of its own.
        if (name == "insp:note:Transform" && primary() && std::as_const(ed.world()).bone_frame(primary()))
            names.push_back({"insp:onbone", std::string(node), enabled});
    }
    void menu_declared(const std::vector<toolui::menus::Item>& items) override {
        if (ed.at_recording()) menus.insert(menus.end(), items.begin(), items.end());
    }
    const std::string* error(const std::string& path) const override {
        const auto it = ed.inspErrors_.find(path);
        return it == ed.inspErrors_.end() ? nullptr : &it->second;
    }

    // ---- edits

    Json values_of(const std::string& id, const std::string& component, const std::string& field) const {
        const World& w = ed.world();
        const Entity e = w.find_by_id(id);
        const TypeInfo* type = TypeRegistry::global().find(component);
        const void* data = e && type ? w.get(e, *type) : nullptr;
        const FieldInfo* info = data ? type->field(field) : nullptr;
        return info ? field_to_json(*info, data) : Json();
    }

    // Element `index` of an array field of entity `id`, as JSON: nothing else of the array is read.
    Json element_of(const std::string& id, const std::string& component, const std::string& field,
                    std::size_t index) const {
        const World& w = ed.world();
        const Entity e = w.find_by_id(id);
        const TypeInfo* type = TypeRegistry::global().find(component);
        const void* data = e && type ? w.get(e, *type) : nullptr;
        const FieldInfo* info = data ? type->field(field) : nullptr;
        return info ? field_range(*info, data, index, 1).elements : Json();
    }

    void end_gesture() {
        if (gesture.key.empty()) return;
        // Nothing is different from how it was: the step the gesture made says nothing.
        const bool same = std::all_of(gesture.before.begin(), gesture.before.end(), [&](const Held& b) {
            return (gesture.element ? element_of(b.id, b.component, b.field, *gesture.element)
                                    : values_of(b.id, b.component, b.field)) == b.value;
        });
        if (same && ed.undo_depth() == gesture.depth + 1) {
            ed.undo_.pop_back();
            // The scene is as it was: unsaved only if it was, or something else touched it (a save keeps its mark).
            if (!gesture.others && gesture.edits == ed.sceneEdits_ && ed.dirty_) ed.dirty_ = gesture.dirtyBefore;
        }
        end_gesture_now();
    }

    void end_gesture_now() {
        if (ed.lastEditKey_ == gesture.key) ed.lastEditKey_.clear();
        gesture = {};
        model.hold_mixes(false);
        ed.shell_->ui().invalidate();
        ed.inspOvStale_ = true;
    }

    void edit(const std::string& component, const std::string& field, const InspectorChange& change) override {
        if (change.value && !model.ids().empty()) {
            if (change.element)
                write_element(component, field, *change.element, *change.value);
            else
                write(component, field, *change.value, change.parts);
        }
        if (change.done) end_gesture();
    }

    // Starts the undo step of the gesture of `key`, unless it is the one under way.
    void begin_gesture(const std::string& key, const std::string& component, const std::string& field,
                       std::optional<std::size_t> element) {
        if (gesture.key == key) {
            add_before(component, field);
            return;
        }
        end_gesture();
        ed.lastEditKey_.clear();  // a new gesture is its own step, however soon after the last one
        gesture.key = key;
        gesture.component = component;
        gesture.field = field;
        gesture.element = element;
        gesture.depth = ed.undo_depth();
        gesture.dirtyBefore = ed.dirty_;
        gesture.edits = ed.sceneEdits_;
        model.hold_mixes(true);
        for (const std::string& id : model.ids())
            gesture.before.push_back(
                {id, component, field,
                 element ? element_of(id, component, field, *element) : values_of(id, component, field)});
    }

    // A control may write several fields in one gesture: what each held before is remembered too.
    void add_before(const std::string& component, const std::string& field) {
        if (gesture.element) return;
        for (const Held& held : gesture.before)
            if (held.component == component && held.field == field) return;
        for (const std::string& id : model.ids())
            gesture.before.push_back({id, component, field, values_of(id, component, field)});
    }

    // Before a write of the gesture: an edit or a save since its last one is somebody else's.
    void watch_others() {
        const bool saved = gesture.wrote && !ed.dirty_;
        if (ed.sceneEdits_ != gesture.edits || saved) gesture.others = true;
    }

    // What a write to each of the selected entities came to.
    void wrote(const std::string& path, std::size_t done, const std::string& err) {
        if (done == model.ids().size())
            ed.inspErrors_.erase(path);
        else if (model.ids().size() == 1)
            ed.inspErrors_[path] = err;
        else if (done == 0)
            ed.inspErrors_[path] = err + " Nothing was changed.";
        else  // the entities before the refused one were written (one undo step covers them)
            ed.inspErrors_[path] = std::format("{} Changed {} of {} entities.", err, done, model.ids().size());
        gesture.wrote = true;
        gesture.edits = ed.sceneEdits_;
        ed.lastEditTime_ = ed.time_;
        redraw();
    }

    // One element of an array, on each of the selected entities: the arrays are not read, and undo keeps the element.
    void write_element(const std::string& component, const std::string& field, std::size_t index, const Json& value) {
        const std::string path = component + "." + field;
        const std::string key = "insp:" + model.ids().front() + ":" + path + "[" + std::to_string(index) + "]";
        begin_gesture(key, component, field, index);
        watch_others();
        std::string err;
        std::size_t done = 0;
        for (const std::string& id : model.ids()) {
            const Json args = Json::object(
                {{"id", id}, {"component", component}, {"field", field}, {"index", index}, {"value", value}});
            if (!ed.edit_command(key, "scene.set_element", args, &err).ok) break;
            ++done;
        }
        wrote(path, done, err);
    }

    // `under`: the key of the gesture, of a project's control; "": the field's own.
    void write(const std::string& component, const std::string& field, const Json& value, std::uint32_t parts,
               const std::string& under = {}) {
        const std::string path = component + "." + field;
        const std::string key = under.empty() ? "insp:" + model.ids().front() + ":" + path : under;
        begin_gesture(key, component, field, std::nullopt);
        watch_others();
        const bool whole = !under.empty();  // a control says what the field is, on every entity
        const bool params = !material_field_of_params(field).empty() && value.is_object();
        const bool several = model.ids().size() > 1;
        const Json shown = as_shown(values_of(model.ids().front(), component, field));
        std::vector<bool> forced;
        for (std::uint32_t i = 0; i < 16 && parts != 0; ++i) forced.push_back((parts & (1u << i)) != 0);
        std::string err;
        std::size_t done = 0;
        // Several entities are written by one call, checked once and undone as one step. While the Animation panel
        // records, each call becomes a key, one entity at a time.
        const bool batch = several && !ed.anim_recording();
        Json list = Json::array();
        for (const std::string& id : model.ids()) {
            Json next = value;
            if (!params && several && !whole) {
                next = multi_edit_value(values_of(id, component, field), shown, value, forced);
            } else if (!params && parts != 0 && value.is_array()) {
                const Json now = values_of(id, component, field);
                for (std::size_t i = 0; i < next.size() && i < now.size(); ++i)
                    if (i >= forced.size() || !forced[i]) next[i] = now[i];
            }
            if (batch) {
                if (params) {  // the whole value each entity ends with, so later writes of the drag replace it
                    Json full = values_of(id, component, field);
                    if (!full.is_object()) full = Json::object();
                    full.merge_patch(value);
                    next = std::move(full);
                }
                list.push_back(Json::object({{"id", id}, {"fields", Json::object({{field, std::move(next)}})}}));
                continue;
            }
            if (!ed.edit_command(key, "scene.set_component", field_edit_args(id, component, field, next, params), &err)
                     .ok)
                break;
            ++done;
        }
        if (batch) {
            const Json args = Json::object({{"component", component}, {"entities", std::move(list)}});
            if (ed.edit_command(key, "scene.set_components", args, &err).ok) done = model.ids().size();
        }
        // Every entity now has what was written: of a vector, the numbers the user changed.
        std::uint32_t equal = 0;
        if (value.is_array() && shown.is_array())
            for (std::size_t i = 0; i < value.size() && i < shown.size() && i < 16; ++i)
                if ((parts & (1u << i)) != 0 || value[i] != shown[i]) equal |= 1u << i;
        if (done == model.ids().size() && !whole && !value.is_object() && (!value.is_array() || equal != 0))
            model.written(component, field, equal);
        if (done == model.ids().size() && whole && !params) model.written(component, field, 0);
        wrote(path, done, err);
    }

    // ---- the project's controls (project_controls.cpp)

    bool project_rows(InspectorBlock& block, std::span<InspectorRow* const> rows,
                      const ProjectWindows::DrawRow& draw) override {
        return ed.projectWindows_ && ed.projectWindows_->inspector_rows(*this, block, rows, draw);
    }

    std::string control_menu(InspectorBlock& block) override {
        return ed.projectWindows_ ? ed.projectWindows_->control_menu(*this, block) : std::string();
    }

    InspectorModel& control_model() override { return model; }
    std::string control_gesture() const override { return gesture.key; }
    void control_named(const std::string& name, const std::string& node) override { named(name, node, true); }

    std::string control_write(const std::string& key, const std::string& component, const std::string& field,
                              const std::string& prop, const Json& value) override {
        if (model.ids().empty()) return "nothing is selected";
        std::string refused;
        const std::string path = component + "." + field;
        ed.inspErrors_.erase(path);
        if (prop.empty())
            write(component, field, value, 0, key);
        else
            write_prop(component, field, prop, value, key);
        if (const auto it = ed.inspErrors_.find(path); it != ed.inspErrors_.end()) refused = it->second;
        return refused;
    }

    void control_done(const std::string& key, bool cancel) override {
        if (gesture.key != key) return;
        if (cancel && ed.undo_depth() == gesture.depth + 1) {
            const bool restore = !gesture.others && gesture.edits == ed.sceneEdits_;
            const bool dirty = gesture.dirtyBefore;
            end_gesture_now();
            ed.step_scene(false);
            ed.redo_.clear();
            if (restore) ed.dirty_ = dirty;
            redraw();
            return;
        }
        if (cancel && ed.play_state() != PlayState::Edit) {  // Play keeps no steps: each field gets back what it held
            const std::vector<Held> before = std::move(gesture.before);
            end_gesture_now();
            for (const Held& held : before)
                if (!held.value.is_null())
                    ed.edit_command(key, "scene.set_component",
                                    field_edit_args(held.id, held.component, held.field, held.value, false), nullptr);
            redraw();
            return;
        }
        end_gesture();
    }

    std::string control_write_to(const std::vector<std::string>& entities, const std::string& key,
                                 const std::string& component, const std::string& field, const std::string& prop,
                                 const Json& value) override {
        std::string err;
        for (const std::string& id : entities) {
            const Json now = values_of(id, component, field);
            if (now.is_null()) continue;  // the entity, or its component, is gone
            Json next = value;
            if (!prop.empty()) {
                next = now.is_object() ? now : Json::object();
                if (value.is_null())
                    next.erase(prop);
                else
                    next[prop] = value;
            }
            if (next == now) continue;
            if (!ed.edit_command(key, "scene.set_component", field_edit_args(id, component, field, next, false), &err)
                     .ok)
                return err;
        }
        redraw();
        return {};
    }

    // One property of a map field (a script's props), on each selected entity: its other properties stay its own.
    void write_prop(const std::string& component, const std::string& field, const std::string& prop, const Json& value,
                    const std::string& key) {
        const std::string path = component + "." + field;
        begin_gesture(key, component, field, std::nullopt);
        watch_others();
        const bool batch = model.ids().size() > 1 && !ed.anim_recording();
        Json list = Json::array();
        std::string err;
        std::size_t done = 0;
        for (const std::string& id : model.ids()) {
            Json next = values_of(id, component, field);
            if (!next.is_object()) next = Json::object();
            if (value.is_null())
                next.erase(prop);
            else
                next[prop] = value;
            if (batch) {
                list.push_back(Json::object({{"id", id}, {"fields", Json::object({{field, std::move(next)}})}}));
                continue;
            }
            if (!ed.edit_command(key, "scene.set_component", field_edit_args(id, component, field, next, false), &err)
                     .ok)
                break;
            ++done;
        }
        if (batch) {
            const Json args = Json::object({{"component", component}, {"entities", std::move(list)}});
            if (ed.edit_command(key, "scene.set_components", args, &err).ok) done = model.ids().size();
        }
        wrote(path, done, err);
    }

    void add_component(const std::string& type) override {
        end_gesture();
        const TypeInfo* info = TypeRegistry::global().find(type);
        if (!info) return;
        const World& w = ed.world();
        std::vector<std::string> lacking;
        for (const std::string& id : model.ids())
            if (const Entity e = w.find_by_id(id); e && !w.get(e, *info)) lacking.push_back(id);
        const std::string key = "insp:add:" + std::to_string(ed.uiFrame_);  // one undo step for all of them
        std::string err;
        std::size_t done = 0;
        for (const std::string& id : lacking) {
            if (!ed.edit_command(key, "scene.set_component",
                                 Json::object({{"id", id}, {"component", type}, {"fields", Json::object()}}), &err)
                     .ok) {
                ed.notify(
                    toolui::Text(
                        single() ? toolui::TextKey("editor.inspector.say.couldNotAdd"_k)
                                 : toolui::TextKey("editor.inspector.say.couldNotAddTo"_k),
                        Json{{"type", type}, {"id", id}, {"error", err}, {"done", done}, {"number", lacking.size()}}),
                    2);
                break;
            }
            ++done;
        }
        if (done > 0) {
            std::erase(view.recent, type);
            view.recent.insert(view.recent.begin(), type);
            if (view.recent.size() > 6) view.recent.resize(6);
        }
        redraw();
    }

    // The fields of a component that a person may write.
    static bool writable(const TypeInfo& type, const FieldInfo& f) {
        return !f.readOnly && inspector_shows(f) && !(type.name == "EntityInfo" && f.name == "id");
    }

    bool can_paste(const std::string& type) const override { return clipboard.first == type; }

    void component_action(const std::string& type, std::string_view action) override {
        end_gesture();
        const TypeInfo* info = TypeRegistry::global().find(type);
        const Entity e = primary();
        if (!info || !e) return;
        if (action == "plain" || action == "project") {  // the project's control of this component, off and back on
            if (ed.projectWindows_) ed.projectWindows_->show_plain(type, action == "plain");
        } else if (action == "revert" || action == "apply") {
            ed.inspector_prefab_edit("prefab." + std::string(action), model.ids().front(), type, "");
        } else if (action == "copy") {
            const Json all = component_to_json(ed.world(), e, *info, true, false);
            Json values = Json::object();
            for (const FieldInfo& f : info->fields)
                if (writable(*info, f) && all.contains(f.name)) values[f.name] = all[f.name];
            clipboard = {type, std::move(values)};
        } else {
            const std::string key = "insp:" + std::string(action) + ":" + std::to_string(ed.uiFrame_);
            std::string command = "scene.set_component";
            Json args = Json::object({{"component", type}});
            if (action == "remove") {
                command = "scene.remove_component";
            } else if (action == "reset") {
                Json fields = Json::object();
                for (const FieldInfo& f : info->fields)
                    if (writable(*info, f)) fields[f.name] = nullptr;
                args["fields"] = std::move(fields);
                args["merge"] = true;  // null with merge puts a field back to its default
            } else if (action == "paste" && can_paste(type)) {
                args["fields"] = clipboard.second;
            } else {
                return;
            }
            std::string err;
            std::size_t done = 0;
            for (const std::string& id : model.ids()) {
                args["id"] = id;
                if (!ed.edit_command(key, command, args, &err).ok) {
                    const bool removing = action == "remove", resetting = action == "reset";
                    const toolui::TextKey one = removing    ? toolui::TextKey("editor.inspector.say.couldNotRemove"_k)
                                                : resetting ? toolui::TextKey("editor.inspector.say.couldNotReset"_k)
                                                            : toolui::TextKey("editor.inspector.say.couldNotPaste"_k);
                    const toolui::TextKey some = removing ? toolui::TextKey("editor.inspector.say.couldNotRemoveSome"_k)
                                                 : resetting
                                                     ? toolui::TextKey("editor.inspector.say.couldNotResetSome"_k)
                                                     : toolui::TextKey("editor.inspector.say.couldNotPasteSome"_k);
                    ed.notify(toolui::Text(
                                  single() ? one : some,
                                  Json{{"type", type}, {"error", err}, {"done", done}, {"number", model.ids().size()}}),
                              2);
                    break;
                }
                ++done;
            }
            ed.inspErrors_.clear();
        }
        ed.inspOvStale_ = true;
        redraw();
    }

    void field_action(const std::string& component, const std::string& field, std::string_view action) override {
        end_gesture();
        if (model.ids().empty()) return;
        ed.inspector_prefab_edit("prefab." + std::string(action), model.ids().front(), component, field);
        redraw();
    }

    std::string component_note(const std::string& type) override {
        const Entity e = primary();
        if (type != "Transform" || !single() || !e) return {};
        const World& w = ed.world();
        toolui::Ui& ui = ed.shell_->ui();
        if (w.bone_frame(e)) return ui.strings().resolve("editor.inspector.onBone"_k);
        const Vec2 slot = w.ui_layout_offset(e);
        if (slot.x != 0.0f || slot.y != 0.0f) return ui.strings().resolve("editor.inspector.byLayout"_k);
        return {};
    }

    // ---- the widgets the panel adds to a field or a component

    static bool button(InspectorHost& host, toolui::Ui& ui, const std::string& key, toolui::Text text,
                       const std::string& name, toolui::Text tip, bool enabled = true, toolui::Text reason = {}) {
        toolui::ButtonProps p;
        p.name = std::move(text);
        p.tooltip = std::move(tip);
        p.enabled = enabled;
        p.reason = std::move(reason);
        host.named(name, ui.child_id(key), enabled);
        return toolui::button(ui, key, p).clicked;
    }

    // The default widget of a field with `more` under it.
    void field_and_more(const std::string& what, std::function<void(InspectorField&)> more) {
        drawers.add(what, [this, more = std::move(more)](InspectorField& f) {
            f.ui.column("with", stacked());
            InspectorChange out = draw_default_field(f);
            if (single() && primary()) more(f);
            f.ui.close();
            return out;
        });
    }

    void motion_button(toolui::Ui& ui, InspectorHost& host, int transition, bool all) {
        const Entity e = primary();
        const World& w = ed.world();
        const FxPreview& p = ed.fxPreview_;
        const std::string name = fx_motion_transition_name(transition);
        const bool playing = p.kind == FxPreview::Kind::Motion && p.id == model.ids().front() &&
                             p.transition == transition && p.all == all;
        const bool editing = ed.play_ == PlayState::Edit;
        bool has = false;
        if (editing && all) {
            bool targets[2] = {false, false};
            fx_motion_targets(w, e, targets);
            has = targets[transition];
        } else if (editing) {
            has = ui_motion_preview_length(w, e, transition) > 0.0f;
        }
        toolui::Text reason = "editor.inspector.previewRunning"_k;
        if (editing && all) {
            reason = "editor.inspector.previewAllNone"_k;
        } else if (editing) {
            const Json preset = values_of(model.ids().front(), "UiMotion", name);
            reason = preset.is_string() && preset.get<std::string>() != "none"
                         ? toolui::Text("editor.inspector.previewNoTime"_k)
                         : toolui::Text("editor.inspector.previewNoPreset"_k);
        }
        const toolui::Text label = playing           ? toolui::Text("editor.inspector.stopPreview"_k)
                                   : !all            ? toolui::Text("editor.inspector.preview"_k)
                                   : transition == 0 ? toolui::Text("editor.inspector.previewAllAppear"_k)
                                                     : toolui::Text("editor.inspector.previewAllLeave"_k);
        const toolui::Text tip = playing ? toolui::Text("editor.inspector.previewStopTip"_k)
                                 : all   ? toolui::Text("editor.inspector.previewAllTip"_k)
                                         : toolui::Text("editor.inspector.previewTip"_k);
        const std::string at = std::string(all ? "insp:motion:previewall:" : "insp:motion:preview:") + name;
        if (button(host, ui, (all ? "all-" : "one-") + name, label, at, tip, has || playing, reason)) {
            if (playing)
                ed.fx_preview_stop();
            else
                ed.fx_preview_start_motion(e, transition, all);
            ui.invalidate();
        }
    }

    void draw_clips(InspectorField& f) {
        const Sprite* sprite = std::as_const(ed.world()).get<Sprite>(primary());
        if (!sprite || sprite->texture.empty()) {
            f.ui.text("clips", "editor.inspector.clipNoSprite"_k, kSmall);
            return;
        }
        const auto sheet = assets::sheet(sprite->texture);
        if (!sheet || sheet->clips.empty()) {
            f.ui.text("clips",
                      toolui::Text("editor.inspector.say.hasNoClipsInAssets"_k, Json{{"texture", sprite->texture}}),
                      kSmall);
            return;
        }
        f.ui.text("clips", "editor.inspector.clips"_k, kSmall);
        const std::string now = f.value.is_string() ? f.value.get<std::string>() : std::string();
        f.ui.row("clip-buttons", wrapped_row());
        for (const assets::SheetClip& c : sheet->clips) {
            const toolui::Text tip = toolui::Text("editor.inspector.say.framesToAtFps"_k,
                                                  Json{{"firstFrame", c.firstFrame},
                                                       {"lastFrame", c.lastFrame},
                                                       {"fps", c.fps},
                                                       {"loop", c.loop ? ", loops" : ", plays once"}});
            if (button(f.host, f.ui, "clip-" + c.name, literal_text(c.name), "insp:SpriteAnimator.clip:" + c.name,
                       tip) &&
                c.name != now) {
                InspectorChange change;
                change.value = c.name;
                change.done = true;
                edit("SpriteAnimator", "clip", change);
            }
        }
        f.ui.close();
    }

    void read_bones(Entity skinned) {
        const World& w = ed.world();
        const std::string of = std::string(w.id_of(skinned)) + "|" + skinned_model_path(w, skinned);
        if (of == bonesFor && ed.time_ - bonesAt < 2.0 && ed.time_ >= bonesAt) return;
        bonesFor = of;
        bonesAt = ed.time_;
        ++bonesRevision;
        boneOptions.clear();
        bonesError.clear();
        const Result<AttachNames> names_ = model_attach_names(w, skinned);
        if (!names_) {
            bonesError = names_.error().message;
            return;
        }
        const auto group = [&](const char* kind, const toolui::Text& title, const std::vector<std::string>& list) {
            for (const std::string& n : list)  // a socket and a bone may have one name: the key says which
                boneOptions.push_back({.key = kind + n, .name = literal_text(n), .group = title});
        };
        group("s:", "editor.inspector.sockets"_k, names_->sockets);
        group("b:", "editor.inspector.bones"_k, names_->bones);
        group("r:", "editor.inspector.roles"_k, names_->roles);
    }

    InspectorChange draw_bone(InspectorField& f) {
        const World& w = ed.world();
        const Entity e = primary();
        const BoneAttachment* a = single() && e ? w.get<BoneAttachment>(e) : nullptr;
        const Entity skinned = a ? bone_attachment_target(w, e, *a) : kNullEntity;
        if (!skinned || skinned_model_path(w, skinned).empty()) return draw_default_field(f);
        read_bones(skinned);
        const std::string now = f.value.is_string() ? f.value.get<std::string>() : std::string();
        InspectorChange out;
        f.ui.column("bone", stacked());
        toolui::DropDownProps p;
        p.name = "editor.inspector.pickBone"_k;
        p.options = boneOptions;
        p.revision = bonesRevision;
        for (const char* kind : {"s:", "b:", "r:"})
            if (std::any_of(boneOptions.begin(), boneOptions.end(),
                            [&](const toolui::DropOption& o) { return o.key == kind + now; })) {
                p.value = kind + now;
                break;
            }
        if (p.value.empty() && !now.empty()) p.value = "b:" + now;  // shown as missing
        p.enabled = f.enabled;
        p.reason = literal_text(f.reason);
        p.tooltip = literal_text(f.tip);
        f.host.named("insp:" + f.path, f.ui.child_id("v"), f.enabled);
        if (recording()) {
            const std::string rows = f.ui.child_id("v.list") + "/rows/o:";
            for (const toolui::DropOption& o : boneOptions)
                f.host.named("insp:bone:" + o.key.substr(2), rows + o.key, true);
        }
        const auto r = toolui::drop_down(f.ui, "v", p);
        if (r.changed && r.value.size() > 2) {
            out.value = r.value.substr(2);
            out.done = true;
        }
        if (!bonesError.empty()) f.ui.text("error", literal_text(bonesError), kSmall);
        f.ui.close();
        return out;
    }

    void add_drawers() {
        for (int t = 0; fx_motion_transition_name(t)[0] != '\0'; ++t)
            field_and_more(std::string("UiMotion.") + fx_motion_transition_name(t),
                           [this, t](InspectorField& f) { motion_button(f.ui, f.host, t, false); });
        field_and_more("SpriteAnimator.clip", [this](InspectorField& f) { draw_clips(f); });
        field_and_more("Animator.graph", [this](InspectorField& f) {
            if (!f.value.is_string()) return;
            if (button(f.host, f.ui, "open-graph", "editor.inspector.openGraph"_k, "insp:animator:graph",
                       "editor.inspector.openGraphTip"_k)) {
                const std::string graph = f.value.get<std::string>();
                const std::string& id = model.ids().front();
                ed.open_anim_graph(graph, graph.empty() ? id : std::string(), id);
            }
        });
        field_and_more("asset:material", [this](InspectorField& f) {
            if (!f.value.is_string() || !ends_with(f.value.get<std::string>(), ".material.json")) return;
            if (button(f.host, f.ui, "edit-graph", "editor.inspector.editGraph"_k, "insp:material:graph",
                       "editor.inspector.editGraphTip"_k))
                ed.open_graph_document(f.value.get<std::string>());
        });
        drawers.add("BoneAttachment.bone", [this](InspectorField& f) { return draw_bone(f); });

        drawers.add_component("UiMotion", {.body = nullptr, .extra = [this](InspectorComponent& c) {
                                               if (!single() || !primary()) return;
                                               c.ui.row("preview-all", wrapped_row());
                                               motion_button(c.ui, c.host, 0, true);
                                               motion_button(c.ui, c.host, 1, true);
                                               c.ui.close();
                                           }});
        drawers.add_component("Text", {.body = nullptr, .extra = [this](InspectorComponent& c) { reveal_button(c); }});
        drawers.add_component("Light", {.body = nullptr, .extra = [this](InspectorComponent& c) { physical(c); }});
        drawers.add_component("MeshRenderer", {.body = nullptr, .extra = [this](InspectorComponent& c) {
                                                   physical(c);
                                                   if (single()) render_cost(c);
                                               }});
    }

    void reveal_button(InspectorComponent& c) {
        const Entity e = primary();
        if (!single() || !e) return;
        const FxPreview& p = ed.fxPreview_;
        const bool playing = p.kind == FxPreview::Kind::Reveal && p.id == model.ids().front();
        const bool editing = ed.play_ == PlayState::Edit;
        const Json speed = values_of(model.ids().front(), "Text", "revealSpeed");
        const bool can = editing && speed.is_number() && speed.get<double>() > 0.0;
        if (button(c.host, c.ui, "reveal",
                   playing ? toolui::Text("editor.inspector.stopPreview"_k)
                           : toolui::Text("editor.inspector.previewReveal"_k),
                   "insp:text:previewreveal",
                   playing ? toolui::Text("editor.inspector.revealStopTip"_k)
                           : toolui::Text("editor.inspector.revealTip"_k),
                   can || playing,
                   editing ? toolui::Text("editor.inspector.revealNoSpeed"_k)
                           : toolui::Text("editor.inspector.previewRunning"_k))) {
            if (playing)
                ed.fx_preview_stop();
            else
                ed.fx_preview_start_reveal(e);
            c.ui.invalidate();
        }
    }

    // The components of the selection that are `type`, as JSON.
    std::vector<Json> components(const TypeInfo& type) const {
        const World& w = ed.world();
        std::vector<Json> out;
        for (const std::string& id : model.ids())
            if (const Entity e = w.find_by_id(id); e && w.get(e, type))
                out.push_back(component_to_json(w, e, type, true, false));
        return out;
    }

    void apply_preset(const TypeInfo& type, const std::string& preset) {
        end_gesture();
        const World& w = ed.world();
        const std::string key = "insp:physical:" + std::to_string(ed.uiFrame_);  // one undo step for all of them
        const std::string errKey = type.name + ".physical";
        std::string err;
        std::size_t done = 0;
        for (const std::string& id : model.ids()) {
            const Entity e = w.find_by_id(id);
            if (!e || !w.get(e, type)) break;
            const Json args = physical_preset_args(id, type.name, preset, component_to_json(w, e, type, true, false));
            if (args.is_null() || !ed.edit_command(key, "scene.set_component", args, &err).ok) break;
            ++done;
        }
        if (done == model.ids().size())
            ed.inspErrors_.erase(errKey);
        else
            ed.inspErrors_[errKey] = std::format("{} Changed {} of {} entities.", err, done, model.ids().size());
        redraw();
    }

    void physical(InspectorComponent& c) {
        const bool light = c.type.name == "Light";
        toolui::MenuButtonProps menu;
        menu.name = "editor.inspector.physical"_k;
        menu.tooltip = light ? toolui::Text("editor.inspector.physicalLightTip"_k)
                             : toolui::Text("editor.inspector.physicalTip"_k);
        const auto add = [&](const std::string& name, const std::string& kind, const std::string& doc) {
            if (menu.items.empty() || menu.items.back().label != kind) {
                toolui::menus::Item group;
                group.kind = toolui::menus::Item::Kind::Menu;
                group.key = kind;
                group.label = kind;
                group.atName = "insp:physical:" + c.type.name + ":" + kind;
                menu.items.push_back(std::move(group));
            }
            toolui::menus::Item item;
            item.key = name;
            item.label = name;
            item.tooltip = doc;
            item.atName = "insp:physical:" + c.type.name + ":" + name;
            menu.items.back().children.push_back(std::move(item));
        };
        if (light)
            for (const LightPreset& p : light_presets()) add(p.name, p.kind, p.doc);
        else
            for (const MaterialPreset& p : material_presets()) add(p.name, p.kind, p.doc);
        menu_declared(menu.items);
        const std::string key = "physical~" + std::string(c.ui.edit_target());  // a menu of these entities only
        named("insp:physical:" + c.type.name, c.ui.child_id(key), true);
        const auto r = toolui::menu_button(c.ui, key, menu);
        if (!r.chosen.empty()) apply_preset(c.type, r.chosen);
        if (!light) {
            if (physicalAt != model.epoch()) {
                physicalAt = model.epoch();
                physicalNote = physical_preset_note(components(c.type));
            }
            if (!physicalNote.empty()) c.ui.text("physical-note", literal_text(physicalNote), kSmall);
        }
        if (const std::string* why = error(c.type.name + ".physical"))
            c.ui.text("physical-error", literal_text(*why), kSmall);
    }

    // render.material_cost of the entity, as the renderer itself counts it, asked at most twice a second.
    void render_cost(InspectorComponent& c) {
        if (!ed.engine_->renderer() || !ed.engine_->renderer()->initialized()) return;
        const std::string& id = model.ids().front();
        if (ed.renderCostId_ != id || ed.renderCostAt_ + 0.5 < ed.time_ || ed.time_ < ed.renderCostAt_) {
            ed.renderCostId_ = id;
            ed.renderCostAt_ = ed.time_;
            const CommandResult r = ed.engine_->commands().call("render.material_cost", Json::object({{"id", id}}));
            ed.renderCost_ = r.ok ? r.result : Json(nullptr);
        }
        const Json& cost = ed.renderCost_;
        toolui::LabelProps title;
        title.text = "editor.inspector.renderCost"_k;
        title.tooltip = "editor.inspector.renderCostTip"_k;
        title.bold = true;
        named("insp:MeshRenderer:cost", c.ui.child_id("cost"), true);
        toolui::label(c.ui, "cost", title);
        if (!cost.is_object() || !cost.contains("summary") || !cost["summary"].is_string()) {
            c.ui.text("summary", "editor.inspector.notAvailable"_k, kSmall);
            return;
        }
        c.ui.text("summary", literal_text(cost["summary"].get<std::string>()), kSmall);
        if (!cost.contains("features") || !cost["features"].is_array()) return;
        int n = 0;
        for (const Json& f : cost["features"]) {
            if (!f.is_object() || !f.contains("active") || !f["active"].is_boolean() || !f["active"].get<bool>())
                continue;
            toolui::LabelProps feature;
            feature.text = literal_text(
                "- " + (f.contains("name") && f["name"].is_string() ? f["name"].get<std::string>() : std::string("?")));
            if (f.contains("note") && f["note"].is_string())
                feature.tooltip = literal_text(f["note"].get<std::string>());
            feature.font = toolui::FontStep::Small;
            toolui::label(c.ui, "feature-" + std::to_string(n++), feature);
        }
    }

    // ---- the sections above the components: the streamed cell and the prefab of the entity

    void add_sections() {
        InspectorSection cell;
        cell.id = "cell";
        cell.order = -2;
        cell.applies = [](const InspectorSelection& s) { return s.ids.size() == 1; };
        cell.draw = [this](toolui::Ui& ui, InspectorHost& host, const InspectorSelection&) {
            std::string line, warning;
            if (const Entity e = primary()) ed.cells_inspector_lines(e, line, warning);
            if (!line.empty()) ui.text("line", literal_text(line), kSmall);
            if (warning.empty()) return;
            host.named("insp:cell:warning", ui.child_id("warning"), true);
            toolui::LabelProps p;
            p.text = literal_text(warning);
            p.tooltip = "editor.inspector.cellMovesTip"_k;
            p.wrap = true;
            toolui::label(ui, "warning", p);
        };
        drawers.add_section(std::move(cell));

        InspectorSection prefab;
        prefab.id = "prefab";
        prefab.order = -1;
        prefab.applies = [this](const InspectorSelection& s) {
            return s.ids.size() == 1 && !ed.inspOvRoot_.empty() && ed.inspOvId_ == s.ids.front();
        };
        prefab.draw = [this](toolui::Ui& ui, InspectorHost& host, const InspectorSelection& s) {
            prefab_section(ui, host, s.ids.front(), s.playing);
        };
        drawers.add_section(std::move(prefab));
        ed.add_tool_sections(drawers);
        ed.add_level_sections(drawers);
    }

    void prefab_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing) {
        const bool isRoot = ed.inspOvRoot_ == id;
        toolui::LabelProps title;
        title.text = isRoot ? toolui::Text("editor.inspector.say.prefabName"_k, Json{{"prefab", ed.inspOvPrefab_}})
                            : toolui::Text("editor.inspector.say.partOfPrefab"_k,
                                           Json{{"prefab", ed.inspOvPrefab_}, {"root", ed.inspOvRoot_}});
        title.tooltip = "editor.inspector.prefabTip"_k;
        title.bold = true;
        title.wrap = true;
        host.named("insp:prefab", ui.child_id("title"), true);
        toolui::label(ui, "title", title);
        if (!ed.inspOvWhy_.empty()) {
            host.named("insp:prefab:why", ui.child_id("why"), true);
            ui.text("why",
                    toolui::Text("editor.inspector.say.cannotListTheOverrides"_k, Json{{"inspOvWhy", ed.inspOvWhy_}}),
                    kSmall);
            return;
        }
        const int count = prefab_override_count(ed.inspOv_);
        host.named("insp:prefab:count", ui.child_id("count"), true);
        ui.text("count",
                count == 0 ? toolui::Text("editor.inspector.noOverrides"_k)
                           : toolui::Text("editor.inspector.say.override"_k, Json{{"count", count}}),
                kSmall);
        if (const auto removed = prefab_removed_components(ed.inspOv_, id); !removed.empty()) {
            std::string list;
            for (const std::string& n : removed) list += (list.empty() ? "" : ", ") + n;
            toolui::LabelProps gone;
            gone.text = toolui::Text("editor.inspector.say.removedFromThePrefab"_k, Json{{"list", list}});
            gone.tooltip = "editor.inspector.removedTip"_k;
            gone.wrap = true;
            host.named("insp:prefab:removed", ui.child_id("removed"), true);
            toolui::label(ui, "removed", gone);
        }
        ui.row("buttons", wrapped_row());
        if (button(host, ui, "revert", "editor.inspector.revertAll"_k, "insp:prefab:revert",
                   isRoot ? toolui::Text("editor.inspector.revertAllRootTip"_k)
                          : toolui::Text("editor.inspector.revertAllTip"_k),
                   count != 0, "editor.inspector.nothingOverridden"_k)) {
            end_gesture();
            ed.inspector_prefab_edit("prefab.revert", id, "", "");
            redraw();
        }
        if (button(host, ui, "apply", "editor.inspector.applyAll"_k, "insp:prefab:apply",
                   "editor.inspector.applyAllTip"_k, count != 0 && !playing,
                   playing ? toolui::Text("editor.inspector.applyWhilePlaying"_k)
                           : toolui::Text("editor.inspector.nothingOverridden"_k))) {
            end_gesture();
            ed.inspApplyAsk_ = true;
            ed.inspApplyId_ = id;
            ui.invalidate();
        }
        ui.close();
    }
};

// Before any panel declares: a click that selects another entity in the frame a value is committed (the Hierarchy is
// declared first) must not take that value away from the entity it was typed for.
void Editor::check_inspector_layout() {
    if (inspector_ && shell_ && shell_->shown("inspector") && inspector_rows_moved(shell_->ui(), inspector_->view))
        shell_->ui().invalidate();
}

ControlSurface* Editor::control_surface() { return inspector_.get(); }

void Editor::sync_inspector() {
    if (!inspector_) inspector_ = std::make_shared<InspectorPanel>(*this);
    if (!engine_ || !shell_ || !shell_->shown("inspector")) return;  // a panel out of sight does no work
    inspector_->syncedFrame = uiFrame_;
    inspector_->sync();
}

void Editor::declare_inspector_panel() {
    toolui::Ui& ui = shell_->ui();
    if (!inspector_) inspector_ = std::make_shared<InspectorPanel>(*this);
    InspectorPanel& p = *inspector_;
    p.names.clear();
    p.menus.clear();
    if (!engine_) return;
    if (p.syncedFrame != uiFrame_) p.sync();  // it just came into sight
    p.overrides();
    InspectorViewContext context;
    context.playing = play_ != PlayState::Edit;
    context.instance = p.overridesOn;
    if (level_selected()) context.level = level_name();
    declare_inspector(ui, p.model, world(), p.drawers, p, p.view, context);
}

void Editor::declare_inspector_dialogs() {
    // Undo of a prefab.apply puts the scene back but not the prefab file: say so, once (the other instances now show the
    // applied value as an override against the file, and the instance itself the old one).
    if (inspApplyDepth_ >= 0 && undo_.lost() != inspApplyLost_) inspApplyDepth_ = -1;  // cleared or capped
    if (inspApplyDepth_ >= 0 && long(undo_depth()) < inspApplyDepth_) {
        inspApplyDepth_ = -1;
        inspOvStale_ = true;
        notify("editor.inspector.say.undoPutTheSceneBack"_k, 1);
    }
    if (!inspApplyAsk_) return;
    if (!engine_ || !shell_ || play_ != PlayState::Edit || !world().find_by_id(inspApplyId_)) {
        inspApplyAsk_ = false;  // a question asked while the game ran is not asked after Stop
        return;
    }
    toolui::Ui& ui = shell_->ui();
    const int count = prefab_override_count(inspOv_);
    toolui::DialogProps props;
    props.title = "editor.inspector.applyTitle"_k;
    props.message = toolui::Text("editor.inspector.say.writeOverrideOfInto"_k,
                                 Json{{"count", count},
                                      {"inspApplyId", inspApplyId_},
                                      {"inspOvPrefab", inspOvPrefab_},
                                      {"resolve", ui.strings().resolve("editor.inspector.applyNote"_k)}});
    props.buttons = {{.key = "apply", .name = "editor.inspector.apply"_k, .primary = true},
                     {.key = "cancel", .name = "editor.inspector.cancel"_k, .cancel = true}};
    props.layout.width = 380.0f;
    toolui::DialogResult dialog = toolui::dialog_begin(ui, "editor/insp-apply", props);
    toolui::dialog_end(ui, props, dialog);
    if (dialog.chosen.empty()) return;
    inspApplyAsk_ = false;
    if (dialog.chosen == "apply") inspector_prefab_edit("prefab.apply", inspApplyId_, "", "");
    if (inspector_) inspector_->redraw();
}

void Editor::track_inspector() {
    if (!inspector_ || !shell_ || shell_->stage()) return;
    InspectorPanel& p = *inspector_;
    toolui::Ui& ui = shell_->ui();
    if (!shell_->shown("inspector")) p.end_gesture();
    if (engine_ && shell_->shown("inspector") &&
        p.idsAt != selection_peek().revision()) {  // selected while this frame was declared: show it
        ui.invalidate();
        wake_in(0.0, "inspector");
    }
    if (shell_->shown("inspector")) {
        reveal_tool_section(p.view.bodyId);
        reveal_level_section(p.view.bodyId);
    }
    if (!inspScrollTo_.empty()) {  // the autotest asks for a row low in a long list
        const bool field = inspScrollTo_.find('.') != std::string::npos;
        const std::string wanted = (field ? "insp:label:" : "insp:hdr:") + inspScrollTo_;
        for (const auto& [name, node, enabled] : p.names) {
            if (name != wanted) continue;
            // The row, and until it is in sight: the rows above it grow as they near the screen (a row far from the screen is
            // lower than with its control), which pushes it away again.
            const std::string row = field ? node.substr(0, node.rfind('/')) : node;
            const toolui::Node* at = ui.find(row);
            const bool seen = at && at->rect.y >= at->clip.y &&
                              at->rect.y + std::min(at->rect.h, at->clip.h) <= at->clip.y + at->clip.h + 0.5f;
            toolui::NodeIndex clipped = toolui::kNoNode;
            if (seen && at->shown && at->clip.h > 0.0f)
                inspScrollTo_.clear();
            else if (ui.scroll_into_view(row, &clipped) && clipped == toolui::kNoNode)
                ui.invalidate();
            break;
        }
    }
    if (!at_recording()) return;
    if (inspApplyAsk_)
        for (const auto& [name, label] : {std::pair{"insp:prefab:apply-yes", "editor.inspector.apply"},
                                          std::pair{"insp:prefab:apply-no", "editor.inspector.cancel"}}) {
            const std::string text = std::string_view(label) == "editor.inspector.apply"
                                         ? ui.strings().resolve("editor.inspector.apply"_k)
                                         : ui.strings().resolve("editor.inspector.cancel"_k);
            for (const toolui::Node* node : ui.find(toolui::Role::Button, text))
                if (std::string_view(node->id).find("insp-apply") != std::string_view::npos)
                    at_track_node(name, std::string(node->id));
        }
    if (!shell_->shown("inspector")) return;
    for (const auto& [name, node, enabled] : p.names)
        if (ui.find(node)) {
            at_track_node(name, node);
            if (!enabled) atWidgetEnabled_[name] = false;
        }
    at_track_menu(p.menus);
}

// ---- prefab instances: what the selected entity overrides, and the commands that revert or apply it.

// `prefab.overrides` of the selected entity: asked again when the entity changed, after every edit the Inspector makes, when
// the undo stack moved, and every second (an AI or a script may edit too). Not part of an instance: nothing is asked.
void Editor::inspector_prefab_refresh(Entity e) {
    World& w = world();
    const std::string id = w.id_of(e);
    const Entity root = prefab_instance_root(w, e);
    if (root.is_null() || !engine_) {
        inspOv_ = Json();
        inspOvRoot_.clear();
        inspOvPrefab_.clear();
        inspOvWhy_.clear();
        inspOvId_ = id;
        inspOvStale_ = true;
        return;
    }
    const std::uint64_t stamp = std::uint64_t(undo_depth()) * 1000003u + std::uint64_t(redo_depth());
    if (!inspOvStale_ && inspOvId_ == id && inspOvStamp_ == stamp && time_ - inspOvAt_ < 1.0) return;
    inspOvStale_ = false;
    ++inspOvAnswers_;
    inspOvId_ = id;
    inspOvStamp_ = stamp;
    inspOvAt_ = time_;
    const CommandResult r = engine_->commands().call("prefab.overrides", Json::object({{"id", id}}));
    inspOv_ = Json::array();
    inspOvWhy_.clear();
    inspOvRoot_ = w.id_of(root);
    inspOvPrefab_ = w.info(root).prefab;
    if (!r.ok) {
        inspOvWhy_ = r.error.value("message", std::string("prefab.overrides failed"));
        return;
    }
    if (r.result.value("expressible", true)) {
        if (r.result.contains("overrides")) inspOv_ = r.result["overrides"];
    } else {
        inspOvWhy_ = r.result.value("reason", std::string("the differences cannot be listed"));
    }
}

void Editor::inspector_prefab_edit(const std::string& command, const std::string& id, const std::string& component,
                                   const std::string& field) {
    std::string err;
    const CommandResult r = edit_command("insp:" + command + ":" + std::to_string(uiFrame_), command,
                                         prefab_edit_args(id, component, field), &err);
    inspOvStale_ = true;
    if (!r.ok) {
        notify(toolui::Text("editor.inspector.say.couldNot"_k, Json{{"substr", command.substr(7)}, {"err", err}}), 2);
        return;
    }
    if (command == "prefab.apply") {
        const Json& files = r.result.contains("files") ? r.result["files"] : Json::array();
        const std::size_t others =
            r.result.contains("updated") && r.result["updated"].is_array() ? r.result["updated"].size() : 0;
        std::string msg =
            "Applied to " +
            (files.is_array() && !files.empty() && files[0].is_string() ? files[0].get<std::string>() : inspOvPrefab_);
        if (others) msg += "; " + std::to_string(others) + " other instance" + (others == 1 ? "" : "s") + " updated";
        msg += ". Ctrl+Z puts the scene back, not the prefab file";
        const Json& notes = r.result.contains("notes") ? r.result["notes"] : Json::array();
        if (notes.is_array() && !notes.empty() &&
            notes[0].is_string()) {  // the first one; the command returns them all
            msg += ". " + notes[0].get<std::string>();
            if (notes.size() > 1)
                msg += " (and " + std::to_string(notes.size() - 1) + " more in prefab.apply's answer)";
        }
        if (files.is_array() && !files.empty()) {  // something was written
            inspApplyDepth_ = long(undo_depth());
            inspApplyLost_ = undo_.lost();
        }
        notify(toolui::literal_text(msg), notes.is_array() && !notes.empty() ? 1 : 0);
    }
}

const Editor::MaterialInfoEntry& Editor::material_info_for(const std::string& path) {
    MaterialInfoEntry& entry = materialInfo_[path];
    if (entry.checkedAt + 0.5 < time_) {
        entry.checkedAt = time_;
        const std::int64_t mtime = fs::modified_time(path);
        if (mtime != entry.mtime || !entry.error.empty()) {
            entry.mtime = mtime;
            entry.error.clear();
            entry.info = Json();
            if (!engine_ || !engine_->commands().info("material.info")) {
                entry.error = "This build has no material.info command.";
            } else {
                CommandResult r = engine_->commands().call("material.info", Json::object({{"material", path}}));
                if (r.ok)
                    entry.info = r.result;
                else
                    entry.error = command_error_text(r.error);
            }
        }
    }
    return entry;
}

void Editor::show_in_files(const std::string& path) {
    projBrowser_.selected = path;
    const std::size_t slash = path.rfind('/');
    projBrowser_.query.folder = slash == std::string::npos ? std::string() : path.substr(0, slash);
    projBrowser_.query.search.clear();
    projBrowser_.query.type = "all";
    open_panel("project");
}

}  // namespace fa::editor
