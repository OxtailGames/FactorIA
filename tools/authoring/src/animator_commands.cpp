// The animator.* commands that write (docs/animation/ANIMATION_GRAPH_COMMANDS.md): animation graph files (*.animgraph.json) and
// the graph fields of an Animator. Every one reads the target as JSON, changes a copy, judges both with the checks `validate`
// uses (only errors the edit adds refuse it, so a graph that had one can still be fixed) and only then writes: the file in
// canonical form (key order and the keys the engine ignores are kept) or the component. A refused edit writes nothing.
#include <algorithm>
#include <cmath>
#include <format>
#include <functional>
#include <map>
#include <optional>
#include <set>
#include <utility>

#include "authoring_internal.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "fa/scene/anim_blend.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/anim_layers.h"
#include "fa/scene/animation.h"
#include "fa/scene/serialize.h"

namespace fa {

namespace {

constexpr const char* kSuffix = ".animgraph.json";
constexpr std::uint64_t kMaxGraphBytes = 8ull * 1024 * 1024;
constexpr std::size_t kMaxLayoutNodes = 4096;
constexpr std::size_t kMaxNameBytes = 200;
constexpr std::size_t kMaxRestore = 16;
// The fields of an Animator these commands write.
constexpr const char* kFields[] = {"graph", "params", "states", "transitions", "layers", "state"};

[[noreturn]] void refuse(std::string message, std::string hint, const char* code = "invalid_argument") {
    throw CommandError(code, std::move(message), std::move(hint));
}

std::string str_arg(const Json& args, const char* key) {
    const auto it = args.find(key);
    return it != args.end() && it->is_string() ? it->get<std::string>() : std::string();
}

bool flag_arg(const Json& args, const char* key) {
    const auto it = args.find(key);
    return it != args.end() && it->is_boolean() && it->get<bool>();
}

std::string required_name(const Json& args, const char* key, const char* what) {
    const std::string name = str_arg(args, key);
    if (name.empty() || name.size() > kMaxNameBytes)
        refuse(std::format("`{}` must name {} (1 to {} bytes).", key, what, kMaxNameBytes), "Give its name.");
    return name;
}

// `args[key]` as a position below `limit`.
std::size_t index_arg(const Json& args, const char* key, std::size_t limit, const char* what) {
    const auto it = args.find(key);
    if (it == args.end() || !it->is_number()) refuse(std::format("`{}` is missing.", key), "Give a position, from 0.");
    const double v = it->get<double>();
    if (!(v >= 0.0 && v < double(limit)) || v != std::floor(v))
        refuse(std::format("`{}` is {}, and there {} {} {}{}.", key, it->dump(), limit == 1 ? "is" : "are", limit, what,
                           limit == 1 ? "" : "s"),
               limit ? std::format("Use 0 to {}; animator.get lists them in order.", limit - 1)
                     : "There is nothing at any position yet.");
    return std::size_t(v);
}

std::vector<std::string> keys_of(const Json& object) {
    std::vector<std::string> out;
    if (object.is_object())
        for (auto it = object.begin(); it != object.end(); ++it) out.push_back(it.key());
    return out;
}

const Json& member(const Json& object, const char* key) {
    static const Json none;
    if (!object.is_object()) return none;
    const auto it = object.find(key);
    return it == object.end() ? none : *it;
}

std::string text_of(const Json& object, const char* key) {
    const Json& v = member(object, key);
    return v.is_string() ? v.get<std::string>() : std::string();
}

// `graph` without what the runtime ignores: what the revision is the hash of.
Json without_editor(Json graph) {
    if (graph.is_object()) graph.erase("editor");
    return graph;
}

// ------------------------------------------------------------------------------------------------------- the target --

struct Target {
    std::string graph;  // the file edited ("" = an Animator's inline fields)
    Entity e{};
    std::string entity;               // its id
    Json doc;                         // what is edited: the file, or the Animator's inline fields
    std::optional<std::string> text;  // the file as it was
    // The graph file of the Animator (null: none, or it does not read).
    std::shared_ptr<AnimGraphAsset> file;
    Json fileDoc;
    std::optional<std::vector<std::string>> clips;  // the clips a state may name (none: not known)
    bool flat = false;                              // a 2D clip Animator

