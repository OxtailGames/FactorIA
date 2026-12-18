// The `morphs` section of a model document: reading it with teaching errors, writing it back, and its JSON schema.
#include "fa/scene/model_morph.h"

#include <algorithm>
#include <cmath>

#include "fa/core/strings.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/model_doc.h"

namespace fa {

namespace {

const std::vector<std::string>& entry_keys() {
    static const std::vector<std::string> v = {"name", "from", "defaultWeight"};
    return v;
}

// A project-relative path that stays inside the project: no root, no drive, no backslash, no `..`.
bool path_inside_project(const std::string& p) {
    if (p.empty() || p[0] == '/' || p[0] == '\\' || p.find('\\') != std::string::npos) return false;
    if (p.size() > 1 && p[1] == ':') return false;
    std::size_t start = 0;
    while (start <= p.size()) {
        const std::size_t end = p.find('/', start);
        const std::string seg = p.substr(start, end == std::string::npos ? std::string::npos : end - start);
        if (seg == "..") return false;
        if (end == std::string::npos) break;
        start = end + 1;
    }
    return true;
}

}  // namespace

const std::vector<std::string>& model_morph_source_kinds() {
    static const std::vector<std::string> v = {"knobs", "doc", "mesh", "ops", "generator"};
    return v;
}

std::optional<std::vector<ModelMorph>> parse_model_morphs(const Json& json, std::vector<ModelIssue>& issues) {
    const std::size_t before = issues.size();
    auto err = [&](std::string pointer, std::string message, std::string hint) {
        issues.push_back({std::move(pointer), std::move(message), std::move(hint)});
    };
    if (!json.is_array()) {
        err("/morphs",
            "morphs must be a list like [{\"name\": \"wide\", \"from\": {\"knobs\": {\"width\": 2}}}], got " +
                describe_json_value(json),
            "Leave the section out when the model has no morph targets; model.morph.add adds one. docs/MODELING.md, "
            "\"Morph "
            "targets\".");
        return std::nullopt;
    }
    if (json.size() > std::size_t(kMorphMaxTargets))
        err("/morphs",
            "the document has " + std::to_string(json.size()) + " morph targets, more than the " +
                std::to_string(kMorphMaxTargets) + " the renderer keeps",
            "Remove some (model.morph.remove) or merge shapes that are never used apart.");
    std::vector<ModelMorph> out;
    std::vector<std::string> names;
    for (std::size_t i = 0; i < json.size() && i < std::size_t(kMorphMaxTargets) + 1; ++i) {
        const Json& e = json[i];
        const std::string at = "/morphs/" + std::to_string(i);
        if (!e.is_object()) {
            err(at,
                "a morph must be an object like {\"name\": \"wide\", \"from\": {...}}, got " + describe_json_value(e),
                "Fields: name, from, defaultWeight.");
            continue;
        }
        for (auto it = e.begin(); it != e.end(); ++it)
            if (std::find(entry_keys().begin(), entry_keys().end(), it.key()) == entry_keys().end())
                err(at + "/" + it.key(), "\"" + it.key() + "\" is not a field of a morph",
                    did_you_mean(it.key(), entry_keys()) + " Fields: name, from, defaultWeight.");
        ModelMorph m;
        bool ok = true;
        if (auto n = e.find("name");
            n == e.end() || !n->is_string() || n->get<std::string>().empty() || n->get<std::string>().size() > 64) {
            err(at + "/name",
                n == e.end() ? "the morph has no `name`"
                             : "name must be 1 to 64 characters, got " + describe_json_value(*n),
                "Name the target like what it does: \"blink_l\", \"jawOpen\", \"smile\". The game sets its weight by "
                "this name.");
            ok = false;
        } else {
            m.name = n->get<std::string>();
            if (std::find(names.begin(), names.end(), m.name) != names.end()) {
                err(at + "/name", "two morphs are named '" + m.name + "'",
                    "Names are unique: rename one, or remove it.");
                ok = false;
            }
            names.push_back(m.name);
        }
        if (auto w = e.find("defaultWeight"); w != e.end()) {
            if (!w->is_number() || !std::isfinite(w->get<double>()) || w->get<double>() < 0 || w->get<double>() > 1) {
                err(at + "/defaultWeight", "defaultWeight must be a number from 0 to 1, got " + describe_json_value(*w),
                    "0 (the default) shows the base shape; the game sets the weight at run time with MorphWeights.");
                ok = false;
            } else {
                m.defaultWeight = float(w->get<double>());
            }
        }
        auto f = e.find("from");
        if (f == e.end() || !f->is_object()) {
            err(at + "/from",
                f == e.end() ? "the morph has no `from`" : "from must be an object, got " + describe_json_value(*f),
                "Say where the shape comes from, one of: {\"knobs\": {...}}, {\"doc\": "
                "\"assets/models/x.model.json\"}, "
                "{\"mesh\": \"assets/models/x.glb\"}, {\"ops\": [...]}, {\"generator\": \"name\"}.");
            continue;
        }
        std::vector<std::string> kinds;
        for (const std::string& k : model_morph_source_kinds())
            if (f->contains(k)) kinds.push_back(k);
        if (kinds.empty()) {
            std::string guess;
            for (auto it = f->begin(); it != f->end(); ++it) {
                guess = did_you_mean(it.key(), model_morph_source_kinds());
                break;
            }
            err(at + "/from", "the source has none of " + join(model_morph_source_kinds(), ", "),
                (guess.empty() ? std::string() : guess + " ") +
                    "Give exactly one: knobs (this document with other values), doc (another model document), mesh (a "
                    ".glb), ops (operations applied to this document) or generator.");
            continue;
        }
        if (kinds.size() > 1) {
            err(at + "/from", "the source gives " + join(kinds, " and ") + ": a morph has one source",
                "Keep one of them; make a second morph for the other.");
            continue;
        }
        m.kind = kinds[0];
        m.from = *f;
        const Json& v = (*f)[m.kind];
        const std::string src = at + "/from/" + m.kind;
        if (m.kind != "generator")
            for (auto it = f->begin(); it != f->end(); ++it)
                if (it.key() != m.kind)
                    err(at + "/from/" + it.key(), "\"" + it.key() + "\" is not a field of a `" + m.kind + "` source",
                        "A `" + m.kind + "` source has only `" + m.kind + "`.");
        if (m.kind == "knobs") {
            if (!v.is_object() || v.empty())
                err(src,
                    "knobs must be an object {knobName: value} with at least one knob, got " + describe_json_value(v),
                    "Example: {\"knobs\": {\"width\": 2.5}}; model.info lists the document's knobs.");
        } else if (m.kind == "doc" || m.kind == "mesh") {
            const std::string p = v.is_string() ? v.get<std::string>() : std::string();
            const std::string lower = to_lower(p);
            const bool endsOk = m.kind == "doc" ? ends_with(lower, ".model.json")
                                                : (ends_with(lower, ".glb") || ends_with(lower, ".gltf"));
            if (!v.is_string() || !path_inside_project(p))
                err(src, m.kind + " must be a project-relative path inside the project, got " + describe_json_value(v),
                    "Example: \"assets/models/hero_wide.model.json\"; no leading /, drive or \"..\".");
            else if (!endsOk)
                err(src, "'" + p + "' does not end in " + (m.kind == "doc" ? ".model.json" : ".glb or .gltf"),
                    m.kind == "doc" ? "A `doc` source is another model document." : "A `mesh` source is a glTF file.");
        } else if (m.kind == "ops") {
            if (!v.is_array() || v.empty() || v.size() > kModelMorphMaxOps)
                err(src,
                    "ops must be a list of 1 to " + std::to_string(kModelMorphMaxOps) + " model operations, got " +
                        describe_json_value(v),
                    "Each is a modifier that keeps the vertex count, e.g. {\"op\": \"bend\", \"angle\": 30}; they are "
                    "applied in "
                    "order to this document's whole tree.");
            else
                for (std::size_t k = 0; k < v.size(); ++k)
                    if (!v[k].is_object() || !v[k].contains("op") || !v[k]["op"].is_string())
                        err(src + "/" + std::to_string(k),
                            "an operation must be an object with an `op`, got " + describe_json_value(v[k]),
                            "Example: {\"op\": \"bend\", \"angle\": 30}; model.info lists the operations.");
        } else {
            if (!v.is_string() || v.get<std::string>().empty())
                err(src, "generator must be a generator name, got " + describe_json_value(v),
                    "model.morph.face writes these entries; leave them as they are.");
        }
        if (ok && issues.size() == before) out.push_back(std::move(m));
    }
    if (issues.size() != before) return std::nullopt;
    return out;
}

Json model_morph_to_json(const ModelMorph& m) {
    Json o = Json::object({{"name", m.name}, {"from", m.from}});
    if (m.defaultWeight != 0.0f) o["defaultWeight"] = std::round(double(m.defaultWeight) * 1e6) / 1e6;
    return o;
}

Json model_morphs_schema() {
    auto str = [](const char* doc) { return Json::object({{"type", "string"}, {"description", doc}}); };
    const Json from = Json::object(
        {{"type", "object"},
         {"minProperties", 1},
         {"description", "Where the shape comes from: exactly one of knobs, doc, mesh, ops or generator."},
         {"properties",
          Json::object(
              {{"knobs",
                Json::object({{"type", "object"},
                              {"description", "This document evaluated with these knob values (name: value); the "
                                              "topology must not change."}})},
               {"doc",
                str("Another model document (project-relative .model.json) with the same topology: the shape is its "
                    "mesh.")},
               {"mesh", str("A glTF file (project-relative .glb or .gltf) with the same vertices in the same order.")},
               {"ops",
                Json::object({{"type", "array"},
                              {"minItems", 1},
                              {"maxItems", int(kModelMorphMaxOps)},
                              {"items", Json::object({{"type", "object"}})},
                              {"description", "Model modifier operations applied in order to this document's whole "
                                              "tree; they must keep the vertex count (bend, taper, twist...)."}})},
               {"generator",
                str("A generator that makes the shape from the model (written by model.morph.face); its other "
                    "fields are its arguments.")}})}});
    return Json::object(
        {{"type", "array"},
         {"maxItems", int(kMorphMaxTargets)},
         {"description",
          "The morph targets (blend shapes) the baked .glb carries; model.morph.add writes them. The game "
          "blends them by name with the MorphWeights component."},
         {"items",
          Json::object(
              {{"type", "object"},
               {"additionalProperties", false},
               {"required", Json::array({"name", "from"})},
               {"properties",
                Json::object({{"name", Json::object({{"type", "string"},
                                                     {"minLength", 1},
                                                     {"maxLength", 64},
                                                     {"description", "The target's name, unique in the document."}})},
                              {"from", from},
                              {"defaultWeight",
                               Json::object({{"type", "number"},
                                             {"minimum", 0},
                                             {"maximum", 1},
                                             {"default", 0},
                                             {"description",
                                              "The weight the model shows with no MorphWeights component."}})}})}})}});
}

}  // namespace fa
