#include "fa/scene/serialize.h"
#include "fa/scene/geo_cache_player.h"
#include "fa/scene/net_codec.h"
#include "fa/scene/networked.h"
#include "fa/scene/terrain.h"
#include "fa/scene/xr_origin.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <iterator>
#include <limits>
#include <set>
#include <span>
#include <unordered_map>

#include "fa/core/deprecation.h"
#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/aircraft.h"
#include "fa/scene/bounds.h"
#include "fa/scene/component_features.h"
#include "fa/scene/floating_origin.h"
#include "fa/scene/particles.h"
#include "fa/scene/shells.h"
#include "fa/scene/spline.h"
#include "fa/scene/spline_junction.h"
#include "fa/scene/spline_mesh.h"
#include "fa/scene/soft_body2d.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/water.h"
#include "fa/scene/tilemap.h"
#include "fa/scene/voxel_volume.h"
#include "serialize_internal.h"

namespace fa {

constexpr const char* kSceneFormat = "factoria.scene/1";
constexpr const char* kPrefabFormat = "factoria.prefab/1";

// ------------------------------------------------------------ LoadReport --
std::string LoadMessage::to_string() const {
    std::string s = source;
    if (!pointer.empty()) s += "#" + pointer;
    s += ": " + message;
    if (!hint.empty()) s += " (hint: " + hint + ")";
    return s;
}

bool LoadReport::ok() const { return error_count() == 0; }

std::size_t LoadReport::error_count() const {
    return std::size_t(std::count_if(messages.begin(), messages.end(),
                                     [](const LoadMessage& m) { return m.severity == LoadMessage::Severity::Error; }));
}

std::string LoadReport::summary() const {
    std::size_t errors = error_count(), warnings = messages.size() - errors;
    std::string s = "Loaded " + std::to_string(created.size()) + " entities with " + std::to_string(errors) +
                    (errors == 1 ? " error" : " errors") + " and " + std::to_string(warnings) +
                    (warnings == 1 ? " warning" : " warnings");
    s += messages.empty() ? "." : ":";
    for (const LoadMessage& m : messages)
        s += std::string("\n  [") + (m.severity == LoadMessage::Severity::Error ? "error" : "warning") + "] " +
             m.to_string();
    return s;
}

namespace {

std::string escape_token(const std::string& s) {
    std::string out;
    for (char c : s) {
        if (c == '~')
            out += "~0";
        else if (c == '/')
            out += "~1";
        else
            out += c;
    }
    return out;
}

bool is_special_type(const TypeInfo& t) { return t.name == "EntityInfo" || t.name == "SceneSettings"; }

const std::vector<std::string>& entity_keys() {
    static const std::vector<std::string> keys = {"id", "name", "tags", "active", "prefab", "components", "children"};
    return keys;
}

std::vector<std::string> component_names() {
    std::vector<std::string> out;
    for (const TypeInfo* t : TypeRegistry::global().all())
        if (!is_special_type(*t)) out.push_back(t->name);
    return out;
}

EntityInfo& info_of(World& w, Entity e) { return w.info(e); }

// Entity id string for JSON; null if the reference is empty or dead.
Json entity_ref_json(const World& w, Entity target) {
    if (target.is_null() || !w.alive(target)) return nullptr;
    return w.id_of(target);
}

// --------------------------------------------------------------- loading --
// Pending Entity-typed field assignment, resolved after every entity exists.
struct PendingRef {
    Entity owner;
    const TypeInfo* type;
    const FieldInfo* field;
    Json value;
    std::string pointer;
};

// A Joint2D or Joint3D of a prefab file that names an entity of the same file means the one of the instance being loaded, not
// whatever entity of the scene already has that id (the second instance of a ragdoll). So before an instance is created,
// every node of the file gets a key "<mark>scope<mark>id" and such a joint holds that key instead. The other entity
// fields keep the id as written.
constexpr char kPrefabMark = '\x1f';

void collect_node_ids(const Json& node, std::set<std::string>& ids) {
    if (node.contains("id") && node["id"].is_string()) ids.insert(node["id"].get<std::string>());
    if (node.contains("children") && node["children"].is_array())
        for (const Json& c : node["children"]) collect_node_ids(c, ids);
}

void scope_prefab_joints(Json& node, const std::set<std::string>& ids, const std::string& scope) {
    if (!node.is_object()) return;
    if (node.contains("id") && node["id"].is_string()) {
        const std::string key = scope + node["id"].get<std::string>();
        node[key] = true;
    }
    if (node.contains("components") && node["components"].is_object()) {
        for (auto c = node["components"].begin(); c != node["components"].end(); ++c) {
            if (!iequals(c.key(), "Joint3D") && !iequals(c.key(), "Joint2D")) continue;
            if (!c->is_object()) continue;
            for (auto v = c->begin(); v != c->end(); ++v) {
                if (!iequals(v.key(), "connected") && !iequals(v.key(), "referenceBody")) continue;
                if (v->is_string() && ids.count(v->get<std::string>()) != 0) *v = scope + v->get<std::string>();
            }
        }
    }
    if (node.contains("children") && node["children"].is_array())
        for (Json& c : node["children"]) scope_prefab_joints(c, ids, scope);
}

class Loader {
public:
    Loader(World& w, LoadReport& r, std::string source) : world_(w), report_(r), source_(std::move(source)) {}

    void message(LoadMessage::Severity sev, const std::string& ptr, std::string msg, std::string hint = {}) {
        if (!hint.empty() && !note_.empty()) hint += " " + note_;
        report_.messages.push_back({sev, source_, ptr, std::move(msg), std::move(hint)});
    }
    void error(const std::string& ptr, std::string msg, std::string hint = {}) {
        message(LoadMessage::Severity::Error, ptr, std::move(msg), std::move(hint));
    }
    void warn(const std::string& ptr, std::string msg, std::string hint = {}) {
        message(LoadMessage::Severity::Warning, ptr, std::move(msg), std::move(hint));
    }

    // `inContent`: the entity is part of the content of a prefab (EntityInfo::fromPrefab).
    Entity load_entity(const Json& jIn, Entity parent, const std::string& ptr, bool quietIds, bool inContent = false);
    // Applies EntityInfo-style keys (id, name, tags, active).
    void apply_info_key(Entity e, const std::string& key, const Json& v, const std::string& ptr, bool quietIds);
    // Adds/patches a component from JSON. Returns false if nothing could be applied.
    bool apply_component(Entity e, const TypeInfo& type, const Json& fields, const std::string& ptr,
                         bool deferEntities);
    void resolve_pending();
    void defer_missing_refs() { deferMissing_ = true; }
    // A streamed cell loads under `root`: an entity reference reaches only what the cell holds or what is outside every cell.
    void set_cell_root(Entity root) { cellRoot_ = root; }
    // The values come from a script or a command, not from a file: no read-only field, saved or not.
    void set_edit(bool edit) { edit_ = edit; }
    // The JSON came from another machine: nothing it names may leave the project (fa/scene/net_codec.h).
    void set_network() { network_ = true; }
    World& world() { return world_; }

private:
    bool expand_prefab(const Json& j, const std::string& ptr, Json& out);
    bool apply_child_overrides(Json& root, const Json& overrides, const std::string& ptr,
                               const std::string& prefabPath);
    void resolve_one(const PendingRef& ref);

