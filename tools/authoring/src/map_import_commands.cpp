// scene.import_map (M102): a Tiled (.tmx/.tmj) or LDtk (.ldtk) map becomes entities of a scene FILE, and an edited map can be
// imported again without losing what was changed in the engine.
//
// The way it works (docs/assets/ASSETS_IMPORT_MAPS.md):
//   1. read_map_file (map_read_*.cpp) builds a MapModel; the project root is the folder the map's files may live under.
//   2. The model becomes a PLAN: one entry per entity (the root, one Tilemap per layer and tileset, one group per object layer,
//      one entity per object), each with its entity JSON and, for a Tilemap, its grid (`tiles`, `logic`) kept apart.
//   3. The plan is built in a scratch World (W2): the canonical value of every field, prefab instances expanded. A field's HASH
//      is the sha256 of its value there; a tile grid is one field (width, height, tiles and logic together).
//   4. The scene file is loaded into another scratch World (W) as scene.import_ascii's file mode does, the plan is merged into
//      it with the lock file (`<scene>.import.json`: the hash each field had when the import wrote it) deciding, per field,
//      between "the import wrote it, so update it" and "somebody changed it, so keep it", and W is saved with prefab
//      references kept. The running engine is never touched.
#include <algorithm>
#include <cctype>
#include <climits>
#include <cmath>
#include <cstring>
#include <map>
#include <optional>
#include <set>
#include <utility>

#include "authoring_internal.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "fa/scene/serialize.h"
#include "fa/scene/tile_rules.h"
#include "fa/scene/tilemap.h"
#include "map_model.h"

namespace fa {

namespace {

using maps::LayerKind;
using maps::MapAutoRule;
using maps::MapLayer;
using maps::MapModel;
using maps::MapObject;
using maps::MapProperty;
using maps::MapTileset;
using maps::Orientation;

constexpr std::uint64_t kMaxImportCells = 1ull << 22;  // tile cells of all the Tilemaps one import writes (4 Mi)
constexpr std::size_t kListCap = 200;                  // entries one result list shows (its count is always complete)
constexpr std::size_t kEntityListCap = 1000;
constexpr std::size_t kWarningCap = 300;
constexpr int kEllipsePoints = 16;
constexpr const char* kLockFormat = "factoria.import-lock/1";
constexpr const char* kEntityPseudo = "$entity";  // name, tags and active of an entity, in the hash tables

[[noreturn]] void fail(const char* code, const std::string& message, const std::string& hint = {},
                       Json data = nullptr) {
    throw CommandError(code, message, hint, std::move(data));
}

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

const Json* find_key(const Json& o, const char* key) {
    if (!o.is_object()) return nullptr;
    auto it = o.find(key);
    return it == o.end() ? nullptr : &*it;
}

std::string string_of(const Json& o, const char* key) {
    const Json* v = find_key(o, key);
    return v && v->is_string() ? v->get<std::string>() : std::string();
}

std::string escape_pointer(std::string_view s) {
    std::string out;
    for (char c : s) {
        if (c == '~')
            out += "~0";
        else if (c == '/')
            out += "~1";
        else
            out += c;
    }
    return out;
}

double r4(double v) {
    const double r = std::round(v * 10000.0) / 10000.0;
    return r == 0 ? 0.0 : r;  // no -0: it is a different JSON text than 0
}
Json vec2(double x, double y) { return Json::array({r4(x), r4(y)}); }
Json vec3(double x, double y, double z) { return Json::array({r4(x), r4(y), r4(z)}); }

std::string slug(std::string_view s, const char* fallback) {
    std::string out;
    bool lastSep = true;
    for (unsigned char c : s) {
        if (c < 128 && std::isalnum(c)) {
            out += char(std::tolower(c));
            lastSep = false;
        } else if (!lastSep) {
            out += '_';
            lastSep = true;
        }
    }
    if (out.size() > 40) out.resize(40);
    while (!out.empty() && out.back() == '_') out.pop_back();
    return out.empty() ? std::string(fallback) : out;
}

// A property or field name compared loosely: letters and digits only, lowercase ("Max HP", "max_hp" and "maxHp" agree).
std::string norm_name(std::string_view s) {
    std::string out;
    for (unsigned char c : s)
        if (c < 128 && std::isalnum(c)) out += char(std::tolower(c));
    return out;
}

std::string short_hash(std::string_view text) { return sha256_hex(text).substr(0, 16); }
std::string hash_json(const Json& j) { return short_hash(j.dump()); }

// One list of the result: the first `cap` entries and the real count.
struct Listed {
    Json items = Json::array();
    std::size_t total = 0;
    std::size_t cap = kListCap;
    void add(Json item) {
        ++total;
        if (items.size() < cap) items.push_back(std::move(item));
    }
};

struct Report {
    std::vector<std::string> warnings;
    std::set<std::string> seen;
    std::size_t moreWarnings = 0;
    Listed kept, removed, deleted, untranslated, issues, unplaced, entities;
    std::vector<std::string> notes;
    Report() { entities.cap = kEntityListCap; }
    void warn(const std::string& w) {
        if (!seen.insert(w).second) return;
        if (warnings.size() < kWarningCap)
            warnings.push_back(w);
        else
            ++moreWarnings;
    }
    void note(const std::string& n) { notes.push_back(n); }
};

// ---- arguments ---------------------------------------------------------------------------------------------------------

// What `mapping` says about one kind of object.
struct ObjMapping {
    std::string key;
    bool skip = false;
    bool collider = false;
    std::string prefab;
    Json components = Json::object();
};

struct Args {
    std::string file, scene, lockPath, level, into, rootDir;
    std::map<std::string, ObjMapping> mapping;
    std::vector<std::string> force;
    bool dryRun = false;
};

// A project-relative path argument. `forWrite`: judged by resolve_caller_project_path (needs writeProject); `predictWrite` (a dry
// run's scene): the same rules, no capability needed; else a path that is only read.
std::string path_arg(const std::string& raw, const char* key, bool forWrite, bool predictWrite, const char* example) {
    const std::string k = key;
    if (raw.empty())
        fail("invalid_argument", "'" + k + "' of scene.import_map must be a project-relative path",
             "Example: \"" + k + "\": \"" + example + "\".");
    std::string path;
    if (forWrite) {
        path = resolve_caller_project_path(raw, "scene.import_map");
    } else if (predictWrite) {
        auto judged =
            fs::resolve_for_write(raw, fs::WriteRoot::Project, caller_capabilities().has(Capability::WriteAnywhere));
        if (!judged.ok()) {
            const std::string code(fs::path_error_code(judged.error()));
            throw CommandError(code.empty() ? "invalid_argument" : code, judged.error().message, judged.error().hint);
        }
        path = fs::project_spelling(judged.value());
    } else {
        if (fs::is_absolute(raw))
            fail("invalid_argument",
                 "'" + k + "' of scene.import_map must be project-relative, but '" + raw + "' is absolute",
                 "Use the path inside the project, e.g. \"" + k + "\": \"" + example + "\".");
        auto norm = fs::normalize_checked(raw);
        if (!norm.ok()) fail("invalid_argument", "'" + k + "': " + norm.error().message, norm.error().hint);
        path = norm.value();
    }
    if (path.empty() || fs::is_directory(path))
        fail("invalid_argument", "'" + k + "' is '" + raw + "', which is a folder, not a file",
             "Name the file, e.g. \"" + k + "\": \"" + example + "\".");
    return path;
}

std::vector<std::string> project_files(const char* suffix) {
    std::vector<std::string> out;
    for (const std::string& f : fs::list("", true, ".json"))
        if (ends_with(f, suffix) && !starts_with(f, ".factoria/") && !starts_with(f, ".git/")) out.push_back(f);
    return out;
}

std::map<std::string, ObjMapping> parse_mapping(const Json& m) {
    std::map<std::string, ObjMapping> out;
    if (!m.is_object())
        fail("invalid_argument",
             "'mapping' must be an object {\"<type, class or name>\": {...}}, got " + describe_json_value(m),
             "Example: {\"Coin\": {\"prefab\": \"prefabs/coin.prefab.json\"}, \"Spawn\": {\"components\": {\"Tag\": "
             "{}}}, "
             "\"Debug\": {\"skip\": true}}.");
    static const std::vector<std::string> keys = {"prefab", "components", "skip", "collider"};
    for (auto it = m.begin(); it != m.end(); ++it) {
        const std::string at = "/mapping/" + escape_pointer(it.key());
        const Json& v = it.value();
        if (!v.is_object())
            fail("invalid_argument",
                 at + ": must be an object like {\"prefab\": \"prefabs/x.prefab.json\"}, got " + describe_json_value(v),
                 "Use \"prefab\", \"components\", \"skip\" or \"collider\".");
        ObjMapping om;
        om.key = it.key();
        for (auto f = v.begin(); f != v.end(); ++f) {
            const std::string fat = at + "/" + escape_pointer(f.key());
            if (std::find(keys.begin(), keys.end(), f.key()) == keys.end())
                fail("invalid_argument", fat + ": unknown key '" + f.key() + "'", did_you_mean(f.key(), keys));
            if (f.key() == "skip" || f.key() == "collider") {
                if (!f.value().is_boolean())
                    fail("invalid_argument", fat + ": must be true or false, got " + describe_json_value(f.value()));
                (f.key() == "skip" ? om.skip : om.collider) = f.value().get<bool>();
            } else if (f.key() == "prefab") {
                if (!f.value().is_string() || f.value().get<std::string>().empty())
                    fail("invalid_argument",
                         fat + ": must be a prefab file path, got " + describe_json_value(f.value()),
                         "Example: \"prefabs/coin.prefab.json\".");
                auto norm = fs::normalize_checked(f.value().get<std::string>());
                if (!norm.ok() || fs::is_absolute(f.value().get<std::string>()))
                    fail("invalid_argument",
                         fat + ": '" + f.value().get<std::string>() + "' is not a project-relative path",
                         "Use the prefab's path inside the project.");
                om.prefab = norm.value();
                if (!fs::exists(om.prefab))
                    fail("not_found", fat + ": prefab '" + om.prefab + "' does not exist",
                         did_you_mean(om.prefab, project_files(".prefab.json")) + " Nothing was written.");
            } else {  // components
                if (!f.value().is_object())
                    fail("invalid_argument", fat + ": must be an object {\"<Component>\": {fields}}, got " +
                                                 describe_json_value(f.value()));
                for (auto c = f.value().begin(); c != f.value().end(); ++c) {
                    const std::string cat = fat + "/" + escape_pointer(c.key());
                    if (!TypeRegistry::global().find(c.key()))
                        fail("invalid_argument", cat + ": unknown component '" + c.key() + "'",
                             TypeRegistry::global().suggest(c.key()).empty()
                                 ? "scene.list_components lists them."
                                 : "Did you mean '" + TypeRegistry::global().suggest(c.key()) + "'?");
                    if (!c.value().is_object())
                        fail("invalid_argument",
                             cat + ": must be an object of fields, got " + describe_json_value(c.value()));
                }
                om.components = f.value();
            }
        }
        if (!om.skip && om.prefab.empty() && om.components.empty() && !om.collider)
            fail("invalid_argument", at + ": says nothing about the object",
                 "Give a \"prefab\", \"components\", \"collider\": true or \"skip\": true.");
        out[it.key()] = std::move(om);
    }
    return out;
}

Args parse_args(const Json& a) {
    Args r;
    r.dryRun = [&] {
        const Json* v = find_key(a, "dryRun");
        return v && v->is_boolean() && v->get<bool>();
    }();
    r.file = path_arg(string_of(a, "file"), "file", false, false, "maps/level1.tmj");
    r.scene = path_arg(string_of(a, "scene"), "scene", !r.dryRun, r.dryRun, "scenes/level1.scene.json");
    r.level = string_of(a, "level");
    r.into = string_of(a, "into");
    if (const Json* ri = find_key(a, "rootDir"); ri && ri->is_string() && !ri->get<std::string>().empty()) {
        auto norm = fs::normalize_checked(ri->get<std::string>());
        if (!norm.ok() || fs::is_absolute(ri->get<std::string>()))
            fail("invalid_argument",
                 "'rootDir' must be a project-relative folder, got '" + ri->get<std::string>() + "'",
                 "It is the folder the map's tilesets and templates may live under; leave it out for the whole "
                 "project.");
        r.rootDir = norm.value();
        if (!r.rootDir.empty() && !fs::is_directory(r.rootDir))
            fail("not_found", "'rootDir' '" + r.rootDir + "' is not a folder of the project");
    }
    if (const Json* m = find_key(a, "mapping")) r.mapping = parse_mapping(*m);
    if (const Json* f = find_key(a, "force")) {
        if (!f->is_array())
            fail("invalid_argument",
                 "'force' must be an array of layer names, entity ids or \"*\", got " + describe_json_value(*f));
        for (const Json& x : *f) {
            if (!x.is_string())
                fail("invalid_argument", "'force' entries must be strings, got " + describe_json_value(x));
            r.force.push_back(x.get<std::string>());
        }
    }
    r.lockPath = ends_with(r.scene, ".scene.json") ? r.scene.substr(0, r.scene.size() - 11) + ".import.json"
                                                   : r.scene + ".import.json";
    if (!r.dryRun) r.lockPath = resolve_caller_project_path(r.lockPath, "scene.import_map");
    return r;
}

// ---- the plan ----------------------------------------------------------------------------------------------------------

struct PlanEntity {
    std::string key, id, name, parentKey, parentId, layerName, prefab;
    Json json = Json::object();  // what entity_from_json takes (no children, no big arrays)
    bool isTilemap = false;
    int gridW = 0, gridH = 0;
    std::vector<int> tiles, logic;  // the grid of a Tilemap
    int tileCount = 0;              // tiles of the Tilemap's tileset (0 = unknown), for check_tile_rules
    bool adoptable = false;         // the root: an existing entity of that id is used as it is
};

struct TilesetExtras {
    Json solid = Json::array(), shapes = Json::array(), anims = Json::array();
};

// The rules one source Tilemap collects (an IntGrid layer's own and those of the auto layers that read it).
struct RuleSet {
    std::map<std::string, int> values;
    int seed = 0;
    std::vector<Json> rules;
    std::set<std::string> names;
};

struct Builder {
    const MapModel& m;
    const Args& a;
    Report& rep;
    const World& scene;
    const std::map<std::string, std::string>& lockIds;  // stable key -> entity id of the earlier import
    std::string rootId;
    std::vector<PlanEntity> plan;
    std::set<std::string> takenIds, tilemapNames;
    std::map<std::string, std::size_t> tilemapOfLayer;  // layer name -> plan index of its first Tilemap
    std::map<std::size_t, RuleSet> ruleSets;
    std::map<int, TilesetExtras> extras;
    std::uint64_t cells = 0;
    int tilemapOrder = 0;
    Json layerReports = Json::array();
    std::size_t skippedObjects = 0, importedObjects = 0;
    std::map<std::string, std::vector<std::string>> prefabComponents;  // prefab path -> root component names
    std::size_t unplacedCount = 0;

