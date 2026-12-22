// level.kit_fit (M113, package 4b, docs/modeling/MODELING_LEVELS.md, "Fitting a kit"): rebuild the walls, corners, doorways and floors
// of a greybox level from the pieces of a modular kit (a folder of prefabs) and report every place where the kit does not fit. The
// fit itself is pure (engine/scene/include/fa/scene/level_kit.h); this file reads the level and the prefabs, calls it and, with
// `apply: "scene"`, instantiates the pieces under one group entity of the open scene.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <filesystem>
#include <set>
#include <string>
#include <vector>

#include "authoring_internal.h"
#include "fa/core/capability.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/scene/level_kit.h"
#include "fa/scene/level_piece.h"
#include "fa/scene/serialize.h"

namespace fa {

namespace {

constexpr std::size_t kMaxListed = 2000;       // entries of one list in the answer (the counts always cover everything)
constexpr std::size_t kMaxSheetPictures = 12;  // findings drawn on a review sheet
constexpr int kPictureSize = 192;

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

[[noreturn]] void bad(const std::string& pointer, const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", pointer + ": " + message, hint, Json::object({{"pointer", pointer}}));
}

double r3(double v) {
    const double r = std::round(v * 1000.0) / 1000.0;
    return r == 0.0 ? 0.0 : r;
}
Json vec3(Vec3 v) { return Json::array({r3(v.x), r3(v.y), r3(v.z)}); }

std::string project_path(const Json& a, const char* key, const char* example, const char* suffix) {
    const std::string pointer = std::string("/") + key;
    if (!a.contains(key) || !a[key].is_string() || a[key].get<std::string>().empty())
        bad(pointer, "is missing or not a string.", std::string("Pass a project path, e.g. \"") + example + "\".");
    const std::string raw = a[key].get<std::string>();
    if (fs::is_absolute(raw))
        bad(pointer, "'" + raw + "' is an absolute path.",
            std::string("Use a path inside the project, e.g. \"") + example + "\".");
    auto norm = fs::normalize_checked(raw);
    if (!norm.ok()) bad(pointer, norm.error().message, norm.error().hint);
    if (suffix[0] != 0 && !ends_with(to_lower(norm.value()), suffix))
        bad(pointer, "'" + norm.value() + "' does not end in " + suffix + ".",
            std::string("Use a file name like ") + example + ".");
    return norm.value();
}

double number_arg(const Json& a, const char* key, double lo, double hi, double dflt) {
    if (!a.contains(key) || a[key].is_null()) return dflt;
    const std::string pointer = std::string("/") + key;
    if (!a[key].is_number() || !std::isfinite(a[key].get<double>()))
        bad(pointer, "must be a number, got " + describe_json_value(a[key]) + ".",
            "Pass a number from " + std::to_string(lo) + " to " + std::to_string(hi) + ", e.g. " +
                std::to_string(dflt) + ".");
    const double v = a[key].get<double>();
    if (!(v >= lo && v <= hi))
        bad(pointer, "is " + std::to_string(v) + ", outside " + std::to_string(lo) + " to " + std::to_string(hi) + ".",
            "Pass a number in that range.");
    return v;
}

bool bool_arg(const Json& a, const char* key, bool dflt) {
    if (!a.contains(key) || a[key].is_null()) return dflt;
    if (!a[key].is_boolean())
        bad(std::string("/") + key, "must be true or false, got " + describe_json_value(a[key]) + ".",
            "Pass true or false.");
    return a[key].get<bool>();
}

std::string level_stem(const std::string& path) {
    std::string name = fs::filename(path);
    const std::string ext = ".level.json";
    if (ends_with(to_lower(name), ext)) name.resize(name.size() - ext.size());
    return name.empty() ? "level" : name;
}

// ---- the kit ----
std::vector<std::string> project_prefabs() {
    std::vector<std::string> out;
    for (const std::string& f : fs::list("", true, ".json"))
        if (ends_with(to_lower(f), ".prefab.json")) out.push_back(f);
    std::sort(out.begin(), out.end());
    return out;
}

std::vector<std::string> kit_files(const Json& a, std::string& folderOut) {
    constexpr const char* kExample = "prefabs/kit";
    if (!a.contains("kit") || a["kit"].is_null())
        bad("/kit", "is missing.",
            "Pass the folder of the kit's prefabs (e.g. \"prefabs/kit\") or a list of prefab paths.");
    std::vector<std::string> files;
    if (a["kit"].is_string()) {
        folderOut = project_path(a, "kit", kExample, "");
        if (!fs::is_directory(folderOut)) {
            std::set<std::string> dirs;
            for (const std::string& f : project_prefabs()) {
                const std::size_t cut = f.find_last_of('/');
                if (cut != std::string::npos) dirs.insert(f.substr(0, cut));
            }
            const std::vector<std::string> known(dirs.begin(), dirs.end());
            bad("/kit",
                fs::exists(folderOut) ? "'" + folderOut + "' is a file, not a folder."
                                      : "the folder '" + folderOut + "' does not exist.",
                "Folders with prefabs: " + (known.empty() ? std::string("(none)") : did_you_mean(folderOut, known)) +
                    ". Or pass a list of prefab paths.");
        }
        for (const std::string& f : fs::list(folderOut, true, ".json"))
            if (ends_with(to_lower(f), ".prefab.json")) files.push_back(f);
        std::sort(files.begin(), files.end());
        if (files.empty())
            bad("/kit", "the folder '" + folderOut + "' holds no *.prefab.json file.",
                "Put the kit's prefabs in the folder (a wall, a corner, a door, a floor tile: tag each prefab root's "
                "LevelPiece "
                "\"wall\", \"corner\", \"door\", \"window\" or \"floor\"), or pass a list of prefab paths.");
    } else if (a["kit"].is_array()) {
        if (a["kit"].empty())
            bad("/kit", "is an empty list.", "List at least one prefab, e.g. [\"prefabs/wall.prefab.json\"].");
        const std::vector<std::string> known = project_prefabs();
        std::size_t i = 0;
        for (const Json& v : a["kit"]) {
            const std::string pointer = "/kit/" + std::to_string(i++);
            if (!v.is_string())
                bad(pointer, "must be a prefab path, got " + describe_json_value(v) + ".",
                    "E.g. \"prefabs/wall.prefab.json\".");
            auto norm = fs::normalize_checked(v.get<std::string>());
            if (!norm.ok() || fs::is_absolute(v.get<std::string>()))
                bad(pointer, "'" + v.get<std::string>() + "' is not a project-relative path.",
                    "E.g. \"prefabs/wall.prefab.json\".");
            if (!ends_with(to_lower(norm.value()), ".prefab.json") || !fs::exists(norm.value()))
                bad(pointer, "'" + norm.value() + "' is not an existing *.prefab.json.",
                    "Did you mean: " + did_you_mean(norm.value(), known));
            files.push_back(norm.value());
        }
    } else {
        bad("/kit", "must be a folder (text) or a list of prefab paths, got " + describe_json_value(a["kit"]) + ".",
            "E.g. \"prefabs/kit\".");
    }
    std::sort(files.begin(), files.end());
    files.erase(std::unique(files.begin(), files.end()), files.end());
    if (files.size() > kLevelKitMaxPieces)
        bad("/kit",
            "holds " + std::to_string(files.size()) + " prefabs but a kit has at most " +
                std::to_string(kLevelKitMaxPieces) + ".",
            "Keep one prefab per size in the folder, or pass a shorter list.");
    return files;
}

KitPiece measure(Engine::Impl& I, const std::string& path, const std::string& pointer) {
    World scratch;
    scratch.set_import_limits(I.world.import_limits());
    LoadReport report;
    const Json ov = Json::object(
        {{"components", Json::object({{"Transform", Json::object({{"position", Json::array({0.0, 0.0, 0.0})},
                                                                  {"rotation", Json::array({0.0, 0.0, 0.0})},
                                                                  {"scale", Json::array({1.0, 1.0, 1.0})}})}})}});
    Entity root = instantiate_prefab(scratch, path, kNullEntity, report, ov);
    if (!root || !scratch.alive(root) || report.error_count() > 0) {
        std::string detail;
        for (const LoadMessage& m : report.messages)
            if (m.severity == LoadMessage::Severity::Error) detail += "\n  " + m.to_string();
        bad(pointer, "the prefab '" + path + "' did not load:" + (detail.empty() ? " no entity was created" : detail),
            "Fix the prefab file (the messages name the field) or take it out of the kit. Nothing was changed.");
    }
    std::vector<std::string> problems;
    auto box = piece_bounds_local(scratch, root, &problems);
    if (!box || !problems.empty() || !box->is3D) {
        std::string detail;
        for (const std::string& p : problems) detail += "\n  " + p;
        bad(pointer,
            "the prefab '" + path +
                "' cannot be measured as a 3D piece:" + (detail.empty() ? " it has no mesh with a size" : detail),
            "A kit piece is a prefab with a MeshRenderer (or a LevelPiece on its root with autoBounds off and "
            "boundsMin / boundsMax). "
            "Nothing was changed.");
    }
    std::vector<std::string> tags;
    if (const LevelPiece* lp = scratch.get<LevelPiece>(root)) tags = piece_tags(*lp);
    return make_kit_piece(path, box->min, box->max, tags);
}

// ---- the picture of a finding: a ground plan with the walls in grey and the gap in red ----
void put(Image& img, int x, int y, int r, int g, int b, int thick) {
    for (int dy = -thick / 2; dy <= thick / 2; ++dy)
        for (int dx = -thick / 2; dx <= thick / 2; ++dx) {
            const int px = x + dx, py = y + dy;
            if (px < 0 || py < 0 || px >= img.width || py >= img.height) continue;
            std::uint8_t* p = &img.rgba[(std::size_t(py) * std::size_t(img.width) + std::size_t(px)) * 4];
            p[0] = std::uint8_t(r);
            p[1] = std::uint8_t(g);
            p[2] = std::uint8_t(b);
            p[3] = 255;
        }
}

void line(Image& img, double x0, double y0, double x1, double y1, int r, int g, int b, int thick) {
    const double len = std::max(std::fabs(x1 - x0), std::fabs(y1 - y0));
    const int steps = int(std::min(len, 4096.0)) + 1;
    for (int i = 0; i <= steps; ++i) {
        const double t = double(i) / double(steps);
        put(img, int(std::lround(x0 + (x1 - x0) * t)), int(std::lround(y0 + (y1 - y0) * t)), r, g, b, thick);
    }
}

std::vector<std::uint8_t> picture(const LevelRoles& roles, const KitFinding& f) {
    Image img;
    img.width = img.height = kPictureSize;
    img.rgba.assign(std::size_t(kPictureSize) * kPictureSize * 4, 0);
    for (std::size_t i = 0; i < img.rgba.size(); i += 4) {
        img.rgba[i] = 30;
        img.rgba[i + 1] = 30;
        img.rgba[i + 2] = 34;
        img.rgba[i + 3] = 255;
    }
    const double cx = (double(f.from.x) + f.to.x) / 2, cz = (double(f.from.z) + f.to.z) / 2;
    const double reach = std::hypot(double(f.to.x) - f.from.x, double(f.to.z) - f.from.z);
    const double half = std::max(3.0, reach * 0.75 + 1.5);
    const double k = double(kPictureSize) / (2.0 * half);
    auto px = [&](double x) { return double(kPictureSize) / 2 + (x - cx) * k; };
    auto pz = [&](double z) { return double(kPictureSize) / 2 + (z - cz) * k; };
    for (const LevelWallSpan& s : roles.spans) {
        const double x1 = double(s.origin.x) + double(s.along.x) * s.length,
                     z1 = double(s.origin.z) + double(s.along.z) * s.length;
        line(img, px(s.origin.x), pz(s.origin.z), px(x1), pz(z1), 150, 150, 160, 2);
    }
    if (reach < 0.01) {
        line(img, px(f.from.x) - 6, pz(f.from.z) - 6, px(f.from.x) + 6, pz(f.from.z) + 6, 230, 40, 40, 3);
        line(img, px(f.from.x) - 6, pz(f.from.z) + 6, px(f.from.x) + 6, pz(f.from.z) - 6, 230, 40, 40, 3);
    } else {
        line(img, px(f.from.x), pz(f.from.z), px(f.to.x), pz(f.to.z), 230, 40, 40, 5);
    }
    return encode_png(img);
}

Json findings_json(const LevelKitResult& fit, Json& capped) {
    capped = Json::array();
    for (const KitFinding& f : fit.findings) {
        if (capped.size() >= kMaxListed) break;
        Json j = Json::object({{"kind", f.kind},
                               {"where", f.where},
                               {"message", f.message},
                               {"hint", f.hint},
                               {"from", vec3(f.from)},
                               {"to", vec3(f.to)},
                               {"need", Json::object({{"width", r3(f.needWidth)}, {"height", r3(f.needHeight)}})},
                               {"closestPiece", f.closest.empty() ? Json(nullptr) : Json(f.closest)},
                               {"misses", r3(f.misses)},
                               {"brushes", Json(f.brushes)}});
        if (f.span >= 0) j["span"] = f.span;
        if (f.region >= 0) j["region"] = f.region;
        capped.push_back(std::move(j));
    }
    return capped;
}

Json cmd_kit_fit(Engine::Impl& I, const Json& a) {
    static const std::vector<std::string> keys = {"path",     "kit",   "tolerance", "scale",
                                                  "exterior", "apply", "parent",    "review"};
    if (!a.is_object()) bad("/", "the arguments must be an object.", "See level.kit_fit for the arguments.");
    for (auto k = a.begin(); k != a.end(); ++k)
        if (std::find(keys.begin(), keys.end(), k.key()) == keys.end())
            bad("/" + k.key(), "is not an argument of level.kit_fit. " + did_you_mean(k.key(), keys),
                "Arguments: " + join(keys, ", ") + ".");
    const std::string path = project_path(a, "path", "levels/hall.level.json", ".level.json");
    LevelKitOptions opt;
    opt.tolerance = float(number_arg(a, "tolerance", 0.0, 1.0, double(kLevelKitDefaultTolerance)));
    opt.scale = bool_arg(a, "scale", false);
    opt.exterior = bool_arg(a, "exterior", false);
    const bool review = bool_arg(a, "review", false);
    std::string apply = "none";
    if (a.contains("apply") && !a["apply"].is_null()) {
        if (!a["apply"].is_string() ||
            (a["apply"].get<std::string>() != "none" && a["apply"].get<std::string>() != "scene"))
            bad("/apply", "must be \"none\" or \"scene\", got " + describe_json_value(a["apply"]) + ".",
                "\"none\" only reports; \"scene\" also puts the pieces in the open scene.");
        apply = a["apply"].get<std::string>();
    }
    std::string parentId;
    if (a.contains("parent") && !a["parent"].is_null()) {
        if (!a["parent"].is_string()) bad("/parent", "must be an entity id or name.", "See scene.list_entities.");
        parentId = a["parent"].get<std::string>();
    }
    if (!parentId.empty() && apply != "scene")
        bad("/parent", "only makes sense with apply \"scene\".", "Add \"apply\":\"scene\" or leave `parent` out.");
    Entity parent = kNullEntity;
    if (!parentId.empty()) {
        parent = I.world.find(parentId);
        if (!parent || !I.world.alive(parent)) {
            std::vector<std::string> names;
            for (Entity e : I.world.entities()) {
                names.push_back(I.world.id_of(e));
                if (!I.world.info(e).name.empty()) names.push_back(I.world.info(e).name);
            }
            throw CommandError(
                "not_found", "/parent: no entity with id or name '" + parentId + "'. " + did_you_mean(parentId, names),
                "Use scene.list_entities to see the valid ids, or leave `parent` out to put the pieces under the scene "
                "root.");
        }
    }

    if (!fs::exists(path))
        throw CommandError("not_found", "Level document '" + path + "' does not exist.",
                           "Level documents are *.level.json files; list the project's with fs.list.");
    std::string folder;
    const std::vector<std::string> files = kit_files(a, folder);

    auto loaded = load_level_doc(path);
    if (!loaded.ok())
        throw CommandError("invalid_argument", loaded.error().message,
                           loaded.error().hint.empty() ? "Fix the file." : loaded.error().hint);
    const LevelDoc& doc = loaded.value();
    std::vector<KitPiece> kit;
    for (std::size_t i = 0; i < files.size(); ++i)
        kit.push_back(measure(I, files[i], "/kit" + std::string(a["kit"].is_array() ? "/" + std::to_string(i) : "")));

    auto analysed = level_surface_roles(doc);
    if (!analysed.ok())
        throw CommandError("failed", path + ": " + analysed.error().message,
                           analysed.error().hint.empty() ? "Run level.check on the level." : analysed.error().hint);
    auto fitted = level_kit_fit(doc, analysed.value(), kit, opt);
    if (!fitted.ok())
        throw CommandError("failed", "level.kit_fit: " + fitted.error().message,
                           fitted.error().hint.empty() ? "Fix the kit or the level." : fitted.error().hint);
    const LevelKitResult& fit = fitted.value();

    Json out = Json::object({{"path", path},
                             {"apply", apply},
                             {"tolerance", r3(opt.tolerance)},
                             {"scale", opt.scale},
                             {"exterior", opt.exterior}});
    if (!folder.empty()) out["kitFolder"] = folder;
    Json pieces = Json::array();
    for (const KitPiece& p : kit) {
        const Vec3 s = p.size();
        pieces.push_back(Json::object({{"prefab", p.name},
                                       {"kind", kit_piece_kind_name(p.kind)},
                                       {"kindSource", p.kindSource},
                                       {"size", vec3(s)},
                                       {"used", p.kind != KitPieceKind::Other && p.kind != KitPieceKind::Stair}}));
    }
    out["kitPieces"] = pieces;
    Json notes = Json::array();
    for (const KitPiece& p : kit)
        if (p.kind == KitPieceKind::Other)
            notes.push_back(
                "'" + p.name +
                "' is not used: no LevelPiece tag names a kind and its shape is neither a wall nor a floor tile.");
        else if (p.kind == KitPieceKind::Stair)
            notes.push_back("'" + p.name + "' is a stair piece: stairs are not fitted yet, it is not used.");
        else if (p.kindSource == "shape")
            notes.push_back("'" + p.name + "' has no kind tag; it is used as a " + kit_piece_kind_name(p.kind) +
                            " because of its shape.");
    for (const std::string& n : fit.notes) notes.push_back(n);
    out["notes"] = notes;

    Json placements = Json::array();
    std::size_t byRole[5] = {};
    const char* roleNames[5] = {"wall", "corner", "door", "window", "floor"};
    for (const KitPlacement& p : fit.placements) {
        for (int r = 0; r < 5; ++r)
            if (p.role == roleNames[r]) ++byRole[r];
        if (placements.size() >= kMaxListed) continue;
        Json j = Json::object({{"prefab", p.prefab},
                               {"role", p.role},
                               {"position", vec3(p.position)},
                               {"yaw", r3(p.yaw)},
                               {"scale", vec3(p.scale)},
                               {"brushes", Json(p.brushes)}});
        if (p.turned) j["turned"] = true;
        if (p.span >= 0) j["span"] = p.span;
        if (p.region >= 0) j["region"] = p.region;
        placements.push_back(std::move(j));
    }
    out["placements"] = placements;
    out["placementCount"] = fit.placements.size();
    Json counts = Json::object();
    for (int r = 0; r < 5; ++r) counts[roleNames[r]] = byRole[r];
    out["placementsByRole"] = counts;
    Json fj;
    findings_json(fit, fj);
    out["findings"] = fj;
    out["findingCount"] = fit.findingCount;
    out["fits"] = fit.findingCount == 0;
    out["wallRuns"] = Json::object({{"total", fit.wallRuns}, {"fit", fit.wallRunsFit}});
    const bool turned =
        std::any_of(fit.placements.begin(), fit.placements.end(), [](const KitPlacement& p) { return p.turned; });
    if (turned)
        out["notes"].push_back("Some walls are not on the 90-degree grid: those pieces are placed at the wall's own "
                               "yaw (`turned: true`).");

    if (apply == "scene") {
        const std::string tag = "kitfit:" + to_lower(path);  // normalised by project_path: generic separators, no "./"
        std::vector<Entity> old;
        for (Entity e : I.world.entities())
            if (std::find(I.world.info(e).tags.begin(), I.world.info(e).tags.end(), tag) != I.world.info(e).tags.end())
                old.push_back(e);
        std::vector<Entity> created;
        auto rollback = [&] {
            for (Entity e : created)
                if (I.world.alive(e)) I.world.destroy(e);
            I.world.flush();
        };
        Entity group = I.world.create(level_stem(path) + " kit");
        created.push_back(group);
        I.world.info(group).tags.push_back(tag);
        if (parent) I.world.set_parent(group, parent);
        for (std::size_t i = 0; i < fit.placements.size(); ++i) {
            const KitPlacement& p = fit.placements[i];
            Json ov = Json::object(
                {{"name", p.role + " " + std::to_string(i)},
                 {"components",
                  Json::object({{"Transform",
                                 Json::object({{"position", Json::array({p.position.x, p.position.y, p.position.z})},
                                               {"rotation", Json::array({0.0, p.yaw, 0.0})},
                                               {"scale", Json::array({p.scale.x, p.scale.y, p.scale.z})}})}})}});
            LoadReport report;
            Entity e = instantiate_prefab(I.world, p.prefab, group, report, ov);
            created.insert(created.end(), report.created.begin(), report.created.end());
            if (!e || !I.world.alive(e) || report.error_count() > 0) {
                rollback();
                std::string detail;
                for (const LoadMessage& m : report.messages)
                    if (m.severity == LoadMessage::Severity::Error) detail += "\n  " + m.to_string();
                throw CommandError("failed",
                                   "Cannot create piece " + std::to_string(i) + " (prefab '" + p.prefab +
                                       "'):" + (detail.empty() ? " the prefab did not load" : detail),
                                   "Nothing was created and the earlier kit group (if any) is still there. Fix the "
                                   "prefab and call again.");
            }
        }
        for (Entity e : old)
            if (I.world.alive(e)) I.world.destroy(e);
        I.world.flush();
        out["group"] = Json::object({{"id", I.world.id_of(group)},
                                     {"name", I.world.info(group).name},
                                     {"pieces", fit.placements.size()},
                                     {"replaced", old.size()}});
        if (old.empty()) out["group"]["replaced"] = 0;
    }

    if (review) {
        Json rv = Json::object({{"made", false}});
        if (fit.findings.empty()) {
            rv["reason"] = "Everything fits: there is nothing to look at.";
        } else if (!I.commands.has("review.sheet")) {
            rv["reason"] = "review.sheet is not available in this process (the findings above carry the places as "
                           "`from` and `to`).";
        } else if (const std::string base = path.substr(0, path.size() - std::string(".level.json").size()) + ".kitfit";
                   fs::is_ai_config_path(base)) {
            rv["reason"] =
                "The level is in the configuration folder of an AI tool, where no command writes: copy it to a "
                "folder of the project such as levels/ to get the pictures.";
        } else {
            // pictures of an earlier run with more findings: only gap<N>.png files of this folder
            for (const std::string& old : fs::list(base, false, ".png")) {
                const std::string name = fs::filename(old);
                const bool gap =
                    name.size() > 7 && name.compare(0, 3, "gap") == 0 &&
                    std::all_of(name.begin() + 3, name.end() - 4, [](char ch) { return ch >= '0' && ch <= '9'; });
                std::error_code ec;
                if (gap) fs::remove_file(std::filesystem::path(reinterpret_cast<const char8_t*>(old.c_str())), ec);
            }
            Json items = Json::array();
            Json meta = Json::array();
            for (std::size_t i = 0; i < fit.findings.size() && i < kMaxSheetPictures; ++i) {
                const std::string rel = base + "/gap" + std::to_string(i + 1) + ".png";
                const auto png = picture(analysed.value(), fit.findings[i]);
                auto w = fs::write_bytes(rel, png.data(), png.size());
                if (!w.ok())
                    throw CommandError("failed", "Cannot write " + rel + ": " + w.error().message,
                                       w.error().hint.empty() ? "Check the folder is writable." : w.error().hint);
                std::string label = fit.findings[i].kind + " #" + std::to_string(i + 1);
                if (label.size() > 80) label.resize(80);  // kind names are ASCII
                std::string where = fit.findings[i].where;
                if (where.size() > 140) {
                    where.resize(140);
                    while (!where.empty() && (std::uint8_t(where.back()) & 0xC0) == 0x80)
                        where.pop_back();  // not in the middle of a UTF-8 character
                    if (!where.empty() && std::uint8_t(where.back()) >= 0xC0) where.pop_back();
                }
                meta.push_back(Json::object({{"n", i + 1}, {"kind", fit.findings[i].kind}, {"where", where}}));
                items.push_back(Json::object({{"image", rel}, {"label", label}, {"candidate", false}}));
            }
            auto sheet = I.commands.call("review.sheet",
                                         Json::object({{"items", items},
                                                       {"label", "Kit misfits of " + level_stem(path).substr(0, 60)},
                                                       {"meta", Json::object({{"findings", meta}})}}));
            if (!sheet.ok) {
                rv["reason"] = "review.sheet failed: " + sheet.error.dump();
            } else {
                rv["made"] = true;
                rv["sheet"] = sheet.result.value("sheet", Json());
                rv["pictures"] = items.size();
                if (sheet.result.contains("$image")) out["$image"] = sheet.result["$image"];
            }
            if (fit.findings.size() > kMaxSheetPictures) rv["omitted"] = fit.findings.size() - kMaxSheetPictures;
        }
        out["review"] = rv;
    }
    return out;
}

}  // namespace

void register_level_kit_commands(Engine&, Engine::Impl& I) {
    I.commands.add(
        {"level.kit_fit",
         "Fit a modular kit (a folder of prefabs) to a greybox level: walls, corners, doorways and floor tiles, and "
         "report what "
         "does not fit.",
         "Reads a *.level.json and a kit, measures the kit's prefabs, finds the level's wall spans, corners, doorways "
         "and floors "
         "(level.roles) and places pieces: walls tiled along each span from the kit's wall lengths, corner pieces at "
         "the joints, "
         "door and window pieces in openings of the same size, floor tiles on a grid. Every place that does not fit "
         "within "
         "`tolerance` is a finding with the gap and how to fix it. apply \"none\" (default) only reports; \"scene\" "
         "puts the "
         "pieces under one group entity named after the level (a second run replaces that group and leaves other "
         "entities "
         "alone). Example: level.kit_fit "
         "{\"path\":\"levels/hall.level.json\",\"kit\":\"prefabs/kit\",\"apply\":\"scene\"}" FA_COMMAND_DETAILS
         "KIT: a folder of *.prefab.json (or a list of paths). Each prefab is measured like a level piece (a "
         "MeshRenderer, or a "
         "LevelPiece box on its root); its root's own position, rotation and scale are replaced by the placement. Its "
         "kind is "
         "the first of wall, floor, corner, door, window, stair that a LevelPiece tag names (\"wall\", \"wall_2m\", "
         "\"Door-"
         "Frame\"; \"inner\" or \"outer\" in a corner tag limits it to that kind of corner), else it comes from the "
         "shape "
         "(thin and tall = wall, flat = floor; `kitPieces[].kindSource` says which). CONVENTIONS: walls run along the "
         "longer horizontal axis of the prefab, their front is the +z face (-x for a z-long prefab) and goes on the "
         "wall's "
         "surface, the thickness behind it, the bottom on the span's lowest point; a corner piece goes in the frame of "
         "the "
         "wall A that ends at the corner and shortens A by its x size and the next wall B by its z size; an INNER "
         "corner (a "
         "room's) stands on the room side with its back face (min z) on A's surface and its right face (max x) on B's "
         "surface; "
         "an OUTER corner (a pillar, with `exterior`) stands in the solid with its front-right corner (max x, max z) "
         "on the "
         "corner; a door or window piece is centred on its opening with its bottom at the "
         "opening's bottom; a floor tile has its top on the floor and tiles the rectangle from its lowest corner. A "
         "wall on "
         "the grid gets yaw 0, 90, 180 or 270; any other wall gets its own yaw and `turned: true`. FIT: each run of "
         "wall "
         "between joints and openings is covered by the combination of wall pieces (of the wall's height within "
         "`tolerance`) "
         "whose lengths add up closest to it, fewest pieces first; with `scale` the pieces of a run are stretched "
         "along their "
         "length to close an error up to `tolerance`. Spans that do not stand on a floor or that face the ground "
         "outside are "
         "left out unless `exterior`. The wall above and below an opening is not filled. Floors that are not flat "
         "rectangles "
         "are findings. "
         "Result: {path, apply, tolerance, scale, exterior, kitFolder?, kitPieces [{prefab, kind, kindSource, size, "
         "used}], "
         "notes, placements [{prefab, role wall|corner|door|window|floor, position, yaw, scale, brushes, turned?, "
         "span?, "
         "region?}] (at most 2000; placementCount and placementsByRole count all), findings [{kind "
         "wall_gap|wall_height|"
         "corner_missing|corner_position|opening_unfit|floor_gap|floor_shape|floor_missing, where, message, hint, "
         "from, to, need "
         "{width, height}, closestPiece, misses (metres, positive = short), brushes, span?, region?}], findingCount, "
         "fits "
         "(no finding), wallRuns {total, fit}, group? {id, name, pieces, replaced} (apply scene), review? {made, "
         "sheet?, "
         "pictures?, reason?}}. `review: true` draws a ground plan of each finding (at most 12: the walls grey, the "
         "gap red) "
         "into <level>.kitfit/ and makes one review.sheet of them; when review.sheet is not available it says why. The "
         "scene "
         "edit is one command call (the editor pushes one scene-snapshot Undo step for it) and the pieces are in the "
         "level's own "
         "space: pass the LevelGeometry entity as `parent` so they follow its transform. Errors name the argument with "
         "its JSON pointer: an "
         "empty kit folder, a prefab that does not load or cannot be measured, a kit with no wall piece. Docs: "
         "docs/modeling/MODELING_LEVELS.md, \"Fitting a kit\".",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path","kit"],"properties":{
               "path":{"type":"string","x-fa-path":"read","description":"The level document, a project path ending in .level.json, e.g. \"levels/hall.level.json\"."},
               "kit":{"description":"The kit: a project folder of *.prefab.json files (searched recursively), e.g. \"prefabs/kit\", or a list of prefab paths.","oneOf":[{"type":"string"},{"type":"array","minItems":1,"maxItems":256,"items":{"type":"string"}}]},
               "tolerance":{"type":"number","minimum":0,"maximum":1,"default":0.05,"description":"Metres a fit may be off: a wall run, a doorway size, a wall height, a floor tile count."},
               "scale":{"type":"boolean","default":false,"description":"Stretch the pieces of a run along their length to close an error up to the tolerance (off: they are placed back to back and the error stays as a small gap or overlap)."},
               "exterior":{"type":"boolean","default":false,"description":"Also fit wall spans that do not stand on a floor or that face the ground outside (default: only the walls of rooms)."},
               "apply":{"type":"string","enum":["none","scene"],"default":"none","description":"none: only report. scene: instantiate the pieces under one group entity named after the level; a second run replaces that group."},
               "parent":{"type":"string","description":"With apply scene: the entity id or name to put the group under (default: the scene root). Positions are in the level's own space: pass the LevelGeometry entity so the pieces follow its transform."},
               "review":{"type":"boolean","default":false,"description":"Make a review.sheet with a ground plan of each unfit place (at most 12), the gap in red."}}})"),
         false, "scene"},
        [&I](const Json& a) { return cmd_kit_fit(I, a); });

    declare_command_capabilities(I.commands, {{"level.kit_fit", capability_sets::edits_project()}});
}

}  // namespace fa
