// What anim.check says of an animation graph: the findings of `validate`, and those that need the project (who sets a
// parameter) or the character (its skeleton, its clips' speeds and markers). Each comes with a command to fix it.
#include <algorithm>
#include <cmath>
#include <format>
#include <set>

#include "anim_view_internal.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/anim_blend.h"
#include "fa/scene/anim_layers.h"

namespace fa {

namespace {

using anim_internal::is_anim3d_file;

constexpr std::int64_t kMaxSearchedBytes = 2 * 1024 * 1024;
constexpr std::size_t kMaxSearchedFiles = 4000, kMaxMentions = 10;
constexpr double kBlendGapDegrees = 136.0, kSpeedSlack = 0.25, kSpeedFloor = 0.3;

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

bool quoted_in_script(const std::string& text, const std::string& word) {
    for (const char quote : {'"', '\'', '`'})
        if (text.find(quote + word + quote) != std::string::npos) return true;
    return false;
}

// `word` as a string value, or as a key of a `values` object (Animator.values).
bool written_in_json(const Json& json, const std::string& word, bool inValues, int depth) {
    if (depth > 64) return false;
    if (json.is_string()) {
        const std::string& s = json.get_ref<const std::string&>();
        return s == word || ends_with(s, "values." + word);
    }
    if (json.is_array())
        return std::any_of(json.begin(), json.end(),
                           [&](const Json& v) { return written_in_json(v, word, false, depth + 1); });
    if (json.is_object())
        for (auto it = json.begin(); it != json.end(); ++it)
            if ((inValues && it.key() == word) || written_in_json(*it, word, it.key() == "values", depth + 1))
                return true;
    return false;
}

struct Fix {
    std::string command;
    Json args = Json::object();
};

Json finding(const char* kind, const char* severity, const std::string& part, std::string message, std::string hint,
             const Fix& fix = {}) {
    Json j = Json::object({{"kind", kind}, {"severity", severity}, {"clip", ""}});
    if (!part.empty()) j["part"] = part;
    j["message"] = std::move(message);
    j["hint"] = std::move(hint);
    if (!fix.command.empty()) j["fix"] = Json::object({{"command", fix.command}, {"args", fix.args}});
    return j;
}

// One state (or layer) that plays something, with how to address it in a command.
struct Node {
    std::string layer;  // "" = the base machine
    std::string path;   // state path ("" = the layer's own clip or blend)
    const Json* def = nullptr;
};

void collect_states(const Json& states, const std::string& layer, const std::string& prefix, std::vector<Node>& out,
                    int depth = 0) {
    if (!states.is_object() || depth >= kAnimMaxDepth) return;
    for (auto it = states.begin(); it != states.end(); ++it) {
        if (!it->is_object()) continue;
        out.push_back({layer, prefix + it.key(), &*it});
        collect_states(member(*it, "states"), layer, prefix + it.key() + "/", out, depth + 1);
    }
}

struct Graph {
    Json got;                                  // animator.get
    Json params, states, transitions, layers;  // what runs
    Json masks, markers;
    Json target = Json::object();  // {graph} or {entity}
    std::string file;              // the graph file ("" = none, or it does not exist)
    std::vector<Node> nodes;

    // The target of the command that changes `name` of `section`: the graph file, unless the Animator's own fields
    // (or the file alone, when that is what is checked) are what define it.
    Json owner(const char* section, const std::string& name) const {
        if (!target.contains("entity") || file.empty()) return target;
        const Json& own = member(got, section);
        if (own.is_object() && own.contains(name)) return target;
        if (own.is_array())
            for (const Json& layer : own)
                if (text_of(layer, "name") == name) return target;
        return Json::object({{"graph", file}});
    }

    std::string where(const Node& n) const {
        return n.layer.empty() ? n.path : "layer " + n.layer + (n.path.empty() ? "" : ": " + n.path);
    }
    // The command that gives `n` another blend.
    Fix set_blend(const Node& n, Json blend) const {
        Json args = n.layer.empty() ? owner("states", n.path.substr(0, n.path.find('/'))) : owner("layers", n.layer);
        if (!n.layer.empty()) args["layer"] = n.layer;
        const Json fields = Json::object({{"blend", std::move(blend)}});
        if (n.path.empty()) {
            args["fields"] = fields;
            return {"animator.set_layer", std::move(args)};
        }
        args["state"] = n.path;
        args["fields"] = fields;
        return {"animator.set_state", std::move(args)};
    }
};

// The character a graph is checked against (entity only).
struct Character {
    Entity e = kNullEntity;
    const Animator* animator = nullptr;
    std::shared_ptr<const SkeletonAsset> skeleton;
    std::string model;  // the file the skeleton is from
    bool flat = false;