    bool inlined() const { return graph.empty(); }
    std::string revision(const Json& d) const {
        if (!inlined()) return sha256_hex(dump_json(without_editor(d)));
        return sha256_hex(dump_json(Json::object({{"inline", d}, {"file", without_editor(fileDoc)}})));
    }
};

std::string graph_path(const std::string& given, const char* command) {
    const std::string path = resolve_caller_project_path(given, command);
    if (!ends_with(to_lower(path), kSuffix))
        refuse(std::format("{}: '{}' is not a *{} file.", command, path, kSuffix),
               "Animation graph files end in .animgraph.json, e.g. \"anim/hero.animgraph.json\".");
    return path;
}

// The bytes of `path`, a JSON object no larger than a graph may be.
Json read_graph_file(const std::string& path, std::optional<std::string>& text, const char* command) {
    if (!fs::exists(path))
        refuse(std::format("{}: there is no file '{}'.", command, path),
               "Make it with animator.create {\"graph\": ...}.", "not_found");
    if (fs::file_size(path) > std::int64_t(kMaxGraphBytes))
        refuse(std::format("{}: '{}' is over the 8 MiB limit of a graph file.", command, path), "Split the graph.");
    auto bytes = fs::read_bytes(path);
    if (!bytes.ok()) refuse(path + ": " + bytes.error().message, "Check its permissions.", "failed");
    text = std::string(bytes->begin(), bytes->end());
    auto json = parse_json(starts_with(*text, "\xEF\xBB\xBF") ? text->substr(3) : *text, path);
    if (!json.ok()) refuse(json.error().message, json.error().hint);
    if (!json->is_object() || !is_anim_graph_json(*json))
        refuse(std::format("{}: '{}' is not an animation graph.", command, path),
               std::format("Its first key is \"format\": \"{}\".", kAnimGraphFormat));
    return std::move(*json);
}

Json animator_fields(const World& w, Entity e) {
    const Json all = component_to_json(w, e, *TypeRegistry::global().of<Animator>(), true);
    Json out = Json::object();
    for (const char* key : kFields) out[key] = member(all, key);
    return out;
}

// The clips a state of `e` may name and whether it plays 2D clips.
void read_clips(World& w, Entity e, Target& t) {
    if (!w.get<Animator>(e)) return;
    if (auto described = animator_describe(w, e); described.ok()) t.flat = text_of(*described, "kind") == "clips";
    auto clips = animator_clips(w, e);
    if (!clips.ok()) return;
    std::vector<std::string> names;
    for (const Json& c : *clips)
        if (const std::string name = text_of(c, "name"); !name.empty()) names.push_back(name);
    const Json& inlineClips = w.get<Animator>(e)->clips;
    for (const std::string& name : keys_of(inlineClips)) names.push_back(name);
    if (!names.empty()) t.clips = std::move(names);
}

Target load_target(Engine::Impl& I, const Json& args, const char* command) {
    const std::string graph = str_arg(args, "graph"), entity = str_arg(args, "entity");
    if (graph.empty() == entity.empty())
        refuse(
            std::format("{}: give `graph` (a .animgraph.json) or `entity`, one of the two.", command),
            "`graph` edits the file every Animator that names it shares; `entity` edits that Animator's own fields.");
    Target t;
    if (!graph.empty()) {
        t.graph = graph_path(graph, command);
        t.doc = read_graph_file(t.graph, t.text, command);
        return t;
    }
    t.e = need_entity(I.world, args, "entity");
    t.entity = I.world.id_of(t.e);
    if (!I.world.get<Animator>(t.e))
        refuse(std::format("{}: entity '{}' has no Animator component.", command, t.entity),
               "Add one (scene.set_component) or make a graph for it: animator.create {graph, entity}.", "not_found");
    t.doc = animator_fields(I.world, t.e);
    if (const std::string file = text_of(t.doc, "graph"); !file.empty() && fs::exists(file)) {
        std::optional<std::string> text;
        t.fileDoc = read_graph_file(file, text, command);
        t.file = std::make_shared<AnimGraphAsset>();
        t.file->path = file;
        parse_anim_graph(t.fileDoc, *t.file);
    }
    read_clips(I.world, t.e, t);
    return t;
}

// An entity whose graph file is missing is edited blind, which would judge the edit against half a graph.
void need_file(const Target& t, const char* command) {
    if (t.inlined() && !text_of(t.doc, "graph").empty() && !t.file)
        refuse(
            std::format("{}: the graph file '{}' of '{}' does not exist.", command, text_of(t.doc, "graph"), t.entity),
            "Create it with animator.create, or clear Animator.graph.", "not_found");
}

void check_revision(const Target& t, const Json& args, const char* command) {
    const std::string asked = str_arg(args, "revision");
    if (asked.empty() || asked == t.revision(t.doc)) return;
    refuse(std::format("{}: {} changed since revision {}.", command,
                       t.inlined() ? "the Animator of '" + t.entity + "'" : "'" + t.graph + "'", asked.substr(0, 12)),
           "Read it again with animator.get and repeat with its `revision`; nothing was written.", "conflict");
}

// ---------------------------------------------------------------------------------------------------------- judging --

struct Found {
    bool warning = false;
    std::string pointer, message, hint;
};

void add_issues(std::vector<Found>& out, const std::vector<AnimGraphIssue>& issues, const std::string& prefix) {
    for (const AnimGraphIssue& i : issues) out.push_back({i.warning, prefix + i.pointer, i.message, i.hint});
}

// The machine of one layer (a plain clip or blend is checked as the one state of a machine).
void judge_layer(const Target& t, const Json& layer, const std::string& pointer, const Json& params, bool entity,
                 std::vector<Found>& out) {
    if (!layer.is_object()) return;
    Json states = member(layer, "states");
    const bool plain = !states.is_object() || states.empty();
    if (plain) {
        Json state = Json::object();
        for (const char* key : {"blend", "clip", "loop"})
            if (layer.contains(key)) state[key] = layer[key];
        states = Json::object();
        if (state.contains("clip") || state.contains("blend")) states["layer"] = std::move(state);
    }
    if (const std::string weight = text_of(layer, "weight"); !weight.empty() && !params.contains(weight))
        out.push_back({!entity, pointer + "/weight", "there is no parameter '" + weight + "' for `weight` to follow",
                       "Declare it in `params`. " + did_you_mean(weight, keys_of(params))});
    if (states.empty() && !layer.contains("transitions")) return;
    AnimGraphCheck check;
    check.states = &states;
    check.transitions = layer.contains("transitions") ? &layer["transitions"] : nullptr;
    check.values = &params;
    check.state = text_of(layer, "state");
    check.clips = t.clips ? &*t.clips : nullptr;
    check.clips2d = t.flat;
    add_issues(out, check_anim_graph(check), pointer);
}

// Everything `validate` would say of `doc` as the target's new content.
std::vector<Found> judge(const Target& t, const Json& doc) {
    std::vector<Found> out;
    Json params = Json::object();
    if (!t.inlined()) {
        AnimGraphAsset asset;
        asset.path = t.graph;
        add_issues(out, parse_anim_graph(doc, asset), "");
        AnimGraphCheck check;
        check.file = &asset;
        check.clips = t.clips ? &*t.clips : nullptr;
        check.clips2d = t.flat;
        add_issues(out, check_anim_graph(check), "");
        params = asset.params;
    } else {
        AnimGraphCheck check;
        check.file = t.file.get();
        check.params = &member(doc, "params");
        check.states = &member(doc, "states");
        check.transitions = &member(doc, "transitions");
        check.state = text_of(doc, "state");
        check.clips = t.clips ? &*t.clips : nullptr;
        check.clips2d = t.flat;
        add_issues(out, check_anim_graph(check), "");
        if (t.file) params = t.file->params;
        for (const std::string& name : keys_of(member(doc, "params"))) params[name] = doc["params"][name];
        if (!t.flat) {
            const Json none;
            const Json& masks = t.file ? t.file->masks : none;
            std::vector<AnimLayerDef> fileDefs, ownDefs;
            if (t.file) read_anim_layers(t.file->layers, masks, "/layers", fileDefs);
            add_issues(out, read_anim_layers(member(doc, "layers"), masks, "/layers", ownDefs, fileDefs), "");
        }
    }
    const Json& layers = member(doc, "layers");
    if (layers.is_array())
        for (std::size_t i = 0; i < layers.size(); ++i)
            judge_layer(t, layers[i], "/layers/" + std::to_string(i), params, t.inlined(), out);
    return out;
}

// The findings of `after` that `before` did not have (by their text: positions move with an edit).
std::vector<Found> added(const std::vector<Found>& before, const std::vector<Found>& after) {
    std::map<std::pair<bool, std::string>, int> had;
    for (const Found& f : before) ++had[{f.warning, f.message}];
    std::vector<Found> out;
    for (const Found& f : after)
        if (had[{f.warning, f.message}]-- <= 0) out.push_back(f);
    return out;
}

Json found_json(const std::vector<Found>& found, std::size_t cap) {
    Json out = Json::array();
    for (const Found& f : found) {
        if (out.size() >= cap) break;
        out.push_back(Json::object({{"severity", f.warning ? "warning" : "error"},
                                    {"pointer", f.pointer},
                                    {"message", f.message},
                                    {"hint", f.hint}}));
    }
    return out;
}

// -------------------------------------------------------------------------------------------------------- writing ----

void put_file(const std::string& path, const std::optional<std::string>& text) {
    if (text) {
        if (auto w = fs::write_text(path, *text); !w.ok())
            refuse(path + ": " + w.error().message,
                   w.error().hint.empty() ? "Check that the folder is writable." : w.error().hint, "failed");
    } else if (fs::exists(path)) {
        std::error_code ec;
        fs::remove_file(fs::resolve(path), ec);
        if (ec) refuse(path + ": " + ec.message(), "Check that the file is not open elsewhere.", "failed");
    }
}

Json undo_call(Json files, Json entities) {
    Json args = Json::object();
    if (!files.empty()) args["files"] = std::move(files);
    if (!entities.empty()) args["entities"] = std::move(entities);
    return Json::object({{"command", "animator.restore"}, {"args", std::move(args)}});
}

// `now`: what the edit left in the file, so that taking it back later does not take someone else's edit with it.
Json file_undo(const std::string& path, const std::optional<std::string>& before,
               const std::optional<std::string>& now) {
    return Json::object({{"path", path},
                         {"text", before ? Json(*before) : Json(nullptr)},
                         {"now", now ? Json(sha256_hex(*now)) : Json(nullptr)}});
}

// What the edit of the file `t` breaks in the Animators of the open scenes that use it, in their own fields over it
// (`own`: what is wrong with the file itself, said already).
void judge_users(World& w, const Target& t, const Json& after, const std::vector<Found>& own,
                 std::vector<Found>& warnings) {
    constexpr std::size_t kMaxUsers = 64;
    std::vector<Entity> users;
    w.each<Animator>([&](Entity e, Animator& a) {
        const bool plain = a.states.empty() && a.transitions.empty() && a.layers.empty() && a.state.empty();
        if (!plain && a.graph == t.graph && users.size() < kMaxUsers) users.push_back(e);
    });
    if (users.empty()) return;
    auto asset = [&](const Json& doc) {
        auto out = std::make_shared<AnimGraphAsset>();
        out->path = t.graph;
        parse_anim_graph(doc, *out);
        return out;
    };
    const std::shared_ptr<AnimGraphAsset> was = asset(t.doc), now = asset(after);
    for (const Entity e : users) {
        Target user;
        user.e = e;
        user.entity = w.id_of(e);
        user.doc = animator_fields(w, e);
        read_clips(w, e, user);
        user.clips.reset();  // the clips of a shared graph are anim.check's business
        user.file = was;
        const std::vector<Found> before = judge(user, user.doc);
        user.file = now;
        for (Found& f : added(before, judge(user, user.doc))) {
            if (std::any_of(own.begin(), own.end(), [&](const Found& o) { return o.message == f.message; })) continue;
            f.warning = true;
            f.message = std::format("entity '{}', in its own Animator fields: {}", user.entity, f.message);
            warnings.push_back(std::move(f));
        }
    }
}

std::string canonical_text(const Json& graph) {
    std::string text = dump_json(graph);
    if (text.size() > kMaxGraphBytes)
        refuse("the graph would be over the 8 MiB limit of a graph file.", "Split it into several graphs.");
    return text;
}

// An issue's message as the middle of a sentence: some end with a full stop, and the sentence brings its own.
std::string clause(const std::string& message) {
    return message.ends_with('.') ? message.substr(0, message.size() - 1) : message;
}

// Judges `after` against what was there, writes it unless `dryRun` and answers. `extra`: what the command adds.
// `layoutOnly`: `after` differs under `editor` alone, which nothing is judged by, so there is nothing to find.
Json commit(Engine::Impl& I, Target& t, const Json& after, const Json& args, Json extra, bool layoutOnly = false) {
    const std::vector<Found> news = layoutOnly ? std::vector<Found>() : added(judge(t, t.doc), judge(t, after));
    std::vector<Found> errors, warnings;
    for (const Found& f : news) (f.warning ? warnings : errors).push_back(f);
    if (!errors.empty()) {
        std::string message = std::format("the edit was refused, it would leave {} new error{}:", errors.size(),
                                          errors.size() == 1 ? "" : "s");
        for (std::size_t i = 0; i < errors.size() && i < 5; ++i)
            message +=
                std::format(" {}: {}.", errors[i].pointer.empty() ? "/" : errors[i].pointer, clause(errors[i].message));
        refuse(message, errors[0].hint.empty() ? "Nothing was written." : errors[0].hint + " Nothing was written.");
    }
    const bool dryRun = flag_arg(args, "dryRun");
    const bool changed = after.dump() != t.doc.dump();  // `!=` would miss a new key order
    if (changed && !t.inlined() && !layoutOnly) judge_users(I.world, t, after, news, warnings);
    Json out = t.inlined() ? Json::object({{"entity", t.entity}}) : Json::object({{"graph", t.graph}});
    if (const std::string layer = str_arg(args, "layer"); !layer.empty()) out["layer"] = layer;
    for (auto it = extra.begin(); it != extra.end(); ++it) out[it.key()] = it.value();
    out["changed"] = changed;
    if (dryRun) out["dryRun"] = true;
    std::string revision = t.revision(after);
    if (changed && !dryRun) {
        if (!t.inlined()) {
            const std::string text = canonical_text(after);
            put_file(t.graph, text);
            clear_anim_graph_cache();
            out["undo"] = undo_call(Json::array({file_undo(t.graph, t.text, text)}), Json::array());
        } else {
            Json fields = Json::object(), previous = Json::object();
            for (const char* key : kFields)
                if (member(after, key).dump() != member(t.doc, key).dump()) {
                    fields[key] = member(after, key);
                    previous[key] = member(t.doc, key);
                }
            set_component(I.world, Json::object({{"id", t.entity}, {"component", "Animator"}, {"fields", fields}}));
            revision = t.revision(animator_fields(I.world, t.e));
            out["undo"] = undo_call(
                Json::array(), Json::array({Json::object({{"entity", t.entity}, {"fields", std::move(previous)}})}));
        }
    }
    out["revision"] = revision;
    if (!warnings.empty()) out["warnings"] = found_json(warnings, 20);
    return out;
}

// --------------------------------------------------------------------------------------------- finding the machine --

Json* layer_in(Json& doc, const std::string& name) {
    if (!doc.is_object()) return nullptr;
    const auto layers = doc.find("layers");
    if (layers == doc.end() || !layers->is_array()) return nullptr;
    for (Json& l : *layers)
        if (text_of(l, "name") == name) return &l;
    return nullptr;
}

std::vector<std::string> layer_names(const Target& t, const Json& doc) {
    std::vector<std::string> out;
    for (const Json* list : {&member(doc, "layers"), t.file ? &std::as_const(t.file->layers) : nullptr})
        if (list && list->is_array())
            for (const Json& l : *list)
                if (const std::string name = text_of(l, "name");
                    !name.empty() && std::find(out.begin(), out.end(), name) == out.end())
                    out.push_back(name);
    return out;
}

const Json* file_layer(const Target& t, const std::string& name) {
    if (!t.file || !t.file->layers.is_array()) return nullptr;
    for (const Json& l : t.file->layers)
        if (text_of(l, "name") == name) return &l;
    return nullptr;
}

// The object that holds `states` and `transitions` of the layer `layer` ("" = the base). An Animator's layer that is
// only in its graph file is copied into its own `layers` first (an inline layer replaces the file's of that name).
Json& owner_of(const Target& t, Json& doc, const std::string& layer) {
    if (layer.empty()) return doc;
    if (Json* l = layer_in(doc, layer)) return *l;
    if (t.inlined())
        if (const Json* l = file_layer(t, layer)) {
            if (!doc["layers"].is_array()) doc["layers"] = Json::array();
            doc["layers"].push_back(*l);
            return doc["layers"].back();
        }
    refuse(std::format("there is no layer '{}'.", layer),
           did_you_mean(layer, layer_names(t, doc)) + " Make it with animator.set_layer.", "not_found");
}

std::vector<std::string> segments(const std::string& path) {
    std::vector<std::string> out = split(path, '/');
    bool bad = out.empty() || out.size() > std::size_t(kAnimMaxDepth);
    for (const std::string& s : out) bad = bad || s.empty() || s == "*" || s.size() > kMaxNameBytes;
    if (bad)
        refuse(std::format("'{}' is not a state path.", path.substr(0, kMaxNameBytes)),
               std::format("A path is names joined by \"/\", at most {} deep: \"locomotion/run\".", kAnimMaxDepth));
    return out;
}

// An Animator's state of the graph file is copied into its own `states` before something in it changes (an inline state
// replaces the file's of that name).
void own_top_state(const Target& t, Json& doc, const std::string& layer, const std::string& top) {
    if (!t.inlined() || !layer.empty() || !t.file || !t.file->states.contains(top)) return;
    if (member(doc, "states").contains(top)) return;
    if (!doc["states"].is_object()) doc["states"] = Json::object();
    doc["states"][top] = t.file->states[top];
}

// The state object `parts` leads to from `owner`, or null.
Json* state_at(Json& owner, const std::vector<std::string>& parts, std::size_t count) {
    Json* at = &owner;
    for (std::size_t i = 0; i < count; ++i) {
        if (!at->is_object()) return nullptr;
        const auto states = at->find("states");
        if (states == at->end() || !states->is_object()) return nullptr;
        const auto child = states->find(parts[i]);
        if (child == states->end()) return nullptr;
        at = &*child;
    }
    return at->is_object() ? at : nullptr;
}

// Every state path of the machine the target sees: the file's and the Animator's own.
std::vector<std::string> state_paths(const Target& t, const Json& doc, const std::string& layer) {
    Json states = Json::object();
    const Json* owner = &doc;
    if (!layer.empty()) {
        owner = nullptr;
        const Json& list = member(doc, "layers");
        if (list.is_array())
            for (const Json& l : list)
                if (text_of(l, "name") == layer) owner = &l;
        if (!owner) owner = file_layer(t, layer);
    } else if (t.file) {
        states = t.file->states;
    }
    if (owner && member(*owner, "states").is_object())
        for (const std::string& name : keys_of((*owner)["states"])) states[name] = (*owner)["states"][name];
    return anim_state_paths(states);
}

[[noreturn]] void no_state(const Target& t, const Json& doc, const std::string& layer, const std::string& path) {
    const std::vector<std::string> paths = state_paths(t, doc, layer);
    refuse(std::format("there is no state '{}'{}.", path, layer.empty() ? "" : " in layer '" + layer + "'"),
           paths.empty() ? "It has no states yet: animator.set_state makes one." : did_you_mean(path, paths),
           "not_found");
}

// ------------------------------------------------------------------------------------------------------ references --

// Calls `fn(prefix, levelOwner)` for the level of `owner` and every machine inside it.
void each_level(Json& owner, const std::string& prefix, const std::function<void(const std::string&, Json&)>& fn,
                int depth = 0) {
    fn(prefix, owner);
    if (!owner.is_object() || depth >= kAnimMaxDepth) return;
    const auto states = owner.find("states");
    if (states == owner.end() || !states->is_object()) return;
    for (auto it = states->begin(); it != states->end(); ++it)
        if (it->is_object() && it->contains("states")) each_level(*it, prefix + it.key() + "/", fn, depth + 1);
}

// The path `to` of a transition of the level `prefix` names ("" = `exit` or nothing).
std::string target_path(const Json& levelOwner, const std::string& prefix, const std::string& to) {
    const Json& states = member(levelOwner, "states");
    if (to.empty() || (to == "exit" && !states.contains(to))) return {};
    if (to.starts_with('/') && !states.contains(to)) return to.substr(1);
    return prefix + to;
}

bool within(const std::string& path, const std::string& state) {
    return path == state || path.starts_with(state + "/");
}

// Takes `name` out of the `entry` of `machine`; true when it was there.
bool drop_entry(Json& machine, const std::string& name) {
    if (!machine.is_object() || !machine.contains("entry")) return false;
    Json& entry = machine["entry"];
    if (entry.is_string()) {
        if (entry.get<std::string>() != name) return false;
        machine.erase("entry");
        return true;
    }
    if (!entry.is_array()) return false;
    Json kept = Json::array();
    for (const Json& c : entry)
        if (text_of(c, "to") != name) kept.push_back(c);
    if (kept.size() == entry.size()) return false;
    if (kept.empty())
        machine.erase("entry");
    else
        entry = std::move(kept);
    return true;
}

// -------------------------------------------------------------------------------------------------------- commands ----

// `into` changed by `fields`: a key replaces that key, a null removes it; `replace` starts from nothing.
Json merged_fields(const Json& into, const Json& fields, bool replace) {
    if (!fields.is_object()) refuse("`fields` must be an object.", "E.g. {\"clip\": \"walk\", \"loop\": true}.");
    Json out = replace || !into.is_object() ? Json::object() : into;
    for (auto it = fields.begin(); it != fields.end(); ++it) {
        if (it->is_null())
            out.erase(it.key());
        else
            out[it.key()] = it.value();
    }
    return out;
}

// `object` with `key` moved to (or inserted at) the position `at`.
Json placed(const Json& object, const std::string& key, std::size_t at) {
    Json out = Json::object();
    std::size_t i = 0;
    bool done = false;
    for (auto it = object.begin(); it != object.end(); ++it) {
        if (it.key() == key) continue;
        if (i++ == at) {
            out[key] = object[key];
            done = true;
        }
        out[it.key()] = it.value();
    }
    if (!done) out[key] = object[key];
    return out;
}

Json set_param(Engine::Impl& I, const Json& args) {
    Target t = load_target(I, args, "animator.set_param");
    need_file(t, "animator.set_param");
    check_revision(t, args, "animator.set_param");
    const std::string name = required_name(args, "name", "a parameter");
    const Json& value = member(args, "value");
    if (!value.is_number() && !value.is_boolean())
        refuse("`value` must be a number or a boolean.", "It is the parameter's default, and says its type.");
    Json doc = t.doc;
    if (!doc["params"].is_object()) doc["params"] = Json::object();
    doc["params"][name] = value;
    return commit(I, t, doc, args, Json::object({{"name", name}}));
}

// Where `name` is read by the machine `owner` (and its sub-machines).
void param_uses(Json& owner, const std::string& where, const std::string& name, std::vector<std::string>& out) {
    auto reads = [&](const Json& when) {
        if (!when.is_string()) return false;
        for (const AnimCondition::Node& n : compile_anim_condition(when.get<std::string>())->nodes)
            if (n.kind != AnimCondition::Kind::Not && n.kind != AnimCondition::Kind::And &&
                n.kind != AnimCondition::Kind::Or)
                if ((!n.lhs.constant && n.lhs.text == name) || (!n.rhs.constant && n.rhs.text == name)) return true;
        return false;
    };
    each_level(owner, "", [&](const std::string& prefix, Json& level) {
        const Json& transitions = member(level, "transitions");
        if (transitions.is_array())
            for (std::size_t i = 0; i < transitions.size(); ++i)
                if (reads(member(transitions[i], "when")))
                    out.push_back(std::format("{}transition {} of \"{}\"", where, i, prefix));
        for (const std::string& state : keys_of(member(level, "states"))) {
            const Json& s = level["states"][state];
            const Json& speed = member(s, "speed");
            const Json& blend = member(s, "blend");
            const Json& entry = member(s, "entry");
            bool used = text_of(s, "speed") == name || text_of(speed, "param") == name || text_of(blend, "x") == name ||
                        text_of(blend, "y") == name;
            if (entry.is_array())
                for (const Json& c : entry) used = used || reads(member(c, "when"));
            if (used) out.push_back(where + "state " + prefix + state);
        }
    });
}

Json remove_param(Engine::Impl& I, const Json& args) {
    Target t = load_target(I, args, "animator.remove_param");
    need_file(t, "animator.remove_param");
    check_revision(t, args, "animator.remove_param");
    const std::string name = required_name(args, "name", "a parameter");
    Json doc = t.doc;
    if (!member(doc, "params").contains(name))
        refuse(std::format("there is no parameter '{}' to remove{}.", name,
                           t.file && t.file->params.contains(name) ? " in the Animator's own `params`: it is the graph "
                                                                     "file's (use `graph`)"
                                                                   : ""),
               did_you_mean(name, keys_of(member(doc, "params"))), "not_found");
    // An Animator that only overrides a parameter of its file loses the override, not the parameter.
    if (!(t.file && t.file->params.contains(name))) {
        std::vector<std::string> uses;
        Json whole = doc;
        if (t.file) {  // what the file's states and transitions read counts too
            Json fileCopy = t.fileDoc;
            param_uses(fileCopy, "graph file: ", name, uses);
        }
        param_uses(whole, "", name, uses);
        Json& layers = whole["layers"];
        if (layers.is_array())
            for (Json& l : layers) {
                const std::string at = "layer " + text_of(l, "name") + ": ";
                param_uses(l, at, name, uses);
                if (text_of(l, "weight") == name) uses.push_back(at + "weight");
                const Json& blend = member(l, "blend");
                if (text_of(blend, "x") == name || text_of(blend, "y") == name) uses.push_back(at + "blend");
            }
        if (!uses.empty()) {
            if (uses.size() > 8) uses.resize(8);
            refuse(std::format("parameter '{}' is still read by: {}.", name, join(uses, "; ")),
                   "Change or remove those first; nothing was written.");
        }
    }
    doc["params"].erase(name);
    if (!t.inlined() && doc["params"].empty()) doc.erase("params");
    return commit(I, t, doc, args, Json::object({{"name", name}}));
}

Json set_state(Engine::Impl& I, const Json& args) {
    Target t = load_target(I, args, "animator.set_state");
    need_file(t, "animator.set_state");
    check_revision(t, args, "animator.set_state");
    const std::string layer = str_arg(args, "layer");
    const std::string path = str_arg(args, "state");
    const std::vector<std::string> parts = segments(path);
    Json doc = t.doc;
    own_top_state(t, doc, layer, parts.front());
    Json& owner = owner_of(t, doc, layer);
    Json* parent = state_at(owner, parts, parts.size() - 1);
    if (!parent) no_state(t, doc, layer, path.substr(0, path.rfind('/')));
    if (!(*parent)["states"].is_object()) (*parent)["states"] = Json::object();
    Json& states = (*parent)["states"];
    const std::string& name = parts.back();
    const bool created = !states.contains(name);
    states[name] = merged_fields(created ? Json() : states[name],
                                 member(args, "fields").is_null() ? Json::object() : member(args, "fields"),
                                 flag_arg(args, "replace"));
    if (flag_arg(args, "first")) states = placed(states, name, 0);
    return commit(I, t, doc, args, Json::object({{"state", path}, {"created", created}}));
}

Json remove_state(Engine::Impl& I, const Json& args) {
    Target t = load_target(I, args, "animator.remove_state");
    need_file(t, "animator.remove_state");
    check_revision(t, args, "animator.remove_state");
    const std::string layer = str_arg(args, "layer");
    const std::string path = str_arg(args, "state");
    const std::vector<std::string> parts = segments(path);
    Json doc = t.doc;
    if (parts.size() > 1) own_top_state(t, doc, layer, parts.front());
    Json& owner = owner_of(t, doc, layer);
    Json* parent = state_at(owner, parts, parts.size() - 1);
    const std::string name = parts.back();
    if (!parent || !member(*parent, "states").contains(name)) {
        if (t.inlined() && layer.empty() && t.file && t.file->states.contains(parts.front()))
            refuse(std::format("state '{}' is in the graph file '{}', and inline fields cannot take it out.", path,
                               t.file->path),
                   std::format("Remove it from the file: animator.remove_state {{\"graph\": \"{}\", ...}}.",
                               t.file->path));
        no_state(t, doc, layer, path);
    }
    const std::string parentPrefix = path.substr(0, path.size() - name.size());
    const bool force = flag_arg(args, "force");
    std::vector<std::string> uses;
    int removed = 0;
    each_level(owner, "", [&](const std::string& prefix, Json& level) {
        if (within(prefix.empty() ? prefix : prefix.substr(0, prefix.size() - 1), path)) return;  // goes with it
        const auto transitions = level.find("transitions");
        if (transitions == level.end() || !transitions->is_array()) return;
        Json kept = Json::array();
        for (std::size_t i = 0; i < transitions->size(); ++i) {
            const Json& tr = (*transitions)[i];
            const std::string to = target_path(level, prefix, text_of(tr, "to"));
            const bool refers =
                (prefix == parentPrefix && (text_of(tr, "from") == name || text_of(tr, "onExit") == name)) ||
                (!to.empty() && within(to, path));
            if (refers) {
                uses.push_back(std::format("transition {} of \"{}\"", i, prefix));
                ++removed;
            } else {
                kept.push_back(tr);
            }
        }
        *transitions = std::move(kept);
    });
    if (parts.size() > 1 && drop_entry(*parent, name)) uses.push_back("the `entry` of its machine");
    if (within(text_of(owner, "state"), path)) {
        uses.push_back("`state`, the start state");
        if (layer.empty())
            owner["state"] = "";
        else
            owner.erase("state");
    }
    if (!uses.empty() && !force) {
        if (uses.size() > 8) uses.resize(8);
        refuse(std::format("state '{}' is still named by: {}.", path, join(uses, "; ")),
               "Pass `force: true` to remove those references with it; nothing was written.");
    }
    (*parent)["states"].erase(name);
    Json extra = Json::object({{"state", path}, {"removedTransitions", removed}});
    if (parts.size() > 1 && (*parent)["states"].empty()) {
        parent->erase("states");
        parent->erase("transitions");
        parent->erase("entry");
        parent->erase("history");
    } else if (parts.size() > 1) {
        // A machine needs a last choice without `when`: the first state left, when the removed one was it.
        Json& machine = *parent;
        const std::string first = (*parent)["states"].begin().key();
        const auto entry = machine.find("entry");
        if (entry == machine.end()) {
            machine["entry"] = first;
            extra["entry"] = first;
        } else if (entry->is_array() && !entry->empty() && entry->back().is_object() &&
                   entry->back().contains("when")) {
            entry->push_back(Json::object({{"to", first}}));
            extra["entry"] = first;
        }
    }
    // Positions of the editor view.
    if (!t.inlined() && doc.contains("editor") && doc["editor"].is_object() && doc["editor"].contains("layout")) {
        Json& layouts = doc["editor"]["layout"];
        if (layouts.is_object() && layouts.contains(layer) && layouts[layer].is_object())
            for (const std::string& node : keys_of(layouts[layer]))
                if (within(node, path)) layouts[layer].erase(node);
    }
    return commit(I, t, doc, args, std::move(extra));
}

Json rename_state(Engine::Impl& I, const Json& args) {
    Target t = load_target(I, args, "animator.rename_state");
    need_file(t, "animator.rename_state");
    check_revision(t, args, "animator.rename_state");
    const std::string layer = str_arg(args, "layer");
    const std::string path = str_arg(args, "state");
    const std::vector<std::string> parts = segments(path);
    const std::string oldName = parts.back();
    const std::string parentPrefix = path.substr(0, path.size() - oldName.size());
    std::string name = str_arg(args, "to");
    if (name.starts_with(parentPrefix) && !parentPrefix.empty()) name = name.substr(parentPrefix.size());
    if (name.empty() || name.size() > kMaxNameBytes || name.find('/') != std::string::npos || name == "*" ||
        name == "exit")
        refuse(std::format("`to` must be the new name of '{}', without \"/\" (and not \"exit\" or \"*\").", oldName),
               "A rename keeps the state in its machine.");
    const std::string newPath = parentPrefix + name;
    Json doc = t.doc;
    if (t.inlined() && layer.empty() && t.file && t.file->states.contains(parts.front())) {
        const bool own = member(doc, "states").contains(parts.front());
        if (parts.size() == 1 || !own)
            refuse(std::format("state '{}' is in the graph file '{}', which other Animators may share.", path,
                               t.file->path),
                   std::format("Rename it there: animator.rename_state {{\"graph\": \"{}\", ...}}.", t.file->path));
    }
    Json& owner = owner_of(t, doc, layer);
    Json* parent = state_at(owner, parts, parts.size() - 1);
    if (!parent || !member(*parent, "states").contains(oldName)) no_state(t, doc, layer, path);
    if (name != oldName && (*parent)["states"].contains(name))
        refuse(std::format("there is a state '{}' already.", newPath), "Pick another name.");

    // The references first, while every path is still the old one.
    auto renamed = [&](const std::string& p) { return within(p, path) ? newPath + p.substr(path.size()) : p; };
    int references = 0;
    each_level(owner, "", [&](const std::string& prefix, Json& level) {
        const auto transitions = level.find("transitions");
        if (transitions == level.end() || !transitions->is_array()) return;
        const std::string newPrefix = prefix.empty() ? prefix : renamed(prefix.substr(0, prefix.size() - 1)) + "/";
        for (Json& tr : *transitions) {
            if (!tr.is_object()) continue;
            for (const char* key : {"from", "onExit"})
                if (prefix == parentPrefix && text_of(tr, key) == oldName && name != oldName) {
                    tr[key] = name;
                    ++references;
                }
            const std::string to = text_of(tr, "to");
            const std::string target = target_path(level, prefix, to);
            if (target.empty() || !within(target, path)) continue;
            const std::string moved = renamed(target);
            const std::string written = to.starts_with('/') && !member(level, "states").contains(to) ? "/" + moved
                                        : moved.starts_with(newPrefix) ? moved.substr(newPrefix.size())
                                                                       : "/" + moved;
            if (written != to) {
                tr["to"] = written;
                ++references;
            }
        }
    });
    if (parts.size() > 1 && parent->contains("entry") && name != oldName) {
        Json& entry = (*parent)["entry"];
        if (entry.is_string() && entry.get<std::string>() == oldName) {
            entry = name;
            ++references;
        } else if (entry.is_array()) {
            for (Json& c : entry)
                if (text_of(c, "to") == oldName) {
                    c["to"] = name;
                    ++references;
                }
        }
    }
    if (const std::string start = text_of(owner, "state"); !start.empty() && within(start, path) && name != oldName) {
        owner["state"] = renamed(start);
        ++references;
    }
    {  // the key, in its place
        const Json& states = (*parent)["states"];
        Json out = Json::object();
        for (auto it = states.begin(); it != states.end(); ++it)
            out[it.key() == oldName ? name : it.key()] = it.value();
        (*parent)["states"] = std::move(out);
    }
    if (!t.inlined() && doc.contains("editor") && doc["editor"].is_object() && doc["editor"].contains("layout")) {
        Json& layouts = doc["editor"]["layout"];
        if (layouts.is_object() && layouts.contains(layer) && layouts[layer].is_object()) {
            Json out = Json::object();
            for (auto it = layouts[layer].begin(); it != layouts[layer].end(); ++it)
                out[renamed(it.key())] = it.value();
            layouts[layer] = std::move(out);
        }
    }
    Json result = commit(I, t, doc, args, Json::object({{"state", newPath}, {"references", references}}));
    // Who else says the old name: scripts and scenes are not rewritten.
    if (name != oldName) {
        const std::vector<std::string> files = project_files_quoting(path);
        if (!files.empty())
            result["mentions"] =
                Json::object({{"name", path}, {"files", files}, {"note", "A text search: they are not rewritten."}});
    }
    return result;
}

// The transitions list of the machine `machine` of the layer `layer` in `doc`, made when missing.
Json& transitions_of(const Target& t, Json& doc, const std::string& layer, const std::string& machine) {
    std::vector<std::string> parts;
    if (!machine.empty()) {
        parts = segments(machine);
        own_top_state(t, doc, layer, parts.front());
    }
    Json& owner = owner_of(t, doc, layer);
    Json* level = state_at(owner, parts, parts.size());
    if (!level || (!parts.empty() && !level->contains("states"))) no_state(t, doc, layer, machine);
    if (!(*level)["transitions"].is_array()) (*level)["transitions"] = Json::array();
    return (*level)["transitions"];
}

void need_revision(const Json& args, const char* command) {
    if (str_arg(args, "revision").empty())
        refuse(std::format("{}: a position needs `revision`.", command),
               "Order matters and the list may have changed: pass the `revision` animator.get returned.");
}

Json set_transition(Engine::Impl& I, const Json& args) {
    Target t = load_target(I, args, "animator.set_transition");
    need_file(t, "animator.set_transition");
    const bool at = args.contains("index");
    if (at) need_revision(args, "animator.set_transition");
    check_revision(t, args, "animator.set_transition");
    Json doc = t.doc;
    Json& list = transitions_of(t, doc, str_arg(args, "layer"), str_arg(args, "machine"));
    std::size_t index = list.size();
    if (at) {
        index = index_arg(args, "index", list.size(), "transition");
        list[index] = merged_fields(list[index], member(args, "fields"), flag_arg(args, "replace"));
    } else {
        list.push_back(merged_fields(Json(), member(args, "fields"), false));
    }
    return commit(I, t, doc, args, Json::object({{"index", index}}));
}

Json remove_transition(Engine::Impl& I, const Json& args) {
    Target t = load_target(I, args, "animator.remove_transition");
    need_file(t, "animator.remove_transition");
    need_revision(args, "animator.remove_transition");
    check_revision(t, args, "animator.remove_transition");
    Json doc = t.doc;
    Json& list = transitions_of(t, doc, str_arg(args, "layer"), str_arg(args, "machine"));
    const std::size_t index = index_arg(args, "index", list.size(), "transition");
    const Json removed = list[index];
    list.erase(index);
    return commit(I, t, doc, args, Json::object({{"index", index}, {"removed", removed}}));
}

Json move_transition(Engine::Impl& I, const Json& args) {
    Target t = load_target(I, args, "animator.move_transition");
    need_file(t, "animator.move_transition");
    need_revision(args, "animator.move_transition");
    check_revision(t, args, "animator.move_transition");
    Json doc = t.doc;
    Json& list = transitions_of(t, doc, str_arg(args, "layer"), str_arg(args, "machine"));
    const std::size_t from = index_arg(args, "index", list.size(), "transition");
    const std::size_t to = index_arg(args, "toIndex", list.size(), "transition");
    const Json moved = list[from];
    list.erase(from);
    list.insert(list.begin() + std::ptrdiff_t(to), moved);
    return commit(I, t, doc, args, Json::object({{"index", to}}));
}

std::size_t layer_position(const Json& list, const std::string& name) {
    for (std::size_t i = 0; i < list.size(); ++i)
        if (text_of(list[i], "name") == name) return i;
    return list.size();
}

Json set_layer(Engine::Impl& I, const Json& args) {
    Target t = load_target(I, args, "animator.set_layer");
    need_file(t, "animator.set_layer");
    check_revision(t, args, "animator.set_layer");
    const std::string name = required_name(args, "layer", "the layer");
    Json doc = t.doc;
    if (!doc["layers"].is_array()) doc["layers"] = Json::array();
    const bool created = !layer_in(doc, name) && !file_layer(t, name);
    if (created) doc["layers"].push_back(Json::object({{"name", name}}));
    Json& layer = owner_of(t, doc, name);
    const Json fields = member(args, "fields").is_null() ? Json::object() : member(args, "fields");
    Json changed = merged_fields(layer, fields, flag_arg(args, "replace"));
    std::string newName = text_of(changed, "name");
    if (newName.empty()) newName = name;
    if (newName.size() > kMaxNameBytes) refuse("the new name of the layer is too long.", "Use a short name.");
    if (newName != name && (layer_in(doc, newName) || file_layer(t, newName)))
        refuse(std::format("there is a layer '{}' already.", newName), "Pick another name.");
    if (newName != name && t.inlined() && file_layer(t, name))
        refuse(std::format("layer '{}' is in the graph file '{}'.", name, t.file->path),
               std::format("Rename it there: animator.set_layer {{\"graph\": \"{}\", ...}}.", t.file->path));
    Json ordered = Json::object({{"name", newName}});
    for (auto it = changed.begin(); it != changed.end(); ++it)
        if (it.key() != "name") ordered[it.key()] = it.value();
    layer = std::move(ordered);
    Json& list = doc["layers"];
    std::size_t index = layer_position(list, newName);
    if (args.contains("index")) {
        const std::size_t to = index_arg(args, "index", list.size(), "layer");
        const Json moved = list[index];
        list.erase(index);
        list.insert(list.begin() + std::ptrdiff_t(to), moved);
        index = to;
    }
    if (!t.inlined() && newName != name && doc.contains("editor") && doc["editor"].is_object() &&
        doc["editor"].contains("layout") && doc["editor"]["layout"].contains(name)) {
        Json& layouts = doc["editor"]["layout"];
        layouts[newName] = layouts[name];
        layouts.erase(name);
    }
    return commit(I, t, doc, args, Json::object({{"layer", newName}, {"index", index}, {"created", created}}));
}

// The Animator's own (or the file's) layer `name`, for removing and moving.
std::size_t own_layer(const Target& t, Json& doc, const std::string& name) {
    Json& list = doc["layers"];
    if (list.is_array())
        if (const std::size_t at = layer_position(list, name); at < list.size()) return at;
    if (file_layer(t, name) && t.inlined())
        refuse(std::format("layer '{}' is in the graph file '{}'.", name, t.file->path),
               std::format("Use `graph`: \"{}\".", t.file->path));
    refuse(std::format("there is no layer '{}'.", name), did_you_mean(name, layer_names(t, doc)), "not_found");
}

Json remove_layer(Engine::Impl& I, const Json& args) {
    Target t = load_target(I, args, "animator.remove_layer");
    need_file(t, "animator.remove_layer");
    check_revision(t, args, "animator.remove_layer");
    const std::string name = required_name(args, "layer", "the layer");
    Json doc = t.doc;
    const std::size_t at = own_layer(t, doc, name);
    doc["layers"].erase(at);
    if (!t.inlined()) {
        if (doc["layers"].empty()) doc.erase("layers");
        if (doc.contains("editor") && doc["editor"].is_object() && doc["editor"].contains("layout") &&
            doc["editor"]["layout"].is_object())
            doc["editor"]["layout"].erase(name);
    }
    return commit(I, t, doc, args, Json::object());
}

Json move_layer(Engine::Impl& I, const Json& args) {
    Target t = load_target(I, args, "animator.move_layer");
    need_file(t, "animator.move_layer");
    check_revision(t, args, "animator.move_layer");
    const std::string name = required_name(args, "layer", "the layer");
    Json doc = t.doc;
    const std::size_t from = own_layer(t, doc, name);
    Json& list = doc["layers"];
    const std::size_t to = index_arg(args, "toIndex", list.size(), "layer");
    const Json moved = list[from];
    list.erase(from);
    list.insert(list.begin() + std::ptrdiff_t(to), moved);
    return commit(I, t, doc, args, Json::object({{"index", to}}));
}

Target graph_only(Engine::Impl& I, const Json& args, const char* command) {
    if (args.contains("entity"))
        refuse(std::format("{}: only a graph file has that; an Animator's inline fields do not.", command),
               "Pass `graph`, or move the machine to a file with animator.extract.");
    return load_target(I, args, command);
}

Json set_mask(Engine::Impl& I, const Json& args) {
    Target t = graph_only(I, args, "animator.set_mask");
    check_revision(t, args, "animator.set_mask");
    const std::string name = required_name(args, "name", "a mask");
    if (!args.contains("mask")) refuse("`mask` is missing.", "Give the mask object, or null to remove it.");
    Json doc = t.doc;
    if (!doc["masks"].is_object()) doc["masks"] = Json::object();
    const Json& mask = args["mask"];
    if (mask.is_null()) {
        if (!doc["masks"].contains(name))
            refuse(std::format("there is no mask '{}'.", name), did_you_mean(name, keys_of(doc["masks"])), "not_found");
        const Json& layers = member(doc, "layers");
        std::vector<std::string> uses;
        if (layers.is_array())
            for (const Json& l : layers)
                if (text_of(l, "mask") == name) uses.push_back(text_of(l, "name"));
        if (!uses.empty())
            refuse(std::format("mask '{}' is used by the layers {}.", name, join(uses, ", ")),
                   "Give them another mask first; nothing was written.");
        doc["masks"].erase(name);
    } else {
        doc["masks"][name] = mask;
    }
    if (doc["masks"].empty()) doc.erase("masks");
    return commit(I, t, doc, args, Json::object({{"name", name}}));
}

Json set_layout(Engine::Impl& I, const Json& args) {
    Target t = graph_only(I, args, "animator.set_layout");
    check_revision(t, args, "animator.set_layout");
    const std::string layer = str_arg(args, "layer");
    Json doc = t.doc;
    if (!layer.empty()) owner_of(t, doc, layer);  // it must exist
    const Json& positions = member(args, "positions");
    if (!positions.is_object()) refuse("`positions` must be an object.", "E.g. {\"idle\": [0, 0], \"run\": [240, 0]}.");
    Json all = member(member(doc, "editor"), "layout");
    if (!all.is_object()) all = Json::object();
    Json nodes =
        flag_arg(args, "replace") || !all.contains(layer) || !all[layer].is_object() ? Json::object() : all[layer];
    if (positions.size() + nodes.size() > kMaxLayoutNodes)
        refuse(std::format("a layout holds at most {} nodes.", kMaxLayoutNodes), "Send the nodes there are.");
    for (auto it = positions.begin(); it != positions.end(); ++it) {
        if (it.key().empty() || it.key().size() > kMaxNameBytes * kAnimMaxDepth)
            refuse("a node name of `positions` is empty or too long.", "Nodes are named by state path.");
        if (it->is_null()) {
            nodes.erase(it.key());
            continue;
        }
        if (!it->is_array() || it->size() != 2 || !(*it)[0].is_number() || !(*it)[1].is_number())
            refuse(std::format("`positions.{}` must be [x, y] or null.", it.key()), "Two numbers.");
        Json xy = Json::array();
        for (int i = 0; i < 2; ++i) {
            const double v = (*it)[std::size_t(i)].get<double>();
            if (!std::isfinite(v)) refuse("a position is not a finite number.", "Two numbers.");
            xy.push_back(std::round(std::clamp(v, -1.0e7, 1.0e7) * 100.0) / 100.0);
        }
        nodes[it.key()] = std::move(xy);
    }
    if (nodes.empty())
        all.erase(layer);
    else
        all[layer] = std::move(nodes);
    if (!doc["editor"].is_object()) doc["editor"] = Json::object();
    if (all.empty())
        doc["editor"].erase("layout");
    else
        doc["editor"]["layout"] = std::move(all);
    if (doc["editor"].empty()) doc.erase("editor");
    return commit(I, t, doc, args, Json::object(), true);
}

Json get(Engine::Impl& I, const Json& args) {
    Target t = load_target(I, args, "animator.get");
    const std::string layer = str_arg(args, "layer");
    Json out = t.inlined() ? Json::object({{"entity", t.entity}}) : Json::object({{"graph", t.graph}});
    out["revision"] = t.revision(t.doc);
    const Json* shown = &t.doc;
    if (!layer.empty()) {
        out["layer"] = layer;
        shown = nullptr;
        const Json& list = member(t.doc, "layers");
        if (list.is_array())
            for (const Json& l : list)
                if (text_of(l, "name") == layer) shown = &l;
        if (t.inlined()) out["layerFrom"] = shown ? "animator" : "graph";
        if (!shown) shown = file_layer(t, layer);
        if (!shown)
            refuse(std::format("there is no layer '{}'.", layer), did_you_mean(layer, layer_names(t, t.doc)),
                   "not_found");
        out["settings"] = *shown;
        out["settings"].erase("states");
        out["settings"].erase("transitions");
    }
    auto object = [](const Json& v) { return v.is_object() ? v : Json::object(); };
    auto array = [](const Json& v) { return v.is_array() ? v : Json::array(); };
    out["params"] = object(member(t.doc, "params"));
    out["states"] = object(member(*shown, "states"));
    out["transitions"] = array(member(*shown, "transitions"));
    out["layers"] = array(member(t.doc, "layers"));
    if (!t.inlined()) {
        out["masks"] = object(member(t.doc, "masks"));
        out["markers"] = object(member(t.doc, "markers"));
        out["layout"] = object(member(member(member(t.doc, "editor"), "layout"), layer.c_str()));
    } else {
        out["graph"] = text_of(t.doc, "graph");
        out["state"] = text_of(t.doc, "state");
        out["kind"] = t.flat ? "clips" : "skeletal";
        out["clips"] = t.clips ? Json(*t.clips) : Json(nullptr);
        Json params, states, transitions;
        merge_anim_graph(t.file.get(), t.doc["params"], t.doc["states"], t.doc["transitions"], params, states,
                         transitions);
        Json layers = Json::array();
        if (!t.flat && t.file && t.file->layers.is_array()) layers = t.file->layers;
        if (t.doc["layers"].is_array())
            for (const Json& l : t.doc["layers"]) {
                const std::size_t at = layer_position(layers, text_of(l, "name"));
                if (at < layers.size())
                    layers[at] = l;
                else
                    layers.push_back(l);
            }
        out["merged"] = Json::object({{"params", params},
                                      {"states", states},
                                      {"transitions", transitions},
                                      {"layers", layers},
                                      {"masks", t.file ? object(t.file->masks) : Json::object()}});
    }
    out["statePaths"] = state_paths(t, t.doc, layer);
    std::size_t states = state_paths(t, t.doc, "").size();
    for (const std::string& name : layer_names(t, t.doc)) states += state_paths(t, t.doc, name).size();
    out["stateCount"] = states;
    out["issues"] = found_json(judge(t, t.doc), 100);
    return out;
}

// The file a create or extract writes: its path, and what was there.
struct NewFile {
    std::string path;
    std::optional<std::string> before;
};

NewFile new_file(const Json& args, bool overwriteAllowed, const char* command) {
    NewFile f;
    const std::string given = str_arg(args, "graph");
    if (given.empty()) refuse(std::format("{}: `graph` is missing.", command), "The .animgraph.json to write.");
    f.path = graph_path(given, command);
    if (!fs::exists(f.path)) return f;
    if (!overwriteAllowed)
        refuse(std::format("{}: '{}' already exists.", command, f.path),
               "Pass `overwrite: true` to replace it (the result's `undo` brings it back), or another name.");
    if (fs::file_size(f.path) > std::int64_t(kMaxGraphBytes))
        refuse(std::format("{}: '{}' is over the 8 MiB limit of a graph file.", command, f.path), "Pick another name.");
    auto bytes = fs::read_bytes(f.path);
    if (!bytes.ok()) refuse(f.path + ": " + bytes.error().message, "Check its permissions.", "failed");
    f.before = std::string(bytes->begin(), bytes->end());
    if (!parse_json(starts_with(*f.before, "\xEF\xBB\xBF") ? f.before->substr(3) : *f.before, f.path).ok())
        refuse(std::format("{}: '{}' exists and is not JSON, so it is not replaced.", command, f.path),
               "Pick another name.");
    return f;
}

Json create(Engine::Impl& I, const Json& args) {
    const NewFile f = new_file(args, flag_arg(args, "overwrite"), "animator.create");
    Json doc = Json::object({{"format", kAnimGraphFormat}});
    for (const char* key : {"params", "states", "transitions", "markers", "layers", "masks"})
        if (args.contains(key) && !args[key].is_null()) doc[key] = args[key];
    Target t;
    t.graph = f.path;
    Entity e{};
    std::string entity;
    const std::string asked = str_arg(args, "entity");
    if (!asked.empty()) {
        e = need_entity(I.world, args, "entity");
        entity = I.world.id_of(e);
        read_clips(I.world, e, t);
    }
    std::vector<Found> errors, warnings;
    for (const Found& found : judge(t, doc)) (found.warning ? warnings : errors).push_back(found);
    if (!errors.empty()) {
        std::string message =
            std::format("animator.create: the graph has {} error{}:", errors.size(), errors.size() == 1 ? "" : "s");
        for (std::size_t i = 0; i < errors.size() && i < 5; ++i)
            message +=
                std::format(" {}: {}.", errors[i].pointer.empty() ? "/" : errors[i].pointer, clause(errors[i].message));
        refuse(message, errors[0].hint + " Nothing was written.");
    }
    const std::string text = canonical_text(doc);
    const bool dryRun = flag_arg(args, "dryRun");
    Json out = Json::object({{"graph", f.path}, {"changed", !f.before || *f.before != text}});
    if (!entity.empty()) out["entity"] = entity;
    if (dryRun) out["dryRun"] = true;
    out["revision"] = t.revision(doc);
    if (!warnings.empty()) out["warnings"] = found_json(warnings, 20);
    if (dryRun) return out;
    put_file(f.path, text);
    clear_anim_graph_cache();
    Json entities = Json::array();
    if (!entity.empty()) {
        const bool had = I.world.get<Animator>(e) != nullptr;
        const std::string previous = had ? I.world.get<Animator>(e)->graph : std::string();
        try {
            set_component(I.world, Json::object({{"id", entity},
                                                 {"component", "Animator"},
                                                 {"fields", Json::object({{"graph", f.path}})}}));
        } catch (const CommandError&) {
            put_file(f.path, f.before);
            clear_anim_graph_cache();
            throw;
        }
        entities.push_back(had ? Json::object({{"entity", entity}, {"fields", Json::object({{"graph", previous}})}})
                               : Json::object({{"entity", entity}, {"remove", true}}));
    }
    out["undo"] = undo_call(Json::array({file_undo(f.path, f.before, text)}), std::move(entities));
    return out;
}

Json extract(Engine::Impl& I, const Json& args) {
    if (str_arg(args, "entity").empty())
        refuse("animator.extract: `entity` is missing.", "The entity whose inline machine goes to a file.");
    graph_path(str_arg(args, "graph"), "animator.extract");  // a bad path is said before the entity is read
    Json asEntity = args;
    asEntity.erase("graph");
    Target t = load_target(I, asEntity, "animator.extract");
    need_file(t, "animator.extract");
    check_revision(t, args, "animator.extract");
    const std::string current = text_of(t.doc, "graph");
    const NewFile f = new_file(
        args,
        flag_arg(args, "overwrite") ||
            (!current.empty() && resolve_caller_project_path(str_arg(args, "graph"), "animator.extract") == current),
        "animator.extract");
    Json doc = t.file ? t.fileDoc : Json::object({{"format", kAnimGraphFormat}});
    Json params, states, transitions;
    merge_anim_graph(t.file.get(), t.doc["params"], t.doc["states"], t.doc["transitions"], params, states, transitions);
    auto keep = [&](const char* key, const Json& v) {
        if (v.empty())
            doc.erase(key);
        else
            doc[key] = v;
    };
    keep("params", params);
    keep("states", states);
    keep("transitions", transitions);
    // A 2D Animator reads its layers from the component alone, so they stay there.
    const bool moveLayers = !t.flat && t.doc["layers"].is_array() && !t.doc["layers"].empty();
    if (moveLayers) {
        Json layers = member(doc, "layers").is_array() ? doc["layers"] : Json::array();
        for (const Json& l : t.doc["layers"]) {
            const std::size_t at = layer_position(layers, text_of(l, "name"));
            if (at < layers.size())
                layers[at] = l;
            else
                layers.push_back(l);
        }
        doc["layers"] = std::move(layers);
    }
    Target file;
    file.graph = f.path;
    file.clips = t.clips;
    file.flat = t.flat;
    const std::vector<Found> news = added(judge(t, t.doc), judge(file, doc));
    for (const Found& found : news)
        if (!found.warning)
            refuse(std::format("animator.extract: the file would have an error: {}: {}.", found.pointer,
                               clause(found.message)),
                   found.hint + " Nothing was written.");
    Json fields = Json::object(
        {{"graph", f.path}, {"params", Json::object()}, {"states", Json::object()}, {"transitions", Json::array()}});
    if (moveLayers) fields["layers"] = Json::array();
    const std::string text = canonical_text(doc);
    const bool dryRun = flag_arg(args, "dryRun");
    Json out = Json::object({{"entity", t.entity}, {"graph", f.path}, {"changed", true}});
    if (dryRun) out["dryRun"] = true;
    out["revision"] = file.revision(doc);
    if (dryRun) return out;
    Json previous = Json::object();
    for (auto it = fields.begin(); it != fields.end(); ++it) previous[it.key()] = member(t.doc, it.key().c_str());
    put_file(f.path, text);
    clear_anim_graph_cache();
    try {
        set_component(I.world, Json::object({{"id", t.entity}, {"component", "Animator"}, {"fields", fields}}));
    } catch (const CommandError&) {
        put_file(f.path, f.before);
        clear_anim_graph_cache();
        throw;
    }
    out["undo"] = undo_call(Json::array({file_undo(f.path, f.before, text)}),
                            Json::array({Json::object({{"entity", t.entity}, {"fields", std::move(previous)}})}));
    return out;
}

Json inline_graph(Engine::Impl& I, const Json& args) {
    if (str_arg(args, "entity").empty())
        refuse("animator.inline: `entity` is missing.", "The entity whose graph file moves into its Animator.");
    Target t = load_target(I, args, "animator.inline");
    need_file(t, "animator.inline");
    check_revision(t, args, "animator.inline");
    if (!t.file)
        refuse(std::format("animator.inline: the Animator of '{}' names no graph file.", t.entity),
               "Its machine is inline already.");
    const bool markers = t.file->markers.is_object() && !t.file->markers.empty();
    if (markers && !flag_arg(args, "dropMarkers"))
        refuse(std::format("animator.inline: '{}' has sync markers, which an Animator's fields cannot hold.",
                           t.file->path),
               "Pass `dropMarkers: true` to leave them behind, or keep the file.");
    Json doc = t.doc;
    Json params, states, transitions;
    merge_anim_graph(t.file.get(), doc["params"], doc["states"], doc["transitions"], params, states, transitions);
    doc["graph"] = "";
    doc["params"] = params;
    doc["states"] = states;
    doc["transitions"] = transitions;
    if (!t.flat && t.file->layers.is_array() && !t.file->layers.empty()) {
        Json layers = t.file->layers;
        if (doc["layers"].is_array())
            for (const Json& l : doc["layers"]) {
                const std::size_t at = layer_position(layers, text_of(l, "name"));
                if (at < layers.size())
                    layers[at] = l;
                else
                    layers.push_back(l);
            }
        for (Json& l : layers)  // a mask named in the file is written out
            if (const std::string mask = text_of(l, "mask"); !mask.empty() && t.file->masks.contains(mask))
                l["mask"] = t.file->masks[mask];
        doc["layers"] = std::move(layers);
    }
    // The file is gone from what the revision and the checks see.
    const std::shared_ptr<AnimGraphAsset> file = t.file;
    const Json fileDoc = t.fileDoc;
    Target alone = t;
    alone.file = nullptr;
    alone.fileDoc = Json();
    for (const Found& found : added(judge(t, t.doc), judge(alone, doc)))
        if (!found.warning)
            refuse(std::format("animator.inline: the fields would have an error: {}: {}.", found.pointer,
                               clause(found.message)),
                   found.hint + " Nothing was written.");
    const bool dryRun = flag_arg(args, "dryRun");
    Json out = Json::object({{"entity", t.entity}, {"changed", true}});
    if (dryRun) out["dryRun"] = true;
    out["revision"] = alone.revision(doc);
    if (markers) out["droppedMarkers"] = keys_of(file->markers);
    if (dryRun) return out;
    Json fields = Json::object(), previous = Json::object();
    for (const char* key : kFields)
        if (member(doc, key).dump() != member(t.doc, key).dump()) {
            fields[key] = member(doc, key);
            previous[key] = member(t.doc, key);
        }
    set_component(I.world, Json::object({{"id", t.entity}, {"component", "Animator"}, {"fields", fields}}));
    out["revision"] = alone.revision(animator_fields(I.world, t.e));
    out["undo"] =
        undo_call(Json::array(), Json::array({Json::object({{"entity", t.entity}, {"fields", std::move(previous)}})}));
    return out;
}

Json restore(Engine::Impl& I, const Json& args) {
    const Json& files = member(args, "files");
    const Json& entities = member(args, "entities");
    const std::size_t nf = files.is_array() ? files.size() : 0, ne = entities.is_array() ? entities.size() : 0;
    if (nf + ne == 0 || nf > kMaxRestore || ne > kMaxRestore)
        refuse(std::format("animator.restore takes 1 to {} files and entities.", kMaxRestore),
               "Pass the `undo.args` of an animator.* command.");
    struct File {
        std::string path;
        std::optional<std::string> before, after;
    };
    std::vector<File> writes;
    for (std::size_t i = 0; i < nf; ++i) {
        const Json& f = files[i];
        const std::string at = "files[" + std::to_string(i) + "]: ";
        if (text_of(f, "path").empty() || !f.contains("text"))
            refuse(at + "a file is {path, text}.", "text null deletes it.");
        File w;
        w.path = graph_path(text_of(f, "path"), "animator.restore");
        for (const File& other : writes)
            if (other.path == w.path) refuse(at + "'" + w.path + "' is listed twice.", "Give each file once.");
        if (fs::exists(w.path)) {
            if (fs::file_size(w.path) > std::int64_t(kMaxGraphBytes))
                refuse(at + "'" + w.path + "' is over the 8 MiB limit.", "It is not replaced.");
            auto bytes = fs::read_bytes(w.path);
            if (!bytes.ok()) refuse(w.path + ": " + bytes.error().message, "Check its permissions.", "failed");
            w.before = std::string(bytes->begin(), bytes->end());
        }
        if (f.contains("now")) {
            const Json now = w.before ? Json(sha256_hex(*w.before)) : Json(nullptr);
            if (f["now"] != now)
                refuse(at + "'" + w.path + "' was changed after the edit this takes back.",
                       "Take the later edits back first, last one first, or leave `now` out to put the old file over "
                       "them; nothing was written.",
                       "conflict");
        }
        if (f["text"].is_string()) {
            w.after = f["text"].get<std::string>();
            if (w.after->size() > kMaxGraphBytes) refuse(at + "`text` is over the 8 MiB limit.", "Split the graph.");
            if (!parse_json(starts_with(*w.after, "\xEF\xBB\xBF") ? w.after->substr(3) : *w.after, w.path).ok())
                refuse(at + "`text` of '" + w.path + "' is not JSON.", "Pass the whole previous file.");
        } else if (!f["text"].is_null()) {
            refuse(at + "`text` must be a string or null.", "Pass the whole file text.");
        } else if (!w.before) {
            refuse(at + "'" + w.path + "' does not exist, so there is nothing to delete.", "Nothing to undo here.");
        }
        writes.push_back(std::move(w));
    }
    struct Edit {
        Entity e{};
        std::string id;
        Json fields;  // null: remove the Animator
    };
    std::vector<Edit> edits;
    for (std::size_t i = 0; i < ne; ++i) {
        const Json& v = entities[i];
        const std::string at = "entities[" + std::to_string(i) + "]: ";
        const bool remove = flag_arg(v, "remove");
        if (text_of(v, "entity").empty() || (!remove && !member(v, "fields").is_object()))
            refuse(at + "an entity is {entity, fields} or {entity, remove: true}.", "As `undo.args` has it.");
        Edit edit;
        edit.e = need_entity(I.world, v, "entity");
        edit.id = I.world.id_of(edit.e);
        if (!remove) edit.fields = v["fields"];
        edits.push_back(std::move(edit));
    }
    const TypeInfo& type = *TypeRegistry::global().of<Animator>();
    std::size_t written = 0;
    Json redoEntities = Json::array();
    auto put_back = [&] {
        for (std::size_t i = redoEntities.size(); i-- > 0;) {
            const Json& was = redoEntities[i];
            if (flag_arg(was, "remove"))
                I.world.remove(I.world.find(was["entity"].get<std::string>()), type);
            else
                set_component(
                    I.world,
                    Json::object({{"id", was["entity"]}, {"component", "Animator"}, {"fields", was["fields"]}}));
        }
    };
    try {
        for (; written < writes.size(); ++written) put_file(writes[written].path, writes[written].after);
        for (const Edit& edit : edits) {
            const bool had = I.world.get<Animator>(edit.e) != nullptr;
            const Json previous = had ? component_to_json(I.world, edit.e, type, true) : Json();
            if (edit.fields.is_null()) {
                if (had) I.world.remove(edit.e, type);
                if (had) redoEntities.push_back(Json::object({{"entity", edit.id}, {"fields", previous}}));
                continue;
            }
            set_component(I.world, Json::object({{"id", edit.id}, {"component", "Animator"}, {"fields", edit.fields}}));
            if (!had) {
                redoEntities.push_back(Json::object({{"entity", edit.id}, {"remove", true}}));
                continue;
            }
            Json back = Json::object();
            for (const std::string& key : keys_of(edit.fields))
                if (previous.contains(key)) back[key] = previous[key];
            redoEntities.push_back(Json::object({{"entity", edit.id}, {"fields", back}}));
        }
    } catch (const CommandError&) {
        for (std::size_t i = 0; i < written; ++i) {
            try {
                put_file(writes[i].path, writes[i].before);
            } catch (const CommandError&) {
            }
        }
        clear_anim_graph_cache();
        try {
            put_back();
        } catch (const CommandError&) {
        }
        throw;
    }
    clear_anim_graph_cache();
    Json redoFiles = Json::array();
    for (const File& w : writes) redoFiles.push_back(file_undo(w.path, w.before, w.after));
    Json out = Json::object({{"files", writes.size()}, {"entities", edits.size()}});
    if (!redoFiles.empty() || !redoEntities.empty())
        out["undo"] = undo_call(std::move(redoFiles), std::move(redoEntities));
    return out;
}

// --------------------------------------------------------------------------------------------------------- schemas --

Json properties_of(const char* text) {
    auto json = parse_json(text, "command schema");
    FA_ASSERT(json.ok(), "invalid built-in command schema");
    return json.value();
}

// The arguments every edit shares, with those of the command.
Json edit_schema(const char* extra, std::vector<std::string> required, bool entity = true, bool layer = true,
                 bool revision = true) {
    Json props = Json::object();
    props["graph"] = Json::object(
        {{"type", "string"}, {"x-fa-path", "write"}, {"description", "The .animgraph.json to edit (or `entity`)."}});
    if (entity)
        props["entity"] = Json::object(
            {{"type", "string"},
             {"description", "Id or name of the entity whose Animator's own fields are edited (or `graph`)."}});
    if (layer)
        props["layer"] =
            Json::object({{"type", "string"}, {"description", "A layer's name; empty: the base machine."}});
    const Json own = properties_of(extra);
    for (auto it = own.begin(); it != own.end(); ++it) props[it.key()] = it.value();
    if (revision)
        props["revision"] =
            Json::object({{"type", "string"},
                          {"description", "Refused if the graph changed since this `revision` of animator.get."}});
    props["dryRun"] = Json::object({{"type", "boolean"}, {"description", "Check and answer, write nothing."}});
    Json schema = Json::object({{"type", "object"}, {"additionalProperties", false}, {"properties", props}});
    if (!required.empty()) schema["required"] = required;
    return schema;
}

}  // namespace

Json animator_graph_get(Engine::Impl& I, const Json& args) { return get(I, args); }

void register_animator_authoring_commands(Engine& /*engine*/, Engine::Impl& I) {
    using Handler = Json (*)(Engine::Impl&, const Json&);
    auto add = [&I](const char* name, const char* summary, const char* description, Json schema, Handler handler) {
        I.commands.add({name, summary, description, std::move(schema), false, "scene"},
                       [&I, handler](const Json& a) { return handler(I, a); });
        declare_command_capabilities(I.commands, {{name, capability_sets::writes_project()}});
    };

    add("animator.create", "Write a new animation graph file, and give it to an entity's Animator.",
        "Writes the .animgraph.json `graph` with the sections given (docs/animation/ANIMATION_GRAPH.md), after the "
        "checks of `validate`. With `entity`, its Animator (added if missing) gets `graph`, and the clips its states "
        "name are checked. Result: {graph, entity?, changed, revision, warnings?, undo}. `undo` is an "
        "animator.restore call. Example: animator.create {\"graph\": \"anim/hero.animgraph.json\", \"entity\": "
        "\"hero\", \"params\": {\"speed\": 0}, \"states\": {\"idle\": {\"clip\": \"idle\"}}}",
        edit_schema(R"({
            "params":{"type":"object","description":"Parameters and their defaults."},
            "states":{"type":"object","description":"States by name; the first is the start state."},
            "transitions":{"type":"array","items":{"type":"object"},"description":"Transitions, tried in order."},
            "layers":{"type":"array","items":{"type":"object"},"description":"Layers of a glTF Animator."},
            "masks":{"type":"object","description":"Named bone masks."},
            "markers":{"type":"object","description":"Sync markers by clip."},
            "overwrite":{"type":"boolean","description":"Replace an existing file."}})",
                    {"graph"}, true, false, false),
        create);

    I.commands.add(
        {"animator.get", "Read an animation graph or an Animator's machine: its parts, revision and problems.",
         "Result for `graph`: {graph, revision, params, states, transitions, layers, masks, markers, layout, "
         "statePaths, stateCount (of every layer), issues: [{severity, pointer, message, hint}]}. For `entity`: "
         "{entity, revision, graph (its "
         "file, or \"\"), kind: skeletal|clips, state, clips, params, states, transitions, layers (its own fields), "
         "merged: {params, states, transitions, layers, masks} (what runs), statePaths, stateCount, issues}. With "
         "`layer`, "
         "`states` and `transitions` are that layer's and `settings` its other keys. The position of a transition in "
         "`transitions` is the `index` of animator.set_transition; pass `revision` with it. Example: animator.get "
         "{\"graph\": \"anim/hero.animgraph.json\"}",
         [] {
             Json s = edit_schema("{}", {}, true, true, false);
             s["properties"]["graph"]["x-fa-path"] = "read";
             s["properties"].erase("dryRun");
             return s;
         }(),
         true, "scene"},
        [&I](const Json& a) { return get(I, a); });
    declare_command_capabilities(I.commands, {{"animator.get", capability_sets::reads()}});

    add("animator.set_param", "Declare or change a parameter of a graph.",
        "Sets the default of the parameter `name` (a number or a boolean; its type follows). Result: {graph|entity, "
        "name, changed, revision, warnings?, undo}. Example: animator.set_param {\"graph\": "
        "\"anim/hero.animgraph.json\", \"name\": \"speed\", \"value\": 0}",
        edit_schema(R"({"name":{"type":"string","description":"The parameter."},
            "value":{"type":["number","boolean"],"description":"Its default."}})",
                    {"name", "value"}, true, false),
        set_param);

    add("animator.remove_param", "Remove a parameter nothing reads.",
        "Refused, with the list, while a condition, a speed, a blend space or a layer weight reads it. Result: "
        "{graph|entity, name, changed, revision, undo}.",
        edit_schema(R"({"name":{"type":"string","description":"The parameter."}})", {"name"}, true, false),
        remove_param);

    add("animator.set_state", "Add or change a state (by path), also one inside a sub-machine.",
        "`fields` are the keys of the state (clip, loop, speed, onEnter, onExit, blend, states, transitions, entry, "
        "history): each replaces that key, null removes it; `replace` makes `fields` the whole state. The parent "
        "states of a path must exist; a state with `states` is a machine. `first` makes it the first of its machine "
        "(the start state). Result: {graph|entity, layer?, state, created, changed, revision, warnings?, undo}. "
        "Example: animator.set_state {\"graph\": \"anim/hero.animgraph.json\", \"state\": \"locomotion/run\", "
        "\"fields\": {\"clip\": \"run\"}}",
        edit_schema(R"({"state":{"type":"string","description":"State path, e.g. \"attack\" or \"locomotion/run\"."},
            "fields":{"type":"object","description":"Keys of the state; null removes one."},
            "replace":{"type":"boolean","description":"`fields` is the whole state."},
            "first":{"type":"boolean","description":"Move it first in its machine."}})",
                    {"state"}),
        set_state);

    add("animator.remove_state", "Remove a state (by path).",
        "Refused, with the list, while a transition, an `entry` or the start state names it; `force` removes those "
        "references too. Result: {graph|entity, layer?, state, removedTransitions, changed, revision, undo}.",
        edit_schema(R"({"state":{"type":"string","description":"State path."},
            "force":{"type":"boolean","description":"Remove what names it too."}})",
                    {"state"}),
        remove_state);

    add("animator.rename_state", "Rename a state and every reference to it in the graph.",
        "Renames the state at `state` to the name `to` (same machine): from, to and onExit of the transitions of every "
        "level, `entry`, the start state and the editor's positions follow. Scripts and scenes that name it are not "
        "rewritten: `mentions` lists the files a text search finds. Result: {graph|entity, layer?, state (the new "
        "path), references, changed, revision, mentions?, undo}.",
        edit_schema(R"({"state":{"type":"string","description":"State path."},
            "to":{"type":"string","description":"The new name."}})",
                    {"state", "to"}),
        rename_state);

    add("animator.set_transition", "Add a transition, or change the one at a position.",
        "Without `index` appends a transition made of `fields` (from, to, when, onFinish, fade, sync, exitTime, curve, "
        "offset, interrupt, onExit). With `index` (and `revision`) each field replaces that key of it, null removes "
        "it; `replace` makes `fields` the whole transition. `machine` is the path of a sub-machine whose transitions "
        "are meant. Order matters: the first that holds is taken. Result: {graph|entity, layer?, index, changed, "
        "revision, warnings?, undo}. Example: animator.set_transition {\"graph\": \"anim/hero.animgraph.json\", "
        "\"fields\": {\"from\": \"idle\", \"to\": \"walk\", \"when\": \"speed > 0.1\", \"fade\": 0.2}}",
        edit_schema(R"({"fields":{"type":"object","description":"Keys of the transition."},
            "machine":{"type":"string","description":"Path of the sub-machine; empty: the top level."},
            "index":{"type":"integer","minimum":0,"description":"Position of the transition to change."},
            "replace":{"type":"boolean","description":"`fields` is the whole transition."}})",
                    {"fields"}),
        set_transition);

    add("animator.remove_transition", "Remove the transition at a position.",
        "`index` is its position in the `transitions` of animator.get and `revision` the one it returned: refused if "
        "the graph changed since. Result: {graph|entity, layer?, index, removed, changed, revision, undo}.",
        edit_schema(R"({"machine":{"type":"string","description":"Path of the sub-machine; empty: the top level."},
            "index":{"type":"integer","minimum":0,"description":"Its position."}})",
                    {"index", "revision"}),
        remove_transition);

    add("animator.move_transition", "Move a transition to another position (the order they are tried in).",
        "Moves the transition at `index` to `toIndex`; `revision` as in animator.remove_transition. Result: "
        "{graph|entity, layer?, index (the new one), changed, revision, undo}.",
        edit_schema(R"({"machine":{"type":"string","description":"Path of the sub-machine; empty: the top level."},
            "index":{"type":"integer","minimum":0,"description":"Its position."},
            "toIndex":{"type":"integer","minimum":0,"description":"Where it goes."}})",
                    {"index", "toIndex", "revision"}),
        move_transition);

    add("animator.set_layer", "Add or change a layer.",
        "`fields` are the keys of the layer (name to rename it, clip|blend|states+transitions, state, mask, weight, "
        "mode: override|additive, space: local|model, speed, loop, sync, root): each replaces that key, null removes "
        "it. A new layer needs something to play. `index` puts it at that position (later layers cover earlier ones). "
        "Result: {graph|entity, layer, index, created, changed, revision, warnings?, undo}. Example: "
        "animator.set_layer "
        "{\"graph\": \"anim/hero.animgraph.json\", \"layer\": \"upper\", \"fields\": {\"clip\": \"aim\", \"mask\": "
        "\"upperBody\"}}",
        edit_schema(R"({"fields":{"type":"object","description":"Keys of the layer."},
            "replace":{"type":"boolean","description":"`fields` is the whole layer."},
            "index":{"type":"integer","minimum":0,"description":"Position among the layers."}})",
                    {"layer"}),
        set_layer);

    add("animator.remove_layer", "Remove a layer.", "Result: {graph|entity, layer, changed, revision, undo}.",
        edit_schema("{}", {"layer"}), remove_layer);

    add("animator.move_layer", "Change the order of the layers.",
        "Moves the layer to position `toIndex`. Result: {graph|entity, layer, index, changed, revision, undo}.",
        edit_schema(R"({"toIndex":{"type":"integer","minimum":0,"description":"Its new position."}})",
                    {"layer", "toIndex"}),
        move_layer);

    add("animator.set_mask", "Add, change or remove a named bone mask of a graph file.",
        "`mask` is {bones, without, children, feather, weights, morphs} or a list of bone names; null removes it "
        "(refused while a layer uses it). Result: {graph, name, changed, revision, undo}. Example: animator.set_mask "
        "{\"graph\": \"anim/hero.animgraph.json\", \"name\": \"upperBody\", \"mask\": {\"bones\": [\"spine\"]}}",
        edit_schema(R"({"name":{"type":"string","description":"The mask."},
            "mask":{"type":["object","array","null"],"description":"The mask, or null."}})",
                    {"graph", "name", "mask"}, false, false),
        set_mask);

    add("animator.set_layout", "Positions of the nodes of a graph's diagram (the runtime ignores them).",
        "Keeps [x, y] per node under `editor` in the graph file; a node is a state path (also \"*\", \"entry\", "
        "\"exit\", with the machine's path before them). null removes one, `replace` drops the others. Exports leave "
        "them out. The `revision` does not change. Result: {graph, layer?, changed, revision, undo}.",
        edit_schema(R"({"positions":{"type":"object","description":"{node: [x, y] | null}"},
            "replace":{"type":"boolean","description":"Forget the nodes not given."}})",
                    {"graph", "positions"}, false, true),
        set_layout);

    add("animator.extract", "Move an Animator's inline machine to a graph file.",
        "Writes the .animgraph.json `graph` with the Animator's machine (its file, if it has one, with its own fields "
        "on top), points Animator.graph at it and empties the inline fields (a 2D Animator keeps its layers). Result: "
        "{entity, graph, changed, revision (of the file), undo}.",
        edit_schema(R"({"overwrite":{"type":"boolean","description":"Replace an existing file."}})",
                    {"entity", "graph"}, true, false),
        extract);

    add(
        "animator.inline", "Move the graph file of an Animator into its own fields.",
        "Writes the file's machine, with the Animator's fields on top, into the Animator and clears `graph` (the file "
        "stays). Named masks are written out in each layer. Sync markers cannot be inline: refused unless "
        "`dropMarkers`. Result: {entity, changed, revision, droppedMarkers?, undo}.",
        [] {
            Json s = edit_schema(R"({"dropMarkers":{"type":"boolean","description":"Leave the sync markers behind."}})",
                                 {"entity"}, true, false);
            s["properties"].erase("graph");
            return s;
        }(),
        inline_graph);

    add("animator.restore", "Undo or redo an animator.* edit: put graph files and Animator fields back.",
        "Takes the `undo.args` of an animator.* command: `files` [{path, text, now}] writes each .animgraph.json whole "
        "(text null deletes it; with `now`, the SHA-256 of the text the edit left there or null for no file, a file "
        "changed since is a `conflict`), `entities` [{entity, fields}] sets those Animator fields, or [{entity, "
        "remove: true}] "
        "removes the component. All or nothing. Result: {files, entities, undo (the redo)}.",
        properties_of(R"({"type":"object","additionalProperties":false,"properties":{
            "files":{"type":"array","items":{"type":"object"},"description":"[{path, text|null, now?}], up to 16."},
            "entities":{"type":"array","items":{"type":"object"},"description":"[{entity, fields} or {entity, remove}], up to 16."}}})"),
        restore);
}

}  // namespace fa
