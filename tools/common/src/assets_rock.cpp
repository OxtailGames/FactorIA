// rock.create_set: a family of rocks for a Foliage (docs/modeling/MODELING_SHAPES.md, "Rocks and rock sets"). For each kind (boulder, stone,
// gravel) it writes ONE model kit, an `sdf` node of lumps with seeded noise and strata whose size, proportions, roughness, noise seed and
// wear are knobs, draws `count` sets of knob values from the seed with the logic of model.variants, writes each as its own *.model.json
// and bakes it with a LOD1 file named the way Foliage looks for it (<name>.lod1.glb). The result carries the `meshes` list of a ScatterRule.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <filesystem>
#include <format>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/model_doc.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/model_variants.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kCommand = "rock.create_set";
constexpr int kMaxMeshes = 16;  // what a ScatterRule / Foliage takes

[[noreturn]] void bad(const std::string& pointer, const std::string& what, const std::string& hint) {
    arg_error(kCommand, pointer, what, hint);
}

struct Kind {
    const char* name;
    double sizeMin, sizeMax;  // longest dimension in metres
    double weight;            // default share in the scatter list, per mesh
    int triangles;            // target triangles of the full mesh
    bool strata;
    const char* what;
};
constexpr Kind kKinds[] = {{"boulder", 1.0, 2.2, 1, 1500, true, "a big rock with layers worn back into ledges"},
                           {"stone", 0.3, 0.7, 3, 600, true, "a rock a character steps over, with fewer layers"},
                           {"gravel", 0.05, 0.15, 6, 160, false, "a pebble: rounded, with the pebbles texture"}};

const Kind* find_kind(const std::string& name) {
    for (const Kind& k : kKinds)
        if (name == k.name) return &k;
    return nullptr;
}

std::vector<std::string> kind_names() {
    std::vector<std::string> out;
    for (const Kind& k : kKinds) out.push_back(k.name);
    return out;
}

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

// A knob of the kit: number between lo and hi, default in the middle.
Json knob(double lo, double hi, const std::string& doc, double step = 0) {
    Json k = Json::object({{"default", round3((lo + hi) / 2)}, {"min", round3(lo)}, {"max", round3(hi)}, {"doc", doc}});
    if (step > 0) k["step"] = step;
    return k;
}

Json knob_ref(const char* name, double scale = 1) {
    Json r = Json::object({{"$knob", name}});
    if (scale != 1) r["scale"] = round3(scale);
    return r;
}

