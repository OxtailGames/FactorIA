// water.add_river, water.add_lake and water.add_ocean (M109, docs/OUTDOORS.md "Water", docs/SPLINES.md "A river"): water from one call.
//
// The commands only create or update `Water` entities (fa/scene/water.h) and, for a river, carve the bed by calling terrain.apply_spline
// (the same code path, so the carve stays a non-destructive modifier that follows its Spline). They go through scene.spawn and
// scene.set_component, so field ranges are checked in one place and the editor's scene undo sees the change like any other edit. What
// the commands add is the knowledge of where the pieces go: a river is a SIBLING of its Spline (same parent, identity Transform, id
// "<spline>_water"), a lake and the ocean are roots, and a second call on the same spline / the same scene updates the water instead of
// adding another one.
#include <algorithm>
#include <cmath>
#include <format>
#include <optional>

#include "authoring_internal.h"
#include "fa/core/capability.h"
#include "fa/core/strings.h"
#include "fa/scene/foliage.h"
#include "fa/scene/serialize.h"
#include "fa/scene/terrain.h"
#include "fa/scene/terrain_spline.h"
#include "fa/scene/water.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

[[noreturn]] void bad(const std::string& pointer, const std::string& what, const std::string& hint) {
    throw CommandError("invalid_argument", what + " (at " + pointer + ")", hint);
}

double number_at(const Json& v, const std::string& pointer, double lo, double hi) {
    if (!v.is_number()) bad(pointer, "Expected a number", "Write a plain number such as 12.5.");
    const double d = v.get<double>();
    if (!std::isfinite(d) || d < lo || d > hi)
        bad(pointer, std::format("{} is outside {} .. {}", d, lo, hi), "Use a value inside that range.");
    return d;
}

bool bool_at(const Json& a, const char* key, bool fallback) {
    if (!a.contains(key) || a[key].is_null()) return fallback;
    if (!a[key].is_boolean()) bad(std::string("/") + key, "Expected true or false", "Write true or false.");
    return a[key].get<bool>();
}

std::string list_of(const std::vector<std::string>& ids) {
    std::string s;
    for (std::size_t i = 0; i < ids.size() && i < 8; ++i) s += (i ? ", " : "") + ids[i];
    if (ids.size() > 8) s += ", ...";
    return s;
}

template <class T>
std::vector<std::string> ids_with(Engine::Impl& I) {
    std::vector<std::string> out;
    I.world.each<T>([&](Entity e, T&) { out.push_back(I.world.id_of(e)); });
    std::sort(out.begin(), out.end());
    return out;
}

// scene.spawn / scene.set_component / terrain.apply_spline through the registry; a refusal is rethrown with its own message and hint.
Json run(Engine::Impl& I, const char* name, const Json& args) {
    CommandResult r = I.commands.call(name, args);
    if (!r.ok) {
        auto text = [&](const char* k, const char* d) {
            return r.error.is_object() && r.error.contains(k) && r.error[k].is_string() ? r.error[k].get<std::string>()
                                                                                        : std::string(d);
        };
        throw CommandError(text("code", "invalid_argument"),
                           text("message", "The command failed.") + " (in " + name + ")", text("hint", ""));
    }
    return r.result;
}

// The Water fields a call may set: the named arguments below, over the free-form `water` object. The command owns `shape` and `spline`.
Json water_fields(const Json& a, std::initializer_list<const char*> keys) {
    Json f = Json::object();
    if (a.contains("water")) {
        if (!a["water"].is_object())
            bad("/water", "Expected an object of Water fields", "Write {\"clarity\": 12, \"foamAmount\": 0.8}.");
        for (const auto& [k, v] : a["water"].items()) {
            if (k == "shape" || k == "spline")
                bad("/water/" + k, "The command sets Water." + k + " itself",
                    "Leave it out; water.add_river binds the spline, water.add_lake is a plane, water.add_ocean an "
                    "ocean.");
            f[k] = v;
        }
    }
    for (const char* k : keys)
        if (a.contains(k) && !a[k].is_null()) f[k] = a[k];
    return f;
}

void check_numbers(const Json& a, std::initializer_list<std::pair<const char*, std::pair<double, double>>> ranges) {
    for (const auto& r : ranges)
        if (a.contains(r.first) && !a[r.first].is_null())
            number_at(a[r.first], std::string("/") + r.first, r.second.first, r.second.second);
}

