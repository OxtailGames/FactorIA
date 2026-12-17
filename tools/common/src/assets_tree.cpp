// tree.create: a model document with one `tree` node (docs/modeling/MODELING_SHAPES.md, "Trees") written from a preset, with the bark
// and leaf textures (assets.generate_texture), knobs for the sliders, the game-ready settings (a lower LOD for Foliage, a trunk
// collider), baked to a .glb and, on request, an impostor atlas.
#include <algorithm>
#include <cmath>
#include <filesystem>
#include <format>
#include <string>
#include <vector>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kCommand = "tree.create";

const std::vector<std::string> kPresets = {"oak", "conifer", "palm", "bush", "dead", "grass"};

[[noreturn]] void bad(const std::string& pointer, const std::string& what, const std::string& hint) {
    arg_error(kCommand, pointer, what, hint);
}

double round4(double v) { return std::round(v * 1.0e4) / 1.0e4; }

// What the grower's presets make when a field is left out (engine/scene/src/model_tree.cpp, preset_spec): the knobs start from these.
struct PresetInfo {
    double height, radiusRatio;
    bool trunk, leaves;
    double leafSize, leafDensity;
};

PresetInfo preset_info(const std::string& name) {
    if (name == "conifer") return {9, 1.0 / 32, true, true, 0.4, 5};
    if (name == "palm") return {7, 1.0 / 40, true, true, 2.4, 24};
    if (name == "bush") return {1.2, 1.0 / 70, false, true, 0.2, 22};
    if (name == "dead") return {5, 1.0 / 20, true, false, 0.3, 12};
    if (name == "grass") return {0.5, 0, false, true, 0.04, 36};
    return {6, 1.0 / 24, true, true, 0.3, 12};
}

Json number_knob(double def, double lo, double hi, double step, const std::string& doc) {
    return Json::object(
        {{"default", def}, {"min", std::min(lo, def)}, {"max", std::max(hi, def)}, {"step", step}, {"doc", doc}});
}

std::string stem_of(const std::string& rel) {
    const std::size_t slash = rel.rfind('/');
    return rel.substr(slash + 1, rel.size() - slash - 1 - std::string(kModelDocSuffix).size());
}

bool exists_rel(const std::string& projectDir, const std::string& rel) {
    std::error_code ec;
    return std::filesystem::exists(project_file(projectDir, rel), ec);
}

[[noreturn]] void rethrow(const CommandResult& r, const std::string& what) {
    throw CommandError(r.error.value("code", std::string("failed")), what + r.error.value("message", std::string()),
                       r.error.value("hint", std::string()));
}

