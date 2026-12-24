// model.morph.add / list / remove: the `morphs` section of a model document (docs/MODELING.md, "Morph targets"). The section is fa_scene's
// (fa/scene/model_morph.h); evaluating its sources is fa/tooling/model_morph.h; the bake writes them as glTF targets (model_doc_bake.cpp).
#include <algorithm>
#include <cmath>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/model_morph.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/model_morph.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa::assets_detail {

namespace model_morph_detail {

constexpr const char* kAdd = "model.morph.add";
constexpr const char* kList = "model.morph.list";
constexpr const char* kRemove = "model.morph.remove";

std::string morph_doc_path(const std::string& arg) {
    auto norm = fs::normalize_checked(arg);
    if (!norm.ok() || norm->empty() || !starts_with(*norm, "assets/"))
        fail("invalid_argument", "`path` '" + arg + "' is not a model document under assets/.",
             "Model documents live in assets/, e.g. \"assets/models/hero.model.json\".");
    if (!ends_with(to_lower(*norm), kModelDocSuffix))
        fail("invalid_argument", "'" + *norm + "' does not end in .model.json.",
             "Name model documents <name>.model.json, e.g. \"assets/models/hero.model.json\".");
    return *norm;
}

Json issues_json(const std::vector<ModelIssue>& issues) {
    Json list = Json::array();
    for (const ModelIssue& i : issues)
        list.push_back(Json::object({{"pointer", i.pointer}, {"message", i.message}, {"hint", i.hint}}));
    return list;
}

Json read_document(const std::string& projectDir, const std::string& rel) {
    auto text = tooling_detail::read_file(project_file(projectDir, rel));
    if (!text) {
        const std::vector<std::string> all = list_model_documents(projectDir);
        fail("not_found", "'" + rel + "' does not exist.",
             all.empty() ? "Make one with model.create {\"path\":\"" + rel + "\"}."
                         : did_you_mean(rel, all) + " Model documents: " + join(all, ", ") + ".");
    }
    auto parsed = parse_json(*text, rel);
    if (!parsed.ok())
        fail("invalid_document", parsed.error().message,
             parsed.error().hint.empty() ? "Fix the JSON syntax; schemas/model.schema.json describes the format."
                                         : parsed.error().hint);
    if (!parsed->is_object())
        fail("invalid_document", rel + ": the document is not an object.",
             "Fix it by hand or write it again with model.create overwrite: true.");
    return std::move(*parsed);
}

ModelDoc parse_document(const Json& json, const std::string& rel, bool mentionNothingWritten) {
    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(json, rel, &issues);
    if (!doc.ok()) {
        Error e = doc.error();
        if (mentionNothingWritten)
            e.message +=
                std::string(e.message.empty() || e.message.back() == '.' ? " " : ". ") + "Nothing was written.";
        throw CommandError(
            "invalid_document", e.message,
            e.hint.empty() ? "docs/MODELING.md, \"Morph targets\", lists the fields of the morphs section." : e.hint,
            Json::object({{"path", rel}, {"issues", issues_json(issues)}}));
    }
    return std::move(*doc);
}

ModelBuild build_base(const std::string& projectDir, const std::string& rel, const ModelDoc& doc) {
    ProjectRootGuard root(projectDir);
    auto built = evaluate_model(doc, model_project_eval_options(projectDir));
    if (!built.ok()) fail("failed", rel + ": " + built.error().message, built.error().hint);
    return std::move(*built);
}

Json info_json(const ModelMorphInfo& i) {
    return Json::object({{"name", i.name},
                         {"source", i.kind},
                         {"movedVertices", i.movedVertices},
                         {"maxDisplacement", i.maxDisplacement},
                         {"movesNormals", i.movesNormals},
                         {"defaultWeight", std::round(double(i.defaultWeight) * 1e6) / 1e6}});
}

Json budgets_json(std::size_t targets) {
    Json list = Json::array();
    for (const ModelMorphBudget& b : model_morph_budgets(targets))
        list.push_back(
            Json::object({{"preset", b.preset}, {"maxActiveMorphTargets", b.maxActiveMorphTargets}, {"fits", b.fits}}));
    return list;
}

// Writes the document and bakes an existing .glb again (the document's hash is part of its recipe), like model.face.
void write_and_bake(const std::string& projectDir, const std::string& rel, const Json& json, const Json& args,
                    Json& result, std::vector<std::string>& steps) {
    const ModelBakeStatus before = model_bake_status(projectDir, rel);
    require_usable_manifest(projectDir);
    std::string err;
    if (!tooling_detail::write_file(project_write_file(projectDir, rel), dump_json(json), &err))
        fail("failed", "Cannot write '" + rel + "': " + err, "Check that the folder is writable.");
    const bool hadGlb = before.state == ModelBakeState::Fresh || before.state == ModelBakeState::Stale;
    if (hadGlb && tooling_detail::arg_bool(args, "bake", true)) {
        auto b = bake_model_document(projectDir, rel, {false, false});
        if (!b.ok()) {
            result["bake"] =
                Json::object({{"state", "failed"}, {"message", b.error().message}, {"hint", b.error().hint}});
            steps.push_back("The document was written but could not be baked: " + b.error().message + " " +
                            b.error().hint);
        } else {
            result["bake"] = Json::object({{"state", "baked"}, {"output", b->output}, {"bytes", b->bytes}});
        }
        return;
    }
    const ModelBakeStatus status = model_bake_status(projectDir, rel);
    result["bake"] = Json::object(
        {{"state", model_bake_state_name(status.state)}, {"output", status.output}, {"reason", status.reason}});
    if (hadGlb) steps.push_back("The .glb is stale until it is baked again: model.bake {\"path\":\"" + rel + "\"}.");
    if (!hadGlb) steps.push_back("model.bake {\"path\":\"" + rel + "\"} writes the .glb with the morph targets.");
}

void reject_merge_with_morphs(const char* command, const ModelDoc& doc, const std::string& rel) {
    if (doc.morphs.empty() || !doc.gameReady.is_object() || !doc.gameReady.value("merge", false)) return;
    throw CommandError(
        "invalid_morph",
        std::string(command) + ": '" + rel +
            "' bakes with gameReady `merge` on, which welds vertices, and a morph target has "
            "one delta per vertex: the .glb could not be baked. Nothing was written.",
        "Set \"merge\": false in the document's gameReady (model.edit), or keep the model without morphs "
        "(model.morph.remove).",
        Json::object({{"path", rel}, {"pointer", "/gameReady/merge"}}));
}

Json add_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kAdd, a, "", {"path", "name", "from", "defaultWeight", "bake"});
    const std::string rel = morph_doc_path(tooling_detail::arg_string(a, "path", true));
    const std::string name = tooling_detail::arg_string(a, "name", true);
    if (!a.contains("from") || !a["from"].is_object())
        arg_error(kAdd, "/from", "`from` must be an object: where the shape comes from.",
                  "One of {\"knobs\": {\"width\": 2}}, {\"doc\": \"assets/models/x.model.json\"}, {\"mesh\": "
                  "\"assets/models/x.glb\"}, "
                  "{\"ops\": [{\"op\": \"bend\", \"angle\": 30}]}.");
    Json json = read_document(projectDir, rel);
    const ModelDoc before = parse_document(json, rel, false);
    for (const ModelMorph& m : before.morphs)
        if (m.name == name)
            arg_error(kAdd, "/name", "the document already has a morph named '" + name + "'",
                      "Choose another name, or model.morph.remove it first.");
    Json entry = Json::object({{"name", name}, {"from", a["from"]}});
    if (a.contains("defaultWeight")) entry["defaultWeight"] = a["defaultWeight"];
    Json morphs = json.contains("morphs") && json["morphs"].is_array() ? json["morphs"] : Json::array();
    morphs.push_back(entry);
    json["morphs"] = morphs;
    const ModelDoc doc = parse_document(json, rel, true);
    reject_merge_with_morphs(kAdd, doc, rel);
    const ModelBuild base = build_base(projectDir, rel, doc);
    auto eval = evaluate_model_morphs(projectDir, rel, doc, base, {}, &json);
    if (!eval.ok())
        throw CommandError("invalid_morph", eval.error().message + " Nothing was written.", eval.error().hint,
                           Json::object({{"path", rel}}));
    std::vector<std::string> steps;
    Json result = Json::object({{"path", rel}, {"changed", true}});
    const ModelMorphInfo& info = eval->info.back();
    result["morph"] = info_json(info);
    result["targets"] = doc.morphs.size();
    result["budgets"] = budgets_json(doc.morphs.size());
    write_and_bake(projectDir, rel, json, a, result, steps);
    steps.push_back("Blend it at run time with MorphWeights {weights: {\"" + name +
                    "\": 0.5}} or an animation's `weights` channel.");
    result["nextSteps"] = steps;
    return result;
}

