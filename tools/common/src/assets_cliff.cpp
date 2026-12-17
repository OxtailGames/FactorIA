// rock.cliff: a wall of rock along a Spline of a scene (M110) or along the edge of a Terrain3D. It samples the line, writes a *.model.json with
// one `cliff` node (strata, noise and a LOD1), bakes it and puts an entity with the baked mesh and a static mesh collider into the scene file
// (docs/modeling/MODELING_SHAPES.md, "Cliffs"). The points of the node are relative to the first point, where the entity stands.
#include <algorithm>
#include <cmath>
#include <format>
#include <set>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/components_world.h"
#include "fa/scene/model_cliff.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/serialize.h"
#include "fa/scene/spline.h"
#include "fa/scene/terrain.h"
#include "fa/scene/world.h"
#include "fa/tooling/model_bake.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kCommand = "rock.cliff";

[[noreturn]] void bad(const std::string& pointer, const std::string& what, const std::string& hint) {
    arg_error(kCommand, pointer, what, hint);
}

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

std::string text_of(const Json& v) { return v.is_string() ? v.get<std::string>() : std::string(); }

void collect_names(const Json& list, std::set<std::string>& out) {
    if (!list.is_array()) return;
    for (const Json& e : list) {
        if (!e.is_object()) continue;
        for (const char* k : {"id", "name"})
            if (e.contains(k) && e[k].is_string()) out.insert(e[k].get<std::string>());
        if (e.contains("children")) collect_names(e["children"], out);
    }
}

double number_arg(const Json& a, const char* key, double def, double lo, double hi, const char* hint) {
    if (!a.contains(key) || a[key].is_null()) return def;
    if (!a[key].is_number() || !(a[key].get<double>() >= lo && a[key].get<double>() <= hi))
        bad(std::string("/") + key,
            std::format("expected a number from {:g} to {:g}, got {}.", lo, hi, describe_json_value(a[key])), hint);
    return a[key].get<double>();
}

// Points along the line every `step` metres, at most `kModelCliffMaxPoints`: the step grows to fit and `used` says what it became.
struct Line {
    std::vector<Vec3> points;  // world
    double length = 0, step = 0;
    bool stepRaised = false;
};

Line spline_line(const World& world, Entity e, double step, const std::string& name) {
    const Spline* sp = world.get<Spline>(e);
    if (!sp) bad("/spline", "'" + name + "' has no Spline component.", "Add one first (docs/SPLINES.md).");
    if (sp->space == SplineSpace::Space2D)
        bad("/spline", "the Spline of '" + name + "' is a 2D spline; a cliff stands in 3D.",
            "Use a Spline with \"space\": \"3d\".");
    const SplineCurve curve = build_spline_curve(*sp);
    Line line;
    line.length = curve.length;
    if (!(curve.length > 0.1) || curve.pointCount < 2)
        bad("/spline", "the Spline of '" + name + "' has no length.", "Give it at least two points apart.");
    const double limit = double(kModelCliffMaxPoints - 2);
    line.step = std::max(step, curve.length / limit);
    line.stepRaised = line.step > step + 1e-9;
    const Mat4 m = world.world_matrix(e);
    for (const SplineSample& s : spline_samples_uniform(curve, line.step))
        line.points.push_back(m.transform_point(s.position));
    // The last sample can sit just short of the end (an open line) or of the first point (a closed one): a point closer than a
    // quarter of a step to the one before would give a tiny segment, or two points in the same place. An open line keeps its
    // end and drops the sample before it; a closed one drops its last sample, as the first point closes it.
    const float tooClose = float(0.25 * line.step);
    if (curve.closed) {
        if (line.points.size() > 2 && length(line.points.back() - line.points.front()) < tooClose)
            line.points.pop_back();
        line.points.push_back(line.points.front());
    } else if (line.points.size() > 2 && length(line.points.back() - line.points[line.points.size() - 2]) < tooClose) {
        line.points.erase(line.points.end() - 2);
    }
    return line;
}

