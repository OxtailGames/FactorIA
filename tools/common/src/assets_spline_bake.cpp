// spline.bake_mesh: the SplineMesh of an entity of a scene file, written as a model document with one `spline` node (so it gets the LODs and
// colliders of any model, and ships as a file instead of being rebuilt when the scene loads), optionally with the entity changed to use the
// baked model. The mesh is the one the live component draws: the node holds the same fields and runs the same kernels
// (fa/scene/model_spline_op.h).
#include <algorithm>
#include <set>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/runtime/spline_mesh_system.h"
#include "fa/scene/components.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/model_spline_op.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"
#include "fa/tooling/model_bake.h"
#include "util.h"

namespace fa::assets_detail {

// assets_model.cpp
Json create_model_document(const std::string& projectDir, const Json& args);
Json generate_model_lods(const std::string& projectDir, const Json& args);
std::string model_document_path_arg(const std::string& arg, const char* what);

namespace {

Json prop(const char* type, const std::string& what) { return Json::object({{"type", type}, {"description", what}}); }

// The entity JSON of a scene file with this id or name (pre-order), and every id and name for "did you mean".
struct Found {
    Json* node = nullptr;
    Json* parent = nullptr;  // the node that lists it (for the pointer in messages)
    std::string pointer;
};
void find_entity(Json& list, const std::string& pointer, const std::string& key, Found& found,
                 std::vector<std::string>& names) {
    if (!list.is_array()) return;
    for (std::size_t i = 0; i < list.size(); ++i) {
        Json& e = list[i];
        if (!e.is_object()) continue;
        const std::string at = pointer + "/" + std::to_string(i);
        for (const char* k : {"id", "name"})
            if (e.contains(k) && e[k].is_string()) {
                names.push_back(e[k].get<std::string>());
                if (!found.node && e[k].get<std::string>() == key) {
                    found.node = &e;
                    found.pointer = at;
                }
            }
        if (e.contains("children")) find_entity(e["children"], at + "/children", key, found, names);
    }
}

Json* component(Json& entity, const char* type) {
    if (!entity.contains("components") || !entity["components"].is_object()) return nullptr;
    Json& c = entity["components"];
    return c.contains(type) && c[type].is_object() ? &c[type] : nullptr;
}

// The SplineJunction arms (enabled junctions) that name a spline, with their JSON pointers in the scene file.
struct JunctionArm {
    std::string pointer, junction;
};
void find_junction_arms(const Json& list, const std::string& pointer, const std::set<std::string>& keys,
                        std::vector<JunctionArm>& out) {
    if (!list.is_array()) return;
    for (std::size_t i = 0; i < list.size(); ++i) {
        const Json& e = list[i];
        if (!e.is_object()) continue;
        const std::string at = pointer + "/" + std::to_string(i);
        if (e.contains("components") && e["components"].is_object() && e["components"].contains("SplineJunction") &&
            e["components"]["SplineJunction"].is_object()) {
            const Json& j = e["components"]["SplineJunction"];
            const bool enabled = !j.contains("enabled") || !j["enabled"].is_boolean() || j["enabled"].get<bool>();
            if (enabled && j.contains("arms") && j["arms"].is_array())
                for (std::size_t k = 0; k < j["arms"].size(); ++k) {
                    const Json& arm = j["arms"][k];
                    if (arm.is_object() && arm.contains("spline") && arm["spline"].is_string() &&
                        keys.count(arm["spline"].get<std::string>()))
                        out.push_back({at + "/components/SplineJunction/arms/" + std::to_string(k),
                                       e.value("name", e.value("id", std::string("?")))});
                }
        }
        if (e.contains("children")) find_junction_arms(e["children"], at + "/children", keys, out);
    }
}

void add_warning(Json& result, const std::string& text) {
    if (!result.contains("warnings") || !result["warnings"].is_array()) result["warnings"] = Json::array();
    result["warnings"].push_back(text);
}

std::string text_of(const Json& v) { return v.is_string() ? v.get<std::string>() : std::string(); }

Json spline_bake_command(const std::string& projectDir, const Json& a) {
    check_arg_keys("spline.bake_mesh", a, "",
                   {"scene", "entity", "output", "lods", "collider", "replace", "dryRun", "overwrite"});
    const std::string sceneArg = tooling_detail::arg_string(a, "scene", true);
    const std::string entityArg = tooling_detail::arg_string(a, "entity", true);
    const std::string rel = model_document_path_arg(tooling_detail::arg_string(a, "output", true), "output");
    const bool replace = tooling_detail::arg_bool(a, "replace", false),
               dryRun = tooling_detail::arg_bool(a, "dryRun", false),
               overwrite = tooling_detail::arg_bool(a, "overwrite", false);
    int lods = 0;
    if (a.contains("lods") && !a["lods"].is_null()) {
        if (!a["lods"].is_number_integer() || a["lods"].get<long long>() < 0 || a["lods"].get<long long>() > 8)
            fail("invalid_argument", "/lods must be a whole number from 0 to 8 (how many lower-detail levels to make).",
                 "Example: \"lods\": 2. Leave it out or use 0 for none.");
        lods = int(a["lods"].get<long long>());
    }
    std::string collider = "none";
    if (a.contains("collider") && !a["collider"].is_null()) {
        collider = a["collider"].is_string() ? a["collider"].get<std::string>() : std::string("?");
        if (collider != "none" && collider != "mesh")
            fail("invalid_argument",
                 "/collider is '" + (a["collider"].is_string() ? collider : a["collider"].dump()) +
                     "', but the values are \"none\" and \"mesh\".",
                 "\"mesh\" adds a static body with a mesh collider of the baked model (it needs `replace`).");
    }
    const bool colliderGiven = a.contains("collider") && !a["collider"].is_null();
    if (collider != "none" && !replace)
        fail("invalid_argument",
             "/collider asks for a collider on the entity, but without `replace` the entity is not changed.",
             "Add \"replace\": true, or drop `collider`. (A collider can also be fitted to the model itself with "
             "model.game_ready.)");

    // ---- the scene and the entity
    if (!ends_with(to_lower(sceneArg), ".scene.json"))
        fail("invalid_argument", "/scene '" + sceneArg + "' does not end in .scene.json.",
             "Pass the project-relative scene file, e.g. \"scenes/main.scene.json\".");
    auto sceneNorm = fs::normalize_checked(sceneArg);
    if (!sceneNorm.ok() || sceneNorm->empty())
        fail("invalid_argument", "/scene: " + (sceneNorm.ok() ? sceneArg + " is empty" : sceneNorm.error().message),
             "Use a project-relative path such as \"scenes/main.scene.json\".");
    const std::string sceneRel = *sceneNorm;
    auto text = tooling_detail::read_file(project_file(projectDir, sceneRel));
    if (!text) fail("not_found", "/scene '" + sceneRel + "' does not exist.", "Pass the project-relative scene file.");
    auto parsed = parse_json(*text, sceneRel);
    if (!parsed.ok()) fail("invalid_document", sceneRel + ": " + parsed.error().message, parsed.error().hint);
    Json scene = std::move(*parsed);
    if (!scene.is_object() || !scene.contains("entities") || !scene["entities"].is_array())
        fail("invalid_document", "'" + sceneRel + "' has no \"entities\" list.",
             "A scene file is {\"format\": \"factoria.scene/1\", \"entities\": [...]}.");
    Found found;
    std::vector<std::string> names;
    find_entity(scene["entities"], "/entities", entityArg, found, names);
    std::sort(names.begin(), names.end());
    names.erase(std::unique(names.begin(), names.end()), names.end());
    if (!found.node)
        fail("not_found",
             "/entity '" + entityArg + "' is not an entity of '" + sceneRel + "'." + did_you_mean(entityArg, names),
             names.empty() ? "The scene has no entities." : "Entities are named by their id or name.");
    Json& entity = *found.node;
    const std::string entityName = text_of(entity.value("id", Json())).empty() ? entityArg : text_of(entity["id"]);

    // ---- an entity that was already baked: nothing to do (the second run of `replace`)
    Json* meshJson = component(entity, "SplineMesh");
    if (!meshJson) {
        Json* mr = component(entity, "MeshRenderer");
        std::string bakedOutput;
        if (mr && replace && mr->contains("mesh") && (*mr)["mesh"].is_string()) {
            auto old = tooling_detail::read_file(project_file(projectDir, rel));
            if (old) {
                auto oldJson = parse_json(*old, rel);
                if (oldJson.ok()) {
                    auto doc = parse_model_doc(*oldJson, rel);
                    if (doc.ok()) bakedOutput = model_document_output(*doc, rel);
                }
            }
            if (!bakedOutput.empty() && bakedOutput == (*mr)["mesh"].get<std::string>()) {
                Json result = Json::object({{"scene", sceneRel},
                                            {"entity", entityName},
                                            {"path", rel},
                                            {"output", bakedOutput},
                                            {"replaced", false},
                                            {"alreadyReplaced", true},
                                            {"dryRun", dryRun}});
                result["nextSteps"] = Json::array({"'" + entityName + "' already draws '" + bakedOutput +
                                                   "' and has no SplineMesh: nothing was changed."});
                return result;
            }
        }
        fail("no_spline_mesh",
             "/entity '" + entityName + "' has no SplineMesh component in '" + sceneRel +
                 "', so there is no mesh to bake.",
             entity.contains("prefab") ? "The entity is an instance of a prefab: its components live in the prefab "
                                         "file, so bake the entity of the prefab "
                                         "(or add a SplineMesh to the instance with scene.set_component)."
                                       : "Add one first: scene.set_component {\"entity\":\"" + entityName +
                                             "\",\"component\":\"SplineMesh\",\"data\":{\"profile\":\"road\"}} "
                                             "(docs/modeling/MODELING_SPLINES.md).");
    }
    // The entity with the Spline: this one, or the one SplineMesh.spline names.
    Json* splineEntity = &entity;
    const std::string splineRef = meshJson->contains("spline") ? text_of((*meshJson)["spline"]) : std::string();
    if (!splineRef.empty() && splineRef != entityName) {
        Found other;
        std::vector<std::string> unused;
        find_entity(scene["entities"], "/entities", splineRef, other, unused);
        if (!other.node)
            fail("not_found",
                 "/entity '" + entityName + "': SplineMesh.spline names '" + splineRef +
                     "', which is not an entity of '" + sceneRel + "'." + did_you_mean(splineRef, names),
                 "Fix SplineMesh.spline in the scene, or leave it empty to use the Spline of the same entity.");
        if (other.node != &entity) {  // the same entity named by its other name (id or name) is the entity itself
            splineEntity = other.node;
            if (replace)
                fail("invalid_argument",
                     "/replace: the mesh of '" + entityName + "' is made in the space of the entity '" + splineRef +
                         "' (its Spline), so a MeshRenderer on '" + entityName + "' would draw it in the wrong place.",
                     "Bake without `replace` and put the baked model on a child of '" + splineRef +
                         "', or move the SplineMesh onto the entity with the Spline.");
        }
    }
    Json* splineJson = component(*splineEntity, "Spline");
    if (!splineJson)
        fail(
            "no_spline",
            "/entity '" + entityName + "': " +
                (splineEntity == &entity
                     ? std::string("the entity has a SplineMesh but no Spline component")
                     : "the entity '" + splineRef + "' that SplineMesh.spline names has no Spline component") +
                " in '" + sceneRel + "'.",
            "Add one: scene.set_component {\"entity\":\"" + (splineEntity == &entity ? entityName : splineRef) +
                "\",\"component\":\"Spline\",\"data\":{\"points\":[{\"position\":[0,0,0]},{\"position\":[10,0,0]}]}}.");

    // ---- the node: the fields of the two components, in the space of the spline's entity (local space: the entity's own Transform
    // keeps placing the model, so the baked mesh draws where the live one did, and the same model serves any copy of the entity).
    Json node = Json::object({{"op", "spline"}, {"id", "spline"}});
    node["points"] = splineJson->contains("points") ? (*splineJson)["points"] : Spline{}.points;
    for (const Json* source : {splineJson, meshJson})
        for (auto it = source->begin(); it != source->end(); ++it)
            if (it.key() != "points" && model_spline_op_has_field(it.key()) &&
                !(it.key() == "profilePoints" && it.value().is_array() && it.value().empty()))  // [] = "use the preset"
                node[it.key()] = it.value();
    // ---- junctions: the live road stops short of every SplineJunction that names its spline (SplineMeshCache::trim_of).
    {
        std::set<std::string> keys;
        for (const char* k : {"id", "name"})
            if (splineEntity->contains(k) && (*splineEntity)[k].is_string())
                keys.insert((*splineEntity)[k].get<std::string>());
        std::vector<JunctionArm> arms;
        find_junction_arms(scene["entities"], "/entities", keys, arms);
        if (!arms.empty() && replace)
            fail("junction_trim",
                 arms[0].pointer + ": the junction '" + arms[0].junction + "' cuts the road '" + entityName +
                     "' back by a trim that its own SplineMesh sizes, so replacing the SplineMesh would leave the "
                     "junction without "
                     "a mouth (and the baked road whole, over the junction surface).",
                 "Bake without `replace` (the model is the trimmed road, to place by hand), or remove the junction "
                 "first "
                 "(delete its SplineJunction component) and bake again.");
        if (!arms.empty() && node.value("kind", std::string("extrude")) != "cable") {
            // The same system as the live scene: load it into a world and read the trim it applied to this SplineMesh.
            ensure_builtin_components();
            World world;
            load_scene(world, scene, sceneRel);
            SplineMeshCache cache;
            update_spline_meshes(world, cache, false);
            const Entity owner = world.find(entityName);
            const SplineMeshCache::State* st = owner != kNullEntity ? cache.find(owner) : nullptr;
            const Spline* sp = st ? world.get<Spline>(st->spline) : nullptr;
            if (st && sp && (st->trimStart > 0.0 || st->trimEnd > 0.0)) {
                const double len = build_spline_curve(*sp).length;
                double s0 = node.value("rangeStart", 0.0), s1 = node.value("rangeEnd", -1.0);
                s0 = std::max(std::clamp(s0, 0.0, len), st->trimStart);
                s1 = (s1 < 0.0 ? len : std::min(s1, len)) - st->trimEnd;
                if (!(s1 - s0 > 1e-3))
                    fail("junction_trim",
                         arms[0].pointer + ": the junctions cut " + std::to_string(st->trimStart) +
                             " m from the start and " + std::to_string(st->trimEnd) + " m from the end of the " +
                             std::to_string(len) + " m spline of '" + entityName + "': nothing is left to bake.",
                         "Lower cornerRadius of the junction, or make the road longer.");
                node["rangeStart"] = double(float(s0));  // the document reads floats: write what it will read
                node["rangeEnd"] = double(float(s1));
            }
        }
    }
    // The collider of the live SplineMesh: with `replace` it must not be lost without a word.
    const std::string liveCollider =
        meshJson->contains("collider") ? text_of((*meshJson)["collider"]) : std::string("none");
    std::vector<std::string> colliderNotes;
    if (replace && !colliderGiven && (liveCollider == "mesh" || liveCollider == "segments")) {
        collider = "mesh";
        colliderNotes.push_back(
            "The SplineMesh had collider \"" + liveCollider +
            "\": the entity gets one static mesh collider of the baked model (collider \"none\" skips it).");
    } else if (replace && collider != "mesh" && liveCollider != "none" && !liveCollider.empty())
        colliderNotes.push_back(
            std::string("The SplineMesh had collider \"") + liveCollider +
            (liveCollider == "pieces" ? "\" (convex pieces), which cannot be baked" : "\"") +
            ": the entity has no collider after `replace`. Pass collider \"mesh\" for a static mesh "
            "collider, or fit one to the model with model.game_ready.");
    Json documentJson = Json::object({{"format", kModelDocFormat},
                                      {"doc", "The SplineMesh of '" + entityName + "' in " + sceneRel +
                                                  ", baked by spline.bake_mesh (local space of its Spline)."},
                                      {"nodes", Json::array({node})}});
    {
        std::vector<ModelIssue> issues;
        auto doc = parse_model_doc(documentJson, rel, &issues);
        if (!doc.ok()) {
            Json list = Json::array();
            for (const ModelIssue& i : issues)
                list.push_back(Json::object({{"pointer", i.pointer}, {"message", i.message}, {"hint", i.hint}}));
            throw CommandError(
                "invalid_document",
                "The SplineMesh of '" + entityName + "' makes an invalid model document: " + doc.error().message +
                    " Nothing was written.",
                "Fix the SplineMesh or Spline of the entity in the scene; each issue has its pointer inside the "
                "document's node (/nodes/0/<field>, the field of the component with the same name).",
                Json::object({{"path", rel}, {"issues", list}}));
        }
    }
    if (replace) {
        const Json* mr = component(entity, "MeshRenderer");
        auto doc = parse_model_doc(documentJson, rel);
        const std::string planned = model_document_output(*doc, rel);
        if (mr && mr->contains("mesh") && (*mr)["mesh"].is_string() && !(*mr)["mesh"].get<std::string>().empty() &&
            (*mr)["mesh"].get<std::string>() != planned)
            fail("existing_mesh_renderer",
                 "/replace: '" + entityName + "' already has a MeshRenderer that draws '" +
                     (*mr)["mesh"].get<std::string>() + "', and replace would overwrite it with '" + planned + "'.",
                 "Remove that MeshRenderer (or its mesh) first, or bake onto an entity that has none.");
    }
    std::error_code ec;
    if (!overwrite && stdfs::exists(project_file(projectDir, rel), ec))
        fail("exists", "/output '" + rel + "' already exists.",
             "Pass overwrite: true to replace it (it is made again from the entity), or choose another output.");
    (void)project_write_file(projectDir, rel);  // refuse a path outside the project before anything is written

    Json result;
    if (dryRun) {
        ProjectRootGuard root(projectDir);
        auto doc = parse_model_doc(documentJson, rel);
        auto built = evaluate_model(*doc);
        if (!built.ok())
            fail("failed", "The SplineMesh of '" + entityName + "' does not build: " + built.error().message,
                 built.error().hint);
        result = Json::object({{"path", rel},
                               {"output", model_document_output(*doc, rel)},
                               {"vertices", built->data.vertex_count()},
                               {"triangles", built->data.triangle_count()},
                               {"written", false}});
        for (const std::string& w : built->warnings) add_warning(result, w);
    } else {
        Json args = Json::object({{"path", rel},
                                  {"nodes", documentJson["nodes"]},
                                  {"doc", documentJson["doc"]},
                                  {"overwrite", overwrite},
                                  {"bake", lods == 0}});
        result = create_model_document(projectDir, args);
        if (lods > 0) {
            Json lodResult = generate_model_lods(
                projectDir, Json::object({{"model", rel}, {"levels", lods}, {"bake", true}, {"overwrite", overwrite}}));
            result["lods"] = lodResult["levels"];
            if (lodResult.contains("prefab")) result["prefab"] = lodResult["prefab"];
            result["output"] = lodResult["output"];
            result["bake"] = lodResult["bake"];
            if (lodResult.contains("notes")) result["notes"] = lodResult["notes"];
            if (lodResult["levels"].empty())
                add_warning(result, "No lower-detail level was made: the mesh has too few triangles (see notes).");
            if (lodResult.contains("extras")) result["extras"] = lodResult["extras"];
        }
        if (result.contains("bake") && result["bake"].is_object() &&
            result["bake"].value("state", std::string()) == "failed")
            throw CommandError("failed",
                               "The model document '" + rel + "' was written but baking it failed: " +
                                   result["bake"].value("message", std::string()) + " The scene was not changed.",
                               result["bake"].value("hint", std::string()));
    }
    result["scene"] = sceneRel;
    result["entity"] = entityName;
    result["space"] = "local";
    result["dryRun"] = dryRun;
    const std::string output = result.value("output", std::string());

    // ---- replace: the entity draws the baked model instead of rebuilding the mesh
    result["replaced"] = false;
    if (replace) {
        Json components = entity["components"];
        Json renderer = components.contains("MeshRenderer") && components["MeshRenderer"].is_object()
                            ? components["MeshRenderer"]
                            : Json::object();
        renderer["mesh"] = output;
        for (const char* k : {"material", "texture", "color", "castShadows"})
            if (meshJson->contains(k)) renderer[k] = (*meshJson)[k];
        if (lods > 0 && !dryRun && result.contains("prefab")) {
            auto prefabText = tooling_detail::read_file(project_file(projectDir, result["prefab"].get<std::string>()));
            auto prefab =
                prefabText ? parse_json(*prefabText, result["prefab"].get<std::string>()) : Result<Json>(Json());
            if (prefab.ok() && prefab->is_object() && prefab->contains("entity") &&
                (*prefab)["entity"].contains("components") &&
                (*prefab)["entity"]["components"].contains("MeshRenderer")) {
                const Json& pr = (*prefab)["entity"]["components"]["MeshRenderer"];
                for (const char* k : {"lods", "lodMode"})
                    if (pr.contains(k)) renderer[k] = pr[k];
            }
        }
        if (lods == 0) {  // a chain left by an older bake would point at levels this model no longer has
            renderer.erase("lods");
            renderer.erase("lodMode");
        }
        for (const std::string& note : colliderNotes) add_warning(result, note);
        components.erase("SplineMesh");
        components["MeshRenderer"] = renderer;
        if (collider == "mesh") {
            if (components.contains("Collider3D"))
                add_warning(result, "The entity already has a Collider3D: it was kept as it is.");
            else {
                if (components.contains("RigidBody3D") && components["RigidBody3D"].is_object() &&
                    components["RigidBody3D"].value("type", std::string("dynamic")) != "static")
                    add_warning(
                        result,
                        "The entity's RigidBody3D is not static: a mesh collider only works on a static body. Set its "
                        "type to \"static\" or use a convex collider.");
                if (!components.contains("RigidBody3D")) components["RigidBody3D"] = Json::object({{"type", "static"}});
                components["Collider3D"] = Json::object({{"shape", "mesh"}, {"mesh", output}});
            }
        }
        if (!dryRun) {
            entity["components"] = components;
            auto saved =
                tooling_detail::write_file(project_write_file(projectDir, sceneRel), dump_scene_json(scene), nullptr);
            if (!saved)
                throw CommandError(
                    "failed",
                    "The model '" + output + "' was written but the scene '" + sceneRel + "' could not be saved.",
                    "Check that the scene file is writable, then run spline.bake_mesh again with `replace` and "
                    "`overwrite` (the model is made again; without `overwrite` the run stops at \"exists\").");
            result["replaced"] = true;
        } else {
            result["wouldReplace"] = true;
        }
    }
    Json steps = Json::array();
    if (dryRun)
        steps.push_back("Nothing was written. Run again without dryRun to write '" + rel + "' and bake '" + output +
                        "'.");
    else if (replace)
        steps.push_back("'" + entityName + "' in '" + sceneRel + "' now draws '" + output +
                        "' with no SplineMesh. Reload the scene (scene.reload) if it is open.");
    else
        steps.push_back("Use '" + output +
                        "' as the `mesh` of a MeshRenderer, or run again with replace: true to change '" + entityName +
                        "' in the scene.");
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

void register_spline_bake_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "spline.bake_mesh";
    info.category = "assets";
    info.readOnly = false;
    info.summary = "Bake the SplineMesh of an entity of a scene file into a model document and a .glb (with LODs), and "
                   "optionally make "
                   "the entity draw it.";
    info.description =
        "Writes `output` (*.model.json under assets/): one `spline` node with the fields of the entity's Spline and "
        "SplineMesh, and bakes it "
        "to a .glb. It is the mesh the live component draws, vertex for vertex, in the LOCAL space of the Spline's "
        "entity, so the "
        "entity's Transform keeps placing it. `lods` (1 to 8) makes lower levels, `replace` swaps the SplineMesh in "
        "the scene file for a "
        "MeshRenderer (`collider` \"mesh\" adds a static mesh collider), `dryRun` writes nothing "
        "(docs/modeling/MODELING_SPLINES.md, \"Baking\"). Example: "
        "{\"scene\":\"scenes/main.scene.json\",\"entity\":\"road\",\"output\":\"assets/models/"
        "road.model.json\",\"lods\":2,"
        "\"replace\":true}" FA_COMMAND_DETAILS "`entity` is the id or name of the entity with the SplineMesh in the "
        "scene file `scene`; a name that is not there suggests the "
        "closest one, and an entity without a SplineMesh or a Spline says which component to add. With `replace` the "
        "entity loses its "
        "SplineMesh and gets a MeshRenderer of the baked model with the material, texture, colour, shadows and LODs; "
        "the scene is written "
        "last, so a failed bake changes nothing. A second run with `replace` finds the entity already baked and "
        "changes nothing. "
        "`replace` needs the SplineMesh on the entity that has the Spline; a prefab instance whose SplineMesh is in "
        "the prefab file is "
        "not changed (bake the prefab's own entity). `overwrite` replaces an existing document and .glb. The document "
        "is checked first and "
        "nothing is written when it has an issue.";
    Json props = Json::object({
        {"scene", prop("string", "The scene file, project-relative, ending in .scene.json.")},
        {"entity", prop("string", "The id or name of the entity with the SplineMesh (and, unless SplineMesh.spline "
                                  "names another entity, the Spline).")},
        {"output",
         prop("string", "The model document to write, project-relative, under assets/, ending in .model.json.")},
        {"lods",
         Json::object({{"type", "integer"},
                       {"minimum", 0},
                       {"maximum", 8},
                       {"description", "Lower-detail levels to make (model.generate_lods). Default 0: none."}})},
        {"collider",
         Json::object(
             {{"type", "string"},
              {"enum", Json::array({"none", "mesh"})},

              {"description",
               "mesh: with `replace`, add a static body with a mesh collider of the baked model; none: no collider. "
               "Default with `replace`: mesh when the SplineMesh had a mesh or segments collider, else none."}})},
        {"replace", prop("boolean", "Change the entity in the scene file: remove its SplineMesh, add a MeshRenderer of "
                                    "the baked model. Default false.")},
        {"dryRun", prop("boolean", "Check and measure only; write nothing. Default false.")},
        {"overwrite", prop("boolean", "Replace `output` (and its .glb) when it exists. Default false.")},
    });
    info.inputSchema = Json::object({{"type", "object"},
                                     {"required", Json::array({"scene", "entity", "output"})},
                                     {"additionalProperties", false},
                                     {"properties", props}});
    mark_paths(info.inputSchema, "write", {"scene", "output"});
    registry.add(info, [projectDir](const Json& args) {
        return spline_bake_command(projectDir, args.is_null() ? Json::object() : args);
    });
    declare_command_capabilities(registry, {{"spline.bake_mesh", capability_sets::writes_project()}});
}

}  // namespace fa::assets_detail