Json list_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kList, a, "", {"path"});
    const std::string rel = morph_doc_path(tooling_detail::arg_string(a, "path", true));
    const Json json = read_document(projectDir, rel);
    const ModelDoc doc = parse_document(json, rel, false);
    Json result = Json::object({{"path", rel}, {"count", doc.morphs.size()}});
    Json list = Json::array();
    for (const ModelMorph& m : doc.morphs)
        list.push_back(Json::object({{"name", m.name},
                                     {"source", m.kind},
                                     {"from", m.from},
                                     {"defaultWeight", std::round(double(m.defaultWeight) * 1e6) / 1e6}}));
    std::vector<std::string> steps;
    if (!doc.morphs.empty()) {
        const ModelBuild base = build_base(projectDir, rel, doc);
        auto eval = evaluate_model_morphs(projectDir, rel, doc, base, {}, &json);
        if (eval.ok()) {
            for (std::size_t i = 0; i < list.size(); ++i) {
                const ModelMorphInfo& info = eval->info[i];
                list[i]["movedVertices"] = info.movedVertices;
                list[i]["maxDisplacement"] = info.maxDisplacement;
                list[i]["movesNormals"] = info.movesNormals;
            }
            result["evaluates"] = true;
        } else {
            result["evaluates"] = false;
            result["error"] = Json::object({{"message", eval.error().message}, {"hint", eval.error().hint}});
            steps.push_back("A morph does not evaluate: " + eval.error().message + " " + eval.error().hint);
        }
        result["vertices"] = base.data.vertex_count();
    }
    result["morphs"] = list;
    result["budgets"] = budgets_json(doc.morphs.size());
    result["budgetNote"] = "`fits` says whether all the targets can be at weight above 0 at once under the preset's "
                           "QualityLimits.maxActiveMorphTargets; over it the renderer keeps the largest weights.";
    if (doc.morphs.empty())
        steps.push_back("model.morph.add {\"path\":\"" + rel + "\",\"name\":\"...\",\"from\":{...}} adds one.");
    result["nextSteps"] = steps;
    return result;
}

