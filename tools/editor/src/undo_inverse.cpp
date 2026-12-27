#include "undo_inverse.h"

#include <algorithm>
#include <cstdint>
#include <set>
#include <utility>

#include "fa/core/reflect.h"
#include "fa/runtime/postprocess_presets.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/tilemap.h"

namespace fa::editor {

namespace {

using Builder = std::optional<UndoPlan> (*)(const World&, const Json&);
// Completes a plan with what only the finished command knows (the id a spawn got); the world is the one AFTER the command.
// False when the result does not hold what the plan needs.
using Finisher = bool (*)(const World&, UndoPlan&, const Json& result);

struct BuilderRow {
    const char* name;
    Builder build;
    Finisher finish;  // null when the plan needs nothing from the result
};

// The entity and component type a scene.set_component / scene.remove_component call names, or false.
struct Target {
    Entity entity;
    std::string id;  // the canonical id: the call may name the entity by its display name
    const TypeInfo* type = nullptr;
};

bool resolve_target(const World& world, const Json& a, Target& out) {
    if (!a.is_object() || !a.contains("id") || !a["id"].is_string() || !a.contains("component") ||
        !a["component"].is_string())
        return false;
    out.entity = world.find(a["id"].get<std::string>());
    if (out.entity.is_null() || !world.alive(out.entity)) return false;
    out.id = world.id_of(out.entity);
    out.type = TypeRegistry::global().find_ci(a["component"].get<std::string>());
    return out.type != nullptr;
}

UndoCommand make_call(const char* cmd, const Target& t, Json extra = Json::object()) {
    UndoCommand c;
    c.cmd = cmd;
    c.args = Json::object({{"id", t.id}, {"component", t.type->name}});
    for (auto it = extra.begin(); it != extra.end(); ++it) c.args[it.key()] = it.value();
    return c;
}

// "scene.set_component|<entity>|<component>|<field>,<field>|<merge>": a later call with the same text sets the same fields
// of the same component, so it replaces this one in the entry (UndoStack::push_command, CoalesceMode::Merge).
std::string set_target(const Target& t, const Json& fields, bool merge) {
    std::vector<std::string> keys;
    for (auto it = fields.begin(); it != fields.end(); ++it) keys.push_back(it.key());
    std::sort(keys.begin(), keys.end());
    std::string s = "scene.set_component|" + t.id + "|" + t.type->name + "|";
    for (const std::string& k : keys) s += k + ",";
    return s + (merge ? "|merge" : "|");
}

// The values `fields` names on an EntityInfo. "id" is left out on purpose: renaming the id rewrites the references to it
// elsewhere in the scene, which only a snapshot gives back.
std::optional<Json> old_info_values(const World& world, Entity e, const Json& fields) {
    const EntityInfo& info = world.info(e);
    Json old = Json::object();
    for (auto it = fields.begin(); it != fields.end(); ++it) {
        const std::string& k = it.key();
        if (k == "name")
            old[k] = info.name;
        else if (k == "active")
            old[k] = info.active;
        else if (k == "tags")
            old[k] = Json(info.tags);
        else
            return std::nullopt;
    }
    return old;
}

// The values `fields` names on a component the entity has, in the form scene.set_component takes them back. A field that
// is not serialized (runtime state) or read only gives nullopt: the call is refused or leaves no trace in the scene.
std::optional<Json> old_component_values(const World& world, const Target& t, const void* current, const Json& fields) {
    Json old = Json::object();
    Json whole;  // only built when an Entity field needs the world to turn its handle into an id
    for (auto it = fields.begin(); it != fields.end(); ++it) {
        const FieldInfo* f = t.type->field(it.key());
        if (!f || !f->serialized || f->readOnly) return std::nullopt;
        if (f->kind == FieldKind::Entity) {
            if (whole.is_null()) whole = component_to_json(world, t.entity, *t.type, true, false);
            if (!whole.contains(f->name)) return std::nullopt;
            old[f->name] = whole[f->name];
        } else {
            old[f->name] = field_to_json(*f, current);
        }
    }
    return old;
}

// scene.set_component {id, component, fields, merge?}: undo sets the old value of exactly the fields the call names (a
// whole value, whatever `merge` was); a component the entity did not have is removed again.
// scene.set_component {component: "SceneSettings", fields, merge?} with no id: the scene's own settings. Undo sets the
// old value of exactly the fields the call names.
std::optional<UndoPlan> plan_set_settings(const World& world, const Json& a) {
    const TypeInfo* type = TypeRegistry::global().find("SceneSettings");
    const Json fields = a.contains("fields") ? a["fields"] : Json::object();
    if (!type || !fields.is_object()) return std::nullopt;
    Json old = Json::object();
    std::string keys;
    std::vector<std::string> names;
    for (auto it = fields.begin(); it != fields.end(); ++it) names.push_back(it.key());
    std::sort(names.begin(), names.end());
    for (const std::string& k : names) {
        const FieldInfo* f = type->field(k);
        if (!f || !f->serialized || f->readOnly || f->kind == FieldKind::Entity) return std::nullopt;
        old[k] = field_to_json(*f, &world.settings());
        keys += k + ",";
    }
    const bool merge = a.contains("merge") && a["merge"].is_boolean() && a["merge"].get<bool>();
    UndoPlan plan;
    UndoCommand fwd;
    fwd.cmd = "scene.set_component";
    fwd.args = Json::object({{"component", "SceneSettings"}, {"fields", fields}});
    if (merge) fwd.args["merge"] = true;
    fwd.target = "scene.set_component|SceneSettings|" + keys + (merge ? "|merge" : "|");
    plan.forward.push_back(std::move(fwd));
    UndoCommand inv;
    inv.cmd = "scene.set_component";
    inv.args = Json::object({{"component", "SceneSettings"}, {"fields", old}});
    plan.inverse.push_back(std::move(inv));
    return plan;
}

std::optional<UndoPlan> plan_set_component(const World& world, const Json& a) {
    if (a.is_object() && a.contains("component") && a["component"].is_string() &&
        (!a.contains("id") || a["id"].is_null() || (a["id"].is_string() && a["id"].get<std::string>().empty()))) {
        const TypeInfo* t = TypeRegistry::global().find_ci(a["component"].get<std::string>());
        if (t && t->name == "SceneSettings") return plan_set_settings(world, a);
    }
    Target t;
    if (!resolve_target(world, a, t)) return std::nullopt;
    const Json fields = a.contains("fields") ? a["fields"] : Json::object();
    if (!fields.is_object()) return std::nullopt;
    const bool merge = a.contains("merge") && a["merge"].is_boolean() && a["merge"].get<bool>();

    UndoPlan plan;
    UndoCommand fwd = make_call("scene.set_component", t, Json::object({{"fields", fields}}));
    if (merge) fwd.args["merge"] = true;
    fwd.target = set_target(t, fields, merge);
    plan.forward.push_back(std::move(fwd));

    if (t.type->name == "EntityInfo") {
        const std::optional<Json> old = old_info_values(world, t.entity, fields);
        if (!old) return std::nullopt;
        plan.inverse.push_back(make_call("scene.set_component", t, Json::object({{"fields", *old}})));
        return plan;
    }
    const void* current = world.get(t.entity, *t.type);
    if (!current) {
        plan.inverse.push_back(make_call("scene.remove_component", t));
        return plan;
    }
    const std::optional<Json> old = old_component_values(world, t, current, fields);
    if (!old) return std::nullopt;
    plan.inverse.push_back(make_call("scene.set_component", t, Json::object({{"fields", *old}})));
    return plan;
}

// What a scene.set_components call names, resolved: the entities, and the forward call by their ids, whose target says
// every field of each, so the next write of the same drag replaces it.
struct Batch {
    const TypeInfo* type = nullptr;
    std::vector<Entity> entities;
    UndoCommand forward;
};

std::optional<Batch> resolve_batch(const World& world, const Json& a) {
    if (!a.is_object() || !a.contains("component") || !a["component"].is_string() || !a.contains("entities") ||
        !a["entities"].is_array() || a["entities"].empty())
        return std::nullopt;
    Batch b;
    b.type = TypeRegistry::global().find_ci(a["component"].get<std::string>());
    if (!b.type || b.type->name == "SceneSettings") return std::nullopt;
    const bool merge = a.contains("merge") && a["merge"].is_boolean() && a["merge"].get<bool>();
    std::string target = "scene.set_components|" + b.type->name;
    Json list = Json::array();
    for (const Json& item : a["entities"]) {
        if (!item.is_object() || !item.contains("id") || !item["id"].is_string()) return std::nullopt;
        const Entity e = world.find(item["id"].get<std::string>());
        if (e.is_null() || !world.alive(e)) return std::nullopt;
        Json fields = item.contains("fields") ? item["fields"] : Json::object();
        if (!fields.is_object()) return std::nullopt;
        const std::string& id = world.id_of(e);
        target += '\x1f';
        target += id;
        for (auto it = fields.begin(); it != fields.end(); ++it) {
            target += '\x1e';
            target += it.key();
        }
        list.push_back(Json::object({{"id", id}, {"fields", std::move(fields)}}));
        b.entities.push_back(e);
    }
    b.forward.cmd = "scene.set_components";
    b.forward.args = Json::object({{"component", b.type->name}, {"entities", std::move(list)}});
    // Two merge patches of one target are not one (each may name other keys of an object), so those are never replaced.
    if (merge)
        b.forward.args["merge"] = true;
    else
        b.forward.target = std::move(target);
    return b;
}

// scene.set_components: one call gives every entity that had the component the values the call names back; one that did
// not have it loses it again.
std::optional<UndoPlan> plan_set_components(const World& world, const Json& a) {
    std::optional<Batch> b = resolve_batch(world, a);
    if (!b) return std::nullopt;
    UndoPlan plan;
    Json back = Json::array();
    for (std::size_t i = 0; i < b->entities.size(); ++i) {
        const Target t{b->entities[i], world.id_of(b->entities[i]), b->type};
        const Json& fields = b->forward.args["entities"][i]["fields"];
        std::optional<Json> old;
        if (t.type->name == "EntityInfo") {
            old = old_info_values(world, t.entity, fields);
        } else if (const void* current = world.get(t.entity, *t.type)) {
            old = old_component_values(world, t, current, fields);
        } else {
            plan.inverse.push_back(make_call("scene.remove_component", t));
            continue;
        }
        if (!old) return std::nullopt;
        back.push_back(Json::object({{"id", t.id}, {"fields", std::move(*old)}}));
    }
    if (!back.empty()) {
        UndoCommand inv;
        inv.cmd = "scene.set_components";
        inv.args = Json::object({{"component", b->type->name}, {"entities", std::move(back)}});
        plan.inverse.push_back(std::move(inv));
    }
    plan.forward.push_back(std::move(b->forward));
    return plan;
}

// scene.set_element {id, component, field, index, value}: undo writes the element it had. Only that element is kept: a
// step over a long array costs what one number costs.
std::optional<UndoPlan> plan_set_element(const World& world, const Json& a) {
    Target t;
    if (!resolve_target(world, a, t) || !a.contains("field") || !a["field"].is_string() || !a.contains("index") ||
        !a["index"].is_number_integer() || a["index"].get<std::int64_t>() < 0 || !a.contains("value"))
        return std::nullopt;
    const void* current = world.get(t.entity, *t.type);
    const FieldInfo* f = current ? t.type->field(a["field"].get<std::string>()) : nullptr;
    if (!f) return std::nullopt;
    const std::size_t index = a["index"].get<std::size_t>();
    const FieldRange old = field_range(*f, current, index, 1);
    if (old.elements.size() != 1) return std::nullopt;
    UndoPlan plan;
    const Json at = Json::object({{"field", f->name}, {"index", index}, {"value", a["value"]}});
    UndoCommand fwd = make_call("scene.set_element", t, at);
    fwd.target = "scene.set_element|" + t.id + "|" + t.type->name + "|" + f->name + "|" + std::to_string(index);
    plan.forward.push_back(std::move(fwd));
    Json back = at;
    back["value"] = old.elements[0];
    plan.inverse.push_back(make_call("scene.set_element", t, std::move(back)));
    plan.noop = old.elements[0] == a["value"];
    return plan;
}

// postprocess.set {id, fields, merge?} is scene.set_component on the PostProcess component: the same plan (redo and undo run
// scene.set_component, so a component the entity did not have is removed again).
std::optional<UndoPlan> plan_postprocess_set(const World& world, const Json& a) {
    if (!a.is_object()) return std::nullopt;
    Json args = a;  // `merge` means the same as in scene.set_component
    args["component"] = "PostProcess";
    return plan_set_component(world, args);
}

// postprocess.apply_preset {id, preset, keep?}: one scene.set_component with every field the preset writes (the effects at their
// defaults, then the preset's own), so undo puts back the values of exactly those fields.
std::optional<UndoPlan> plan_postprocess_apply_preset(const World& world, const Json& a) {
    if (!a.is_object() || !a.contains("id") || !a["id"].is_string() || !a.contains("preset") ||
        !a["preset"].is_string())
        return std::nullopt;
    const PostPreset* preset = find_postprocess_preset(a["preset"].get<std::string>());
    if (!preset || (a.contains("keep") && !a["keep"].is_boolean())) return std::nullopt;
    Json args =
        Json::object({{"id", a["id"]},
                      {"component", "PostProcess"},
                      {"fields", postprocess_preset_fields(*preset, a.contains("keep") && a["keep"].get<bool>())}});
    return plan_set_component(world, args);
}

// scene.remove_component {id, component}: undo adds the component back with every serialized field it had.
std::optional<UndoPlan> plan_remove_component(const World& world, const Json& a) {
    Target t;
    if (!resolve_target(world, a, t)) return std::nullopt;
    if (t.type->name == "Transform" || t.type->name == "EntityInfo") return std::nullopt;  // the command refuses it
    if (!world.get(t.entity, *t.type)) return std::nullopt;                                // nothing to remove
    UndoPlan plan;
    plan.forward.push_back(make_call("scene.remove_component", t));
    plan.inverse.push_back(
        make_call("scene.set_component", t,
                  Json::object({{"fields", component_to_json(world, t.entity, *t.type, true, false)}})));
    return plan;
}

// ------------------------------------------------------------------------------------------------ structure ----
// The structural commands (spawn, destroy, paste, reparent) are undone by re-creating entities through
// scene.paste_entities, which keeps the id of every entity of its text that is free in the scene: after a destroy (or an
// undone spawn) the ids are free, so the entities come back with the SAME ids, components, prefab links and children. The
// text is what scene.copy_entities writes (PrefabSave::Marks, as the old whole-scene snapshots did).

std::vector<Entity> subtree_of(const World& w, Entity e) {
    std::vector<Entity> out{e};
    for (size_t i = 0; i < out.size(); ++i)
        for (Entity c : w.children(out[i])) out.push_back(c);
    return out;
}

UndoCommand destroy_call(const std::string& id) {
    UndoCommand c;
    c.cmd = "scene.destroy";
    c.args = Json::object({{"id", id}});
    return c;
}

// scene.paste_entities refuses a text whose entities are nested deeper than this (kMaxPayloadDepth in
// tools/authoring/src/scene_clipboard_commands.cpp): an inverse that pastes a deeper subtree would fail, and the step would
// be dropped when the user presses Undo. Such an edit takes the snapshot path instead.
constexpr int kMaxRestoreDepth = 64;

// True when the subtrees of `roots` have at most kMaxRestoreDepth levels of children below each root.
bool restorable(const World& w, const std::vector<Entity>& roots) {
    std::vector<std::pair<Entity, int>> stack;
    for (Entity r : roots) stack.push_back({r, 0});
    while (!stack.empty()) {
        const auto [e, depth] = stack.back();
        stack.pop_back();
        if (depth > kMaxRestoreDepth) return false;
        for (Entity c : w.children(e)) stack.push_back({c, depth + 1});
    }
    return true;
}

// The levels of "children" arrays in entity JSON given to scene.spawn, counting down from `depth`; false once past the limit.
bool json_children_fit(const Json& j, int depth) {
    if (depth > kMaxRestoreDepth) return false;
    if (!j.is_object()) return true;
    if (j.contains("entity") && !json_children_fit(j["entity"], depth)) return false;
    if (j.contains("children") && j["children"].is_array())
        for (const Json& c : j["children"])
            if (!json_children_fit(c, depth + 1)) return false;
    return true;
}

// Commands that re-create `roots` (each with its subtree) where they are now: one paste (so the references between the
// roots stay), then the set_parent calls that put the roots at their places among their siblings. The paste appends the
// roots to their parents in the order given, so for each parent the places are simulated: a root that already is where it
// has to be gets no call (a paste of several roots under one parent needs none).
std::vector<UndoCommand> restore_commands(const World& w, const std::vector<Entity>& roots) {
    EntityJsonOptions o;
    o.prefabs = PrefabSave::Marks;
    Json entries = Json::array();
    for (Entity e : roots) {
        Json entry = Json::object();
        if (Entity p = w.parent(e); !p.is_null()) entry["parent"] = w.id_of(p);
        entry["entity"] = entity_to_json(w, e, o);
        entries.push_back(std::move(entry));
    }
    const Json payload = Json::object({{"format", "factoria.entities/1"}, {"entities", std::move(entries)}});
    std::vector<UndoCommand> cmds;
    UndoCommand paste;
    paste.cmd = "scene.paste_entities";
    paste.args =
        Json::object({{"text", payload.dump(-1, ' ', false, Json::error_handler_t::replace)}, {"keepParents", true}});
    cmds.push_back(std::move(paste));
    std::vector<Entity> parents;  // each parent once, in the order of the roots
    for (Entity e : roots)
        if (Entity p = w.parent(e); !p.is_null() && std::find(parents.begin(), parents.end(), p) == parents.end())
            parents.push_back(p);  // the top level keeps no order the commands can set
    for (Entity p : parents) {
        const std::vector<Entity>& want = w.children(p);
        // What the parent holds right after the paste: the children that were not pasted, then the roots in the order given.
        std::vector<Entity> cur;
        for (Entity c : want)
            if (std::find(roots.begin(), roots.end(), c) == roots.end()) cur.push_back(c);
        for (Entity r : roots)
            if (w.parent(r) == p) cur.push_back(r);
        for (size_t i = 0; i < want.size() && i < cur.size(); ++i) {
            if (cur[i] == want[i]) continue;
            const auto from = std::find(cur.begin(), cur.end(), want[i]);
            if (from == cur.end()) break;
            UndoCommand c;
            c.cmd = "scene.set_parent";
            c.args = Json::object({{"id", w.id_of(want[i])},
                                   {"parent", w.id_of(p)},
                                   {"index", int64_t(i)},
                                   {"keepWorldTransform", false}});
            cmds.push_back(std::move(c));
            cur.erase(from);
            cur.insert(cur.begin() + std::ptrdiff_t(i), want[i]);
        }
    }
    return cmds;
}

// The Entity fields of entities OUTSIDE `inside` that name an entity of it: a destroy leaves them dead, and a paste cannot
// bring them back (they are not in its text), so the inverse sets them again once the entities exist.
std::vector<UndoCommand> outside_reference_commands(const World& w, const std::vector<Entity>& inside) {
    std::set<uint64_t> in;
    for (Entity e : inside) in.insert(e.bits());
    std::vector<UndoCommand> cmds;
    for (const TypeInfo* type : TypeRegistry::global().all()) {
        std::vector<const FieldInfo*> fields;
        for (const FieldInfo& f : type->fields)
            if (f.kind == FieldKind::Entity && f.serialized && !f.readOnly) fields.push_back(&f);
        if (fields.empty()) continue;
        for (Entity owner : w.entities_with(type)) {
            if (in.count(owner.bits())) continue;
            const void* obj = w.get(owner, *type);
            if (!obj) continue;
            Json set = Json::object();
            for (const FieldInfo* f : fields) {
                const Entity target = *static_cast<const Entity*>(f->ptr(obj));
                if (!target.is_null() && in.count(target.bits()) && w.alive(target)) set[f->name] = w.id_of(target);
            }
            if (set.empty()) continue;
            // A destroyed character takes away the joint it lent to what it held (a ragdoll's hold), so a joint comes
            // back whole: setting `connected` alone would make a default one.
            if (type->name == "Joint3D") set = component_to_json(w, owner, *type, false, false);
            UndoCommand c;
            c.cmd = "scene.set_component";
            c.args = Json::object({{"id", w.id_of(owner)}, {"component", type->name}, {"fields", std::move(set)}});
            cmds.push_back(std::move(c));
        }
    }
    return cmds;
}

Entity live_entity(const World& w, const Json& a, const char* key) {
    if (!a.is_object() || !a.contains(key) || !a[key].is_string()) return kNullEntity;
    const Entity e = w.find(a[key].get<std::string>());
    return !e.is_null() && w.alive(e) && !w.pending_destroy(e) ? e : kNullEntity;
}

// A top-level entity that has other top-level entities after it: the commands cannot give it that place back (the order of
// the roots is the order the entities were created in, and a paste creates last), and that order is saved in the file and
// decides what a tie in drawing order shows first. Destroying one takes a snapshot instead. A set_parent keeps the entity
// in the pool, so moving a root under a parent and back keeps its place.
bool root_before_other_roots(const World& w, Entity e) {
    if (!w.parent(e).is_null()) return false;
    const std::vector<Entity> roots = w.roots();
    return !roots.empty() && roots.back() != e;
}

// True when scene.destroy of `e` has a plan: see root_before_other_roots, and the depth a paste accepts.
bool destroy_has_plan(const World& w, Entity e) {
    return !e.is_null() && !root_before_other_roots(w, e) && restorable(w, {e});
}

// scene.destroy {id}: undo pastes the entity and its subtree back, puts it at its place among its siblings and sets the
// references other entities held to it. A top-level entity with other top-level entities after it has no plan (see above),
// nor has a subtree deeper than a paste accepts.
std::optional<UndoPlan> plan_destroy(const World& w, const Json& a) {
    const Entity e = live_entity(w, a, "id");
    if (!destroy_has_plan(w, e)) return std::nullopt;
    UndoPlan plan;
    plan.forward.push_back(destroy_call(w.id_of(e)));
    plan.inverse = restore_commands(w, {e});
    for (UndoCommand& c : outside_reference_commands(w, subtree_of(w, e))) plan.inverse.push_back(std::move(c));
    return plan;
}

// scene.spawn: redo re-creates what the spawn made (the same ids, whatever the call left to chance), undo destroys it.
std::optional<UndoPlan> plan_spawn(const World&, const Json& a) {
    if (!a.is_object() || a.empty() || !json_children_fit(a, 0)) return std::nullopt;
    UndoPlan plan;
    UndoCommand fwd;
    fwd.cmd = "scene.spawn";
    fwd.args = a;
    plan.forward.push_back(std::move(fwd));
    return plan;  // finish_spawn fills the rest from the result
}

bool finish_spawn(const World& w, UndoPlan& plan, const Json& result) {
    if (!result.is_object() || !result.contains("id") || !result["id"].is_string()) return false;
    const Entity e = w.find_by_id(result["id"].get<std::string>());
    if (e.is_null() || !w.alive(e) || !restorable(w, {e})) return false;  // a prefab can be deeper than its call says
    plan.forward = restore_commands(w, {e});
    plan.inverse = {destroy_call(w.id_of(e))};
    return true;
}

// scene.paste_entities: redo pastes the same entities again (with the ids the paste gave them), undo destroys the roots.
std::optional<UndoPlan> plan_paste(const World&, const Json& a) {
    if (!a.is_object()) return std::nullopt;
    UndoPlan plan;
    UndoCommand fwd;
    fwd.cmd = "scene.paste_entities";
    fwd.args = a;
    plan.forward.push_back(std::move(fwd));
    return plan;
}

bool finish_paste(const World& w, UndoPlan& plan, const Json& result) {
    if (!result.is_object() || !result.contains("ids") || !result["ids"].is_array() || result["ids"].empty())
        return false;
    std::vector<Entity> roots;
    for (const Json& id : result["ids"]) {
        const Entity e = id.is_string() ? w.find_by_id(id.get<std::string>()) : kNullEntity;
        if (e.is_null() || !w.alive(e)) return false;
        roots.push_back(e);
    }
    if (!restorable(w, roots))
        return false;  // the redo pastes the roots again: their subtrees must be within the limit
    plan.forward = restore_commands(w, roots);
    plan.inverse.clear();
    for (auto it = roots.rbegin(); it != roots.rend(); ++it) plan.inverse.push_back(destroy_call(w.id_of(*it)));
    return true;
}

// bones.create: the chain is new, and nests (bone 1 holds bone 2...), so one root stands for all of it.
bool finish_bones_create(const World& w, UndoPlan& plan, const Json& result) {
    if (!result.is_object() || !result.contains("bones") || !result["bones"].is_array() || result["bones"].empty() ||
        !result["bones"][0].is_object() || !result["bones"][0].contains("id") || !result["bones"][0]["id"].is_string())
        return false;
    const Entity first = w.find_by_id(result["bones"][0]["id"].get<std::string>());
    if (first.is_null() || !w.alive(first) || !restorable(w, {first})) return false;
    plan.forward = restore_commands(w, {first});
    plan.inverse = {destroy_call(w.id_of(first))};
    return true;
}

std::optional<UndoPlan> plan_bones_create(const World& w, const Json& a) {
    if (live_entity(w, a, "parent").is_null()) return std::nullopt;
    // N points make N-1 bones nested in one chain: the deepest sits N-2 levels below the first (a paste takes 64).
    if (a.contains("points") && a["points"].is_array() && a["points"].size() > size_t(kMaxRestoreDepth) + 2)
        return std::nullopt;
    UndoPlan plan;
    UndoCommand fwd;
    fwd.cmd = "bones.create";
    fwd.args = a;
    plan.forward.push_back(std::move(fwd));
    return plan;
}

// scene.set_parent {id, parent?, keepWorldTransform?, index?}: undo puts the entity back under its old parent at its old
// place and, when the parent changed, gives the old local Transform back exactly (a keepWorldTransform move rewrote it).
// The UI layout's slot is not part of it: the layout puts a child in its slot again on the next frame.
std::optional<UndoPlan> plan_set_parent(const World& w, const Json& a) {
    const Entity e = live_entity(w, a, "id");
    if (e.is_null()) return std::nullopt;
    Entity newParent = kNullEntity;
    if (a.contains("parent") && !a["parent"].is_null()) {
        if (!a["parent"].is_string()) return std::nullopt;
        if (!a["parent"].get<std::string>().empty()) {
            newParent = live_entity(w, a, "parent");
            if (newParent.is_null()) return std::nullopt;
        }
    }
    const Entity oldParent = w.parent(e);
    UndoPlan plan;
    UndoCommand fwd;
    fwd.cmd = "scene.set_parent";
    fwd.args =
        Json::object({{"id", w.id_of(e)}, {"parent", newParent.is_null() ? Json(nullptr) : Json(w.id_of(newParent))}});
    if (a.contains("keepWorldTransform")) fwd.args["keepWorldTransform"] = a["keepWorldTransform"];
    if (a.contains("index") && !a["index"].is_null()) fwd.args["index"] = a["index"];
    plan.forward.push_back(std::move(fwd));

    UndoCommand back;
    back.cmd = "scene.set_parent";
    back.args = Json::object({{"id", w.id_of(e)},
                              {"parent", oldParent.is_null() ? Json(nullptr) : Json(w.id_of(oldParent))},
                              {"keepWorldTransform", false}});
    if (!oldParent.is_null()) {
        const std::vector<Entity>& sib = w.children(oldParent);
        back.args["index"] = int64_t(std::find(sib.begin(), sib.end(), e) - sib.begin());
    }
    plan.inverse.push_back(std::move(back));
    if (oldParent == newParent) {
        // The same parent and the same place (the end of its children when no index is given, or a root made a root again)
        // change nothing: the call runs and leaves no step.
        if (newParent.is_null()) {
            plan.noop = true;
        } else if (const std::vector<Entity>& sib = w.children(newParent);
                   !a.contains("index") || a["index"].is_null()) {
            plan.noop = !sib.empty() && sib.back() == e;
        } else if (a["index"].is_number_integer()) {
            const auto at = int64_t(std::find(sib.begin(), sib.end(), e) - sib.begin());
            plan.noop = a["index"].get<int64_t>() == at;
        }
    }
    if (oldParent != newParent) {
        const TypeInfo* transform = TypeRegistry::global().find("Transform");
        if (!transform || !w.get(e, *transform)) return std::nullopt;
        UndoCommand t;
        t.cmd = "scene.set_component";
        t.args = Json::object({{"id", w.id_of(e)},
                               {"component", "Transform"},
                               {"fields", component_to_json(w, e, *transform, true, false)}});
        plan.inverse.push_back(std::move(t));
    }
    return plan;
}

// terrain.sculpt / terrain.paint / terrain.holes / terrain.generate: the edit is one step of the Terrain's own history (the terrain's data
// is not in a scene snapshot), so the entry is the pair terrain.redo / terrain.undo the terrain tool pushes for a stroke, and a
// Console, AI or MCP edit undoes like a brush stroke. A call that changed nothing makes no step and so no entry (the finisher marks it
// a no-op); a continued stroke (`continueStroke`) joins the newest step, which has its entry already.
std::optional<UndoPlan> plan_terrain_edit(const World& w, const Json& a) {
    if (!a.is_object() || !a.contains("entity")) return std::nullopt;
    const Entity e = live_entity(w, a, "entity");
    if (e.is_null() || !w.has<Terrain3D>(e)) return std::nullopt;
    const Json args = Json::object({{"entity", w.id_of(e)}});
    UndoPlan plan;
    plan.forward.push_back({"terrain.redo", args, ""});
    plan.inverse.push_back({"terrain.undo", args, ""});
    plan.noop = a.contains("continueStroke") && a["continueStroke"].is_boolean() && a["continueStroke"].get<bool>();
    return plan;
}

bool finish_terrain_edit(const World&, UndoPlan& plan, const Json& result) {
    if (!result.is_object()) return false;
    auto count = [&](const char* key) -> std::int64_t {
        return result.contains(key) && result[key].is_number() ? result[key].get<std::int64_t>() : 0;
    };
    // The first terrain.holes / terrain.paint and the first terrain.generate of a terrain with no file name Terrain fields too
    // ("sceneChanged"): they always made a step.
    const bool scene =
        result.contains("sceneChanged") && result["sceneChanged"].is_boolean() && result["sceneChanged"].get<bool>();
    if (count("changedSamples") == 0 && count("changedTexels") == 0 && !scene) plan.noop = true;
    return true;
}

// foliage.scatter / foliage.paint / foliage.clear: the edit is one step of the Foliage's in-memory history (its instances file is
// not in a scene snapshot), so the entry is the pair foliage.redo / foliage.undo, exactly like a terrain edit. A call that changed
// nothing, or a dryRun, makes no step and so no entry (the finisher marks it a no-op: its result carries no `undo`); a continued
// paint stroke (`continueStroke`) joins the newest step, which has its entry already. foliage.scatter and foliage.clear have no
// continueStroke (their schemas refuse it), so only a foliage.paint call can be a continued one.
std::optional<UndoPlan> plan_foliage_edit(const World& w, const Json& a) {
    if (!a.is_object() || !a.contains("entity")) return std::nullopt;
    const Entity e = live_entity(w, a, "entity");
    if (e.is_null() || !w.has<Foliage>(e)) return std::nullopt;
    const Json args = Json::object({{"entity", w.id_of(e)}});
    UndoPlan plan;
    plan.forward.push_back({"foliage.redo", args, ""});
    plan.inverse.push_back({"foliage.undo", args, ""});
    plan.noop = a.contains("dryRun") && a["dryRun"].is_boolean() && a["dryRun"].get<bool>();
    return plan;
}

// foliage.paint: the same, and a continued stroke (`continueStroke` true) makes no entry of its own.
std::optional<UndoPlan> plan_foliage_paint(const World& w, const Json& a) {
    std::optional<UndoPlan> plan = plan_foliage_edit(w, a);
    if (plan && a.contains("continueStroke") && a["continueStroke"].is_boolean() && a["continueStroke"].get<bool>())
        plan->noop = true;
    return plan;
}

// The step the edit made is number `historyLost + undoDepth` of the history `historyId`: both commands carry it, so the editor can
// tell later which of its rows a history let go of (drop_foliage_steps).
bool finish_foliage_edit(const World&, UndoPlan& plan, const Json& result) {
    if (!result.is_object()) return false;
    if (!result.contains("undo")) {
        plan.noop = true;  // nothing changed, or the history could not keep the step
        return true;
    }
    const auto number = [&](const char* key) -> std::uint64_t {
        return result.contains(key) && result[key].is_number_unsigned() ? result[key].get<std::uint64_t>() : 0;
    };
    const std::uint64_t id = number("historyId"), step = number("historyLost") + number("undoDepth");
    for (UndoCommand& c : plan.forward) {
        c.historyId = id;
        c.step = step;
    }
    for (UndoCommand& c : plan.inverse) {
        c.historyId = id;
        c.step = step;
    }
    return true;
}

// tilemap.set_tile / set_tiles / fill / stamp: the forward call is the call itself (entity id spelled out); the inverse is ONE
// tilemap.set_tiles of the old values the command reports in `previous` (finish_tile_edit), so a 256x256 fill undoes with the cells
// it changed and no copy of the scene. A call that changed no cell makes no step.
// tilemap.paint_terrain / tilemap.retile change cells they do not list (the neighbours), and report only the first 200: the builder
// keeps the map's tiles from before and finish_tile_diff turns the difference into the same set_tiles. The logic layer is only
// written by the first four. tilemap.apply_rules (M102 rules) is not merged yet: when it is, it takes the same diff on both layers.
// tilemap.from_map names its Tilemap "entity" (the others "id"): `key` is the argument that holds it.
std::optional<UndoPlan> plan_tilemap_call(const World& w, const Json& a, bool keepTiles, const char* key = "id") {
    const Entity e = live_entity(w, a, key);
    if (e.is_null()) return std::nullopt;
    const Tilemap* tm = w.get<Tilemap>(e);
    if (!tm) return std::nullopt;
    UndoPlan plan;
    UndoCommand fwd;
    fwd.args = a;
    fwd.args[key] = w.id_of(e);
    plan.forward.push_back(std::move(fwd));  // `cmd` is set by the caller below
    if (keepTiles) plan.tilesBefore.assign(std::as_const(tm->tiles).begin(), std::as_const(tm->tiles).end());
    return plan;
}

// One plan function per command (the table holds plain function pointers, with no name argument).
#define FA_TILE_PLAN(fn, command, keep)                                                                                \
    std::optional<UndoPlan> fn(const World& w, const Json& a) {                                                        \
        std::optional<UndoPlan> plan = plan_tilemap_call(w, a, keep);                                                  \
        if (plan) plan->forward[0].cmd = command;                                                                      \
        return plan;                                                                                                   \
    }
FA_TILE_PLAN(plan_tile_set_tile, "tilemap.set_tile", false)
FA_TILE_PLAN(plan_tile_set_tiles, "tilemap.set_tiles", false)
FA_TILE_PLAN(plan_tile_fill, "tilemap.fill", false)
FA_TILE_PLAN(plan_tile_stamp, "tilemap.stamp", false)
FA_TILE_PLAN(plan_tile_paint_terrain, "tilemap.paint_terrain", true)
FA_TILE_PLAN(plan_tile_retile, "tilemap.retile", true)
#undef FA_TILE_PLAN

// tilemap.from_map rewrites the "tiles" layer from a painted map: the same diff as paint_terrain (a dryRun changes nothing and
// makes no step).
std::optional<UndoPlan> plan_tile_from_map(const World& w, const Json& a) {
    std::optional<UndoPlan> plan = plan_tilemap_call(w, a, true, "entity");
    if (plan) plan->forward[0].cmd = "tilemap.from_map";
    return plan;
}

UndoCommand set_tiles_call(const std::string& id, const char* layer, Json cells) {
    UndoCommand c;
    c.cmd = "tilemap.set_tiles";
    c.args = Json::object({{"id", id}, {"layer", layer}, {"cells", std::move(cells)}});
    return c;
}

bool finish_tile_edit(const World&, UndoPlan& plan, const Json& result) {
    if (!result.is_object() || plan.forward.empty()) return false;
    const std::string id = plan.forward[0].args["id"].get<std::string>();
    Json cells = Json::array();
    const char* layer = "tiles";
    if (plan.forward[0].cmd == "tilemap.set_tile") {
        if (!result.contains("previous") || !result["previous"].is_number_integer() || !result.contains("col") ||
            !result.contains("row") || !result.contains("tile"))
            return false;
        if (result["previous"] == result["tile"]) {
            plan.noop = true;
            return true;
        }
        cells.push_back(Json::object({{"col", result["col"]}, {"row", result["row"]}, {"tile", result["previous"]}}));
    } else {
        if (!result.contains("previous") || !result["previous"].is_array()) return false;
        cells = result["previous"];
        if (result.contains("layer") && result["layer"] == "logic") layer = "logic";
        if (cells.empty()) {
            plan.noop = true;
            return true;
        }
    }
    plan.inverse.clear();
    plan.inverse.push_back(set_tiles_call(id, layer, std::move(cells)));
    return true;
}

bool finish_tile_diff(const World& w, UndoPlan& plan, const Json&) {
    if (plan.forward.empty()) return false;
    const Json& fargs = plan.forward[0].args;
    const char* idKey = fargs.contains("id") ? "id" : "entity";  // tilemap.from_map says "entity"
    if (!fargs.contains(idKey) || !fargs[idKey].is_string()) return false;
    const std::string id = fargs[idKey].get<std::string>();
    const Entity e = w.find(id);
    const Tilemap* tm = e.is_null() ? nullptr : w.get<Tilemap>(e);
    if (!tm || tm->tiles.size() != plan.tilesBefore.size()) return false;
    const TilemapSize size = tilemap_size(*tm);
    if (size.empty() || std::size_t(size.width) * std::size_t(size.height) != plan.tilesBefore.size()) return false;
    const std::int32_t* now = std::as_const(tm->tiles).data();
    Json cells = Json::array();
    for (std::size_t i = 0; i < plan.tilesBefore.size(); ++i)
        if (now[i] != plan.tilesBefore[i])
            cells.push_back(Json::object({{"col", int(i % std::size_t(size.width))},
                                          {"row", int(i / std::size_t(size.width))},
                                          {"tile", plan.tilesBefore[i]}}));
    plan.tilesBefore = {};
    if (cells.empty()) {
        plan.noop = true;
        return true;
    }
    plan.inverse.clear();
    plan.inverse.push_back(set_tiles_call(id, "tiles", std::move(cells)));
    return true;
}

// The table: one row per command that has an inverse.
const BuilderRow kBuilders[] = {
    {"scene.set_component", &plan_set_component, nullptr},
    {"scene.set_components", &plan_set_components, nullptr},
    {"scene.set_element", &plan_set_element, nullptr},
    {"scene.remove_component", &plan_remove_component, nullptr},
    {"postprocess.set", &plan_postprocess_set, nullptr},
    {"postprocess.apply_preset", &plan_postprocess_apply_preset, nullptr},
    {"scene.spawn", &plan_spawn, &finish_spawn},
    {"scene.destroy", &plan_destroy, nullptr},
    {"scene.set_parent", &plan_set_parent, nullptr},
    {"scene.paste_entities", &plan_paste, &finish_paste},
    {"bones.create", &plan_bones_create, &finish_bones_create},
    {"terrain.sculpt", &plan_terrain_edit, &finish_terrain_edit},
    {"terrain.paint", &plan_terrain_edit, &finish_terrain_edit},
    {"terrain.holes", &plan_terrain_edit, &finish_terrain_edit},
    {"terrain.generate", &plan_terrain_edit, &finish_terrain_edit},
    {"foliage.scatter", &plan_foliage_edit, &finish_foliage_edit},
    {"foliage.paint", &plan_foliage_paint, &finish_foliage_edit},
    {"foliage.clear", &plan_foliage_edit, &finish_foliage_edit},
    {"tilemap.set_tile", &plan_tile_set_tile, &finish_tile_edit},
    {"tilemap.set_tiles", &plan_tile_set_tiles, &finish_tile_edit},
    {"tilemap.fill", &plan_tile_fill, &finish_tile_edit},
    {"tilemap.stamp", &plan_tile_stamp, &finish_tile_edit},
    {"tilemap.paint_terrain", &plan_tile_paint_terrain, &finish_tile_diff},
    {"tilemap.retile", &plan_tile_retile, &finish_tile_diff},
    {"tilemap.from_map", &plan_tile_from_map, &finish_tile_diff},
};

const BuilderRow* find_row(const std::string& name) {
    for (const BuilderRow& r : kBuilders)
        if (name == r.name) return &r;
    return nullptr;
}

}  // namespace

std::optional<UndoPlan> plan_undo(const World& world, const std::string& name, const Json& args) {
    const BuilderRow* row = find_row(name);
    return row ? row->build(world, args) : std::nullopt;
}

std::optional<UndoCommand> set_components_forward(const World& world, const Json& args) {
    std::optional<Batch> b = resolve_batch(world, args);
    if (!b) return std::nullopt;
    return std::move(b->forward);
}

bool has_undo_builder(const std::string& name) { return find_row(name) != nullptr; }

bool has_undo_plan(const World& world, const std::string& name, const Json& args) {
    if (name == "scene.destroy") return destroy_has_plan(world, live_entity(world, args, "id"));  // no plan built
    return plan_undo(world, name, args).has_value();
}

bool finish_undo_plan(const World& world, const std::string& name, UndoPlan& plan, const Json& result) {
    const BuilderRow* row = find_row(name);
    return !row || !row->finish || row->finish(world, plan, result);
}

std::size_t terrain_undo_count(const UndoEntry& entry, const std::string& entityId) {
    if (entry.kind != UndoEntry::Kind::Command) return 0;
    std::size_t n = 0;
    for (const UndoCommand& c : entry.inverse)
        if (c.cmd == "terrain.undo" && c.args.is_object() && c.args.contains("entity") &&
            c.args["entity"].is_string() && c.args["entity"].get<std::string>() == entityId)
            ++n;
    return n;
}

namespace {
bool names_terrain(const UndoCommand& c, const char* cmd, const std::string& entityId) {
    return c.cmd == cmd && c.args.is_object() && c.args.contains("entity") && c.args["entity"].is_string() &&
           c.args["entity"].get<std::string>() == entityId;
}
}  // namespace

void number_terrain_steps(std::vector<UndoCommand>& forward, std::vector<UndoCommand>& inverse,
                          const std::string& entityId, std::uint64_t newest) {
    std::vector<UndoCommand*> undos, redos;
    for (UndoCommand& c : inverse)
        if (c.step == 0 && names_terrain(c, "terrain.undo", entityId)) undos.push_back(&c);
    for (UndoCommand& c : forward)
        if (c.step == 0 && names_terrain(c, "terrain.redo", entityId)) redos.push_back(&c);
    for (std::size_t k = 0; k < undos.size(); ++k)
        if (newest > k) undos[k]->step = newest - k;
    for (std::size_t k = 0; k < redos.size(); ++k) {
        const std::size_t back = redos.size() - 1 - k;  // the last one redoes the newest step
        if (newest > back) redos[k]->step = newest - back;
    }
}

TerrainDrop drop_terrain_steps(UndoStack& stack, const std::string& entityId, std::uint64_t lost) {
    TerrainDrop out;
    if (lost == 0) return out;
    stack.erase_if([&](UndoEntry& e) {
        if (e.kind != UndoEntry::Kind::Command) return false;
        const std::size_t removed = std::erase_if(e.inverse.edit(), [&](const UndoCommand& c) {
            return c.step != 0 && c.step <= lost && names_terrain(c, "terrain.undo", entityId);
        });
        const std::size_t redone = std::erase_if(e.forward.edit(), [&](const UndoCommand& c) {
            return c.step != 0 && c.step <= lost && names_terrain(c, "terrain.redo", entityId);
        });
        if (removed == 0 && redone == 0) return false;
        out.steps += removed;
        if (!e.inverse.empty()) {  // something else in the entry can still be undone: it stays, smaller
            e.refresh_bytes();
            return false;
        }
        ++out.entries;
        return true;
    });
    return out;
}

namespace {
// Takes out of the inverse and forward lists of every entry the foliage.undo / foliage.redo commands of `entityId` for which
// `gone(command)` is true; an entry left with nothing to undo leaves the list, one that keeps other commands stays (its bytes are
// estimated again).
template <class Gone>
FoliageDrop drop_foliage_commands(UndoStack& stack, const std::string& entityId, Gone gone) {
    FoliageDrop out;
    const auto mine = [&](const UndoCommand& c) {
        return (names_terrain(c, "foliage.undo", entityId) || names_terrain(c, "foliage.redo", entityId)) && gone(c);
    };
    // Every foliage result of every entity comes here, and most match nothing: a read-only pass first, so the stack is rebuilt
    // (erase_if moves every entry and counts its bytes again) only when a command goes.
    bool any = false;
    for (const UndoEntry& e : stack) {
        if (e.kind != UndoEntry::Kind::Command) continue;
        if (std::any_of(e.inverse.begin(), e.inverse.end(), mine) ||
            std::any_of(e.forward.begin(), e.forward.end(), mine)) {
            any = true;
            break;
        }
    }
    if (!any) return out;
    stack.erase_if([&](UndoEntry& e) {
        if (e.kind != UndoEntry::Kind::Command) return false;
        const std::size_t before = e.inverse.size() + e.forward.size();
        const std::size_t undos = std::size_t(std::count_if(e.inverse.begin(), e.inverse.end(), mine));
        std::erase_if(e.inverse.edit(), mine);
        std::erase_if(e.forward.edit(), mine);
        if (e.inverse.size() + e.forward.size() == before) return false;
        out.steps += undos;
        if (e.inverse.empty()) {
            ++out.entries;
            return true;
        }
        e.refresh_bytes();
        return false;
    });
    return out;
}
}  // namespace

FoliageDrop drop_foliage_steps(UndoStack& stack, const std::string& entityId, std::uint64_t historyId,
                               std::uint64_t lost) {
    return drop_foliage_commands(stack, entityId, [&](const UndoCommand& c) {
        return c.historyId != 0 && (c.historyId != historyId || c.step <= lost);
    });
}

FoliageDrop drop_foliage_all(UndoStack& stack, const std::string& entityId) {
    return drop_foliage_commands(stack, entityId, [](const UndoCommand&) { return true; });
}

}  // namespace fa::editor
