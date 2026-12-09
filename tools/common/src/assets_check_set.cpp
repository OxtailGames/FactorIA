// assets.check_set: the kit view of assets.check_art. Many pictures that are meant to look like one set (a tileset, the
// props of a level, the frames of a character) are measured once each and compared with the KIT: the pictures that break
// what the kit shares are named, one finding each with the fix. Three things are checked: the palette (colours that no other
// picture of the kit uses, or off the style's palette), the texel density (texture pixels per world unit, against the median
// of the kit) and the scale (a picture much bigger or smaller than its kind). It writes no picture; assets.check_art shows
// the pictures themselves. docs/assets/ASSETS_REVIEW.md, "Checking a kit: assets.check_set".
#include <algorithm>
#include <cmath>
#include <format>
#include <map>
#include <set>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/strings.h"
#include "fa/tooling/art_check.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kCommand = "assets.check_set";
constexpr std::size_t kMinAssets = 3, kMaxAssets = 300;  // a work count, never a time

constexpr double kDensityOk = 1.15, kDensityWarn = 1.5;  // ratio to the kit's median density (the same as set.density)
constexpr double kScaleOk = 2.0, kScaleWarn = 4.0;       // ratio to the median size of the kind
constexpr double kSharedColourDistance = 24;  // colours this close count as the same colour (set.paletteSpread)
constexpr double kUnsharedOk = 0.6, kUnsharedWarn = 0.9;  // share of pixels with a colour no other picture has

double round4(double v) { return std::round(v * 10000.0) / 10000.0; }
std::string num(double v) { return std::format("{:.3g}", v); }

double median_of(std::vector<double> v) {
    if (v.empty()) return 0;
    std::sort(v.begin(), v.end());
    const std::size_t n = v.size();
    return n % 2 ? v[n / 2] : (v[n / 2 - 1] + v[n / 2]) / 2;
}

Verdict ratio_verdict(double ratio, double ok, double warn) {
    return ratio <= ok ? Verdict::Ok : ratio <= warn ? Verdict::Warn : Verdict::Fail;
}

struct KitAsset {
    std::string path;
    ArtMeasure measure;
    std::vector<const TextureUse*> uses;
    double density =
        0;  // texture pixels per world unit, the median of the scenes' uses (0 = not drawn at a fixed scale)
    double worldSize = 0;  // the longer side in world units, the median of the scenes' uses (0 = not drawn)
    double pixelSize = 0;  // the longer side of the picture (of one cell of a sheet) in texture pixels
    std::string folder;    // its kind: the folder it lives in
    std::vector<ArtRule> styleRules;
};

struct Finding {
    std::string path;  // empty for a finding about the whole kit
    std::string rule;
    Verdict verdict = Verdict::Ok;
    double value = 0, kit = 0;  // what was measured and what the kit has (its median, or the limit)
    std::string message, hint;
};

bool is_picture(const std::string& name) {
    const std::string ext = to_lower(fs::extension(name));
    return ext == ".png" || ext == ".jpg" || ext == ".jpeg" || ext == ".tga" || ext == ".bmp";
}

std::string folder_of(const std::string& path) {
    const auto slash = path.find_last_of('/');
    return slash == std::string::npos ? std::string() : path.substr(0, slash);
}

struct CellKey {
    int r, g, b;
    bool operator<(const CellKey& o) const { return std::tie(r, g, b) < std::tie(o.r, o.g, o.b); }
};
struct Entry {
    std::uint8_t r, g, b;
    std::size_t owner;
};

// The share of each picture's pixels with a colour that no other picture has (within kSharedColourDistance). Colours go into a
// grid whose cells are as wide as the distance, so a colour only meets the entries of its 27 neighbour cells.
std::vector<double> unshared_shares(const std::vector<KitAsset>& assets) {
    const int cell = int(kSharedColourDistance);
    auto key = [&](const ArtColour& c) { return CellKey{c.r / cell, c.g / cell, c.b / cell}; };
    std::map<CellKey, std::vector<Entry>> grid;
    for (std::size_t i = 0; i < assets.size(); ++i)
        for (const ArtColour& c : assets[i].measure.colours) grid[key(c)].push_back({c.r, c.g, c.b, i});
    std::vector<double> out(assets.size(), 0.0);
    for (std::size_t i = 0; i < assets.size(); ++i) {
        std::uint64_t total = 0, alone = 0;
        for (const ArtColour& c : assets[i].measure.colours) {
            total += c.count;
            const CellKey k = key(c);
            bool shared = false;
            for (int dr = -1; dr <= 1 && !shared; ++dr)
                for (int dg = -1; dg <= 1 && !shared; ++dg)
                    for (int db = -1; db <= 1 && !shared; ++db) {
                        const auto it = grid.find({k.r + dr, k.g + dg, k.b + db});
                        if (it == grid.end()) continue;
                        for (const Entry& e : it->second) {
                            if (e.owner == i) continue;
                            const double x = double(c.r) - e.r, y = double(c.g) - e.g, z = double(c.b) - e.b;
                            if (x * x + y * y + z * z <= kSharedColourDistance * kSharedColourDistance) {
                                shared = true;
                                break;
                            }
                        }
                    }
            if (!shared) alone += c.count;
        }
        out[i] = total > 0 ? double(alone) / double(total) : 0.0;
    }
    return out;
}

