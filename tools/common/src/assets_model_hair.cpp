// model.hair_cards: grows hair cards on a model document in one call (docs/modeling/MODELING_EDITING.md, "Hair cards"). It adds (or updates, by
// name) a `hair_cards` node, draws the strand pictures with fa/scene/hair_strand_texture.h and writes the base-colour one next to the model,
// adds the material (the hair shading, alpha clip, double sided), bakes, and with `rig` also adds the chain of bones the cards follow when
// SpringBones runs (rig.add_chain: the cards are the chain's part, so the rig weights them to the chain and to the head). Everything is the
// existing commands' work (model document, rig document, bake): this file only puts them in order.
#include <algorithm>
#include <cmath>
#include <format>

#include "assets_internal.h"
#include "assets_shots.h"
#include "fa/core/strings.h"
#include "fa/scene/hair_strand_texture.h"
#include "fa/scene/model_hair_cards.h"
#include "fa/scene/rig_doc.h"
#include "fa/scene/rig_fit.h"
#include "fa/core/asset_manifest.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/rig_bake.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr int kHairTextureMaxCommandSize =
    2048;                           // a bigger picture is a 16 MB file for hair that shows at a few hundred pixels
constexpr int kHairMaxChains = 16;  // chains this command adds for the guides (rig.add_chain allows 32)

Json obj(std::initializer_list<std::pair<const char*, Json>> props) {
    Json p = Json::object();
    for (const auto& [k, v] : props) p[k] = v;
    return p;
}
Json prop(const char* type, const std::string& text) { return Json::object({{"type", type}, {"description", text}}); }
Json int_prop(const std::string& text, long lo, long hi) {
    return Json::object({{"type", "integer"}, {"minimum", lo}, {"maximum", hi}, {"description", text}});
}
Json num_prop(const std::string& text, double lo, double hi) {
    return Json::object({{"type", "number"}, {"minimum", lo}, {"maximum", hi}, {"description", text}});
}

// A whole number argument from lo to hi; fails with the range otherwise (nothing is narrowed before it is checked).
int int_arg(const Json& a, const char* key, int def, int lo, int hi) {
    if (!a.contains(key) || a[key].is_null()) return def;
    if (!a[key].is_number_integer())
        fail("invalid_argument",
             std::string("model.hair_cards: `") + key + "` must be a whole number, got " + describe_json_value(a[key]) +
                 ".",
             std::format("Example: {{\"{}\": {}}}.", key, def));
    const long long v = a[key].get<long long>();
    if (v < lo || v > hi)
        fail("invalid_argument", std::format("model.hair_cards: `{}` must be from {} to {}, got {}.", key, lo, hi, v),
             std::format("Example: {{\"{}\": {}}}.", key, def));
    return int(v);
}

float float_arg(const Json& a, const char* key, float def, float lo, float hi) {
    if (!a.contains(key) || a[key].is_null()) return def;
    if (!a[key].is_number())
        fail("invalid_argument",
             std::string("model.hair_cards: `") + key + "` must be a number, got " + describe_json_value(a[key]) + ".",
             std::format("Example: {{\"{}\": {}}}.", key, def));
    const double v = a[key].get<double>();
    if (!(v >= lo && v <= hi))
        fail("invalid_argument", std::format("model.hair_cards: `{}` must be from {} to {}, got {}.", key, lo, hi, v),
             std::format("Example: {{\"{}\": {}}}.", key, def));
    return float(v);
}

bool valid_name(const std::string& n) {
    if (n.empty() || n.size() > kRigChainNameMax || !(n[0] >= 'a' && n[0] <= 'z')) return false;
    return std::all_of(n.begin(), n.end(),
                       [](char ch) { return (ch >= 'a' && ch <= 'z') || (ch >= '0' && ch <= '9') || ch == '_'; });
}

std::string name_arg(const Json& a, const char* key, const std::string& def) {
    if (!a.contains(key) || a[key].is_null()) return def;
    if (!a[key].is_string() || !valid_name(a[key].get<std::string>()))
        fail("invalid_argument",
             std::string("model.hair_cards: `") + key + "` must be a name of 1 to " + std::to_string(kRigChainNameMax) +
                 " lowercase letters, digits and underscores, starting with a letter, got " +
                 describe_json_value(a[key]) + ".",
             "Example: \"hair\".");
    return a[key].get<std::string>();
}

