#include "fa/tooling/live_diff.h"

#include <algorithm>
#include <map>
#include <set>

#include "fa/core/reflect.h"
#include "fa/live/protocol.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"

namespace fa {
namespace {

// The ids the document writes itself, in any depth of "entities" and "children".
void declared_ids(const Json& list, std::set<std::string>& ids, std::string& duplicate) {
    if (!list.is_array()) return;
    for (const Json& e : list) {
        if (!e.is_object()) continue;
        const std::string id = live::string_field(e, "id");
        if (!id.empty() && !ids.insert(id).second) duplicate = id;
        if (auto c = e.find("children"); c != e.end()) declared_ids(*c, ids, duplicate);
    }
}

struct Node {
    Entity entity;
    std::string parent;  // its id, "" for a root
    std::string path;    // the names from the root, each with its place among the siblings of the same name
    int index = 0;       // the place among the siblings
};
struct Tree {
    std::map<std::string, Node> byId;
    std::vector<std::string> order;  // parents before children

    void add(const World& world, const std::vector<Entity>& list, const std::string& parent, const std::string& path) {
        std::map<std::string, int> sameName;
        int index = 0;
        for (Entity e : list) {
            const EntityInfo& info = world.info(e);
            Node node{e, parent, path + "/" + info.name + "#" + std::to_string(sameName[info.name]++), index++};
            const std::string here = node.path;
            byId.emplace(info.id, std::move(node));
            order.push_back(info.id);
            add(world, world.children(e), info.id, here);
        }
    }
};

bool is_auto_id(const std::string& id) {
    return id.size() > 1 && id[0] == 'e' && id.find_first_not_of("0123456789", 1) == std::string::npos;
}

Json entity_data(const World& world, Entity e, bool defaults) {
    EntityJsonOptions o;
    o.includeChildren = false;
    o.includeDefaults = defaults;
    o.prefabs = PrefabSave::Marks;
    return entity_to_json(world, e, o);
}

Json optional_parent(const std::string& id) { return id.empty() ? Json() : Json(id); }

SceneDiff reload_because(SceneDiff diff, std::string why) {
    diff.reload = true;
    diff.reason = std::move(why);
    diff.patch = Json();
    return diff;
}

const Json& components_of(const Json& entity) {
    static const Json none = Json::object();
    auto it = entity.find("components");
    return it != entity.end() && it->is_object() ? *it : none;
}

}  // namespace

SceneDiff diff_scenes(const Json& before, const Json& after, std::string_view source) {
    SceneDiff diff;
    World a, b;
    load_scene(a, before, source);
    const LoadReport report = load_scene(b, after, source);
    for (const LoadMessage& m : report.messages)
        if (m.severity == LoadMessage::Severity::Error && diff.errors.size() < 8) diff.errors.push_back(m.to_string());

    auto top = [](const Json& doc, const char* key) {
        if (!doc.is_object()) return Json();
        auto it = doc.find(key);
        return it != doc.end() ? *it : Json();
    };
    if (top(before, "origin") != top(after, "origin")) return reload_because(diff, "the origin of the world changed");

    std::set<std::string> declaredA, declaredB;
    std::string duplicate;
    declared_ids(top(before, "entities"), declaredA, duplicate);
    declared_ids(top(after, "entities"), declaredB, duplicate);
    if (!duplicate.empty()) return reload_because(diff, "two entities have the id '" + duplicate + "'");

    Tree ta, tb;
    ta.add(a, a.roots(), "", "");
    tb.add(b, b.roots(), "", "");

    // An entity that "a" holds under the same names and places but with no "id" of its own.
    auto unnamed_at = [&](const std::string& path) {
        for (const auto& [id, node] : ta.byId)
            if (node.path == path && !declaredA.count(id)) return true;
        return false;
    };

    // The ids must name the same entities on both sides.
    std::set<std::string> added;
    for (const std::string& id : tb.order) {
        const Node& nb = tb.byId.at(id);
        const auto found = ta.byId.find(id);
        if (found == ta.byId.end()) {
            // A new entity can be patched in when the device will give it the same id: one the file (or a prefab) writes.
            const bool fromPrefab = !is_auto_id(id) && added.count(nb.parent) > 0;
            if (!declaredB.count(id) && !fromPrefab && unnamed_at(nb.path))
                return reload_because(diff,
                                      "entities without an \"id\" are numbered as they are read, and one added or "
                                      "removed before '" +
                                          b.info(nb.entity).name +
                                          "' gives it another number: give it an \"id\" to patch the scene");
            if (!declaredB.count(id) && !fromPrefab)
                return reload_because(diff, b.info(nb.entity).fromPrefab
                                                ? "a prefab instance was added whose children have no id in the "
                                                  "prefab file, so the running game cannot be given the same ids"
                                                : "an entity without an \"id\" was added ('" + b.info(nb.entity).name +
                                                      "'): give new entities an id to patch them in");
            added.insert(id);
            continue;
        }
        const Node& na = found->second;
        if (!(declaredA.count(id) && declaredB.count(id)) && na.path != nb.path)
            return reload_because(diff, "entities without an \"id\" are not where they were, so '" + id +
                                            "' may name another one: give the entities an id to patch them");
        if (a.info(na.entity).prefab != b.info(nb.entity).prefab)
            return reload_because(diff, "'" + id + "' is an instance of another prefab now");
    }

    // A running game keeps the top-level entities in the order it created them (it is the order it draws them in), and a
    // patch can only add at the end.
    std::vector<std::string> kept, wanted;
    // A child moved to the top level keeps its place in the order of creation, so every entity is looked at, not only the
    // roots of before.
    for (Entity e : a.entities()) {
        const std::string& id = a.info(e).id;
        if (const auto it = tb.byId.find(id); it != tb.byId.end() && it->second.parent.empty()) kept.push_back(id);
    }
    for (const std::string& id : tb.order)
        if (tb.byId.at(id).parent.empty() && added.count(id)) kept.push_back(id);
    for (Entity e : b.roots()) wanted.push_back(b.info(e).id);
    if (kept != wanted)
        return reload_because(diff, "the order of the top-level entities changed: a running game keeps the order it "
                                    "created them in, and can only add at the end");

    Json spawn = Json::array(), change = Json::array(), destroy = Json::array();
    for (const std::string& id : tb.order) {
        const Node& nb = tb.byId.at(id);
        if (added.count(id)) {
            spawn.push_back(Json::object({{"parent", optional_parent(nb.parent)},
                                          {"index", nb.index},
                                          {"entity", entity_data(b, nb.entity, false)}}));
            continue;
        }
        const Node& na = ta.byId.at(id);
        const Json ja = entity_data(a, na.entity, true), jb = entity_data(b, nb.entity, true);
        const EntityInfo &ia = a.info(na.entity), &ib = b.info(nb.entity);
        Json entry = Json::object();
        if (ia.name != ib.name) entry["name"] = ib.name;
        if (ia.tags != ib.tags) entry["tags"] = ib.tags;
        if (ia.active != ib.active) entry["active"] = ib.active;
        bool moved = na.parent != nb.parent;
        if (!moved && !nb.parent.empty()) {
            // Its place among the siblings both versions have (a sibling added or removed does not move it).
            auto place = [&](const World& world, const Node& node, const Tree& other) {
                int before_ = 0;
                for (Entity s : world.children(world.parent(node.entity))) {
                    if (s == node.entity) break;
                    const auto it = other.byId.find(world.id_of(s));
                    if (it != other.byId.end() && it->second.parent == node.parent) ++before_;
                }
                return before_;
            };
            moved = place(a, na, tb) != place(b, nb, ta);
        }
        if (moved) {
            entry["parent"] = optional_parent(nb.parent);
            entry["index"] = nb.index;
        }

        const Json &ca = components_of(ja), &cb = components_of(jb);
        Json set = Json::object(), remove = Json::array();
        for (const auto& [name, fields] : cb.items()) {
            const auto old = ca.find(name);
            if (old == ca.end()) {
                const Json compact = entity_data(b, nb.entity, false);
                const Json& written = components_of(compact);
                const auto w = written.find(name);
                set[name] = w != written.end() ? *w : Json::object();
                continue;
            }
            Json changed = Json::object();
            for (const auto& [field, value] : fields.items()) {
                const auto was = old->find(field);
                if (was == old->end() || *was != value) changed[field] = value;
            }
            for (const auto& item : old->items())
                if (!fields.contains(item.key()))
                    return reload_because(diff, "'" + id + "' no longer writes " + name + "." + item.key());
            if (!changed.empty()) set[name] = std::move(changed);
        }
        for (const auto& item : ca.items())
            if (!cb.contains(item.key())) remove.push_back(item.key());
        if (!set.empty()) entry["set"] = std::move(set);
        if (!remove.empty()) entry["remove"] = std::move(remove);
        if (!entry.empty()) {
            Json named = Json::object({{"id", id}});
            named.update(entry);
            change.push_back(std::move(named));
        }
    }
    for (const std::string& id : ta.order) {
        if (tb.byId.count(id)) continue;
        const std::string& parent = ta.byId.at(id).parent;
        if (parent.empty() || tb.byId.count(parent)) destroy.push_back(id);  // the root of what goes
    }

    Json settings = Json::object();
    if (const TypeInfo* type = TypeRegistry::global().find("SceneSettings")) {
        for (const FieldInfo& f : type->fields) {
            if (!f.serialized) continue;
            const Json va = field_to_json(f, &a.settings()), vb = field_to_json(f, &b.settings());
            if (va != vb) settings[f.name] = vb;
        }
    }

    Json patch = Json::object();
    if (!settings.empty()) patch["settings"] = std::move(settings);
    if (!spawn.empty()) patch["spawn"] = std::move(spawn);
    if (!change.empty()) patch["change"] = std::move(change);
    if (!destroy.empty()) patch["destroy"] = std::move(destroy);
    if (!patch.empty()) {
        if (const Json origin = top(after, "origin"); !origin.is_null()) patch["origin"] = origin;
        if (live::json_text(patch).size() > live::kMaxJsonBytes - 65536)
            return reload_because(diff, "the change is larger than a patch may be");
        diff.patch = std::move(patch);
    }
    return diff;
}

}  // namespace fa