// The first entity whose Water satisfies `pred`.
template <class P>
Entity find_water(Engine::Impl& I, P pred) {
    for (Entity e : I.world.entities_with<Water>())
        if (const Water* w = I.world.get<Water>(e); w && !I.world.pending_destroy(e) && pred(*w)) return e;
    return kNullEntity;
}

std::string fresh_id(Engine::Impl& I, const std::string& base) {
    if (!I.world.find_by_id(base)) return base;
    for (int n = 2; n < 100000; ++n) {
        const std::string id = base + "_" + std::to_string(n);
        if (!I.world.find_by_id(id)) return id;
    }
    return base;
}

Entity need_spline(Engine::Impl& I, const Json& a) {
    if (!a.contains("spline") || !a["spline"].is_string())
        bad("/spline", "Missing 'spline'", "Give the id of the entity that has the Spline, such as \"river\".");
    Entity e = need_entity(I.world, a, "spline");
    if (!I.world.get<Spline>(e)) {
        const std::vector<std::string> ids = ids_with<Spline>(I);
        bad("/spline", "Entity '" + I.world.id_of(e) + "' has no Spline component",
            ids.empty() ? "The scene has no Spline: add one with scene.set_component {\"id\":\"" + I.world.id_of(e) +
                              "\",\"component\":\"Spline\",\"fields\":{\"points\":[...]}}."
                        : "Entities with a Spline: " + list_of(ids) + ". " + did_you_mean(I.world.id_of(e), ids));
    }
    return e;
}

// What `comp` holds now for the keys of `changed`: the fields an undo writes back.
Json snapshot(Engine::Impl& I, Entity e, const char* comp, const Json& changed) {
    EntityJsonOptions o;
    o.includeChildren = false;
    o.includeDefaults = true;
    const Json j = entity_to_json(I.world, e, o);
    Json out = Json::object();
    if (j.contains("components") && j["components"].contains(comp)) {
        const Json& c = j["components"][comp];
        for (const auto& [k, v] : changed.items())
            if (c.contains(k)) out[k] = c[k];
    }
    return out;
}

// A command line the caller can run as it stands: `name {json}`.
std::string line(const char* name, const Json& args) { return std::string(name) + " " + args.dump(); }

Json set_line(Engine::Impl& I, Entity e, const char* comp, const Json& fields) {
    return Json::object({{"id", I.world.id_of(e)}, {"component", comp}, {"fields", fields}});
}

// The Foliage entities an older modifier cleared something from (the `foliage` list that call may have named; the modifier keeps
// no list of its own, only what it took out). Gone entities and ones without a file are left out: apply_spline refuses them.
Json cleared_foliage(Engine::Impl& I, const TerrainSplineEntry& e) {
    Json ids = Json::array();
    for (const TerrainSplineFoliage& r : e.foliage) {
        if (!I.world.alive(r.foliage)) continue;
        const Foliage* f = I.world.get<Foliage>(r.foliage);
        if (!f || f->instances.empty()) continue;
        const std::string id = I.world.id_of(r.foliage);
        if (std::find(ids.begin(), ids.end(), Json(id)) == ids.end()) ids.push_back(id);
    }
    return ids;
}

// The terrain.apply_spline arguments that put an older modifier back.
Json restore_args(Engine::Impl& I, const TerrainSplineEntry& e, const std::string& terrainId) {
    const TerrainSplineParams& p = e.params;
    Json a = Json::object({{"spline", e.splineId},
                           {"terrain", terrainId},
                           {"mode", p.mode == TerrainSplineMode::Carve ? "carve" : "flatten"},
                           {"width", double(p.width)},
                           {"falloff", double(p.falloff)},
                           {"falloffShape", p.shape == TerrainSplineShape::Linear ? "linear" : "smooth"},
                           {"depth", double(p.depth)},
                           {"paintStrength", double(p.paintStrength)},
                           {"priority", int(p.priority)}});
    if (p.paintLayer >= 0) a["paintLayer"] = p.paintLayer;
    if (p.clearFoliage) {
        a["clearFoliage"] = true;
        if (Json ids = cleared_foliage(I, e); !ids.empty()) a["foliage"] = std::move(ids);
    }
    return a;
}

Json rounded(double v) { return std::round(v * 1000.0) / 1000.0; }

// ------------------------------------------------------------------------------------------------ water.add_river