std::string path_with_suffix(const std::string& arg, const char* what, const char* suffix, const char* example) {
    auto norm = fs::normalize_checked(arg);
    if (!norm.ok() || norm->empty() || !starts_with(*norm, "assets/") || !ends_with(to_lower(*norm), suffix))
        fail("invalid_argument",
             std::string("model.hair_cards: `") + what + "` '" + arg + "' is not a document under assets/ ending in " +
                 suffix + ".",
             std::string("Example: \"") + example + "\".");
    return *norm;
}

Json read_json(const std::string& projectDir, const std::string& rel, const char* make) {
    auto text = tooling_detail::read_file(project_file(projectDir, rel));
    if (!text) fail("not_found", "'" + rel + "' does not exist.", make);
    auto parsed = parse_json(*text, rel);
    if (!parsed.ok())
        fail("invalid_document", parsed.error().message,
             parsed.error().hint.empty() ? "Fix the JSON syntax." : parsed.error().hint);
    if (!parsed->is_object())
        fail("invalid_document", rel + ": the document is not an object.", "Fix it by hand or make it again.");
    return std::move(*parsed);
}

// The array of the tree that holds `node` (the document's `nodes` or a `children`), and the node's place in it.
bool find_holder(Json& nodes, const Json* node, Json*& holder, std::size_t& index) {
    if (!nodes.is_array()) return false;
    for (std::size_t i = 0; i < nodes.size(); ++i) {
        if (&nodes[i] == node) {
            holder = &nodes;
            index = i;
            return true;
        }
        if (nodes[i].is_object() && nodes[i].contains("children") &&
            find_holder(nodes[i]["children"], node, holder, index))
            return true;
    }
    return false;
}

Json command_error_json(const CommandResult& r) { return r.error.is_object() ? r.error : Json::object(); }

[[noreturn]] void forward(const CommandResult& r, const std::string& what) {
    const Json e = command_error_json(r);
    fail(e.value("code", std::string("failed")).c_str(), what + e.value("message", std::string("the command failed")),
         e.value("hint", std::string()));
}