Line terrain_line(const World& world, Entity e, const std::string& edge, double step, double inset,
                  const std::string& name) {
    const Terrain3D* t = world.get<Terrain3D>(e);
    if (!t)
        bad("/terrain", "'" + name + "' has no Terrain3D component.", "Add one first (docs/BIG_WORLDS_TERRAIN.md).");
    const float hx = 0.5f * t->size.x - float(inset), hz = 0.5f * t->size.y - float(inset);
    if (hx <= 1 || hz <= 1)
        bad("/inset",
            std::format("an inset of {:g} m leaves nothing of a terrain {:g} x {:g} m.", inset, t->size.x, t->size.y),
            "Lower `inset`.");
    // Local corners, going round: north-west, north-east, south-east, south-west ("north" is -z, "east" +x, as the editor's compass).
    const Vec3 nw{-hx, 0, -hz}, ne{hx, 0, -hz}, se{hx, 0, hz}, sw{-hx, 0, hz};
    std::vector<Vec3> route;
    if (edge == "north")
        route = {nw, ne};
    else if (edge == "east")
        route = {ne, se};
    else if (edge == "south")
        route = {se, sw};
    else if (edge == "west")
        route = {sw, nw};
    else
        route = {nw, ne, se, sw, nw};
    double length = 0;
    for (std::size_t k = 1; k < route.size(); ++k) length += double(fa::length(route[k] - route[k - 1]));
    Line line;
    line.length = length;
    // Corners are always points, so a ring keeps its square corners; the pieces share what is left of the point budget.
    const std::size_t legs = route.size() - 1;
    const double budget = double(kModelCliffMaxPoints - 1 - legs);
    line.step = std::max(step, length / std::max(budget, 1.0));
    line.stepRaised = line.step > step + 1e-9;
    const Mat4 m = world.world_matrix(e);
    for (std::size_t k = 0; k < legs; ++k) {
        const Vec3 a = route[k], b = route[k + 1];
        const double len = double(fa::length(b - a));
        const int pieces = std::max(1, int(std::ceil(len / line.step)));
        for (int i = 0; i < pieces; ++i) {
            const Vec3 l = a + (b - a) * (float(i) / float(pieces));
            line.points.push_back(m.transform_point(l));
        }
    }
    line.points.push_back(m.transform_point(route.back()));
    for (Vec3& p : line.points) {
        float h = 0;
        if (!terrain_height_at(world, e, p.x, p.z, h, true))
            bad("/terrain", std::format("the terrain '{}' has no height at ({:.1f}, {:.1f}).", name, p.x, p.z),
                "The heightmap may be missing or not load: terrain.info shows why.");
        p.y = h;
    }
    return line;
}

// The strata of a wall `height` metres tall, from its foot: five layers of hard and soft rock.
Json default_strata(double height) {
    auto layer = [&](double at, const char* color, double hardness, double erosion) {
        return Json::object(
            {{"height", round3(at * height)}, {"color", color}, {"hardness", hardness}, {"erosion", erosion}});
    };
    return Json::array({layer(0.16, "#8d8374", 0.9, 0.3), layer(0.30, "#6d6558", 0.2, 0.9),
                        layer(0.52, "#a39a88", 0.85, 0.4), layer(0.70, "#7a7164", 0.3, 0.85),
                        layer(1.0, "#9a917f", 0.8, 0.4)});
}