Json do_river(Engine::Impl& I, const Json& a) {
    const Entity spline = need_spline(I, a);
    const std::string splineId = I.world.id_of(spline);
    Json args = a;
    if (args.contains("width") && args["width"].is_number() && args["width"].get<double>() == 0.0)
        args.erase("width");  // 0 = not given
    check_numbers(args, {{"width", {0.0, double(kSplineMaxWidth)}},
                         {"depth", {0.0, 2000.0}},
                         {"falloff", {0.0, 2000.0}},
                         {"flowSpeed", {-50.0, 50.0}},
                         {"waveHeight", {0.0, 50.0}}});
    const bool carve = bool_at(a, "carve", true);
    const bool save = bool_at(a, "save", false);
    Json fields = water_fields(
        args, {"flowSpeed", "waveHeight", "waveLength", "waveDirection", "choppiness", "waveCount", "seed"});
    const double splineWidth = double(I.world.get<Spline>(spline)->width);
    const bool widthGiven = args.contains("width") && !args["width"].is_null();
    if (widthGiven) {
        const double want = args["width"].get<double>();
        if (splineWidth > 1e-6) {
            const double ratio = want / splineWidth;
            if (ratio < 0.01 || ratio > 100.0)
                bad("/width",
                    std::format("{} m is {:.3f} times the width of the Spline ({} m)", want, ratio, splineWidth),
                    std::format(
                        "Give a width between {} and {} metres for this spline (0.01 to 100 times Spline.width), "
                        "or change Spline.width.",
                        0.01 * splineWidth, 100.0 * splineWidth));
            fields["widthScale"] = ratio;
        } else {
            fields["widthScale"] = 1.0;
        }
    }

    // The terrain to carve: the `terrain` argument, or the only one of the scene; none (or carve false) = no carve.
    Json carveArgs;
    std::string terrainId;
    if (carve) {
        const std::vector<std::string> terrains = ids_with<Terrain3D>(I);
        if (a.contains("terrain") && a["terrain"].is_string()) {
            terrainId = a["terrain"].get<std::string>();
        } else if (terrains.size() == 1) {
            terrainId = terrains[0];
        } else if (terrains.size() > 1) {
            bad("/terrain", "The scene has " + std::to_string(terrains.size()) + " terrains and no `terrain` was given",
                "Pass the id of one of them: " + list_of(terrains) + ", or \"carve\": false.");
        }
    } else {
        for (const char* k : {"terrain", "layer", "depth", "falloff"})
            if (a.contains(k))
                bad(std::string("/") + k, std::string("`carve` is false, so `") + k + "` has no effect",
                    "Remove it, or leave `carve` out (carve is on by default).");
        if (save) bad("/save", "`carve` is false, so there is no terrain change to save", "Remove `save`.");
    }
    const Entity existing =
        find_water(I, [&](const Water& w) { return w.shape == WaterShape::Spline && w.spline == spline; });
    // The modifier this spline already has on the terrain (a river made before, or a road): what the carve keeps and what an undo restores.
    const TerrainSplineEntry* oldEntry = nullptr;
    if (!terrainId.empty())
        if (Entity te = I.world.find_by_id(terrainId); te && I.world.get<Terrain3D>(te))
            if (const TerrainSplineState* st = terrain_spline_state(I.world, te))
                for (const TerrainSplineEntry& en : st->entries)
                    if (en.spline == spline) oldEntry = &en;
    const std::optional<TerrainSplineEntry> before =
        oldEntry ? std::optional<TerrainSplineEntry>(*oldEntry) : std::nullopt;
    if (!terrainId.empty()) {
        carveArgs = Json::object({{"spline", splineId}, {"terrain", terrainId}, {"mode", "carve"}});
        // What a call does not say keeps its value: the width from the water, the depth and falloff from the modifier.
        if (widthGiven) {
            carveArgs["width"] = args["width"];
        } else if (before && before->params.width > 0.0f) {
            carveArgs["width"] = double(before->params.width);
        } else if (existing && splineWidth > 1e-6 &&
                   std::fabs(I.world.get<Water>(existing)->widthScale - 1.0f) > 1e-6f) {
            carveArgs["width"] = double(I.world.get<Water>(existing)->widthScale) * splineWidth;
        }
        if (a.contains("depth") && !a["depth"].is_null())
            carveArgs["depth"] = a["depth"];
        else if (before && before->params.mode == TerrainSplineMode::Carve)
            carveArgs["depth"] = double(before->params.depth);
        if (a.contains("falloff") && !a["falloff"].is_null())
            carveArgs["falloff"] = a["falloff"];
        else if (before)
            carveArgs["falloff"] = double(before->params.falloff);
        if (before && before->params.clearFoliage) {
            carveArgs["clearFoliage"] = true;  // the bed keeps clearing what it cleared, and only from the same Foliage
            if (Json ids = cleared_foliage(I, *before); !ids.empty()) carveArgs["foliage"] = std::move(ids);
        }
        if (save) carveArgs["save"] = true;
        if (a.contains("layer") && !a["layer"].is_null()) carveArgs["paintLayer"] = a["layer"];
        // Everything the carve can refuse is found before the first change.
        Json dry = carveArgs;
        dry["dryRun"] = true;
        run(I, "terrain.apply_spline", dry);
    }

    Entity water = existing;
    Json undo = Json::array();
    Json oldFields;
    const bool created = !existing;
    if (created) {
        Json spec = Json::object({{"id", fresh_id(I, splineId + "_water")},
                                  {"name", splineId + " water"},
                                  {"components", Json::object({{"Water", fields}})}});
        spec["components"]["Water"]["shape"] = "spline";
        spec["components"]["Water"]["spline"] = splineId;
        if (const Entity parent = I.world.parent(spline); !parent.is_null()) spec["parent"] = I.world.id_of(parent);
        const Json r = run(I, "scene.spawn", spec);
        water = I.world.find_by_id(r["id"].get<std::string>());
        undo.push_back(line("scene.destroy", Json::object({{"id", I.world.id_of(water)}})));
    } else if (!fields.empty()) {
        oldFields = snapshot(I, existing, "Water", fields);
        undo.push_back(line("scene.set_component", set_line(I, existing, "Water", oldFields)));
        run(I, "scene.set_component",
            Json::object({{"id", I.world.id_of(existing)}, {"component", "Water"}, {"fields", fields}}));
    }
    const std::string waterId = I.world.id_of(water);

    Json out = Json::object({{"water", waterId},
                             {"spline", splineId},
                             {"created", created},
                             {"updated", !created},
                             {"carved", !terrainId.empty()}});
    if (!terrainId.empty()) {
        const Json c = run(I, "terrain.apply_spline", carveArgs);
        // An undo gives back the modifier there was, or removes the one this call added.
        undo.push_back(
            before ? line("terrain.apply_spline", restore_args(I, *before, terrainId))
                   : line("terrain.remove_spline", Json::object({{"terrain", terrainId}, {"spline", splineId}})));
        out["terrain"] = terrainId;
        out["carve"] = Json::object({{"changedSamples", c.value("changedSamples", 0)},
                                     {"paintedTexels", c.value("paintedTexels", 0)},
                                     {"modifiers", c.value("modifiers", 0)}});
        if (c.contains("warnings")) out["warnings"] = c["warnings"];
        if (c.contains("created")) out["createdFiles"] = c["created"];
        if (c.contains("saved")) out["saved"] = c["saved"];
        out["unsavedTerrain"] = c.value("unsaved", false);
    } else if (carve) {
        out["note"] =
            "The scene has no Terrain, so no bed was carved. Make one with terrain.create and call water.add_river "
            "again to carve it.";
    }
    const Water& w = *I.world.get<Water>(water);
    out["widthScale"] = rounded(double(w.widthScale));
    out["flowSpeed"] = rounded(double(w.flowSpeed));
    out["surface"] = "The water surface is at the height of the Spline's curve: draw the curve just under the banks.";
    out["undo"] = undo;  // command lines, run in order; a restored modifier does not bring back foliage it cleared
    return out;
}