Json remove_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kRemove, a, "", {"path", "names", "bake"});
    const std::string rel = morph_doc_path(tooling_detail::arg_string(a, "path", true));
    if (!a.contains("names") || !a["names"].is_array() || a["names"].empty())
        arg_error(kRemove, "/names", "`names` must be a list with the names of the morphs to remove.",
                  "Example: {\"names\": [\"wide\"]}; model.morph.list shows the names.");
    Json json = read_document(projectDir, rel);
    const ModelDoc doc = parse_document(json, rel, false);
    std::vector<std::string> existing, remove;
    for (const ModelMorph& m : doc.morphs) existing.push_back(m.name);
    for (std::size_t i = 0; i < a["names"].size(); ++i) {
        const Json& n = a["names"][i];
        const std::string at = "/names/" + std::to_string(i);
        if (!n.is_string())
            arg_error(kRemove, at, "a morph name must be a string, got " + describe_json_value(n),
                      "Names: " + join(existing, ", ") + ".");
        const std::string s = n.get<std::string>();
        if (std::find(existing.begin(), existing.end(), s) == existing.end())
            arg_error(kRemove, at, "the document has no morph '" + s + "'",
                      (existing.empty() ? std::string("It has no morphs.")
                                        : did_you_mean(s, existing) + " Morphs: " + join(existing, ", ") + "."));
        if (std::find(remove.begin(), remove.end(), s) == remove.end()) remove.push_back(s);
    }
    Json kept = Json::array();
    for (const Json& m : json["morphs"])
        if (std::find(remove.begin(), remove.end(), m.value("name", std::string())) == remove.end()) kept.push_back(m);
    if (kept.empty())
        json.erase("morphs");
    else
        json["morphs"] = kept;
    (void)parse_document(json, rel, true);
    std::vector<std::string> steps;
    Json result = Json::object({{"path", rel}, {"changed", true}, {"removed", remove}, {"targets", kept.size()}});
    write_and_bake(projectDir, rel, json, a, result, steps);
    result["nextSteps"] = steps;
    return result;
}

Json path_prop() {
    return Json::object(
        {{"type", "string"},
         {"description", "The model document, project-relative, under assets/, ending in .model.json."}});
}
Json bake_prop() {
    return Json::object(
        {{"type", "boolean"},
         {"default", true},
         {"description",
          "Bake an existing .glb again after the change (the morph targets are in the .glb; without it the .glb is "
          "stale until model.bake)."}});
}

}  // namespace model_morph_detail

using namespace model_morph_detail;