Json cliff_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kCommand, a, "",
                   {"scene", "path", "spline", "terrain", "edge", "inset", "height", "depth", "step", "seed", "strata",
                    "entity", "collider", "voxelSize", "bake", "place", "dryRun", "overwrite"});
    // ---- the arguments
    if (!a.contains("path") || !a["path"].is_string())
        bad("/path", "missing: the model document to write.",
            "Example: "
            "{\"scene\":\"scenes/main.scene.json\",\"path\":\"assets/models/cliff.model.json\",\"spline\":\"ridge\"}.");
    auto norm = fs::normalize_checked(a["path"].get<std::string>());
    if (!norm.ok() || norm->empty() || !starts_with(*norm, "assets/") || !ends_with(to_lower(*norm), kModelDocSuffix))
        bad("/path", "'" + a["path"].get<std::string>() + "' is not a model document under assets/.",
            "Example: \"assets/models/cliff.model.json\".");
    const std::string rel = *norm;
    if (!a.contains("scene") || !a["scene"].is_string())
        bad("/scene", "missing: the scene file with the spline or the terrain.",
            "Example: \"scenes/main.scene.json\".");
    auto sceneNorm = fs::normalize_checked(a["scene"].get<std::string>());
    if (!sceneNorm.ok() || sceneNorm->empty() || !ends_with(to_lower(*sceneNorm), ".scene.json"))
        bad("/scene", "'" + a["scene"].get<std::string>() + "' is not a *.scene.json file.",
            "Example: \"scenes/main.scene.json\".");
    const std::string sceneRel = *sceneNorm;
    const bool hasSpline = a.contains("spline") && !a["spline"].is_null(),
               hasTerrain = a.contains("terrain") && !a["terrain"].is_null();
    if (hasSpline == hasTerrain)
        bad(hasSpline ? "/terrain" : "/spline",
            hasSpline ? "`spline` and `terrain` were both given." : "neither `spline` nor `terrain` was given.",
            "Pass `spline` (the id or name of an entity with a Spline) to follow a curve, or `terrain` (an entity with "
            "a Terrain3D) for its edge.");
    const std::string lineArg = text_of(hasSpline ? a["spline"] : a["terrain"]);
    if (lineArg.empty())
        bad(hasSpline ? "/spline" : "/terrain", "expected the id or name of an entity.", "Example: \"ridge\".");
    std::string edge = "all";
    if (a.contains("edge") && !a["edge"].is_null()) {
        edge = text_of(a["edge"]);
        const std::vector<std::string> edges = {"north", "east", "south", "west", "all"};
        if (!hasTerrain)
            bad("/edge", "`edge` only goes with `terrain`.", "Remove it, or use `terrain` instead of `spline`.");
        if (std::find(edges.begin(), edges.end(), edge) == edges.end())
            bad("/edge", "'" + (a["edge"].is_string() ? edge : a["edge"].dump()) + "' is not an edge of a terrain.",
                did_you_mean(edge, edges) + " Edges: north (-z), east (+x), south (+z), west (-x), all.");
    }
    if (hasSpline && a.contains("inset") && !a["inset"].is_null())
        bad("/inset", "`inset` only goes with `terrain`.", "Remove it.");
    const double height = number_arg(a, "height", 8, 0.5, 200, "The wall rises this far above the line, metres.");
    const double depth = number_arg(a, "depth", 3, 0.5, 100, "The thickness of the wall, metres.");
    const double step =
        number_arg(a, "step", 4, 0.5, 200,
                   "Metres between the points of the line (raised when there would be more than 64 points).");
    const double inset = number_arg(a, "inset", 0.5 * depth, 0, 2000, "Metres in from the edge of the terrain.");
    const double seed = number_arg(a, "seed", 1, 0, 2000000000, "A whole number: the same seed gives the same cliff.");
    if (seed != std::floor(seed)) bad("/seed", "expected a whole number.", "Example: 3.");
    if (a.contains("voxelSize") && !a["voxelSize"].is_null() &&
        (!a["voxelSize"].is_number() || a["voxelSize"].get<double>() < 0.01 || a["voxelSize"].get<double>() > 20))
        bad("/voxelSize", "expected a number from 0.01 to 20 (metres).",
            "Left out, a size is chosen so the wall fits the mesher's limits.");
    const bool strata = tooling_detail::arg_bool(a, "strata", true),
               collider = tooling_detail::arg_bool(a, "collider", true),
               bake = tooling_detail::arg_bool(a, "bake", true), place = tooling_detail::arg_bool(a, "place", true),
               dryRun = tooling_detail::arg_bool(a, "dryRun", false),
               overwrite = tooling_detail::arg_bool(a, "overwrite", false);

    // ---- the scene, the entity and its line
    auto text = tooling_detail::read_file(project_file(projectDir, sceneRel));
    if (!text) bad("/scene", "'" + sceneRel + "' does not exist.", "Pass the project-relative scene file.");
    auto parsed = parse_json(
        starts_with(*text, "\xEF\xBB\xBF") ? std::string_view(*text).substr(3) : std::string_view(*text), sceneRel);
    if (!parsed.ok()) fail("invalid_document", sceneRel + ": " + parsed.error().message, parsed.error().hint);
    Json scene = std::move(*parsed);
    if (!scene.is_object() || !scene.contains("entities") || !scene["entities"].is_array())
        fail("invalid_document", "'" + sceneRel + "' has no \"entities\" list.",
             "A scene file is {\"format\": \"factoria.scene/1\", \"entities\": [...]}.");
    ProjectRootGuard root(projectDir);
    ensure_builtin_components();
    World world;
    load_scene(world, scene, sceneRel);
    const Entity source = world.find(lineArg);
    std::set<std::string> names;
    collect_names(scene["entities"], names);
    if (source == kNullEntity)
        bad(hasSpline ? "/spline" : "/terrain", "'" + lineArg + "' is not an entity of '" + sceneRel + "'.",
            did_you_mean(lineArg, std::vector<std::string>(names.begin(), names.end())));
    Line line =
        hasSpline ? spline_line(world, source, step, lineArg) : terrain_line(world, source, edge, step, inset, lineArg);
    if (line.points.size() < 2)
        bad(hasSpline ? "/spline" : "/terrain", "the line has fewer than two points.", "Lengthen it.");

    // ---- the document: points relative to the first one, where the entity stands
    const Vec3 origin = line.points.front();
    Json pts = Json::array();
    Vec3 lo = line.points.front() - origin, hi = lo;
    for (const Vec3& p : line.points) {
        const Vec3 r = p - origin;
        pts.push_back(Json::array({round3(r.x), round3(r.y), round3(r.z)}));
        lo = {std::min(lo.x, r.x), std::min(lo.y, r.y), std::min(lo.z, r.z)};
        hi = {std::max(hi.x, r.x), std::max(hi.y, r.y), std::max(hi.z, r.z)};
    }
    const double amplitude = std::clamp(0.04 * height, 0.1, 0.8);
    Json node = Json::object({{"op", "cliff"},
                              {"id", "cliff"},
                              {"part", "cliff"},
                              {"material", "rock"},
                              {"points", pts},
                              {"height", height},
                              {"depth", depth},
                              {"noiseAmplitude", round3(amplitude)},
                              {"noiseFrequency", round3(std::clamp(6.0 / height, 0.15, 1.5))},
                              {"noiseOctaves", 3},
                              {"noiseSeed", int(seed)}});
    if (strata) {
        node["strata"] = default_strata(height);
        node["strataDepth"] = round3(std::clamp(0.04 * height, 0.05, 0.6));
    }
    // A voxel size that keeps the grid under the mesher's limits: the cliff op's own check (the same arithmetic as the mesher) says when
    // a size is too small, and the size grows by a sixth until it is not.
    double voxel = a.contains("voxelSize") && !a["voxelSize"].is_null() ? a["voxelSize"].get<double>() : 0.0;
    if (voxel <= 0) {
        voxel = 0.25;
        for (int tries = 0; tries < 60; ++tries) {
            node["voxelSize"] = round3(voxel);
            bool tooSmall = false;
            for (const ModelIssue& i : model_cliff_problems(model_cliff_op_read(node)))
                if (i.pointer == "/voxelSize") tooSmall = true;
            if (!tooSmall) break;
            voxel = std::ceil(voxel * 1.17 * 1000) / 1000;
        }
    }
    node["voxelSize"] = round3(voxel);
    const std::string name = a.contains("entity") && a["entity"].is_string() && !a["entity"].get<std::string>().empty()
                                 ? a["entity"].get<std::string>()
                                 : "cliff";
    Json documentJson = Json::object(
        {{"format", kModelDocFormat},
         {"doc", std::string("A cliff along ") + (hasSpline ? "the Spline '" : "the ") +
                     (hasSpline ? lineArg + "'" : edge + " edge of the terrain '" + lineArg + "'") + " of " + sceneRel +
                     ", made by rock.cliff. Points are relative to the first one, where the entity stands."},
         {"materials",
          Json::object({{"rock", Json::object({{"color", Json::array({0.8, 0.78, 0.74, 1})}, {"roughness", 0.95}})}})},
         {"gameReady", Json::object({{"lods", Json::array({Json::object({{"ratio", 0.25}})})}})},
         {"nodes", Json::array({node})}});
    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(documentJson, rel, &issues);
    if (!doc.ok()) {
        Json list = Json::array();
        for (const ModelIssue& i : issues)
            list.push_back(Json::object({{"pointer", i.pointer}, {"message", i.message}, {"hint", i.hint}}));
        throw CommandError(
            "invalid_document",
            "The cliff makes an invalid model document: " + doc.error().message + " Nothing was written.",
            issues.empty()
                ? doc.error().hint
                : "First issue " + issues.front().pointer + ": " + issues.front().message + " " + issues.front().hint);
    }
    const std::string output = model_document_output(*doc, rel);
    const std::string lod = output.substr(0, output.size() - 4) + ".lod1.glb";
    std::error_code ec;
    if (!overwrite && !dryRun && std::filesystem::exists(project_file(projectDir, rel), ec))
        fail("exists", "/path '" + rel + "' already exists.",
             "Pass overwrite: true to make it again, or choose another path.");
    (void)project_write_file(projectDir, rel);  // refuse a path outside the project before anything is written

    // ---- the entity
    std::string id = name;
    for (int n = 2; names.count(id); ++n) id = name + "_" + std::to_string(n);
    Json components = Json::object(
        {{"Transform",
          Json::object({{"position", Json::array({round3(origin.x), round3(origin.y), round3(origin.z)})}})},
         {"MeshRenderer", Json::object({{"mesh", output}})}});
    if (collider) {
        components["RigidBody3D"] = Json::object({{"type", "static"}});
        components["Collider3D"] = Json::object({{"shape", "mesh"}, {"mesh", output}});
    }
    Json result = Json::object({{"document", rel},
                                {"mesh", output},
                                {"lod1", lod},
                                {"scene", sceneRel},
                                {"entity", id},
                                {"position", Json::array({round3(origin.x), round3(origin.y), round3(origin.z)})},
                                {"points", line.points.size()},
                                {"length", round3(line.length)},
                                {"step", round3(line.step)},
                                {"voxelSize", round3(voxel)},
                                {"dryRun", dryRun}});
    Json warnings = Json::array();
    if (line.stepRaised)
        warnings.push_back(std::format("The line is {:.0f} m long: the step was raised to {:.1f} m to keep at most {} "
                                       "points. Make several cliffs for a finer outline.",
                                       line.length, line.step, kModelCliffMaxPoints));
    if (dryRun) {
        auto built = evaluate_model(*doc);
        if (!built.ok()) fail("failed", "The cliff does not build: " + built.error().message, built.error().hint);
        result["triangles"] = built->data.triangle_count();
        for (const std::string& w : built->warnings) warnings.push_back(w);
    } else {
        std::string err;
        if (!tooling_detail::write_file(project_write_file(projectDir, rel), dump_json(documentJson), &err))
            fail("failed", "Cannot write '" + rel + "': " + err, "Check that the folder is writable.");
        if (bake) {
            auto b = bake_model_document(projectDir, rel, {false, overwrite});
            if (!b.ok())
                fail("failed", "The document " + rel + " was written but did not bake: " + b.error().message,
                     b.error().hint.empty() ? "model.info {\"path\":\"" + rel + "\"} lists what is wrong."
                                            : b.error().hint);
            result["triangles"] = b->build.stats.triangles;
            result["files"] = b->extras;
            for (const std::string& w : b->warnings) warnings.push_back(w);
        } else {
            warnings.push_back("bake is false: the .glb is not made until model.bake runs (or factoria export).");
        }
        if (place) {
            Json entity = Json::object({{"id", id}, {"name", id}, {"components", components}});
            scene["entities"].push_back(entity);
            if (!tooling_detail::write_file(project_write_file(projectDir, sceneRel), dump_scene_json(scene), nullptr))
                throw CommandError(
                    "failed",
                    "The model '" + rel + "' was written but the scene '" + sceneRel + "' could not be saved.",
                    "Check that the scene file is writable, then run rock.cliff again with overwrite: true.");
        }
    }
    result["placed"] = place && !dryRun;
    result["components"] = components;
    if (!warnings.empty()) result["warnings"] = warnings;
    Json steps = Json::array();
    if (dryRun)
        steps.push_back("Nothing was written. Run again without dryRun to write '" + rel + "' and place the entity.");
    else if (place)
        steps.push_back("'" + id + "' is in '" + sceneRel +
                        "' at `position`. Reload the scene (scene.reload) if it is open.");
    else
        steps.push_back("Place it yourself: scene.spawn with the `components` of this result at `position`.");
    steps.push_back(
        "The document is an ordinary model: model.edit changes `height`, `depth`, the noise or a layer of `strata`.");
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