// ------------------------------------------------------------------------------------------------ water.add_lake

Json do_lake(Engine::Impl& I, const Json& a) {
    if (!a.contains("position") || !a["position"].is_array() ||
        (a["position"].size() != 2 && a["position"].size() != 3))
        bad("/position", "`position` must be [x, z] or [x, y, z], the centre of the lake in world metres",
            "Example: water.add_lake {\"position\":[40,-12],\"size\":[60,40],\"level\":3.5}.");
    const Json& p = a["position"];
    double x = number_at(p[0], "/position/0", -1e7, 1e7);
    double z = number_at(p[p.size() - 1], "/position/" + std::to_string(p.size() - 1), -1e7, 1e7);
    double level = 0.0;
    bool levelKnown = false;  // false: [x, z] and no `level`: a new lake gets 0, an updated one keeps its height
    if (p.size() == 3) {
        level = number_at(p[1], "/position/1", -1e7, 1e7);
        levelKnown = true;
    }
    if (a.contains("level") && !a["level"].is_null()) {
        levelKnown = true;
        const double l = number_at(a["level"], "/level", -1e7, 1e7);
        if (p.size() == 3 && std::fabs(l - level) > 1e-9)
            bad("/level", std::format("`level` {} contradicts position[1] {}", l, level),
                "Give the height once: position [x, z] with `level`, or position [x, y, z].");
        level = l;
    }
    check_numbers(a, {{"yaw", {-3600.0, 3600.0}}, {"waveHeight", {0.0, 50.0}}});
    Json fields =
        water_fields(a, {"waveHeight", "waveLength", "waveDirection", "choppiness", "waveCount", "seed", "flowSpeed"});
    if (a.contains("size")) {
        const Json& s = a["size"];
        if (!s.is_array() || s.size() != 2)
            bad("/size", "`size` must be [x, z] in metres", "Example: \"size\":[60,40].");
        fields["size"] =
            Json::array({number_at(s[0], "/size/0", 0.1, 100000.0), number_at(s[1], "/size/1", 0.1, 100000.0)});
    }
    Json transform = Json::object();
    const bool yawGiven = a.contains("yaw") && !a["yaw"].is_null();

    Entity target = kNullEntity;
    if (a.contains("id")) {
        if (!a["id"].is_string())
            bad("/id", "Expected an entity id", "Give the id of an existing lake to move or resize it.");
        target = I.world.find_by_id(a["id"].get<std::string>());
        if (target && !I.world.get<Water>(target)) {
            const std::vector<std::string> ids = ids_with<Water>(I);
            bad("/id", "Entity '" + a["id"].get<std::string>() + "' exists and has no Water",
                ids.empty() ? "Leave `id` out to make a new lake." : "Waters: " + list_of(ids) + ".");
        }
    }
    Json out = Json::object();
    if (target) {
        if (I.world.get<Water>(target)->shape != WaterShape::Plane)
            bad("/id", "Water '" + I.world.id_of(target) + "' is not a lake (its shape is not plane)",
                "Use another id, or edit it with scene.set_component.");
        fields["shape"] = "plane";
        if (!levelKnown) level = double(I.world.get<Transform>(target)->position.y);
        transform["position"] = Json::array({x, level, z});
        if (yawGiven) transform["rotation"] = Json::array({0.0, a["yaw"].get<double>(), 0.0});
        const Json oldWater = snapshot(I, target, "Water", fields),
                   oldTransform = snapshot(I, target, "Transform", transform);
        run(I, "scene.set_component", set_line(I, target, "Water", fields));
        run(I, "scene.set_component", set_line(I, target, "Transform", transform));
        out["undo"] = Json::array({line("scene.set_component", set_line(I, target, "Water", oldWater)),
                                   line("scene.set_component", set_line(I, target, "Transform", oldTransform))});
        out["created"] = false;
        out["updated"] = true;
    } else {
        fields["shape"] = "plane";
        transform["position"] = Json::array({x, level, z});
        if (yawGiven) transform["rotation"] = Json::array({0.0, a["yaw"].get<double>(), 0.0});
        Json spec =
            Json::object({{"id", fresh_id(I, a.contains("id") ? a["id"].get<std::string>() : std::string("lake"))},
                          {"name", a.contains("name") && a["name"].is_string() ? a["name"] : Json("lake")},
                          {"components", Json::object({{"Transform", transform}, {"Water", fields}})}});
        const Json r = run(I, "scene.spawn", spec);
        target = I.world.find_by_id(r["id"].get<std::string>());
        out["created"] = true;
        out["updated"] = false;
        out["undo"] = Json::array({line("scene.destroy", Json::object({{"id", I.world.id_of(target)}}))});
    }
    const std::string id = I.world.id_of(target);
    const Water& w = *I.world.get<Water>(target);
    out["water"] = id;
    out["level"] = rounded(level);
    out["size"] = Json::array({rounded(double(w.size.x)), rounded(double(w.size.y))});
    out["note"] =
        "A lake is a rectangle of water at a fixed height: shape the ground so the basin below `level` holds it "
        "(terrain.sculpt, terrain.apply_spline carve).";
    return out;
}