    // The 3D clip file behind the clip name `name` ("" = a clip of the model, or a 2D one).
    std::string file_of(const std::string& name) const {
        if (!animator) return {};
        const std::string file = text_of(animator->clips, name.c_str());
        return !file.empty() && is_anim3d_file(file) ? file : std::string();
    }
};

std::vector<std::string> clips_of(const Json& def) {
    std::vector<std::string> out;
    auto add = [&](const std::string& name) {
        if (!name.empty() && std::find(out.begin(), out.end(), name) == out.end()) out.push_back(name);
    };
    add(text_of(def, "clip"));
    const Json& points = member(member(def, "blend"), "points");
    if (points.is_array())
        for (const Json& p : points) add(text_of(p, "clip"));
    return out;
}

// ------------------------------------------------------------------------------------------------------ parameters --

void check_params(Engine::Impl& I, const Graph& g, const Character& c, Json& out) {
    std::set<std::string> read;
    auto when = [&](const Json& v) {
        if (!v.is_string()) return;
        for (const AnimCondition::Node& n : compile_anim_condition(v.get<std::string>())->nodes)
            for (const auto* operand : {&n.lhs, &n.rhs})
                if (!operand->constant && !operand->text.empty()) read.insert(operand->text);
    };
    auto level = [&](const Json& transitions) {
        if (transitions.is_array())
            for (const Json& t : transitions) when(member(t, "when"));
    };
    level(g.transitions);
    for (const Node& n : g.nodes) {
        const Json& d = *n.def;
        level(member(d, "transitions"));
        const Json& entry = member(d, "entry");
        if (entry.is_array())
            for (const Json& e : entry) when(member(e, "when"));
        for (const std::string& name : {text_of(d, "speed"), text_of(member(d, "speed"), "param"),
                                        text_of(member(d, "blend"), "x"), text_of(member(d, "blend"), "y")})
            if (!name.empty()) read.insert(name);
    }
    if (g.layers.is_array())
        for (const Json& l : g.layers) {
            level(member(l, "transitions"));
            if (const std::string w = text_of(l, "weight"); !w.empty()) read.insert(w);
        }
    if (!g.params.is_object()) return;
    for (auto it = g.params.begin(); it != g.params.end(); ++it) {
        const std::string name = it.key();
        if (c.animator && c.animator->values.is_object() && c.animator->values.contains(name)) continue;
        if (!project_files_quoting(name).empty()) continue;
        // Entities of the open scene that set it, saved or not.
        bool set = false;
        for (const Entity e : I.world.entities())
            if (const Animator* a = I.world.get<Animator>(e); a && a->values.is_object() && a->values.contains(name))
                set = true;
        if (set) continue;
        Json args = g.owner("params", name);
        args["name"] = name;
        const bool used = read.contains(name);
        out.push_back(finding(
            "param_never_set", "warning", name,
            std::format("Nothing sets the parameter '{}', which stays at {}: no script, scene, prefab or timeline file "
                        "writes its name (a text search, so a name built at run time is not found).",
                        name, it->dump()),
            used ? std::format("Set it from a script: self.entity.animator.set(\"{}\", value).", name)
                 : "Nothing reads it either: remove it.",
            used ? Fix{} : Fix{"animator.remove_param", std::move(args)}));
    }
}

// ----------------------------------------------------------------------------------------------------- the clips -----

void check_foreign_clips(const Graph& g, const Character& c, Json& out) {
    if (!c.skeleton) return;
    std::set<std::string> bones;
    for (const SkelNode& n : c.skeleton->nodes) bones.insert(n.name);
    std::set<std::string> seen;
    for (const Node& n : g.nodes)
        for (const std::string& name : clips_of(*n.def)) {
            const std::string file = c.file_of(name);
            if (file.empty() || !seen.insert(name).second) continue;
            auto clip = load_anim3d(file);
            if (!clip.ok()) continue;  // validate and the clip's own check say it
            std::set<std::string> named, missing;
            for (const Anim3DTrack& t : (*clip)->tracks) {
                if (!t.target.empty()) continue;
                named.insert(t.bone);
                if (!bones.contains(t.bone)) missing.insert(t.bone);
            }
            if (missing.empty() || missing.size() * 2 < named.size()) continue;
            const std::string stem = file.substr(0, file.size() - std::string(".anim.json").size());
            const std::string model = c.model.substr(c.model.find_last_of('/') + 1);
            Json f = finding(
                "foreign_clip", missing.size() == named.size() ? "error" : "warning", g.where(n),
                std::format("The clip '{}' is of another skeleton: {} of its {} bones are not in '{}' (e.g. '{}').",
                            name, missing.size(), named.size(), c.model, *missing.begin()),
                "Retarget it to this rig and name the new file in Animator.clips.",
                Fix{"anim3d.retarget",
                    Json::object({{"path", file},
                                  {"to", c.model},
                                  {"out", stem + "_" + model.substr(0, model.find('.')) + ".anim.json"}})});
            f["clip"] = name;
            out.push_back(std::move(f));
        }
}

// -------------------------------------------------------------------------------------------------- blend spaces -----

bool speed_name(const std::string& name) {
    const std::string n = to_lower(name);
    return n.find("speed") != std::string::npos || n.find("vel") != std::string::npos || n == "vx" || n == "vy" ||
           n == "vz";
}

double r2(double v) { return std::round(v * 100.0) / 100.0; }

void check_hole(const Graph& g, const Node& n, const AnimBlendDef& def, Json& out) {
    bool velocity = def.directional;
    if (!velocity) {
        bool xn = false, xp = false, yn = false, yp = false;
        for (const AnimBlendPoint& p : def.points) {
            xn = xn || p.x < 0;
            xp = xp || p.x > 0;
            yn = yn || p.y < 0;
            yp = yp || p.y > 0;
        }
        velocity = (xn && xp) || (yn && yp);  // points around standing still
    }
    if (!velocity || def.grid) return;  // a grid's missing crossing is an error of validate
    std::vector<double> angles;
    double radius = 0;
    for (const AnimBlendPoint& p : def.points)
        if (const double r = std::hypot(double(p.x), double(p.y)); r > 1e-4) {
            angles.push_back(std::atan2(double(p.y), double(p.x)) * 180.0 / 3.14159265358979323846);
            radius += r;
        }
    if (angles.size() < 2) return;
    radius /= double(angles.size());
    std::sort(angles.begin(), angles.end());
    double gap = 0, from = 0;
    for (std::size_t i = 0; i < angles.size(); ++i) {
        const double next = i + 1 < angles.size() ? angles[i + 1] : angles[0] + 360.0;
        if (next - angles[i] > gap) {
            gap = next - angles[i];
            from = angles[i];
        }
    }
    if (gap < kBlendGapDegrees) return;
    const double mid = (from + gap / 2) * 3.14159265358979323846 / 180.0;
    const double x = r2(radius * std::cos(mid)), y = r2(radius * std::sin(mid));
    Json blend = member(*n.def, "blend");
    blend["points"].push_back(Json::object({{"clip", "<the clip for that direction>"}, {"at", Json::array({x, y})}}));
    out.push_back(finding(
        "blend_hole", "warning", g.where(n),
        std::format("The blend space has a hole: no point in {:.0f} degrees of directions, so moving towards [{:g}, "
                    "{:g}] blends clips that go elsewhere.",
                    gap, x, y),
        "Add a point there, with a clip that moves that way.", g.set_blend(n, std::move(blend))));
}

void check_speeds(const Graph& g, const Node& n, const AnimBlendDef& def, const Character& c, Json& out) {
    const bool both = def.twoD && (def.directional || (speed_name(def.x) && speed_name(def.y)));
    if (!both && !(!def.twoD && speed_name(def.x))) return;
    Json blend = member(*n.def, "blend");
    if (!member(blend, "points").is_array()) return;
    std::vector<std::string> wrong;
    for (Json& point : blend["points"]) {
        const std::string name = text_of(point, "clip");
        const std::string file = c.file_of(name);
        if (file.empty()) continue;
        auto clip = load_anim3d(file);
        if (!clip.ok()) continue;
        double real = (*clip)->groundSpeed;
        if (real <= 0.05) real = anim3d_root_motion(**clip).groundSpeed;
        if (real <= 0.05) continue;  // in place: nothing to compare with
        const Json& rate = member(point, "speed");
        if (rate.is_number()) real *= rate.get<double>();
        const Json& at = member(point, "at");
        double x = 0, y = 0;
        if (def.twoD) {
            if (!at.is_array() || at.size() != 2 || !at[0].is_number() || !at[1].is_number()) continue;
            x = at[0].get<double>();
            y = at[1].get<double>();
        } else {
            if (!at.is_number()) continue;
            x = at.get<double>();
        }
        const double placed = std::hypot(x, y);
        if (placed <= 1e-4 || std::fabs(placed - real) <= std::max(kSpeedSlack * real, kSpeedFloor)) continue;
        wrong.push_back(std::format("'{}' is at {:g} and travels {:g}", name, r2(placed), r2(real)));
        const double k = real / placed;
        if (def.twoD)
            point["at"] = Json::array({r2(x * k), r2(y * k)});
        else
            point["at"] = r2(x * k);
    }
    if (wrong.empty()) return;
    if (!def.twoD)  // 1d points stay ascending
        std::stable_sort(blend["points"].begin(), blend["points"].end(), [](const Json& a, const Json& b) {
            const Json &x = member(a, "at"), &y = member(b, "at");
            return x.is_number() && y.is_number() && x.get<double>() < y.get<double>();
        });
    out.push_back(finding(
        "blend_speed", "warning", g.where(n),
        std::format("Points of the blend are far from the speed their clip travels at (units per second): {}. The "
                    "feet slide if `{}` is a speed in the same units.",
                    join(wrong, "; "), def.x),
        "Put each point at its clip's ground speed.", g.set_blend(n, std::move(blend))));
}

// ----------------------------------------------------------------------------------------------------- the rest ------

void check_masks(const Graph& g, const Character& c, Json& out) {
    if (!c.skeleton || !g.layers.is_array()) return;
    for (const Json& layer : g.layers) {
        const Json& mask = member(layer, "mask");
        if (mask.is_null()) continue;
        const std::string name = mask.is_string() ? mask.get<std::string>() : std::string();
        const Json& def = mask.is_string() ? member(g.masks, name.c_str()) : mask;
        if (def.is_null()) continue;
        AnimMaskDef read;
        read_anim_mask(def, "", read);
        std::vector<float> weights;
        const auto issues = anim_mask_weights(*c.skeleton, read, "", weights);
        if (std::any_of(weights.begin(), weights.end(), [](float w) { return w > 0.0f; })) continue;
        std::string why;
        for (const AnimGraphIssue& i : issues) why += " " + i.message + (i.hint.empty() ? "" : " (" + i.hint + ")");
        Json bones = Json::array();
        if (!c.skeleton->skins.empty() && !c.skeleton->skins.front().joints.empty())
            bones.push_back(c.skeleton->nodes[std::size_t(c.skeleton->skins.front().joints.front())].name);
        const std::string layerName = text_of(layer, "name");
        Json args = name.empty() ? g.owner("layers", layerName) : g.owner("masks", name);
        if (!args.contains("graph")) args = g.owner("layers", layerName);
        Fix fix;
        if (args.contains("graph") && !name.empty()) {
            args["name"] = name;
            args["mask"] = Json::object({{"bones", bones}});
            fix = {"animator.set_mask", args};
        } else {
            args["layer"] = layerName;
            args["fields"] = Json::object({{"mask", Json::object({{"bones", bones}})}});
            fix = {"animator.set_layer", args};
        }
        out.push_back(finding("mask_empty", "error", "layer " + layerName,
                              std::format("The mask of the layer '{}' touches no bone of '{}', so the layer shows "
                                          "nothing.{}",
                                          layerName, c.model, why),
                              "Name bones (or roles, \"role:spine\") this skeleton has.", fix));
    }
}

void check_sync(const Graph& g, const Character& c, Json& out) {
    if (c.flat) return;  // 2D clips have no markers
    // The marker names a clip plays with; nullopt: not known here (a clip of a model).
    auto markers = [&](const std::string& clip) -> std::optional<std::set<std::string>> {
        std::set<std::string> names;
        const Json& own = member(g.markers, clip.c_str());
        if (own.is_array()) {
            for (const Json& m : own)
                if (const std::string n = text_of(m, "name"); !n.empty()) names.insert(n);
            return names;
        }
        const std::string file = c.file_of(clip);
        if (file.empty()) return std::nullopt;
        auto loaded = load_anim3d(file);
        if (!loaded.ok()) return std::nullopt;
        const Anim3DClip& k = **loaded;
        for (const AnimMarker& m : k.markers.empty() ? anim3d_contact_markers(k, c.skeleton.get()) : k.markers)
            names.insert(m.name);
        return names;
    };
    // A clip that goes nowhere (an idle) has no steps to match: bare, it follows by the time gone and that is fine.
    auto stands = [&](const std::string& clip) {
        const std::string file = c.file_of(clip);
        if (file.empty()) return false;
        auto loaded = load_anim3d(file);
        return loaded.ok() && (*loaded)->groundSpeed <= 0.05f && anim3d_root_motion(**loaded).groundSpeed <= 0.05f;
    };
    auto judge = [&](const std::vector<std::string>& clips, const std::string& where, const Fix& off) {
        if (clips.size() < 2) return;
        std::set<std::string> common;
        std::size_t marked = 0;
        std::vector<std::string> bare;  // no markers
        for (const std::string& clip : clips) {
            const auto names = markers(clip);
            if (!names) return;
            if (names->empty())
                bare.push_back(clip);
            else if (marked++ == 0)
                common = *names;
            else
                std::erase_if(common, [&](const std::string& n) { return !names->contains(n); });
        }
        if (marked > 0) {
            std::erase_if(bare, stands);
            if (bare.empty() && !common.empty()) return;
        }
        std::string hint = "Give the clips markers of the same names (anim3d.sync_markers, or `markers` of the graph "
                           "file), or turn sync off";
        Fix fix = off;
        if (!bare.empty())
            if (const std::string file = c.file_of(bare.front()); !file.empty())
                fix = {"anim3d.sync_markers", Json::object({{"path", file}})};
        out.push_back(finding("sync_no_markers", "warning", where,
                              std::format("These clips are synced but have no marker in common ({}), so they are "
                                          "matched by the time gone and the feet can drift apart.",
                                          join(clips, ", ")),
                              hint + ".", fix));
    };
    for (const Node& n : g.nodes) {
        const Json& blend = member(*n.def, "blend");
        const Json& sync = member(blend, "sync");
        if (!sync.is_boolean() || !sync.get<bool>()) continue;
        Json off = blend;
        off["sync"] = false;
        judge(clips_of(*n.def), g.where(n), g.set_blend(n, std::move(off)));
    }
    // A transition with sync, between the states it names (in the base machine and each layer's own level).
    auto transitions = [&](const Json& states, const Json& list, const std::string& layer) {
        if (!list.is_array()) return;
        for (const Json& t : list) {
            const Json& sync = member(t, "sync");
            if (!sync.is_boolean() || !sync.get<bool>()) continue;
            const std::string from = text_of(t, "from"), to = text_of(t, "to");
            if (from.empty() || from == "*" || !member(states, from.c_str()).is_object() ||
                !member(states, to.c_str()).is_object())
                continue;
            std::vector<std::string> clips = clips_of(member(states, from.c_str()));
            for (const std::string& clip : clips_of(member(states, to.c_str())))
                if (std::find(clips.begin(), clips.end(), clip) == clips.end()) clips.push_back(clip);
            judge(clips, (layer.empty() ? "" : "layer " + layer + ": ") + from + " -> " + to, Fix{});
        }
    };
    transitions(g.states, g.transitions, "");
    if (g.layers.is_array())
        for (const Json& l : g.layers) transitions(member(l, "states"), member(l, "transitions"), text_of(l, "name"));
}

}  // namespace

std::vector<std::string> project_files_quoting(const std::string& word) {
    std::vector<std::string> out;
    if (word.empty()) return out;
    std::size_t searched = 0;
    for (const char* extension : {".js", ".ts", ".mjs", ".json"}) {
        const bool json = std::string_view(extension) == ".json";
        for (const std::string& path : fs::list(".", true, extension)) {
            if (path.starts_with(".") || path.starts_with("build/") || path.starts_with("node_modules/") ||
                ends_with(path, ".d.ts") || ends_with(path, ".animgraph.json") || ends_with(path, ".anim.json"))
                continue;
            if (++searched > kMaxSearchedFiles || out.size() >= kMaxMentions) return out;
            if (fs::file_size(path) > kMaxSearchedBytes) continue;
            auto text = fs::read_text(path);
            // The bytes of the word, before the file is parsed.
            if (!text.ok() || text->find(word) == std::string::npos) continue;
            if (json) {
                auto doc = parse_json(*text, path);
                if (!doc.ok() || !written_in_json(*doc, word, false, 0)) continue;
            } else if (!quoted_in_script(*text, word)) {
                continue;
            }
            out.push_back(path);
        }
    }
    return out;
}

Json check_animation_graph(Engine::Impl& I, const Json& args) {
    Graph g;
    try {
        g.got = animator_graph_get(I, args);
    } catch (const CommandError& error) {  // a file that does not read is a finding, not a failed check
        return Json::array({finding("graph_error", "error", "", error.what(), error.hint)});
    }
    const bool entity = g.got.contains("entity");
    g.target = entity ? Json::object({{"entity", g.got["entity"]}}) : Json::object({{"graph", g.got["graph"]}});
    const Json& runs = entity ? member(g.got, "merged") : g.got;
    g.params = member(runs, "params");
    g.states = member(runs, "states");
    g.transitions = member(runs, "transitions");
    g.layers = member(runs, "layers");
    g.masks = member(runs, "masks");
    collect_states(g.states, "", "", g.nodes);
    if (g.layers.is_array())
        for (const Json& l : g.layers) {
            const std::string name = text_of(l, "name");
            if (member(l, "states").is_object() && !member(l, "states").empty())
                collect_states(member(l, "states"), name, "", g.nodes);
            else
                g.nodes.push_back({name, "", &l});
        }

    Character c;
    std::string file = text_of(g.got, "graph");
    g.markers = member(g.got, "markers");
    if (entity) {
        c.e = need_entity(I.world, args, "entity");
        c.animator = I.world.get<Animator>(c.e);
        c.flat = text_of(g.got, "kind") == "clips";
        if (!file.empty() && fs::exists(file))
            if (auto asset = load_anim_graph(file); asset.ok()) g.markers = (*asset)->markers;
        std::string model = c.animator ? c.animator->model : std::string();
        if (model.empty())
            if (const MeshRenderer* mr = I.world.get<MeshRenderer>(c.e)) {
                const std::string m = to_lower(mr->mesh);
                if (ends_with(m, ".glb") || ends_with(m, ".gltf")) model = mr->mesh;
            }
        if (!model.empty() && !c.flat)
            if (auto sk = load_skeleton(model, I.world.import_limits()); sk.ok()) {
                c.skeleton = *sk;
                c.model = model;
            }
    }
    if (!file.empty() && fs::exists(file)) g.file = file;

    Json out = Json::array();
    if (entity && !file.empty() && !fs::exists(file)) {
        Json create = g.target;
        create["graph"] = file;
        out.push_back(finding("graph_error", "error", "/graph",
                              std::format("The graph file '{}' of the Animator does not exist.", file),
                              "Create it, or clear Animator.graph.", Fix{"animator.create", std::move(create)}));
    }
    for (const Json& issue : member(g.got, "issues")) {
        const std::string message = text_of(issue, "message"), pointer = text_of(issue, "pointer");
        const bool warning = text_of(issue, "severity") == "warning";
        constexpr std::string_view kUnreached = "no transition leads from the start state to '";
        if (message.starts_with(kUnreached)) {
            const std::string state = message.substr(kUnreached.size(), message.rfind('\'') - kUnreached.size());
            std::string layer;
            if (pointer.starts_with("/layers/") && g.layers.is_array()) {
                const std::size_t at = std::size_t(std::strtoul(pointer.c_str() + 8, nullptr, 10));
                if (at < g.layers.size()) layer = text_of(g.layers[at], "name");
            }
            Json fix = layer.empty() ? g.owner("states", state.substr(0, state.find('/'))) : g.owner("layers", layer);
            if (!layer.empty()) fix["layer"] = layer;
            fix["state"] = state;
            const std::string part = layer.empty() ? state : "layer " + layer + ": " + state;
            out.push_back(finding("unreachable_state", "warning", part, message,
                                  "Give it a transition (animator.set_transition), or remove it.",
                                  Fix{"animator.remove_state", std::move(fix)}));
            continue;
        }
        out.push_back(finding(warning ? "graph_warning" : "graph_error", warning ? "warning" : "error",
                              pointer.empty() ? "/" : pointer, message, text_of(issue, "hint")));
    }
    check_params(I, g, c, out);
    check_foreign_clips(g, c, out);
    for (const Node& n : g.nodes) {
        const Json& blend = member(*n.def, "blend");
        if (!blend.is_object()) continue;
        AnimBlendDef def;
        read_anim_blend(blend, "", def);
        if (def.twoD) check_hole(g, n, def, out);
        check_speeds(g, n, def, c, out);
    }
    check_masks(g, c, out);
    check_sync(g, c, out);
    return out;
}

}  // namespace fa