void register_cliff_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = false;
    info.summary = "Make a cliff (a wall of layered rock) along a Spline of a scene or the edge of a terrain: write "
                   "and bake the model, place the entity.";
    info.description = "Samples a line, writes `path` (a *.model.json with one `cliff` node: `height` above the line, "
                       "`depth` thick, rock noise and "
                       "`strata` of hard and soft layers with their own colours) with a LOD1, bakes it to a .glb and "
                       "adds an entity with a MeshRenderer and a "
                       "static mesh collider to `scene`. The line is the curve of the Spline of the entity `spline` "
                       "(in world space, so its Transform counts), or "
                       "an `edge` of the Terrain3D of the entity `terrain` (north is -z, east +x; `all` goes round the "
                       "four sides) at the height of the "
                       "ground, `inset` metres in from the edge. The points of the document are relative to the first "
                       "one, where the entity stands. At most 64 "
                       "points: the `step` grows to fit, and a warning says so. Example: "
                       "{\"scene\":\"scenes/main.scene.json\",\"path\":\"assets/models/ridge.model.json\","
                       "\"spline\":\"ridge\",\"height\":12,\"depth\":4}" FA_COMMAND_DETAILS
                       "`height` (0.5 to 200, default 8) and `depth` (0.5 to 100, default 3) are in metres. `step` "
                       "(default 4): metres between points. `seed`: "
                       "the noise pattern (default 1). `strata`: false leaves the rock plain. `entity`: the name of "
                       "the new entity (default \"cliff\"; a number "
                       "is added when it exists). `collider`: false leaves out the mesh collider. `voxelSize`: left "
                       "out, a size is chosen so the wall fits the "
                       "sdf mesher's limits. `bake`: false only writes the document. `place`: false writes the model "
                       "but leaves the scene alone; the result "
                       "then carries `position` and `components` for scene.spawn. `dryRun`: evaluates and writes "
                       "nothing. `overwrite`: replaces the document. "
                       "To tune the cliff afterwards edit the document (`cliff` fields: "
                       "docs/modeling/MODELING_SHAPES.md, \"Cliffs\"). The scene is written last, "
                       "so a failed bake leaves the scene untouched; the document stays written, and the next run "
                       "needs `overwrite`: true.";
    auto prop = [](const char* type, const std::string& what) {
        return Json::object({{"type", type}, {"description", what}});
    };
    Json props = Json::object({
        {"scene", prop("string", "The scene file, project-relative, ending in .scene.json.")},
        {"path", prop("string", "The model document to write, under assets/, ending in .model.json.")},
        {"spline", prop("string", "The id or name of an entity with a 3D Spline: the cliff follows its curve.")},
        {"terrain", prop("string", "The id or name of an entity with a Terrain3D: the cliff follows its edge.")},
        {"edge", Json::object({{"type", "string"},
                               {"enum", Json::array({"north", "east", "south", "west", "all"})},
                               {"description", "Which edge of the terrain (default all)."}})},
        {"inset", prop("number", "Metres in from the terrain's edge (default half the depth).")},
        {"height", prop("number", "How far the wall rises above the line, metres (default 8).")},
        {"depth", prop("number", "Thickness of the wall, metres (default 3).")},
        {"step", prop("number", "Metres between the points of the line (default 4).")},
        {"seed", prop("integer", "The noise pattern (default 1).")},
        {"strata", prop("boolean", "Layers of hard and soft rock (default true).")},
        {"entity", prop("string", "The name of the new entity (default cliff).")},
        {"collider", prop("boolean", "A static mesh collider on the entity (default true).")},
        {"voxelSize", prop("number", "Sampling cell, metres. Left out: chosen to fit the mesher's limits.")},
        {"bake", prop("boolean", "Bake the .glb (default true).")},
        {"place", prop("boolean", "Add the entity to the scene file (default true).")},
        {"dryRun", prop("boolean", "Evaluate only; write nothing.")},
        {"overwrite", prop("boolean", "Replace the document and its .glb when they exist.")},
    });
    info.inputSchema = Json::object({{"type", "object"},
                                     {"required", Json::array({"scene", "path"})},
                                     {"additionalProperties", false},
                                     {"properties", props}});
    mark_paths(info.inputSchema, "write", {"scene", "path"});
    registry.add(info, [projectDir](const Json& args) {
        return cliff_command(projectDir, args.is_null() ? Json::object() : args);
    });
    using namespace capability_sets;
    declare_command_capabilities(registry, {{kCommand, writes_project()}});
}

}  // namespace fa::assets_detail