// The kit of one kind: the same document for every rock of the kind; the knobs make them differ.
Json kit_document(const Kind& k, double sizeMin, double sizeMax, const std::string& textureRel, bool texture) {
    const double mid = (sizeMin + sizeMax) / 2;
    const double rMin = sizeMin / 2, rMax = sizeMax / 2;  // radii of the long side
    Json knobs = Json::object(
        {{"width", knob(rMin, rMax, "Radius along X in metres: the rock's length.")},
         {"height", knob(0.4 * rMin, 0.8 * rMax, "Radius along Y in metres: half the height of the rock.")},
         {"depth", knob(0.6 * rMin, 0.95 * rMax, "Radius along Z in metres.")},
         {"roughness", knob(0.02 * mid, 0.05 * mid, "How far the noise moves the surface, metres.")},
         {"seed", knob(0, 9999, "Chooses the noise pattern: another number is another rock.", 1)}});
    knobs["seed"]["default"] = 5000;
    Json sdf = Json::object({{"op", "sdf"},
                             {"id", "rock"},
                             {"part", "rock"},
                             {"material", texture ? "pebble" : "rock"},
                             {"quality", "normal"},
                             {"targetTriangles", k.triangles},
                             {"noiseAmplitude", knob_ref("roughness")},
                             {"noiseFrequency", round3(2.5 / mid)},
                             {"noiseOctaves", 3},
                             {"noiseSeed", knob_ref("seed")}});
    const double smooth = round3(0.25 * mid * 0.5);
    Json children = Json::array();
    children.push_back(
        Json::object({{"op", "sdf_ellipsoid"},
                      {"id", "base"},
                      {"radii", Json::array({knob_ref("width"), knob_ref("height"), knob_ref("depth")})}}));
    children.push_back(Json::object(
        {{"op", "sdf_ellipsoid"},
         {"id", "lump"},
         {"radii", Json::array({knob_ref("width", 0.6), knob_ref("height", 0.75), knob_ref("depth", 0.6)})},
         {"position", Json::array({knob_ref("width", 0.35), knob_ref("height", 0.3), knob_ref("depth", 0.1)})},
         {"rotation", Json::array({0, 30, 0})},
         {"smooth", smooth}}));
    if (k.strata && std::string(k.name) == "boulder")
        children.push_back(Json::object(
            {{"op", "sdf_ellipsoid"},
             {"id", "shoulder"},
             {"radii", Json::array({knob_ref("width", 0.45), knob_ref("height", 0.6), knob_ref("depth", 0.5)})},
             {"position", Json::array({knob_ref("width", -0.4), knob_ref("height", 0.2), knob_ref("depth", -0.25)})},
             {"smooth", smooth}}));
    sdf["children"] = children;
    if (k.strata) {
        knobs["wear"] =
            knob(0.03 * mid, 0.08 * mid, "How far the soft layers are worn back from the hard ones, metres.");
        const double hm = 0.6 * (0.4 * rMin + 0.8 * rMax) / 2 * 1.4;  // about the middle height radius
        auto layer = [&](double at, const char* color, double hardness, double erosion) {
            return Json::object(
                {{"height", round3(at * hm)}, {"color", color}, {"hardness", hardness}, {"erosion", erosion}});
        };
        sdf["strata"] = Json::array({layer(-0.55, "#8d8374", 0.9, 0.3), layer(-0.2, "#6d6558", 0.2, 0.9),
                                     layer(0.15, "#a39a88", 0.85, 0.4), layer(0.5, "#7a7164", 0.35, 0.8)});
        sdf["strataDepth"] = knob_ref("wear");
    }
    Json materials = Json::object();
    if (texture)
        materials["pebble"] =
            Json::object({{"color", Json::array({0.85, 0.83, 0.8, 1})}, {"texture", textureRel}, {"roughness", 0.95}});
    else
        materials["rock"] = Json::object({{"color", Json::array({0.72, 0.7, 0.66, 1})}, {"roughness", 0.95}});
    return Json::object({{"format", kModelDocFormat},
                         {"doc", std::string("A ") + k.name + " (" + k.what +
                                     "), made by rock.create_set. Every rock of the set is this kit with other "
                                     "knob values."},
                         {"knobs", knobs},
                         {"materials", materials},
                         {"gameReady", Json::object({{"origin", "bottom_center"},
                                                     {"lods", Json::array({Json::object({{"ratio", 0.3}})})}})},
                         {"nodes", Json::array({sdf})}});
}

struct Request {
    std::string folder;
    std::vector<const Kind*> kinds;
    int count = 4;
    std::uint64_t seed = 1;
    std::map<std::string, std::pair<double, double>> sizes;
    std::map<std::string, double> weights;
    bool texture = true, dryRun = false, overwrite = false, bake = true;
};

bool whole_in(const Json& v, double lo, double hi, long long& out) {
    if (!v.is_number()) return false;
    const double d = v.get<double>();
    if (!(d >= lo && d <= hi) || d != std::floor(d)) return false;
    out = static_cast<long long>(d);
    return true;
}

