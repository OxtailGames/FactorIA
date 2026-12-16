// foliage.paint_wind (M111.2c, docs/BIG_WORLDS_TERRAIN.md "Foliage commands"): paints the wind mask of a Foliage, a low resolution
// 8-bit greyscale PNG (one pixel per kFoliageWindMaskCell metres of the entity's local x/z plane, fa/scene/foliage.h) next to the
// instances file. 255 is the full wind, 0 still air; the renderer multiplies the wind-driven sway of every instance by the cell it
// stands in. The picture grows (about the entity's origin) to hold what is painted and is rewritten whole, the same bytes for the same
// calls.
#include <algorithm>
#include <cctype>
#include <cmath>
#include <format>
#include <utility>
#include <vector>

#include "authoring_internal.h"
#include "fa/core/capability.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/scene/foliage.h"

namespace fa {

namespace {

constexpr double kMinRadius = 0.5,
                 kMaxRadius = 200.0;  // metres: a stamp touches at most 200 x 200 cells, 512 stamps at most

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

[[noreturn]] void bad(const std::string& pointer, const std::string& what, const std::string& hint) {
    throw CommandError("invalid_argument", what + " (at " + pointer + ")", hint);
}

double number_at(const Json& v, const std::string& pointer, const char* what, double lo, double hi) {
    if (!v.is_number())
        bad(pointer, std::string("Expected a number (") + what + ")", "Write a plain number such as 5.");
    const double d = v.get<double>();
    if (!std::isfinite(d) || d < lo || d > hi)
        bad(pointer, std::format("{} is outside {} .. {}", d, lo, hi), "Use a value inside that range.");
    return d;
}

std::string write_target(const std::string& path) {
    auto r = fs::resolve_for_write(path, fs::WriteRoot::Project, caller_capabilities().has(Capability::WriteAnywhere));
    if (!r.ok()) {
        const std::string code(fs::path_error_code(r.error()));
        throw CommandError(code.empty() ? "invalid_argument" : code,
                           "'" + path + "' cannot be written: " + r.error().message,
                           "Use a path inside the project, such as scenes/main.forest.windmask.png. " + r.error().hint);
    }
    return fs::project_spelling(r.value());
}

// "scenes/main.forest.foliage" -> "scenes/main.forest.windmask.png"; any other name just gets ".windmask.png".
std::string default_mask_file(const std::string& instances) {
    std::string stem = instances;
    const std::string ext = ".foliage";
    if (stem.size() > ext.size()) {
        std::string tail = stem.substr(stem.size() - ext.size());
        for (char& c : tail) c = char(std::tolower(static_cast<unsigned char>(c)));
        if (tail == ext) stem.resize(stem.size() - ext.size());
    }
    return stem + ".windmask.png";
}

struct Mask {
    int w = 0, h = 0;
    std::vector<std::uint8_t> px;
};

Json do_paint_wind(Engine::Impl& I, const Json& a) {
    const Entity entity = need_entity(I.world, a, "entity");
    const std::string id = I.world.id_of(entity);
    Foliage* foliage = I.world.get<Foliage>(entity);
    if (!foliage)
        bad("/entity", "Entity '" + id + "' has no Foliage component",
            "Add it: scene.set_component {\"id\":\"" + id +
                "\",\"component\":\"Foliage\"}. Then foliage.scatter fills it.");

    const std::string mode = a.contains("mode") && a["mode"].is_string() ? a["mode"].get<std::string>() : "set";
    if (a.contains("mode") && !a["mode"].is_string())
        bad("/mode", "mode must be a string", "Use \"set\", \"add\" or \"clear\".");
    static const std::vector<std::string> modes = {"set", "add", "clear"};
    if (std::find(modes.begin(), modes.end(), mode) == modes.end())
        bad("/mode", "mode is '" + mode + "'. " + did_you_mean(mode, modes),
            "Use \"set\" (cells take `strength`), \"add\" (cells gain `strength`) or \"clear\" (cells go back to the "
            "full wind).");
    bool dryRun = false;
    if (a.contains("dryRun")) {
        if (!a["dryRun"].is_boolean()) bad("/dryRun", "dryRun must be true or false", "Pass true to only report.");
        dryRun = a["dryRun"].get<bool>();
    }
    if (a.contains("center") && a.contains("points"))
        bad("/points", "center and points are both given: they say the same thing",
            "Give center for one stamp, or points for several (a list of [x, z]), not both.");
    std::vector<std::pair<double, double>> centers;  // world metres
    if (a.contains("points")) {
        if (!a["points"].is_array() || a["points"].empty() || a["points"].size() > kMaxFoliagePaintPoints)
            bad("/points",
                "points must be a list of 1 to " + std::to_string(kMaxFoliagePaintPoints) +
                    " [x, z] pairs in world metres",
                "Example: [[10, 20], [12, 20]].");
        for (std::size_t i = 0; i < a["points"].size(); ++i) {
            const Json& p = a["points"][i];
            const std::string at = "/points/" + std::to_string(i);
            if (!p.is_array() || p.size() != 2) bad(at, "A point must be [x, z] in world metres", "Example: [10, 20].");
            centers.emplace_back(number_at(p[0], at + "/0", "point x in metres", -1e7, 1e7),
                                 number_at(p[1], at + "/1", "point z in metres", -1e7, 1e7));
        }
    } else {
        if (!a.contains("center") || !a["center"].is_array() || a["center"].size() != 2)
            bad("/center", "center must be [x, z] in world metres (or give `points`)", "Example: [10, 20].");
        centers.emplace_back(number_at(a["center"][0], "/center/0", "center x in metres", -1e7, 1e7),
                             number_at(a["center"][1], "/center/1", "center z in metres", -1e7, 1e7));
    }
    if (!a.contains("radius"))
        bad("/radius", "Missing number 'radius' (brush radius in metres)", "Example: \"radius\": 6.");
    const double radius = number_at(a["radius"], "/radius", "brush radius in metres", kMinRadius, kMaxRadius);
    double strength = 0.0;
    if (mode != "clear") {
        if (!a.contains("strength"))
            bad("/strength", "Missing number 'strength' (the wind 0..1 the cells get)",
                "0 = still air, 1 = the full wind. Example: \"strength\": 0.");
        strength = number_at(a["strength"], "/strength", "the wind 0..1", 0.0, 1.0);
    } else if (a.contains("strength")) {
        number_at(a["strength"], "/strength", "the wind 0..1", 0.0, 1.0);
    }

    if (foliage->instances.empty())
        bad("/entity", "Foliage '" + id + "' has no instances file, so there is no place to keep a wind mask next to",
            "Run foliage.scatter or foliage.paint first, or set Foliage.windMask to a .png path of your own.");
    const std::string file =
        write_target(foliage->windMask.empty() ? default_mask_file(foliage->instances) : foliage->windMask);

    // The stamps in the entity's local space (the mask belongs to the entity: it moves with it).
    const Mat4 inverse = I.world.world_matrix(entity).inverse();
    const Vec3 xAxis = inverse.transform_dir(Vec3{1, 0, 0}), zAxis = inverse.transform_dir(Vec3{0, 0, 1});
    const double scale = 0.5 * (length(xAxis) + length(zAxis));  // local metres per world metre (a uniform scale)
    if (!std::isfinite(scale) || scale <= 1e-9)
        bad("/entity",
            "The transform of '" + id + "' has a zero or invalid scale, so a world position has no place in its mask",
            "Give the Foliage entity a scale above 0 (the mask is kept in its local space).");
    struct Stamp {
        double x, z, r;
    };
    std::vector<Stamp> stamps;
    for (const auto& [wx, wz] : centers) {
        const Vec3 l = inverse.transform_point(Vec3{float(wx), 0.0f, float(wz)});
        if (!std::isfinite(l.x) || !std::isfinite(l.z))
            bad("/center",
                "The point [" + std::to_string(wx) + ", " + std::to_string(wz) + "] has no place in the mask of '" +
                    id + "'",
                "Check the entity's transform (a scale of 0 cannot be inverted).");
        stamps.push_back({double(l.x), double(l.z), radius * scale});
    }

    // The picture so far, if there is one.
    Mask mask;
    bool existed = false;
    if (fs::exists(file)) {
        auto img = load_image(file);
        if (!img.ok())
            throw CommandError("invalid_argument",
                               "The wind mask '" + file + "' cannot be read: " + img.error().message,
                               "Delete it, or fix it, or set Foliage.windMask to another path.");
        if (img->width > kFoliageWindMaskMaxSide || img->height > kFoliageWindMaskMaxSide)
            throw CommandError("invalid_argument",
                               std::format("The wind mask '{}' is {} x {} pixels, more than the {} x {} of a mask",
                                           file, img->width, img->height, kFoliageWindMaskMaxSide,
                                           kFoliageWindMaskMaxSide),
                               "Delete it and paint again.");
        existed = true;
        mask.w = img->width;
        mask.h = img->height;
        mask.px.resize(std::size_t(mask.w) * std::size_t(mask.h));
        for (std::size_t i = 0; i < mask.px.size(); ++i) mask.px[i] = img->rgba[i * 4];
    }

    // The cells a stamp touches, as cell numbers about the origin (cell c covers [c * cell, (c + 1) * cell)).
    const auto cells = [](double lo, double hi) {
        return std::pair<long long, long long>(static_cast<long long>(std::floor(lo / kFoliageWindMaskCell)),
                                               static_cast<long long>(std::floor(hi / kFoliageWindMaskCell)));
    };
    if (mode != "clear") {
        // Grow about the origin so that every stamp fits: a side is twice the farthest cell.
        long long halfX = (mask.w + 1) / 2, halfZ = (mask.h + 1) / 2;  // odd sides of a hand-made picture round up
        for (const Stamp& s : stamps) {
            const auto [x0, x1] = cells(s.x - s.r, s.x + s.r);
            const auto [z0, z1] = cells(s.z - s.r, s.z + s.r);
            halfX = std::max({halfX, -x0, x1 + 1});
            halfZ = std::max({halfZ, -z0, z1 + 1});
        }
        if (halfX * 2 > kFoliageWindMaskMaxSide || halfZ * 2 > kFoliageWindMaskMaxSide)
            bad("/center",
                std::format("A wind mask reaches {} m each way from the entity's origin and this brush is farther out",
                            kFoliageWindMaskMaxSide / 2 * int(kFoliageWindMaskCell)),
                "Move the Foliage entity's origin to the middle of the forest, or paint inside that area.");
        const int nw = int(halfX * 2), nh = int(halfZ * 2);
        if (nw != mask.w || nh != mask.h) {
            Mask grown;
            grown.w = nw;
            grown.h = nh;
            grown.px.assign(std::size_t(nw) * std::size_t(nh), 255);
            const int ox = int(halfX) - mask.w / 2,
                      oz = int(halfZ) - mask.h / 2;  // the reader's (i - w / 2) cell stays put
            for (int j = 0; j < mask.h; ++j)
                for (int i = 0; i < mask.w; ++i)
                    grown.px[std::size_t(j + oz) * std::size_t(nw) + std::size_t(i + ox)] =
                        mask.px[std::size_t(j) * std::size_t(mask.w) + std::size_t(i)];
            mask = std::move(grown);
        }
    }

    // Stamp: the cells whose centre is inside the circle. In order, so the same calls give the same bytes.
    std::uint64_t changed = 0;
    const std::uint8_t setValue = std::uint8_t(std::lround(strength * 255.0));
    for (const Stamp& s : stamps) {
        if (mask.px.empty()) break;
        const auto [x0, x1] = cells(s.x - s.r, s.x + s.r);
        const auto [z0, z1] = cells(s.z - s.r, s.z + s.r);
        for (long long cz = z0; cz <= z1; ++cz) {
            const long long j = cz + mask.h / 2;
            if (j < 0 || j >= mask.h) continue;
            for (long long cx = x0; cx <= x1; ++cx) {
                const long long i = cx + mask.w / 2;
                if (i < 0 || i >= mask.w) continue;
                const double px = (double(cx) + 0.5) * kFoliageWindMaskCell - s.x,
                             pz = (double(cz) + 0.5) * kFoliageWindMaskCell - s.z;
                if (px * px + pz * pz > s.r * s.r) continue;
                std::uint8_t& v = mask.px[std::size_t(j) * std::size_t(mask.w) + std::size_t(i)];
                const std::uint8_t before = v;
                if (mode == "set")
                    v = setValue;
                else if (mode == "add")
                    v = std::uint8_t(std::min<long>(255, long(v) + setValue));
                else
                    v = 255;
                if (v != before) ++changed;
            }
        }
    }

    Json res = Json::object({{"entity", id},
                             {"file", file},
                             {"mode", mode},
                             {"dryRun", dryRun},
                             {"cellMetres", kFoliageWindMaskCell},
                             {"width", mask.w},
                             {"height", mask.h},
                             {"cellsChanged", changed},
                             {"written", false}});
    if (dryRun) return res;
    if (mask.px.empty() || (!existed && changed == 0))
        return res;  // nothing to keep: no file for a brush that changed nothing
    if (existed && changed == 0 && foliage->windMask == file) return res;
    const auto png = encode_png_gray8(mask.w, mask.h, mask.px.data());
    if (auto w = fs::write_bytes(file, png.data(), png.size()); !w.ok())
        throw CommandError("write_failed", file + ": " + w.error().message,
                           w.error().hint.empty()
                               ? "Check that the folder is writable and the file is not open elsewhere."
                               : w.error().hint);
    foliage->windMask = file;
    I.world.bump_revision(entity);
    res["written"] = true;
    res["bytes"] = png.size();
    return res;
}

}  // namespace

void register_foliage_wind_commands(Engine&, Engine::Impl& I) {
    I.commands.add({"foliage.paint_wind",
                    "Paint where the wind blows on a Foliage: a low resolution mask the plants' sway is multiplied by.",
                    "Paints a circle (`center` [x, z] in world metres, or `points` for a stroke) of `radius` metres "
                    "into the wind mask of the "
                    "Foliage `entity`, a greyscale PNG with one pixel per 2 m of the entity's local x/z plane "
                    "(Foliage.windMask; written next to "
                    "the instances file when empty). mode `set` gives the cells `strength` (0 = still air, 1 = the "
                    "full wind), `add` adds it "
                    "(up to 1), `clear` puts them back to the full wind. The renderer multiplies the wind of each "
                    "instance (windStrength, "
                    "sceneWind, the branches and the leaves) by the cell it stands in. `dryRun` only reports. Example: "
                    "foliage.paint_wind "
                    "{\"entity\":\"forest\",\"center\":[10,20],\"radius\":8,\"strength\":0}. Docs: "
                    "docs/BIG_WORLDS_TERRAIN.md, \"Foliage "
                    "commands\"." FA_COMMAND_DETAILS "A cell is painted when its centre is inside the circle. The "
                                                     "picture grows about the entity's origin to hold the brush "
                    "(each side at most 1024 pixels, 2048 m); ground outside it has the full wind, so a new picture "
                    "starts at 1 everywhere. "
                    "There is no undo: the file is a plain PNG, keep it in version control. Same calls, same bytes. "
                    "Result: {entity, file, mode, "
                    "dryRun, cellMetres, width, height, cellsChanged, written, bytes}.",
                    parse_schema(R"({"type":"object","required":["entity","radius"],"properties":{
               "entity":{"type":"string","description":"Id or name of the entity with the Foliage component."},
               "center":{"type":"array","items":{"type":"number"},"minItems":2,"maxItems":2,"description":"World metres [x, z]. Give center or points, not both."},
               "points":{"type":"array","items":{"type":"array","items":{"type":"number"},"minItems":2,"maxItems":2},"minItems":1,"maxItems":512,"description":"Several stamps as world metres [[x, z], ...], at most 512."},
               "radius":{"type":"number","minimum":0.5,"maximum":200,"description":"Brush radius in metres."},
               "strength":{"type":"number","minimum":0,"maximum":1,"description":"The wind the cells get (set) or gain (add): 0 = still air, 1 = the full wind. Not needed for clear."},
               "mode":{"type":"string","enum":["set","add","clear"],"default":"set","description":"set, add or clear."},
               "dryRun":{"type":"boolean","default":false,"description":"Only report the cells that would change: nothing is written."}}})"),
                    false, "world"},
                   [&I](const Json& a) { return do_paint_wind(I, a); });
    declare_command_capabilities(I.commands, {{"foliage.paint_wind", capability_sets::edits_project()}});
}

}  // namespace fa