    Builder(const MapModel& model, const Args& args, Report& r, const World& s,
            const std::map<std::string, std::string>& ids)
        : m(model), a(args), rep(r), scene(s), lockIds(ids) {
        for (const auto& kv : lockIds) takenIds.insert(kv.second);
    }

    std::string pick_id(const std::string& key, const std::string& base, const std::string& parentId, bool root) {
        if (auto it = lockIds.find(key); it != lockIds.end()) return it->second;
        auto adoptable = [&](const std::string& c) {
            const Entity e = scene.find_by_id(c);
            if (e.is_null()) return true;
            if (root) return true;
            const Entity p = scene.parent(e);
            return !p.is_null() && scene.id_of(p) == parentId;
        };
        std::string c = base;
        for (int n = 2; takenIds.count(c) || !adoptable(c); ++n) c = base + "_" + std::to_string(n);
        takenIds.insert(c);
        return c;
    }

    std::size_t add(PlanEntity p) {
        plan.push_back(std::move(p));
        return plan.size() - 1;
    }

    std::string layer_key(const MapLayer& L) const {
        return "layer:" + (L.id > 0 || m.format == "ldtk" ? std::to_string(L.id) : L.name);
    }

    // Where a layer's origin lies in the Tilemap entity's space: the map's top-left corner, +Y up (an isometric map's top corner).
    void layer_origin(const MapLayer& L, bool forTiles, double& x, double& y) const {
        x = L.offsetX;
        y = -double(L.offsetY);
        if (m.orientation == Orientation::Isometric) {
            x += double(m.height) * m.tileWidth / 2.0;
        } else if (forTiles) {
            x += double(m.originCol) * m.tileWidth;
            y -= double(m.originRow) * m.tileHeight;
        }
    }

    // ---- tilesets
    const TilesetExtras& tileset_extras(int index) {
        auto [it, isNew] = extras.try_emplace(index);
        if (!isNew) return it->second;
        const MapTileset& ts = m.tilesets[std::size_t(index)];
        TilesetExtras& ex = it->second;
        std::size_t skippedShapes = 0, clippedAnims = 0;
        const auto close_to = [](double a_, double b_) { return std::fabs(a_ - b_) < 0.01; };
        for (const maps::MapTile& t : ts.tiles) {
            if (t.id < 0) continue;
            if (!t.collision.empty()) {
                if (t.collision.size() == 1 && t.collision[0].kind == maps::ShapeKind::Rectangle &&
                    close_to(t.collision[0].x, 0) && close_to(t.collision[0].y, 0) &&
                    close_to(t.collision[0].width, ts.tileWidth) && close_to(t.collision[0].height, ts.tileHeight)) {
                    ex.solid.push_back(t.id);
                } else {
                    Json parts = Json::array();
                    for (const maps::MapShape& s : t.collision) {
                        if (parts.size() >= std::size_t(kMaxShapesPerTile)) {
                            ++skippedShapes;
                            continue;
                        }
                        if (s.kind == maps::ShapeKind::Rectangle && s.width > 0 && s.height > 0) {
                            parts.push_back(
                                Json::object({{"rect", Json::array({r4(s.x), r4(s.y), r4(s.width), r4(s.height)})}}));
                        } else if (s.kind == maps::ShapeKind::Polygon && s.points.size() >= 3 &&
                                   s.points.size() <= std::size_t(kMaxPolygonPoints)) {
                            Json pts = Json::array();
                            for (const maps::MapPoint& p : s.points) pts.push_back(vec2(s.x + p.x, s.y + p.y));
                            parts.push_back(Json::object({{"polygon", pts}}));
                        } else if (s.kind == maps::ShapeKind::Ellipse && s.width > 0 && s.height > 0) {
                            Json pts = Json::array();
                            const double cx = s.x + s.width / 2.0, cy = s.y + s.height / 2.0;
                            const double rad = s.rotation * 3.14159265358979323846 / 180.0;
                            for (int i = 0; i < kEllipsePoints; ++i) {
                                const double t2 = 2.0 * 3.14159265358979323846 * i / kEllipsePoints;
                                const double px = cx - s.x + (s.width / 2.0) * std::cos(t2);
                                const double py = cy - s.y + (s.height / 2.0) * std::sin(t2);
                                pts.push_back(vec2(s.x + px * std::cos(rad) - py * std::sin(rad),
                                                   s.y + px * std::sin(rad) + py * std::cos(rad)));
                            }
                            parts.push_back(Json::object({{"polygon", pts}}));
                        } else {
                            ++skippedShapes;
                        }
                    }
                    if (!parts.empty() && ex.shapes.size() < std::size_t(kMaxTileShapeEntries))
                        ex.shapes.push_back(Json::object({{"tile", t.id}, {"shapes", parts}}));
                }
            }
            if (!t.animation.empty()) {
                Json frames = Json::array();
                for (const maps::MapAnimationFrame& f : t.animation) {
                    if (frames.size() >= std::size_t(kMaxAnimationFrames)) {
                        ++clippedAnims;
                        break;
                    }
                    frames.push_back(Json::object({{"tile", std::max(f.tile, 0)}, {"ms", std::max(f.ms, 1)}}));
                }
                if (ex.anims.size() < std::size_t(kMaxTileAnimations))
                    ex.anims.push_back(Json::object({{"tile", t.id}, {"frames", frames}}));
            }
        }
        if (skippedShapes)
            rep.warn("Tileset '" + ts.name + "': " + std::to_string(skippedShapes) +
                     " collision shape(s) were not imported (points, polylines, empty shapes, or more than " +
                     std::to_string(kMaxShapesPerTile) + " shapes or " + std::to_string(kMaxPolygonPoints) +
                     " points on one tile).");
        if (clippedAnims)
            rep.warn("Tileset '" + ts.name + "': an animation has more than " + std::to_string(kMaxAnimationFrames) +
                     " frames; the extra frames were dropped.");
        return ex;
    }

    int tileset_index_of(std::int32_t gid, int& lastIndex) const {
        if (lastIndex >= 0) {
            const MapTileset& t = m.tilesets[std::size_t(lastIndex)];
            if (t.tileCount > 0 && gid >= t.firstGid && gid - t.firstGid < t.tileCount) return lastIndex;
        }
        const MapTileset* t = m.tileset_of(gid);
        if (!t) return -1;
        lastIndex = int(t - m.tilesets.data());
        return lastIndex;
    }

