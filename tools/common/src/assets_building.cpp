// building.generate: a model document with one `building` node (docs/modeling/MODELING_SHAPES.md, "Buildings") written from a footprint
// and the sizes of a building. The settings that make buildings differ are knobs the node refers to, so model.variants draws buildings
// from the same document and model.edit / the editor change them without touching the node.
#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstring>
#include <filesystem>
#include <format>
#include <map>
#include <optional>
#include <set>
#include <string>
#include <string_view>
#include <utility>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/strings.h"
#include "fa/scene/model_modifiers.h"
#include "fa/scene/serialize.h"
#include "fa/scene/spline.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/model_variants.h"
#include "util.h"

namespace fa::assets_detail {

// assets_model.cpp: the whole of model.create (check, write, bake, result).
Json create_model_document(const std::string& projectDir, const Json& args);

namespace {

Json prop(const char* type, const std::string& what) { return Json::object({{"type", type}, {"description", what}}); }

// The document's field and its default, read from the catalog, so the command and the operation never disagree.
const ModelFieldInfo& building_field(std::string_view key) {
    for (const ModelOpInfo& op : model_ops())
        if (op.op == "building")
            for (const ModelFieldInfo& f : op.fields)
                if (f.key == key) return f;
    fail("internal", "the catalog has no building field '" + std::string(key) + "'.", "Report this as an engine bug.");
}

double field_default(const std::string& key) {
    const ModelFieldInfo& f = building_field(key);
    return f.def && f.def->is_number() ? f.def->get<double>() : 0.0;
}

// The `building` node and its knobs from the settings of building.generate (`a`: footprint, floors, roof, ...). The settings that make
// buildings differ go through knobs with the operation's range; `roofChoices` are the kinds of roof the `roof` knob may take.
void building_node(const Json& a, const Json& roofChoices, Json& node, Json& knobs) {
    // The node takes every setting the caller gave; the six that make buildings differ go through knobs, with their catalog range.
    node = Json::object({{"op", "building"}, {"id", "building"}, {"footprint", a["footprint"]}});
    knobs = Json::object();
    // A knob's range is the operation's own, widened to hold the default; `floorHeight` and `windowSpacing` start where the document
    // stays valid with the other sizes (the margins are the ones of the checks in model_doc.cpp), so model.variants never draws an
    // invalid building.
    auto value_of = [&](const char* key) {
        return a.contains(key) && a[key].is_number() ? a[key].get<double>() : field_default(key);
    };
    auto knob = [&](const char* key, const char* doc, double step, double floorMin) {
        const ModelFieldInfo& f = building_field(key);
        const double def = value_of(key);
        double mn = std::max(f.min.value_or(def), floorMin), mx = f.max.value_or(def);
        mn = std::min(mn, def);
        mx = std::max(mx, def);
        Json k = Json::object({{"default", a.contains(key) ? a[key] : Json(def)}, {"doc", doc}});
        k["min"] = mn;
        k["max"] = mx;
        k["step"] = step;
        knobs[key] = k;
        node[key] = Json::object({{"$knob", key}});
    };
    const double storeyMin =
        std::max({value_of("sillHeight") + value_of("windowHeight") + 0.45, value_of("doorHeight") + 0.55});
    const double spacingMin = value_of("windowWidth") > 0 ? value_of("windowWidth") + 0.2 : 0.0;
    knob("floors", "Number of storeys.", 1, 0);
    knob("floorHeight", "Height of a storey in metres.", 0.1, storeyMin);
    knob("roofPitch", "Slope of a sloped roof in degrees.", 1, 0);
    knob("windowSpacing", "Distance between the centres of two windows in metres.", 0.1, spacingMin);
    knob("seed", "Picks the blind windows.", 1, 0);
    {
        Json k = Json::object({{"default", a.contains("roof") ? a["roof"] : roofChoices[0]},
                               {"choices", roofChoices},
                               {"doc", "The kind of roof."}});
        knobs["roof"] = k;
        node["roof"] = Json::object({{"$knob", "roof"}});
    }
    for (const char* key : {"roofOverhang", "parapet", "wallThickness", "windowWidth", "windowHeight", "sillHeight",
                            "door", "doorWidth", "doorHeight", "blindChance", "floorSlabs", "wallMaterial",
                            "roofMaterial", "windowMaterial", "doorMaterial", "trimMaterial"})
        if (a.contains(key)) node[key] = a[key];
}

Json building_generate_command(const std::string& projectDir, const Json& a) {
    check_arg_keys("building.generate", a, "",
                   {"path",         "footprint",    "floors",         "floorHeight",   "roof",
                    "roofPitch",    "roofOverhang", "parapet",        "wallThickness", "windowWidth",
                    "windowHeight", "sillHeight",   "windowSpacing",  "door",          "doorWidth",
                    "doorHeight",   "blindChance",  "floorSlabs",     "seed",          "materials",
                    "wallMaterial", "roofMaterial", "windowMaterial", "doorMaterial",  "trimMaterial",
                    "output",       "doc",          "overwrite",      "bake"});
    if (!a.contains("footprint") || !a["footprint"].is_array())
        fail("invalid_argument",
             "building.generate needs `footprint`: the outline of the building as [x, z] points in metres.",
             "For example [[0,0],[10,0],[10,6],[0,6]] is a 10 x 6 m rectangle.");

    Json settings = a;
    if (!settings.contains("roof")) settings["roof"] = "gabled";
    Json node, knobs;
    building_node(settings, Json::array({"flat", "gabled", "shed", "hipped"}), node, knobs);

    Json args = Json::object({{"path", a.value("path", Json())}, {"nodes", Json::array({node})}, {"knobs", knobs}});
    for (const char* key : {"materials", "output", "doc", "overwrite", "bake"})
        if (a.contains(key)) args[key] = a[key];
    if (!args.contains("doc")) args["doc"] = "A building generated from its footprint (building.generate).";
    return create_model_document(projectDir, args);
}

// ---- building.street ------------------------------------------------------------------------------------------------------------

constexpr const char* kStreet = "building.street";

[[noreturn]] void street_bad(const std::string& pointer, const std::string& what, const std::string& hint) {
    arg_error(kStreet, pointer, what, hint);
}

double street_number(const Json& a, const char* key, double def, double lo, double hi, const char* example) {
    if (!a.contains(key) || a[key].is_null()) return def;
    const Json& v = a[key];
    if (!v.is_number() || !(v.get<double>() >= lo && v.get<double>() <= hi))
        street_bad(std::string("/") + key,
                   std::format("expected a number from {} to {}, got {}.", lo, hi, describe_json_value(v)), example);
    return v.get<double>();
}

// A whole number or a [min, max] pair of whole numbers inside [lo, hi].
std::pair<int, int> street_range(const Json& a, const char* key, int defLo, int defHi, int lo, int hi) {
    if (!a.contains(key) || a[key].is_null()) return {defLo, defHi};
    const Json& v = a[key];
    auto whole = [&](const Json& n, const std::string& pointer) {
        if (!n.is_number() || n.get<double>() != std::floor(n.get<double>()) || n.get<double>() < lo ||
            n.get<double>() > hi)
            street_bad(pointer,
                       std::format("expected a whole number from {} to {}, got {}.", lo, hi, describe_json_value(n)),
                       std::format("Write one number ({}) or a pair [min, max] ({}).", defLo,
                                   Json::array({defLo, defHi}).dump()));
        return int(n.get<double>());
    };
    if (v.is_number()) {
        const int n = whole(v, std::string("/") + key);
        return {n, n};
    }
    if (!v.is_array() || v.size() != 2)
        street_bad(std::string("/") + key,
                   "expected a whole number or a pair [min, max], got " + describe_json_value(v) + ".",
                   std::format("For example {}.", Json::array({defLo, defHi}).dump()));
    const int mn = whole(v[0], std::string("/") + key + "/0"), mx = whole(v[1], std::string("/") + key + "/1");
    if (mn > mx)
        street_bad(std::string("/") + key, std::format("[{}, {}] has the minimum above the maximum.", mn, mx),
                   "Write [min, max].");
    return {mn, mx};
}

double round4(double v) { return std::round(v * 1.0e4) / 1.0e4; }

std::string json_id(const Json& e) {
    return e.contains("id") && e["id"].is_string() ? e["id"].get<std::string>() : std::string();
}
std::string json_name(const Json& e) {
    return e.contains("name") && e["name"].is_string() ? e["name"].get<std::string>() : std::string();
}

// Calls f(list, index) for every entity of the scene, parents before their children.
template <class F>
void each_entity(Json& list, const F& f) {
    if (!list.is_array()) return;
    for (std::size_t i = 0; i < list.size(); ++i) {
        if (!list[i].is_object()) continue;
        f(list, i);
        if (list[i].contains("children")) each_entity(list[i]["children"], f);
    }
}

void collect_ids(const Json& list, std::set<std::string>& ids) {
    if (!list.is_array()) return;
    for (const Json& e : list) {
        if (!e.is_object()) continue;
        if (!json_id(e).empty()) ids.insert(json_id(e));
        if (e.contains("children")) collect_ids(e["children"], ids);
    }
}

// The Transform of an entity's JSON (null when it has none), without adding keys to the entity.
Json transform_of(const Json& e) {
    if (!e.contains("components") || !e["components"].is_object() || !e["components"].contains("Transform"))
        return Json();
    return e["components"]["Transform"];
}

// True when `id` is `<parentId>_l<n>` or `_r<n>` (the ids building.street gives its lots, with the `_<k>` that fresh_id adds when
// the id was taken).
bool is_street_lot_id(const std::string& id, const std::string& parentId) {
    if (id.size() < parentId.size() + 3 || id.compare(0, parentId.size(), parentId) != 0) return false;
    std::size_t i = parentId.size();
    if (id[i] != '_' || (id[i + 1] != 'l' && id[i + 1] != 'r')) return false;
    i += 2;
    auto digits = [&] {
        const std::size_t from = i;
        while (i < id.size() && id[i] >= '0' && id[i] <= '9') ++i;
        return i > from;
    };
    if (!digits()) return false;
    if (i == id.size()) return true;
    if (id[i++] != '_') return false;
    return digits() && i == id.size();
}

constexpr const char* kStreetOwnerOpen = "(building.street, parent ";

// The street ("<scene>#<parent id>") that wrote a model document, from its `doc` text; nothing for any other document.
std::optional<std::string> street_owner_of(const Json& doc) {
    if (!doc.is_object() || !doc.contains("doc") || !doc["doc"].is_string()) return std::nullopt;
    const std::string text = doc["doc"].get<std::string>();
    const std::size_t at = text.find(kStreetOwnerOpen);
    const std::size_t close =
        at == std::string::npos ? at : text.find(").", at);  // the marker's own end, not later text
    if (at == std::string::npos || close == std::string::npos || close < at + std::strlen(kStreetOwnerOpen))
        return std::nullopt;
    return text.substr(at + std::strlen(kStreetOwnerOpen), close - at - std::strlen(kStreetOwnerOpen));
}

// Owners compare without case: on Windows "Scenes/Main.scene.json" and "scenes/main.scene.json" are one file.
bool same_street_owner(const std::optional<std::string>& a, const std::string& b) {
    if (!a || a->size() != b.size()) return false;
    for (std::size_t i = 0; i < b.size(); ++i)
        if (std::tolower(static_cast<unsigned char>((*a)[i])) != std::tolower(static_cast<unsigned char>(b[i])))
            return false;
    return true;
}

bool contains_entity(const Json& root, const Json* target) {
    if (&root == target) return true;
    if (root.is_object() && root.contains("children") && root["children"].is_array())
        for (const Json& c : root["children"])
            if (contains_entity(c, target)) return true;
    return false;
}

[[noreturn]] void street_invalid_document(const std::string& rel, const Error& error,
                                          const std::vector<ModelIssue>& issues) {
    Json list = Json::array();
    for (const ModelIssue& i : issues)
        list.push_back(Json::object({{"pointer", i.pointer}, {"message", i.message}, {"hint", i.hint}}));
    throw CommandError(
        "invalid_document", std::string(kStreet) + ": the building of " + rel + " is not valid: " + error.message,
        error.hint.empty()
            ? "Change `lotWidth`, `lotDepth`, `margin` or the sizes in `building` so the building fits the lot."
            : error.hint,
        Json::object({{"path", rel}, {"issues", list}}));
}

Json building_street_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kStreet, a, "", {"scene", "spline",    "parent", "side",      "lotWidth", "lotDepth",  "setback",
                                    "gap",   "minLength", "margin", "floors",    "roofs",    "roofPitch", "variants",
                                    "seed",  "building",  "folder", "overwrite", "bake",     "dryRun"});
    // ---- the arguments
    auto path_arg = [&](const char* key, const char* suffix, const char* example) {
        if (!a.contains(key) || !a[key].is_string())
            street_bad(std::string("/") + key, "missing: expected the project path as a string.",
                       std::string("Example: \"") + example + "\".");
        auto norm = fs::normalize_checked(a[key].get<std::string>());
        if (!norm.ok() || norm->empty() || (*suffix && !ends_with(to_lower(*norm), suffix)))
            street_bad(std::string("/") + key,
                       "'" + a[key].get<std::string>() + "' is not a project path ending in " + suffix + ".",
                       std::string("Example: \"") + example + "\".");
        return *norm;
    };
    const std::string sceneRel = path_arg("scene", ".scene.json", "scenes/main.scene.json");
    if (!a.contains("spline") || !a["spline"].is_string() || a["spline"].get<std::string>().empty())
        street_bad("/spline", "missing: the id or the name of the entity with the Spline the street follows.",
                   "scene.list_entities lists the entities; add a Spline component to one first (docs/SPLINES.md).");
    const std::string splineArg = a["spline"].get<std::string>();
    BuildingLotParams lp;
    {
        const std::string side = a.contains("side") && a["side"].is_string() ? a["side"].get<std::string>() : "both";
        if (a.contains("side") && !a["side"].is_string())
            street_bad("/side", "expected \"left\", \"right\" or \"both\".",
                       "Looking along the spline, right is its `right` side.");
        const std::vector<std::string> sides = {"left", "right", "both"};
        if (side == "left")
            lp.side = BuildingLotSide::Left;
        else if (side == "right")
            lp.side = BuildingLotSide::Right;
        else if (side == "both")
            lp.side = BuildingLotSide::Both;
        else
            street_bad("/side", "'" + side + "' is not a side. " + did_you_mean(side, sides),
                       "Use \"left\", \"right\" or \"both\" (default both).");
    }
    lp.lotWidth = float(street_number(a, "lotWidth", 12, 3, 200, "Metres along the road, for example 12."));
    lp.lotDepth = float(street_number(a, "lotDepth", 16, 3, 200, "Metres away from the road, for example 16."));
    lp.setback =
        float(street_number(a, "setback", 2, 0, 200, "Metres between the road's edge and the lots, for example 2."));
    lp.gap = float(street_number(a, "gap", 1, 0, 200, "Metres between two lots along the road, for example 1."));
    lp.minLength = float(street_number(
        a, "minLength", 0, 0, 200, "0 leaves the end of the road empty; 6 puts a narrower lot there when 6 m fit."));
    const double margin = street_number(a, "margin", 1.0, 0, 100,
                                        "Metres kept free between a building and the edge of its lot, for example 1.");
    const auto floors = street_range(a, "floors", 2, 4, 1, 64);
    const auto pitch = street_range(a, "roofPitch", 25, 40, 1, 75);
    const auto variantsArg = street_range(a, "variants", 4, 4, 1, kModelVariantsMax);
    if (variantsArg.first != variantsArg.second)
        street_bad("/variants", "expected one whole number.",
                   std::format("Between 1 and {}; each variant is one building document.", kModelVariantsMax));
    const int variantCount = variantsArg.first;
    {
        const double seed =
            street_number(a, "seed", 1, 0, 4294967295.0, "Any whole number: the same seed gives the same street.");
        if (seed != std::floor(seed))
            street_bad("/seed", std::format("expected a whole number, got {}.", describe_json_value(a["seed"])),
                       "Any whole number from 0 to 4294967295: the same seed gives the same street.");
        lp.seed = std::uint32_t(seed);
    }
    std::vector<std::string> roofs = {"gabled", "hipped"};
    if (a.contains("roofs") && !a["roofs"].is_null()) {
        const std::vector<std::string> kinds = {"flat", "gabled", "shed", "hipped"};
        if (!a["roofs"].is_array() || a["roofs"].empty())
            street_bad("/roofs", "expected a non-empty list of roof kinds.",
                       "For example [\"gabled\", \"hipped\"]; the kinds are flat, gabled, shed and hipped.");
        roofs.clear();
        for (std::size_t i = 0; i < a["roofs"].size(); ++i) {
            const Json& r = a["roofs"][i];
            const std::string name = r.is_string() ? r.get<std::string>() : std::string();
            if (std::find(kinds.begin(), kinds.end(), name) == kinds.end())
                street_bad("/roofs/" + std::to_string(i),
                           "'" + (r.is_string() ? name : r.dump()) + "' is not a kind of roof. " +
                               did_you_mean(name, kinds),
                           "Use flat, gabled, shed or hipped.");
            if (std::find(roofs.begin(), roofs.end(), name) == roofs.end()) roofs.push_back(name);
        }
    }
    const bool dryRun = tooling_detail::arg_bool(a, "dryRun", false), bake = tooling_detail::arg_bool(a, "bake", true),
               overwrite = tooling_detail::arg_bool(a, "overwrite", false);
    Json settings = Json::object();
    if (a.contains("building") && !a["building"].is_null()) {
        if (!a["building"].is_object())
            street_bad("/building", "expected an object with settings of building.generate.",
                       "For example {\"wallThickness\":0.4,\"windowWidth\":1.4}.");
        const std::vector<std::string> allowed = {
            "roofOverhang", "parapet",       "wallThickness", "windowWidth",    "windowHeight", "sillHeight",
            "floorHeight",  "windowSpacing", "doorWidth",     "doorHeight",     "blindChance",  "floorSlabs",
            "materials",    "wallMaterial",  "roofMaterial",  "windowMaterial", "doorMaterial", "trimMaterial"};
        for (auto it = a["building"].begin(); it != a["building"].end(); ++it) {
            if (std::find(allowed.begin(), allowed.end(), it.key()) == allowed.end())
                street_bad("/building/" + it.key(),
                           "'" + it.key() +
                               "' is not a setting of a street's buildings (`footprint`, `floors`, `roof`, "
                               "`roofPitch`, `seed`, `door` and the output are set by building.street). " +
                               did_you_mean(it.key(), allowed),
                           "Allowed: " + join(allowed, ", ") + ".");
            settings[it.key()] = it.value();
        }
    }

