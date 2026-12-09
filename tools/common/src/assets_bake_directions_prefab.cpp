// The prefab of assets.bake_directions (assets_bake_directions_prefab.h). Everything here works from numbers the bake already has (the
// model's box, the scale of the cell, the silhouette), so it needs no GPU and gives the same file on every machine.
#include "assets_bake_directions_prefab.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/serialize.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr double kPi = 3.14159265358979323846;
constexpr double kMinExtent = 1e-6;  // model units: a box thinner than this has no footprint
constexpr double kMinShare =
    0.002;  // ... nor one thinner than this share of its largest side (under a pixel of any cell)
constexpr double kRoundLimit =
    1.15;  // (x/a)^2 + (z/b)^2 of the vertices up to which a footprint is round (a cylinder 1, a box 2)
constexpr double kStadiumLimit = 1.5;  // up to which it is a capsule's stadium (a box 2)
constexpr int kShadowRows = 8;         // rows of the silhouette the shadow polygon is read from: a count, not a time

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

Json num(double v) { return Json(round3(v)); }
Json num6(double v) {
    return Json(std::round(v * 1e6) / 1e6);
}  // the pivot and the shadow polygon: a thousandth is a pixel on a big cell

const std::vector<std::string> kKinds = {"topdown", "isometric", "side"};
const std::vector<std::string> kColliders = {"auto", "box", "circle", "capsule", "none"};

[[noreturn]] void bad(const char* command, const std::string& pointer, const std::string& what,
                      const std::string& hint) {
    arg_error(command, pointer, what, hint);
}

std::string title_of(const std::string& sheetPath) {  // "assets/sprites/stone_tower.png" -> "Stone Tower"
    std::string name = fs::stem(sheetPath);
    bool up = true;
    for (char& c : name) {
        if (c == '_' || c == '-') c = ' ';
        if (up && c >= 'a' && c <= 'z') c = char(c - 'a' + 'A');
        up = c == ' ';
    }
    return name;
}

// The outline of the silhouette as a polygon with few nodes: the left and right ends of up to kShadowRows rows of ink, counter-clockwise
// (down the left side, up the right one). Points are cell pixels from the top-left corner. Empty when there is no ink.
std::vector<std::array<double, 2>> silhouette_polygon(const std::vector<std::uint8_t>& mask, int width, int height) {
    std::vector<int> rows;  // the rows that have ink
    std::vector<std::pair<int, int>> ends(std::size_t(std::max(0, height)), {width, -1});
    for (int y = 0; y < height; ++y) {
        for (int x = 0; x < width; ++x)
            if (mask[std::size_t(y) * std::size_t(width) + std::size_t(x)]) {
                ends[std::size_t(y)].first = std::min(ends[std::size_t(y)].first, x);
                ends[std::size_t(y)].second = std::max(ends[std::size_t(y)].second, x + 1);
            }
        if (ends[std::size_t(y)].second >= 0) rows.push_back(y);
    }
    if (rows.empty()) return {};
    std::vector<int> picked;
    const int n = std::min<int>(kShadowRows, int(rows.size()));
    for (int i = 0; i < n; ++i) {
        const int at = n == 1 ? 0 : int((std::int64_t(i) * std::int64_t(rows.size() - 1)) / (n - 1));
        if (picked.empty() || picked.back() != rows[std::size_t(at)]) picked.push_back(rows[std::size_t(at)]);
    }
    std::vector<std::array<double, 2>> poly;
    auto add = [&poly](double x, double y) {
        if (poly.empty() || poly.back()[0] != x || poly.back()[1] != y) poly.push_back({x, y});
    };
    for (std::size_t i = 0; i < picked.size(); ++i) {  // the left side, top to bottom
        const int y = picked[i];
        const double top = i == 0 ? y : y + 0.5, bottom = i + 1 == picked.size() ? y + 1.0 : y + 0.5;
        add(ends[std::size_t(y)].first, top);
        if (bottom != top) add(ends[std::size_t(y)].first, bottom);
    }
    for (std::size_t i = picked.size(); i-- > 0;) {  // the right side, bottom to top
        const int y = picked[i];
        const double top = i == 0 ? y : y + 0.5, bottom = i + 1 == picked.size() ? y + 1.0 : y + 0.5;
        if (bottom != top) add(ends[std::size_t(y)].second, bottom);
        add(ends[std::size_t(y)].second, top);
    }
    if (poly.size() > 1 && poly.front() == poly.back()) poly.pop_back();
    return poly;
}

}  // namespace