// ------------------------------------------------------------------------------------------------ water.add_ocean

Json do_ocean(Engine::Impl& I, const Json& a) {
    check_numbers(a, {{"level", {-1e7, 1e7}},
                      {"windSpeed", {-1.0, 200.0}},
                      {"windDirection", {-1.0, 360.0}},
                      {"fetch", {0.1, 10000.0}},
                      {"swellHeight", {0.0, 30.0}},
                      {"swellLength", {5.0, 1000.0}},
                      {"whitecaps", {0.0, 1.0}}});
    const Json fields0 = water_fields(a, {"windSpeed", "windDirection", "fetch", "swellHeight", "swellDirection",
                                          "swellLength", "whitecaps", "oceanWaveCount", "seed"});
    Json fields = fields0;
    fields["shape"] = "ocean";
    const Entity existing = find_water(I, [](const Water& w) { return w.shape == WaterShape::Ocean; });
    Json out = Json::object();
    Entity ocean = existing;
    if (existing) {
        out["undo"] = Json::array(
            {line("scene.set_component", set_line(I, existing, "Water", snapshot(I, existing, "Water", fields)))});
        run(I, "scene.set_component", set_line(I, existing, "Water", fields));
        if (a.contains("level") && !a["level"].is_null()) {
            const Vec3 pos = I.world.get<Transform>(existing)->position;
            const Json moved =
                Json::object({{"position", Json::array({double(pos.x), a["level"].get<double>(), double(pos.z)})}});
            out["undo"].push_back(line("scene.set_component",
                                       set_line(I, existing, "Transform", snapshot(I, existing, "Transform", moved))));
            run(I, "scene.set_component", set_line(I, existing, "Transform", moved));
        }
        out["created"] = false;
        out["updated"] = true;
    } else {
        const double level = a.contains("level") && !a["level"].is_null() ? a["level"].get<double>() : 0.0;
        Json spec = Json::object(
            {{"id", fresh_id(I, "ocean")},
             {"name", "ocean"},
             {"components", Json::object({{"Transform", Json::object({{"position", Json::array({0.0, level, 0.0})}})},
                                          {"Water", fields}})}});
        const Json r = run(I, "scene.spawn", spec);
        ocean = I.world.find_by_id(r["id"].get<std::string>());
        out["created"] = true;
        out["updated"] = false;
        out["undo"] = Json::array({line("scene.destroy", Json::object({{"id", I.world.id_of(ocean)}}))});
    }
    const Water& w = *I.world.get<Water>(ocean);
    out["water"] = I.world.id_of(ocean);
    out["level"] = rounded(double(I.world.world_matrix(ocean).transform_point({0, 0, 0}).y));
    out["windSpeed"] = rounded(double(w.windSpeed));
    out["oceanWaveCount"] = int(w.oceanWaveCount);
    return out;
}

}  // namespace