void register_model_morph_commands(CommandRegistry& registry, const std::string& projectDir) {
    {
        CommandInfo info;
        info.name = kAdd;
        info.category = "assets";
        info.readOnly = false;
        info.summary = "Add a morph target (blend shape) to a model document: a named shape with the model's own "
                       "topology, from other knob values, "
                       "another document, a glTF file or operations; the .glb carries it.";
        info.description =
            "Adds an entry to the document's `morphs` section. `from` is ONE of {knobs: {name: value}} (this document "
            "evaluated with "
            "other knob values), {doc: \"assets/models/x.model.json\"} (another model document), {mesh: "
            "\"assets/models/x.glb\"} (a glTF "
            "with the same vertices in the same order) or {ops: [{op: \"bend\", angle: 30}]} (modifier operations "
            "applied to this whole "
            "document). The shape must keep the vertex count and the triangles: the target stores the displacement of "
            "every vertex. The "
            "source is evaluated first and the command fails, writing nothing, with the reason and the operation or "
            "knob to change when "
            "it does not match. Returns how many vertices the target moves and the longest displacement in metres. An "
            "existing .glb is "
            "baked again (`bake: false` leaves it stale). Example: "
            "{\"path\":\"assets/models/hero.model.json\",\"name\":\"fat\","
            "\"from\":{\"knobs\":{\"belly\":0.4}}}." FA_COMMAND_DETAILS
            "A model with several parts is morphed as one mesh: the delta is computed on the evaluated model, not on a "
            "re-read .glb. "
            "`defaultWeight` (0 to 1) is the weight the model shows with no MorphWeights component. At most 256 "
            "targets "
            "per model "
            "(the renderer keeps that many; one draw blends at most 64 of them, those with the largest weights). "
            "`budgets` lists, per graphics preset, whether all the targets can be "
            "active at once under "
            "QualityLimits.maxActiveMorphTargets. A model with gameReady `merge` welds vertices: morphs need it off. "
            "The morphs of a "
            "model are in the .glb of model.bake and of rig.bake. More: docs/MODELING.md, \"Morph targets\".";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"path", "name", "from"})},
             {"additionalProperties", false},
             {"properties",
              Json::object(
                  {{"path", path_prop()},
                   {"name",
                    Json::object({{"type", "string"},
                                  {"description", "The target's name (1 to 64 characters, unique in the document): "
                                                  "what MorphWeights and animation `weights` tracks call it."}})},
                   {"from",
                    Json::object({{"type", "object"},
                                  {"description",
                                   "Where the shape comes from, exactly one of: knobs {name: value}, doc (a "
                                   ".model.json path), mesh (a .glb or .gltf path), ops (a list of model modifier "
                                   "operations)."}})},
                   {"defaultWeight",
                    Json::object({{"type", "number"},
                                  {"minimum", 0},
                                  {"maximum", 1},
                                  {"default", 0},
                                  {"description", "The weight the model shows with no MorphWeights component."}})},
                   {"bake", bake_prop()}})}});
        mark_paths(info.inputSchema, "write", {"path"});
        registry.add(info, [projectDir](const Json& args) {
            return add_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        CommandInfo info;
        info.name = kList;
        info.category = "assets";
        info.readOnly = true;
        info.summary = "List a model document's morph targets: names, sources, vertices moved, default weights and the "
                       "preset budgets.";
        info.description = "Reads the document's `morphs` section and evaluates every source: each entry has its name, "
                           "source kind and `from`, the vertices "
                           "it moves, the longest displacement in metres, whether it moves normals and its default "
                           "weight. `evaluates` is false, with the "
                           "error, when a source no longer matches the model (an edit changed the vertex count). "
                           "`budgets` tells, for the low, medium, "
                           "high and ultra graphics presets, their QualityLimits.maxActiveMorphTargets and whether all "
                           "the targets fit. Writes nothing. "
                           "Example: {\"path\":\"assets/models/hero.model.json\"}.";
        info.inputSchema = Json::object({{"type", "object"},
                                         {"required", Json::array({"path"})},
                                         {"additionalProperties", false},
                                         {"properties", Json::object({{"path", path_prop()}})}});
        mark_paths(info.inputSchema, "read", {"path"});
        registry.add(info, [projectDir](const Json& args) {
            return list_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        CommandInfo info;
        info.name = kRemove;
        info.category = "assets";
        info.readOnly = false;
        info.summary = "Remove morph targets from a model document by name; an existing .glb is baked again.";
        info.description = "Removes the named entries of the document's `morphs` section (all of the section when "
                           "every one goes). An unknown name fails "
                           "with the names that exist and writes nothing. An existing .glb is baked again (`bake: "
                           "false` leaves it stale). Example: "
                           "{\"path\":\"assets/models/hero.model.json\",\"names\":[\"fat\"]}.";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"path", "names"})},
             {"additionalProperties", false},
             {"properties",
              Json::object(
                  {{"path", path_prop()},
                   {"names", Json::object({{"type", "array"},
                                           {"items", Json::object({{"type", "string"}})},
                                           {"minItems", 1},
                                           {"description",
                                            "The names of the morphs to remove (model.morph.list shows them)."}})},
                   {"bake", bake_prop()}})}});
        mark_paths(info.inputSchema, "write", {"path"});
        registry.add(info, [projectDir](const Json& args) {
            return remove_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    using namespace capability_sets;
    declare_command_capabilities(registry, {{kAdd, writes_project()}, {kList, reads()}, {kRemove, writes_project()}});
}

}  // namespace fa::assets_detail
