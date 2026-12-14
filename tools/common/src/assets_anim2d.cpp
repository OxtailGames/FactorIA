// anim2d.generators and anim2d.generate (docs/animation/ANIMATION_2D.md): 2D clips made from a rig's proportions.
// The table of kinds, the parameter reader and the clip builder are here; the kinds are in anim2d_cycles.cpp and anim2d_actions.cpp.
// anim2d.generate is a STUB from the scaffold (M106 P0): its arguments are final, its handler says it is not implemented yet.
#include <algorithm>
#include <cmath>
#include <format>

#include "anim2d_internal.h"
#include "assets_internal.h"
#include "fa/core/strings.h"

namespace fa::assets_detail {

namespace {

// Schema helpers for the input schemas.
Json obj(std::initializer_list<std::pair<const char*, Json>> props) {
    Json p = Json::object();
    for (const auto& [k, v] : props) p[k] = v;
    return p;
}
Json str(const char* what) { return Json::object({{"type", "string"}, {"description", what}}); }
Json boolean(const char* what, bool def) {
    return Json::object({{"type", "boolean"}, {"default", def}, {"description", what}});
}
Json object_arg(const char* what) { return Json::object({{"type", "object"}, {"description", what}}); }

double round4(double v) {
    const double r = std::round(v * 1e4) / 1e4;
    return r == 0.0 ? 0.0 : r;  // never -0.0
}

// Seven significant digits, by scaling (no text round trip: the locale cannot change it); never -0.0.
double round7(double v) {
    if (v == 0.0 || !std::isfinite(v)) return 0.0;
    int e = int(std::floor(std::log10(std::fabs(v))));
    double scale = 1.0;
    for (int i = 0; i < std::abs(6 - e); ++i) scale *= 10.0;
    const double r = 6 - e >= 0 ? std::round(v * scale) / scale : std::round(v / scale) * scale;
    return r == 0.0 ? 0.0 : r;
}

}  // namespace

// ---- parameter docs ----

Anim2DParamDoc anim2d_number(std::string name, double def, double lo, double hi, std::string doc) {
    Anim2DParamDoc d;
    d.name = std::move(name);
    d.type = "number";
    d.def = def;
    d.min = lo;
    d.max = hi;
    d.doc = std::move(doc);
    return d;
}

Anim2DParamDoc anim2d_flag(std::string name, bool def, std::string doc) {
    Anim2DParamDoc d;
    d.name = std::move(name);
    d.type = "boolean";
    d.def = def;
    d.doc = std::move(doc);
    return d;
}

Anim2DParamDoc anim2d_choice(std::string name, std::string def, std::vector<std::string> values, std::string doc) {
    Anim2DParamDoc d;
    d.name = std::move(name);
    d.type = "string";
    d.def = std::move(def);
    d.values = std::move(values);
    d.doc = std::move(doc);
    return d;
}

Anim2DParamDoc anim2d_duration(double def) {
    return anim2d_number("duration", def, 0.05, 60.0, "Length of the clip in seconds.");
}

// ---- the table ----

const std::vector<Anim2DKind>& anim2d_kinds() {
    static const std::vector<Anim2DKind> all = [] {
        std::vector<Anim2DKind> v;
        add_anim2d_cycle_kinds(v);
        add_anim2d_action_kinds(v);
        return v;
    }();
    return all;
}

const Anim2DKind* find_anim2d_kind(std::string_view id) {
    for (const Anim2DKind& k : anim2d_kinds())
        if (k.id == id) return &k;
    return nullptr;
}

std::vector<std::string> anim2d_kind_ids() {
    std::vector<std::string> ids;
    for (const Anim2DKind& k : anim2d_kinds()) ids.push_back(k.id);
    return ids;
}

// ---- the parameter reader ----

Result<Json> resolve_anim2d_params(const Anim2DKind& kind, const Json& in) {
    if (!in.is_null() && !in.is_object())
        return make_error(std::format("anim2d.generate /params: must be an object, got {}", describe_json_value(in)),
                          "Write {\"stride\":1.2} (anim2d.generators lists the parameters of each kind).");
    const std::string pointer = "anim2d.generate /params/";
    Json resolved = Json::object();
    std::vector<std::string> names;
    for (const Anim2DParamDoc& d : kind.params) {
        names.push_back(d.name);
        const Json* given = nullptr;
        if (in.is_object()) {
            auto it = in.find(d.name);
            if (it != in.end()) given = &*it;
        }
        if (!given) {
            resolved[d.name] = d.def;
        } else if (d.type == "number") {
            if (!given->is_number() || !std::isfinite(given->get<double>()))
                return make_error(
                    std::format("{}{}: must be a number, got {}", pointer, d.name, describe_json_value(*given)),
                    std::format("Write a number from {} to {}.", d.min, d.max));
            const double v = given->get<double>();
            if (v < d.min || v > d.max)
                return make_error(
                    std::format("{}{}: is {} but must be from {} to {}", pointer, d.name, v, d.min, d.max),
                    "Use a value inside that range.");
            resolved[d.name] = round7(v);
        } else if (d.type == "boolean") {
            if (!given->is_boolean())
                return make_error(
                    std::format("{}{}: must be true or false, got {}", pointer, d.name, describe_json_value(*given)),
                    "Write true or false.");
            resolved[d.name] = given->get<bool>();
        } else {
            if (!given->is_string())
                return make_error(
                    std::format("{}{}: must be a string, got {}", pointer, d.name, describe_json_value(*given)),
                    "Write a string.");
            const std::string v = given->get<std::string>();
            if (!d.values.empty() && std::find(d.values.begin(), d.values.end(), v) == d.values.end())
                return make_error(std::format("{}{}: \"{}\" is not one of its values", pointer, d.name, v),
                                  did_you_mean(v, d.values));
            resolved[d.name] = v;
        }
    }
    if (in.is_object())
        for (auto it = in.begin(); it != in.end(); ++it)
            if (std::find(names.begin(), names.end(), it.key()) == names.end())
                return make_error(std::format("{}{}: unknown parameter of '{}'", pointer, it.key(), kind.id),
                                  did_you_mean(it.key(), names));
    return resolved;
}

Result<Json> generate_anim2d(const std::string& kindId, const Rig2D& rig, const Rig2DTemplate& tmpl,
                             const Json& params) {
    const Anim2DKind* kind = find_anim2d_kind(kindId);
    if (!kind)
        return make_error(std::format("anim2d.generate /kind: there is no kind '{}'", kindId),
                          did_you_mean(kindId, anim2d_kind_ids()));
    auto resolved = resolve_anim2d_params(*kind, params);
    if (!resolved.ok()) return resolved.error();
    Anim2DRequest req{rig, tmpl, *resolved, kind->defaultDuration, kind->loop};
    req.duration = resolved->value("duration", kind->defaultDuration);
    auto clip = kind->make(req);
    if (!clip.ok()) return clip;
    if (!clip->contains("generated"))
        (*clip)["generated"] =
            Json::object({{"kind", kind->id}, {"params", *resolved}, {"rig", rig.prefab}, {"template", tmpl.id}});
    return clip;
}

Json anim2d_catalog() {
    Json list = Json::array();
    for (const Anim2DKind& k : anim2d_kinds()) {
        Json params = Json::array();
        for (const Anim2DParamDoc& d : k.params) {
            Json p = Json::object({{"name", d.name}, {"type", d.type}, {"default", d.def}, {"doc", d.doc}});
            if (d.type == "number") {
                p["min"] = d.min;
                p["max"] = d.max;
            }
            if (!d.values.empty()) p["values"] = d.values;
            params.push_back(std::move(p));
        }
        list.push_back(Json::object({{"kind", k.id},
                                     {"doc", k.summary},
                                     {"loop", k.loop},
                                     {"defaultDuration", k.defaultDuration},
                                     {"params", std::move(params)}}));
    }
    return list;
}

// ---- the clip builder ----

Json make_clip2d(double duration, bool loop, const std::vector<Anim2DTrack>& tracks, const Json& generated) {
    Json clip = Json::object();
    clip["format"] = "factoria.anim/1";
    clip["duration"] = round4(duration);
    clip["loop"] = loop;
    Json outTracks = Json::array();
    for (const Anim2DTrack& t : tracks) {
        Json keys = Json::array();
        for (const Anim2DKey& k : t.keys) {
            Json key = Json::object(
                {{"t", round4(k.t)}, {"value", k.value.is_number() ? Json(round4(k.value.get<double>())) : k.value}});
            if (!k.interp.empty() && k.interp != "linear") key["interp"] = k.interp;
            keys.push_back(std::move(key));
        }
        Json track = Json::object({{"component", t.component}, {"field", t.field}, {"keys", std::move(keys)}});
        track["path"] = t.path;
        outTracks.push_back(std::move(track));
    }
    clip["tracks"] = std::move(outTracks);
    if (!generated.is_null()) clip["generated"] = generated;
    return clip;
}

// ---- the commands ----

namespace {

Json generators_command(const Json& a) {
    check_arg_keys("anim2d.generators", a, "", {});
    Json r = Json::object();
    r["generators"] = anim2d_catalog();
    r["nextSteps"] =
        Json::array({"anim2d.generate "
                     "{\"rig\":\"prefabs/hero.prefab.json\",\"kind\":\"walk\",\"out\":\"anim/hero_walk.anim.json\"} "
                     "writes one for a rig made by rig2d.create; `params` changes the stride, bounce... (the same call "
                     "with the same "
                     "params writes the same clip)."});
    return r;
}

}  // namespace

void register_anim2d_commands(CommandRegistry& registry, const std::string& projectDir) {
    (void)projectDir;
    {
        CommandInfo info;
        info.name = "anim2d.generators";
        info.category = "anim";
        info.readOnly = true;
        info.summary =
            "List the 2D clip generators (idle, breath, blink, walk, run, jump, attack, hit, death) with the "
            "parameters of each: type, range, default and what it does.";
        info.description = "anim2d.generate makes a 2D clip (`*.anim.json`) for a rig built by rig2d.create from the "
                           "rig's own proportions: "
                           "a walk strides as far as the legs are long, the feet planted by IK2D. This returns, for "
                           "each kind, what it is, "
                           "whether it loops, its default length and its `params` (name, type, min and max or the "
                           "allowed values, default, "
                           "what it does). Pass any of them in anim2d.generate's `params`; the ones you leave out take "
                           "the default, and the "
                           "clip records the resolved set in `generated`. Takes no arguments. Example: {}";
        info.inputSchema =
            Json::object({{"type", "object"}, {"additionalProperties", false}, {"properties", Json::object()}});
        registry.add(info, [](const Json& args) { return generators_command(args.is_null() ? Json::object() : args); });
    }
    {
        CommandInfo info;
        info.name = "anim2d.generate";
        info.category = "anim";
        info.readOnly = false;
        info.summary = "Write a 2D clip (idle, breath, blink, walk, run, jump, attack, hit, death) made from the "
                       "proportions of a rig2d.create rig, the feet planted by IK2D.";
        info.description =
            "Reads the rig prefab (`rig`), finds its template from the bone names (or takes `template`), and writes "
            "`out` "
            "(*.anim.json) with tracks on the bones' Transform and on the IK2D target entities, so a walk's stride, a "
            "jump's "
            "height and an attack's reach follow the figure's size. `kind` is one of anim2d.generators; `params` "
            "changes its "
            "parameters (the same call with the same params writes the same bytes). The clip carries `generated` "
            "{kind, "
            "params (resolved with the defaults), rig, template}, and the call records a recipe in assets.json, so "
            "assets.regenerate remakes it after the rig changes. A rig that lacks a bone the kind needs fails and "
            "writes "
            "nothing; the error names the bone. The answer lists the tracks, the Animator snippet that plays the clip, "
            "and the "
            "undo (anim.restore). Example: {\"rig\":\"prefabs/hero.prefab.json\",\"kind\":\"walk\",\"out\":\"anim/"
            "hero_walk.anim.json\",\"params\":{\"duration\":0.7}}. NOT IMPLEMENTED YET: it fails until the generators "
            "land.";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"rig", "kind", "out"})},
             {"additionalProperties", false},
             {"properties",
              obj({{"rig", str("The rig prefab, project-relative, written by rig2d.create (bones named as its template "
                               "does).")},
                   {"kind", str("What to make: idle, breath, blink, walk, run, jump, attack, hit or death.")},
                   {"out", str("Where to write the clip, project-relative, ending in .anim.json.")},
                   {"params",
                    object_arg("The kind's parameters (anim2d.generators lists them); the others take their default.")},
                   {"template", str("The rig template, when the bone names do not tell: humanoid_side, humanoid_front, "
                                    "quadruped, bird or chain (rig2d.templates).")},
                   {"overwrite", boolean("Replace a clip that is already there.", false)}})}});
        mark_paths(info.inputSchema, "read", {"rig"});
        mark_paths(info.inputSchema, "write", {"out"});
        registry.add(info, [](const Json&) -> Json {
            fail("not_implemented", "anim2d.generate is not implemented yet.",
                 "The generators of M106 fill it in; anim2d.generators already lists the kinds.");
        });
    }
    using namespace capability_sets;
    declare_command_capabilities(registry, {{"anim2d.generators", reads()}, {"anim2d.generate", writes_project()}});
}

}  // namespace fa::assets_detail