    // ---- tile and IntGrid layers
    void add_tile_layer(const MapLayer& L, int order, const std::string& rootKey) {
        const std::string lkey = layer_key(L);
        if (L.width <= 0 || L.height <= 0) {
            rep.warn("Layer '" + L.name + "' has no cells and was not imported.");
            return;
        }
        const std::uint64_t cellsN = std::uint64_t(L.width) * std::uint64_t(L.height);
        bool haveTiles = !L.tiles.empty();
        if (haveTiles && L.tiles.size() != cellsN) {
            rep.warn("Layer '" + L.name + "': its tile data has " + std::to_string(L.tiles.size()) + " cells, not " +
                     std::to_string(cellsN) + "; the tiles were not imported.");
            haveTiles = false;
        }
        bool haveLogic = !L.intGrid.empty() && L.kind == LayerKind::IntGrid;
        if (haveLogic && L.intGrid.size() != cellsN) {
            rep.warn("Layer '" + L.name + "': its IntGrid data has " + std::to_string(L.intGrid.size()) +
                     " cells, not " + std::to_string(cellsN) + "; the IntGrid was not imported.");
            haveLogic = false;
        }
        // Which tilesets the cells use (in tileset order).
        std::set<int> usedSet;
        std::size_t unowned = 0;
        if (haveTiles) {
            int last = -1;
            for (std::int32_t v : L.tiles) {
                if (v <= 0) continue;
                const int ti = tileset_index_of(v & kTileIndexMask, last);
                if (ti < 0)
                    ++unowned;
                else
                    usedSet.insert(ti);
            }
        }
        if (unowned)
            rep.warn("Layer '" + L.name + "': " + std::to_string(unowned) +
                     " cell(s) hold a tile id that no tileset of the map owns; they were left empty.");
        std::vector<int> groups(usedSet.begin(), usedSet.end());
        if (groups.empty()) {
            int fallback = -1;
            for (std::size_t i = 0; i < m.tilesets.size(); ++i)
                if (m.tilesets[i].uid >= 0 && m.tilesets[i].uid == L.tilesetUid) fallback = int(i);
            groups.push_back(fallback);
        }
        const std::uint64_t need = cellsN * groups.size();
        if (cells + need > kMaxImportCells)
            fail("invalid_argument",
                 "The map needs " + std::to_string(cells + need) + " tile cells (layer '" + L.name + "' brings " +
                     std::to_string(need) + "), more than the " + std::to_string(kMaxImportCells) +
                     " one import writes",
                 "Import a smaller level, or split the map in the editor that made it. Nothing was written.");
        cells += need;

        std::map<int, std::vector<int>> grids;
        for (int g : groups) grids[g].assign(std::size_t(cellsN), -1);
        if (haveTiles) {
            int last = -1;
            for (std::size_t i = 0; i < L.tiles.size(); ++i) {
                const std::int32_t v = L.tiles[i];
                if (v <= 0) continue;
                const int ti = tileset_index_of(v & kTileIndexMask, last);
                if (ti < 0) continue;
                const int local = (v & kTileIndexMask) - m.tilesets[std::size_t(ti)].firstGid;
                grids[ti][i] = local | (v & kTileFlagMask);
            }
        }
        std::vector<int> logic;
        if (haveLogic) {
            logic.assign(L.intGrid.begin(), L.intGrid.end());
            bool clamped = false;
            for (int& v : logic)
                if (v < 0 || v > kMaxLogicValue) {
                    v = 0;
                    clamped = true;
                }
            if (clamped)
                rep.warn("Layer '" + L.name + "': IntGrid values outside 0 to " + std::to_string(kMaxLogicValue) +
                         " were set to 0.");
        }

        double ox = 0, oy = 0;
        layer_origin(L, true, ox, oy);
        Json groupReport = Json::object(
            {{"layer", L.name}, {"kind", L.kind == LayerKind::IntGrid ? "intGrid" : "tiles"}, {"cells", cellsN}});
        Json entityIds = Json::array();
        bool first = true;
        for (int g : groups) {
            const MapTileset* ts = g >= 0 ? &m.tilesets[std::size_t(g)] : nullptr;
            if (ts && ts->imagePath.empty()) {
                bool collection = false;
                for (const maps::MapTile& t : ts->tiles)
                    if (!t.imagePath.empty()) collection = true;
                if (collection) {
                    rep.warn("Tileset '" + ts->name + "' of layer '" + L.name +
                             "' is a collection of separate pictures, which a Tilemap cannot draw; its cells were not "
                             "imported. "
                             "Pack the pictures into one tileset image in the map editor.");
                    continue;
                }
                Json w = Json::array();
                for (const maps::MapWarning& mw : m.warnings) w.push_back(mw.to_string());
                fail("invalid_argument",
                     "Tileset '" + ts->name + "' of layer '" + L.name +
                         "' has no usable image: its path points outside the project or names no file",
                     "Copy the image into the project (for example assets/" + ts->name +
                         ".png), point the tileset at that copy in the "
                         "map editor, save and import again. Nothing was written.",
                     w);
            }
            if (ts && !fs::exists(ts->imagePath))
                rep.warn("Tileset '" + ts->name + "': the image '" + ts->imagePath +
                         "' is not in the project yet, so the layer draws nothing until it is.");
            PlanEntity p;
            p.key = lkey + (ts ? "/" + ts->name : std::string());
            p.parentKey = rootKey;
            p.parentId = rootId;
            p.layerName = L.name;
            std::string name = L.name.empty() ? "layer" : L.name;
            if (groups.size() > 1 && ts) name += " (" + ts->name + ")";
            std::string unique = name;
            for (int n = 2; !tilemapNames.insert(unique).second; ++n) unique = name + " " + std::to_string(n);
            p.name = unique;
            p.id = pick_id(p.key, rootId + "_" + slug(unique, "layer"), rootId, false);
            p.isTilemap = true;
            p.gridW = L.width;
            p.gridH = L.height;
            p.tiles = std::move(grids[g]);
            if (first) p.logic = std::exchange(logic, {});
            Json tm = Json::object();
            const double cw = L.cellWidth > 0 ? L.cellWidth : m.tileWidth,
                         ch = L.cellHeight > 0 ? L.cellHeight : m.tileHeight;
            if (ts) {
                tm["tileset"] = ts->imagePath;
                tm["tileSize"] = vec2(ts->tileWidth, ts->tileHeight);
                if (ts->columns > 0) tm["columns"] = ts->columns;
                if (ts->margin > 0) tm["margin"] = ts->margin;
                if (ts->spacing > 0) tm["spacing"] = ts->spacing;
                if (ts->tileWidth != int(cw) || ts->tileHeight != int(ch))
                    rep.warn("Layer '" + L.name + "': its cells are " + std::to_string(int(cw)) + "x" +
                             std::to_string(int(ch)) + " but tileset '" + ts->name + "' has " +
                             std::to_string(ts->tileWidth) + "x" + std::to_string(ts->tileHeight) +
                             " tiles; the Tilemap uses the tileset's size, so the tiles are drawn at that size.");
                if (ts->imageWidth > 0 && ts->imageHeight > 0 && ts->columns > 0) p.tileCount = ts->tileCount;
                const TilesetExtras& ex = tileset_extras(g);
                if (!ex.solid.empty()) tm["solidTiles"] = ex.solid;
                if (!ex.shapes.empty()) tm["tileShapes"] = ex.shapes;
                if (!ex.anims.empty()) tm["tileAnimations"] = ex.anims;
            } else {
                tm["tileSize"] = vec2(cw, ch);
            }
            if (m.orientation == Orientation::Isometric) {
                tm["projection"] = "isometric";
                tm["groundHeight"] = m.tileHeight;
                if (ts && ts->tileHeight > m.tileHeight) tm["groundOffset"] = ts->tileHeight - m.tileHeight;
            }
            tm["layer"] = -10 + tilemapOrder++;
            Color c{1, 1, 1, 1};
            if (!L.tint.empty() && !parse_color(L.tint, c))
                rep.warn("Layer '" + L.name + "': the tint '" + L.tint + "' is not a color and was ignored.");
            c.a *= std::clamp(L.opacity, 0.0f, 1.0f);
            if (c.r != 1 || c.g != 1 || c.b != 1 || c.a != 1) tm["color"] = to_json(c);
            Json comps = Json::object();
            comps["Transform"] = Json::object({{"position", vec3(ox, oy, 0)}});
            comps["Tilemap"] = tm;
            if (L.parallaxX != 1 || L.parallaxY != 1)
                comps["Parallax"] = Json::object({{"factor", vec2(L.parallaxX, L.parallaxY)}});
            p.json = Json::object({{"id", p.id}, {"name", p.name}});
            if (!L.visible) p.json["active"] = false;
            p.json["components"] = comps;
            entityIds.push_back(p.id);
            const std::size_t idx = add(std::move(p));
            if (first) tilemapOfLayer[L.name] = idx;
            first = false;
        }
        groupReport["entities"] = entityIds;
        if (groups.size() > 1) {
            std::string names;
            for (int g : groups)
                names += (names.empty() ? "" : ", ") + (g >= 0 ? m.tilesets[std::size_t(g)].name : std::string("?"));
            rep.note("Layer '" + L.name + "' uses " + std::to_string(groups.size()) + " tilesets (" + names +
                     "), so it became " + std::to_string(groups.size()) +
                     " Tilemap entities, one per tileset, drawn in the same order.");
            groupReport["tilesets"] = std::int64_t(groups.size());
        }
        layerReports.push_back(groupReport);
    }

    // ---- rules of LDtk
    static std::string value_name(const maps::MapIntGridValue& v) {
        std::string n;
        for (unsigned char c : v.name) {
            if (c <= ' ' || c == 0x7f)
                n += '_';
            else
                n += char(c);
        }
        while (!n.empty() && n[0] == '!') n.erase(0, 1);
        const bool digits = !n.empty() && std::all_of(n.begin(), n.end(), [](char c) { return c >= '0' && c <= '9'; });
        if (n.empty() || n == "*" || n == "." || digits) return std::string();
        return n;
    }

    void add_rules(const MapLayer& L) {
        if (L.ruleGroups.empty()) return;
        const std::string srcName = L.autoSource.empty() ? L.name : L.autoSource;
        const MapLayer* src = nullptr;
        for (const MapLayer& s : m.layers)
            if (s.kind == LayerKind::IntGrid && s.name == srcName) src = &s;
        auto skipAll = [&](const std::string& why) {
            for (const maps::MapAutoRuleGroup& g : L.ruleGroups)
                for (const MapAutoRule& r : g.rules)
                    rep.untranslated.add(
                        Json::object({{"layer", L.name}, {"group", g.name}, {"rule", r.uid}, {"reason", why}}));
        };
        auto srcIt = src ? tilemapOfLayer.find(src->name) : tilemapOfLayer.end();
        if (!src || srcIt == tilemapOfLayer.end()) {
            skipAll("the IntGrid layer '" + srcName + "' that the rules read was not imported");
            return;
        }
        std::string target;
        if (L.kind != LayerKind::IntGrid) {
            auto t = tilemapOfLayer.find(L.name);
            if (t == tilemapOfLayer.end()) {
                skipAll("the layer '" + L.name + "' the rules write to was not imported");
                return;
            }
            target = plan[t->second].name;
        }
        RuleSet& set = ruleSets[srcIt->second];
        std::map<int, std::string> names;
        for (const maps::MapIntGridValue& v : src->intGridValues) {
            if (v.value < 1 || v.value > kMaxLogicValue) continue;
            std::string n = value_name(v);
            if (n.empty()) continue;
            for (const auto& kv : set.values)
                if (kv.first == n && kv.second != v.value) n += "_" + std::to_string(v.value);
            names[v.value] = n;
            set.values[n] = v.value;
        }
        set.seed = src->seed;
        Json valuesJson = Json::object();
        for (const auto& kv : set.values) valuesJson[kv.first] = kv.second;
        for (const maps::MapAutoRuleGroup& g : L.ruleGroups) {
            for (const MapAutoRule& r : g.rules) {
                std::string why;
                Json out = Json::object();
                if (!g.active || !r.active)
                    why = "the " + std::string(g.active ? "rule" : "group") +
                          " is switched off in LDtk, so it did not run";
                else
                    translate_rule(r, names, out, why);
                std::string rname =
                    (target.empty() ? std::string() : L.name + ": ") + g.name + " #" + std::to_string(r.uid);
                if (why.empty()) {
                    if (set.rules.size() >= std::size_t(kMaxTileRules)) {
                        why =
                            "the Tilemap already holds " + std::to_string(kMaxTileRules) + " rules, the most it takes";
                    } else {
                        std::string unique = rname;
                        for (int n = 2; !set.names.insert(unique).second; ++n) unique = rname + " " + std::to_string(n);
                        out["name"] = unique;
                        if (!target.empty()) out["target"] = target;
                        auto checked =
                            parse_tile_rules(Json::object({{"values", valuesJson}, {"rules", Json::array({out})}}));
                        if (!checked.ok()) {
                            set.names.erase(unique);
                            why = checked.error().message;
                        } else {
                            set.rules.push_back(out);
                        }
                    }
                }
                if (!why.empty())
                    rep.untranslated.add(
                        Json::object({{"layer", L.name}, {"group", g.name}, {"rule", r.uid}, {"reason", why}}));
            }
        }
    }

