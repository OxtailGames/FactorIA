#include "fa/live/scene_patch.h"

#include <cmath>
#include <cstdint>

#include "fa/core/reflect.h"
#include "fa/live/protocol.h"
#include "fa/scene/components.h"
#include "fa/scene/floating_origin.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"

namespace fa::live {
namespace {

constexpr std::size_t kMaxNotes = 32;

const Json* member(const Json& object, const char* key) {
    if (!object.is_object()) return nullptr;
    auto it = object.find(key);
    return it != object.end() ? &*it : nullptr;
}

// The place among the siblings; -1 (the end) for anything that is not one.
int index_of(const Json& object) {
    const Json* i = member(object, "index");
    if (!i || !i->is_number_integer()) return -1;
    const auto v = i->get<std::int64_t>();
    return v >= 0 && v < 1000000 ? static_cast<int>(v) : -1;
}

// All the fields at once; when that fails, one by one, so that one field the game made impossible (a reference to an
// entity it destroyed) does not hold back the others.
template <class Apply>
void apply_fields(const Json& fields, const std::string& where, PatchOutcome& out, const Apply& apply) {
    if (!fields.is_object() || apply(fields)) return;
    for (const auto& [key, value] : fields.items()) {
        Json one = Json::object();
        one[key] = value;
        const Result<void> r = apply(one);
        if (!r) out.note(where + "." + key + ": " + r.error().message);
    }
}

// The patch writes positions as the scene file does, relative to the file's "origin" (0 without one); the running world
// may have rebased since. The result is what place_loaded_entities takes: the file's origin minus the world's.
Vec3 file_to_world(const World& world, const Json& patch) {
    DVec3 file{};
    if (const Json* o = member(patch, "origin");
        o && o->is_array() && o->size() == 3 && (*o)[0].is_number() && (*o)[1].is_number() && (*o)[2].is_number()) {
        const DVec3 v{(*o)[0].get<double>(), (*o)[1].get<double>(), (*o)[2].get<double>()};
        if (std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z)) file = v;
    }
    const DVec3 d = file - world.origin();
    return {float(d.x), float(d.y), float(d.z)};
}

// Whether an entry of "change" writes something a rebase shifts: a new parent, or a component that holds a position.
bool writes_positions(const Json& change) {
    if (member(change, "parent")) return true;
    constexpr const char* kShifted[] = {"Transform", "Parallax", "Joint2D", "Joint3D", "NavLink3D", "LightProbeGroup"};
    const Json* set = member(change, "set");
    const Json* remove = member(change, "remove");
    for (const char* name : kShifted) {
        if (set && member(*set, name)) return true;
        if (remove && remove->is_array())
            for (const Json& r : *remove)
                if (r.is_string() && r.get_ref<const std::string&>() == name) return true;
    }
    return false;
}

}  // namespace

void PatchOutcome::note(std::string line) {
    if (notes.size() < kMaxNotes) notes.push_back(std::move(line));
}

