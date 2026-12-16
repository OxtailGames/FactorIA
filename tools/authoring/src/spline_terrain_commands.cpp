// terrain.apply_spline and terrain.remove_spline (M110, docs/BIG_WORLDS_TERRAIN.md "Terrain under a spline"): a Spline flattens a Terrain
// (a road), or carves a bed into it (a river), blends back to the original ground over a falloff, can paint a splat layer along the band and
// clear the foliage inside it.
//
// The scene side (fa/scene/terrain_spline.h) keeps the modifiers and the pristine samples under them in memory, so the edit is
// non-destructive: terrain.remove_spline puts the terrain back bit for bit, the engine applies a modifier again when its spline changes,
// and several splines compose in a fixed order. This file is the command layer: it validates the arguments (with the JSON pointer of the
// wrong one), makes the splat maps a paint needs (as terrain.paint does), reads and writes the foliage files of the clearing pass, and
// writes the terrain files on `save`.
#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <unordered_set>

#include "authoring_internal.h"
#include "fa/core/capability.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/foliage.h"
#include "fa/scene/terrain.h"
#include "fa/scene/terrain_spline.h"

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

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

// A finite number in [lo, hi] (every narrowing below goes through it).
double number_at(const Json& v, const std::string& pointer, double lo, double hi) {
    if (!v.is_number()) bad(pointer, "Expected a number", "Write a plain number such as 12.5.");
    const double d = v.get<double>();
    if (!std::isfinite(d) || d < lo || d > hi)
        bad(pointer, std::format("{} is outside {} .. {}", d, lo, hi), "Use a value inside that range.");
    return d;
}

std::string lower_ascii(std::string s) {
    for (char& c : s)
        if (c >= 'A' && c <= 'Z') c = char(c - 'A' + 'a');
    return s;
}

