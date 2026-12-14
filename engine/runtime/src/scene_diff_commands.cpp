// scene.diff: what changed in a scene, as entities added, removed and changed with each field change as a JSON pointer plus
// the value before and after. Three ways to say what to compare:
//   {mark}      keeps the running scene in memory under a name (entity revisions + entity JSON), up to kMaxMarks of them
//   {since}     the running scene against such a mark; an entity whose edit revision did not move is skipped without being read
//   {a, b?}     two scene files, or a scene file against the running scene; files load into a scratch World
// and scene_run_with_diff, the `diff: true` argument of the scene editing commands. The order of the result is by entity id and
// by field name, so the same two scenes always give the same bytes.
#include "fa/runtime/internal/scene_diff.h"

#include <algorithm>
#include <list>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/scene/serialize.h"

namespace fa {

namespace {

constexpr std::size_t kMaxMarks = 8;
constexpr std::size_t kMaxMarkName = 64;

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

std::string escape_pointer(const std::string& key) {
    std::string out;
    for (char c : key) {
        if (c == '~')
            out += "~0";
        else if (c == '/')
            out += "~1";
        else
            out += c;
    }
    return out;
}

// One entity's changes, collected until the cap is full (the rest is only counted).
struct ChangeSink {
    Json list = Json::array();
    std::size_t* total = nullptr;  // all field changes seen, over all entities
    std::size_t* listed = nullptr;
    std::size_t cap = 0;
    void add(const char* op, const std::string& pointer, const Json* before, const Json* after) {
        ++*total;
        if (*listed >= cap) return;
        ++*listed;
        Json c = Json::object();
        c["op"] = op;
        c["pointer"] = pointer;
        if (before) c["before"] = *before;
        if (after) c["after"] = *after;
        list.push_back(std::move(c));
    }
};

void diff_json(const Json& a, const Json& b, const std::string& pointer, ChangeSink& sink) {
    if (a.is_object() && b.is_object()) {
        std::set<std::string> keys;
        for (auto it = a.begin(); it != a.end(); ++it) keys.insert(it.key());
        for (auto it = b.begin(); it != b.end(); ++it) keys.insert(it.key());
        for (const std::string& k : keys) {
            const std::string p = pointer + "/" + escape_pointer(k);
            const bool inA = a.contains(k), inB = b.contains(k);
            if (inA && inB)
                diff_json(a.at(k), b.at(k), p, sink);
            else if (inA)
                sink.add("remove", p, &a.at(k), nullptr);
            else
                sink.add("add", p, nullptr, &b.at(k));
        }
        return;
    }
    if (a.is_array() && b.is_array()) {
        const std::size_t n = std::max(a.size(), b.size());
        for (std::size_t i = 0; i < n; ++i) {
            const std::string p = pointer + "/" + std::to_string(i);
            if (i < a.size() && i < b.size())
                diff_json(a[i], b[i], p, sink);
            else if (i < a.size())
                sink.add("remove", p, &a[i], nullptr);
            else
                sink.add("add", p, nullptr, &b[i]);
        }
        return;
    }
    if (a != b) sink.add("replace", pointer, &a, &b);
}

Json entity_ref(const SceneDiffEntity& e) { return Json::object({{"id", e.id}, {"name", e.name}, {"path", e.path}}); }

std::string entity_path(const World& world, Entity e) {
    std::vector<std::string> parts;
    for (Entity p = e; p; p = world.parent(p)) {
        const EntityInfo& inf = world.info(p);
        parts.push_back(inf.name.empty() ? inf.id : inf.name);
    }
    std::string out;
    for (auto it = parts.rbegin(); it != parts.rend(); ++it) out += (out.empty() ? "" : "/") + *it;
    return out;
}

// What a Mark holds: the scene when it was taken.
struct Mark {
    std::string name;
    SceneDiffSnapshot snapshot;
};

struct MarkStore {
    std::list<Mark> marks;  // oldest first
    std::vector<std::string> names() const {
        std::vector<std::string> out;
        for (const Mark& m : marks) out.push_back(m.name);
        return out;
    }
};

[[noreturn]] void bad_arg(const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", message, hint);
}

bool has(const Json& a, const char* key) { return a.contains(key) && !a[key].is_null(); }

std::size_t read_cap(const Json& a, const char* key, std::size_t def, std::size_t max) {
    if (!has(a, key)) return def;
    if (!a[key].is_number_integer() && !a[key].is_number_unsigned())
        bad_arg(std::string("/") + key + ": must be a whole number.", "Example: \"" + std::string(key) + "\": 50.");
    const double v = a[key].get<double>();
    if (v < 1 || v > double(max))
        bad_arg(std::string("/") + key + ": must be between 1 and " + std::to_string(max) + ".",
                "Lower it, or narrow the comparison to fewer entities.");
    return std::size_t(v);
}

// Loads a scene file into a scratch world (the running world is not touched).
// Returns the load warnings.
Json load_into_scratch(World& scratch, const std::string& pointer, const std::string& path) {
    if (!fs::exists(path)) {
        auto scenes = fs::list("scenes", true, ".json");
        throw CommandError("not_found",
                           pointer + ": scene file '" + path + "' not found. " + did_you_mean(path, scenes),
                           "Use project.info to list the scene files.");
    }
    LoadReport report = load_scene_file(scratch, path);
    if (!report.ok())
        throw CommandError("invalid_argument",
                           pointer + ": scene file '" + path + "' did not load:\n" + report.summary(),
                           "Fix the errors above (scene.load on the file shows them too), then compare again.");
    Json warnings = Json::array();
    for (const LoadMessage& m : report.messages) warnings.push_back(m.to_string());
    return warnings;
}

// An entity a file does not hold: one a script spawned at runtime, or a streamed cell with what it loaded and its proxy.
bool outside_files(const World& world, Entity e) {
    for (Entity p = e; p; p = world.parent(p)) {
        const EntityInfo& inf = world.info(p);
        if (inf.scriptSpawned || inf.streamedCell || inf.streamedProxy) return true;
    }
    return false;
}

}  // namespace

SceneDiffEntity scene_diff_snapshot_entity(const World& world, Entity e) {
    SceneDiffEntity s;
    const EntityInfo& inf = world.info(e);
    s.id = inf.id;
    s.name = inf.name;
    s.path = entity_path(world, e);
    s.revision = world.entity_revision(e);
    EntityJsonOptions o;
    o.includeChildren = false;
    o.includeDefaults = true;
    s.json = entity_to_json(world, e, o);
    if (Entity p = world.parent(e)) s.json["parent"] = world.id_of(p);
    return s;
}

SceneDiffSnapshot scene_diff_snapshot_world(const World& world, bool skipSpawned) {
    SceneDiffSnapshot out;
    for (Entity e : world.entities()) {
        if (skipSpawned && outside_files(world, e)) continue;
        SceneDiffEntity s = scene_diff_snapshot_entity(world, e);
        std::string id = s.id;
        out.emplace(std::move(id), std::move(s));
    }
    return out;
}

Json scene_diff_compare(const SceneDiffSnapshot& before, const SceneDiffSnapshot& after,
                        const std::set<std::string>& unchanged, const SceneDiffLimits& limits) {
    Json added = Json::array(), removed = Json::array(), changed = Json::array();
    std::size_t nAdded = 0, nRemoved = 0, nChanged = 0, nChanges = 0, listedChanges = 0;
    std::size_t same = 0;
    for (const auto& [id, b] : before) {
        auto it = after.find(id);
        if (it == after.end()) {
            ++nRemoved;
            if (removed.size() < limits.maxEntities) removed.push_back(entity_ref(b));
        }
    }
    for (const auto& [id, a] : after) {
        auto it = before.find(id);
        if (it == before.end()) {
            ++nAdded;
            if (added.size() < limits.maxEntities) added.push_back(entity_ref(a));
            continue;
        }
        const SceneDiffEntity& b = it->second;
        ChangeSink sink;
        sink.total = &nChanges;
        sink.listed = &listedChanges;
        sink.cap =
            changed.size() < limits.maxEntities ? limits.maxChanges : 0;  // only a listed entity lists its changes
        const std::size_t totalBefore = nChanges;
        Json componentsAdded = Json::array(), componentsRemoved = Json::array();
        std::set<std::string> keys;
        for (auto k = b.json.begin(); k != b.json.end(); ++k) keys.insert(k.key());
        for (auto k = a.json.begin(); k != a.json.end(); ++k) keys.insert(k.key());
        for (const std::string& k : keys) {
            const bool inB = b.json.contains(k), inA = a.json.contains(k);
            if (k == "components") {
                const Json empty = Json::object();
                const Json& cb = inB ? b.json.at(k) : empty;
                const Json& ca = inA ? a.json.at(k) : empty;
                std::set<std::string> names;
                for (auto c = cb.begin(); c != cb.end(); ++c) names.insert(c.key());
                for (auto c = ca.begin(); c != ca.end(); ++c) names.insert(c.key());
                for (const std::string& n : names) {
                    if (!cb.contains(n))
                        componentsAdded.push_back(n);
                    else if (!ca.contains(n))
                        componentsRemoved.push_back(n);
                    else
                        diff_json(cb.at(n), ca.at(n), "/components/" + escape_pointer(n), sink);
                }
            } else if (inB && inA) {
                diff_json(b.json.at(k), a.json.at(k), "/" + escape_pointer(k), sink);
            } else if (inB) {
                sink.add("remove", "/" + escape_pointer(k), &b.json.at(k), nullptr);
            } else {
                sink.add("add", "/" + escape_pointer(k), nullptr, &a.json.at(k));
            }
        }
        if (nChanges == totalBefore && componentsAdded.empty() && componentsRemoved.empty()) {
            ++same;
            continue;
        }
        ++nChanged;
        if (changed.size() < limits.maxEntities) {
            Json c = entity_ref(a);
            if (!componentsAdded.empty()) c["componentsAdded"] = componentsAdded;
            if (!componentsRemoved.empty()) c["componentsRemoved"] = componentsRemoved;
            const std::size_t mine = nChanges - totalBefore;
            if (mine > sink.list.size()) c["changesOmitted"] = mine - sink.list.size();
            c["changes"] = std::move(sink.list);
            changed.push_back(std::move(c));
        }
    }
    Json out = Json::object();
    out["identical"] = nAdded == 0 && nRemoved == 0 && nChanged == 0;
    out["counts"] = Json::object({{"added", nAdded},
                                  {"removed", nRemoved},
                                  {"changed", nChanged},
                                  {"changes", nChanges},
                                  {"unchanged", same},
                                  {"notRead", unchanged.size()}});
    out["added"] = std::move(added);
    out["removed"] = std::move(removed);
    out["changed"] = std::move(changed);
    Json omitted = Json::object();
    if (nAdded > limits.maxEntities) omitted["added"] = nAdded - limits.maxEntities;
    if (nRemoved > limits.maxEntities) omitted["removed"] = nRemoved - limits.maxEntities;
    if (nChanged > limits.maxEntities) omitted["changed"] = nChanged - limits.maxEntities;
    if (nChanges > listedChanges) omitted["changes"] = nChanges - listedChanges;
    if (!omitted.empty()) {
        out["truncated"] = true;
        out["omitted"] = std::move(omitted);
    }
    return out;
}

Json scene_run_with_diff(World& world, const Json& args, bool withSubtree, const std::function<Json()>& run) {
    if (!args.is_object() || !args.contains("diff") || !args["diff"].is_boolean() || !args["diff"].get<bool>())
        return run();
    // The entities the call names, read before it runs.
    std::vector<Entity> touched;
    auto note = [&](const char* key) {
        if (!args.contains(key) || !args[key].is_string()) return;
        Entity e = world.find(args[key].get<std::string>());
        if (e && world.alive(e) && std::find(touched.begin(), touched.end(), e) == touched.end()) touched.push_back(e);
    };
    note("id");
    note("parent");
    if (withSubtree && args.contains("id") && args["id"].is_string()) {
        Entity root = world.find(args["id"].get<std::string>());
        std::vector<Entity> todo;
        if (root && world.alive(root)) todo.push_back(root);
        while (!todo.empty()) {
            Entity e = todo.back();
            todo.pop_back();
            if (std::find(touched.begin(), touched.end(), e) == touched.end()) touched.push_back(e);
            for (Entity c : world.children(e)) todo.push_back(c);
        }
    }
    std::set<std::string> idsBefore;
    for (Entity e : world.entities()) idsBefore.insert(world.id_of(e));
    SceneDiffSnapshot before;
    std::vector<std::string> keys;  // the key of each touched entity: its id before the edit
    for (Entity e : touched) {
        SceneDiffEntity s = scene_diff_snapshot_entity(world, e);
        keys.push_back(s.id);
        before.emplace(s.id, std::move(s));
    }

    Json result = run();

    SceneDiffSnapshot after;
    bool pending = false;
    for (std::size_t i = 0; i < touched.size(); ++i) {
        // A destroy that waits for the end of the frame leaves the entity in place: no change yet.
        if (!world.alive(touched[i])) continue;
        bool pendingNow = false;
        for (Entity p = touched[i]; p && !pendingNow; p = world.parent(p)) pendingNow = world.pending_destroy(p);
        if (pendingNow) {
            pending = true;  // seen as removed: the frame ends with it gone
            continue;
        }
        after.emplace(keys[i], scene_diff_snapshot_entity(world, touched[i]));
    }
    for (Entity e : world.entities()) {
        const std::string& id = world.id_of(e);
        if (idsBefore.count(id) || std::find(touched.begin(), touched.end(), e) != touched.end()) continue;
        after.emplace(id, scene_diff_snapshot_entity(world, e));
    }
    if (result.is_object()) {
        Json d = scene_diff_compare(before, after, {}, SceneDiffLimits{});
        if (pending) {
            d["pending"] = true;
            d["note"] =
                "The destroy runs at the end of this frame: the entities below `removed` are still in the world "
                "now and are listed as removed because they will be gone.";
        }
        if (args.contains("component") && args["component"].is_string() &&
            to_lower(args["component"].get<std::string>()) == "scenesettings")
            d["note"] = "The scene's settings (SceneSettings) are not compared: this diff covers entities only.";
        result["diff"] = std::move(d);
    }
    return result;
}

void register_scene_diff_commands(Engine& /*engine*/, Engine::Impl& I) {
    auto store = std::make_shared<MarkStore>();
    I.commands.add(
        {"scene.diff", "See what changed in a scene: entities added, removed and changed, field by field.",
         "Three ways. `mark` keeps the running scene under a name; later `since` (that name) lists what changed since: "
         "entities added and removed (id, name, path) and, for the changed ones, components added or removed and every "
         "field change as a JSON pointer with `before` and `after` (op add, remove or replace). `a` and `b` (scene "
         "files) compare two files without touching the running scene; `a` alone compares the file with the running "
         "scene. Arrays compare by index. Ordering is by entity id, then field name. `limit` caps the entities listed "
         "and `maxChanges` the field changes; `counts` and `omitted` say how many there are. Example: "
         "scene.diff {\"mark\":\"before\"}, then scene.diff {\"since\":\"before\"}" FA_COMMAND_DETAILS
         "Marks live in memory in the engine, at most 8 (a new one beyond that drops the oldest; the same name "
         "replaces itself) and are gone when the engine stops. An entity whose edit revision did not move since the "
         "mark is not read (`counts.notRead`, and a `note` says so): `identical` then means no edit moved a revision. "
         "Not seen: what physics, animation and script field assignments write every frame, and any code that writes "
         "component memory without calling bump_revision; the tilemap, terrain and foliage commands do bump it. "
         "`full` true reads every entity and sees all of it. Edits through commands, the editor and undo are seen. "
         "Each mark holds a full JSON copy of the scene (8 at most): on a big scene that is memory. Each entity is "
         "compared as scene.get_entity shows it, defaults included, "
         "without runtime-only values; `parent` is a field of the entity. Comparing a file with the running scene "
         "leaves out the entities scripts spawned at runtime. The scene's own settings are not compared. The scene "
         "editing commands (scene.spawn, destroy, set_parent, set_component, remove_component) take `diff: true` and "
         "return the same shape under `diff`, for the entities they touched.",
         parse_schema(R"({"type":"object","properties":{
               "mark":{"type":"string","description":"Keep the running scene under this name (max 64 characters) to compare with later. Alone: no other argument."},
               "since":{"type":"string","description":"Compare the running scene with the mark of this name."},
               "a":{"type":"string","description":"Scene file (project-relative, e.g. scenes/main.scene.json). Alone: compared with the running scene; with `b`: the 'before' file."},
               "b":{"type":"string","description":"Second scene file, the 'after' side. Needs `a`."},
               "full":{"type":"boolean","default":false,"description":"With `since`: read every entity, not only those whose edit revision moved. Slower; use it when something that writes memory directly (see the details) may have changed the scene."},
               "limit":{"type":"integer","default":100,"minimum":1,"description":"Most entities listed in each of added, removed and changed (the rest are counted in `omitted`)."},
               "maxChanges":{"type":"integer","default":200,"minimum":1,"description":"Most field changes listed over all changed entities (the rest are counted in `omitted`)."}},
               "additionalProperties":false})"),
         true, "scene"},
        [&I, store](const Json& a) {
            const bool hasMark = has(a, "mark"), hasSince = has(a, "since"), hasA = has(a, "a"), hasB = has(a, "b");
            if (hasMark && (hasSince || hasA || hasB))
                bad_arg("/mark: cannot be combined with " +
                            std::string(hasSince ? "/since"
                                        : hasA   ? "/a"
                                                 : "/b") +
                            ".",
                        "Take the mark alone ({\"mark\":\"name\"}), then compare with {\"since\":\"name\"}.");
            if (hasSince && (hasA || hasB))
                bad_arg(
                    std::string("/since and ") + (hasA ? "/a" : "/b") + " are both set: pick one baseline.",
                    "Use {\"since\":\"name\"} for a mark, or {\"a\":\"file\"} (and {\"b\":\"file\"}) for scene files.");
            if (hasB && !hasA)
                bad_arg("/b: needs /a.",
                        "Pass {\"a\":\"scenes/old.scene.json\",\"b\":\"scenes/new.scene.json\"}, or only /a.");
            if (!hasMark && !hasSince && !hasA)
                bad_arg("Nothing to compare: pass `mark`, `since` or `a`.",
                        "scene.diff {\"mark\":\"before\"} now, edit, then scene.diff {\"since\":\"before\"}; or "
                        "scene.diff {\"a\":\"scenes/old.scene.json\",\"b\":\"scenes/new.scene.json\"}.");
            for (const char* k : {"mark", "since", "a", "b"})
                if (has(a, k) && (!a[k].is_string() || a[k].get<std::string>().empty()))
                    bad_arg(std::string("/") + k + ": must be a non-empty string.",
                            "Example: \"" + std::string(k) + "\": \"before\".");
            SceneDiffLimits lim;
            lim.maxEntities = read_cap(a, "limit", lim.maxEntities, 10000);
            lim.maxChanges = read_cap(a, "maxChanges", lim.maxChanges, 10000);

            if (hasMark) {
                const std::string name = a["mark"].get<std::string>();
                if (name.size() > kMaxMarkName)
                    bad_arg("/mark: longer than " + std::to_string(kMaxMarkName) + " characters.",
                            "Use a short name like \"before\".");
                store->marks.remove_if([&](const Mark& m) { return m.name == name; });
                std::string dropped;
                if (store->marks.size() >= kMaxMarks) {
                    dropped = store->marks.front().name;
                    store->marks.pop_front();
                }
                Mark m;
                m.name = name;
                m.snapshot = scene_diff_snapshot_world(I.world, false);
                const std::size_t n = m.snapshot.size();
                store->marks.push_back(std::move(m));
                Json out = Json::object({{"mark", name}, {"entities", n}, {"marks", store->names()}});
                if (!dropped.empty()) out["droppedMark"] = dropped;
                return out;
            }

            if (hasSince) {
                const std::string name = a["since"].get<std::string>();
                auto it = std::find_if(store->marks.begin(), store->marks.end(),
                                       [&](const Mark& m) { return m.name == name; });
                if (it == store->marks.end()) {
                    const auto names = store->names();
                    throw CommandError(
                        "not_found",
                        "/since: no mark named '" + name + "'. " +
                            (names.empty() ? std::string("No mark is held.") : did_you_mean(name, names)),
                        "Take one first with scene.diff {\"mark\":\"" + name +
                            "\"}; marks are kept in memory (at most 8) and are gone when the engine stops.");
                }
                const bool full = a.contains("full") && a["full"].is_boolean() && a["full"].get<bool>();
                SceneDiffSnapshot after;
                std::set<std::string> unchanged;
                for (Entity e : I.world.entities()) {
                    const std::string& id = I.world.id_of(e);
                    auto b = it->snapshot.find(id);
                    if (!full && b != it->snapshot.end() && b->second.revision == I.world.entity_revision(e)) {
                        unchanged.insert(id);
                        continue;
                    }
                    after.emplace(id, scene_diff_snapshot_entity(I.world, e));
                }
                SceneDiffSnapshot before;  // only the entities that can differ: the ones that moved or are gone
                for (const auto& [id, s] : it->snapshot)
                    if (!unchanged.count(id)) before.emplace(id, s);
                Json out = scene_diff_compare(before, after, unchanged, lim);
                out["since"] = name;
                if (!unchanged.empty())
                    out["note"] =
                        "`identical` and the lists only cover entities an edit touched: " +
                        std::to_string(unchanged.size()) +
                        " entities whose edit revision did not move were not read (`counts.notRead`). Physics, "
                        "animation, script field writes and anything that writes memory directly do not move it; "
                        "pass full:true to compare every entity.";
                return out;
            }

            const std::string pathA = a["a"].get<std::string>();
            World scratchA;
            Json warningsA = load_into_scratch(scratchA, "/a", pathA), warningsB = Json::array();
            SceneDiffSnapshot before = scene_diff_snapshot_world(scratchA, false);
            Json out;
            if (hasB) {
                const std::string pathB = a["b"].get<std::string>();
                World scratchB;
                warningsB = load_into_scratch(scratchB, "/b", pathB);
                out = scene_diff_compare(before, scene_diff_snapshot_world(scratchB, false), {}, lim);
                out["b"] = pathB;
            } else {
                out = scene_diff_compare(before, scene_diff_snapshot_world(I.world, true), {}, lim);
                out["b"] = "running scene";
                out["note"] =
                    "The running scene's entities that scripts spawned at runtime and the streamed cells (with "
                    "their proxies) are left out: a scene file does not hold them.";
            }
            out["a"] = pathA;
            if (!warningsA.empty()) out["warningsA"] = warningsA;
            if (!warningsB.empty()) out["warningsB"] = warningsB;
            return out;
        });
    I.commands.declare_capabilities("scene.diff", capability_sets::reads());
}

}  // namespace fa