Json model_hair_cards_command(const CommandRegistry& registry, const std::string& projectDir, const Json& a) {
    check_arg_keys("model.hair_cards", a, "",
                   {"path",  "region",  "guides",        "density",   "width",       "widthTip", "segments",
                    "clump", "jitter",  "seed",          "name",      "part",        "material", "scalp",
                    "color", "strands", "clumps",        "wobble",    "textureSize", "flowMap",  "rig",
                    "from",  "chains",  "chainSegments", "chainName", "picture",     "overwrite"});
    const std::string rel = path_with_suffix(tooling_detail::arg_string(a, "path", true), "path", kModelDocSuffix,
                                             "assets/models/hero.model.json");
    const std::string name = name_arg(a, "name", "hair");
    const bool overwrite = tooling_detail::arg_bool(a, "overwrite", false);
    const bool picture = tooling_detail::arg_bool(a, "picture", true);

    // ---- the arguments that contradict each other or cannot work, before any file is read for long or written ----
    HairTextureOptions tex;
    tex.width = tex.height = int_arg(a, "textureSize", 256, kHairTextureMinSize, kHairTextureMaxCommandSize);
    tex.strands = int_arg(a, "strands", 24, 1, kHairTextureMaxStrands);
    tex.clumps = int_arg(a, "clumps", 6, 1, kHairTextureMaxStrands);
    tex.seed = std::uint32_t(int_arg(a, "seed", 0, 0, 2000000000));
    tex.wobble = float_arg(a, "wobble", 0.35f, 0.0f, 1.0f);
    if (tex.strands > tex.width / 2)
        fail("invalid_argument",
             std::format("model.hair_cards: `strands` {} does not fit a texture {} pixels wide (at most {}).",
                         tex.strands, tex.width, tex.width / 2),
             "Lower `strands` or raise `textureSize`.");
    if (tex.clumps > tex.strands)
        fail("invalid_argument",
             std::format("model.hair_cards: `clumps` {} is more than `strands` {}.", tex.clumps, tex.strands),
             "A clump is a group of neighbouring strands: use at most as many clumps as strands.");
    Json color = Json::array({0.28, 0.17, 0.09, 1.0});
    if (a.contains("color") && !a["color"].is_null()) {
        const Json& c = a["color"];
        bool ok = c.is_array() && (c.size() == 3 || c.size() == 4);
        for (std::size_t i = 0; ok && i < c.size(); ++i)
            ok = c[i].is_number() && c[i].get<double>() >= 0 && c[i].get<double>() <= 1;
        if (!ok)
            fail("invalid_argument",
                 "model.hair_cards: `color` must be [r, g, b] with each number from 0 to 1, got " +
                     describe_json_value(c) + ".",
                 "Example: [0.28, 0.17, 0.09] is dark brown.");
        color = c;
    }

    // ---- the document ----
    Json json = read_json(projectDir, rel, "Make one with model.create {\"path\":...}.");
    if (!json.contains("nodes") || !json["nodes"].is_array()) json["nodes"] = Json::array();
    std::string why;
    Json* existing = find_model_node(json, name, nullptr, &why);
    const bool update = existing != nullptr;
    if (update && existing->value("op", std::string()) != "hair_cards")
        fail("invalid_argument",
             "model.hair_cards: the id '" + name + "' belongs to a " + existing->value("op", std::string("node")) +
                 " node, not to hair cards.",
             "Give the hair another `name`.");
    if (!update && (!a.contains("region") || !a.contains("guides")))
        fail("invalid_argument", "model.hair_cards: a new set of hair cards needs `region` and `guides`.",
             "region: which faces of the scalp grow hair, e.g. {\"by\":\"normal\",\"direction\":\"top\"}; guides: "
             "curves "
             "from the root to the tip in model space, e.g. [[[0,1.9,0],[0,1.95,-0.1],[0,1.7,-0.2]]]. model.select "
             "tries a region.");
    if (!update && !a.contains("scalp") && json["nodes"].empty())
        fail("invalid_argument", "model.hair_cards: the model has no nodes to grow hair on.",
             "Make the head first (model.create).");

    const std::string part = a.contains("part") && !a["part"].is_null()
                                 ? name_arg(a, "part", name)
                                 : (update && existing->contains("newPart") && (*existing)["newPart"].is_string()
                                        ? (*existing)["newPart"].get<std::string>()
                                        : (update ? std::string("hair") : name));
    const std::string materialName =
        a.contains("material") && !a["material"].is_null()
            ? name_arg(a, "material", name)
            : (update && existing->contains("newMaterial") && (*existing)["newMaterial"].is_string()
                   ? (*existing)["newMaterial"].get<std::string>()
                   : name);
    if (update && !a.contains("seed") && existing->contains("seed") && (*existing)["seed"].is_number_integer())
        tex.seed = std::uint32_t(std::clamp<long long>((*existing)["seed"].get<long long>(), 0, 2000000000));

    std::string rigRel;
    Json rigJson;
    std::string chainName = part;
    int chainCount = 1;
    bool chainExists = false;
    int chainSegments = 4;
    std::string chainFrom;
    if (a.contains("rig") && !a["rig"].is_null()) {
        if (!a["rig"].is_string())
            fail("invalid_argument", "model.hair_cards: `rig` must be the path of a rig document.",
                 "Example: \"assets/models/hero.rig.json\" (rig.create makes one).");
        rigRel = path_with_suffix(a["rig"].get<std::string>(), "rig", ".rig.json", "assets/models/hero.rig.json");
        rigJson = read_json(projectDir, rigRel,
                            "Make one with rig.create {\"path\":..., \"model\":..., \"template\":\"humanoid\"}.");
        const std::string rigModel = rigJson.value("model", std::string());
        auto rigModelNorm = fs::normalize_checked(rigModel);
        if (!rigModelNorm.ok() || *rigModelNorm != rel)
            fail("invalid_argument",
                 "model.hair_cards: the rig '" + rigRel + "' is for the model '" + rigModel + "', not '" + rel + "'.",
                 "Give the `rig` that rig.create made from this model, or the `path` of the model the rig names.");
        chainName = name_arg(a, "chainName", part);
        if (rigJson.contains("chains") && rigJson["chains"].is_array())
            for (const Json& c : rigJson["chains"])
                chainExists =
                    chainExists || (c.is_object() && c.value("name", c.value("part", std::string())) == chainName);
        const int guideCount = int(std::min<std::size_t>(
            a.contains("guides") && a["guides"].is_array() ? a["guides"].size() : 1, kHairMaxChains));
        chainCount = int_arg(a, "chains", std::max(1, std::min(guideCount, 6)), 1, kHairMaxChains);
        chainSegments = int_arg(a, "chainSegments", 4, 1, kRigChainMaxSegments);
        if (a.contains("from") && !a["from"].is_null() && !a["from"].is_string())
            fail("invalid_argument",
                 "model.hair_cards: `from` must be the name of a bone of the rig, got " +
                     describe_json_value(a["from"]) + ".",
                 "Example: \"head\".");
        chainFrom = a.contains("from") && !a["from"].is_null() ? a["from"].get<std::string>() : std::string("head");
        if (!chainExists) {
            std::vector<RigIssue> rigIssues;
            auto rigDoc = parse_rig_doc(rigJson, rigRel, &rigIssues);
            if (!rigDoc.ok())
                fail("invalid_document", rigRel + ": " + rigDoc.error().message,
                     rigDoc.error().hint.empty() ? "rig.info shows the document." : rigDoc.error().hint);
            std::vector<std::string> bones;
            for (const RigBoneInfo& bi : rig_template_bones(*rigDoc)) bones.push_back(bi.name);
            if (std::find(bones.begin(), bones.end(), chainFrom) == bones.end())
                fail("invalid_argument",
                     "model.hair_cards: `from` '" + chainFrom + "' is not a bone of the rig's template.",
                     did_you_mean(chainFrom, bones));
        }
    } else {
        for (const char* key : {"from", "chains", "chainSegments", "chainName"})
            if (a.contains(key))
                fail("invalid_argument",
                     std::string("model.hair_cards: `") + key +
                         "` is a setting of the rig's chain, but `rig` is not given.",
                     "Add `rig` (the .rig.json of this model), or remove `" + std::string(key) + "`.");
    }

    Json fields = Json::object();
    for (const char* key : {"region", "guides", "density", "width", "widthTip", "segments", "clump", "jitter", "seed"})
        if (a.contains(key) && !a[key].is_null()) fields[key] = a[key];
    fields["newPart"] = part;
    fields["newMaterial"] = materialName;
    if (update) {
        for (auto it = fields.begin(); it != fields.end(); ++it) (*existing)[it.key()] = it.value();
    } else {
        Json node = Json::object({{"op", "hair_cards"}, {"id", name}});
        for (auto it = fields.begin(); it != fields.end(); ++it) node[it.key()] = it.value();
        if (a.contains("scalp") && !a["scalp"].is_null()) {
            if (!a["scalp"].is_string())
                fail("invalid_argument", "model.hair_cards: `scalp` must be the id of a node of the model.",
                     "Example: \"head\".");
            Json* target = find_model_node(json, a["scalp"].get<std::string>(), nullptr, &why);
            if (!target)
                fail("not_found", "model.hair_cards: `scalp` '" + a["scalp"].get<std::string>() + "': " + why,
                     "model.info lists the ids.");
            Json* holder = nullptr;
            std::size_t at = 0;
            find_holder(json["nodes"], target, holder, at);
            if (!holder)
                fail("not_found",
                     "model.hair_cards: the node '" + a["scalp"].get<std::string>() + "' is not in the tree.",
                     "model.info lists the nodes.");
            node["children"] = Json::array({*target});
            (*holder)[at] = node;
        } else {
            node["children"] = json["nodes"];
            json["nodes"] = Json::array({node});
        }
    }

    // ---- the pictures and the material ----
    const std::string stem = rel.substr(0, rel.size() - std::string(kModelDocSuffix).size());
    const std::string colorRel = stem + "." + name + ".png", flowRel = stem + "." + name + "_flow.png";
    // What a call of this command left in the material of that name: its picture is the command's own and is replaced.
    Json materials = json.contains("materials") && json["materials"].is_object() ? json["materials"] : Json::object();
    Json old = materials.contains(materialName) && materials[materialName].is_object() ? materials[materialName]
                                                                                       : Json::object();
    const bool ownColor = old.value("texture", std::string()) == colorRel;
    const bool oldFlow =
        ownColor && old.contains("hair") && old["hair"].is_object() && old["hair"].value("flowMap", false);
    const bool withFlow =
        a.contains("flowMap") && !a["flowMap"].is_null() ? tooling_detail::arg_bool(a, "flowMap", false) : oldFlow;
    auto strand = make_hair_strand_texture(tex);
    if (!strand.ok()) fail("invalid_argument", "model.hair_cards: " + strand.error().message, strand.error().hint);
    const Image colorImage = make_hair_strand_color_texture(*strand);
    const std::vector<std::uint8_t> colorPng = encode_png(colorImage);
    const std::vector<std::uint8_t> flowPng = withFlow ? encode_png(*strand) : std::vector<std::uint8_t>();
    const stdfs::path colorFile = project_write_file(projectDir, colorRel);
    const stdfs::path flowFile = project_write_file(projectDir, flowRel);
    std::error_code ec;
    if (!overwrite) {
        if (!ownColor && stdfs::exists(colorFile, ec))
            fail("exists",
                 "'" + colorRel + "' already exists and the material '" + materialName +
                     "' does not use it, so it is not this command's picture.",
                 "Pass overwrite: true to replace it, or give the hair another `name`.");
        if (withFlow && !oldFlow && stdfs::exists(flowFile, ec))
            fail("exists",
                 "'" + flowRel + "' already exists and the material '" + materialName +
                     "' does not use it as its flow map.",
                 "Pass overwrite: true to replace it, or give the hair another `name`.");
    }
    Json hair =
        ownColor && old.contains("hair") && old["hair"].is_object() ? old["hair"] : Json::object({{"strength", 1.0}});
    if (withFlow) {
        hair["flowMap"] = true;
        hair.erase("rotation");
    } else {
        hair.erase("flowMap");
        if (!hair.contains("rotation")) hair["rotation"] = 90;
    }
    Json material =
        ownColor ? old
                 : obj({{"roughness", 0.55}, {"doubleSided", true}, {"alphaMode", "clip"}, {"alphaCutoff", 0.35}});
    if (a.contains("color") && !a["color"].is_null())
        material["color"] = color;
    else if (!material.contains("color"))
        material["color"] = color;
    material["texture"] = colorRel;
    material["hair"] = hair;
    materials[materialName] = material;
    json["materials"] = materials;

    // the whole document is checked, and evaluated (the hair_cards fields are only checked there), before anything is written
    std::vector<ModelIssue> issues;
    auto checked = parse_model_doc(json, rel, &issues);
    if (!checked.ok()) {
        Json list = Json::array();
        for (const ModelIssue& i : issues)
            list.push_back(Json::object({{"pointer", i.pointer}, {"message", i.message}, {"hint", i.hint}}));
        throw CommandError("invalid_document", checked.error().message + " Nothing was written.",
                           checked.error().hint.empty() ? "model.info {} lists the operations and their fields."
                                                        : checked.error().hint,
                           Json::object({{"path", rel}, {"issues", list}}));
    }
    {
        ProjectRootGuard root(projectDir);
        auto built = evaluate_model(*checked, model_project_eval_options(projectDir));
        if (!built.ok())
            fail("failed", rel + ": " + built.error().message + " Nothing was written.",
                 built.error().hint.empty() ? "Change `guides`, `region` or the other fields." : built.error().hint);
        const std::string output = model_document_output(*checked, rel);
        if (!overwrite) {
            auto outPath = project_write_file(projectDir, output);
            if (stdfs::exists(outPath, ec)) {
                const Json recipe = recipe_of(assets::entry(output));
                if (recipe.is_null() || recipe.value("command", std::string()) != "model.bake")
                    fail("exists",
                         "'" + output + "' already exists and was not baked by a model document. Nothing was written.",
                         "Pass overwrite: true to replace it, or set another \"output\": {\"path\"} in the document.");
            }
        }
    }
    // The rig's skinned .glb is baked after the model: a file there that no rig document baked would stop the command with
    // the model already written, so it is refused here, before anything is.
    if (!rigRel.empty() && !overwrite) {
        std::vector<RigIssue> rigIssues;
        auto rigDoc = parse_rig_doc(rigJson, rigRel, &rigIssues);
        if (!rigDoc.ok())
            fail("invalid_document", rigRel + ": " + rigDoc.error().message + " Nothing was written.",
                 rigDoc.error().hint.empty() ? "rig.info shows the document." : rigDoc.error().hint);
        const std::string rigOutput = rig_document_output(*rigDoc, rigRel);
        auto rigOutPath = project_write_file(projectDir, rigOutput);
        if (stdfs::exists(rigOutPath, ec)) {
            ProjectRootGuard root(projectDir);
            const Json recipe = recipe_of(assets::entry(rigOutput));
            if (recipe.is_null() || recipe.value("command", std::string()) != "rig.bake")
                fail("exists",
                     "'" + rigOutput + "' already exists and was not baked by a rig document. Nothing was written.",
                     "Pass overwrite: true to replace it, or set another \"output\": {\"path\"} in the rig document.");
        }
    }
    require_usable_manifest(projectDir);

    std::string err;
    if (!tooling_detail::write_file(
            colorFile, std::string_view(reinterpret_cast<const char*>(colorPng.data()), colorPng.size()), &err))
        fail("failed", "Cannot write '" + colorRel + "': " + err, "Check that the folder is writable.");
    if (withFlow &&
        !tooling_detail::write_file(
            flowFile, std::string_view(reinterpret_cast<const char*>(flowPng.data()), flowPng.size()), &err))
        fail("failed", "Cannot write '" + flowRel + "': " + err, "Check that the folder is writable.");
    if (!tooling_detail::write_file(project_write_file(projectDir, rel), dump_json(json), &err))
        fail("failed", "Cannot write '" + rel + "': " + err, "Check that the folder is writable.");
    // The old direction picture is left where it is: another material or a MeshRenderer's normalMap in a scene may still use
    // it, and this command cannot see them all. nextSteps says it is no longer this material's.
    const bool leftFlow = !withFlow && oldFlow && stdfs::exists(flowFile, ec);
    auto baked = bake_model_document(projectDir, rel, {false, overwrite});
    if (!baked.ok())
        fail("failed",
             "The hair cards were written to '" + rel + "' but the model could not be baked: " + baked.error().message,
             baked.error().hint);

    Json result = Json::object({{"path", rel}, {"output", baked->output}, {"node", name}, {"created", !update}});
    std::size_t triangles = 0;
    for (const ModelPartInfo& p : baked->build.parts)
        if (p.part == part) triangles += p.triangles;
    int cardSegments = 4;  // the node's own default, unless the document says another
    if (const Json* node = find_model_node(json, name, nullptr, nullptr))
        if (node->contains("segments") && (*node)["segments"].is_number_integer())
            cardSegments = int(std::clamp<long long>((*node)["segments"].get<long long>(), 1, kModelHairMaxSegments));
    result["cards"] =
        obj({{"part", part}, {"triangles", triangles}, {"count", triangles / (2 * std::size_t(cardSegments))}});
    result["material"] = obj(
        {{"name", materialName}, {"texture", colorRel}, {"alphaMode", "clip"}, {"doubleSided", true}, {"hair", hair}});
    result["bytes"] = baked->bytes;
    Json steps = Json::array();
    if (!baked->warnings.empty()) result["warnings"] = baked->warnings;
    for (const std::string& w : baked->build.warnings) {
        if (!result.contains("warnings")) result["warnings"] = Json::array();
        result["warnings"].push_back(w);
    }
    if (triangles == 0)
        steps.push_back("No cards grew: `region` matched no face of the scalp. model.select {\"path\":\"" + rel +
                        "\",\"select\":\"faces\",\"where\":...} shows what a region matches.");
    if (leftFlow)
        steps.push_back("The material no longer uses the strand direction picture '" + flowRel +
                        "'. It was left in place (a MeshRenderer's normalMap or another material may use it): delete it "
                        "yourself when nothing does (assets.delete or remove the file).");
    if (withFlow) {
        result["flowMap"] = flowRel;
        steps.push_back("The strand direction picture is '" + flowRel +
                        "': set the MeshRenderer's normalMap to it, or the highlight runs across the strands (the hair "
                        "material's flowMap is on).");
    }

    // ---- the chain the cards follow ----
    if (!rigRel.empty() && triangles > 0) {
        Json rigArgs = Json::object({{"path", rigRel}, {"overwrite", overwrite}});
        CommandResult rr;
        if (chainExists) {
            rr = registry.call("rig.bake", rigArgs);
            if (!rr.ok)
                forward(rr, "The hair cards were baked, but the rig '" + rigRel + "' could not be baked again: ");
            result["rig"] = obj({{"path", rigRel}, {"chain", chainName}, {"kept", true}});
            steps.push_back("The rig already had the chain '" + chainName +
                            "' and keeps it (rig.remove_chain removes it to change its bones); it was baked again for "
                            "the new cards.");
        } else {
            rigArgs["part"] = part;
            rigArgs["name"] = chainName;
            rigArgs["from"] = chainFrom;
            rigArgs["segments"] = chainSegments;
            rigArgs["count"] = chainCount;
            rr = registry.call("rig.add_chain", rigArgs);
            if (!rr.ok)
                forward(rr, "The hair cards were baked, but the chain could not be added to '" + rigRel + "': ");
            if (rr.result.contains("chain") && rr.result["chain"].is_object())
                chainName = rr.result["chain"].value(
                    "name", chainName);  // rig.add_chain renames a chain the template already has
            Json rig = obj({{"path", rigRel}, {"chain", chainName}, {"kept", false}});
            if (rr.result.contains("chain")) rig["bones"] = rr.result["chain"].value("bones", Json::array());
            if (rr.result.contains("boneCount")) rig["boneCount"] = rr.result["boneCount"];
            if (rr.result.contains("bake")) rig["bake"] = rr.result["bake"];
            result["rig"] = rig;
        }
        steps.push_back("To make the hair swing, add SpringBones to the entity with the Animator: "
                        "{\"component\":\"SpringBones\",\"chains\":[{\"root\":\"" +
                        chainName + "\"}]}; the cards are weighted to the chain and to the head bone.");
    } else if (!rigRel.empty()) {
        steps.push_back("The rig was left as it is: no cards grew, so there is nothing to weight to a chain.");
    } else {
        steps.push_back("To make the hair move: rig.create for this model, then call model.hair_cards again with `rig` "
                        "(it adds the chain), then SpringBones.");
    }

    if (picture) {
        CommandResult pr = registry.call(
            "model.preview",
            obj({{"path", rel}, {"part", triangles > 0 ? Json(part) : Json()}, {"views", 4}, {"cell", 256}}));
        if (pr.ok && pr.result.is_object() && pr.result.contains("$image"))
            result["$image"] = pr.result["$image"];
        else if (!pr.ok) {
            if (!result.contains("warnings")) result["warnings"] = Json::array();
            result["warnings"].push_back("The preview picture could not be drawn: " +
                                         command_error_json(pr).value("message", std::string()));
        }
    }
    steps.push_back("model.edit {\"path\":\"" + rel + "\",\"op\":\"set\",\"target\":\"" + name +
                    "\",\"values\":{...}} changes the cards (density, width, clump, jitter...); call model.hair_cards "
                    "again with the same `name` to update them and the picture.");
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

void register_model_hair_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "model.hair_cards";
    info.category = "assets";
    info.readOnly = false;
    info.summary =
        "Grow hair cards on a model document: the hair_cards node, a strand texture, a hair material (alpha clip, "
        "double sided), a bake, and with a rig the chain of bones that makes them swing. Returns counts and a picture.";
    info.description =
        "Adds the `hair_cards` node of the model document at `path` (or, when a node with the id `name` is already "
        "there, changes its fields): flat strips grown on the faces `region` chooses, bent like the `guides` "
        "(curves from the root to the tip, in model space, metres). The scalp is the `scalp` node (an id) or, left "
        "out, everything in the document, which becomes the node's children. The cards are their own part `part` "
        "(default `name`). Draws the strand pictures with the engine's own generator (no image file needed, the same "
        "bytes for the same arguments), writes the base-colour one as <model>.<name>.png (grey strands tinted by "
        "`color`, their alpha cuts the cards' shape), and adds the material `material` (default `name`) to the "
        "document: `color`, that texture, the hair shading, alphaMode clip and doubleSided. Then it bakes the "
        "model. Details: MODELING_EDITING.md, \"Hair cards\"." FA_COMMAND_DETAILS
        "The strands run along v, so the highlight direction is turned 90 degrees (`hair.rotation`). With `rig` (the "
        ".rig.json of this model, rig.create makes one) it also adds a chain "
        "of bones for the part with rig.add_chain: `chains` of them (default one per guide, at most 6 by default, "
        "16 at most) of `chainSegments` bones each, starting at the bone `from` (default head), so the cards are "
        "weighted to those bones and to that bone only and follow the guides when SpringBones runs; a chain with "
        "that name that the rig already has is kept. With `flowMap` the strand direction picture is also written "
        "(<model>.<name>_flow.png) and the material uses it: set the MeshRenderer's normalMap to it. The result "
        "has the number of cards, the material, the chain's bones and a picture of the cards; the whole document "
        "is checked before anything is written. Example: "
        "{\"path\":\"assets/models/hero.model.json\",\"scalp\":\"head\","
        "\"region\":{\"by\":\"normal\",\"direction\":\"top\"},\"guides\":[[[0,1.9,0],[0,1.95,-0.1],[0,1.7,-0.2]]],"
        "\"density\":300,\"rig\":\"assets/models/hero.rig.json\"}";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"required", Json::array({"path"})},
         {"additionalProperties", false},
         {"properties",
          obj({{"path", prop("string", "The model document, project-relative, under assets/, ending in .model.json.")},
               {"region",
                prop("object", "The faces of the scalp the cards grow from: a face selection (model.select "
                               "tries one), e.g. {\"by\":\"normal\",\"direction\":\"top\"}. Required for new hair.")},
               {"guides",
                Json::object(
                    {{"type", "array"},
                     {"minItems", 1},
                     {"maxItems", 64},
                     {"items",
                      Json::object({{"type", "array"},
                                    {"minItems", 2},
                                    {"maxItems", 64},
                                    {"items", Json::object({{"type", "array"},
                                                            {"minItems", 3},
                                                            {"maxItems", 3},
                                                            {"items", Json::object({{"type", "number"}})}})}})},
                     {"description",
                      "The guide curves, each a list of [x, y, z] points from the root (on the scalp) to the "
                      "tip, in the space of the scalp, metres. Cards bend like the guides nearest to them; with `rig` "
                      "there is one chain per guide up to `chains`. Required for new hair."}})},
               {"density", num_prop("Cards per square metre of the region (the node's default 200).", 0.001, 1000000)},
               {"width", num_prop("Width of a card at its root, metres (the node's default 0.02).", 0.0001, 10)},
               {"widthTip", num_prop("Width at the tip, metres; 0 ends in a point (the node's default 0.005).", 0, 10)},
               {"segments", int_prop("Quads from the root to the tip of a card (the node's default 4).", 1, 16)},
               {"clump",
                num_prop("0..1: how much a card follows the nearest guide alone (the node's default 0.3).", 0, 1)},
               {"jitter",
                num_prop("0..1: per-card variation of length, lean and twist (the node's default 0.3).", 0, 1)},
               {"seed", int_prop("Chooses where the cards grow and, for the strand pictures, how the strands look; the "
                                 "same seed gives the same hair. Default 0.",
                                 0, 2000000000)},
               {"name", prop("string", "The id of the hair_cards node, a new one or the one to update; lowercase "
                                       "letters, digits and underscores. Default \"hair\".")},
               {"part",
                prop("string", "The part the cards become (the rig weights a part to its chain). Default: `name`.")},
               {"material", prop("string", "The key the hair material gets in the document's `materials`; replaced "
                                           "when it exists. Default: `name`.")},
               {"scalp", prop("string", "The id of the node the cards grow on (the head). Default: everything the "
                                        "document has. Used when the node is created.")},
               {"color", prop("array", "The hair colour [r, g, b] (0..1) that tints the grey strand picture. Default "
                                       "dark brown [0.28, 0.17, 0.09].")},
               {"strands",
                int_prop(
                    "Strands across one card in the texture, 1 to 512 and at most half of `textureSize`. Default 24.",
                    1, kHairTextureMaxStrands)},
               {"clumps",
                int_prop("Groups of neighbouring strands that share a bend and a tone, at most `strands`. Default 6.",
                         1, kHairTextureMaxStrands)},
               {"wobble", num_prop("0..1: how much the strands in the texture bend. Default 0.35.", 0, 1)},
               {"textureSize", int_prop("Pixels per side of the strand pictures, 8 to 2048. Default 256.",
                                        kHairTextureMinSize, kHairTextureMaxCommandSize)},
               {"flowMap",
                prop("boolean", "Also write the strand direction picture (<model>.<name>_flow.png) and use it as the "
                                "material's flow map. Until you set it as the MeshRenderer's normalMap the highlight "
                                "runs across the strands. Left out: what the material has now (false for new hair); "
                                "false stops using the command's old flow picture and leaves the file (nothing else is deleted).")},
               {"rig", prop("string", "The rig document (.rig.json) of this model: adds the chain of bones the cards "
                                      "follow when SpringBones runs.")},
               {"from", prop("string", "The rig bone the chain starts at. Default \"head\". Needs `rig`.")},
               {"chains",
                int_prop("Chains to add for the guides, 1 to 16. Default: one per guide, at most 6. Needs `rig`.", 1,
                         kHairMaxChains)},
               {"chainSegments",
                int_prop("Bones along one chain, 1 to 16. Default 4. Needs `rig`.", 1, kRigChainMaxSegments)},
               {"chainName", prop("string", "The chain's name (its bones are <name>_<n>_<segment> and SpringBones' "
                                            "`root`). Default: `part`. Needs `rig`.")},
               {"picture", prop("boolean", "Return a picture of the cards. Default true.")},
               {"overwrite",
                prop("boolean", "Replace a picture or .glb that exists and is not this command's own (a picture is its "
                                "own when the material `material` already uses it as its texture; a .glb is when a "
                                "model document baked it). Default false.")}})}});
    mark_paths(info.inputSchema, "write", {"path", "rig"});
    registry.add(info, [&registry, projectDir](const Json& args) {
        return model_hair_cards_command(registry, projectDir, args.is_null() ? Json::object() : args);
    });
    using namespace capability_sets;
    declare_command_capabilities(registry, {{"model.hair_cards", writes_project()}});
}

}  // namespace fa::assets_detail