    static void translate_rule(const MapAutoRule& r, const std::map<int, std::string>& names, Json& out,
                               std::string& why) {
        if (r.tileMode == "Stamp") {
            why = "it places a multi-tile stamp, and the import has only the list of tile ids, not the stamp's size";
            return;
        }
        if (r.checker != "None") {
            why = "its checker pattern (" + r.checker + ") has no equivalent";
            return;
        }
        if (r.perlinActive) {
            why = "it uses Perlin noise, which rules do not have";
            return;
        }
        if (r.tileRandomXMin != 0 || r.tileRandomXMax != 0 || r.tileRandomYMin != 0 || r.tileRandomYMax != 0) {
            why = "it moves tiles by a random offset, which rules do not have";
            return;
        }
        if (r.tileXOffset != 0 || r.tileYOffset != 0) {
            why = "it offsets the tile inside the cell, which rules do not have";
            return;
        }
        if (r.hasOutOfBoundsValue && r.outOfBoundsValue != 0) {
            why = "it treats the cells outside the layer as value " + std::to_string(r.outOfBoundsValue) +
                  " (rules read them as empty)";
            return;
        }
        if (r.size < 1 || r.size > kMaxPatternSize || r.size % 2 == 0 ||
            r.pattern.size() != std::size_t(r.size) * std::size_t(r.size)) {
            why = "its pattern is " + std::to_string(r.size) + " wide (rules take an odd size from 1 to " +
                  std::to_string(kMaxPatternSize) + ")";
            return;
        }
        if (r.tileRects.empty()) {
            why = "it has no tiles";
            return;
        }
        Json tiles = Json::array();
        for (const std::vector<int>& rect : r.tileRects) {
            if (rect.size() != 1) {
                why = "it places a multi-tile stamp, which the import cannot size";
                return;
            }
            if (rect[0] < 0) {
                why = "it names a negative tile id";
                return;
            }
            tiles.push_back(rect[0]);
        }
        const auto token = [&](int v) -> std::string {
            auto it = names.find(v);
            return it != names.end() ? it->second : std::to_string(v);
        };
        Json rows = Json::array();
        for (int y = 0; y < r.size; ++y) {
            std::string row;
            for (int x = 0; x < r.size; ++x) {
                const int v = r.pattern[std::size_t(y) * std::size_t(r.size) + std::size_t(x)];
                std::string t;
                if (v == 0)
                    t = "*";
                else if (v == maps::kAutoRuleAnything)
                    t = "!.";
                else if (v == -maps::kAutoRuleAnything)
                    t = ".";
                else if (v > 0 && v <= kMaxLogicValue)
                    t = token(v);
                else if (v < 0 && -v <= kMaxLogicValue)
                    t = "!" + token(-v);
                else {
                    why = "its pattern holds the value " + std::to_string(v) + ", outside 1 to " +
                          std::to_string(kMaxLogicValue);
                    return;
                }
                row += (x ? " " : "") + t;
            }
            rows.push_back(row);
        }
        out["pattern"] = rows;
        out["tiles"] = tiles;
        if (r.chance < 1.0) out["chance"] = r4(std::clamp(r.chance, 0.0, 1.0));
        out["seed"] = r.uid;
        if (r.flipX) out["mirrorX"] = true;
        if (r.flipY) out["mirrorY"] = true;
        if (!r.breakOnMatch) out["stop"] = false;
        if (r.xModulo != 1 || r.yModulo != 1)
            out["every"] =
                Json::array({std::clamp(r.xModulo, 1, kMaxRuleEvery), std::clamp(r.yModulo, 1, kMaxRuleEvery)});
        if (r.xOffset != 0 || r.yOffset != 0)
            out["everyOffset"] = Json::array({std::clamp(r.xOffset, -kMaxRuleEvery, kMaxRuleEvery),
                                              std::clamp(r.yOffset, -kMaxRuleEvery, kMaxRuleEvery)});
    }

    void finish_rules() {
        for (auto& [idx, set] : ruleSets) {
            if (set.rules.empty()) continue;
            Json values = Json::object();
            for (const auto& kv : set.values) values[kv.first] = kv.second;
            Json rules = Json::array();
            for (const Json& r : set.rules) rules.push_back(r);
            plan[idx].json["components"]["Tilemap"]["rules"] =
                Json::object({{"values", values}, {"seed", set.seed}, {"auto", true}, {"rules", rules}});
        }
    }

    // ---- objects
    const ObjMapping* mapping_of(const MapObject& o) const {
        for (const std::string& k : {o.type, o.name, std::string("*")}) {
            if (k.empty()) continue;
            auto it = a.mapping.find(k);
            if (it != a.mapping.end()) return &it->second;
        }
        return nullptr;
    }

    // The position (map pixels, +Y down) and turn of an object's entity.
    void object_pose(const MapObject& o, double& x, double& y, double& rotZ) const {
        rotZ = 0;
        x = o.x;
        y = o.y;
        if (m.format == "ldtk") return;
        if (m.orientation == Orientation::Isometric && m.tileHeight > 0) {
            const double tx = o.x / m.tileHeight, ty = o.y / m.tileHeight;
            x = (tx - ty) * m.tileWidth / 2.0;
            y = (tx + ty) * m.tileHeight / 2.0;
            return;
        }
        const double rad = double(o.rotation) * 3.14159265358979323846 / 180.0;
        const double cs = std::cos(rad), sn = std::sin(rad);
        double dx = 0, dy = 0;  // from the object's origin to the point the entity stands on
        switch (o.kind) {
            case MapObject::Kind::Rectangle:
            case MapObject::Kind::Ellipse:
            case MapObject::Kind::Text:
                dx = o.width / 2.0;
                dy = o.height / 2.0;
                break;
            case MapObject::Kind::Tile:
                dx = o.width / 2.0;
                dy = -o.height / 2.0;
                break;
            default: break;
        }
        x = o.x + dx * cs - dy * sn;
        y = o.y + dx * sn + dy * cs;
        rotZ = -double(o.rotation);
    }

    // `components` for "collider": true. Returns the sentence to warn with, or "".
    std::string add_collider(const MapObject& o, Json& comps) const {
        if (comps.contains("Collider2D")) return std::string();
        if (m.orientation == Orientation::Isometric)
            return "its collider was not added: colliders of isometric maps are not converted";
        double w = o.width, h = o.height, offX = 0, offY = 0;
        std::string note;
        bool circle = false;
        if (m.format == "ldtk") {
            offX = (0.5 - o.pivotX) * w;
            offY = -(0.5 - o.pivotY) * h;
        } else if (o.kind == MapObject::Kind::Polygon || o.kind == MapObject::Kind::Polyline) {
            if (o.points.empty()) return "its collider was not added: the shape has no points";
            double x0 = o.points[0].x, x1 = x0, y0 = o.points[0].y, y1 = y0;
            for (const maps::MapPoint& p : o.points) {
                x0 = std::min<double>(x0, p.x);
                x1 = std::max<double>(x1, p.x);
                y0 = std::min<double>(y0, p.y);
                y1 = std::max<double>(y1, p.y);
            }
            w = x1 - x0;
            h = y1 - y0;
            offX = (x0 + x1) / 2.0;
            offY = -(y0 + y1) / 2.0;
            note = "its collider is the bounding box of the " +
                   std::string(o.kind == MapObject::Kind::Polygon ? "polygon" : "polyline");
        } else if (o.kind == MapObject::Kind::Point) {
            return "its collider was not added: a point has no size";
        }
        if (o.kind == MapObject::Kind::Ellipse) {
            if (std::fabs(w - h) <= 0.5) {
                circle = true;
            } else {
                note = "its collider is the bounding box of the ellipse (a Collider2D circle cannot be oval)";
            }
        }
        if (!(w > 0) || !(h > 0)) return "its collider was not added: the object has no size";
        Json c = Json::object();
        if (circle) {
            c["shape"] = "circle";
            c["radius"] = r4(w / 2.0);
        } else {
            c["shape"] = "box";
            c["size"] = vec2(w, h);
        }
        if (offX != 0 || offY != 0) c["offset"] = vec2(offX, offY);
        comps["Collider2D"] = c;
        if (!comps.contains("RigidBody2D")) comps["RigidBody2D"] = Json::object({{"type", "static"}});
        return note;
    }

    const std::vector<std::string>& prefab_component_names(const std::string& prefab) {
        auto [it, isNew] = prefabComponents.try_emplace(prefab);
        if (isNew)
            if (auto pf = load_json_file(prefab); pf.ok())
                if (const Json* ent = find_key(pf.value(), "entity"))
                    if (const Json* comps = find_key(*ent, "components"); comps && comps->is_object())
                        for (auto c = comps->begin(); c != comps->end(); ++c) it->second.push_back(c.key());
        return it->second;
    }

    // Custom properties to fields of the components the mapping names (and of the prefab's own components).
    void place_properties(const MapObject& o, const std::string& entityId, const ObjMapping* om, Json& comps) {
        if (o.properties.empty() && o.text.empty()) return;
        std::vector<const TypeInfo*> candidates;
        auto addType = [&](const std::string& n) {
            const TypeInfo* t = TypeRegistry::global().find(n);
            if (t && std::find(candidates.begin(), candidates.end(), t) == candidates.end()) candidates.push_back(t);
        };
        if (om) {
            for (auto c = om->components.begin(); c != om->components.end(); ++c) addType(c.key());
            if (!om->prefab.empty())
                for (const std::string& n : prefab_component_names(om->prefab)) addType(n);
        }
        std::vector<std::string> fieldNames;
        for (const TypeInfo* t : candidates)
            for (const FieldInfo& f : t->fields)
                if (f.serialized && !f.readOnly && f.kind != FieldKind::Entity)
                    fieldNames.push_back(t->name + "." + f.name);
        auto unplaced = [&](const std::string& name, const Json& value, const std::string& why,
                            const std::string& hint) {
            ++unplacedCount;
            Json j = Json::object({{"entity", entityId}, {"property", name}, {"value", value}, {"reason", why}});
            if (!hint.empty()) j["hint"] = hint;
            rep.unplaced.add(std::move(j));
        };
        if (!o.text.empty())
            unplaced("text", o.text, "text objects have no Text component made for them",
                     "Map the object to a prefab with a Text component and set it there.");
        for (const MapProperty& p : o.properties) {
            if (p.type == maps::PropertyType::Object || p.type == maps::PropertyType::Class ||
                p.type == maps::PropertyType::Array) {
                unplaced(p.name, p.value,
                         std::string("a ") + maps::property_type_name(p.type) + " property has no field type to go to",
                         "");
                continue;
            }
            const std::string want = norm_name(p.name);
            const TypeInfo* hitType = nullptr;
            const FieldInfo* hit = nullptr;
            for (const TypeInfo* t : candidates) {
                for (const FieldInfo& f : t->fields)
                    if (f.serialized && !f.readOnly && f.kind != FieldKind::Entity && !hit &&
                        norm_name(f.name) == want) {
                        hit = &f;
                        hitType = t;
                    }
                if (hit) break;
            }
            if (!hit) {
                unplaced(p.name, p.value,
                         candidates.empty() ? "the object has no mapped component to hold it"
                                            : "no field of " + std::to_string(candidates.size()) +
                                                  " mapped component(s) is named like it",
                         candidates.empty() ? std::string("Give the object's type a mapping with \"prefab\" or "
                                                          "\"components\" whose fields are named like the property.")
                                            : did_you_mean(p.name, fieldNames));
                continue;
            }
            DefaultObject probe(*hitType);
            auto set = field_from_json(*hit, probe.get(), p.value);
            if (!set.ok()) {
                unplaced(p.name, p.value,
                         "the value does not fit " + hitType->name + "." + hit->name + ": " + set.error().message, "");
                continue;
            }
            if (!comps.contains(hitType->name) || !comps[hitType->name].is_object())
                comps[hitType->name] = Json::object();
            comps[hitType->name][hit->name] = p.value;
        }
    }