DirectionsPrefabOptions parse_directions_prefab(const char* command, const Json& args, double angle) {
    DirectionsPrefabOptions o;
    if (!args.contains("prefab") || args["prefab"].is_null()) return o;
    const Json& v = args["prefab"];
    if (v.is_boolean()) {
        o.enabled = v.get<bool>();
    } else if (v.is_object()) {
        o.enabled = true;
    } else {
        bad(command, "/prefab", "expected true or an object {kind, collider, out}, got " + describe_json_value(v) + ".",
            "Example: \"prefab\": true, or \"prefab\": {\"kind\": \"isometric\", \"collider\": \"box\"}.");
    }
    o.kind = angle >= 60 ? "topdown" : angle >= 20 ? "isometric" : "side";
    if (!v.is_object()) return o;
    check_arg_keys(command, v, "/prefab", {"kind", "collider", "out"});
    if (v.contains("kind") && !v["kind"].is_null()) {
        if (!v["kind"].is_string() ||
            std::find(kKinds.begin(), kKinds.end(), v["kind"].get<std::string>()) == kKinds.end())
            bad(command, "/prefab/kind",
                "expected \"topdown\", \"isometric\" or \"side\", got " + describe_json_value(v["kind"]) + ".",
                (v["kind"].is_string() ? did_you_mean(v["kind"].get<std::string>(), kKinds) + " " : std::string()) +
                    "Left out, the camera angle picks it: 60 degrees or more is topdown, 20 to 60 isometric, less "
                    "side.");
        o.kind = v["kind"].get<std::string>();
    }
    if (v.contains("collider") && !v["collider"].is_null()) {
        const bool known = v["collider"].is_string() && std::find(kColliders.begin(), kColliders.end(),
                                                                  v["collider"].get<std::string>()) != kColliders.end();
        if (!known) {
            const std::string given = v["collider"].is_string() ? v["collider"].get<std::string>() : std::string();
            bad(command, "/prefab/collider",
                "expected \"auto\", \"box\", \"circle\", \"capsule\" or \"none\", got " +
                    describe_json_value(v["collider"]) + ".",
                (given == "polygon" ? std::string("Collider2D has no polygon shape (only box, circle and capsule); use "
                                                  "\"box\" for a building. ")
                                    : (given.empty() ? std::string() : did_you_mean(given, kColliders) + " ")) +
                    "\"none\" writes no collider.");
        }
        o.collider = v["collider"].get<std::string>();
    }
    if (v.contains("out") && !v["out"].is_null()) {
        if (!v["out"].is_string())
            bad(command, "/prefab/out",
                "expected the project path of the prefab as a string, got " + describe_json_value(v["out"]) + ".",
                "Example: \"prefabs/tower.prefab.json\".");
        auto norm = fs::normalize_checked(v["out"].get<std::string>());
        if (!norm.ok() || norm->empty())
            bad(command, "/prefab/out", "'" + v["out"].get<std::string>() + "' is not a path inside the project.",
                "Use a project-relative path such as \"prefabs/tower.prefab.json\".");
        if (!ends_with(to_lower(*norm), ".prefab.json"))
            bad(command, "/prefab/out", "'" + *norm + "' does not end in .prefab.json.",
                "Name it like a prefab: \"prefabs/tower.prefab.json\".");
        o.out = *norm;
    }
    return o;
}

std::string directions_prefab_path(const DirectionsPrefabOptions& options, const std::string& sheetPath,
                                   const std::string& variant) {
    if (options.out.empty()) return sheetPath.substr(0, sheetPath.size() - 4) + ".prefab.json";
    if (variant.empty()) return options.out;
    return options.out.substr(0, options.out.size() - 12) + "_" + variant + ".prefab.json";
}

Json directions_prefab_recipe(const DirectionsPrefabOptions& options, const std::string& path) {
    return Json::object({{"kind", options.kind}, {"collider", options.collider}, {"out", path}});
}

void check_directions_prefab_footprint(const char* command, const DirectionsPrefabOptions& options,
                                       const std::array<double, 3>& lo, const std::array<double, 3>& hi,
                                       const std::string& model, double angle) {
    if (!options.enabled || options.collider == "none") return;
    const double x = hi[0] - lo[0], y = hi[1] - lo[1], z = hi[2] - lo[2];
    const bool side = options.kind == "side";
    const double least = std::max(kMinExtent, kMinShare * std::max({x, y, z}));
    // The depth of an isometric collider is the one the camera sees: foreshortened by sin(angle), as build_directions_prefab does.
    const double foreshortening = options.kind == "isometric" ? std::sin(angle * kPi / 180.0) : 1.0;
    if (x > least && (side ? y : z * foreshortening) > least) return;
    if (!side && z > least && x > least)
        bad(command, "/prefab",
            std::format(
                "the isometric collider of '{}' would be {} deep: at a camera angle of {} degrees the ground is "
                "foreshortened by sin(angle) = {} (the model is {} deep).",
                model, round3(z * foreshortening), round3(angle), round3(foreshortening), round3(z)),
            "Raise `angle` (an isometric view is 20 to 60 degrees), give the prefab kind \"topdown\" or \"side\", or "
            "write "
            "the prefab without a collider: \"collider\": \"none\".");
    bad(command, "/prefab",
        std::format(
            "the model '{}' has no footprint for a {} collider: it is {} wide, {} high and {} deep (model units).",
            model, options.kind, round3(x), round3(y), round3(z)),
        std::string("Give the model some width and ") + (side ? "height" : "depth") +
            ", or write the prefab without a collider: \"collider\": \"none\".");
}