void register_water_commands_authoring(Engine& engine, Engine::Impl& I) {
    (void)engine;
    I.commands.add(
        {"water.add_river", "Make a river along a Spline: a Water bound to it and, on a Terrain, a carved bed.",
         "Binds a Water (shape spline) to the entity `spline` and, when the scene has a Terrain and `carve` is not "
         "false, "
         "carves the bed with terrain.apply_spline (mode carve), so the bed stays a modifier that follows the spline. "
         "The "
         "river is as wide as the Spline (Spline.width, points[i].width); `width` overrides it. Calling it again on "
         "the "
         "same spline updates the river and the carve. Example: water.add_river "
         "{\"spline\":\"river\",\"depth\":2,\"flowSpeed\":1.5}" FA_COMMAND_DETAILS
         "The Water entity is a SIBLING of the spline (same parent, identity Transform), id \"<spline>_water\"; the "
         "surface sits at the height of the curve, so draw the curve at the water level, just under the banks: the "
         "carve "
         "digs `depth` metres below it and never raises the ground, and the falloff blends the banks back to the "
         "original "
         "ground. `width` also sets the carved band; Water.widthScale = width / Spline.width. `layer` (0..7) paints "
         "that "
         "Terrain layer along the bed (a muddy bed). The current is `flowSpeed` m/s along the curve (what water.sample "
         "reports as `flow` and a Buoyancy follows). `water` is an object of any other Water fields (waveHeight, "
         "shallowColor, clarity, ...; the command owns shape and spline). With no Terrain in the scene, or `carve` "
         "false, "
         "only the Water is made. The carve is checked first (a dry run), so a refusal changes nothing. A call on a "
         "river "
         "that exists changes only what it names: width, depth and falloff you leave out keep the river's own (the "
         "width "
         "from Water.widthScale * Spline.width, depth and falloff from the bed's modifier); a width of 0 counts as "
         "left out. "
         "The bed also keeps `clearFoliage` and clears only the Foliage entities the old modifier took instances "
         "from (the modifier keeps no list of its own; one that cleared nothing is no longer named, so a repeat that "
         "finds none clears every Foliage with a file). "
         "`width` must be 0.01 to 100 times Spline.width (error at /width, with the range in metres). `save` writes "
         "the "
         "terrain files now. Result: {water, spline, created, updated, carved, terrain?, carve? {changedSamples, "
         "paintedTexels, modifiers}, warnings? (height samples cut by the terrain's range), createdFiles? (splat maps "
         "made "
         "for `layer`), saved? (files written), unsavedTerrain? (true while the changed terrain files are not on "
         "disk), note? (no Terrain: nothing carved), widthScale, flowSpeed, surface (a reminder where the water "
         "surface is: the height of the curve), undo}. `undo` is a list of command lines to run in order: a new river "
         "is destroyed and its new bed "
         "modifier removed; an update puts the old Water fields back and gives the previous bed modifier back (a "
         "modifier "
         "that existed before the call is restored, never removed; foliage it had cleared is not brought back). With "
         "`save` true the undo restores the terrain in memory only, not on disk: run terrain.save (or save the scene) "
         "after it.",
         parse_schema(R"({"type":"object","properties":{
           "spline":{"type":"string","description":"Entity id of the Spline (the river centreline) the water follows."},
           "terrain":{"type":"string","description":"Entity id of the Terrain to carve (default: the only Terrain of the scene)."},
           "width":{"type":"number","minimum":0,"maximum":10000,"description":"River width in metres, 0.01 to 100 times Spline.width (0 or left out = keep the river's width; a new river uses the Spline's own)."},
           "save":{"type":"boolean","default":false,"description":"Also write the changed terrain files now (atomic), so the bed reaches the disk."},
           "depth":{"type":"number","minimum":0,"maximum":2000,"description":"Metres of bed below the curve (default 1.5; on a river that already has a bed, the depth it has)."},
           "carve":{"type":"boolean","default":true,"description":"false = only the Water, leave the Terrain alone."},
           "falloff":{"type":"number","minimum":0,"maximum":2000,"description":"Metres of bank blended back to the original ground (default 6; on a river that already has a bed, the falloff it has)."},
           "layer":{"type":"integer","minimum":0,"maximum":7,"description":"Terrain layer to paint along the bed (default: none)."},
           "flowSpeed":{"type":"number","minimum":-50,"maximum":50,"description":"Current in m/s along the curve (Water.flowSpeed)."},
           "waveHeight":{"type":"number","description":"Water.waveHeight, metres."},
           "waveLength":{"type":"number","description":"Water.waveLength, metres."},
           "waveDirection":{"type":"number","description":"Water.waveDirection, degrees."},
           "choppiness":{"type":"number","description":"Water.choppiness, 0..1."},
           "waveCount":{"type":"integer","description":"Water.waveCount, 1..8."},
           "seed":{"type":"integer","description":"Water.seed."},
           "water":{"type":"object","description":"Any other Water fields, such as {\"clarity\":12,\"shallowColor\":\"#2a8\"}."}},"required":["spline"]})"),
         false, "scene"},
        [&I](const Json& a) { return do_river(I, a); });

    I.commands.add(
        {"water.add_lake", "Make a lake or pond: a rectangle of water at a height.",
         "Creates an entity with a Water of shape plane centred on `position` ([x, z] or [x, y, z], metres) at height "
         "`level` "
         "(or position y; default 0), `size` [x, z] metres (default 100 x 100), optional `yaw` degrees. Passing `id` "
         "of a "
         "lake that exists moves and resizes it instead of adding another (with position [x, z] and no `level` it "
         "keeps "
         "its height). Result: {water, created, updated, level, size, note, undo}: `undo` is command lines to run in "
         "order (destroy a new lake; put an updated one's old fields back). Example: water.add_lake "
         "{\"position\":[40,-12],\"size\":[60,40],\"level\":3.5}" FA_COMMAND_DETAILS
         "The lake is a flat rectangle: it does not dig. Shape the ground yourself so the basin below `level` holds "
         "the "
         "water (terrain.sculpt, or terrain.apply_spline mode carve), and put `level` just under the rim. The waves "
         "are "
         "Water.waveHeight, waveLength, waveDirection, choppiness (a lake is calm by default: waveHeight 0.4); `water` "
         "is "
         "an object of any other Water fields. water.sample over the lake answers the surface height and depth. Undo: "
         "run the lines of `undo` (they destroy a new lake and put an updated one's old fields and Transform back).",
         parse_schema(R"({"type":"object","properties":{
           "position":{"type":"array","items":{"type":"number"},"minItems":2,"maxItems":3,"description":"Centre [x, z] or [x, y, z] in world metres."},
           "size":{"type":"array","items":{"type":"number"},"minItems":2,"maxItems":2,"description":"Extent [x, z] in metres (default [100, 100])."},
           "level":{"type":"number","description":"World height of the surface (default: position y, else 0). Must agree with position y when both are given."},
           "yaw":{"type":"number","description":"Rotation about the vertical axis, degrees."},
           "id":{"type":"string","description":"Id for the new lake (default \"lake\"); the id of an existing lake updates it."},
           "name":{"type":"string","description":"Display name of a new lake."},
           "waveHeight":{"type":"number","description":"Water.waveHeight, metres."},
           "waveLength":{"type":"number","description":"Water.waveLength, metres."},
           "waveDirection":{"type":"number","description":"Water.waveDirection, degrees."},
           "choppiness":{"type":"number","description":"Water.choppiness, 0..1."},
           "waveCount":{"type":"integer","description":"Water.waveCount, 1..8."},
           "seed":{"type":"integer","description":"Water.seed."},
           "flowSpeed":{"type":"number","description":"Current in m/s along waveDirection."},
           "water":{"type":"object","description":"Any other Water fields."}},"required":["position"]})"),
         false, "scene"},
        [&I](const Json& a) { return do_lake(I, a); });

    I.commands.add(
        {"water.add_ocean", "Make the ocean: one infinite sea per scene, driven by the wind.",
         "Creates the scene's ocean (a Water of shape ocean, id \"ocean\") at height `level` (default 0); a second "
         "call "
         "updates it instead of adding another. `windSpeed` m/s and `windDirection` degrees drive the waves (a "
         "negative "
         "value reads the scene's wind), `fetch` km, `swellHeight`, `swellDirection`, `swellLength`, `whitecaps` 0..1 "
         "and "
         "`oceanWaveCount` 4..32 shape them; `water` takes any other Water fields. Result: {water, created, updated, "
         "level, "
         "windSpeed, oceanWaveCount, undo (command lines: destroy a new ocean, restore an updated one's old fields)}. "
         "Example: water.add_ocean {\"level\":0,\"windSpeed\":14,\"swellHeight\":1.5}" FA_COMMAND_DETAILS
         "The ocean covers every point of the world (water.sample says covered everywhere), so land is whatever stands "
         "above "
         "`level`: put a Terrain or meshes there. Lakes and rivers are separate Waters; where several cover a point "
         "the "
         "lowest surface above it wins. Only the fields you pass change on an update. Undo: run the lines of `undo` "
         "(they destroy a new ocean and put an updated one's old fields and height back).",
         parse_schema(R"({"type":"object","properties":{
           "level":{"type":"number","description":"World height of the still sea (default 0)."},
           "windSpeed":{"type":"number","description":"m/s; negative = the scene wind (default 10)."},
           "windDirection":{"type":"number","description":"Degrees from +X towards +Z; negative = the scene wind direction."},
           "fetch":{"type":"number","description":"Kilometres of open water the wind blows over."},
           "swellHeight":{"type":"number","description":"Metres, crest to trough, of the long swell (default 0)."},
           "swellDirection":{"type":"number","description":"Degrees."},
           "swellLength":{"type":"number","description":"Metres."},
           "whitecaps":{"type":"number","minimum":0,"maximum":1,"description":"Amount of whitecaps 0..1."},
           "oceanWaveCount":{"type":"integer","description":"Waves in the set, 4..32."},
           "seed":{"type":"integer","description":"Water.seed."},
           "water":{"type":"object","description":"Any other Water fields."}}})"),
         false, "scene"},
        [&I](const Json& a) { return do_ocean(I, a); });

    declare_command_capabilities(I.commands, {{"water.add_river", capability_sets::edits_project()},
                                              {"water.add_lake", capability_sets::edits_project()},
                                              {"water.add_ocean", capability_sets::edits_project()}});
}

}  // namespace fa
