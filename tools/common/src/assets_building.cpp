// building.generate: a model document with one `building` node (docs/modeling/MODELING_SHAPES.md, "Buildings") written from a footprint
// and the sizes of a building. The settings that make buildings differ are knobs the node refers to, so model.variants draws buildings
// from the same document and model.edit / the editor change them without touching the node.
#include <algorithm>
#include <cmath>

#include "assets_internal.h"
#include "fa/scene/model_modifiers.h"
#include "util.h"

namespace fa::assets_detail {

// assets_model.cpp: the whole of model.create (check, write, bake, result).
Json create_model_document(const std::string& projectDir, const Json& args);

namespace {

Json prop(const char* type, const std::string& what) { return Json::object({{"type", type}, {"description", what}}); }

// The document's field and its default, read from the catalog, so the command and the operation never disagree.
const ModelFieldInfo& building_field(const std::string& key) {
    for (const ModelOpInfo& op : model_ops())
        if (op.op == "building")
            for (const ModelFieldInfo& f : op.fields)
                if (f.key == key) return f;
    fail("internal", "the catalog has no building field '" + key + "'.", "Report this as an engine bug.");
}

double field_default(const std::string& key) {
    const ModelFieldInfo& f = building_field(key);
    return f.def && f.def->is_number() ? f.def->get<double>() : 0.0;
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

    // The node takes every setting the caller gave; the six that make buildings differ go through knobs, with their catalog range.
    Json node = Json::object({{"op", "building"}, {"id", "building"}, {"footprint", a["footprint"]}});
    Json knobs = Json::object();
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
    knob("roofPitch", "Slope of a gabled or shed roof in degrees.", 1, 0);
    knob("windowSpacing", "Distance between the centres of two windows in metres.", 0.1, spacingMin);
    knob("seed", "Picks the blind windows.", 1, 0);
    {
        Json k = Json::object({{"default", a.contains("roof") ? a["roof"] : Json("gabled")},
                               {"choices", Json::array({"flat", "gabled", "shed"})},
                               {"doc", "The kind of roof."}});
        knobs["roof"] = k;
        node["roof"] = Json::object({{"$knob", "roof"}});
    }
    for (const char* key : {"roofOverhang", "parapet", "wallThickness", "windowWidth", "windowHeight", "sillHeight",
                            "door", "doorWidth", "doorHeight", "blindChance", "floorSlabs", "wallMaterial",
                            "roofMaterial", "windowMaterial", "doorMaterial", "trimMaterial"})
        if (a.contains(key)) node[key] = a[key];

    Json args = Json::object({{"path", a.value("path", Json())}, {"nodes", Json::array({node})}, {"knobs", knobs}});
    for (const char* key : {"materials", "output", "doc", "overwrite", "bake"})
        if (a.contains(key)) args[key] = a[key];
    if (!args.contains("doc")) args["doc"] = "A building generated from its footprint (building.generate).";
    return create_model_document(projectDir, args);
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
    info.description = "Writes `path` (*.model.json under assets/) holding one `building` node "
                       "(docs/modeling/MODELING_SHAPES.md, \"Buildings\"): "
                       "walls of real thickness with window and door openings cut through them, a glass pane in each "
                       "window, floors, and a flat, "
                       "gabled or shed roof. `footprint` is the outline seen from above, [x, z] points in metres, "
                       "clockwise or anticlockwise, at "
                       "least 3 and at most 64; no edge may cross another (the error names the two edges). `floors`, "
                       "`floorHeight`, `roof`, "
                       "`roofPitch`, `windowSpacing` and `seed` are written as knobs the node refers to, so "
                       "model.variants draws buildings from the "
                       "document and model.edit changes them; the rest (`wallThickness`, `roofOverhang`, `parapet`, "
                       "`windowWidth`, `windowHeight`, "
                       "`sillHeight`, `door` (the footprint edge with the door, -1 for none), `doorWidth`, "
                       "`doorHeight`, `blindChance`, "
                       "`floorSlabs` and one material per part: `wallMaterial`, `roofMaterial`, `windowMaterial`, "
                       "`doorMaterial`, `trimMaterial`) "
                       "go on the node. `materials` names them as in model.create. A gabled or shed roof needs a "
                       "rectangular footprint: another "
                       "outline gets a flat roof and a warning. The document is checked first (every issue with its "
                       "JSON pointer) and nothing is "
                       "written when it has one. Example: "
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
        {"roof", prop("string", "flat, gabled or shed. Default gabled. A knob.")},
        {"roofPitch", prop("number", "Slope of a gabled or shed roof in degrees (1 to 75). Default 30. A knob.")},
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
}

}  // namespace fa::assets_detail