    void add_object_layer(const MapLayer& L, const std::string& rootKey) {
        if (L.objects.empty()) return;
        const std::string lkey = layer_key(L);
        PlanEntity grp;
        grp.key = lkey;
        grp.parentKey = rootKey;
        grp.parentId = rootId;
        grp.layerName = L.name;
        grp.name = L.name.empty() ? "objects" : L.name;
        grp.id = pick_id(grp.key, rootId + "_" + slug(grp.name, "objects"), rootId, false);
        double ox = 0, oy = 0;
        layer_origin(L, false, ox, oy);
        grp.json = Json::object({{"id", grp.id}, {"name", grp.name}});
        if (!L.visible) grp.json["active"] = false;
        grp.json["components"] = Json::object({{"Transform", Json::object({{"position", vec3(ox, oy, 0)}})}});
        if (L.parallaxX != 1 || L.parallaxY != 1)
            grp.json["components"]["Parallax"] = Json::object({{"factor", vec2(L.parallaxX, L.parallaxY)}});
        const std::string groupId = grp.id;
        const std::size_t groupIdx = add(std::move(grp));
        Json ids = Json::array();
        std::size_t made = 0, index = 0;
        for (const MapObject& o : L.objects) {
            ++index;
            const ObjMapping* om = mapping_of(o);
            if (om && om->skip) {
                ++skippedObjects;
                continue;
            }
            const std::string what = o.name.empty() ? (o.type.empty() ? "object" : o.type) : o.name;
            const std::string objKey =
                !o.iid.empty() ? o.iid : (o.id > 0 ? std::to_string(o.id) : "#" + std::to_string(index));
            PlanEntity p;
            p.key = "object:" + lkey + ":" + objKey;
            p.parentKey = lkey;
            p.parentId = groupId;
            p.layerName = L.name;
            p.name = o.name.empty() ? (o.type.empty() ? "object" : o.type) : o.name;
            p.id = pick_id(p.key,
                           groupId + "_" + slug(what, "object") +
                               (o.id > 0 ? "_" + std::to_string(o.id) : "_" + std::to_string(index)),
                           groupId, false);
            double x = 0, y = 0, rz = 0;
            object_pose(o, x, y, rz);
            Json comps = om ? om->components : Json::object();
            place_properties(o, p.id, om, comps);
            if (om && om->collider) {
                const std::string note = add_collider(o, comps);
                if (!note.empty()) rep.warn("Object '" + p.name + "' (" + L.name + "): " + note + ".");
            }
            if (o.kind == MapObject::Kind::Tile)
                rep.warn("Object '" + p.name + "' (" + L.name +
                         ") is a tile object: its picture was not imported; give its type a prefab in `mapping` to "
                         "draw it.");
            Json tr =
                comps.contains("Transform") && comps["Transform"].is_object() ? comps["Transform"] : Json::object();
            tr["position"] = vec3(x, -y, 0);
            if (rz != 0) tr["rotation"] = vec3(0, 0, rz);
            comps["Transform"] = tr;
            p.json = Json::object({{"id", p.id}});
            if (om && !om->prefab.empty()) {
                p.prefab = om->prefab;
                if (!o.name.empty()) p.json["name"] = o.name;
                p.json["prefab"] = om->prefab;
            } else {
                p.json["name"] = p.name;
                Json tags = Json::array();
                if (!o.type.empty()) tags.push_back(o.type);
                for (const std::string& t : o.tags)
                    if (std::find(tags.begin(), tags.end(), Json(t)) == tags.end()) tags.push_back(t);
                if (!tags.empty()) p.json["tags"] = tags;
            }
            if (!o.visible) p.json["active"] = false;
            p.json["components"] = comps;
            ids.push_back(p.id);
            add(std::move(p));
            ++made;
        }
        importedObjects += made;
        layerReports.push_back(Json::object({{"layer", L.name},
                                             {"kind", "objects"},
                                             {"objects", made},
                                             {"entities", Json::array({plan[groupIdx].id})}}));
    }