    // ---- the scene and the spline
    auto text = tooling_detail::read_file(project_file(projectDir, sceneRel));
    if (!text) {
        std::vector<std::string> scenes;
        {
            ProjectRootGuard root(projectDir);
            scenes = project_scene_files("");
        }
        fail("not_found", "'" + sceneRel + "' does not exist.",
             (scenes.empty() ? std::string("The project has no scene file.")
                             : did_you_mean(sceneRel, scenes) + " Scenes: " + join(scenes, ", ") + "."));
    }
    auto parsed = parse_json(
        starts_with(*text, "\xEF\xBB\xBF") ? std::string_view(*text).substr(3) : std::string_view(*text), sceneRel);
    if (!parsed.ok()) fail("invalid_document", parsed.error().message, parsed.error().hint);
    Json scene = std::move(*parsed);
    if (!scene.is_object() || !scene.contains("entities") || !scene["entities"].is_array())
        fail("invalid_document", sceneRel + ": the scene has no `entities` list.",
             "Start from {\"format\": \"factoria.scene/1\", \"entities\": []}.");

    Json* splineEntity = nullptr;
    Json* splineList = nullptr;
    std::size_t splineIndex = 0;
    std::vector<std::string> byId, byName, withSpline, ambiguous;
    each_entity(scene["entities"], [&](Json& list, std::size_t i) {
        Json& e = list[i];
        const bool hasSpline =
            e.contains("components") && e["components"].is_object() && e["components"].contains("Spline");
        if (hasSpline) {
            withSpline.push_back(json_id(e));
            if (!json_name(e).empty()) withSpline.push_back(json_name(e));
        }
        if (json_id(e) == splineArg) {
            splineEntity = &e;
            splineList = &list;
            splineIndex = i;
            byId.push_back(json_id(e));
        }
    });
    if (!splineEntity) {
        each_entity(scene["entities"], [&](Json& list, std::size_t i) {
            if (json_name(list[i]) != splineArg) return;
            ambiguous.push_back(json_id(list[i]));
            if (!splineEntity) {
                splineEntity = &list[i];
                splineList = &list;
                splineIndex = i;
            }
        });
        if (ambiguous.size() > 1)
            street_bad(
                "/spline",
                std::format("{} entities are named '{}': {}.", ambiguous.size(), splineArg, join(ambiguous, ", ")),
                "Pass the id of the one you mean.");
    }
    if (!splineEntity)
        fail("not_found", "building.street /spline: the scene '" + sceneRel + "' has no entity '" + splineArg + "'.",
             withSpline.empty()
                 ? "No entity of the scene has a Spline component: add one (docs/SPLINES.md, \"Commands\")."
                 : did_you_mean(splineArg, withSpline) + " Entities with a Spline: " + join(withSpline, ", ") + ".");
    if (!splineEntity->contains("components") || !(*splineEntity)["components"].is_object() ||
        !(*splineEntity)["components"].contains("Spline"))
        fail("invalid_argument",
             "building.street /spline: the entity '" + splineArg +
                 "' has no Spline component, so there is no road to follow.",
             withSpline.empty() ? "Add a Spline component to it (docs/SPLINES.md)."
                                : "Entities with a Spline: " + join(withSpline, ", ") + ".");
    const std::string splineId = json_id(*splineEntity), splineName = json_name(*splineEntity);
    const Json& sc = (*splineEntity)["components"]["Spline"];
    if (!sc.is_object())
        fail("invalid_argument",
             "building.street /spline: the Spline component of '" + splineArg + "' is not an object.",
             "Fix it in the scene file: {\"points\": [...]} (docs/SPLINES.md).");
    {
        const float width = sc.contains("width") && sc["width"].is_number() ? sc["width"].get<float>() : 4.0f;
        const Json pts = sc.contains("points") ? sc["points"] : Spline().points;
        Vec3 up{0, 1, 0};
        if (std::string upErr; sc.contains("up") && !json_to(sc["up"], up, &upErr)) up = Vec3{0, 1, 0};
        const SplineSpace space =
            sc.contains("space") && sc["space"].is_string() && to_lower(sc["space"].get<std::string>()) == "2d"
                ? SplineSpace::Space2D
                : SplineSpace::Space3D;
        if (sc.contains("closed") && !sc["closed"].is_boolean())
            fail("invalid_argument",
                 "building.street /spline: Spline/closed of '" + splineArg + "' is " +
                     describe_json_value(sc["closed"]) + ", not true or false.",
                 "Fix it in the scene file: \"closed\": true joins the last point to the first.");
        const SplineCurve curve =
            build_spline_curve(spline_points_from_json(pts, width), sc.value("closed", false), space, up);
        auto lots = building_lots(curve, lp);
        if (!lots.ok()) fail("invalid_argument", std::string(kStreet) + ": " + lots.error().message, lots.error().hint);
        if (lots->lots.empty())
            fail("failed",
                 std::format("building.street: no lot fits along '{}' ({:.1f} m long; {} skipped for overlapping, {} "
                             "for standing on the road).",
                             splineArg, curve.length, lots->skippedOverlap, lots->skippedRoad),
                 "Make `lotWidth` and `lotDepth` smaller, use `side` \"left\" or \"right\", or lengthen the spline.");
        // ---- the parent
        if (a.contains("parent") && !a["parent"].is_null() && !a["parent"].is_string())
            street_bad("/parent", "expected the name of the entity the lots go under.", "For example \"main_street\".");
        // An empty `parent` is the same as none: the entity name and the folder name both come from the default.
        const std::string parentName =
            a.contains("parent") && a["parent"].is_string() && !a["parent"].get<std::string>().empty()
                ? a["parent"].get<std::string>()
                : (splineName.empty() ? splineId : splineName) + "_street";
        const std::string slug = [&] {
            std::string s = tooling_detail::slugify(parentName, '_');
            return s.empty() ? std::string("street") : s;
        }();
        Json* parent = nullptr;
        std::size_t parentCount = 0;
        each_entity(scene["entities"], [&](Json& list, std::size_t i) {
            if (json_name(list[i]) == parentName) {
                if (!parent) parent = &list[i];
                ++parentCount;
            }
        });
        if (parentCount > 1)
            street_bad("/parent", std::format("{} entities are named '{}'.", parentCount, parentName),
                       "Give `parent` a name that only one entity has, or none (a new one is made).");
        if (parent && (parent == splineEntity || contains_entity(*parent, splineEntity)))
            street_bad("/parent", "'" + parentName + "' is the spline's own entity or holds it.",
                       "Name another entity, or leave `parent` out: the default is a sibling of the spline.");
        std::vector<std::string> warnings;
        std::set<std::string> usedIds;
        collect_ids(scene["entities"], usedIds);
        std::size_t replaced = 0;
        Json keptChildren = Json::array();  // the children of an existing parent that are not lots of this street
        const std::string ownPrefix = parent && !json_id(*parent).empty() ? json_id(*parent) : std::string();
        if (parent) {
            if (parent->contains("children") && (*parent)["children"].is_array()) {
                std::vector<std::string> keptNames;
                for (const Json& c : (*parent)["children"]) {
                    if (!ownPrefix.empty() && is_street_lot_id(json_id(c), ownPrefix)) {
                        ++replaced;
                        std::set<std::string> gone;
                        collect_ids(Json::array({c}), gone);
                        for (const std::string& g : gone) usedIds.erase(g);
                    } else {
                        keptChildren.push_back(c);
                        const std::string label = !json_id(c).empty() ? json_id(c) : json_name(c);
                        keptNames.push_back(label.empty() ? std::string("(unnamed)") : label);
                    }
                }
                if (!keptNames.empty()) {
                    const std::size_t shown = std::min<std::size_t>(keptNames.size(), 8);
                    warnings.push_back(std::format(
                        "'{}' has {} child(ren) that are not lots of this street ({}{}); they were kept and only the "
                        "lots named {}_l<n> and {}_r<n> were replaced.",
                        parentName, keptNames.size(),
                        join(std::vector<std::string>(keptNames.begin(), keptNames.begin() + std::ptrdiff_t(shown)),
                             ", "),
                        keptNames.size() > shown ? ", ..." : "", ownPrefix.empty() ? "<id>" : ownPrefix,
                        ownPrefix.empty() ? "<id>" : ownPrefix));
                }
            }
            if (transform_of(*parent) != transform_of(*splineEntity))
                warnings.push_back("The entity '" + parentName +
                                   "' has another Transform than the spline's entity: the lots are placed in the "
                                   "spline's space, so the street sits where the parent puts it.");
        }
        auto fresh_id = [&](const std::string& base) {
            std::string id = base;
            for (int k = 2; usedIds.count(id); ++k) id = base + "_" + std::to_string(k);
            usedIds.insert(id);
            return id;
        };
        const std::string parentId = parent && !json_id(*parent).empty() ? json_id(*parent) : fresh_id(slug);

        // ---- the buildings: one document per lot size and variant
        std::string folder = "assets/models/" + slug;
        if (a.contains("folder") && !a["folder"].is_null()) {
            auto norm = a["folder"].is_string() ? fs::normalize_checked(a["folder"].get<std::string>())
                                                : Result<std::string>(Error{"", ""});
            if (!norm.ok() || norm->empty() || !starts_with(*norm, "assets/"))
                street_bad("/folder", "expected a folder under assets/.",
                           "For example \"assets/models/main_street\". Leave it out to use assets/models/<parent>.");
            folder = *norm;
        }
        const std::string owner = sceneRel + "#" + parentId;  // written in every document this street makes
        std::vector<double> widths;  // the sizes of lot there are (the full width, and a narrower last lot)
        std::vector<int> lotClass;
        for (const BuildingLot& l : lots->lots) {
            std::size_t c = 0;
            while (c < widths.size() && std::fabs(widths[c] - l.width) > 1.0e-3) ++c;
            if (c == widths.size()) widths.push_back(l.width);
            lotClass.push_back(int(c));
        }
        if (widths.size() > 2)
            fail("internal", "building.street: more than two lot sizes.", "Report this as an engine bug.");
        const double hz = lp.lotDepth * 0.5 - margin;
        std::vector<Json> baseDocs;
        for (std::size_t c = 0; c < widths.size(); ++c) {
            const double hx = widths[c] * 0.5 - margin;
            if (!(hx >= 0.5) || !(hz >= 0.5))
                street_bad("/margin",
                           std::format("a margin of {} m leaves a building of {:.1f} x {:.1f} m in a lot of {:.1f} x "
                                       "{:.1f} m: too small.",
                                       margin, 2 * std::max(hx, 0.0), 2 * std::max(hz, 0.0), widths[c], lp.lotDepth),
                           "Lower `margin`, or raise `lotWidth` and `lotDepth`.");
            Json s = settings;
            // back -X, back +X, front +X, front -X of the lot: the edge 2 is the front, the one that faces the road
            s["footprint"] =
                Json::array({Json::array({round4(-hx), round4(-hz)}), Json::array({round4(hx), round4(-hz)}),
                             Json::array({round4(hx), round4(hz)}), Json::array({round4(-hx), round4(hz)})});
            s["floors"] = floors.first;
            s["roof"] = roofs[0];
            s["roofPitch"] = pitch.first;
            s["seed"] = 0;
            s["door"] = 2;
            Json node, knobs;
            building_node(s, Json(roofs), node, knobs);
            Json doc =
                Json::object({{"format", kModelDocFormat},
                              {"doc", "A building of the street " + slug + " " + kStreetOwnerOpen + owner + ")."},
                              {"nodes", Json::array({node})},
                              {"knobs", knobs}});
            if (settings.contains("materials")) doc["materials"] = settings["materials"];
            std::vector<ModelIssue> issues;
            auto check = parse_model_doc(doc, "the building", &issues);
            if (!check.ok()) {
                if (c == 0) street_invalid_document(folder, check.error(), issues);
                warnings.push_back(std::format("The lots of {:.2f} m (the end of the road) are left out: {}", widths[c],
                                               check.error().message));
            }
            baseDocs.push_back(std::move(doc));
        }
        std::vector<std::string> drawWarnings;
        ModelVariantRequest request;
        request.count = variantCount;
        request.seed = lp.seed;
        if (floors.first != floors.second) {
            request.vary.push_back("floors");
            request.ranges["floors"] = {double(floors.first), double(floors.second)};
        }
        if (pitch.first != pitch.second) {
            request.vary.push_back("roofPitch");
            request.ranges["roofPitch"] = {double(pitch.first), double(pitch.second)};
        }
        request.vary.push_back("seed");
        if (roofs.size() > 1) request.vary.push_back("roof");
        auto base0 = parse_model_doc(baseDocs[0], "the building");
        if (!base0.ok()) fail("failed", base0.error().message, base0.error().hint);
        auto drawn = draw_model_variants(*base0, request, drawWarnings);
        if (!drawn.ok()) fail("failed", std::string(kStreet) + ": " + drawn.error().message, drawn.error().hint);
        for (const std::string& w : drawWarnings) warnings.push_back(w);
        const int nV = int(drawn->size());

        struct Planned {
            std::string rel, output;
            Json json;
            int cls = 0, variant = 0;
        };
        std::vector<Planned> planned;
        std::map<std::pair<int, int>, std::size_t> plannedIndex;
        auto plan = [&](int cls, int v) -> std::optional<std::size_t> {
            const auto key = std::make_pair(cls, v);
            if (auto it = plannedIndex.find(key); it != plannedIndex.end()) return it->second;
            Planned p;
            p.cls = cls;
            p.variant = v;
            p.rel = std::format("{}/{}{}_v{}{}", folder, slug, cls == 0 ? "" : "_end", v + 1, kModelDocSuffix);
            p.json = model_variant_document(baseDocs[std::size_t(cls)], (*drawn)[std::size_t(v)]);
            std::vector<ModelIssue> issues;
            auto check = parse_model_doc(p.json, p.rel, &issues);
            if (!check.ok()) {
                if (cls == 0) street_invalid_document(p.rel, check.error(), issues);
                return std::nullopt;
            }
            p.output = model_document_output(*check, p.rel);
            plannedIndex[key] = planned.size();
            planned.push_back(std::move(p));
            return planned.size() - 1;
        };

        // ---- the entities
        Json kids = Json::array();
        int leftCount = 0, rightCount = 0, droppedEnd = 0;
        for (std::size_t i = 0; i < lots->lots.size(); ++i) {
            const BuildingLot& l = lots->lots[i];
            const int v = int(l.seed % std::uint32_t(nV));
            const auto at = plan(lotClass[i], v);
            if (!at) {
                ++droppedEnd;
                continue;
            }
            (l.side == BuildingLotSide::Left ? leftCount : rightCount)++;
            const std::string id =
                fresh_id(parentId + (l.side == BuildingLotSide::Left ? "_l" : "_r") + std::to_string(l.index));
            kids.push_back(Json::object(
                {{"id", id},
                 {"name", id},
                 {"components",
                  Json::object(
                      {{"Transform", Json::object({{"position", Json::array({round4(l.position.x), round4(l.position.y),
                                                                             round4(l.position.z)})},
                                                   {"rotation", Json::array({0, round4(l.yaw), 0})}})},
                       {"MeshRenderer", Json::object({{"mesh", planned[*at].output}})}})}}));
        }
        if (droppedEnd > 0)
            warnings.push_back(std::format(
                "{} lot(s) of the end of the road were left out (their building does not fit).", droppedEnd));
        if (lots->skippedOverlap > 0)
            warnings.push_back(
                std::format("{} lot(s) were left out because they overlap another lot on the inside of a bend.",
                            lots->skippedOverlap));
        if (lots->skippedRoad > 0)
            warnings.push_back(
                std::format("{} lot(s) were left out because a corner would stand on the road.", lots->skippedRoad));
        if (!bake)
            warnings.push_back(
                "bake is false: the .glb files are not made until model.bake runs, so the lots show no mesh yet.");

        if (parent) {
            for (const Json& k : kids) keptChildren.push_back(k);
            (*parent)["children"] = keptChildren;
        } else {
            Json p = Json::object({{"id", parentId}, {"name", parentName}});
            if (const Json t = transform_of(*splineEntity); !t.is_null())
                p["components"] = Json::object({{"Transform", t}});
            p["children"] = kids;
            splineList->insert(splineList->begin() + static_cast<std::ptrdiff_t>(splineIndex) + 1, std::move(p));
        }

        // ---- write: the documents (and their .glb), then the scene
        Json docs = Json::array();
        for (const Planned& p : planned)
            docs.push_back(Json::object({{"path", p.rel},
                                         {"output", p.output},
                                         {"lotWidth", round4(widths[std::size_t(p.cls)])},
                                         {"variant", p.variant + 1}}));
        Json ids = Json::array();
        for (const Json& k : kids) ids.push_back(json_id(k));
        // Checks that need the disk, before anything is written (and by dryRun too): another street's documents, and an
        // existing .glb that no model document made.
        std::set<std::string> plannedPaths;
        for (const Planned& p : planned) plannedPaths.insert(p.rel);
        for (const Planned& p : planned) {
            const stdfs::path file = project_file(projectDir, p.rel);
            std::error_code ec;
            if (!overwrite && stdfs::exists(file, ec)) {
                const auto existing = tooling_detail::read_file(file);
                std::optional<std::string> by;
                if (existing)
                    if (auto j = parse_json(*existing, p.rel); j.ok()) by = street_owner_of(*j);
                if (!same_street_owner(by, owner))
                    fail("invalid_argument",
                         "building.street: '" + p.rel + "' already exists and " +
                             (by ? "belongs to the street '" + *by + "', not to '" + owner + "'."
                                 : std::string("was not made by building.street.")),
                         "Pass `folder` with another folder under assets/ (for example \"assets/models/" + slug +
                             "_2\"), or `overwrite: true` to replace the document.");
            }
            if (bake && !overwrite) {
                auto outPath = project_write_path(projectDir, p.output);
                if (outPath.ok() && stdfs::exists(*outPath, ec)) {
                    ProjectRootGuard root(projectDir);
                    const Json recipe = recipe_of(assets::entry(p.output));
                    if (recipe.is_null() || recipe.value("command", std::string()) != "model.bake")
                        fail("failed", "'" + p.output + "' already exists and was not baked by a model document.",
                             "Pass overwrite: true to replace it, or set `folder` to another folder under assets/.");
                }
            }
        }
        // Documents of an earlier run of this street that this one no longer makes (it had more variants, or an end lot).
        Json stale = Json::array();
        {
            std::error_code ec;
            std::vector<std::pair<std::string, Json>> found;  // path and the document already read
            for (stdfs::directory_iterator it(project_file(projectDir, folder), ec), end; !ec && it != end;
                 it.increment(ec)) {
                const std::u8string u8 = it->path().filename().u8string();
                const std::string name(u8.begin(), u8.end());
                const std::string suffix = kModelDocSuffix;
                if (name.size() <= suffix.size() ||
                    name.compare(name.size() - suffix.size(), suffix.size(), suffix) != 0)
                    continue;
                if (!starts_with(name, slug + "_v") && !starts_with(name, slug + "_end_v")) continue;
                const std::string rel = folder + "/" + name;
                if (plannedPaths.count(rel)) continue;
                const auto docText = tooling_detail::read_file(it->path());
                if (!docText) continue;
                auto j = parse_json(*docText, rel);
                if (!j.ok() || !same_street_owner(street_owner_of(*j), owner)) continue;
                found.emplace_back(rel, std::move(*j));
            }
            std::sort(found.begin(), found.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
            for (const auto& [rel, docJson] : found) {
                Json entry = Json::object({{"path", rel}});
                if (auto d = parse_model_doc(docJson, rel); d.ok()) entry["output"] = model_document_output(*d, rel);
                stale.push_back(std::move(entry));
            }
            if (!stale.empty())
                warnings.push_back(std::format(
                    "{} document(s) of an earlier run of this street are no longer used (listed in `stale`, with their "
                    ".glb files): they are left in place; delete them if you do not need them.",
                    stale.size()));
        }
        if (!dryRun) {
            for (const Planned& p : planned) {
                std::string err;
                if (!tooling_detail::write_file(project_write_file(projectDir, p.rel), dump_json(p.json), &err))
                    fail("failed", "Cannot write '" + p.rel + "': " + err,
                         "Check that the folder is writable and that the file is not open in another program.");
            }
            if (bake)
                for (const Planned& p : planned) {
                    auto b = bake_model_document(projectDir, p.rel, {true, overwrite});
                    if (!b.ok())
                        fail("failed", "The document " + p.rel + " was written but did not bake: " + b.error().message,
                             b.error().hint.empty() ? "model.info {\"path\":\"" + p.rel + "\"} lists what is wrong."
                                                    : b.error().hint);
                }
            std::string err;
            if (!tooling_detail::write_file(project_write_file(projectDir, sceneRel), dump_scene_json(scene), &err))
                fail("failed", "Cannot write '" + sceneRel + "': " + err,
                     "Check that the file is not open in another program.");
        }
        Json result = Json::object(
            {{"scene", sceneRel},
             {"dryRun", dryRun},
             {"spline", Json::object({{"id", splineId}, {"name", splineName}, {"length", round4(curve.length)}})},
             {"parent", Json::object({{"id", parentId}, {"name", parentName}, {"created", parent == nullptr}})},
             {"lots", Json::object({{"count", kids.size()},
                                    {"left", leftCount},
                                    {"right", rightCount},
                                    {"replaced", replaced},
                                    {"skippedOverlap", lots->skippedOverlap},
                                    {"skippedRoad", lots->skippedRoad}})},
             {"variants", nV},
             {"documents", docs},
             {"stale", stale},
             {"entities", ids}});
        if (!warnings.empty()) result["warnings"] = warnings;
        result["nextSteps"] =
            Json::array({dryRun ? "Run it again without dryRun to write the documents and the scene."
                                : "scene.screenshot or the editor shows the street; run building.street again with the "
                                  "same `parent` to replace the lots, or change `seed` for another street."});
        return result;
    }
}

}  // namespace