Json build_directions_prefab(const DirectionsPrefabOptions& options, const DirectionsSheet& sheet, double unitsPerPixel,
                             std::vector<std::string>& warnings) {
    const double k = sheet.pixelsPerUnit * unitsPerPixel;  // world units per unit of the model
    const double w = sheet.cellWidth * unitsPerPixel, h = sheet.cellHeight * unitsPerPixel;
    const double ex = (sheet.boundsMax[0] - sheet.boundsMin[0]) * k, ey = (sheet.boundsMax[1] - sheet.boundsMin[1]) * k,
                 ez = (sheet.boundsMax[2] - sheet.boundsMin[2]) * k;
    const bool side = options.kind == "side";
    const double fw = ex;
    const double fh = side ? ey : ez * (options.kind == "isometric" ? std::sin(sheet.angle * kPi / 180.0) : 1.0);

    Json components = Json::object({{"Transform", Json::object({{"position", Json::array({0, 0, 0})}})}});
    const double pivotX = sheet.pivot[0], pivotY = 1.0 - sheet.pivot[1];
    components["Sprite"] = Json::object({{"texture", sheet.path},
                                         {"size", Json::array({num(w), num(h)})},
                                         {"pivot", Json::array({num6(pivotX), num6(pivotY)})},
                                         {"layer", 0},
                                         {"pixelArt", sheet.pixelArt}});
    components["SpriteAnimator"] = Json::object({{"clip", sheet.clips.empty() ? std::string() : sheet.clips.front()}});

    if (options.collider != "none") {
        std::string shape = options.collider;
        const double lowX = std::min(sheet.boundsMax[0] - sheet.boundsMin[0], sheet.boundsMax[2] - sheet.boundsMin[2]);
        const double highX = std::max(sheet.boundsMax[0] - sheet.boundsMin[0], sheet.boundsMax[2] - sheet.boundsMin[2]);
        const bool isometric = options.kind == "isometric";
        if (shape == "auto") {
            const double ratio = highX > 0 ? lowX / highX : 0;
            if (side)
                shape = "box";
            else if (isometric)  // a round ground is an ellipse on screen: a circle would be narrower than the model
                shape = sheet.footprintRoundness <= kStadiumLimit && ratio < 0.6 && fh > fw ? "capsule" : "box";
            else if (sheet.footprintRoundness <= kRoundLimit && ratio >= 0.75)
                shape = "circle";
            else if (sheet.footprintRoundness <= kStadiumLimit && ratio < 0.6 && fh > fw)
                shape = "capsule";
            else
                shape = "box";
        }
        Json collider = Json::object({{"shape", shape}});
        if (shape == "circle") {
            if (isometric && fh < fw)
                warnings.push_back(
                    "The ground of an isometric picture is foreshortened, and a circle collider takes the shorter side "
                    "of it as its diameter: it is narrower than the model is wide. Use collider \"box\" (or \"auto\") "
                    "for the model's whole width.");
            collider["radius"] = num(std::min(fw, fh) / 2.0);
        } else if (shape == "capsule") {
            if (fw > fh)
                warnings.push_back("A Collider2D capsule stands upright, and the footprint of this model is wider than "
                                   "deep: the capsule is as tall as it is wide "
                                   "at most. Use collider \"box\" for a long wall.");
            collider["size"] = Json::array({num(std::min(fw, fh)), num(std::max(fw, fh))});
        } else {
            collider["size"] = Json::array({num(fw), num(fh)});
        }
        if (side) collider["offset"] = Json::array({0, num(fh / 2.0)});  // the body stands on the ground point
        components["Collider2D"] = collider;
    }

    std::vector<std::array<double, 2>> poly;
    if (sheet.silhouette.size() == std::size_t(sheet.cellWidth) * std::size_t(sheet.cellHeight))
        poly = silhouette_polygon(sheet.silhouette, sheet.cellWidth, sheet.cellHeight);
    if (poly.size() < 3) {
        warnings.push_back("The baked picture has no solid pixel to trace, so the prefab has no ShadowCaster2D.");
    } else {
        Json points = Json::array();
        for (const auto& p : poly) {  // cell pixels from the top-left -> local units from the pivot, +y up
            points.push_back(num6((p[0] - pivotX * sheet.cellWidth) * unitsPerPixel));
            points.push_back(num6((sheet.pivot[1] * sheet.cellHeight - p[1]) * unitsPerPixel));
        }
        components["ShadowCaster2D"] = Json::object({{"shape", "polygon"}, {"points", points}});
    }
    if (sheet.sheet.contains("baked") && sheet.sheet["baked"].value("projection", std::string()) == "perspective")
        warnings.push_back("The collider is measured at the ground point of a perspective picture: parts nearer to the "
                           "camera are drawn larger than it.");

    Json entity = Json::object({{"name", title_of(sheet.path)}});
    entity["components"] = components;
    return Json::object({{"format", "factoria.prefab/1"}, {"entity", entity}});
}

}  // namespace fa::assets_detail