Json check_set(const std::string& projectDir, const Json& a) {
    if (!a.is_object())
        fail("invalid_argument", "assets.check_set expects an object.", "Pass {\"folder\": \"assets/tiles\"}.");
    check_arg_keys(kCommand, a, "", {"paths", "folder", "style"});
    if (a.contains("paths") == a.contains("folder"))
        fail("invalid_argument",
             "Pass exactly one of `paths` (the pictures of the kit) and `folder` (every picture under it).",
             "Use {\"folder\": \"assets/tiles\"} or {\"paths\": [\"assets/a.png\", \"assets/b.png\", "
             "\"assets/c.png\"]}.");
    const bool applyStyle = tooling_detail::arg_bool(a, "style", true);
    const ImportLimits limits = project_import_limits(projectDir);
    const std::string source = a.contains("folder") ? "folder" : "paths";

    std::vector<std::string> paths;
    Json notes = Json::array();
    if (a.contains("folder")) {
        if (!a["folder"].is_string())
            arg_error(kCommand, "/folder", "expected a project-relative folder path", "Use \"assets/tiles\".");
        const std::string given = a["folder"].get<std::string>();
        auto folder = fs::normalize_checked(given);
        if (!folder.ok() || folder->empty())
            arg_error(kCommand, "/folder", "invalid folder '" + given + "'",
                      "Use a project-relative folder such as \"assets/tiles\".");
        const stdfs::path dir = project_file(projectDir, *folder);
        std::error_code ec;
        if (!stdfs::is_directory(dir, ec))
            fail("not_found", "The folder '" + *folder + "' does not exist.",
                 "Use assets.list to find the folder of the kit.");
        for (stdfs::recursive_directory_iterator it(dir, ec), end; !ec && it != end; it.increment(ec)) {
            if (!it->is_regular_file(ec) || !is_picture(it->path().filename().generic_string())) continue;
            const std::string rel = *folder + "/" + it->path().lexically_relative(dir).generic_string();
            // a link that leads out of the project is not a picture of the kit
            if (auto inside = resolve_project_path(projectDir, rel); !inside.ok()) {
                notes.push_back("'" + rel + "' was left out: " + inside.error().message);
                continue;
            }
            paths.push_back(rel);
            if (paths.size() > kMaxAssets)
                arg_error(kCommand, "/folder", std::format("'{}' holds more than {} pictures", *folder, kMaxAssets),
                          "Check one kit at a time: pass the subfolder of the kit.");
        }
        std::sort(paths.begin(), paths.end());
    } else {
        const Json& list = a["paths"];
        if (!list.is_array() || list.empty() || list.size() > kMaxAssets)
            arg_error(kCommand, "/paths",
                      std::format("expected a list of {} to {} picture paths", kMinAssets, kMaxAssets),
                      "Pass {\"paths\": [\"assets/a.png\", \"assets/b.png\", \"assets/c.png\"]}.");
        for (std::size_t i = 0; i < list.size(); ++i) {
            if (!list[i].is_string())
                arg_error(kCommand, "/paths/" + std::to_string(i), "expected a path string",
                          "Use project-relative paths such as \"assets/hero.png\".");
            const std::string given = list[i].get<std::string>();
            auto norm = fs::normalize_checked(given);
            if (!norm.ok() || norm->empty())
                arg_error(kCommand, "/paths/" + std::to_string(i), "invalid path '" + given + "'",
                          "Use project-relative paths such as \"assets/hero.png\".");
            std::error_code ec;
            if (!stdfs::is_regular_file(project_file(projectDir, *norm), ec))
                arg_error(kCommand, "/paths/" + std::to_string(i), "'" + *norm + "' does not exist",
                          "Use assets.list to see the pictures of the project.");
            if (std::find(paths.begin(), paths.end(), *norm) == paths.end()) paths.push_back(*norm);
        }
    }
    if (paths.size() < kMinAssets)
        fail("invalid_argument",
             std::format("A kit needs at least {} pictures to have a median to compare with; got {}.", kMinAssets,
                         paths.size()),
             "Add the other pictures of the kit, or compare two pictures with assets.check_art {\"paths\": [...]}.");

    ProjectRootGuard root(projectDir);
    StyleParse styleParse;
    if (applyStyle) styleParse = load_style_guide(projectDir);
    const StyleGuide& style = styleParse.guide;
    const bool stylePalette = applyStyle && style.palette.has_value();
    const Json manifest = assets::manifest();
    const ProjectArtUse project = scan_art_use(projectDir);

    std::vector<KitAsset> kit;
    for (const std::string& rel : paths) {
        KitAsset k;
        k.path = rel;
        auto measure = measure_art_file(projectDir, rel, nullptr, &limits);
        if (!measure.ok()) {
            // `paths` names the pictures of the kit, so one that cannot be read is an error; a folder holds whatever is in it
            if (source == "paths")
                fail("invalid_argument", "'" + rel + "': " + measure.error().message, measure.error().hint);
            notes.push_back("'" + rel + "' was left out, it cannot be read: " + measure.error().message);
            continue;
        }
        k.measure = std::move(*measure);
        k.uses = project.of(rel);
        k.density = median_texels_per_unit(k.uses);
        std::vector<double> sizes;
        for (const TextureUse* u : k.uses)
            if (!u->screenSpace && !u->stretched && std::max(u->world[0], u->world[1]) > 0)
                sizes.push_back(std::max(u->world[0], u->world[1]));
        k.worldSize = median_of(sizes);
        k.pixelSize = double(std::max(k.measure.cellWidth > 0 ? k.measure.cellWidth : k.measure.width,
                                      k.measure.cellHeight > 0 ? k.measure.cellHeight : k.measure.height));
        k.folder = folder_of(rel);
        kit.push_back(std::move(k));
    }

    if (kit.size() < kMinAssets) {
        std::string why;
        for (std::size_t i = 0; i < notes.size() && i < 3; ++i) why += " " + notes[i].get<std::string>();
        fail("invalid_argument",
             std::format("A kit needs at least {} pictures to have a median to compare with; {} of the {} found could "
                         "be used.{}",
                         kMinAssets, kit.size(), paths.size(), why),
             "Fix or remove the pictures that cannot be read, or pass the readable ones in `paths`.");
    }

    std::vector<Finding> findings;
    Json kitJson = Json::object({{"assets", int(kit.size())}, {"source", source}});

    // ---- palette ----
    if (stylePalette) {
        // The style's palette is the kit's palette: each picture is judged against it, with the numbers of project.validate.
        for (KitAsset& k : kit) {
            std::vector<ArtRule> rules = evaluate_style_rules(k.measure, style, k.uses);
            std::vector<StyleSkip> skipped;
            std::string roleSource;
            const std::string role = style_role_of(manifest, style, k.path, &roleSource);
            apply_style_scope(style, k.path, role, roleSource, rules, skipped);
            for (const ArtRule& r : rules)
                if (r.rule == "palette.offShare" && r.verdict != Verdict::Ok)
                    findings.push_back({k.path, "palette.offShare", r.verdict, round4(r.value), round4(r.threshold),
                                        r.message, r.hint});
        }
        kitJson["palette"] = Json::object({{"source", "style"}, {"colours", int(style.palette->size())}});
    } else {
        const std::vector<double> shares = unshared_shares(kit);
        const double medianShare = median_of(shares);
        kitJson["palette"] = Json::object({{"source", "kit"}, {"medianUnsharedShare", round4(medianShare)}});
        if (medianShare > kUnsharedOk)
            findings.push_back(
                {"", "palette.kit", Verdict::Warn, round4(medianShare), kUnsharedOk,
                 std::format(
                     "More than half of the kit's pictures have most of their pixels in colours no other picture "
                     "uses (the median is {}%): the kit has no shared palette.",
                     num(medianShare * 100)),
                 "Give the kit one palette: write it in assets.json style.palette (image.palette.generate makes one) "
                 "and recolour the pictures with it."});
        for (std::size_t i = 0; i < kit.size(); ++i) {
            if (medianShare > kUnsharedOk) break;
            const Verdict v = ratio_verdict(shares[i], kUnsharedOk, kUnsharedWarn);
            if (v == Verdict::Ok) continue;
            findings.push_back(
                {kit[i].path, "palette.unshared", v, round4(shares[i]), kUnsharedOk,
                 std::format("{}% of the pixels of {} have a colour (within {}) that no other picture of the kit uses; "
                             "the kit's median is {}%.",
                             num(shares[i] * 100), kit[i].path, num(kSharedColourDistance), num(medianShare * 100)),
                 "Recolour it with the kit's colours (image.remap_palette with the palette of its neighbours), or "
                 "write "
                 "the palette in assets.json style.palette and regenerate it (assets.generate_image applies it)."});
        }
    }
    // ---- texel density ----
    {
        std::vector<double> dens;
        std::size_t unknown = 0;
        for (const KitAsset& k : kit) (k.density > 0 ? dens.push_back(k.density) : void(++unknown));
        if (dens.size() >= kMinAssets) {
            const double med = median_of(dens);
            for (const KitAsset& k : kit) {
                if (k.density <= 0) continue;
                const double ratio = std::max(k.density / med, med / k.density);
                const Verdict v = ratio_verdict(ratio, kDensityOk, kDensityWarn);
                if (v == Verdict::Ok) continue;
                const bool denser = k.density > med;
                findings.push_back(
                    {k.path, "density", v, round4(k.density), round4(med),
                     std::format("The scenes draw {} at {} texture pixels per world unit; the kit's median is {} (a "
                                 "ratio of {}): it is drawn {} than its neighbours.",
                                 k.path, num(k.density), num(med), num(ratio), denser ? "sharper" : "coarser"),
                     std::format("Draw it at one density: change Sprite.size of {} (scene.set_component) so it has {} "
                                 "texture pixels per unit, or redraw the texture at {}x its size.",
                                 k.path, num(med), num(med / k.density))});
            }
            kitJson["density"] = Json::object({{"medianTexelsPerUnit", round4(med)}, {"measured", int(dens.size())}});
        } else {
            kitJson["density"] = Json::object({{"measured", int(dens.size())}});
        }
        if (dens.size() > 0 && dens.size() < kMinAssets)
            notes.push_back(
                std::format("Only {} of {} pictures are drawn by a scene at a fixed scale; the kit's density "
                            "is judged from {} such pictures or more, so it is not.",
                            dens.size(), kit.size(), kMinAssets));
        if (unknown > 0)
            notes.push_back(std::format("{} of {} pictures are not drawn by any scene at a fixed scale, so their "
                                        "density is not judged.",
                                        unknown, kit.size()));
    }

    // ---- scale: against the pictures of the same kind (folder) and unit (world units when a scene draws it, else pixels) ----
    {
        std::map<std::pair<bool, std::string>, std::vector<std::size_t>> byKind;  // (inWorld, folder)
        std::map<bool, std::vector<std::size_t>> byUnit;
        for (std::size_t i = 0; i < kit.size(); ++i) {
            const bool world = kit[i].worldSize > 0;
            byKind[{world, kit[i].folder}].push_back(i);
            byUnit[world].push_back(i);
        }
        auto size_of = [&](std::size_t i) { return kit[i].worldSize > 0 ? kit[i].worldSize : kit[i].pixelSize; };
        std::size_t judged = 0;
        for (const auto& [kind, members] : byKind) {
            const bool world = kind.first;
            const std::vector<std::size_t>& group = members.size() >= kMinAssets ? members : byUnit[world];
            if (group.size() < kMinAssets) continue;
            std::vector<double> sizes;
            for (std::size_t i : group) sizes.push_back(size_of(i));
            const double med = median_of(sizes);
            if (med <= 0) continue;
            for (std::size_t i : members) {
                const double s = size_of(i);
                if (s <= 0) continue;
                ++judged;
                const double ratio = std::max(s / med, med / s);
                const Verdict v = ratio_verdict(ratio, kScaleOk, kScaleWarn);
                if (v == Verdict::Ok) continue;
                const bool bigger = s > med;
                const std::string unit = world ? "world units" : "texture pixels";
                findings.push_back(
                    {kit[i].path, "scale", v, round4(s), round4(med),
                     std::format("{} is {} {} on its longer side, {} than the median {} of its kind ({}): {}x {}.",
                                 kit[i].path, num(s), unit, bigger ? "bigger" : "smaller", num(med),
                                 members.size() >= kMinAssets ? (kit[i].folder.empty() ? "the kit" : kit[i].folder)
                                                              : "the kit",
                                 num(ratio), bigger ? "too big" : "too small"),
                     world
                         ? std::format("Change Sprite.size of {} (scene.set_component) to about {} units, or move it "
                                       "to the folder of its own kind if it is not part of this kit.",
                                       kit[i].path, num(med))
                         : std::format("Redraw or resize {} to about {} px on its longer side (image.resize), or move "
                                       "it out of the kit if it is a different kind of picture.",
                                       kit[i].path, num(med))});
            }
        }
        kitJson["scale"] = Json::object({{"judged", int(judged)}});
    }

    std::stable_sort(findings.begin(), findings.end(), [](const Finding& l, const Finding& r) {
        if (l.verdict != r.verdict) return int(l.verdict) > int(r.verdict);
        return std::tie(l.path, l.rule) < std::tie(r.path, r.rule);
    });
    Verdict overall = Verdict::Ok;
    int counts[3] = {0, 0, 0};
    Json list = Json::array();
    std::set<std::string> flagged;
    for (const Finding& f : findings) {
        overall = worse(overall, f.verdict);
        ++counts[int(f.verdict)];
        if (!f.path.empty()) flagged.insert(f.path);
        Json j =
            Json::object({{"rule", f.rule}, {"verdict", verdict_name(f.verdict)}, {"value", f.value}, {"kit", f.kit}});
        if (!f.path.empty()) j["path"] = f.path;
        j["message"] = f.message;
        j["hint"] = f.hint;
        list.push_back(j);
    }
    kitJson["flagged"] = int(flagged.size());
    Json result = Json::object({{"verdict", verdict_name(overall)},
                                {"counts", Json::object({{"warn", counts[1]}, {"fail", counts[2]}})},
                                {"kit", kitJson},
                                {"findings", list}});
    if (!notes.empty()) result["notes"] = notes;
    if (applyStyle && !styleParse.problems.empty()) {
        Json pj = Json::array();
        for (const StyleProblem& p : styleParse.problems)
            pj.push_back(Json::object({{"pointer", p.pointer}, {"message", p.message}, {"hint", p.hint}}));
        result["styleProblems"] = pj;
    }
    Json steps = Json::array();
    if (overall != Verdict::Ok)
        steps.push_back("Fix the findings (each has a `hint`), then run assets.check_set again. See a flagged picture "
                        "beside the others with assets.check_art {\"paths\": [...]}.");
    else
        steps.push_back("The kit holds together: palette, density and scale are within the limits.");
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

void register_check_set_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.summary = "Check the pictures of one kit (a tileset, the props of a level) against each other: the ones that "
                   "break the kit's palette, texel density or scale, named against the kit's median with the fix.";
    info.description =
        "Measures every picture of a kit (`folder`, every picture under it, or `paths`; 3 to 300) and returns "
        "`findings`, one line per picture and rule that breaks what the kit shares, each with `value`, `kit` (the "
        "median or the limit it is compared with), `verdict` (warn or fail), the `message` and the `hint` that "
        "fixes it. Example: {\"folder\":\"assets/tiles\"}." FA_COMMAND_DETAILS
        "Palette: when assets.json style.palette is set, the share of pixels off that palette "
        "(palette.offShare, the number project.validate warns about); else the share of a picture's pixels with a "
        "colour no other picture of the kit has (palette.unshared; if most of the kit does not share a colour "
        "that is one kit-level finding, palette.kit). Density: the texture pixels per world unit the scenes draw "
        "a picture at, against the median of the pictures the scenes draw (ratio over 1.15 warns, over 1.5 "
        "fails). Scale: the longer side, in world units when a scene draws it else in texture pixels, against "
        "the median of its folder (its kind; the whole kit when the folder has fewer than 3): over 2x warns, over "
        "4x fails. It writes no picture and no project file (the measurements are cached in .factoria/art-cache); "
        "assets.check_art shows the pictures themselves and checks up to 12 of them in depth.";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"additionalProperties", false},
         {"properties",
          Json::object(
              {{"folder", Json::object({{"type", "string"},
                                        {"x-fa-path", "read"},
                                        {"description", "Project-relative folder of the kit: every picture under it "
                                                        "(subfolders too) is checked. Give this or `paths`."}})},
               {"paths", Json::object({{"type", "array"},
                                       {"minItems", int(kMinAssets)},
                                       {"maxItems", int(kMaxAssets)},
                                       {"items", Json::object({{"type", "string"}, {"x-fa-path", "read"}})},
                                       {"description", "The pictures of the kit, project-relative (3 to 300). Give "
                                                       "this or `folder`."}})},
               {"style",
                Json::object({{"type", "boolean"},
                              {"default", true},
                              {"description", "Judge the palette against assets.json style.palette when it "
                                              "is set. False compares the pictures with each other only."}})}})}});
    registry.add(info, [projectDir](const Json& args) { return check_set(projectDir, args); });
    // Capabilities (capability.h): like assets.check_art, it keeps its measurements in .factoria/art-cache (state); no project file changes.
    declare_command_capabilities(registry, {{kCommand, capability_sets::changes_state()}});
}

}  // namespace fa::assets_detail