Json tree_create_command(const CommandRegistry& registry, const std::string& projectDir, const Json& a) {
    check_arg_keys(kCommand, a, "", {"path", "preset", "seed", "height", "impostor", "overwrite", "dryRun"});
    if (!a.contains("path") || !a["path"].is_string())
        bad("/path", "missing: where to write the tree's model document.",
            "Example: {\"path\":\"assets/models/oak.model.json\",\"preset\":\"oak\"}.");
    auto norm = fs::normalize_checked(a["path"].get<std::string>());
    if (!norm.ok() || norm->empty() || !starts_with(*norm, "assets/") || !ends_with(to_lower(*norm), kModelDocSuffix))
        bad("/path", "'" + a["path"].get<std::string>() + "' is not a model document under assets/.",
            "Example: \"assets/models/oak.model.json\".");
    const std::string rel = *norm, name = stem_of(rel);
    std::string preset = "oak";
    if (a.contains("preset") && !a["preset"].is_null()) {
        if (!a["preset"].is_string() ||
            std::find(kPresets.begin(), kPresets.end(), a["preset"].get<std::string>()) == kPresets.end())
            bad("/preset", "is " + describe_json_value(a["preset"]) + ".",
                (a["preset"].is_string() ? did_you_mean(a["preset"].get<std::string>(), kPresets) + " "
                                         : std::string()) +
                    "Use one of " + join(kPresets, ", ") + ".");
        preset = a["preset"].get<std::string>();
    }
    const PresetInfo info = preset_info(preset);
    double seed = 1;
    if (a.contains("seed") && !a["seed"].is_null()) {
        if (!a["seed"].is_number() || !(a["seed"].get<double>() >= 0 && a["seed"].get<double>() <= 2147483647.0) ||
            a["seed"].get<double>() != std::floor(a["seed"].get<double>()))
            bad("/seed", "expected a whole number from 0 to 2147483647.",
                "The same seed gives the same tree; another seed gives another one.");
        seed = std::floor(a["seed"].get<double>());
    }
    const long long seedValue = static_cast<long long>(seed);
    double height = info.height;
    if (a.contains("height") && !a["height"].is_null()) {
        if (!a["height"].is_number() || !(a["height"].get<double>() >= 0.05 && a["height"].get<double>() <= 100))
            bad("/height", "expected a number of metres from 0.05 to 100.",
                "Left out, the preset's height is used (oak 6, conifer 9, palm 7, bush 1.2, dead 5, grass 0.5).");
        height = a["height"].get<double>();
    }
    const bool impostor = tooling_detail::arg_bool(a, "impostor", false),
               overwrite = tooling_detail::arg_bool(a, "overwrite", false),
               dryRun = tooling_detail::arg_bool(a, "dryRun", false);

    // ---- the files ----
    const std::string folder = rel.substr(0, rel.rfind('/') + 1);
    const std::string barkTex = "assets/textures/" + name + "_bark.png",
                      leafTex = "assets/textures/" + name + "_leaf.png";
    const std::string glb = folder + name + ".glb", lod1 = folder + name + ".lod1.glb";
    // Every file this command (and the bake it runs) writes, checked before the first one is: a leftover .glb must not let the
    // textures and the document be written and the bake fail afterwards.
    const std::string stem = folder + name;
    std::vector<std::string> planned = {rel};
    if (preset != "grass") planned.push_back(barkTex);
    if (info.leaves) planned.push_back(leafTex);
    planned.push_back(glb);
    planned.push_back(lod1);
    planned.push_back(stem + ".prefab.json");
    if (impostor)
        for (const std::string& s : {stem, stem + ".lod1"})
            for (const char* suffix : {".impostor.json", ".impostor.png", ".impostor.normal.png"})
                planned.push_back(s + suffix);
    std::vector<std::string> existing;
    for (const std::string& f : planned)
        if (exists_rel(projectDir, f)) existing.push_back(f);
    if (!existing.empty() && !overwrite && !dryRun)
        fail("exists", "These files are already there: " + join(existing, ", ") + ".",
             "Pass overwrite: true to replace them, or give another `path`.");

    // ---- the document ----
    const double radius = std::clamp(round4(height * info.radiusRatio), 0.002, 10.0);
    Json knobs = Json::object();
    Json node = Json::object({{"op", "tree"}, {"id", "tree"}, {"preset", preset}});
    knobs["seed"] = Json::object({{"default", seedValue},
                                  {"min", 0},
                                  {"max", std::max(seedValue, 9999LL)},
                                  {"step", 1},
                                  {"doc", "Picks the shapes: another seed grows another tree of the same kind."}});
    node["seed"] = Json::object({{"$knob", "seed"}});
    // each knob stays inside the limits of the tree field it drives (engine/scene/src/model_tree.cpp), so a slider never makes
    // an invalid document
    knobs["height"] = number_knob(std::clamp(round4(height), 0.05, 200.0), std::max(round4(height * 0.5), 0.05),
                                  std::min(round4(height * 2), 200.0), round4(height / 50),
                                  "Height of the trunk in metres (the crown comes on top).");
    node["height"] = Json::object({{"$knob", "height"}});
    if (info.trunk) {
        knobs["trunkRadius"] =
            number_knob(radius, std::max(round4(radius * 0.5), 0.002), std::min(round4(radius * 2), 10.0),
                        std::max(round4(radius / 20), 0.0001), "Radius of the trunk at the ground in metres.");
        node["trunkRadius"] = Json::object({{"$knob", "trunkRadius"}});
    }
    if (preset != "grass") {
        knobs["detail"] =
            number_knob(8, 4, 12, 1, "Pieces along the trunk and each branch: more is smoother and heavier.");
        node["segments"] = Json::object({{"$knob", "detail"}});
    }
    if (info.leaves) {
        knobs["leafSize"] = number_knob(info.leafSize, std::max(round4(info.leafSize * 0.5), 0.01),
                                        std::min(round4(info.leafSize * 2), 5.0), round4(info.leafSize / 20),
                                        "Side of a leaf card in metres (a frond or blade: its length or width).");
        knobs["leafDensity"] = number_knob(info.leafDensity, round4(info.leafDensity * 0.4),
                                           std::min(round4(info.leafDensity * 1.5), 400.0), 0.5,
                                           "Leaves per metre of thin branch (fronds and blades: their count).");
        node["leaves"] = Json::object({{"size", Json::object({{"$knob", "leafSize"}})},
                                       {"density", Json::object({{"$knob", "leafDensity"}})},
                                       {"material", "leaf"}});
    }
    Json materials = Json::object();
    if (preset != "grass") {
        materials["bark"] = Json::object({{"texture", barkTex}, {"roughness", 0.9}});
        node["barkMaterial"] = "bark";
    }
    if (info.leaves)
        materials["leaf"] = Json::object({{"texture", leafTex},
                                          {"alphaMode", "clip"},
                                          {"alphaCutoff", 0.5},
                                          {"doubleSided", true},
                                          {"roughness", 0.7},
                                          {"leaf", Json::object({{"transmission", 0.6}, {"falloff", 2}})}});
    // The grower puts the foot of the trunk at y = 0 already, so the origin stays where it is. Foliage draws only ONE lower level,
    // `<name>.lod1.glb` (docs/BIG_WORLDS_TERRAIN.md, "Foliage"); the collider is the trunk's only, so the crown does not block.
    Json lods = Json::array({Json::object({{"ratio", 0.3}, {"distance", round4(std::max(height * 6, 8.0))}})});
    Json gameReady = Json::object({{"origin", "keep"}, {"merge", true}, {"lods", lods}});
    if (preset != "bush" && preset != "grass")
        gameReady["collider"] = Json::object({{"shape", "capsule"}, {"part", "trunk"}});
    Json json = Json::object({{"format", "factoria.model/1"},
                              {"doc", "A " + preset + " tree made by tree.create. The knobs are its sliders."},
                              {"knobs", knobs},
                              {"materials", materials},
                              {"gameReady", gameReady},
                              {"nodes", Json::array({node})}});
    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(json, rel, &issues);
    if (!doc.ok()) {
        Json list = Json::array();
        for (const ModelIssue& i : issues)
            list.push_back(Json::object({{"pointer", i.pointer}, {"message", i.message}, {"hint", i.hint}}));
        throw CommandError("invalid_document", "The tree document is not valid: " + doc.error().message,
                           "Change `height` or `seed`.", Json::object({{"path", rel}, {"issues", list}}));
    }

    // The tree is grown now, before a file is written: a height that makes more leaves or branches than one node may fail here
    // with the field to lower and leaves the project as it was.
    if (auto grown = evaluate_model(*doc); !grown.ok())
        throw CommandError("invalid_document", "The tree cannot be made: " + grown.error().message,
                           grown.error().hint.empty() ? "Lower `height`, or use another `preset`." : grown.error().hint,
                           Json::object({{"path", rel}}));

    Json result = Json::object({{"document", rel}, {"preset", preset}, {"seed", seedValue}});
    if (dryRun) {
        result["dryRun"] = true;
        Json would = Json::array();
        for (const std::string& f : planned) would.push_back(f);
        result["wouldWrite"] = would;
        Json conflicts = Json::array();
        for (const std::string& f : existing) conflicts.push_back(f);
        result["conflicts"] = conflicts;  // files already there: a real run needs overwrite: true (and replaces them)
        result["nextSteps"] =
            Json::array({existing.empty() || overwrite ? "Call again without dryRun to write and bake the tree."
                                                       : "These files are already there (see `conflicts`): pass "
                                                         "overwrite: true to replace them, or give another "
                                                         "`path`."});
        return result;
    }

    // ---- write: textures, document ----
    auto texture = [&](const std::string& path, const char* presetName) {
        Json args = Json::object({{"path", path},
                                  {"preset", presetName},
                                  {"width", 512},
                                  {"height", 512},
                                  {"seed", seedValue % 1000000},
                                  {"overwrite", overwrite}});
        CommandResult r = registry.call("assets.generate_texture", args);
        if (!r.ok) rethrow(r, "assets.generate_texture for '" + path + "': ");
    };
    if (materials.contains("bark")) texture(barkTex, "bark");
    if (info.leaves) texture(leafTex, preset == "grass" ? "grass" : "leaf");
    std::string err;
    if (!tooling_detail::write_file(project_write_file(projectDir, rel), dump_json(json), &err))
        fail("failed", "Cannot write '" + rel + "': " + err, "Check that the folder is writable.");

    // ---- bake ----
    auto baked = bake_model_document(projectDir, rel, {false, overwrite});
    if (!baked.ok())
        fail("failed", "The document " + rel + " was written but did not bake: " + baked.error().message,
             baked.error().hint.empty() ? "Run model.bake {\"path\":\"" + rel + "\"} after fixing it."
                                        : baked.error().hint);
    Json trees = Json::array();
    for (const ModelTreeReport& t : baked->build.trees)
        trees.push_back(Json::object({{"branches", t.branches},
                                      {"twigs", t.twigs},
                                      {"roots", t.roots},
                                      {"leaves", t.leaves},
                                      {"triangles", t.triangles}}));
    result["trees"] = trees;
    Json warnings = Json::array();
    for (const std::string& w : baked->warnings) warnings.push_back(w);

    if (impostor) {
        auto bake_impostor = [&](const std::string& model) {
            return registry.call("model.bake_impostor", Json::object({{"model", model},
                                                                      {"views", 12},
                                                                      {"resolution", 1536},
                                                                      {"mode", "hemiOctahedral"},
                                                                      {"overwrite", overwrite}}));
        };
        CommandResult r = bake_impostor(baked->output);
        // too many triangles to draw from every direction: the impostor is the picture from afar, so the lower level serves
        if (!r.ok && r.error.value("code", std::string()) == "too_heavy" && exists_rel(projectDir, lod1))
            r = bake_impostor(lod1);
        if (!r.ok)
            warnings.push_back("The impostor was not baked: " + r.error.value("message", std::string()) +
                               " Run model.bake_impostor on the model by hand.");
    }

    // ---- what exists ----
    Json files = Json::array();
    auto add = [&](const std::string& f, const char* kind) {
        if (exists_rel(projectDir, f)) files.push_back(Json::object({{"path", f}, {"kind", kind}}));
    };
    add(rel, "document");
    add(barkTex, "texture");
    add(leafTex, "texture");
    add(baked->output, "model");
    for (const std::string& f : baked->extras) {
        const bool isLod = f.find(".lod") != std::string::npos;
        add(f, isLod ? "lod" : f.find("collider") != std::string::npos ? "collider" : "prefab");
    }
    if (impostor) {
        const std::string outStem = baked->output.substr(0, baked->output.size() - 4);
        for (const std::string& stemTry : {outStem, outStem + ".lod1"}) {
            add(stemTry + ".impostor.json", "impostor");
            add(stemTry + ".impostor.png", "impostor");
            add(stemTry + ".impostor.normal.png", "impostor");
        }
    }
    result["files"] = files;
    result["collider"] =
        gameReady.contains("collider") ? "capsule of the trunk part (in the document's gameReady)" : "none";
    if (!warnings.empty()) result["warnings"] = warnings;
    result["nextSteps"] = Json::array(
        {"Put \"" + baked->output + "\" in a Foliage's `meshes` (or a MeshRenderer): Foliage draws `" + lod1 +
             "` beyond its lodDistance, and only that one lower level.",
         "Change the knobs (model.edit op knob, or the editor's sliders) and run model.bake again, or draw a forest: "
         "model.variants {\"path\":\"" +
             rel + "\"}."});
    return result;
}

