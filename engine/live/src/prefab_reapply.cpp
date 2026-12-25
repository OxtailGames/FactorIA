#include "prefab_reapply.h"

#include <algorithm>
#include <map>
#include <vector>

#include "fa/core/reflect.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"

namespace fa::live {
namespace {

std::vector<Entity> instances_of(const World& live, const std::string& path) {
    std::vector<Entity> out;
    for (const Entity e : live.entities())
        if (live.info(e).prefab == path) out.push_back(e);
    return out;
}

// The children the prefab made (not the ones added under the instance), each named with how many of that name came
// before it: the game may have destroyed or added some since.
std::map<std::pair<std::string, int>, Entity> prefab_children(const World& world, Entity e, bool marked) {
    std::map<std::pair<std::string, int>, Entity> out;
    std::map<std::string, int> seen;
    for (const Entity c : world.children(e)) {
        if (marked && !world.info(c).fromPrefab) continue;
        const std::string& name = world.info(c).name;
        out.emplace(std::pair{name, seen[name]++}, c);
    }
    return out;
}

bool has_type(const std::vector<const TypeInfo*>& types, const TypeInfo* t) {
    return std::find(types.begin(), types.end(), t) != types.end();
}

struct Reapply {
    World& live;
    const PrefabShot& before;
    const PrefabShot& after;
    PatchOutcome& out;
    bool structure = false;  // the prefab gained or lost children

    void node(Entity instance, Entity was, Entity is) {
        if (entity(instance, was, is)) ++out.changed;
        const auto old = prefab_children(before.world, was, false), now = prefab_children(after.world, is, false);
        const auto here = prefab_children(live, instance, true);
        for (const auto& [key, child] : old) {
            const auto next = now.find(key);
            if (next == now.end()) {
                structure = true;
                continue;
            }
            if (const auto mine = here.find(key); mine != here.end()) node(mine->second, child, next->second);
        }
        for (const auto& [key, child] : now)
            if (!old.count(key)) structure = true;
    }

    bool entity(Entity e, Entity was, Entity is) {
        bool changed = false;
        const std::vector<const TypeInfo*> old = before.world.components_of(was), now = after.world.components_of(is);
        const std::vector<const TypeInfo*> mine = live.components_of(e);
        for (const TypeInfo* t : now) {
            if (t->name == "EntityInfo") continue;
            const Json value = component_to_json(after.world, is, *t, true);
            if (!has_type(old, t)) {
                if (!has_type(mine, t)) changed = patch(e, *t, value) || changed;
                continue;
            }
            if (!has_type(mine, t)) continue;  // the game removed it
            const Json previous = component_to_json(before.world, was, *t, true);
            const Json current = component_to_json(live, e, *t, true);
            for (const auto& [field, next] : value.items()) {
                const auto a = previous.find(field);
                const auto c = current.find(field);
                if (a == previous.end() || *a == next || c == current.end() || *c != *a) continue;
                changed = patch(e, *t, Json::object({{field, next}})) || changed;
            }
        }
        for (const TypeInfo* t : old) {
            if (t->name == "EntityInfo" || t->name == "Transform" || has_type(now, t) || !has_type(mine, t)) continue;
            if (component_to_json(live, e, *t, true) != component_to_json(before.world, was, *t, true)) continue;
            live.remove(e, *t);
            live.bump_revision(e);
            changed = true;
        }
        return changed;
    }

    bool patch(Entity e, const TypeInfo& type, const Json& fields) {
        const Result<void> r = patch_component(live, e, type, fields, PatchSource::File);
        if (!r) out.note(live.id_of(e) + "." + type.name + ": " + r.error().message);
        return r.ok();
    }
};

}  // namespace

std::unique_ptr<PrefabShot> shoot_prefab(const World& live, const std::string& path) {
    if (instances_of(live, path).empty()) return nullptr;
    auto shot = std::make_unique<PrefabShot>();
    LoadReport report;
    shot->root = instantiate_prefab(shot->world, path, kNullEntity, report);
    return shot->root == kNullEntity ? nullptr : std::move(shot);
}

void reapply_prefab(World& live, const std::string& path, const PrefabShot& before, const PrefabShot& after,
                    PatchOutcome& out) {
    Reapply r{live, before, after, out};
    for (const Entity e : instances_of(live, path))
        if (live.alive(e)) r.node(e, before.root, after.root);
    if (r.structure) out.note(path + ": it gained or lost children; the instances already in the game keep theirs");
}

}  // namespace fa::live