std::string file_stem(const std::string& id) {
    std::string out;
    for (char ch : id) {
        const bool ok =
            (ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z') || (ch >= '0' && ch <= '9') || ch == '_' || ch == '-';
        out.push_back(ok ? ch : '_');
    }
    return out.empty() ? std::string("terrain") : out;
}

// The spelling of a project path a command is about to write, judged by the project write rules.
std::string write_target(const std::string& where, const std::string& path) {
    auto r = fs::resolve_for_write(path, fs::WriteRoot::Project, caller_capabilities().has(Capability::WriteAnywhere));
    if (!r.ok()) {
        const std::string code(fs::path_error_code(r.error()));
        throw CommandError(code.empty() ? "invalid_argument" : code,
                           "'" + path + "' (" + where + ") cannot be written: " + r.error().message,
                           "Use a path inside the project, such as assets/terrain/ground.splat0.png. " +
                               r.error().hint);
    }
    return fs::project_spelling(r.value());
}

bool terrain_path_taken(Engine::Impl& I, const std::string& path) {
    if (fs::exists(path)) return true;
    const std::string want = lower_ascii(path);
    bool taken = false;
    I.world.each<Terrain3D>([&](Entity, Terrain3D& t) {
        if (lower_ascii(t.heightmap) == want || lower_ascii(t.holes) == want) taken = true;
        if (t.splatMaps.is_array())
            for (const Json& m : t.splatMaps)
                if (m.is_string() && lower_ascii(m.get<std::string>()) == want) taken = true;
    });
    return taken;
}

std::string default_splat_path(Engine::Impl& I, const std::string& stem, int k, const std::string& where) {
    for (int n = 1; n < 100000; ++n) {
        const std::string name = n == 1 ? stem : stem + "_" + std::to_string(n);
        const std::string path = "assets/terrain/" + name + ".splat" + std::to_string(k) + ".png";
        if (!terrain_path_taken(I, path)) return write_target(where, path);
    }
    throw CommandError("invalid_argument", "No free file name was found for the splat map of '" + stem + "'.",
                       "Delete the unused files in assets/terrain/ or set Terrain.splatMaps yourself.");
}

// ------------------------------------------------------------------------------------------------ the arguments

// The ids of the entities that have component T, for a "did you mean" and for the hint.
template <class T>
std::vector<std::string> ids_with(Engine::Impl& I) {
    std::vector<std::string> out;
    I.world.each<T>([&](Entity e, T&) { out.push_back(I.world.id_of(e)); });
    std::sort(out.begin(), out.end());
    return out;
}

std::string list_of(const std::vector<std::string>& ids) {
    std::string s;
    for (std::size_t i = 0; i < ids.size() && i < 8; ++i) s += (i ? ", " : "") + ids[i];
    if (ids.size() > 8) s += ", ...";
    return s;
}

Entity need_with_spline(Engine::Impl& I, const Json& a, const char* key) {
    if (!a.contains(key) || !a[key].is_string())
        bad(std::string("/") + key, std::string("Missing '") + key + "'",
            "Give the id of the entity that has the Spline, such as \"road\".");
    Entity e = need_entity(I.world, a, key);
    if (!I.world.get<Spline>(e)) {
        const std::vector<std::string> ids = ids_with<Spline>(I);
        std::string hint = ids.empty()
                               ? "The scene has no Spline: add one with scene.set_component {\"id\":\"" +
                                     I.world.id_of(e) + "\",\"component\":\"Spline\"}."
                               : "Entities with a Spline: " + list_of(ids) + ". " + did_you_mean(I.world.id_of(e), ids);
        bad(std::string("/") + key, "Entity '" + I.world.id_of(e) + "' has no Spline component", hint);
    }
    return e;
}

Entity need_terrain(Engine::Impl& I, const Json& a) {
    if (a.contains("terrain")) {
        if (!a["terrain"].is_string()) bad("/terrain", "Expected an entity id", "Give the id of the Terrain entity.");
        Entity e = need_entity(I.world, a, "terrain");
        if (!I.world.get<Terrain3D>(e)) {
            const std::vector<std::string> ids = ids_with<Terrain3D>(I);
            bad("/terrain", "Entity '" + I.world.id_of(e) + "' has no Terrain component",
                ids.empty() ? "Make one with terrain.create."
                            : "Terrains: " + list_of(ids) + ". " + did_you_mean(I.world.id_of(e), ids));
        }
        return e;
    }
    const std::vector<std::string> ids = ids_with<Terrain3D>(I);
    if (ids.empty())
        bad("/terrain", "The scene has no Terrain",
            "Make one with terrain.create, then call terrain.apply_spline again.");
    if (ids.size() > 1)
        bad("/terrain", "The scene has " + std::to_string(ids.size()) + " terrains and no `terrain` was given",
            "Pass the id of one of them: " + list_of(ids) + ".");
    return need_entity(I.world, Json::object({{"terrain", ids[0]}}), "terrain");
}

template <class E>
E enum_at(const Json& a, const char* key, const std::vector<std::pair<const char*, E>>& names, E fallback) {
    if (!a.contains(key)) return fallback;
    const std::string pointer = std::string("/") + key;
    if (!a[key].is_string()) bad(pointer, "Expected a string", "Use one of the names in the schema.");
    const std::string v = a[key].get<std::string>();
    std::vector<std::string> all;
    for (const auto& n : names) {
        if (v == n.first) return n.second;
        all.push_back(n.first);
    }
    bad(pointer, "'" + v + "' is not a " + key, did_you_mean(v, all) + " Valid: " + list_of(all) + ".");
}

TerrainSplineParams parse_params(Engine::Impl& I, const Json& a, Entity terrain) {
    TerrainSplineParams p;
    p.mode = enum_at<TerrainSplineMode>(a, "mode",
                                        {{"flatten", TerrainSplineMode::Flatten}, {"carve", TerrainSplineMode::Carve}},
                                        TerrainSplineMode::Flatten);
    p.shape = enum_at<TerrainSplineShape>(
        a, "falloffShape", {{"linear", TerrainSplineShape::Linear}, {"smooth", TerrainSplineShape::Smooth}},
        TerrainSplineShape::Smooth);
    if (a.contains("width")) p.width = float(number_at(a["width"], "/width", 0.0, double(kSplineMaxWidth)));
    if (a.contains("falloff"))
        p.falloff = float(number_at(a["falloff"], "/falloff", 0.0, double(kTerrainSplineMaxFalloff)));
    if (a.contains("depth")) p.depth = float(number_at(a["depth"], "/depth", 0.0, double(kTerrainSplineMaxDepth)));
    if (a.contains("paintStrength")) p.paintStrength = float(number_at(a["paintStrength"], "/paintStrength", 0.0, 1.0));
    if (a.contains("priority"))
        p.priority = std::int32_t(std::lround(number_at(a["priority"], "/priority", -1.0e6, 1.0e6)));
    if (a.contains("clearFoliage")) {
        if (!a["clearFoliage"].is_boolean())
            bad("/clearFoliage", "Expected true or false", "Write clearFoliage as true or false.");
        p.clearFoliage = a["clearFoliage"].get<bool>();
    }
    if (a.contains("paintLayer")) {
        const double d = number_at(a["paintLayer"], "/paintLayer", 0.0, double(kTerrainSplatMaps * 4 - 1));
        if (d != std::floor(d))
            bad("/paintLayer", std::format("{} is not a whole number", d), "Give a layer index 0..7.");
        p.paintLayer = int(d);
        const Terrain3D* t = I.world.get<Terrain3D>(terrain);
        const int layerCount = t && t->layers.is_array() ? int(t->layers.size()) : 0;
        if (layerCount > 0 && p.paintLayer >= layerCount)
            bad("/paintLayer",
                std::format("Layer {} does not exist: Terrain.layers has {} layer(s)", p.paintLayer, layerCount),
                "Add the layer to Terrain.layers first (scene.set_component), or paint a layer below " +
                    std::to_string(layerCount) + ".");
    }
    if (!p.clearFoliage && a.contains("foliage"))
        bad("/foliage", "`foliage` names the entities to clear, but clearFoliage is not true",
            "Add \"clearFoliage\": true, or leave `foliage` out.");
    return p;
}

// ------------------------------------------------------------------------------------------------ splat maps

// Makes the splat maps a paint needs (as terrain.paint does on its first stroke): map 0 all layer 0, the size the terrain's cells up to
// 1024. Returns the paths it set in Terrain.splatMaps.
Json ensure_maps(Engine::Impl& I, Entity terrain, const std::string& id, int layer) {
    Json created = Json::array();
    Terrain3D& t = *I.world.get<Terrain3D>(terrain);
    std::string problem;
    auto h = I.world.terrain().heights(I.world, terrain, &problem);
    if (!h)
        bad("/terrain", problem.empty() ? "The heightmap of '" + id + "' cannot be used." : problem,
            "Fix Terrain.heightmap.");
    int size = h->splat[0].valid() ? h->splat[0].size : (h->splat[1].valid() ? h->splat[1].size : 0);
    if (size == 0) size = std::min(h->cells(), 1024);
    const int maps = layer >= 4 || h->splat[1].valid() ? 2 : 1;
    struct Fresh {
        int k;
        std::string path;
    };
    std::vector<Fresh> fresh;
    for (int k = 0; k < maps; ++k) {
        if (h->splat[std::size_t(k)].valid()) continue;
        std::string path;
        if (t.splatMaps.is_array() && std::size_t(k) < t.splatMaps.size() && t.splatMaps[std::size_t(k)].is_string())
            path = t.splatMaps[std::size_t(k)].get<std::string>();
        const std::string where = "Terrain.splatMaps[" + std::to_string(k) + "]";
        if (!path.empty() && fs::exists(path))
            throw CommandError(
                "invalid_argument", where + " '" + path + "' exists but could not be loaded: " + h->planesProblem,
                "Fix or delete the file, or point Terrain.splatMaps at another path; painting would overwrite it.");
        path = path.empty() ? default_splat_path(I, file_stem(id), k, where) : write_target(where, path);
        fresh.push_back({k, path});
    }
    for (const Fresh& f : fresh) {
        TerrainSplat& m = h->splat[std::size_t(f.k)];
        m = TerrainSplat{};
        m.size = size;
        m.rgba.assign(std::size_t(size) * std::size_t(size) * 4, 0);
        if (f.k == 0)
            for (std::size_t p = 0; p < m.rgba.size(); p += 4) m.rgba[p] = 255;
        m.source = f.path;
        m.unsaved = true;
        ++m.version;
        if (!t.splatMaps.is_array()) t.splatMaps = Json::array();
        while (t.splatMaps.size() <= std::size_t(f.k)) t.splatMaps.push_back("");
        t.splatMaps[std::size_t(f.k)] = f.path;
        created.push_back(f.path);
    }
    return created;
}

// ------------------------------------------------------------------------------------------------ foliage

// What the clearing pass does to one Foliage entity.
struct FoliagePlan {
    Entity entity = kNullEntity;
    std::string id, file;
    std::size_t meshCount = 0;
    std::vector<FoliageInstance> current;  // the file now
    std::vector<FoliageInstance> kept;     // what the file holds afterwards
    TerrainSplineFoliage removed;          // what the pass takes out (the record to keep)
    bool restores = false;                 // an older record of this modifier is put back first
    bool write = false;
};

std::shared_ptr<TerrainHeights> heights_of(Engine::Impl& I, Entity terrain) { return I.world.terrain().find(terrain); }

const TerrainSplineEntry* entry_of(Engine::Impl& I, Entity terrain, Entity spline) {
    const TerrainSplineState* st =
        terrain_spline_state(I.world, terrain);  // links the modifiers of a reloaded scene to their entities
    if (!st) return nullptr;
    for (const TerrainSplineEntry& e : st->entries)
        if (e.spline == spline) return &e;
    return nullptr;
}

std::vector<FoliageInstance> read_instances(const Foliage& f, const std::string& id, std::size_t meshCount) {
    auto r = read_foliage(f.instances, meshCount);
    if (!r.ok())
        throw CommandError("invalid_argument", "Foliage '" + id + "': " + r.error().message,
                           r.error().hint.empty()
                               ? "Fix or delete Foliage.instances, or re-scatter with foliage.scatter."
                               : r.error().hint);
    return std::move(r.value());
}

// The foliage to clear: the `foliage` ids, or every Foliage entity that has an instances file. `band` null = only restore what an
// older record took.
std::vector<FoliagePlan> plan_foliage(Engine::Impl& I, const Json& a, const TerrainSplineBand* band,
                                      const TerrainSplineEntry* old) {
    std::vector<Entity> targets;
    if (band) {
        if (a.contains("foliage")) {
            if (!a["foliage"].is_array())
                bad("/foliage", "Expected a list of entity ids", "Write [\"grass\", \"trees\"].");
            for (std::size_t i = 0; i < a["foliage"].size(); ++i) {
                const std::string where = "/foliage/" + std::to_string(i);
                if (!a["foliage"][i].is_string())
                    bad(where, "Expected an entity id", "Give the id of an entity that has a Foliage.");
                Entity e = need_entity(I.world, Json::object({{"foliage", a["foliage"][i]}}), "foliage");
                if (!I.world.get<Foliage>(e)) {
                    const std::vector<std::string> ids = ids_with<Foliage>(I);
                    bad(where, "Entity '" + I.world.id_of(e) + "' has no Foliage component",
                        ids.empty() ? "The scene has no Foliage: foliage.scatter fills one."
                                    : "Foliage entities: " + list_of(ids) + ". " + did_you_mean(I.world.id_of(e), ids));
                }
                if (I.world.get<Foliage>(e)->instances.empty())
                    bad(where, "Foliage '" + I.world.id_of(e) + "' has no instances file",
                        "Fill it with foliage.scatter or foliage.paint first.");
                if (std::find(targets.begin(), targets.end(), e) == targets.end()) targets.push_back(e);
            }
        } else {
            I.world.each<Foliage>([&](Entity e, Foliage& f) {
                if (!f.instances.empty()) targets.push_back(e);
            });
            std::sort(targets.begin(), targets.end(), [](Entity x, Entity y) { return x.bits() < y.bits(); });
        }
    }
    const std::vector<Entity> clearTargets = targets;
    if (old)
        for (const TerrainSplineFoliage& r : old->foliage)
            if (I.world.alive(r.foliage) && I.world.get<Foliage>(r.foliage) &&
                std::find(targets.begin(), targets.end(), r.foliage) == targets.end())
                targets.push_back(r.foliage);
    std::vector<FoliagePlan> plans;
    for (Entity e : targets) {
        Foliage& f = *I.world.get<Foliage>(e);
        if (f.instances.empty()) continue;
        FoliagePlan p;
        p.entity = e;
        p.id = I.world.id_of(e);
        p.file = f.instances;
        p.meshCount = f.meshes.is_array() ? f.meshes.size() : 0;
        p.current = read_instances(f, p.id, p.meshCount);
        std::vector<FoliageInstance> working = p.current;
        if (old)
            for (const TerrainSplineFoliage& r : old->foliage)
                if (r.foliage == e && r.file == p.file) {
                    working = terrain_spline_foliage_restore(working, r);
                    p.restores = true;
                }
        p.removed.foliage = e;
        p.removed.id = p.id;
        p.removed.file = p.file;
        p.removed.originalCount = std::uint32_t(working.size());
        if (band && std::find(clearTargets.begin(), clearTargets.end(), e) != clearTargets.end()) {
            p.removed.indices = terrain_spline_foliage_inside(*band, I.world.world_matrix(e), working);
            for (std::uint32_t i : p.removed.indices) p.removed.instances.push_back(working[i]);
        }
        std::size_t next = 0;
        for (std::size_t i = 0; i < working.size(); ++i) {
            if (next < p.removed.indices.size() && p.removed.indices[next] == i) {
                ++next;
                continue;
            }
            p.kept.push_back(working[i]);
        }
        p.write = p.restores || !p.removed.indices.empty();
        plans.push_back(std::move(p));
    }
    return plans;
}

// Writes the foliage files of `plans` and returns the records the modifier keeps. A write that fails stops the pass: the records of the
// files already written are kept, and the error says which file did not.
std::vector<TerrainSplineFoliage> write_foliage_plans(Engine::Impl& I, std::vector<FoliagePlan>& plans,
                                                      std::vector<TerrainSplineFoliage> oldRecords,
                                                      std::string& failure) {
    std::vector<TerrainSplineFoliage> records;
    for (FoliagePlan& p : plans) {
        if (p.write) {
            const std::string file = write_target("Foliage.instances of '" + p.id + "'", p.file);
            auto w = write_foliage(file, p.kept, std::uint32_t(p.meshCount));
            if (!w.ok()) {
                failure = file + ": " + w.error().message;
                break;
            }
            I.world.bump_revision(p.entity);
        }
        if (!p.removed.indices.empty()) records.push_back(std::move(p.removed));
        oldRecords.erase(std::remove_if(oldRecords.begin(), oldRecords.end(),
                                        [&](const TerrainSplineFoliage& r) { return r.foliage == p.entity; }),
                         oldRecords.end());
    }
    for (TerrainSplineFoliage& r : oldRecords) records.push_back(std::move(r));  // files not reached stay as they were
    return records;
}

// ------------------------------------------------------------------------------------------------ the commands

Json rect_json(const TerrainRect& r) {
    if (r.empty()) return Json();
    return Json::object({{"c0", r.c0}, {"r0", r.r0}, {"c1", r.c1}, {"r1", r.r1}});
}

std::vector<std::string> save_files(Engine::Impl& I, Entity e) {
    std::vector<std::string> written;
    auto r = save_terrain_files(I.world, e, &written, caller_capabilities().has(Capability::WriteAnywhere));
    if (!r.ok()) throw CommandError("write_failed", r.error().message + " The edit stays in memory.", r.error().hint);
    return written;
}

// "clamped": samples whose height the Terrain's range cut (a curve above heightOffset + heightScale, or a bed under heightOffset).
void add_clamped(Engine::Impl& I, Entity terrain, std::uint64_t clamped, Json& out) {
    out["clamped"] = clamped;
    if (clamped == 0) return;
    const Terrain3D* t = I.world.get<Terrain3D>(terrain);
    const double lo = t ? double(t->heightOffset) : 0.0,
                 hi = t ? double(t->heightOffset) + double(t->heightScale) : 0.0;
    out["warnings"] =
        Json::array({std::to_string(clamped) + " height sample(s) are outside the terrain's height range (" +
                     std::format("{}", round3(lo)) + " .. " + std::format("{}", round3(hi)) +
                     " m before the Transform, Terrain.heightOffset .. heightOffset + heightScale), so the ground "
                     "there stops at the end "
                     "of the range instead of following the curve. Raise Terrain.heightScale (or lower heightOffset), "
                     "or move the spline into the range."});
}

bool wants_save(const Json& a) { return a.contains("save") && a["save"].is_boolean() && a["save"].get<bool>(); }
bool wants_dry_run(const Json& a) {
    return a.contains("dryRun") && a["dryRun"].is_boolean() && a["dryRun"].get<bool>();
}

Json do_apply(Engine::Impl& I, const Json& a) {
    const Entity terrain = need_terrain(I, a);
    const Entity spline = need_with_spline(I, a, "spline");
    const std::string terrainId = I.world.id_of(terrain), splineId = I.world.id_of(spline);
    const TerrainSplineParams params = parse_params(I, a, terrain);
    const bool dry = wants_dry_run(a);

    auto band = TerrainSplineBand::make(I.world, spline, params);
    if (!band.ok()) throw CommandError("invalid_argument", band.error().message + " (at /spline)", band.error().hint);
    // Everything that can be refused is checked before the first write.
    auto plan = terrain_spline_plan(I.world, terrain, spline, params);
    if (!plan.ok()) throw CommandError("invalid_argument", plan.error().message, plan.error().hint);
    const TerrainSplineEntry* old = entry_of(I, terrain, spline);
    std::vector<FoliagePlan> foliage = plan_foliage(I, a, params.clearFoliage ? &band.value() : nullptr, old);
    std::uint64_t cleared = 0, restored = 0;
    for (const FoliagePlan& p : foliage) {
        cleared += p.removed.indices.size();
        if (p.restores && old)
            for (const TerrainSplineFoliage& r : old->foliage)
                if (r.foliage == p.entity) restored += r.indices.size();
    }

    Json out = Json::object({{"terrain", terrainId},
                             {"spline", splineId},
                             {"mode", params.mode == TerrainSplineMode::Carve ? "carve" : "flatten"},
                             {"dryRun", dry},
                             {"changedSamples", plan->heightSamples},
                             {"paintedTexels", plan->splatTexels},
                             {"foliageRemoved", cleared},
                             {"rect", rect_json(plan->heights)}});
    double minX, minZ, maxX, maxZ;
    band->ground_bounds(minX, minZ, maxX, maxZ);
    out["bounds"] = Json::array({round3(minX), round3(minZ), round3(maxX), round3(maxZ)});
    add_clamped(I, terrain, plan->clamped, out);
    if (dry) {
        out["modifiers"] = plan->modifiers + (old ? 0 : 1);
        out["note"] = "Dry run: nothing was written. terrain.apply_spline without dryRun applies it.";
        return out;
    }
    if (params.paintLayer >= 0) {
        Json created = ensure_maps(I, terrain, terrainId, params.paintLayer);
        if (!created.empty()) {
            out["created"] = created;
            out["sceneChanged"] = true;
        }
    }
    auto done = terrain_spline_apply(I.world, terrain, spline, params);
    if (!done.ok()) throw CommandError("invalid_argument", done.error().message, done.error().hint);
    out["changedSamples"] = done->heightSamples;
    add_clamped(I, terrain, done->clamped, out);
    out["paintedTexels"] = done->splatTexels;
    out["rect"] = rect_json(done->heights);
    out["modifiers"] = done->modifiers;
    out["pristineBytes"] = done->pristineBytes;

    std::string failure;
    {
        auto h = heights_of(I, terrain);
        TerrainSplineEntry* now = nullptr;
        for (TerrainSplineEntry& e : h->splines->entries)
            if (e.spline == spline) now = &e;
        std::vector<TerrainSplineFoliage> oldRecords =
            now ? std::move(now->foliage) : std::vector<TerrainSplineFoliage>{};
        if (now) now->foliage = write_foliage_plans(I, foliage, std::move(oldRecords), failure);
    }
    out["foliageRestored"] = restored;
    if (!failure.empty())
        throw CommandError("write_failed", "The terrain was changed, but the foliage could not be cleared: " + failure,
                           "Check that the folder is writable and the file is not open elsewhere, then run "
                           "terrain.apply_spline again.");
    if (wants_save(a)) {
        Json files = Json::array();
        for (const std::string& f : save_files(I, terrain)) files.push_back(f);
        out["saved"] = files;
    }
    out["unsaved"] = heights_of(I, terrain)->any_unsaved();
    out["undo"] = "terrain.remove_spline {\"terrain\":\"" + terrainId + "\",\"spline\":\"" + splineId + "\"}";
    return out;
}

Json do_remove(Engine::Impl& I, const Json& a) {
    const Entity terrain = need_terrain(I, a);
    const Entity spline = need_with_spline(I, a, "spline");
    const std::string terrainId = I.world.id_of(terrain), splineId = I.world.id_of(spline);
    const TerrainSplineEntry* old = entry_of(I, terrain, spline);
    if (!old) {
        std::vector<std::string> names;
        if (auto h = heights_of(I, terrain); h && h->splines)
            for (const TerrainSplineEntry& e : h->splines->entries) names.push_back(e.splineId);
        const std::string memory = "Spline modifiers live in memory and follow their spline by id when the scene is "
                                   "loaded again; only reading the terrain's heightmap from disk again drops them, and "
                                   "the ground saved there is then the new original (there is nothing to restore).";
        bad("/spline", "Spline '" + splineId + "' has no modifier on terrain '" + terrainId + "'",
            names.empty()
                ? "The terrain has no spline modifiers: terrain.apply_spline adds one. " + memory
                : "Modifiers on this terrain: " + list_of(names) + ". " + did_you_mean(splineId, names) + " " + memory);
    }
    std::vector<FoliagePlan> foliage = plan_foliage(I, a, nullptr, old);
    std::uint64_t restored = 0;
    for (const TerrainSplineFoliage& r : old->foliage) restored += r.indices.size();
    std::vector<TerrainSplineFoliage> oldRecords = old->foliage;
    auto done = terrain_spline_remove(I.world, terrain, spline);
    if (!done.ok()) throw CommandError("invalid_argument", done.error().message, done.error().hint);
    std::string failure;
    write_foliage_plans(I, foliage, std::move(oldRecords), failure);
    if (!failure.empty())
        throw CommandError("write_failed", "The terrain was restored, but the foliage could not be: " + failure,
                           "Check that the folder is writable and the file is not open elsewhere.");
    Json out = Json::object({{"terrain", terrainId},
                             {"spline", splineId},
                             {"restoredSamples", done->heightSamples},
                             {"rect", rect_json(done->heights)},
                             {"foliageRestored", restored},
                             {"modifiers", done->modifiers}});
    if (wants_save(a)) {
        Json files = Json::array();
        for (const std::string& f : save_files(I, terrain)) files.push_back(f);
        out["saved"] = files;
    }
    out["unsaved"] = heights_of(I, terrain)->any_unsaved();
    return out;
}

}  // namespace