    void build(const std::string& rootName) {
        PlanEntity root;
        root.key = "root";
        root.name = rootName;
        root.id = pick_id("root", a.into.empty() ? slug(m.name, "map") : a.into, "", true);
        root.adoptable = true;
        rootId = root.id;
        root.json = Json::object({{"id", root.id}, {"name", root.name}, {"components", Json::object()}});
        add(std::move(root));
        int order = 0;
        for (const MapLayer& L : m.layers) {
            ++order;
            switch (L.kind) {
                case LayerKind::Image:
                    rep.warn("Layer '" + L.name +
                             "' is an image layer: images are not imported (add a Sprite with the picture by hand).");
                    break;
                case LayerKind::Objects: add_object_layer(L, "root"); break;
                default: add_tile_layer(L, order, "root"); break;
            }
        }
        for (const MapLayer& L : m.layers)
            if (L.kind == LayerKind::Tiles || L.kind == LayerKind::IntGrid) add_rules(L);
        finish_rules();
    }
};

// ---- hashes of what an entity holds -------------------------------------------------------------------------------------

using FieldMap = std::map<std::string, std::map<std::string, std::string>>;  // component -> field -> hash

struct EntityHashes {
    FieldMap h;
    std::map<std::string, Json> values;  // component -> its fields as the scratch World wrote them
};

std::string grid_hash(const Tilemap& tm) {
    Sha256 s;
    s.update("grid/" + std::to_string(tm.width) + "x" + std::to_string(tm.height) + "/" +
             std::to_string(tm.tiles.size()) + "/" + std::to_string(tm.logic.size()) + "/");
    if (tm.tiles.size()) s.update(tm.tiles.cdata(), tm.tiles.size() * sizeof(std::int32_t));
    if (tm.logic.size()) s.update(tm.logic.cdata(), tm.logic.size() * sizeof(std::int32_t));
    return s.finish_hex().substr(0, 16);
}

Json component_value(const World& w, Entity e, const TypeInfo& t) {
    // A Tilemap's arrays are not written out: its grid is hashed from the arrays themselves.
    Json j = component_to_json(w, e, t, true, false, t.name == "Tilemap" ? 0 : SIZE_MAX);
    if (t.name == "Tilemap")
        for (const char* k : {"tiles", "logic", "width", "height"}) j.erase(k);
    return j;
}

Json entity_value(const World& w, Entity e) {
    const EntityInfo& info = w.info(e);
    return Json::object({{"name", info.name}, {"tags", info.tags}, {"active", info.active}});
}

EntityHashes plan_hashes(const World& w, Entity e) {
    EntityHashes r;
    Json ent = entity_value(w, e);
    for (auto it = ent.begin(); it != ent.end(); ++it) r.h[kEntityPseudo][it.key()] = hash_json(it.value());
    r.values[kEntityPseudo] = std::move(ent);
    for (const TypeInfo* t : w.components_of(e)) {
        if (t->name == "EntityInfo") continue;
        Json j = component_value(w, e, *t);
        for (auto it = j.begin(); it != j.end(); ++it) r.h[t->name][it.key()] = hash_json(it.value());
        if (t->name == "Tilemap")
            if (const Tilemap* tm = w.get<Tilemap>(e)) r.h[t->name]["grid"] = grid_hash(*tm);
        r.values[t->name] = std::move(j);
    }
    return r;
}

// The hashes `shape` names, as the entity holds them NOW ("" for what is not there).
FieldMap current_hashes(const World& w, Entity e, const FieldMap& shape) {
    FieldMap out;
    for (const auto& [comp, fields] : shape) {
        Json j;
        bool present = false;
        const Tilemap* tm = nullptr;
        if (comp == kEntityPseudo) {
            j = entity_value(w, e);
            present = true;
        } else if (const TypeInfo* t = TypeRegistry::global().find(comp); t && w.get(e, *t)) {
            j = component_value(w, e, *t);
            present = true;
            if (comp == "Tilemap") tm = w.get<Tilemap>(e);
        }
        for (const auto& kv : fields) {
            const std::string& field = kv.first;
            if (!present)
                out[comp][field] = std::string();
            else if (comp == "Tilemap" && field == "grid")
                out[comp][field] = tm ? grid_hash(*tm) : std::string();
            else if (const Json* v = find_key(j, field.c_str()))
                out[comp][field] = hash_json(*v);
            else
                out[comp][field] = std::string();
        }
    }
    return out;
}

// ---- building the entities --------------------------------------------------------------------------------------------

void apply_grid(World& w, Entity e, const PlanEntity& p) {
    Tilemap* tm = w.get<Tilemap>(e);
    if (!tm) return;
    set_tilemap_grid(*tm, p.gridW, p.gridH, p.tiles);
    tm->logic.assign(p.logic.data(), p.logic.size());
}

Entity make_entity(World& w, const PlanEntity& p, Entity parent, Report& rep) {
    LoadReport report;
    Entity e = entity_from_json(w, p.json, parent, report, "scene.import_map");
    if (report.error_count() > 0 || e.is_null()) {
        std::string detail;
        std::size_t shown = 0;
        for (const LoadMessage& m : report.messages)
            if (m.severity == LoadMessage::Severity::Error && ++shown <= 4) detail += "\n  " + m.to_string();
        fail("invalid_argument", "The entity '" + p.id + "' (" + p.key + ") could not be built:" + detail,
             "Check the `mapping` entry for it (components, fields, prefab). Nothing was written.");
    }
    for (const LoadMessage& m : report.messages)
        if (m.severity == LoadMessage::Severity::Warning) rep.warn(m.to_string());
    if (p.isTilemap) apply_grid(w, e, p);
    return e;
}

void run_checks(World& w2, const std::vector<PlanEntity>& plan, const std::vector<Entity>& ents, Report& rep) {
    for (std::size_t i = 0; i < plan.size(); ++i) {
        if (!plan[i].isTilemap) continue;
        Tilemap* tm = w2.get<Tilemap>(ents[i]);
        if (!tm) continue;
        auto add = [&](const TilemapIssue& is) {
            Json j = Json::object({{"entity", plan[i].id},
                                   {"severity", is.error ? "error" : "warning"},
                                   {"pointer", "/components/Tilemap" + is.pointer},
                                   {"message", is.message}});
            if (!is.hint.empty()) j["hint"] = is.hint;
            rep.issues.add(std::move(j));
        };
        for (const TilemapIssue& is : check_tilemap(*tm)) add(is);
        if (tm->rules.is_object() && !tm->rules.empty()) {
            auto parsed = parse_tile_rules(tm->rules);
            if (!parsed.ok()) {
                rep.issues.add(
                    Json::object({{"entity", plan[i].id}, {"severity", "error"}, {"message", parsed.error().message}}));
                continue;
            }
            std::vector<TileRuleTarget> targets;
            targets.push_back({"", tm, plan[i].tileCount});
            for (std::size_t j = 0; j < plan.size(); ++j) {
                if (j == i || !plan[j].isTilemap) continue;
                if (Tilemap* other = w2.get<Tilemap>(ents[j]))
                    targets.push_back({plan[j].name, other, plan[j].tileCount});
            }
            for (const TilemapIssue& is : check_tile_rules(*tm, parsed.value(), targets)) add(is);
        }
    }
}

// ---- the lock ----------------------------------------------------------------------------------------------------------

Json read_lock(const std::string& path) {
    Json empty = Json::object({{"format", kLockFormat}, {"maps", Json::object()}});
    if (!fs::exists(path)) return empty;
    auto r = load_json_file(path);
    if (!r.ok())
        fail("invalid_argument", "The import record '" + path + "' cannot be read: " + r.error().message,
             "It is written by scene.import_map. Fix the JSON, or delete the file: the next import then finds no "
             "record, keeps "
             "every difference it meets and tells you. Nothing was written.");
    const Json& lock = r.value();
    const Json* fmt = find_key(lock, "format");
    const Json* maps = find_key(lock, "maps");
    if (!fmt || !fmt->is_string() || fmt->get<std::string>() != kLockFormat || !maps || !maps->is_object())
        fail("invalid_argument",
             "'" + path + "' is not an import record of this version (expected \"format\": \"" +
                 std::string(kLockFormat) + "\" and a \"maps\" object)",
             "Delete the file to start without a record. Nothing was written.");
    return lock;
}

// Does one `force` entry name this entity? A layer name names the layer's Tilemap and the group of an object layer, not every
// object in it (an object is forced by its id, its key or its name, or with "*"): forcing a tile layer must never overwrite the
// objects of an object layer that happens to share its name.
bool force_names(const std::string& f, const PlanEntity& p) {
    if (f == "*" || f == p.id || f == p.name || f == p.key) return true;
    return !p.layerName.empty() && f == p.layerName && !starts_with(p.key, "object:");
}

// The `force` entry that names `p` and nothing else: an object by its id (its layer's name does not name it), the rest by their
// layer's name.
std::string force_hint_name(const PlanEntity& p) {
    return (p.layerName.empty() || starts_with(p.key, "object:")) ? p.id : p.layerName;
}

bool forced(const Args& a, const PlanEntity& p) {
    for (const std::string& f : a.force)
        if (force_names(f, p)) return true;
    return false;
}

// Paths compare like the file system does: Windows ignores case ("Maps/Level1.tmj" is "maps/level1.tmj").
bool same_path(const std::string& a, const std::string& b) {
#ifdef _WIN32
    return to_lower(a) == to_lower(b);
#else
    return a == b;
#endif
}

std::string describe_field(const std::string& comp, const std::string& field) {
    return comp == kEntityPseudo ? field : comp + "." + field;
}

// ---- the whole import --------------------------------------------------------------------------------------------------

Json import_map(Engine::Impl& /*I*/, const Json& a) {
    const Args args = parse_args(a);
    Report rep;

    // 1. The map.
    maps::MapReadOptions ro;
    ro.rootDir = args.rootDir.empty() ? "." : args.rootDir;
    if (!args.level.empty()) ro.levels = {args.level};
    auto read = maps::read_map_file(args.file, ro);
    if ((!read.ok() || read.value().empty()) && !args.level.empty()) {
        ro.levels.clear();
        read = maps::read_map_file(args.file, ro);
    }
    if (!read.ok())
        fail("invalid_argument", "Cannot read the map '" + args.file + "': " + read.error().message, read.error().hint);
    std::vector<maps::MapModel>& models = read.value();
    if (models.empty())
        fail("invalid_argument", "'" + args.file + "' holds no level", "An LDtk project needs at least one level.");
    const maps::MapModel* chosen = nullptr;
    if (!args.level.empty()) {
        for (const maps::MapModel& m : models)
            if (m.name == args.level || m.levelIid == args.level) chosen = &m;
        if (!chosen && models.size() == 1 && models[0].format != "ldtk") {
            rep.warn("'level' is only for LDtk projects; '" + args.file + "' is one map, so it was ignored.");
            chosen = &models[0];
        }
        if (!chosen) {
            std::vector<std::string> names;
            for (const maps::MapModel& m : models) names.push_back(m.name);
            fail("not_found",
                 "'" + args.file + "' has no level '" + args.level + "'. " + did_you_mean(args.level, names),
                 "Pass the level's name (identifier) as \"level\".");
        }
    } else if (models.size() == 1) {
        chosen = &models[0];
    } else {
        std::string list;
        for (std::size_t i = 0; i < models.size() && i < 20; ++i) list += (i ? ", " : "") + models[i].name;
        fail("invalid_argument",
             "'" + args.file + "' has " + std::to_string(models.size()) + " levels (" + list +
                 (models.size() > 20 ? ", ..." : "") + ") and none was chosen",
             "Pass \"level\": \"<name>\" to import one of them (run again with another level and `into` for the "
             "others).");
    }
    const maps::MapModel& model = *chosen;
    if (model.orientation == Orientation::Staggered || model.orientation == Orientation::Hexagonal)
        fail("unsupported",
             "'" + args.file + "' is a " + maps::orientation_name(model.orientation) +
                 " map, and the engine draws only orthogonal and isometric Tilemaps",
             "In Tiled, re-save it as orthogonal or isometric (Map > Map Properties > Orientation) and import again. "
             "Nothing was written.");
    for (const maps::MapWarning& w : model.warnings) rep.warn(w.to_string());

    // 2. The scene file and the record of the earlier import.
    World scene;
    bool newScene = false;
    if (fs::exists(args.scene)) {
        LoadReport report = load_scene_file(scene, args.scene);
        if (report.error_count() > 0) {
            std::string detail;
            std::size_t shown = 0;
            for (const LoadMessage& m : report.messages)
                if (m.severity == LoadMessage::Severity::Error && ++shown <= 5) detail += "\n  " + m.to_string();
            fail("invalid_argument",
                 "Cannot edit '" + args.scene + "': it has " + std::to_string(report.error_count()) +
                     " load error(s), and writing it back would drop what failed to load:" + detail,
                 "Fix the file first (project.validate lists every problem). Nothing was written.");
        }
        for (const LoadMessage& m : report.messages) rep.warn(m.to_string());
    } else {
        newScene = true;
    }
    Json lock = read_lock(args.lockPath);
    const std::string wantedRoot = args.into.empty() ? std::string() : args.into;
    // The record of this map: found by the root's id, which `into` or the map's name decides.
    std::string rootCandidate = args.into.empty() ? slug(model.name, "map") : args.into;
    const Json* lockMap = nullptr;
    if (const Json* maps = find_key(lock, "maps"))
        if (const Json* mm = find_key(*maps, rootCandidate.c_str())) lockMap = mm;
    if (lockMap && newScene) {
        // A record without its scene (the scene file was deleted or never saved): every entity in it would count as deleted in
        // the engine and the new scene would come out empty. The record is of no use, so it is ignored and replaced.
        rep.warn("'" + args.lockPath + "' remembers an earlier import of this map, but '" + args.scene +
                 "' does not exist, so that record was ignored and is replaced by this import.");
        lockMap = nullptr;
    }
    std::map<std::string, std::string> lockIds;
    const Json* lockEntities = lockMap ? find_key(*lockMap, "entities") : nullptr;
    if (lockMap) {
        const std::string oldFile = string_of(*lockMap, "file"), oldLevel = string_of(*lockMap, "level");
        if (!same_path(oldFile, args.file) || oldLevel != (model.format == "ldtk" ? model.name : std::string()))
            fail(
                "invalid_argument",
                "The entity '" + rootCandidate + "' of '" + args.scene + "' was imported from '" + oldFile + "'" +
                    (oldLevel.empty() ? std::string() : " (level '" + oldLevel + "')") + ", not from '" + args.file +
                    "'" + (model.format == "ldtk" ? " (level '" + model.name + "')" : std::string()),
                "Pass \"into\": \"<another name>\" to import this map beside it, or import the file it came from (if "
                "the map file was only moved or renamed, edit the \"file\" field of '" +
                    (ends_with(args.scene, ".scene.json") ? args.scene.substr(0, args.scene.size() - 11) : args.scene) +
                    ".import.json'). Nothing was written.");
        if (lockEntities && lockEntities->is_object())
            for (auto it = lockEntities->begin(); it != lockEntities->end(); ++it) {
                const std::string id = string_of(it.value(), "id");
                if (!id.empty()) lockIds[it.key()] = id;
            }
    }

    // 3. The plan, built in a scratch World.
    Builder b(model, args, rep, scene, lockIds);
    b.build(args.into.empty() ? model.name : args.into);
    std::vector<PlanEntity>& plan = b.plan;
    std::map<std::string, std::size_t> indexOfKey;
    for (std::size_t i = 0; i < plan.size(); ++i) indexOfKey[plan[i].key] = i;

    World w2;
    std::vector<Entity> ents2(plan.size());
    std::vector<EntityHashes> newHashes(plan.size());
    for (std::size_t i = 0; i < plan.size(); ++i) {
        Entity parent = plan[i].parentKey.empty() ? kNullEntity : ents2[indexOfKey[plan[i].parentKey]];
        ents2[i] = make_entity(w2, plan[i], parent, rep);
        newHashes[i] = plan_hashes(w2, ents2[i]);
    }
    run_checks(w2, plan, ents2, rep);

    // A `force` entry that names nothing is a typo: say so, with the names it could have been.
    for (const std::string& f : args.force) {
        if (f == "*") continue;
        bool matched = false;
        for (const PlanEntity& p : plan)
            if (force_names(f, p)) matched = true;
        if (matched) continue;
        std::vector<std::string> names;
        for (const PlanEntity& p : plan) {
            names.push_back(p.id);
            if (!p.layerName.empty() && std::find(names.begin(), names.end(), p.layerName) == names.end())
                names.push_back(p.layerName);
        }
        rep.warn("'force' entry '" + f + "' matches no layer name or entity id of this map, so it did nothing. " +
                 did_you_mean(f, names));
    }

    // 4. Merge the plan into the scene.
    std::size_t created = 0, updated = 0, unchanged = 0, keptEntities = 0, recreated = 0;
    Json newEntities = Json::object();
    std::set<std::string> planKeys;
    auto lockEntry = [&](const std::string& key) -> const Json* {
        return lockEntities ? find_key(*lockEntities, key.c_str()) : nullptr;
    };
    for (std::size_t i = 0; i < plan.size(); ++i) {
        const PlanEntity& p = plan[i];
        planKeys.insert(p.key);
        const Json* L = lockEntry(p.key);
        const bool force = forced(args, p);
        Entity parentE = p.parentKey.empty() ? kNullEntity : scene.find_by_id(plan[indexOfKey[p.parentKey]].id);
        Entity e = scene.find_by_id(p.id);
        auto listEntity = [&](const char* action) {
            rep.entities.add(Json::object({{"id", p.id}, {"key", p.key}, {"name", p.name}, {"action", action}}));
        };
        if (!p.parentKey.empty() && parentE.is_null()) {
            if (L) newEntities[p.key] = *L;
            rep.deleted.add(
                Json::object({{"id", p.id},
                              {"key", p.key},
                              {"reason", "its parent '" + plan[indexOfKey[p.parentKey]].id +
                                             "' is not in the scene (deleted in the engine); not created again"}}));
            listEntity("skipped");
            continue;
        }
        // An entity made by an earlier import that now needs another prefab cannot be patched into it.
        bool prefabChanged = false;
        if (L && !e.is_null()) {
            const std::string oldPrefab = string_of(*L, "prefab");
            prefabChanged = oldPrefab != p.prefab;
        }
        if (e.is_null() && L && !force) {
            newEntities[p.key] = *L;
            rep.deleted.add(
                Json::object({{"id", p.id},
                              {"key", p.key},
                              {"reason", "the entity was deleted in the engine since the import, so it stays deleted"},
                              {"hint", "Pass \"force\": [\"" + force_hint_name(p) + "\"] to create it again."}}));
            listEntity("deletedInEngine");
            continue;
        }
        if (!e.is_null() && prefabChanged) {
            if (!force) {
                newEntities[p.key] = *L;
                ++keptEntities;
                rep.kept.add(Json::object(
                    {{"entity", p.id},
                     {"key", p.key},
                     {"reason", "the mapping now uses prefab '" + p.prefab + "' but the entity was imported from '" +
                                    string_of(*L, "prefab") + "'"},
                     {"hint",
                      "Delete the entity and import again, or pass \"force\": [\"" + p.id + "\"] to replace it."}}));
                listEntity("kept");
                continue;
            }
            {
                // Replacing the entity deletes what hangs under it: the children the import made are made again below, the ones
                // added in the engine are lost, so say which.
                std::set<std::string> importedIds;
                for (const auto& kv : lockIds) importedIds.insert(kv.second);
                std::vector<std::string> lost;
                std::vector<Entity> stack = scene.children(e);
                while (!stack.empty() && lost.size() < 10) {
                    const Entity c = stack.back();
                    stack.pop_back();
                    if (!importedIds.count(scene.id_of(c))) lost.push_back(scene.id_of(c));
                    for (Entity g : scene.children(c)) stack.push_back(g);
                }
                if (!lost.empty()) {
                    std::string names;
                    for (std::size_t k = 0; k < lost.size(); ++k) names += (k ? ", '" : "'") + lost[k] + "'";
                    rep.note("'" + p.id +
                             "' was replaced because its prefab changed ('force'), and the children added in the "
                             "engine were deleted with it: " +
                             names + (lost.size() >= 10 ? ", ..." : "") + ". Add them again under the new entity.");
                }
            }
            scene.destroy_immediate(e);
            e = kNullEntity;
            ++recreated;
        }
        Json entry = Json::object({{"id", p.id}});
        if (!p.prefab.empty()) entry["prefab"] = p.prefab;
        if (e.is_null()) {
            const Entity made = make_entity(scene, p, parentE, rep);
            (void)made;
            Json fields = Json::object();
            for (const auto& [comp, fs_] : newHashes[i].h)
                for (const auto& [f, h] : fs_) fields[comp][f] = h;
            entry["fields"] = fields;
            newEntities[p.key] = entry;
            ++created;
            listEntity(L ? "recreated" : "created");
            continue;
        }
        if (p.adoptable && !L) {
            entry["adopted"] = true;
            entry["fields"] = Json::object();
            newEntities[p.key] = entry;
            ++unchanged;
            listEntity("adopted");
            rep.note("The scene already had an entity '" + p.id +
                     "'; it is used as the root of the map and left as it is.");
            continue;
        }
        if (L && L->contains("adopted")) {
            entry["adopted"] = true;
            entry["fields"] = Json::object();
            newEntities[p.key] = entry;
            ++unchanged;
            listEntity("unchanged");
            continue;
        }
        // Field by field.
        const FieldMap cur = current_hashes(scene, e, newHashes[i].h);
        FieldMap oldHashes;
        if (L)
            if (const Json* f = find_key(*L, "fields"); f && f->is_object())
                for (auto c = f->begin(); c != f->end(); ++c)
                    if (c.value().is_object())
                        for (auto fi = c.value().begin(); fi != c.value().end(); ++fi)
                            if (fi.value().is_string()) oldHashes[c.key()][fi.key()] = fi.value().get<std::string>();
        std::map<std::string, std::vector<std::string>> toApply;
        FieldMap record;
        bool anyKept = false;
        for (const auto& [comp, fields] : newHashes[i].h) {
            for (const auto& [field, newH] : fields) {
                const std::string& curH = cur.at(comp).at(field);
                const auto oc = oldHashes.find(comp);
                const std::string* oldH = nullptr;
                if (oc != oldHashes.end())
                    if (auto of = oc->second.find(field); of != oc->second.end()) oldH = &of->second;
                // A component the plan brings and the entity does not have, that the import never wrote (a layer got parallax, the
                // mapping now asks for a collider): it is new, not a change in the engine, so it arrives.
                bool newComponent = false;
                if (L && oc == oldHashes.end() && comp != kEntityPseudo)
                    if (const TypeInfo* ct = TypeRegistry::global().find(comp))
                        newComponent = scene.get(e, *ct) == nullptr;
                if (curH == newH) {
                    record[comp][field] = newH;
                } else if (force || newComponent || (oldH && curH == *oldH)) {
                    toApply[comp].push_back(field);
                    record[comp][field] = newH;
                } else {
                    anyKept = true;
                    if (oldH) record[comp][field] = *oldH;
                    const bool grid = field == "grid";
                    std::string reason =
                        oldH ? "changed in the engine since the import"
                        : (L && oc == oldHashes.end())
                            ? "the component was added in the engine after the import (the import never wrote it)"
                        : L ? "the import record has no hash for this field (the import did not write it before), and "
                              "the value in the scene differs from the map's"
                            : "the entity already existed and has no import record";
                    Json item = Json::object(
                        {{"entity", p.id}, {"key", p.key}, {"field", describe_field(comp, field)}, {"reason", reason}});
                    if (grid)
                        item["hint"] =
                            "The whole tile grid is one field: the map's version was not applied. Pass \"force\": [\"" +
                            (p.layerName.empty() ? p.id : p.layerName) +
                            "\"] to replace the engine's version with the map's.";
                    else
                        item["hint"] = "Pass \"force\": [\"" + p.id + "\"] to overwrite it with the map's value.";
                    rep.kept.add(std::move(item));
                }
            }
        }
        for (const auto& [comp, fields] : toApply) {
            if (comp == kEntityPseudo) {
                for (const std::string& f : fields) {
                    const Json& v = newHashes[i].values[kEntityPseudo][f];
                    if (f == "name") scene.info(e).name = v.get<std::string>();
                    if (f == "tags") scene.info(e).tags = v.get<std::vector<std::string>>();
                    if (f == "active") scene.set_active(e, v.get<bool>());
                }
                continue;
            }
            const TypeInfo* t = TypeRegistry::global().find(comp);
            if (!t) continue;
            Json patch = Json::object();
            bool grid = false;
            for (const std::string& f : fields) {
                if (comp == "Tilemap" && f == "grid")
                    grid = true;
                else
                    patch[f] = newHashes[i].values[comp][f];
            }
            if (auto r = patch_component(scene, e, *t, patch); !r.ok())
                fail("failed", "Updating " + comp + " of '" + p.id + "' failed: " + r.error().message,
                     r.error().hint + " Nothing was written.");
            if (grid) apply_grid(scene, e, p);
        }
        // A component the import wrote earlier and the map no longer brings (a layer's parallax went back to 1, the mapping lost
        // its collider): removed when it is still as the import wrote it (or forced), else it is yours and stays.
        bool componentRemoved = false;
        for (const auto& [comp, oldFields] : oldHashes) {
            if (comp == kEntityPseudo || comp == "Transform" || comp == "EntityInfo" || newHashes[i].h.count(comp))
                continue;
            const TypeInfo* ct = TypeRegistry::global().find(comp);
            if (!ct || !scene.get(e, *ct)) continue;
            FieldMap shape;
            for (const auto& kv : oldFields) shape[comp][kv.first] = std::string();
            const FieldMap now = current_hashes(scene, e, shape);
            std::string changedField;
            for (const auto& [f, h] : oldFields)
                if (now.at(comp).at(f) != h) {
                    changedField = f;
                    break;
                }
            if (force || changedField.empty()) {
                scene.remove(e, *ct);
                componentRemoved = true;
                rep.removed.add(Json::object(
                    {{"id", p.id},
                     {"key", p.key},
                     {"component", comp},
                     {"reason", "the map no longer brings this component" +
                                    std::string(force && !changedField.empty()
                                                    ? " (it was changed in the engine, and `force` removes it)"
                                                    : " and it was not changed since the import")}}));
            } else {
                anyKept = true;
                for (const auto& [f, h] : oldFields)
                    record[comp][f] = h;  // the record keeps it, so `force` can remove it later
                rep.kept.add(
                    Json::object({{"entity", p.id},
                                  {"key", p.key},
                                  {"field", describe_field(comp, changedField)},
                                  {"reason", "the map no longer brings the component " + comp + ", but " +
                                                 changedField + " was changed in the engine since the import"},
                                  {"hint", "It is yours now: the import no longer touches it. Pass \"force\": [\"" +
                                               p.id + "\"] to remove it."}}));
            }
        }
        Json fields = Json::object();
        for (const auto& [comp, fs_] : record)
            for (const auto& [f, h] : fs_) fields[comp][f] = h;
        entry["fields"] = fields;
        newEntities[p.key] = entry;
        if (anyKept) ++keptEntities;
        if (!toApply.empty() || componentRemoved) {
            ++updated;
            listEntity("updated");
        } else {
            ++unchanged;
            listEntity(anyKept ? "kept" : "unchanged");
        }
    }

    // Entities the earlier import made that the map no longer has (children before parents).
    std::size_t removed = 0, dropped = 0;
    if (lockEntities && lockEntities->is_object()) {
        std::vector<std::string> keys;
        for (auto it = lockEntities->begin(); it != lockEntities->end(); ++it) keys.push_back(it.key());
        std::reverse(keys.begin(), keys.end());
        for (const std::string& key : keys) {
            if (planKeys.count(key)) continue;
            const Json& L = *find_key(*lockEntities, key.c_str());
            const std::string id = string_of(L, "id");
            const Entity e = id.empty() ? kNullEntity : scene.find_by_id(id);
            if (e.is_null() || L.contains("adopted")) {
                ++dropped;
                continue;
            }
            FieldMap shape;
            if (const Json* f = find_key(L, "fields"); f && f->is_object())
                for (auto c = f->begin(); c != f->end(); ++c)
                    if (c.value().is_object())
                        for (auto fi = c.value().begin(); fi != c.value().end(); ++fi)
                            shape[c.key()][fi.key()] = std::string();
            const FieldMap cur = current_hashes(scene, e, shape);
            bool same = true;
            std::string what;
            if (const Json* f = find_key(L, "fields"); f && f->is_object())
                for (auto c = f->begin(); c != f->end() && same; ++c)
                    if (c.value().is_object())
                        for (auto fi = c.value().begin(); fi != c.value().end(); ++fi)
                            if (!fi.value().is_string() ||
                                cur.at(c.key()).at(fi.key()) != fi.value().get<std::string>()) {
                                same = false;
                                what = describe_field(c.key(), fi.key());
                                break;
                            }
            const bool hasChildren = !scene.children(e).empty();
            if (same && !hasChildren) {
                scene.destroy_immediate(e);
                ++removed;
                rep.removed.add(
                    Json::object({{"id", id},
                                  {"key", key},
                                  {"reason", "it is no longer in the map and was not changed since the import"}}));
            } else {
                ++dropped;
                rep.kept.add(Json::object(
                    {{"entity", id},
                     {"key", key},
                     {"reason", same ? "it is no longer in the map, but it has children that were added in the engine"
                                     : "it is no longer in the map, but " + what + " was changed in the engine"},
                     {"hint", "It is yours now: the import no longer touches it. Delete it by hand when you do not "
                              "need it."}}));
            }
        }
    }

    // 5. Write the scene and the record.
    Json out = Json::object();
    const std::string rootId = plan.empty() ? std::string() : plan[0].id;
    Json newMap = Json::object({{"file", args.file},
                                {"level", model.format == "ldtk" ? model.name : std::string()},
                                {"entities", newEntities}});
    Json newLock = lock;
    newLock["maps"][rootId] = newMap;
    if (!ends_with(args.scene, ".scene.json"))
        rep.warn(
            "'" + args.scene +
            "' does not end in .scene.json, so project.info, validate and the editor will not list it as a scene.");
    if (newScene)
        rep.note("'" + args.scene +
                 "' did not exist, so it starts as an empty scene (default settings, no camera, no scripts); pass an "
                 "existing scene as `scene` to import into it.");
    if (!args.dryRun) {
        SaveSceneOptions so;
        so.prefabs = PrefabSave::Keep;
        Json sceneJson = save_scene(scene, so);
        if (auto r = save_scene_json_file(args.scene, sceneJson); !r.ok())
            fail("failed", "The map was imported but writing '" + args.scene + "' failed: " + r.error().message,
                 r.error().hint);
        const std::string text = dump_json(newLock);
        if (auto r = fs::write_bytes(args.lockPath, text.data(), text.size()); !r.ok())
            fail("failed",
                 "The scene '" + args.scene + "' was written, but its import record '" + args.lockPath +
                     "' could not be: " + r.error().message,
                 "Free the file and import again: without the record the next import keeps every field that differs "
                 "from the map and lists it.");
        out["saved"] = args.scene;
    }
    out["dryRun"] = args.dryRun;
    out["file"] = args.file;
    out["scene"] = args.scene;
    out["lock"] = args.lockPath;
    out["root"] = rootId;
    out["map"] = Json::object({{"format", model.format},
                               {"name", model.name},
                               {"orientation", maps::orientation_name(model.orientation)},
                               {"width", model.width},
                               {"height", model.height},
                               {"tileWidth", model.tileWidth},
                               {"tileHeight", model.tileHeight}});
    std::size_t layersWritten = 0;
    for (const PlanEntity& p : plan) layersWritten += p.isTilemap ? 1 : 0;
    out["counts"] = Json::object({{"entities", plan.size()},
                                  {"tilemaps", layersWritten},
                                  {"objects", b.importedObjects},
                                  {"created", created},
                                  {"updated", updated},
                                  {"unchanged", unchanged},
                                  {"kept", rep.kept.total},
                                  {"keptEntities", keptEntities},
                                  {"removed", removed},
                                  {"recreated", recreated},
                                  {"deletedInEngine", rep.deleted.total},
                                  {"skippedObjects", b.skippedObjects},
                                  {"unplacedProperties", b.unplacedCount},
                                  {"untranslatedRules", rep.untranslated.total},
                                  {"tileCells", b.cells}});
    out["layers"] = b.layerReports;
    out["entities"] = rep.entities.items;
    if (rep.entities.total > rep.entities.items.size()) out["entitiesShown"] = rep.entities.items.size();
    auto putList = [&](const char* name, const Listed& l) {
        out[name] = l.items;
        if (l.total > l.items.size()) out[std::string(name) + "Total"] = l.total;
    };
    putList("kept", rep.kept);
    putList("removed", rep.removed);
    putList("deletedInEngine", rep.deleted);
    putList("untranslatedRules", rep.untranslated);
    putList("checkIssues", rep.issues);
    putList("unplacedProperties", rep.unplaced);
    out["warnings"] = rep.warnings;
    if (rep.moreWarnings) out["warningsNotShown"] = rep.moreWarnings;
    if (!rep.notes.empty()) out["notes"] = rep.notes;
    (void)wantedRoot;
    (void)dropped;
    return out;
}

}  // namespace

void register_map_import_commands(Engine& /*engine*/, Engine::Impl& I) {
    I.commands.add(
        {"scene.import_map",
         "Import a Tiled (.tmx, .tmj) or LDtk (.ldtk) map into a scene file: Tilemap entities per layer, the objects "
         "as entities "
         "or prefab instances, collision and animation from the tilesets, LDtk auto-layer rules as Tilemap rules; "
         "importing an "
         "edited map again keeps what was changed in the engine.",
         "Reads `file` and writes the scene file `scene` (created when missing; the running world is not touched, so "
         "it is safe from "
         "a one-shot `factoria call`): a parent entity, one Tilemap child per tile, IntGrid or auto layer and tileset, "
         "one group "
         "entity per object layer and one entity per object. Staggered and hexagonal maps are refused. Re-importing "
         "keeps what "
         "changed in the engine (`<scene>.import.json`, `kept`, `force`); `dryRun` writes nothing. "
         "Details: docs/assets/ASSETS_IMPORT_MAPS.md, \"What becomes what\". " FA_COMMAND_DETAILS
         "Tilemaps get the tileset image (it must be inside the project), tileSize, columns, margin, spacing, the "
         "tiles with "
         "their flips, the tileset's animations (tileAnimations) and collision (whole-cell rectangles go to "
         "solidTiles, other "
         "shapes to tileShapes), opacity and tint as color, the layer offset as the entity's position, parallax as a "
         "Parallax "
         "component; Tilemap.layer counts up from -10, and a layer that uses several tilesets becomes one Tilemap per "
         "tileset. "
         "An LDtk IntGrid becomes the `logic` layer with `rules.values` from the value names, and the auto-layer rules "
         "become "
         "`rules` (pattern, tiles, chance, flips, stop, every, everyOffset); LDtk's own computed tiles are kept in "
         "`tiles`. A "
         "rule that cannot be translated is listed in `untranslatedRules` with the reason; the rules are then checked "
         "(check_tile_rules) and the issues returned in `checkIssues`. "
         "`mapping` says what each object becomes: {\"<type, name or *>\": {\"prefab\"?: \"prefabs/x.prefab.json\", "
         "\"components\"?: {\"Component\": {fields}}, \"collider\"?: true, \"skip\"?: true}}. The key is tried against "
         "the "
         "object's type (Tiled class, LDtk entity), then its name, then \"*\". With a prefab the object is written as "
         "a prefab "
         "reference (\"components\" are the overrides); without a mapping an object is a plain entity with a "
         "Transform, the "
         "type as a tag and no collider. \"collider\": true adds a static RigidBody2D and a Collider2D from the "
         "object's "
         "shape (rectangle: box, circle-shaped ellipse: circle, anything else: its bounding box, with a warning). "
         "Custom "
         "properties go to fields of the mapped components (and of the prefab's components) whose name matches, "
         "ignoring case, "
         "spaces and underscores; the others are listed in `unplacedProperties` with a did-you-mean (there is no "
         "generic "
         "key/value component). Object positions: Tiled's y axis points down, the engine's up, so y is negated; the "
         "entity stands at the "
         "centre of a rectangle or ellipse. An LDtk project with several levels needs `level`. RE-IMPORT: "
         "`<scene>.import.json` "
         "next to the scene remembers, per imported entity and field, a hash of what the import wrote. Importing again "
         "updates a "
         "field that is still as the import wrote it, keeps a field changed in the engine and lists it in `kept` (a "
         "tile grid is "
         "one field: a hand-painted layer is kept whole, with the hint to pass `force`), leaves an entity deleted in "
         "the engine "
         "deleted (`deletedInEngine`), never touches entities added in the engine, and removes an entity that left the "
         "map only if "
         "nothing changed on it (`removed`, else `kept`). `force` is a list of layer names, entity ids or \"*\": what "
         "it matches is "
         "overwritten with the map's version (and recreated when deleted). `dryRun` does everything but write, so its "
         "`kept`, "
         "`removed` and `entities` are exactly what the real call would report. Returns {saved?, dryRun, file, scene, "
         "lock, root, map, counts, layers, "
         "entities:[{id,key,name,action}], kept, removed, deletedInEngine, untranslatedRules, checkIssues, "
         "unplacedProperties, "
         "warnings (each with the map file and place), notes?}; a list longer than its cap has a `<name>Total`. "
         "Limits: 4 Mi tile "
         "cells per import, 200 listed items per list. Example: scene.import_map "
         "{\"file\":\"maps/level1.tmj\",\"scene\":\"scenes/level1.scene.json\","
         "\"mapping\":{\"Coin\":{\"prefab\":\"prefabs/"
         "coin.prefab.json\"},\"Wall\":{\"components\":{},\"collider\":true},\"Debug\":{\"skip\":true}}}",
         parse_schema(R"json({"type":"object","required":["file","scene"],"properties":{
               "file":{"type":"string","x-fa-path":"read","description":"Project-relative map file: .tmx or .tmj (Tiled, with its .tsx/.tsj/.tx files) or .ldtk (LDtk, with external levels)."},
               "scene":{"type":"string","x-fa-path":"write","description":"Project-relative scene file to write; created when it does not exist. Its import record is <scene without .scene.json>.import.json."},
               "level":{"type":"string","description":"LDtk: the level to import (its name or iid). Needed when the project has several levels."},
               "into":{"type":"string","description":"Id and name of the parent entity of the import (default: the map's name). An entity of that id that already exists is used as it is."},
               "mapping":{"type":"object","description":"What each object becomes, by type, name or \"*\": {\"prefab\"?: file, \"components\"?: {Component: {fields}}, \"collider\"?: bool, \"skip\"?: bool}."},
               "rootDir":{"type":"string","x-fa-path":"read","description":"Project-relative folder the map's tilesets and templates may live under (default: the whole project). A reference outside it is refused with a warning."},
               "force":{"type":"array","items":{"type":"string"},"description":"Re-import only: layer names, entity ids or \"*\" whose fields are overwritten with the map's even where they were changed in the engine, and entities deleted in the engine are created again."},
               "dryRun":{"type":"boolean","default":false,"description":"Write nothing; return what the import would do. Needs no writeProject: the scene is only read."}}})json"),
         false, "scene"},
        [&I](const Json& a) { return import_map(I, a); });

    declare_command_capabilities(
        I.commands, {
                        // A dry run writes nothing, so it asks for no writeProject; a real call asks for it itself
                        // (resolve_caller_project_path).
                        {"scene.import_map", capability_sets::changes_state()},
                    });
}

}  // namespace fa