PatchOutcome apply_scene_patch(World& world, const Json& patch) {
    PatchOutcome out;
    const Json empty = Json::array();
    auto list = [&](const char* key) -> const Json& {
        const Json* v = member(patch, key);
        return v && v->is_array() ? *v : empty;
    };
    // The entity an id names (null when `id` is not a string or names none).
    auto find = [&](const Json* id) {
        return id && id->is_string() ? world.find_by_id(id->get_ref<const std::string&>()) : kNullEntity;
    };

    const Vec3 toWorld = file_to_world(world, patch);
    const bool shifted = toWorld.x != 0.0f || toWorld.y != 0.0f || toWorld.z != 0.0f;

    // 1. New entities, parents first. References between them resolve once all exist.
    LoadReport report;
    for (const Json& s : list("spawn")) {
        const Json* entity = member(s, "entity");
        if (!entity || !entity->is_object()) continue;
        const std::string id = string_field(*entity, "id");
        if (!id.empty() && world.find_by_id(id) != kNullEntity) {
            out.note("not spawned: the running game already has an entity '" + id + "'");
            continue;
        }
        const Json* parentId = member(s, "parent");
        const Entity parent = find(parentId);
        if (parentId && parentId->is_string() && parent == kNullEntity) {
            out.note("not spawned: '" + id + "' goes under '" + parentId->get<std::string>() + "', which is gone");
            continue;
        }
        if (entity_from_json(world, *entity, parent, report, "<live>", "", index_of(s), true) != kNullEntity)
            ++out.spawned;
    }
    for (const DeferredRef& ref : report.deferred) {
        if (!world.alive(ref.owner) || !ref.type || !ref.field) continue;
        Json fields = Json::object();
        fields[ref.field->name] = ref.id;
        const Result<void> r = patch_component(world, ref.owner, *ref.type, fields);
        if (!r) out.note(world.id_of(ref.owner) + "." + ref.field->name + ": " + r.error().message);
    }
    for (const LoadMessage& m : report.messages)
        if (m.severity == LoadMessage::Severity::Error) out.note(m.to_string());
    // With "connected" known by now: the world-space fields, placed as a scene added to this world is.
    place_loaded_entities(world, report.created, toWorld, false);

    // 2. Changed entities.
    for (const Json& c : list("change")) {
        const std::string id = string_field(c, "id");
        const Entity e = id.empty() ? kNullEntity : world.find_by_id(id);
        if (e == kNullEntity) {
            out.note("not changed: the running game has no entity '" + id + "'");
            continue;
        }
        ++out.changed;
        // What the entity holds in world space goes back to the file's origin, takes the change and comes to the world's
        // again: a position, a reparent to or from the root and a joint's "connected" then mean what they do in the file.
        const bool moves = shifted && writes_positions(c);
        if (moves) place_loaded_entities(world, {e}, -toWorld, false);
        if (const Json* v = member(c, "name"); v && v->is_string()) {
            world.info(e).name = v->get<std::string>();
            world.bump_revision(e);
        }
        if (const Json* v = member(c, "tags"); v && v->is_array()) {
            std::vector<std::string> tags;
            for (const Json& t : *v)
                if (t.is_string()) tags.push_back(t.get<std::string>());
            world.info(e).tags = std::move(tags);
            world.bump_revision(e);
        }
        if (const Json* v = member(c, "active"); v && v->is_boolean()) world.set_active(e, v->get<bool>());
        if (const Json* v = member(c, "parent")) {
            const Entity parent = find(v);
            if (v->is_string() && parent == kNullEntity) {
                out.note(id + ": its new parent '" + v->get<std::string>() + "' is gone");
            } else if (parent != kNullEntity && !world.check_set_parent(e, parent)) {
                out.note(id + ": cannot move it under '" + world.id_of(parent) + "'");
            } else {
                world.set_parent(e, parent, false, index_of(c));
            }
        }
        if (const Json* set = member(c, "set"); set && set->is_object()) {
            for (const auto& [name, fields] : set->items()) {
                const TypeInfo* type = TypeRegistry::global().find(name);
                if (!type) {
                    out.note(id + ": this player has no component '" + name + "'");
                    continue;
                }
                if (fields.is_object() && fields.empty()) {
                    world.add(e, *type);
                    world.bump_revision(e);
                    continue;
                }
                apply_fields(fields, id + "." + name, out,
                             [&](const Json& f) { return patch_component(world, e, *type, f, PatchSource::File); });
            }
        }
        if (const Json* remove = member(c, "remove"); remove && remove->is_array()) {
            for (const Json& name : *remove) {
                const TypeInfo* type =
                    name.is_string() ? TypeRegistry::global().find(name.get_ref<const std::string&>()) : nullptr;
                if (type && type->name != "Transform" && type->name != "EntityInfo" && world.get(e, *type)) {
                    world.remove(e, *type);
                    world.bump_revision(e);
                }
            }
        }
        if (moves) place_loaded_entities(world, {e}, toWorld, false);
    }

    // 3. Removed subtrees, after whatever moved out of them.
    for (const Json& id : list("destroy")) {
        const Entity e = find(&id);
        if (e == kNullEntity) continue;  // the game got there first
        world.destroy(e);
        ++out.destroyed;
    }
    world.flush();

    if (const Json* settings = member(patch, "settings"))
        apply_fields(*settings, "settings", out, [&](const Json& f) { return patch_settings(world, f); });
    return out;
}

}  // namespace fa::live