void register_spline_terrain_commands(Engine& engine, Engine::Impl& I) {
    (void)engine;
    I.commands.add(
        {"terrain.apply_spline",
         "Flatten a Terrain under a Spline (a road) or carve a bed into it (a river), with a falloff; optionally paint "
         "a layer and clear foliage.",
         "Shapes the heights of a Terrain along the curve of an entity's Spline, non-destructively. Every terrain "
         "sample whose distance on the ground to "
         "the curve is at most half the width there gets the curve's height (`mode` flatten) or `depth` metres below "
         "it (`carve`: never raises "
         "the ground); over the next `falloff` metres the height blends back to the original ground (`falloffShape` "
         "linear or smooth); "
         "farther away nothing changes, bit for bit. The width is the width of the spline's points (Spline.width, "
         "points[i].width) unless "
         "`width` overrides it. `paintLayer` (0..7) also paints that layer of the splat maps over the band and its "
         "falloff (`paintStrength`; the "
         "maps are created like terrain.paint does). `clearFoliage` removes the instances of the foliage files (every "
         "Foliage entity with an "
         "instances file, or the ids of `foliage`) that stand inside the flat band; terrain.remove_spline, or applying "
         "again, puts them back. Details: docs.read BIG_WORLDS_TERRAIN, \"Terrain under a spline\"." FA_COMMAND_DETAILS
         "The terrain keeps the original samples under every modifier in memory, so editing the Spline "
         "(scene.set_component, the editor's "
         "gizmos), moving it or moving the terrain re-applies the modifier on the next frame (also while the editor is "
         "paused), "
         "terrain.remove_spline restores the ground bit for bit, and several splines compose in order of `priority` "
         "(ascending), then by "
         "entity id, whatever order they were applied in. Only the samples a modifier wrote (its band and falloff) are "
         "ever put back: a "
         "terrain.sculpt or terrain.paint stroke made elsewhere, even inside the curve's bounding box, stays, while "
         "one inside a band is "
         "replaced the next time the modifier applies. Applying "
         "the same spline again replaces its modifier. The terrain's transform is honoured. The colliders and the "
         "renderer follow. "
         "The modifiers are session memory, not saved in the scene: a saved terrain holds the shaped samples, and "
         "terrain.undo does not know "
         "them (remove the modifier instead); a sculpt under a modifier is replaced when the modifier re-applies. "
         "`dryRun` counts and writes "
         "nothing. A curve (minus depth) outside Terrain.heightOffset .. + heightScale is cut at the end of the range: "
         "`clamped` counts those "
         "samples and `warnings` says so. Result: {terrain, spline, mode, changedSamples, paintedTexels, clamped, "
         "warnings?, foliageRemoved, foliageRestored, rect (sample indices), "
         "bounds ([minX, minZ, maxX, maxZ] world), modifiers, created?, saved?, unsaved, dryRun, undo}. "
         "Example: terrain.apply_spline "
         "{\"spline\":\"road\",\"mode\":\"flatten\",\"width\":8,\"falloff\":10,\"paintLayer\":1,\"clearFoliage\":true}",
         parse_schema(R"({"type":"object","properties":{
           "spline":{"type":"string","description":"Entity id of the Spline (the road or river centreline)."},
           "terrain":{"type":"string","description":"Entity id of the Terrain (default: the only Terrain of the scene)."},
           "mode":{"type":"string","enum":["flatten","carve"],"default":"flatten","description":"flatten: the band follows the curve's height (a road). carve: the band is `depth` metres below the curve and never raises the ground (a river bed)."},
           "width":{"type":"number","minimum":0,"maximum":10000,"description":"Metres of the flat band. Default (0 or left out): the width of the spline's points."},
           "falloff":{"type":"number","minimum":0,"maximum":2000,"default":6,"description":"Metres of blend back to the original ground on each side of the band."},
           "falloffShape":{"type":"string","enum":["linear","smooth"],"default":"smooth","description":"The curve of the blend: linear, or smooth (flat at both ends)."},
           "depth":{"type":"number","minimum":0,"maximum":2000,"default":1.5,"description":"carve: metres below the curve's height."},
           "paintLayer":{"type":"integer","minimum":0,"maximum":7,"description":"Paint this Terrain layer over the band and its falloff (map = layer / 4, channel = layer % 4). Left out: no paint."},
           "paintStrength":{"type":"number","minimum":0,"maximum":1,"default":1,"description":"How much of the layer a texel on the curve gets (1 = all)."},
           "clearFoliage":{"type":"boolean","default":false,"description":"Remove the foliage instances inside the flat band (kept in memory; terrain.remove_spline brings them back)."},
           "foliage":{"type":"array","items":{"type":"string"},"description":"With clearFoliage: the ids of the Foliage entities to clear (default: every Foliage with an instances file)."},
           "priority":{"type":"integer","default":0,"description":"The modifiers of a terrain apply in ascending priority, then in entity order: the last one wins where bands meet."},
           "dryRun":{"type":"boolean","default":false,"description":"Count the samples, texels and instances it would change and write nothing."},
           "save":{"type":"boolean","default":false,"description":"Also write the changed terrain files now (atomic)."}},"required":["spline"]})"),
         false, "world"},
        [&I](const Json& a) { return do_apply(I, a); });

    I.commands.add({"terrain.remove_spline",
                    "Take a spline's modifier off a Terrain: the ground (and the foliage it cleared) comes back.",
                    "Removes the modifier terrain.apply_spline added for `spline`: the heights and the painted splat "
                    "texels it covered go back to what "
                    "they were, bit for bit, wherever it wrote them and no other modifier covers them (the others "
                    "apply again, in order; every other sample, "
                    "such as a later sculpt outside its band, stays), and the foliage instances it "
                    "cleared are put back in their files. Result: {terrain, spline, restoredSamples, rect, "
                    "foliageRestored, modifiers, saved?, unsaved}. A sculpt or paint stroke made inside the band "
                    "is replaced by the restored ground (and by the next re-apply of any modifier there). "
                    "The modifiers are in memory: they follow their spline by id when the scene is loaded again, and "
                    "only reading the terrain's heightmap from disk again drops them. "
                    "Example: terrain.remove_spline {\"spline\":\"road\"}",
                    parse_schema(R"({"type":"object","properties":{
           "spline":{"type":"string","description":"Entity id of the Spline whose modifier to remove."},
           "terrain":{"type":"string","description":"Entity id of the Terrain (default: the only Terrain of the scene)."},
           "save":{"type":"boolean","default":false,"description":"Also write the changed terrain files now (atomic)."}},"required":["spline"]})"),
                    false, "world"},
                   [&I](const Json& a) { return do_remove(I, a); });

    declare_command_capabilities(I.commands, {{"terrain.apply_spline", capability_sets::edits_project()},
                                              {"terrain.remove_spline", capability_sets::edits_project()}});
}

}  // namespace fa