void register_building_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "building.generate";
    info.category = "assets";
    info.readOnly = false;
    info.summary = "Write a model document with one building built from a footprint (walls with windows and a door, "
                   "floors, a roof) "
                   "and bake it to a .glb.";
    info.description =
        "Writes `path` (*.model.json under assets/) holding one `building` node (docs/modeling/MODELING_SHAPES.md, "
        "\"Buildings\"): walls of real thickness with window and door openings, a glass pane in each window, floors, "
        "and a flat, gabled, shed or hipped roof. `footprint` is the outline seen from above, [x, z] points in metres, "
        "3 to 64, no edge crossing another. `floors`, `floorHeight`, `roof`, `roofPitch`, `windowSpacing` and `seed` "
        "are written as knobs, so model.variants draws buildings from the document; the rest goes on the node. The "
        "document is checked first and nothing is written when it has an issue. Details: "
        "docs/modeling/MODELING_SHAPES.md, \"Buildings\"." FA_COMMAND_DETAILS
        " Other node fields: `wallThickness`, `roofOverhang`, `parapet`, `windowWidth`, `windowHeight`, `sillHeight`, "
        "`door` (the footprint edge with the door, -1 for none), `doorWidth`, `doorHeight`, `blindChance`, "
        "`floorSlabs` and one material per part (`wallMaterial`, `roofMaterial`, `windowMaterial`, `doorMaterial`, "
        "`trimMaterial`); `materials` names them as in model.create. A gabled or shed roof needs a rectangular "
        "footprint: another outline gets a flat roof and a warning. A hipped roof takes any outline, but refuses two "
        "edges that face each other and are almost, not exactly, parallel. Example: "
        "{\"path\":\"assets/models/house.model.json\",\"footprint\":[[0,0],[10,0],[10,6],[0,6]],"
        "\"floors\":2,\"roof\":\"gabled\",\"roofPitch\":35}";
    Json props = Json::object({
        {"path",
         prop("string", "The model document to write, project-relative, under assets/, ending in .model.json.")},
        {"footprint",
         Json::object({{"type", "array"},
                       {"minItems", 3},
                       {"maxItems", kBuildingMaxFootprint},
                       {"items", Json::object({{"type", "array"},
                                               {"minItems", 2},
                                               {"maxItems", 2},
                                               {"items", Json::object({{"type", "number"}})}})},
                       {"description", "The outline of the building seen from above: [x, z] points in metres, in order "
                                       "round it, a simple polygon in either direction."}})},
        {"floors", prop("integer", "Storeys (1 to 64). Default 2. A knob.")},
        {"floorHeight", prop("number", "Height of a storey in metres (2.2 to 8). Default 3. A knob.")},
        {"roof", prop("string", "flat, gabled, shed or hipped. Default gabled. A knob.")},
        {"roofPitch",
         prop("number", "Slope of a gabled, shed or hipped roof in degrees (1 to 75). Default 30. A knob.")},
        {"windowSpacing", prop("number", "Distance between window centres in metres. Default 2.4. A knob.")},
        {"seed", prop("integer", "Picks the blind windows. Default 1. A knob.")},
        {"roofOverhang", prop("number", "How far a sloped roof reaches past the walls, in metres. Default 0.4.")},
        {"parapet", prop("number", "Height of the parapet of a flat roof, in metres. Default 0.3.")},
        {"wallThickness", prop("number", "Thickness of the walls in metres. Default 0.3.")},
        {"windowWidth", prop("number", "Width of a window in metres; 0 for no windows. Default 1.2.")},
        {"windowHeight", prop("number", "Height of a window in metres. Default 1.4.")},
        {"sillHeight", prop("number", "Height of the window bottoms above their floor, in metres. Default 0.9.")},
        {"door",
         prop("integer",
              "The footprint edge with the door (edge k runs from point k to point k + 1), -1 for none. Default 0.")},
        {"doorWidth", prop("number", "Width of the door in metres. Default 1.")},
        {"doorHeight", prop("number", "Height of the door in metres. Default 2.1.")},
        {"blindChance", prop("number", "Share of the windows (0 to 1) left as plain wall. Default 0.1.")},
        {"floorSlabs", prop("boolean", "Add a slab at every upper floor. Default false.")},
        {"wallMaterial", prop("string", "A key of `materials` for the walls.")},
        {"roofMaterial", prop("string", "A key of `materials` for the roof.")},
        {"windowMaterial", prop("string", "A key of `materials` for the window panes.")},
        {"doorMaterial", prop("string", "A key of `materials` for the door.")},
        {"trimMaterial", prop("string", "A key of `materials` for the sills and the coping of a parapet.")},
        {"materials", Json::object({{"type", "object"},
                                    {"description",
                                     "Named materials as in model.create: {name: {color, texture, metallic, roughness, "
                                     "emissive, doubleSided, blend, alphaMode, alphaCutoff}}."}})},
        {"output",
         Json::object({{"type", "object"}, {"description", "{path: where to bake, under assets/, ending in .glb}."}})},
        {"doc", prop("string", "A note on what the building is for.")},
        {"overwrite", prop("boolean", "Replace the document when it exists. Default false.")},
        {"bake", prop("boolean", "Bake the .glb after writing. Default true.")},
    });
    info.inputSchema = Json::object({{"type", "object"},
                                     {"required", Json::array({"path", "footprint"})},
                                     {"additionalProperties", false},
                                     {"properties", props}});
    mark_paths(info.inputSchema, "write", {"path"});
    registry.add(info, [projectDir](const Json& args) {
        return building_generate_command(projectDir, args.is_null() ? Json::object() : args);
    });
    declare_command_capabilities(registry, {{"building.generate", capability_sets::writes_project()}});

    CommandInfo street;
    street.name = kStreet;
    street.category = "assets";
    street.readOnly = false;
    street.summary = "Line a Spline (a road) with buildings: lots on one or both sides, a building model per variant, "
                     "one entity per lot "
                     "under a parent entity of the scene file.";
    street.description =
        "Reads the scene file `scene`, takes the Spline of the entity `spline` (id or name) and lays lots along it on "
        "`side` (left, right or both): each `lotWidth` x `lotDepth` metres, `setback` metres beyond the road's edge, "
        "`gap` metres apart. A lot that would overlap another on the inside of a bend, or stand on the road, is left "
        "out. Each lot gets a building drawn from `variants` model documents (`floors`, `roofs`, `roofPitch`, `seed`), "
        "baked to .glb under `folder`, its door facing the road, and an entity under the entity `parent` (default "
        "<spline>_street); when it exists only its children named <id>_l<n> and <id>_r<n> are replaced, any other "
        "child "
        "is kept and listed in `warnings`. `dryRun` checks and writes nothing. "
        "Details: "
        "docs/SPLINES.md, \"A street of buildings\"." FA_COMMAND_DETAILS
        " `minLength` > 0 adds one narrower lot in the stretch left at the end of an open road when it is at least "
        "that long. The lots take the variant their own seed picks, and a building is `margin` metres smaller than its "
        "lot on every side; `building` holds the settings of building.generate that every building shares "
        "(wallThickness, windowWidth, materials, wallMaterial...). A new parent is placed next to the Spline's entity "
        "with a copy of its Transform, so the street is posed where the spline was when it was made and the parent "
        "moves the lots afterwards (the copy does not follow the spline). Running the command again with the same "
        "arguments gives the same scene and a changed `seed` or size gives another street. Documents are named "
        "<parent>_v<n>.model.json and record their street: a document of another street in the same folder is an "
        "error (give `folder`), and documents of an earlier run with more `variants` stay and are listed in `stale`. "
        "Every lot is an entity with a Transform (position, yaw) and a "
        "MeshRenderer. The spline must be a 3D one; lots lie in its x, z plane at its height. Nothing is written when "
        "an argument or a document is invalid. Example: "
        "{\"scene\":\"scenes/main.scene.json\",\"spline\":\"road\",\"side\":\"both\",\"lotWidth\":12,"
        "\"lotDepth\":16,\"floors\":[2,4],\"roofs\":[\"gabled\",\"hipped\"],\"variants\":4,\"seed\":7}";
    Json sprops = Json::object({
        {"scene",
         prop("string",
              "The scene file to edit, project-relative, ending in .scene.json, for example scenes/main.scene.json.")},
        {"spline", prop("string", "The id or the name of the entity that has the Spline (the road).")},
        {"parent", prop("string", "Name of the entity the lots go under. Default <spline name>_street (also "
                                  "for \"\"). An existing one keeps its children, except its lots of an earlier run "
                                  "(<id>_l<n>, <id>_r<n>), which are replaced.")},
        {"side", prop("string", "left, right or both, looking along the spline. Default both.")},
        {"lotWidth", prop("number", "Metres of a lot along the road (3 to 200). Default 12.")},
        {"lotDepth", prop("number", "Metres of a lot away from the road (3 to 200). Default 16.")},
        {"setback", prop("number", "Metres between the road's edge and the lots (0 to 200). Default 2.")},
        {"gap", prop("number", "Metres between two lots along the road (0 to 200). Default 1.")},
        {"minLength", prop("number", "0 (default) leaves the end of an open road empty; else the stretch left there "
                                     "gets a narrower lot when it is at least this long.")},
        {"margin", prop("number", "Metres a building is smaller than its lot on every side. Default 1.")},
        {"floors",
         Json::object(
             {{"description", "Storeys of the buildings: a whole number or [min, max] (1 to 64). Default [2, 4]."}})},
        {"roofs", Json::object({{"type", "array"},
                                {"items", Json::object({{"type", "string"}})},
                                {"description", "The kinds of roof the buildings may have: flat, gabled, shed, hipped. "
                                                "Default [\"gabled\", \"hipped\"]."}})},
        {"roofPitch",
         Json::object({{"description",
                        "Slope of the roofs in degrees: a whole number or [min, max] (1 to 75). Default [25, 40]."}})},
        {"variants",
         prop("integer", std::format("How many different buildings to draw (1 to {}). Default 4.", kModelVariantsMax))},
        {"seed", prop("integer", "Picks the variants and which lot gets which (0 to 4294967295). Default 1.")},
        {"building",
         Json::object(
             {{"type", "object"},
              {"description",
               "Settings every building shares, as in building.generate: roofOverhang, parapet, wallThickness, "
               "windowWidth, "
               "windowHeight, sillHeight, floorHeight, windowSpacing, doorWidth, doorHeight, blindChance, floorSlabs, "
               "materials and the *Material keys."}})},
        {"folder", prop("string", "Where the model documents go, under assets/. Default assets/models/<parent>.")},
        {"overwrite", prop("boolean", "Replace a .glb at an output path that these documents did not make, and "
                                      "documents of another street. Default false.")},
        {"bake", prop("boolean", "Bake the documents to .glb files. Default true.")},
        {"dryRun", prop("boolean", "Check and report; write nothing. Default false.")},
    });
    street.inputSchema = Json::object({{"type", "object"},
                                       {"required", Json::array({"scene", "spline"})},
                                       {"additionalProperties", false},
                                       {"properties", sprops}});
    mark_paths(street.inputSchema, "write", {"scene", "folder"});
    registry.add(street, [projectDir](const Json& args) {
        return building_street_command(projectDir, args.is_null() ? Json::object() : args);
    });
    declare_command_capabilities(registry, {{kStreet, capability_sets::writes_project()}});
}

}  // namespace fa::assets_detail