Request read_request(const Json& a) {
    check_arg_keys(kCommand, a, "",
                   {"path", "kinds", "count", "seed", "sizes", "weights", "texture", "bake", "dryRun", "overwrite"});
    Request r;
    if (!a.contains("path") || !a["path"].is_string())
        bad("/path", "missing: the folder the rocks go in.",
            "Example: "
            "{\"path\":\"assets/models/rocks\",\"kinds\":[\"boulder\",\"stone\",\"gravel\"],\"count\":3,\"seed\":5}.");
    auto norm = fs::normalize_checked(a["path"].get<std::string>());
    if (!norm.ok() || norm->empty() || !starts_with(*norm, "assets/") || ends_with(to_lower(*norm), ".json") ||
        ends_with(to_lower(*norm), ".glb"))
        bad("/path", "'" + a["path"].get<std::string>() + "' is not a folder under assets/.",
            "Example: \"assets/models/rocks\". The files are <kind>_<n>.model.json, .glb and .lod1.glb in it.");
    r.folder = *norm;
    while (r.folder.size() > 1 && r.folder.back() == '/') r.folder.pop_back();

    std::vector<std::string> names = {"boulder"};
    if (a.contains("kinds") && !a["kinds"].is_null()) {
        names.clear();
        if (a["kinds"].is_string())
            names.push_back(a["kinds"].get<std::string>());
        else if (a["kinds"].is_array())
            for (std::size_t i = 0; i < a["kinds"].size(); ++i) {
                if (!a["kinds"][i].is_string())
                    bad("/kinds/" + std::to_string(i), "expected a kind name (text).",
                        "One of: boulder, stone, gravel.");
                names.push_back(a["kinds"][i].get<std::string>());
            }
        else
            bad("/kinds", "expected a kind or a list of kinds.", "Example: [\"boulder\", \"gravel\"].");
        if (names.empty()) bad("/kinds", "the list is empty.", "Name at least one of: boulder, stone, gravel.");
    }
    for (std::size_t i = 0; i < names.size(); ++i) {
        const Kind* k = find_kind(names[i]);
        if (!k)
            bad("/kinds/" + std::to_string(i), "unknown kind '" + names[i] + "'.",
                did_you_mean(names[i], kind_names()) + " Kinds: boulder, stone, gravel.");
        if (std::find(r.kinds.begin(), r.kinds.end(), k) != r.kinds.end())
            bad("/kinds/" + std::to_string(i), "'" + names[i] + "' is listed twice.",
                "List each kind once; `count` is per kind.");
        r.kinds.push_back(k);
    }
    long long n = 0;
    if (a.contains("count") && !a["count"].is_null()) {
        if (!whole_in(a["count"], 1, kMaxMeshes, n))
            bad("/count", std::format("expected a whole number from 1 to {}.", kMaxMeshes),
                "It is the number of rocks of each kind; a Foliage takes at most 16 meshes in all.");
        r.count = int(n);
    }
    if (std::size_t(r.count) * r.kinds.size() > std::size_t(kMaxMeshes))
        bad("/count",
            std::format("{} rocks of {} kind(s) make {} meshes, and a Foliage takes at most {}.", r.count,
                        r.kinds.size(), r.count * int(r.kinds.size()), kMaxMeshes),
            "Lower `count` or name fewer kinds; call again with another folder for more sets.");
    if (a.contains("seed") && !a["seed"].is_null()) {
        if (!whole_in(a["seed"], 0, 4294967295.0, n))
            bad("/seed", "expected a whole number from 0 to 4294967295.", "The same seed always gives the same rocks.");
        r.seed = std::uint64_t(n);
    }
    // `sizes` and `weights` name kinds that are made: one that is not in `kinds` would be dropped without a word
    auto require_made = [&](const char* field, const std::string& key) {
        if (std::any_of(r.kinds.begin(), r.kinds.end(), [&](const Kind* k) { return key == k->name; })) return;
        std::string made;
        for (const Kind* k : r.kinds) made += (made.empty() ? "" : ", ") + std::string(k->name);
        bad(std::string("/") + field + "/" + key,
            "'" + key + "' is not one of the `kinds` this call makes (" + made + ").",
            "Add \"" + key + "\" to `kinds`, or remove it from `" + field + "`.");
    };
    for (const Kind* k : r.kinds) r.sizes[k->name] = {k->sizeMin, k->sizeMax};
    if (a.contains("sizes") && !a["sizes"].is_null()) {
        if (!a["sizes"].is_object())
            bad("/sizes", "expected an object {kind: [min, max]}.",
                "Example: {\"boulder\": [1.5, 3]} (metres, longest side).");
        for (auto it = a["sizes"].begin(); it != a["sizes"].end(); ++it) {
            const Kind* k = find_kind(it.key());
            if (!k) bad("/sizes/" + it.key(), "unknown kind '" + it.key() + "'.", did_you_mean(it.key(), kind_names()));
            require_made("sizes", it.key());
            const Json& v = it.value();
            if (!v.is_array() || v.size() != 2 || !v[0].is_number() || !v[1].is_number())
                bad("/sizes/" + it.key(), "expected [min, max], two numbers.", "Example: [1.5, 3].");
            const double lo = v[0].get<double>(), hi = v[1].get<double>();
            if (!(lo >= 0.02 && hi <= 30 && lo < hi))
                bad("/sizes/" + it.key(),
                    std::format("[{:g}, {:g}] is not a range with 0.02 <= min < max <= 30.", lo, hi),
                    "The numbers are the longest side of the rock in metres.");
            r.sizes[k->name] = {lo, hi};
        }
    }
    for (const Kind* k : r.kinds) r.weights[k->name] = k->weight;
    if (a.contains("weights") && !a["weights"].is_null()) {
        if (!a["weights"].is_object())
            bad("/weights", "expected an object {kind: number}.", "Example: {\"boulder\": 1, \"gravel\": 8}.");
        for (auto it = a["weights"].begin(); it != a["weights"].end(); ++it) {
            if (!find_kind(it.key()))
                bad("/weights/" + it.key(), "unknown kind '" + it.key() + "'.", did_you_mean(it.key(), kind_names()));
            require_made("weights", it.key());
            if (!it.value().is_number() || !(it.value().get<double>() > 0) || it.value().get<double>() > 1000)
                bad("/weights/" + it.key(), "expected a number above 0 (at most 1000).",
                    "The chance of each mesh of this kind in the ScatterRule, relative to the others.");
            r.weights[it.key()] = it.value().get<double>();
        }
    }
    r.texture = tooling_detail::arg_bool(a, "texture", true);
    r.bake = tooling_detail::arg_bool(a, "bake", true);
    r.dryRun = tooling_detail::arg_bool(a, "dryRun", false);
    r.overwrite = tooling_detail::arg_bool(a, "overwrite", false);
    return r;
}