Json prop(const char* type, const std::string& what) { return Json::object({{"type", type}, {"description", what}}); }

}  // namespace

void register_tree_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = false;
    info.summary =
        "Make a tree, bush, palm, dead tree or grass tuft: a model document with a `tree` node, knobs, bark and leaf "
        "textures, LOD and trunk collider, baked to a .glb.";
    info.description =
        "Writes <path> (a .model.json under assets/) with one `tree` node of the chosen `preset` (oak, conifer, palm, "
        "bush, "
        "dead, grass) and slider knobs (seed, height, trunkRadius, detail, leafSize, leafDensity), the bark and leaf "
        "textures, a double-sided clipped leaf material with leaf light, one lower level `<name>.lod1.glb` and a trunk "
        "capsule collider; then bakes it (and, with `impostor`, the impostor atlas). The result lists the files that "
        "exist. "
        "Example: {\"path\":\"assets/models/oak.model.json\",\"preset\":\"oak\",\"seed\":7}" FA_COMMAND_DETAILS
        "Textures: <name>_bark.png and <name>_leaf.png (assets.generate_texture presets bark, leaf, grass). "
        "`gameReady`: the "
        "lower level keeps 30% of the triangles; the collider is the `trunk` part's capsule (none for bush and grass). "
        "The "
        "impostor is model.bake_impostor with 12 views, hemiOctahedral. Foliage uses only ONE lower level, "
        "`<name>.lod1.glb`, from its lodDistance (docs/BIG_WORLDS_TERRAIN.md, \"Foliage\"); the decimation of leaf "
        "cards is "
        "rough, so for a better lower level bake another document with fewer leaves (docs/modeling/MODELING_SHAPES.md, "
        "\"Trees\"). Existing files are replaced only with overwrite true; dryRun checks everything and writes "
        "nothing: "
        "`wouldWrite` lists every file a real run writes (the document, the textures, the .glb, the .lod1.glb, the "
        "prefab and, with "
        "`impostor`, the atlas files) and `conflicts` those of them that are already there (a real run needs overwrite "
        "true then). The document is an ordinary model document: edit its `tree` node "
        "for "
        "more fields (levels, leaves, roots), model.info {} lists them.";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"additionalProperties", false},
         {"required", Json::array({"path"})},
         {"properties",
          Json::object(
              {{"path", Json::object({{"type", "string"},
                                      {"x-fa-path", "write"},
                                      {"description", "The model document to write, project-relative, under assets/, "
                                                      "ending in .model.json."}})},
               {"preset", Json::object({{"type", "string"},
                                        {"enum", Json::array({"oak", "conifer", "palm", "bush", "dead", "grass"})},
                                        {"default", "oak"},
                                        {"description", "The kind of plant."}})},
               {"seed", Json::object({{"type", "integer"},
                                      {"minimum", 0},
                                      {"maximum", 2147483647},
                                      {"default", 1},
                                      {"description", "Picks the shapes: the same seed gives the same tree."}})},
               {"height", Json::object({{"type", "number"},
                                        {"minimum", 0.05},
                                        {"maximum", 100},
                                        {"description", "Height in metres. Left out: the preset's (oak 6, conifer 9, "
                                                        "palm 7, bush 1.2, dead 5, grass 0.5)."}})},
               {"impostor", prop("boolean", "Also bake an impostor atlas (model.bake_impostor). Default false.")},
               {"overwrite",
                prop("boolean", "Replace the document, the textures and the baked files of an earlier run.")},
               {"dryRun",
                prop("boolean", "Check everything and list the files that would be written; write nothing.")}})}});
    registry.add(info, [&registry, projectDir](const Json& args) {
        return tree_create_command(registry, projectDir, args.is_null() ? Json::object() : args);
    });
    using namespace capability_sets;
    declare_command_capabilities(registry, {{kCommand, writes_project()}});
}

}  // namespace fa::assets_detail