    World& world_;
    LoadReport& report_;
    std::string source_;
    std::string note_;  // appended to hints while inside a prefab-expanded entity
    std::vector<PendingRef> pending_;
    int prefabScopes_ = 0;                                 // prefab instances expanded so far
    std::unordered_map<std::string, Entity> prefabNodes_;  // scope_prefab_joints key -> the entity created for the node
    bool deferMissing_ =
        false;  // a reference to an id that does not exist yet is a warning and goes to report_.deferred
    std::vector<std::string> prefabStack_;
    bool edit_ = false;
    bool network_ = false;
    std::set<std::string>
        ownStrings_;                 // with network_: what the project's own prefabs say, true whoever asked for them
    Entity cellRoot_ = kNullEntity;  // set while a streamed cell loads (SceneLoadOptions::streamedCell)
};

void Loader::apply_info_key(Entity e, const std::string& key, const Json& v, const std::string& ptr, bool quietIds) {
    EntityInfo& inf = info_of(world_, e);
    if (key == "id") {
        if (!v.is_string() || v.get<std::string>().empty()) {
            error(ptr, "'id' must be a non-empty string, got " + describe_json_value(v),
                  "Example: \"id\": \"player\".");
            return;
        }
        const std::string& want = v.get_ref<const std::string&>();
        if (inf.id == want) return;
        Entity other = world_.find_by_id(want);
        if (!other.is_null() && other != e) {
            // Pick the next free suffix, exactly like World::create does.
            std::string unique = want;
            for (int n = 2; !world_.find_by_id(unique).is_null(); ++n) unique = want + "_" + std::to_string(n);
            if (!quietIds)
                warn(ptr, "id '" + want + "' is already used; renamed to '" + unique + "'",
                     "Entity ids must be unique within a scene. References to '" + want +
                         "' point at the first entity with that id. "
                         "If the file lists entities that a script also spawns at start, it was probably saved by an "
                         "older engine "
                         "that wrote script-spawned entities into the scene: delete those entries from the scene file "
                         "(the script "
                         "creates them again on load). Otherwise give the entities different ids.");
            (void)world_.set_id(e, unique);
        } else {
            (void)world_.set_id(e, want);
        }
    } else if (key == "name") {
        if (!v.is_string())
            error(ptr, "'name' must be a string, got " + describe_json_value(v));
        else
            inf.name = v.get<std::string>();
    } else if (key == "active") {
        if (!v.is_boolean())
            error(ptr, "'active' must be true or false, got " + describe_json_value(v));
        else
            inf.active = v.get<bool>();
    } else if (key == "tags") {
        if (!v.is_array()) {
            error(ptr, "'tags' must be an array of strings, got " + describe_json_value(v),
                  "Example: \"tags\": [\"enemy\", \"flying\"].");
            return;
        }
        std::vector<std::string> tags;
        for (std::size_t i = 0; i < v.size(); ++i) {
            if (!v[i].is_string()) {
                error(ptr + "/" + std::to_string(i), "tag must be a string, got " + describe_json_value(v[i]));
                continue;
            }
            tags.push_back(v[i].get<std::string>());
        }
        inf.tags = std::move(tags);
    }
}

bool Loader::apply_component(Entity e, const TypeInfo& type, const Json& fieldsIn, const std::string& ptr,
                             bool deferEntities) {
    if (type.name == "EntityInfo") {
        error(
            ptr, "EntityInfo is not a component entry; its fields are the entity's top-level keys",
            "Write \"id\", \"name\", \"tags\" and \"active\" directly on the entity instead of under \"components\".");
        return false;
    }
    if (type.name == "SceneSettings") {
        error(ptr, "SceneSettings is not a component",
              "Scene-wide values go under the top-level \"settings\" key of the scene file.");
        return false;
    }
    if (!fieldsIn.is_object() && !fieldsIn.is_null()) {
        error(ptr,
              "component '" + type.name + "' must be a JSON object of field values, got " +
                  describe_json_value(fieldsIn),
              "Example: \"" + type.name + "\": {\"" + (type.fields.empty() ? "field" : type.fields[0].name) +
                  "\": ...}. Use {} for all defaults.");
        return false;
    }
    // A deprecated component or field still loads; the first load in the process says what replaces it (docs/design/ARCHITECTURE_CORE.md,
    // "Deprecations"). The table is empty in an exported game, and in a tool it names few components: `deprecatedType` (a lock-free Bloom
    // filter by component name) keeps every other component from building keys or taking the table's lock.
    const bool deprecatedType = Deprecations::global().may_contain_component(type.name);
    if (deprecatedType)
        if (std::string text = Deprecations::global().take_warning(kDeprecatedComponents, type.name); !text.empty())
            warn(ptr, std::move(text),
                 "The component keeps working until it is removed (its page in docs/reference says what to use).");
    void* obj = world_.add(e, type);
    if (fieldsIn.is_null()) return true;
    // A Tilemap's `tiles` may be written as an array of rows: it is stored flat, and the rows set width and height.
    Json flattened;
    if (type.name == "Tilemap") {
        const bool rows = tilemap_rows_form(fieldsIn);
        const bool logicRows = tilemap_logic_rows_form(fieldsIn);
        if (rows || logicRows) flattened = fieldsIn;
        const std::vector<TilemapIssue> issues =
            rows ? flatten_tilemap_rows(flattened) : check_tilemap_tiles_json(fieldsIn);
        // After the tiles: their rows set width and height, which the logic rows must match.
        const std::vector<TilemapIssue> logicIssues =
            logicRows ? flatten_tilemap_logic_rows(flattened) : std::vector<TilemapIssue>();
        for (const TilemapIssue& issue : issues) error(ptr + issue.pointer, issue.message, issue.hint);
        for (const TilemapIssue& issue : logicIssues) error(ptr + issue.pointer, issue.message, issue.hint);
        if (!issues.empty()) {
            if (!rows && !logicRows) flattened = fieldsIn;
            flattened.erase("tiles");  // reported once: not again as a wrong field value
        }
        if (!logicIssues.empty()) flattened.erase("logic");
    }
    const Json& fields = flattened.is_null() ? fieldsIn : flattened;
    std::vector<std::string> fieldNames;
    for (const FieldInfo& f : type.fields) fieldNames.push_back(f.name);

    for (auto it = fields.begin(); it != fields.end(); ++it) {
        std::string key = it.key();
        std::string fptr = ptr + "/" + escape_token(key);
        const FieldInfo* f = type.field(key);
        if (!f) {
            for (const FieldInfo& cand : type.fields)
                if (iequals(cand.name, key)) {
                    f = &cand;
                    break;
                }
            if (f) {
                warn(fptr, "field '" + key + "' of " + type.name + " should be spelled '" + f->name + "'",
                     "Field names are case-sensitive camelCase; accepted anyway.");
            } else {
                std::string removed = removed_field_hint(type.name, key);
                error(fptr, "Unknown field '" + key + "' on " + type.name,
                      removed.empty() ? did_you_mean(key, fieldNames) : std::move(removed));
                continue;
            }
        }
        if (deprecatedType)
            if (std::string text =
                    Deprecations::global().take_warning(kDeprecatedComponents, type.name + "." + f->name);
                !text.empty())
                warn(fptr, std::move(text),
                     "The field keeps working until it is removed (the component's page in docs/reference says what to "
                     "use).");
        // A read-only field that is saved (a Vehicle's rpm and gear) is state save_scene wrote: it loads back. Scripts
        // and commands cannot set it (PatchSource::Edit).
        if (f->readOnly && (edit_ || !f->serialized)) {
            error(fptr, "Field '" + type.name + "." + f->name + "' is read-only",
                  "Remove it; the engine maintains this value.");
            continue;
        }
        if (network_) {
            if (std::string why = net::net_field_problem(type.name, *f, it.value(), &ownStrings_); !why.empty()) {
                error(fptr, std::move(why), "Use a path relative to the project folder, such as \"assets/hero.png\".");
                continue;
            }
        }
        if (f->kind == FieldKind::Entity) {
            // null and "" both mean "no entity" (Joint3D.connected: "" = the world, as the field doc says).
            if (it.value().is_null() || (it.value().is_string() && it.value().get_ref<const std::string&>().empty())) {
                *static_cast<Entity*>(f->ptr(obj)) = kNullEntity;
            } else if (deferEntities) {
                pending_.push_back({e, &type, f, it.value(), fptr});
            } else {
                resolve_one({e, &type, f, it.value(), fptr});
            }
            continue;
        }
        if (auto r = field_from_json(*f, obj, it.value()); !r) error(fptr, r.error().message, r.error().hint);
    }
    return true;
}

void Loader::resolve_one(const PendingRef& ref) {
    if (!world_.alive(ref.owner)) return;
    void* obj = world_.get(ref.owner, *ref.type);
    if (!obj) return;
    Json v = ref.value;
    Entity own = kNullEntity;  // the entity of the same prefab instance that the prefab file names
    if (v.is_string() && !v.get_ref<const std::string&>().empty() &&
        v.get_ref<const std::string&>()[0] == kPrefabMark) {
        const std::string key = v.get<std::string>();
        if (const auto it = prefabNodes_.find(key); it != prefabNodes_.end() && world_.alive(it->second))
            own = it->second;
        v = key.substr(key.find(kPrefabMark, 1) + 1);
    }
    if (!v.is_string()) {
        error(ref.pointer,
              "Field '" + ref.field->name + "' must be the string id of an entity (or null), got " +
                  describe_json_value(v),
              "Example: \"" + ref.field->name + "\": \"player\". Ids are listed by scene.list_entities.");
        return;
    }
    Entity target = own.is_null() ? world_.find_by_id(v.get_ref<const std::string&>()) : own;
    if (target.is_null()) {
        std::vector<std::string> ids;
        for (Entity x : world_.entities()) ids.push_back(world_.id_of(x));
        const std::string where =
            "'" + v.get<std::string>() + "' for field '" + ref.type->name + "." + ref.field->name + "'";
        if (deferMissing_) {
            warn(ref.pointer, "No entity with id " + where + " yet; the field stays empty until one appears",
                 "Spawn the entity with that id (e.g. as a child right after this one) and the field is set then; if "
                 "it never "
                 "appears the engine warns again and leaves the field empty. " +
                     did_you_mean(v.get<std::string>(), ids, 20));
            report_.deferred.push_back({ref.owner, ref.type, ref.field, v.get<std::string>(), ref.pointer});
            return;
        }
        if (!cellRoot_.is_null()) {
            warn(ref.pointer, "No entity with id " + where + " in this cell or in the scene; the field stays empty",
                 "A streamed cell sees only its own entities and those of the main scene: the entity may live in "
                 "another "
                 "cell, which loads and unloads on its own. Keep both entities in one cell, or find the other one at "
                 "run "
                 "time (world.find(id), after the \"cellLoaded\" event of world.on). " +
                     did_you_mean(v.get<std::string>(), ids, 20));
            return;
        }
        error(ref.pointer, "No entity with id " + where, did_you_mean(v.get<std::string>(), ids, 20));
        return;
    }
    if (!cellRoot_.is_null()) {
        // The target must be in this cell, or outside every streamed cell (the main scene never unloads).
        Entity cell = kNullEntity;
        for (Entity up = target; !up.is_null(); up = world_.parent(up))
            if (world_.info(up).streamedCell) {
                cell = up;
                break;
            }
        if (!cell.is_null() && cell != cellRoot_) {
            warn(ref.pointer,
                 "Field '" + ref.type->name + "." + ref.field->name + "' names '" + v.get<std::string>() +
                     "', an entity of another streamed cell (" + world_.info(cell).name + "); the field stays empty",
                 "A cell can unload while the other one stays, which would leave the reference dangling. Move the two "
                 "entities into "
                 "one cell, or look the other one up at run time (world.find(id), after the \"cellLoaded\" event of "
                 "world.on).");
            return;
        }
    }
    *static_cast<Entity*>(ref.field->ptr(obj)) = target;
}

void Loader::resolve_pending() {
    for (const PendingRef& r : pending_) resolve_one(r);
    pending_.clear();
}

namespace {
// Collects every descendant of `node` as (path of ids-or-names, pointer to the JSON), pre-order.
void collect_descendants(Json& node, const std::string& prefix, std::vector<std::pair<std::string, Json*>>& out) {
    if (!node.contains("children") || !node["children"].is_array()) return;
    for (Json& c : node["children"]) {
        if (!c.is_object()) continue;
        std::string label;
        if (c.contains("id") && c["id"].is_string())
            label = c["id"].get<std::string>();
        else if (c.contains("name") && c["name"].is_string())
            label = c["name"].get<std::string>();
        else
            label = "#" + std::to_string(&c - &node["children"][0]);
        std::string path = prefix.empty() ? label : prefix + "/" + label;
        out.emplace_back(path, &c);
        collect_descendants(c, path, out);
    }
}
bool json_names(const Json& c, const std::string& seg) {
    return (c.contains("id") && c["id"].is_string() && c["id"].get<std::string>() == seg) ||
           (c.contains("name") && c["name"].is_string() && c["name"].get<std::string>() == seg);
}

// The node a key of "overrides" names: an id or a name (the first match, pre-order) or a path of ids/names from the root.
Json* resolve_override_key(Json& root, const std::vector<std::pair<std::string, Json*>>& all, const std::string& key) {
    if (key.find('/') == std::string::npos) {
        for (const auto& [path, node] : all)
            if (json_names(*node, key)) return node;
        return nullptr;
    }
    Json* cur = &root;
    std::size_t pos = 0;
    while (cur && pos <= key.size()) {
        std::size_t slash = key.find('/', pos);
        const std::string seg = key.substr(pos, slash == std::string::npos ? std::string::npos : slash - pos);
        Json* next = nullptr;
        if (cur->contains("children") && (*cur)["children"].is_array())
            for (Json& c : (*cur)["children"])
                if (c.is_object() && json_names(c, seg)) {
                    next = &c;
                    break;
                }
        cur = next;
        if (slash == std::string::npos) break;
        pos = slash + 1;
    }
    return cur;
}
}  // namespace

// Applies {"<child id|name|path>": {name, tags, active, components}} to the descendants of a prefab's entity JSON.
bool Loader::apply_child_overrides(Json& root, const Json& overrides, const std::string& ptr,
                                   const std::string& prefabPath) {
    if (!overrides.is_object()) {
        error(ptr,
              "'overrides' must be an object mapping a child of the prefab to the fields to change, got " +
                  describe_json_value(overrides),
              "Example: \"overrides\": {\"Title\": {\"components\": {\"Text\": {\"text\": \"You won\"}}}}.");
        return false;
    }
    std::vector<std::pair<std::string, Json*>> all;
    collect_descendants(root, "", all);
    bool ok = true;
    static const std::vector<std::string> allowed = {"name", "tags", "active", "components"};
    for (auto it = overrides.begin(); it != overrides.end(); ++it) {
        const std::string key = it.key();
        const std::string kptr = ptr + "/" + escape_token(key);
        Json* target = resolve_override_key(root, all, key);
        if (!target) {
            std::vector<std::string> cands;
            auto add = [&](const std::string& c) {
                if (std::find(cands.begin(), cands.end(), c) == cands.end()) cands.push_back(c);
            };
            for (auto& [path, node] : all) {
                add(path);
                for (const char* k : {"id", "name"})
                    if (node->contains(k) && (*node)[k].is_string()) add((*node)[k].get<std::string>());
            }
            error(kptr, "Prefab '" + prefabPath + "' has no child '" + key + "' to override",
                  cands.empty() ? "The prefab has no children; to change its root put the fields next to \"prefab\"."
                                : did_you_mean(key, cands, 20) +
                                      " A child is named by its id, its name or a path like \"Panel/Title\".");
            ok = false;
            continue;
        }
        if (!it->is_object()) {
            error(kptr, "The override of '" + key + "' must be an object, got " + describe_json_value(*it),
                  "Example: {\"components\": {\"Text\": {\"text\": \"Hello\"}}}.");
            ok = false;
            continue;
        }
        for (auto f = it->begin(); f != it->end(); ++f) {
            if (std::find(allowed.begin(), allowed.end(), f.key()) == allowed.end()) {
                error(kptr + "/" + escape_token(f.key()),
                      "Unknown key '" + f.key() + "' in the override of '" + key + "'",
                      did_you_mean(f.key(), allowed) + " An override changes name, tags, active and components.");
                ok = false;
            } else if (f.key() == "components" && f->is_object()) {
                if (!target->contains("components") || !(*target)["components"].is_object())
                    (*target)["components"] = Json::object();
                json_merge((*target)["components"], *f);
            } else {
                (*target)[f.key()] = *f;
            }
        }
    }
    return ok;
}

static void collect_strings(const Json& value, std::set<std::string>& out) {
    if (value.is_string()) out.insert(value.get<std::string>());
    if (value.is_structured())
        for (const Json& child : value) collect_strings(child, out);
}

// Replaces {"prefab": path, ...overrides} by the merged entity JSON. Returns true if expanded.
bool Loader::expand_prefab(const Json& j, const std::string& ptr, Json& out) {
    const Json& pv = j["prefab"];
    if (!pv.is_string()) {
        error(ptr + "/prefab", "'prefab' must be a project-relative path string, got " + describe_json_value(pv),
              "Example: \"prefab\": \"prefabs/enemy.prefab.json\".");
        return false;
    }
    std::string path = pv.get<std::string>();
    if (const std::string why = network_ ? net::net_path_problem(path) : std::string(); !why.empty()) {
        error(ptr + "/prefab",
              "Prefab path \"" + path.substr(0, 80) + "\" from another machine " + why + "; not opened",
              "A prefab is named by a path relative to the project folder, such as \"prefabs/enemy.prefab.json\".");
        return false;
    }
    if (std::find(prefabStack_.begin(), prefabStack_.end(), path) != prefabStack_.end() || prefabStack_.size() > 8) {
        error(ptr + "/prefab", "Prefab '" + path + "' includes itself (directly or indirectly)",
              "Remove the cycle in the prefab files.");
        return false;
    }
    auto loaded = load_json_file(path);
    if (!loaded) {
        error(ptr + "/prefab", loaded.error().message, loaded.error().hint);
        return false;
    }
    const Json& pj = loaded.value();
    if (!pj.is_object() || !pj.contains("entity") || !pj["entity"].is_object()) {
        error(ptr + "/prefab", "Prefab '" + path + "' has no \"entity\" object",
              std::string("A prefab file looks like {\"format\": \"") + kPrefabFormat + "\", \"entity\": {...}}.");
        return false;
    }
    Json merged = pj["entity"];
    if (network_) collect_strings(merged, ownStrings_);
    std::set<std::string> ids;
    collect_node_ids(merged, ids);
    // Before the overrides and the instance's own keys: what they name are ids of the scene.
    scope_prefab_joints(merged, ids, std::string(1, kPrefabMark) + std::to_string(++prefabScopes_) + kPrefabMark);
    if (j.contains("overrides") && !apply_child_overrides(merged, j["overrides"], ptr + "/overrides", path)) {
        // errors are reported; keep expanding so every problem of the file shows up at once
    }
    for (auto it = j.begin(); it != j.end(); ++it) {
        const std::string& k = it.key();
        if (k == "prefab" || k == "overrides") continue;
        if (k == "components" && it->is_object()) {
            if (!merged.contains("components") || !merged["components"].is_object())
                merged["components"] = Json::object();
            json_merge(merged["components"], *it);
        } else if (k == "children" && it->is_array()) {
            continue;  // load_entity loads them after the prefab's own children, as entities added to the instance
        } else {
            merged[k] = *it;
        }
    }
    out = std::move(merged);
    return true;
}

Entity Loader::load_entity(const Json& jIn, Entity parent, const std::string& ptr, bool quietIds, bool inContent) {
    if (!jIn.is_object()) {
        error(ptr, "entity must be a JSON object, got " + describe_json_value(jIn),
              "Example: {\"id\": \"player\", \"components\": {\"Sprite\": {}}}.");
        return kNullEntity;
    }
    // Before anything is created: a parent that is being destroyed (destroy() ran, flush() has not) would leave the new entity
    // alive at the top level when the parent goes (World::set_parent refuses it).
    if (!parent.is_null() && world_.alive(parent) && world_.pending_destroy(parent)) {
        error(ptr,
              "cannot create an entity under '" + world_.id_of(parent) +
                  "': it is being destroyed (destroy() ran this frame and flush() has not yet)",
              "Pick a parent that is not being destroyed, or create the entity at the top level (no parent), or after "
              "the frame's flush.");
        return kNullEntity;
    }
    Json expanded;
    const Json* jp = &jIn;
    const bool quietIdsIn = quietIds;
    std::string savedNote = note_;
    bool pushedPrefab = false;
    bool expandedHere = false;
    std::string prefabPath;
    if (jIn.contains("prefab")) {
        std::string path = jIn["prefab"].is_string() ? jIn["prefab"].get<std::string>() : std::string();
        if (expand_prefab(jIn, ptr, expanded)) {
            jp = &expanded;
            quietIds = true;
            expandedHere = true;
            prefabPath = path;
            note_ = "(entity expanded from prefab '" + path + "')";
            prefabStack_.push_back(path);
            pushedPrefab = true;
        }
    }
    const Json& j = *jp;

    Entity e = world_.create();
    report_.created.push_back(e);
    if (!parent.is_null()) world_.set_parent(e, parent);
    {
        EntityInfo& made = info_of(world_, e);
        made.prefab = prefabPath;
        made.fromPrefab = inContent;  // the root of an instance added by a scene is not the content of another prefab
        // The in-memory snapshots (undo, Play/Stop) carry the origin in these two keys (EntityJsonOptions::prefabs).
        if (const auto m = j.find("$prefab"); m != j.end() && m->is_string() && !expandedHere &&
                                              (!network_ || net::net_path_problem(m->get<std::string>()).empty()))
            made.prefab = m->get<std::string>();
        if (const auto m = j.find("$fromPrefab"); m != j.end() && m->is_boolean() && m->get<bool>())
            made.fromPrefab = true;
    }

    // Unknown keys
    for (auto it = j.begin(); it != j.end(); ++it) {
        const std::string& key = it.key();
        if (!key.empty() && key[0] == kPrefabMark) {
            prefabNodes_[key] = e;
            continue;
        }
        const auto& valid = entity_keys();
        if (std::find(valid.begin(), valid.end(), key) != valid.end()) continue;
        if (key == "$schema" || key == "$prefab" || key == "$fromPrefab" || key == "_comment" || key == "comment" ||
            key == "description")
            continue;
        std::string hint;
        if (const TypeInfo* t = TypeRegistry::global().find_ci(key); t && !is_special_type(*t))
            hint = "'" + key + "' is a component: put it under \"components\", e.g. \"components\": {\"" + t->name +
                   "\": {...}}.";
        else
            hint = did_you_mean(key, valid);
        warn(ptr + "/" + escape_token(key), "Unknown entity key '" + key + "' (ignored)", hint);
    }

    for (const char* k : {"id", "name", "active", "tags"})
        if (j.contains(k)) apply_info_key(e, k, j[k], ptr + "/" + k, quietIds);

    if (j.contains("components")) {
        const Json& comps = j["components"];
        std::string cptr = ptr + "/components";
        if (!comps.is_object()) {
            error(cptr,
                  "'components' must be an object mapping component names to field objects, got " +
                      describe_json_value(comps),
                  "Example: \"components\": {\"Sprite\": {\"texture\": \"assets/a.png\"}, \"Transform\": "
                  "{\"position\": [0, 0, 0]}}.");
        } else {
            for (auto it = comps.begin(); it != comps.end(); ++it) {
                std::string name = it.key();
                std::string kptr = cptr + "/" + escape_token(name);
                const TypeInfo* t = TypeRegistry::global().find(name);
                if (!t) {
                    t = TypeRegistry::global().find_ci(name);
                    if (t && !is_special_type(*t)) {
                        warn(kptr, "Component '" + name + "' should be spelled '" + t->name + "'",
                             "Component names are case-sensitive; accepted anyway.");
                    } else {
                        t = nullptr;
                    }
                }
                if (!t) {
                    // A component the profile of this player leaves out: say so, and do not suggest a similar name.
                    if (auto gone = TypeRegistry::global().find_unavailable(name)) {
                        Error teach = component_unavailable_error(gone->name, gone->feature, source_ + "#" + kptr);
                        error(kptr, std::move(teach.message), std::move(teach.hint));
                        continue;
                    }
                    error(kptr, "Unknown component '" + name + "'", did_you_mean(name, component_names(), 30));
                    continue;
                }
                apply_component(e, *t, it.value(), kptr, true);
            }
        }
        // Tilemap data (tiles vs width*height, rows, solidTiles) is checked once all its fields are in.
        if (const Tilemap* tm = world_.get<Tilemap>(e)) {
            for (const TilemapIssue& issue : check_tilemap(*tm)) {
                std::string tptr = cptr + "/Tilemap" + issue.pointer;
                if (issue.error)
                    error(tptr, issue.message, issue.hint);
                else
                    warn(tptr, issue.message, issue.hint);
            }
            if (!tm->normalMap.empty() && !tm->lit)
                warn(cptr + "/Tilemap/normalMap",
                     "Tilemap.normalMap is set but Tilemap.lit is false, so the normal map is not used",
                     "Set \"lit\": true and add a Light2D entity, or remove normalMap.");
        }
        if (const Sprite* sp = world_.get<Sprite>(e)) {
            // Sprite.lit false is one cause for normalMap, normalFrom and heightMap having no effect: it is warned
            // about once, below (the others only when the sprite is lit, so the fix of one does not hide the next).
            if (const std::string problem = sprite_vertex_colors_problem(*sp); !problem.empty())
                error(cptr + "/Sprite/vertexColors", problem,
                      "vertexColors is [r, g, b, a, ...] with 4 numbers (0..1) per vertex of the (meshColumns + 1) x "
                      "(meshRows + 1) grid.");
            if (sp->slice.x < 0 || sp->slice.y < 0 || sp->slice.z < 0 || sp->slice.w < 0)
                error(cptr + "/Sprite/slice",
                      "Sprite.slice has a negative border [" + std::to_string(sp->slice.x) + ", " +
                          std::to_string(sp->slice.y) + ", " + std::to_string(sp->slice.z) + ", " +
                          std::to_string(sp->slice.w) + "]",
                      "slice is [left, top, right, bottom] in texture pixels, each 0 or more. Example: \"slice\": [8, "
                      "8, 8, 8].");
        }
        // M74: the 2D lighting and effects components (their numbers are range-checked by reflection; these are the
        // contradictions between fields).
        const std::string who = "'" + world_.id_of(e) + "'";
        if (const Networked* net = world_.get<Networked>(e)) {
            for (const NetProblem& issue : networked_problems(world_, e, *net)) {
                std::string nptr = cptr + "/Networked" + issue.pointer;
                if (issue.error)
                    error(nptr, issue.message, issue.hint);
                else
                    warn(nptr, issue.message, issue.hint);
            }
        }
        if (const Sprite* sp = world_.get<Sprite>(e)) {
            if (sp->lit && sp->normalFrom == SpriteNormalFrom::Height && sp->heightMap.empty())
                warn(cptr + "/Sprite/heightMap",
                     "Sprite.normalFrom is \"height\" on " + who + " but heightMap is empty, so the sprite is flat",
                     "Set \"heightMap\" to a grey image laid out like the texture, or use \"normalFrom\": \"sprite\" "
                     "or \"file\".");
            if (!sp->lit && sp->normalFrom != SpriteNormalFrom::File)
                warn(cptr + "/Sprite/normalFrom",
                     "Sprite.normalFrom is \"" +
                         std::string(sp->normalFrom == SpriteNormalFrom::Sprite ? "sprite" : "height") + "\" on " +
                         who + " but Sprite.lit is false, so no normals are used and the setting has no effect",
                     "Set \"lit\": true and add a Light2D entity, or remove normalFrom.");
            else if (!sp->lit && !sp->normalMap.empty())
                warn(cptr + "/Sprite/normalMap",
                     "Sprite.normalMap is set on " + who + " but Sprite.lit is false, so the normal map is not used",
                     "Set \"lit\": true and add a Light2D entity, or remove normalMap.");
            if (sp->lit && !sp->normalMap.empty() && sp->normalFrom != SpriteNormalFrom::File)
                warn(cptr + "/Sprite/normalMap",
                     "Sprite.normalMap is set on " + who + " while normalFrom is \"" +
                         std::string(sp->normalFrom == SpriteNormalFrom::Sprite ? "sprite" : "height") +
                         "\", so the normal map file is ignored",
                     "Set \"normalFrom\": \"file\" to use normalMap, or remove normalMap.");
            if (sp->lit && sp->space == RenderSpace::Screen)
                warn(cptr + "/Sprite/lit",
                     "Sprite.lit is true on " + who + " but the sprite is in screen space, which Light2D never lights",
                     "Set \"lit\": false, or use \"space\": \"world\" for a sprite that the lights should shade.");
            if (sp->rimIntensity > 0.0f && !sp->lit)
                warn(cptr + "/Sprite/rimIntensity",
                     "Sprite.rimIntensity is " + std::format("{:g}", sp->rimIntensity) + " on " + who +
                         " but Sprite.lit is false, so no rim light is drawn",
                     "Set \"lit\": true and add a Light2D entity, or set rimIntensity to 0.");
        }
        if (world_.get<Billboard>(e)) {
            const Sprite* sp = world_.get<Sprite>(e);
            if (!sp)
                warn(cptr + "/Billboard",
                     "Billboard on " + who + " has no Sprite on the same entity, so nothing is drawn",
                     "Add a Sprite (texture, region, size, pivot) to the entity: the Billboard draws it in the 3D "
                     "scene.");
            else if (sp->space == RenderSpace::Screen)
                warn(cptr + "/Sprite/space",
                     "Billboard on " + who +
                         " needs a world-space sprite, but Sprite.space is \"screen\", so the Billboard "
                         "does nothing and the sprite stays a flat screen-space picture",
                     "Set \"space\": \"world\" on the Sprite, or remove the Billboard.");
            else if (sp->lit)
                warn(cptr + "/Sprite/lit",
                     "Sprite.lit is true on " + who +
                         " that also has a Billboard: the Billboard is lit by the 3D Lights "
                         "and Sprite.lit (Light2D) is not used",
                     "Set \"lit\": false, or remove the Billboard to light the sprite with Light2D.");
        }
        if (const Light2D* li = world_.get<Light2D>(e)) {
            if (li->type == Light2DType::Directional && !li->cookie.empty())
                warn(cptr + "/Light2D/cookie",
                     "Light2D.cookie is \"" + li->cookie + "\" on " + who +
                         " but the light is directional, so the cookie is ignored",
                     "Set \"type\": \"point\" to shine through the cookie, or remove cookie.");
        }
        // A size is printed in the short number format ("0", "-3.5"), not as 0.000000.
        auto positive_size = [&](const char* comp, const Vec2& size) {
            if (!(size.x > 0.0f) || !(size.y > 0.0f))
                error(cptr + "/" + comp + "/size",
                      std::string(comp) + ".size is [" + std::format("{:g}", size.x) + ", " +
                          std::format("{:g}", size.y) + "] on " + who + ", but both sides must be above 0",
                      "Write a size in world units, for example \"size\": [256, 128], or remove the component.");
        };
        if (const ShadowCaster2D* sc = world_.get<ShadowCaster2D>(e)) {
            if (sc->shape == ShadowCaster2DShape::Box) positive_size("ShadowCaster2D", sc->size);
            if (sc->shape == ShadowCaster2DShape::Polygon) {
                if (sc->points.size() % 2 != 0 || (sc->points.size() > 0 && sc->points.size() < 6))
                    error(cptr + "/ShadowCaster2D/points",
                          "ShadowCaster2D.points has " + std::to_string(sc->points.size()) + " numbers on " + who +
                              ", but a polygon needs an x and a y for each of at least 3 points",
                          "Write [x0, y0, x1, y1, x2, y2, ...], for example [-16, -16, 16, -16, 0, 16].");
            }
        }
        if (const Water2D* wa = world_.get<Water2D>(e)) positive_size("Water2D", wa->size);
        if (const DistortionZone2D* dz = world_.get<DistortionZone2D>(e)) positive_size("DistortionZone2D", dz->size);
        if (const ParticleEmitter* pe = world_.get<ParticleEmitter>(e)) {
            for (const ParticleProblem& issue : particle_emitter_problems(*pe)) {
                std::string pptr = cptr + "/ParticleEmitter" + issue.pointer;
                if (issue.error)
                    error(pptr, issue.message, issue.hint);
                else
                    warn(pptr, issue.message, issue.hint);
            }
        }
        // M75: the big-world components (their numbers are range-checked by reflection; these are the contradictions between
        // fields and the shapes inside their Json arrays).
        auto world_problems = [&](const char* comp, const std::vector<WorldProblem>& issues) {
            for (const WorldProblem& issue : issues) {
                const std::string wptr = cptr + "/" + comp + issue.pointer;
                const std::string message = issue.message + " (entity " + who + ")";
                if (issue.error)
                    error(wptr, message, issue.hint);
                else
                    warn(wptr, message, issue.hint);
            }
        };
        if (const MeshRenderer* mr = world_.get<MeshRenderer>(e))
            world_problems("MeshRenderer",
                           mesh_lod_problems(mr->mesh, mr->lods, mr->lodMode, mr->impostorDistance, mr->impostor));
        if (const LodGroup* lg = world_.get<LodGroup>(e)) world_problems("LodGroup", lod_group_problems(*lg));
        if (const Occluder* oc = world_.get<Occluder>(e))
            world_problems("Occluder", occluder_problems(*oc, world_.get<MeshRenderer>(e) != nullptr));
        if (const OcclusionArea* oa = world_.get<OcclusionArea>(e))
            world_problems("OcclusionArea", occlusion_area_problems(*oa));
        if (const OcclusionPortal* op = world_.get<OcclusionPortal>(e))
            world_problems("OcclusionPortal", occlusion_portal_problems(*op));
        if (const StreamingAnchor* sa = world_.get<StreamingAnchor>(e))
            world_problems("StreamingAnchor", streaming_anchor_problems(*sa));
        if (const StreamedWorld* sw = world_.get<StreamedWorld>(e))
            world_problems("StreamedWorld", streamed_world_problems(*sw));
        if (const Terrain3D* tr = world_.get<Terrain3D>(e)) world_problems("Terrain", terrain_problems(*tr));
        if (const Foliage* fo = world_.get<Foliage>(e)) world_problems("Foliage", foliage_problems(*fo));
        if (const Spline* sp = world_.get<Spline>(e)) world_problems("Spline", spline_problems(*sp));
        // SplineMesh, SplineJunction and GeometryCache are Mesh3D components: the small player has none to check (and not
        // their checks).
        if (feature_on(player_features(), Feature::Mesh3D)) {
            if (const SplineMesh* sm = world_.get<SplineMesh>(e))
                world_problems("SplineMesh", spline_mesh_problems(*sm));
            if (const SplineJunction* sj = world_.get<SplineJunction>(e))
                world_problems("SplineJunction", spline_junction_problems(*sj));
            if (const GeometryCache* gc = world_.get<GeometryCache>(e))
                world_problems("GeometryCache", geometry_cache_problems(*gc));
        }
        // A Water is a Mesh3D component and a Buoyancy a Physics3D one: the small player has neither (and not their checks).
        if (feature_on(player_features(), Feature::Mesh3D))
            if (const Water* wa = world_.get<Water>(e)) world_problems("Water", water_problems(*wa));
        if (feature_on(player_features(), Feature::Mesh3D))
            if (const Shells* sh = world_.get<Shells>(e)) world_problems("Shells", shells_problems(*sh));
        if (feature_on(player_features(), Feature::Mesh3D))
            if (const VoxelVolume* vv = world_.get<VoxelVolume>(e))
                world_problems("VoxelVolume", voxel_volume_problems(*vv));
        if (feature_on(player_features(), Feature::Physics3D))
            if (const Buoyancy* bu = world_.get<Buoyancy>(e)) world_problems("Buoyancy", buoyancy_problems(*bu));
        if (feature_on(player_features(), Feature::Physics3D)) {
            if (const Vehicle* ve = world_.get<Vehicle>(e)) world_problems("Vehicle", vehicle_problems(*ve));
            if (const Wheel* wh = world_.get<Wheel>(e)) world_problems("Wheel", wheel_problems(*wh));
            if (const VehicleEffects* vf = world_.get<VehicleEffects>(e))
                world_problems("VehicleEffects", vehicle_effects_problems(*vf));
            if (const Aircraft* ac = world_.get<Aircraft>(e)) world_problems("Aircraft", aircraft_problems(*ac));
        }
        if (const ScatterRule* sr = world_.get<ScatterRule>(e))
            world_problems("ScatterRule", scatter_rule_problems(*sr));
        if (const Camera* cam = world_.get<Camera>(e)) {
            const std::string problem = camera_viewport_problem(cam->viewport);
            if (!problem.empty())
                error(cptr + "/Camera/viewport", problem,
                      "viewport is [x, y, width, height] as fractions of the screen with [0, 0] the top-left corner "
                      "and +Y down, "
                      "inside 0..1. Left half: [0, 0, 0.5, 1]. Bottom-right quarter: [0.5, 0.5, 0.5, 0.5]. Whole "
                      "screen: [0, 0, 1, 1].");
            const std::string targetProblem = camera_render_target_problem(*cam);
            if (!targetProblem.empty())
                error(cptr + "/Camera/renderTarget", targetProblem,
                      "renderTarget is a short name (letters, digits, '_', '-', '.') and renderTargetSize [width, "
                      "height] is 1..4096 pixels "
                      "each. Example: \"renderTarget\": \"book\", \"renderTargetSize\": [1024, 768]; then use "
                      "\"target:book\" as a texture.");
        }
        if (const Joint2D* jt = world_.get<Joint2D>(e)) {
            if (jt->enableLimit && jt->lowerLimit > jt->upperLimit)
                error(cptr + "/Joint2D/lowerLimit",
                      "Joint2D.lowerLimit " + std::to_string(jt->lowerLimit) + " is above upperLimit " +
                          std::to_string(jt->upperLimit),
                      "Swap them: lowerLimit <= upperLimit (revolute in degrees, prismatic and distance in world "
                      "units).");
            if (jt->type == JointType2D::Revolute && jt->enableLimit &&
                (jt->lowerLimit < -178.0f || jt->upperLimit > 178.0f))
                warn(cptr + "/Joint2D/lowerLimit", "A revolute limit beyond +-178 degrees is clamped to +-178 degrees",
                     "Box2D cannot limit a hinge to a full turn; use a motor or no limit for a free-spinning joint.");
            if (jt->type == JointType2D::Prismatic && jt->axis.x == 0.0f && jt->axis.y == 0.0f)
                error(cptr + "/Joint2D/axis", "A prismatic Joint2D needs a non-zero axis, got [0, 0]",
                      "Example: \"axis\": [1, 0] slides along the entity's local x, [0, 1] along y.");
        }
        if (const SoftBody2D* soft = world_.get<SoftBody2D>(e)) {
            // A soft body is its own body and collider: with another one the entity would be two things at once.
            for (const char* other : {"RigidBody2D", "Collider2D"}) {
                const bool has = other[0] == 'R' ? world_.has<RigidBody2D>(e) : world_.has<Collider2D>(e);
                if (has)
                    error(cptr + "/" + other,
                          std::string("A SoftBody2D cannot share its entity with a ") + other + " (entity " + who + ")",
                          std::string("Remove ") + other +
                              ": the soft body moves and collides by itself (mass from density, filtering from layer "
                              "and mask). To attach a rigid part, put it on another entity.");
            }
            if (world_.has<Joint2D>(e))
                error(cptr + "/Joint2D", "A Joint2D cannot join a soft body (entity " + who + ")",
                      "Remove the Joint2D. To hang something from a soft body, move it from a script to the body's "
                      "position, or use a rigid body.");
            world_problems("SoftBody2D", soft_body2d_problems(*soft));
        }
    }

    if (j.contains("children")) {
        const Json& kids = j["children"];
        if (!kids.is_array()) {
            error(ptr + "/children", "'children' must be an array of entity objects, got " + describe_json_value(kids));
        } else {
            for (std::size_t i = 0; i < kids.size(); ++i)
                load_entity(kids[i], e, ptr + "/children/" + std::to_string(i), quietIds, inContent || expandedHere);
        }
    }
    // The prefab's own content is done: what follows (the children added to the instance) is not part of it, so the prefab
    // leaves the include stack (an added child may be an instance of the same prefab) and the note and the id warnings are
    // the scene's again.
    if (pushedPrefab) prefabStack_.pop_back();
    pushedPrefab = false;
    note_ = savedNote;
    // The children written next to "prefab" are added to the instance, after the prefab's own.
    if (expandedHere && jIn.contains("children") && jIn["children"].is_array()) {
        const Json& added = jIn["children"];
        for (std::size_t i = 0; i < added.size(); ++i)
            load_entity(added[i], e, ptr + "/children/" + std::to_string(i), quietIdsIn, inContent);
    }
    return e;
}

// ---------------------------------------------------------------- saving --
Json json_for_field(const World& w, const FieldInfo& f, const void* obj) {
    if (f.kind == FieldKind::Entity) return entity_ref_json(w, *static_cast<const Entity*>(f.ptr(obj)));
    return field_to_json(f, obj);
}

}  // namespace

namespace detail {
Json field_json(const World& world, const FieldInfo& field, const void* object) {
    return json_for_field(world, field, object);
}
Json* find_override_target(Json& prefabEntity, const std::string& key) {
    std::vector<std::pair<std::string, Json*>> all;
    collect_descendants(prefabEntity, "", all);
    return resolve_override_key(prefabEntity, all, key);
}
}  // namespace detail

// ------------------------------------------------------------- components --
namespace {
// The element count of a typed array field; SIZE_MAX for any other kind.
std::size_t typed_array_size(const FieldInfo& f, const void* obj) {
    switch (f.kind) {
        case FieldKind::ArrayI32: return static_cast<const ArrayI32*>(f.ptr(obj))->size();
        case FieldKind::ArrayF32: return static_cast<const ArrayF32*>(f.ptr(obj))->size();
        case FieldKind::ArrayU8: return static_cast<const ArrayU8*>(f.ptr(obj))->size();
        default: return SIZE_MAX;
    }
}
}  // namespace

Json component_to_json(const World& world, Entity e, const TypeInfo& type, bool includeDefaults, bool includeRuntime,
                       std::size_t summarizeArraysOver) {
    Json out = Json::object();
    const void* obj = world.get(e, type);
    if (!obj) return out;
    DefaultObject def(type);
    for (const FieldInfo& f : type.fields) {
        if (!f.serialized && !includeRuntime) continue;
        if (const std::size_t n = typed_array_size(f, obj); n != SIZE_MAX && n > summarizeArraysOver) {
            out[f.name] = Json::object({{"$elements", n}});
            continue;
        }
        Json v = json_for_field(world, f, obj);
        // A hand of capsules is drawn in the entity's MeshRenderer: a file gets the mesh that was there.
        if (!includeRuntime && f.name == "mesh" && type.name == "MeshRenderer")
            if (const std::string* own = xr_own_mesh(world, e)) v = *own;
        // A NumberCounter that is counting writes a half-counted number into Text.text: the file gets the final one.
        if (!includeRuntime && f.name == "text" && type.name == "Text")
            if (const NumberCounter* nc = world.get<NumberCounter>(e); nc && nc->counting && nc->started)
                v = nc->finalText;
        if (!includeDefaults && v == json_for_field(world, f, def.get())) continue;
        out[f.name] = std::move(v);
    }
    return out;
}

Result<void> patch_component(World& world, Entity e, const TypeInfo& type, const Json& fields, PatchSource source) {
    if (!world.alive(e))
        return make_error("Cannot patch a component on a dead entity", "Check that the entity still exists.");
    LoadReport report;
    Loader loader(world, report, "<patch>");
    loader.set_edit(source == PatchSource::Edit);
    bool existed = world.get(e, type) != nullptr;
    std::unique_ptr<DefaultObject> backup;
    if (existed && type.name != "EntityInfo") {
        backup = std::make_unique<DefaultObject>(type);
        type.copy_assign(backup->get(), world.get(e, type));
    }

    if (type.name == "EntityInfo") {
        if (!fields.is_object())
            return make_error("EntityInfo patch must be a JSON object", "Fields: id, name, tags, active.");
        for (auto it = fields.begin(); it != fields.end(); ++it) {
            const std::string& k = it.key();
            if (k == "id" || k == "name" || k == "tags" || k == "active")
                loader.apply_info_key(e, k, it.value(), "/" + k, false);
            else
                loader.error("/" + k, "Unknown field '" + k + "' on EntityInfo", "Valid: id, name, tags, active.");
        }
    } else {
        loader.apply_component(e, type, fields, "", false);
    }

    // The report is not returned: a deprecation warning (it was taken from the once-per-process table) goes to the log here, or
    // scene.set_component and a script's entity.add / entity.set would use it up without saying anything. Also when another
    // field of the patch fails: the warning is not asked for again.
    for (const LoadMessage& m : report.messages)
        if (m.severity == LoadMessage::Severity::Warning && m.message.rfind("Deprecated: ", 0) == 0)
            log(LogLevel::Warn, "deprecated", m.to_string());
    if (report.error_count() > 0) {
        if (backup)
            type.copy_assign(world.get(e, type), backup->get());  // all-or-nothing
        else if (!existed && type.name != "EntityInfo")
            world.remove(e, type);
        std::string msg;
        std::string hint;
        for (const LoadMessage& m : report.messages) {
            if (m.severity != LoadMessage::Severity::Error) continue;
            if (!msg.empty()) msg += "; ";
            msg += (m.pointer.empty() ? "" : m.pointer.substr(1) + ": ") + m.message;
            if (hint.empty()) hint = m.hint;
        }
        return make_error(type.name + ": " + msg, hint);
    }
    world.bump_revision(e);  // a successful patch is an edit (a refused one changed nothing, see above)
    return {};
}

Result<void> patch_settings(World& world, const Json& fields) {
    const TypeInfo* st = TypeRegistry::global().find("SceneSettings");
    if (!st) return make_error("SceneSettings is not registered", "This is an engine bug: report it.");
    if (!fields.is_object())
        return make_error("SceneSettings patch must be a JSON object",
                          "Example: {\"skyMaterial\": \"materials/dusk.material.json\"}.");
    DefaultObject backup(*st);
    st->copy_assign(backup.get(), &world.settings());
    std::vector<std::string> names;
    for (const FieldInfo& f : st->fields) names.push_back(f.name);
    for (auto it = fields.begin(); it != fields.end(); ++it) {
        const FieldInfo* f = st->field(it.key());
        if (!f) {
            st->copy_assign(&world.settings(), backup.get());  // all-or-nothing
            return make_error("SceneSettings has no field '" + it.key() + "'", did_you_mean(it.key(), names));
        }
        Result<void> r;
        if (f->readOnly || f->kind == FieldKind::Entity)
            r = make_error("The field cannot be set here", "Use api.components to see which fields can be written.");
        else
            r = field_from_json(*f, &world.settings(), it.value());
        if (!r) {
            st->copy_assign(&world.settings(), backup.get());  // all-or-nothing
            return make_error("SceneSettings." + it.key() + ": " + r.error().message, r.error().hint);
        }
    }
    return {};
}

// --------------------------------------------------------------- entities --
namespace {
std::size_t subtree_size(const World& world, Entity e) {
    std::size_t n = 1;
    for (Entity c : world.children(e)) n += subtree_size(world, c);
    return n;
}
// True when `e` was spawned by a script and so is left out (with its children); records it in opts.skipped.
bool skip_spawned_subtree(const World& world, Entity e, const EntityJsonOptions& opts) {
    if (!world.info(e).scriptSpawned) return false;
    if (opts.skipped) {
        opts.skipped->count += subtree_size(world, e);
        if (opts.skipped->labels.size() < 5) {
            const EntityInfo& inf = world.info(e);
            opts.skipped->labels.push_back(inf.name.empty() || inf.name == inf.id ? inf.id
                                                                                  : inf.id + " (" + inf.name + ")");
        }
    }
    return true;
}

// Puts the rest value of every posed field of component `t` of `e` in `c` (the component's JSON): a field equal to its
// default is left out unless `includeDefaults`, like component_to_json does.
void apply_pose_rest(const PoseRest& pose, Entity e, const TypeInfo& t, bool includeDefaults, Json& c) {
    const auto first =
        std::lower_bound(pose.entries.begin(), pose.entries.end(), e.bits(),
                         [](const PoseRestEntry& r, std::uint64_t bits) { return r.entity.bits() < bits; });
    for (auto it = first; it != pose.entries.end() && it->entity == e; ++it) {
        const PoseRestEntry& r = *it;
        if (r.type != &t) continue;
        DefaultObject def(t);
        if (!includeDefaults && r.value == field_to_json(*r.field, def.get()))
            c.erase(r.field->name);
        else
            c[r.field->name] = r.value;
    }
}
}  // namespace

namespace detail {
void apply_pose_rest_values(const PoseRest& pose, Entity e, const TypeInfo& type, bool includeDefaults,
                            Json& component) {
    apply_pose_rest(pose, e, type, includeDefaults, component);
}
bool skip_spawned_entity(const World& world, Entity e, const EntityJsonOptions& opts) {
    return skip_spawned_subtree(world, e, opts);
}
}  // namespace detail

Json entity_to_json(const World& world, Entity e, const EntityJsonOptions& opts) {
    Json j = Json::object();
    if (!world.alive(e)) return j;
    const EntityInfo& inf = world.info(e);
    if (opts.prefabs == PrefabSave::Keep && opts.includeChildren && !opts.includeDefaults && !opts.includeRuntime &&
        !inf.prefab.empty()) {
        // An instance of a prefab: {id, prefab, only what differs}, unless the differences cannot be written that way.
        PrefabDiffOptions d;
        d.useMarks = true;
        d.poseRest = opts.poseRest;
        d.cache = opts.prefabCache;
        d.childOptions = &opts;
        PrefabDiff r = diff_entity_with_prefab(world, e, inf.prefab, d);
        if (r.expressible) return std::move(r.entry);
        if (opts.prefabsExpanded) opts.prefabsExpanded->push_back({inf.id, inf.prefab, r.reason});
    }
    j["id"] = inf.id;
    if (!inf.name.empty() || opts.includeDefaults) j["name"] = inf.name;
    if (!inf.tags.empty() || opts.includeDefaults) {
        Json tags = Json::array();
        for (const auto& t : inf.tags) tags.push_back(t);
        j["tags"] = tags;
    }
    // What a headset's lost pose switched off is on in the file, and so is what it added off it.
    const bool active = inf.active || (!opts.includeRuntime && xr_hid(world, e));
    if (!active || opts.includeDefaults) j["active"] = active;
    if (opts.prefabs == PrefabSave::Marks) {
        if (!inf.prefab.empty()) j["$prefab"] = inf.prefab;
        if (inf.fromPrefab) j["$fromPrefab"] = true;
    }

    Json comps = Json::object();
    for (const TypeInfo* t : world.components_of(e)) {
        if (t->name == "EntityInfo" || (!opts.includeRuntime && xr_added_component(world, e, *t))) continue;
        Json c = component_to_json(world, e, *t, opts.includeDefaults, opts.includeRuntime);
        if (opts.poseRest) apply_pose_rest(*opts.poseRest, e, *t, opts.includeDefaults, c);
        if (t->name == "Transform" && c.empty()) continue;  // default transform is implicit
        comps[t->name] = std::move(c);
    }
    if (!comps.empty()) j["components"] = std::move(comps);

    if (opts.includeChildren && !world.children(e).empty()) {
        Json kids = Json::array();
        for (Entity c : world.children(e)) {
            if (world.info(c).streamedCell || world.info(c).streamedProxy)
                continue;  // a streamed cell is its own file (docs/BIG_WORLDS.md); its HLOD proxy is made again by the streamer
            if (opts.skipSpawned && skip_spawned_subtree(world, c, opts)) continue;
            kids.push_back(entity_to_json(world, c, opts));
        }
        if (!kids.empty()) j["children"] = std::move(kids);
    }
    return j;
}

Entity entity_from_json(World& world, const Json& entity, Entity parent, LoadReport& report,
                        std::string_view sourceName, std::string_view pointer, int index, bool deferMissingRefs) {
    Loader loader(world, report, std::string(sourceName));
    if (deferMissingRefs) loader.defer_missing_refs();
    Entity e = loader.load_entity(entity, parent, std::string(pointer), false);
    if (!e.is_null() && !parent.is_null() && index >= 0) world.set_parent(e, parent, false, index);
    loader.resolve_pending();
    return e;
}

// ----------------------------------------------------------------- scenes --
LoadReport load_scene(World& world, const Json& scene, std::string_view sourceName, const SceneLoadOptions& opts) {
    LoadReport report;
    Loader loader(world, report, std::string(sourceName));
    if (opts.streamedCell && opts.additive) loader.set_cell_root(opts.parent);
    if (!scene.is_object()) {
        loader.error("", "A scene file must be a JSON object, got " + describe_json_value(scene),
                     std::string("Start from {\"format\": \"") + kSceneFormat + "\", \"entities\": []}.");
        return report;
    }
    if (scene.contains("format") && scene["format"].is_string()) {
        const std::string fmt = scene["format"].get<std::string>();
        if (fmt == kPrefabFormat) {
            loader.error(
                "/format", "This file is a prefab, not a scene",
                "Instantiate it with a scene entity {\"prefab\": \"<path>\"} or the scene.instantiate_prefab command.");
            return report;
        }
        if (fmt != kSceneFormat)
            loader.warn("/format", "Unknown scene format '" + fmt + "'; expected '" + std::string(kSceneFormat) + "'",
                        "Loading continues, but newer files may use features this engine does not know.");
    } else {
        loader.warn("/format", "Missing \"format\"",
                    std::string("Add \"format\": \"") + kSceneFormat + "\" as the first key.");
    }
    static const std::vector<std::string> topKeys = {"format", "origin", "settings", "entities"};
    for (auto it = scene.begin(); it != scene.end(); ++it) {
        const std::string& k = it.key();
        if (std::find(topKeys.begin(), topKeys.end(), k) != topKeys.end()) continue;
        if (k == "$schema" || k == "name" || k == "description" || k == "_comment") continue;
        loader.warn("/" + escape_token(k), "Unknown top-level key '" + k + "' (ignored)", did_you_mean(k, topKeys));
    }

    if (!opts.additive) world.clear();

    // The floating origin the positions below are relative to (written only when a rebase moved it). A normal load restores it. An
    // additive load keeps the origin of the world it joins and instead places what it loads at its ABSOLUTE position: the roots
    // move by (file origin - world origin) once everything is loaded (place_loaded_entities below).
    DVec3 fileOrigin{};
    if (scene.contains("origin")) {
        const Json& o = scene["origin"];
        if (!o.is_array() || o.size() != 3 || !o[0].is_number() || !o[1].is_number() || !o[2].is_number() ||
            !std::isfinite(o[0].get<double>()) || !std::isfinite(o[1].get<double>()) ||
            !std::isfinite(o[2].get<double>())) {
            loader.error(
                "/origin", "'origin' must be an array of three finite numbers [x, y, z], got " + describe_json_value(o),
                "It is the world position of the scene's local (0, 0, 0) in metres, for example [20480, 0, -4096]. "
                "Leave it out (it is 0) unless the floating origin moved.");
        } else {
            fileOrigin = {o[0].get<double>(), o[1].get<double>(), o[2].get<double>()};
            if (!opts.additive) world.set_origin(fileOrigin);
        }
    }

    if (scene.contains("settings") && !opts.additive) {
        const Json& s = scene["settings"];
        const TypeInfo* st = TypeRegistry::global().find("SceneSettings");
        if (!s.is_object()) {
            loader.error("/settings", "'settings' must be an object, got " + describe_json_value(s),
                         "Example: \"settings\": {\"gravity2D\": [0, -980]}.");
        } else if (st) {
            std::vector<std::string> names;
            for (const FieldInfo& f : st->fields) names.push_back(f.name);
            for (auto it = s.begin(); it != s.end(); ++it) {
                std::string fptr = "/settings/" + escape_token(it.key());
                const FieldInfo* f = st->field(it.key());
                if (!f) {
                    loader.error(fptr, "Unknown scene setting '" + it.key() + "'", did_you_mean(it.key(), names));
                    continue;
                }
                if (auto r = field_from_json(*f, &world.settings(), it.value()); !r)
                    loader.error(fptr, r.error().message, r.error().hint);
            }
        }
    }

    if (scene.contains("entities")) {
        const Json& ents = scene["entities"];
        if (!ents.is_array()) {
            loader.error("/entities", "'entities' must be an array of entity objects, got " + describe_json_value(ents),
                         "Example: \"entities\": [{\"id\": \"player\", \"components\": {...}}].");
        } else {
            for (std::size_t i = 0; i < ents.size(); ++i)
                loader.load_entity(ents[i], opts.parent, "/entities/" + std::to_string(i), false);
        }
    }
    loader.resolve_pending();
    if (opts.additive) {
        // fileOrigin - world origin in double, then to float: exact for every origin a rebase made (multiples of the step).
        const DVec3 d = fileOrigin - world.origin();
        place_loaded_entities(world, report.created, {float(d.x), float(d.y), float(d.z)}, !opts.parent.is_null());
    }
    if (!opts.additive && !sourceName.empty() && sourceName.front() != '<')
        world.set_scene_path(std::string(sourceName));
    return report;
}

LoadReport load_scene_file(World& world, std::string_view path, const SceneLoadOptions& opts) {
    auto json = load_json_file(path);
    if (!json) {
        LoadReport report;
        report.messages.push_back(
            {LoadMessage::Severity::Error, std::string(path), "", json.error().message, json.error().hint});
        return report;
    }
    return load_scene(world, json.value(), path, opts);
}

namespace {

// `settings` of a saved scene: the non-default fields, plus the gravity ALWAYS, even at its default. A scene that says
// `"settings": {}` hides what pulls its bodies down (and by how much), which a reader of the file cannot work out.
// Fields keep the order of the reflected type.
Json settings_to_json(const World& world) {
    const TypeInfo* st = TypeRegistry::global().find("SceneSettings");
    if (!st) return Json::object();
    static const char* const kAlwaysWritten[] = {"gravity2D", "gravity3D"};
    Json changed = object_to_json(*st, &world.settings(), false);
    Json all = object_to_json(*st, &world.settings(), true);
    Json out = Json::object();
    for (auto it = all.begin(); it != all.end(); ++it) {
        const bool always = std::find_if(std::begin(kAlwaysWritten), std::end(kAlwaysWritten), [&](const char* name) {
                                return it.key() == name;
                            }) != std::end(kAlwaysWritten);
        if (always || changed.contains(it.key())) out[it.key()] = *it;
    }
    return out;
}

}  // namespace

Json save_scene(const World& world, bool skipSpawned, SpawnedSkip* skipped) {
    SaveSceneOptions o;
    o.skipSpawned = skipSpawned;
    o.skipped = skipped;
    return save_scene(world, o);
}

Json snapshot_scene(const World& world) {
    SaveSceneOptions o;
    o.prefabs = PrefabSave::Marks;
    return save_scene(world, o);
}

Json save_scene(const World& world, const SaveSceneOptions& options) {
    const bool skipSpawned = options.skipSpawned;
    const PoseRest pose = collect_pose_rest(world);
    PrefabBaseCache cache;
    EntityJsonOptions eo;
    eo.skipSpawned = skipSpawned;
    eo.skipped = options.skipped;
    eo.prefabs = options.prefabs;
    eo.prefabCache = &cache;
    eo.prefabsExpanded = options.prefabsExpanded;
    if (!pose.empty()) eo.poseRest = &pose;
    Json scene = Json::object();
    scene["format"] = kSceneFormat;
    // The positions below are relative to the floating origin: written (as doubles) only when a rebase moved it, so every scene that
    // never had one is saved as before.
    if (const DVec3& o = world.origin(); o.x != 0.0 || o.y != 0.0 || o.z != 0.0)
        scene["origin"] = Json::array({o.x, o.y, o.z});
    scene["settings"] = settings_to_json(world);
    Json ents = Json::array();
    for (Entity e : world.roots()) {
        if (world.info(e).streamedCell || world.info(e).streamedProxy)
            continue;  // a streamed cell is its own file, loaded again by the streamer (and so is its proxy)
        if (skipSpawned && skip_spawned_subtree(world, e, eo)) continue;
        ents.push_back(entity_to_json(world, e, eo));
    }
    scene["entities"] = std::move(ents);
    return scene;
}

namespace {

// Elements per line for a flat Tilemap `tiles` array: the component's `width` (0 = no row layout).
int tilemap_row_length(std::span<const std::string> path, const Json& parent, const Json&) {
    const std::size_t n = path.size();
    if (n < 3 || path[n - 1] != "tiles" || path[n - 2] != "Tilemap" || path[n - 3] != "components") return 0;
    if (!parent.is_object()) return 0;
    auto it = parent.find("width");
    if (it == parent.end() || !it->is_number_integer()) return 0;
    const std::int64_t width = it->get<std::int64_t>();
    return width > 0 && width <= std::numeric_limits<int>::max() ? static_cast<int>(width) : 0;
}

const JsonFormat& scene_json_format() {
    static const JsonFormat format = [] {
        JsonFormat f;
        f.maxWidth = 100;
        f.rowLength = tilemap_row_length;
        return f;
    }();
    return format;
}

}  // namespace

std::string dump_scene_json(const Json& sceneOrPrefab) { return dump_json(sceneOrPrefab, scene_json_format()); }

Result<void> save_scene_json_file(std::string_view path, const Json& sceneOrPrefab) {
    return save_json_file(path, sceneOrPrefab, scene_json_format());
}

Result<CanonicalScene> canonical_scene_layout(std::string_view file) {
    auto bytes = fs::read_bytes(file);
    if (!bytes.ok()) return bytes.error();
    const std::string text(bytes->begin(), bytes->end());
    const bool bom = starts_with(text, "\xEF\xBB\xBF");
    auto parsed = parse_json(std::string_view(text).substr(bom ? 3 : 0), file);
    if (!parsed.ok()) return parsed.error();
    if (!parsed->is_object())
        return make_error(std::string(file) + ": a scene or prefab file must be a JSON object, got " +
                              describe_json_value(*parsed),
                          "Start from {\"format\": \"factoria.scene/1\", \"entities\": []} or "
                          "{\"format\": \"factoria.prefab/1\", \"entity\": {...}}.");
    CanonicalScene out;
    out.text = dump_scene_json(*parsed);
    auto again = parse_json(out.text, file);
    if (!again.ok() || *again != *parsed)
        return make_error(std::string(file) + ": the canonical layout would not read back as the same data.",
                          "This is an engine bug: report it with feedback.report and attach the file.");
    out.same = text == out.text;
    return out;
}

bool is_scene_or_prefab_file(std::string_view path) {
    const std::string lower = to_lower(path);
    return ends_with(lower, ".scene.json") || ends_with(lower, ".prefab.json");
}

std::vector<std::string> project_scene_files(std::string_view dir) {
    std::vector<std::string> out;
    const std::string prefix = dir.empty() ? std::string() : std::string(dir) + "/";
    for (const std::string& f : fs::list(dir.empty() ? "." : dir, true, ".json")) {
        if (!is_scene_or_prefab_file(f)) continue;
        const std::vector<std::string> parts = split(f.substr(prefix.size()), '/');
        const bool skip = [&] {  // a folder of tool state or copies somewhere on the way
            for (std::size_t i = 0; i + 1 < parts.size(); ++i)
                if ((!parts[i].empty() && parts[i][0] == '.') || parts[i] == "node_modules" ||
                    (i == 0 && dir.empty() && parts[i] == "build"))
                    return true;
            return false;
        }();
        if (!skip) out.push_back(f);
    }
    return out;
}

Result<void> save_scene_file(const World& world, std::string_view path, bool includeSpawned, SpawnedSkip* skipped,
                             std::vector<PrefabExpanded>* prefabsExpanded, bool writeAnywhere) {
    SaveSceneOptions o;
    o.skipSpawned = !includeSpawned;
    o.skipped = skipped;
    o.prefabs = PrefabSave::Keep;
    o.prefabsExpanded = prefabsExpanded;
    if (auto r = save_scene_json_file(path, save_scene(world, o)); !r.ok()) return r;
    // The terrain files the scene points to (heightmap, holes, splat maps) that terrain.sculpt, terrain.paint... edited in memory.
    if (auto r = save_all_terrain_files(world, nullptr, writeAnywhere); !r.ok())
        return make_error("The scene file '" + std::string(path) +
                              "' was written, but a terrain file was not: " + r.error().message,
                          r.error().hint);
    return {};
}

// ---------------------------------------------------------------- prefabs --
namespace {
Entity load_prefab_instance(World& world, std::string_view prefabPath, Entity parent, LoadReport& report,
                            const Json& overrides, int index, bool network) {
    std::string path(prefabPath);
    Json holder = Json::object({{"prefab", path}});
    if (overrides.is_object())
        for (auto it = overrides.begin(); it != overrides.end(); ++it) holder[it.key()] = *it;
    else if (!overrides.is_null())
        report.messages.push_back(
            {LoadMessage::Severity::Error, path, "",
             "Prefab overrides must be a JSON object, got " + describe_json_value(overrides),
             "Example: {\"name\": \"Boss\", \"components\": {\"Transform\": {\"position\": [0, 0, 0]}}}."});
    Loader loader(world, report, path);
    if (network) loader.set_network();
    Entity e = loader.load_entity(holder, parent, "", true);
    if (!e.is_null() && !parent.is_null() && index >= 0) world.set_parent(e, parent, false, index);
    loader.resolve_pending();
    return e;
}
}  // namespace

Entity instantiate_prefab(World& world, std::string_view prefabPath, Entity parent, LoadReport& report,
                          const Json& overrides, int index) {
    return load_prefab_instance(world, prefabPath, parent, report, overrides, index, false);
}

Entity instantiate_prefab_from_network(World& world, std::string_view prefabPath, LoadReport& report,
                                       const Json& overrides) {
    return load_prefab_instance(world, prefabPath, kNullEntity, report, overrides, -1, true);
}

Entity entity_from_network(World& world, const Json& entity, LoadReport& report) {
    Loader loader(world, report, "<network>");
    loader.set_network();
    Entity e = loader.load_entity(entity, kNullEntity, "", false);
    loader.resolve_pending();
    return e;
}

namespace {
// Joint3D.reference is a pose relative to the connected body. To the world, or to a body outside the prefab, it would be
// wrong in an instance placed or turned elsewhere, so the prefab leaves it out and the instance takes its own pose.
void drop_outside_joint_references(Json& node, const std::set<std::string>& ids) {
    if (node.contains("components") && node["components"].contains("Joint3D")) {
        Json& joint = node["components"]["Joint3D"];
        const bool inside = joint.contains("connected") && joint["connected"].is_string() &&
                            ids.count(joint["connected"].get<std::string>()) != 0;
        if (!inside) {
            joint.erase("reference");
            joint.erase("referenceBody");
        }
    }
    if (node.contains("children") && node["children"].is_array())
        for (Json& c : node["children"]) drop_outside_joint_references(c, ids);
}
}  // namespace

Json make_prefab(const World& world, Entity root) {
    Json p = Json::object();
    p["format"] = kPrefabFormat;
    const PoseRest pose = collect_pose_rest(world);
    EntityJsonOptions eo;
    if (!pose.empty()) eo.poseRest = &pose;
    p["entity"] = entity_to_json(world, root, eo);
    std::set<std::string> ids;
    collect_node_ids(p["entity"], ids);
    drop_outside_joint_references(p["entity"], ids);
    return p;
}

// ---------------------------------------------------------------- schemas --
namespace {

Json entity_schema() {
    Json compProps = Json::object();
    for (const TypeInfo* t : TypeRegistry::global().all()) {
        if (is_special_type(*t)) continue;
        compProps[t->name] = Json::object({{"$ref", "#/$defs/" + t->name}});
    }
    Json tags = Json::object(
        {{"type", "array"},
         {"items", Json::object({{"type", "string"}})},
         {"description", "Free-form labels, e.g. [\"enemy\", \"flying\"]. Find entities with world.findByTag."}});
    Json props = Json::object();
    props["id"] = Json::object({{"type", "string"},
                                {"description", "Stable unique id within the scene (e.g. \"player\"). Auto-generated "
                                                "if omitted. Entity fields reference entities by this id."}});
    props["name"] = Json::object({{"type", "string"}, {"description", "Display name (not unique)."}});
    props["tags"] = tags;
    props["active"] = Json::object(
        {{"type", "boolean"}, {"default", true}, {"description", "false disables the entity and its children."}});
    props["prefab"] = Json::object({{"type", "string"},
                                    {"x-assetType", "prefab"},
                                    {"description", "Optional prefab file to start from; the keys below are applied as "
                                                    "overrides (components deep-merge, children are appended)."}});
    props["overrides"] = Json::object(
        {{"type", "object"},
         {"additionalProperties", Json::object({{"type", "object"}})},
         {"description",
          "Only with \"prefab\": patches for the prefab's own descendants. Each key is a child's id or name, "
          "or a path of ids/names like \"Panel/Title\"; each value holds name, tags, active and components "
          "(components deep-merge). A key that matches no child is an error."}});
    props["components"] = Json::object(
        {{"type", "object"},
         {"properties", compProps},
         {"additionalProperties", false},
         {"description", "Component name -> (partial) field object. Missing fields keep their defaults."}});
    props["children"] = Json::object({{"type", "array"},
                                      {"items", Json::object({{"$ref", "#/$defs/Entity"}})},
                                      {"description", "Child entities (positions are relative to this entity)."}});
    return Json::object({{"type", "object"}, {"properties", props}, {"additionalProperties", false}});
}

Json schema_defs() {
    Json defs = Json::object();
    defs["Entity"] = entity_schema();
    for (const TypeInfo* t : TypeRegistry::global().all()) {
        if (t->name == "EntityInfo") continue;
        defs[t->name] = type_json_schema(*t);
    }
    return defs;
}

}  // namespace

Json scene_json_schema() {
    Json s = Json::object();
    s["$schema"] = "https://json-schema.org/draft/2020-12/schema";
    s["title"] = "FactorIA scene";
    s["description"] = "A scene: settings plus a tree of entities, each with components.";
    s["type"] = "object";
    s["properties"] = Json::object({
        {"$schema", Json::object({{"type", "string"}})},
        {"name", Json::object({{"type", "string"}})},
        {"format", Json::object({{"const", kSceneFormat}})},
        {"origin",
         Json::object(
             {{"type", "array"},
              {"items", Json::object({{"type", "number"}})},
              {"minItems", 3},
              {"maxItems", 3},
              {"description", "Floating origin: the world position (metres, doubles) of the scene's local (0, 0, 0), "
                              "written only when a rebase moved it (default [0, 0, 0])."}})},
        {"settings", Json::object({{"$ref", "#/$defs/SceneSettings"}})},
        {"entities", Json::object({{"type", "array"}, {"items", Json::object({{"$ref", "#/$defs/Entity"}})}})},
    });
    s["required"] = Json::array({"format", "entities"});
    s["additionalProperties"] = false;
    s["$defs"] = schema_defs();
    return s;
}

Json prefab_json_schema() {
    Json s = Json::object();
    s["$schema"] = "https://json-schema.org/draft/2020-12/schema";
    s["title"] = "FactorIA prefab";
    s["description"] = "A reusable entity tree. Instantiate with scene entities {\"prefab\": path} or the "
                       "scene.instantiate_prefab command.";
    s["type"] = "object";
    s["properties"] = Json::object({
        {"$schema", Json::object({{"type", "string"}})},
        {"format", Json::object({{"const", kPrefabFormat}})},
        {"entity", Json::object({{"$ref", "#/$defs/Entity"}})},
    });
    s["required"] = Json::array({"format", "entity"});
    s["additionalProperties"] = false;
    s["$defs"] = schema_defs();
    return s;
}

}  // namespace fa