Json rock_create_set(const std::string& projectDir, const Json& a) {
    const Request req = read_request(a);
    const std::string textureRel = req.folder + "/pebbles.png";
    struct Planned {
        const Kind* kind;
        int n;
        std::string document;
        ModelKnobValues values;
        Json json;
    };
    std::vector<Planned> planned;
    std::vector<std::string> warnings;
    std::uint64_t kindIndex = 0;
    bool needTexture = false;
    for (const Kind* k : req.kinds) {
        const auto [lo, hi] = req.sizes.at(k->name);
        const bool textured = req.texture && std::string(k->name) == "gravel";
        needTexture = needTexture || textured;
        const Json kit = kit_document(*k, lo, hi, textureRel, textured);
        std::vector<ModelIssue> issues;
        auto doc = parse_model_doc(kit, req.folder + "/" + k->name + kModelDocSuffix, &issues);
        if (!doc.ok())
            fail("failed",
                 std::string("internal: the ") + k->name + " kit is not a valid document: " + doc.error().message,
                 "Report this: the template of rock.create_set needs fixing.");
        ModelVariantRequest vr;
        vr.count = req.count;
        vr.seed = req.seed * 7919 + kindIndex++;
        auto drawn = draw_model_variants(*doc, vr, warnings);
        if (!drawn.ok()) fail("failed", std::string(kCommand) + ": " + drawn.error().message, drawn.error().hint);
        for (std::size_t i = 0; i < drawn->size(); ++i) {
            Planned p;
            p.kind = k;
            p.n = int(i) + 1;
            p.document = std::format("{}/{}_{}{}", req.folder, k->name, p.n, kModelDocSuffix);
            p.values = (*drawn)[i];
            p.json = model_variant_document(kit, p.values);
            std::vector<ModelIssue> variantIssues;
            auto check = parse_model_doc(p.json, p.document, &variantIssues);
            if (!check.ok())
                fail("failed",
                     "The " + std::string(k->name) + " " + std::to_string(p.n) +
                         " is not a valid document: " + check.error().message,
                     "Narrow `sizes`.");
            planned.push_back(std::move(p));
        }
    }
    // every file the run writes (the document, and with `bake` the .glb, the LOD1 and the prefab), so a leftover .glb is found now
    // and not after the documents are written
    auto stem_of = [](const std::string& document) {
        return document.substr(0, document.size() - std::string(kModelDocSuffix).size());
    };
    std::vector<std::string> existing;
    for (const Planned& p : planned) {
        std::error_code ec;
        std::vector<std::string> outputs = {p.document};
        if (req.bake)
            for (const char* suffix : {".glb", ".lod1.glb", ".prefab.json"})
                outputs.push_back(stem_of(p.document) + suffix);
        for (const std::string& f : outputs)
            if (std::filesystem::exists(project_file(projectDir, f), ec)) existing.push_back(f);
    }
    if (!existing.empty() && !req.overwrite && !req.dryRun)
        fail("exists",
             std::to_string(existing.size()) + " file(s) of an earlier run are there: " + join(existing, ", ") + ".",
             "Pass overwrite: true to replace them, or another `path` for a second set.");

    Json textureInfo;
    bool textureMade = false;
    if (needTexture && !req.dryRun) {
        std::error_code ec;
        const bool have = std::filesystem::exists(project_file(projectDir, textureRel), ec);
        if (!have || req.overwrite) {
            CommandRegistry local;
            register_texture_command(local, projectDir);
            CommandResult t = local.call("assets.generate_texture", Json::object({{"path", textureRel},
                                                                                  {"preset", "pebbles"},
                                                                                  {"width", 256},
                                                                                  {"height", 256},
                                                                                  {"tileable", true},
                                                                                  {"seed", int(req.seed % 100000)},
                                                                                  {"overwrite", true}}));
            if (!t.ok)
                fail("failed", "The pebbles texture could not be made: " + t.error.value("message", std::string()),
                     t.error.value("hint", std::string()));
        }
        textureInfo = textureRel;
        textureMade = !have || req.overwrite;
    }

    Json files = Json::array(), meshes = Json::array();
    for (const Planned& p : planned) {
        Json item = Json::object({{"kind", p.kind->name}, {"n", p.n}, {"document", p.document}});
        Json knobsJson = Json::object();
        for (const auto& [name, value] : p.values) knobsJson[name] = value;
        item["knobs"] = knobsJson;
        const std::string glb = stem_of(p.document) + ".glb";
        const std::string lod = glb.substr(0, glb.size() - 4) + ".lod1.glb";
        item["mesh"] = glb;
        item["lod1"] = lod;
        if (req.bake)
            item["prefab"] = stem_of(p.document) +
                             ".prefab.json";  // the bake writes it: the MeshRenderer, its LODs and the collider
        if (!req.dryRun) {
            std::string err;
            if (!tooling_detail::write_file(project_write_file(projectDir, p.document), dump_json(p.json), &err))
                fail("failed", "Cannot write '" + p.document + "': " + err, "Check that the folder is writable.");
            if (req.bake) {
                auto b = bake_model_document(projectDir, p.document, {false, req.overwrite});
                if (!b.ok())
                    fail("failed", "The document " + p.document + " was written but did not bake: " + b.error().message,
                         b.error().hint.empty() ? "model.info {\"path\":\"" + p.document + "\"} lists what is wrong."
                                                : b.error().hint);
                item["triangles"] = b->build.stats.triangles;
                item["files"] = b->extras;
                if (std::find(b->extras.begin(), b->extras.end(), lod) == b->extras.end())
                    warnings.push_back(
                        lod +
                        " was not written: the document's gameReady has no LOD1 (the mesh is too small to simplify?).");
            }
        }
        files.push_back(item);
        meshes.push_back(Json::object({{"mesh", glb}, {"weight", req.weights.at(p.kind->name)}}));
    }
    if (!req.bake)
        warnings.push_back("bake is false: the .glb files are not made until model.bake runs (or factoria export).");

    Json result = Json::object({{"folder", req.folder},
                                {"seed", req.seed},
                                {"count", planned.size()},
                                {"files", files},
                                {"meshes", meshes},
                                {"scatterRule", Json::object({{"meshes", meshes}})}});
    if (!textureInfo.is_null()) {
        result["texture"] = textureInfo;
        result["textureWritten"] =
            textureMade;  // true: pebbles.png was made now (with overwrite, an existing one is replaced)
    }
    if (req.dryRun) {
        result["dryRun"] = true;
        Json conflicts = Json::array();
        for (const std::string& f : existing) conflicts.push_back(f);
        result["conflicts"] = conflicts;  // already there: a real run needs overwrite: true (and replaces them)
    }
    if (!warnings.empty()) result["warnings"] = warnings;
    Json steps = Json::array();
    if (req.dryRun)
        steps.push_back(
            existing.empty() || req.overwrite
                ? "Call again without dryRun to write and bake the rocks."
                : "Files of an earlier run are there (see `conflicts`): pass overwrite: true to replace them, or give "
                  "another `path`, then call again without dryRun.");
    else
        steps.push_back(
            "Put `meshes` in the `scatterRule.meshes` of a Foliage (entity.set_component), then foliage.scatter. "
            "Foliage draws <name>.lod1.glb beyond `lodDistance` by itself.");
    steps.push_back("The documents are ordinary kits: model.preview shows a rock, model.edit changes a knob or a layer "
                    "of `strata`.");
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

void register_rock_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = false;
    info.summary = "Make a set of rocks (boulders, stones, gravel) as model documents with strata, bake them with a "
                   "LOD1 and return the "
                   "`meshes` list of a ScatterRule.";
    info.description =
        "For each of `kinds` writes <path>/<kind>_<n>.model.json, `count` of them, and bakes <kind>_<n>.glb and "
        "<kind>_<n>.lod1.glb (the name a Foliage looks for, it draws the LOD beyond lodDistance). A kind is one kit, "
        "an `sdf` of lumps "
        "with seeded noise (and, for boulder and stone, `strata`: layers of hard and soft rock with their own colours, "
        "the soft ones "
        "worn back so the hard ones stand out as ledges), whose width, height, depth, roughness, noise seed and wear "
        "are knobs; the "
        "rocks are knob values drawn from `seed` with the logic of model.variants, so the same seed gives the same "
        "rocks. boulder: "
        "1 to 2.2 m, 1500 triangles; stone: 0.3 to 0.7 m, 600; gravel: 5 to 15 cm, 160, with the `pebbles` texture "
        "(<path>/pebbles.png, made by assets.generate_texture, shared by the gravel rocks). The origin is the middle "
        "of the base, so "
        "the rock sits on the ground (scale a ScatterRule down a little to sink it). The result lists every rock (knob "
        "values, "
        "triangles, files) and `meshes`: [{mesh, weight}], ready to be the `meshes` of a ScatterRule or a Foliage (at "
        "most 16 in all). "
        "Example: "
        "{\"path\":\"assets/models/"
        "rocks\",\"kinds\":[\"boulder\",\"stone\",\"gravel\"],\"count\":4,\"seed\":5}" FA_COMMAND_DETAILS
        "`path`: the folder under assets/. `kinds`: boulder, stone, gravel (a list or one name; default boulder). "
        "`count`: rocks of "
        "each kind, 1 to 16, and count x kinds at most 16. `seed`: 0 to 4294967295 (default 1). `sizes`: {kind: [min, "
        "max]} the longest "
        "side in metres, narrows or widens the kind's range. `weights`: {kind: number} the chance of each mesh of the "
        "kind in the "
        "scatter list (default boulder 1, stone 3, gravel 6). `texture`: false leaves the gravel plain. `bake`: false "
        "only writes the "
        "documents. `dryRun`: writes nothing and lists in `conflicts` the files (the documents and, with `bake`, their "
        ".glb, "
        ".lod1.glb and prefab) that are already there. `overwrite`: replaces the files of an earlier run (otherwise "
        "they are an "
        "error) and makes "
        "<path>/pebbles.png again when the gravel uses it, replacing a picture you painted there. Each rock also gets "
        "a "
        "<kind>_<n>.prefab.json (its MeshRenderer, LODs and collider, written by the bake and named in "
        "`files`/`prefab`). "
        "`sizes` and `weights` may only name kinds that `kinds` lists (an error with the pointer otherwise). "
        "Strata: docs/modeling/MODELING_SHAPES.md, \"Strata\".";
    auto prop = [](const char* type, const std::string& what) {
        return Json::object({{"type", type}, {"description", what}});
    };
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"additionalProperties", false},
         {"required", Json::array({"path"})},
         {"properties",
          Json::object(
              {{"path", Json::object({{"type", "string"},
                                      {"x-fa-path", "write"},
                                      {"description", "The folder for the rocks, project-relative, under assets/."}})},
               {"kinds", Json::object({{"type", "array"},
                                       {"items", Json::object({{"type", "string"}})},
                                       {"description", "Which kinds of rock. Default [\"boulder\"]."}})},
               {"count", Json::object({{"type", "integer"},
                                       {"minimum", 1},
                                       {"maximum", kMaxMeshes},
                                       {"default", 4},
                                       {"description", "Rocks of each kind (count x kinds at most 16)."}})},
               {"seed", Json::object({{"type", "integer"},
                                      {"minimum", 0},
                                      {"maximum", 4294967295.0},
                                      {"default", 1},
                                      {"description", "The seed of the draw: the same seed gives the same rocks."}})},
               {"sizes", prop("object", "{kind: [min, max]}: the longest side of the rocks of a kind, metres.")},
               {"weights", prop("object", "{kind: number}: the weight of each mesh of the kind in `meshes`.")},
               {"texture",
                Json::object(
                    {{"type", "boolean"}, {"default", true}, {"description", "The gravel uses the pebbles texture."}})},
               {"bake",
                Json::object({{"type", "boolean"}, {"default", true}, {"description", "Bake the .glb and the LOD1."}})},
               {"dryRun",
                Json::object(
                    {{"type", "boolean"}, {"default", false}, {"description", "Only list what would be written."}})},
               {"overwrite", Json::object({{"type", "boolean"},
                                           {"default", false},
                                           {"description", "Replace the files of an earlier run."}})}})}});
    registry.add(info, [projectDir](const Json& args) {
        return rock_create_set(projectDir, args.is_null() ? Json::object() : args);
    });
    using namespace capability_sets;
    declare_command_capabilities(registry, {{kCommand, writes_project()}});
}

}  // namespace fa::assets_detail
