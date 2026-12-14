// kit.check and the *.kit.json check of project.validate (docs/animation/ANIMATION_KITS.md, "Commands"): the one list of problems
// of a kit file, with the JSON pointer of the item and what to do.
#include <algorithm>
#include <cstdlib>
#include <format>
#include <functional>
#include <map>
#include <set>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/strings.h"
#include "fa/scene/character_kit.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

std::string esc(const std::string& key) {
    std::string out;
    for (char c : key) {
        if (c == '~')
            out += "~0";
        else if (c == '/')
            out += "~1";
        else
            out += c;
    }
    return out;
}

// Is any pixel of `img` that is not grey and not made of the colours of one ramp of `item`? Then the lightness recolour gives odd colours.
bool art_not_recolourable(const Image& img, const KitItem& item) {
    const std::size_t n = std::size_t(img.width) * std::size_t(img.height);
    bool grey = true;
    for (std::size_t i = 0; i < n && grey; ++i) {
        const std::uint8_t* p = &img.rgba[i * 4];
        if (p[3] == 0) continue;
        const int hi = std::max({p[0], p[1], p[2]}), lo = std::min({p[0], p[1], p[2]});
        if (hi - lo > 12) grey = false;
    }
    if (grey) return false;
    for (const KitRamp& ramp : item.ramps) {
        bool inRamp = true;
        for (std::size_t i = 0; i < n && inRamp; ++i) {
            const std::uint8_t* p = &img.rgba[i * 4];
            if (p[3] == 0) continue;
            bool near = false;
            for (const auto& c : ramp.colors)
                if (std::abs(int(c[0]) - p[0]) <= 24 && std::abs(int(c[1]) - p[1]) <= 24 &&
                    std::abs(int(c[2]) - p[2]) <= 24) {
                    near = true;
                    break;
                }
            inRamp = near;
        }
        if (inRamp) return false;
    }
    return true;
}

struct Cell {
    int columns = 0, rows = 0, w = 0, h = 0, frames = 0, padding = 0;
};
Cell cell_of(const assets::Sheet& s, const Image& img) {
    Cell c;
    c.columns = s.columns;
    c.rows = s.rows;
    c.w = s.frameWidth > 0 ? s.frameWidth : img.width / std::max(1, s.columns);
    c.h = s.frameHeight > 0 ? s.frameHeight : img.height / std::max(1, s.rows);
    c.frames = s.frames > 0 ? s.frames : s.columns * s.rows;
    c.padding = s.padding;
    return c;
}

std::string frame_range(int a, int b) {
    return a == b ? std::format("frame {}", a) : std::format("frames {}-{}", a, b);
}

void collect_bones(const Json& node, std::set<std::string>& out) {
    if (!node.is_object()) return;
    if (node.contains("name") && node["name"].is_string() && node.contains("components") &&
        node["components"].is_object() && node["components"].contains("Bone2D"))
        out.insert(node["name"].get<std::string>());
    if (node.contains("children") && node["children"].is_array())
        for (const Json& c : node["children"]) collect_bones(c, out);
}

}  // namespace

KitReport check_kit(const std::string& projectDir, const std::string& rel) {
    KitReport rep;
    auto kitFile = resolve_project_path(projectDir, rel);
    auto text = kitFile.ok() ? tooling_detail::read_file(*kitFile) : std::nullopt;
    if (!text) {
        rep.problems.push_back({"", std::format("The kit file '{}' cannot be read.", rel),
                                "Check that it exists (assets.list) and its permissions."});
        return rep;
    }
    auto json = parse_json(*text, rel);
    if (!json.ok()) {
        rep.problems.push_back({"", json.error().message, "Fix the JSON syntax of the kit."});
        return rep;
    }
    std::vector<KitIssue> issues;
    auto parsed = parse_kit(*json, rel, &issues);
    if (!parsed.ok()) {
        rep.problems = issues;
        if (rep.problems.empty()) rep.problems.push_back({"", parsed.error().message, parsed.error().hint});
        return rep;
    }
    rep.doc = *parsed;
    const KitDoc& kit = *rep.doc;
    ProjectRootGuard root(projectDir);
    const ImportLimits limits = project_import_limits(projectDir);
    // A path that is absolute or leaves the project is a problem of the kit, never a crash.
    auto path_ok = [&](const std::string& ptr, const std::string& p) {
        auto norm = fs::normalize_checked(p);
        if (norm.ok() && resolve_project_path(projectDir, *norm).ok()) return true;
        rep.problems.push_back({ptr, std::format("The path '{}' is not inside the project.", p),
                                "Use a path relative to the project, e.g. assets/hero.png."});
        return false;
    };
    auto exists = [&](const std::string& p) {
        std::error_code ec;
        auto norm = fs::normalize_checked(p);
        if (!norm.ok()) return false;
        auto file = resolve_project_path(projectDir, *norm);
        return file.ok() && stdfs::is_regular_file(*file, ec);
    };
    auto load = [&](const std::string& p) -> std::optional<Image> {
        auto file = resolve_project_path(projectDir, p);
        if (!file.ok()) return std::nullopt;
        auto img = load_image(*file, limits);
        if (!img.ok()) return std::nullopt;
        return std::move(*img);
    };

    if (kit.mode == KitMode::Frames) {
        std::shared_ptr<const assets::Sheet> base = assets::sheet(kit.sheet);
        std::optional<Image> baseImg;
        if (!path_ok("/sheet", kit.sheet)) {
        } else if (!exists(kit.sheet))
            rep.problems.push_back({"/sheet", std::format("The base sheet '{}' does not exist.", kit.sheet),
                                    "Draw or import it, or change `sheet` to the picture of the base body."});
        else {
            baseImg = load(kit.sheet);
            if (!baseImg)
                rep.problems.push_back(
                    {"/sheet", std::format("The base sheet '{}' is not a readable picture.", kit.sheet), "Use a PNG."});
            else if (!base)
                rep.problems.push_back(
                    {"/sheet",
                     std::format("The base sheet '{}' has no `sheet` entry in assets.json, so the kit has no grid and "
                                 "no clips.",
                                 kit.sheet),
                     "Run assets.slice_sheet on it first."});
        }
        for (std::size_t i = 0; i < kit.items.size(); ++i) {
            const KitItem& item = kit.items[i];
            const std::string ptr = "/items/" + std::to_string(i) + "/sheet";
            if (!path_ok(ptr, item.sheet)) continue;
            if (!exists(item.sheet)) {
                rep.problems.push_back(
                    {ptr, std::format("Item '{}': the picture '{}' does not exist.", item.id, item.sheet),
                     "Draw or import it with the grid and clips of the base sheet, or fix the path."});
                continue;
            }
            auto img = load(item.sheet);
            if (!img) {
                rep.problems.push_back({ptr,
                                        std::format("Item '{}': '{}' is not a readable picture.", item.id, item.sheet),
                                        "Use a PNG."});
                continue;
            }
            if (!item.ramps.empty() && art_not_recolourable(*img, item))
                rep.warnings.push_back(
                    {ptr,
                     std::format("Item '{}' offers colour ramps but '{}' is neither grey nor in the colours of one of "
                                 "its ramps: the recolour by lightness will give odd colours.",
                                 item.id, item.sheet),
                     "Draw the item in greys, or in the tones of one of its ramps, so the shading survives the "
                     "change."});
            if (!base || !baseImg || item.sheet == kit.sheet) continue;
            std::shared_ptr<const assets::Sheet> own = assets::sheet(item.sheet);
            if (!own) {
                rep.problems.push_back(
                    {ptr,
                     std::format("Item '{}': '{}' has no `sheet` entry in assets.json, so it has no grid and no clips.",
                                 item.id, item.sheet),
                     "Give it the grid and the clips of the base sheet (assets.slice_sheet)."});
                continue;
            }
            const Cell b = cell_of(*base, *baseImg), c = cell_of(*own, *img);
            if (b.columns != c.columns || b.rows != c.rows || b.w != c.w || b.h != c.h || b.padding != c.padding) {
                rep.problems.push_back(
                    {ptr,
                     std::format(
                         "Item '{}': the grid of '{}' is {}x{} cells of {}x{} px, the base sheet's is {}x{} cells of "
                         "{}x{} px.",
                         item.id, item.sheet, c.columns, c.rows, c.w, c.h, b.columns, b.rows, b.w, b.h),
                     "Every item must have the grid of the base sheet: redraw it on that grid and slice it again."});
                continue;
            }
            if (img->width != baseImg->width || img->height != baseImg->height) {
                rep.problems.push_back({ptr,
                                        std::format("Item '{}': '{}' is {}x{} px, the base sheet '{}' is {}x{} px, so "
                                                    "kit.compose cannot stack them.",
                                                    item.id, item.sheet, img->width, img->height, kit.sheet,
                                                    baseImg->width, baseImg->height),
                                        "Redraw the item on a canvas of the base sheet's size."});
                continue;
            }
            if (c.frames < b.frames)
                rep.problems.push_back(
                    {ptr,
                     std::format("Item '{}': '{}' has {} frames, the base sheet has {}: {} are missing.", item.id,
                                 item.sheet, c.frames, b.frames, frame_range(c.frames, b.frames - 1)),
                     "Draw the missing frames of the item."});
            for (const assets::SheetClip& bc : base->clips) {
                const assets::SheetClip* oc = own->find(bc.name);
                if (!oc)
                    rep.problems.push_back(
                        {ptr,
                         std::format("Item '{}': '{}' has no clip '{}' ({} of the base sheet).", item.id, item.sheet,
                                     bc.name, frame_range(bc.firstFrame, bc.lastFrame)),
                         "Add the clip to the `sheet` entry of the item in assets.json, with the same frames."});
                else if (oc->firstFrame != bc.firstFrame || oc->lastFrame != bc.lastFrame)
                    rep.problems.push_back(
                        {ptr,
                         std::format("Item '{}': clip '{}' of '{}' is {}, the base sheet's is {}.", item.id, bc.name,
                                     item.sheet, frame_range(oc->firstFrame, oc->lastFrame),
                                     frame_range(bc.firstFrame, bc.lastFrame)),
                         "Give the clip the frames of the base sheet's, so every item plays the same animation."});
            }
        }
    } else {
        std::set<std::string> bones;
        bool rigOk = false;
        const bool rigPathOk = path_ok("/rig", kit.rig);
        std::optional<std::string> text2;
        if (rigPathOk) {
            auto rigFile = resolve_project_path(projectDir, *fs::normalize_checked(kit.rig));
            if (rigFile.ok()) text2 = tooling_detail::read_file(*rigFile);
        }
        if (text2) {
            auto pj = parse_json(*text2, kit.rig);
            if (pj.ok() && pj->is_object() && pj->contains("entity")) {
                collect_bones((*pj)["entity"], bones);
                rigOk = true;
            }
        }
        if (!rigOk && rigPathOk)
            rep.problems.push_back({"/rig",
                                    std::format("The rig prefab '{}' does not exist or is not a prefab.", kit.rig),
                                    "Make it with rig2d.create, or change `rig`."});
        const std::vector<std::string> names(bones.begin(), bones.end());
        // the size of every picture of a bone: kit.compose stacks the layers of one bone in one picture, so two items of
        // different slots that dress the same bone must have pictures of one size
        struct Seen {
            const KitItem* item;
            std::string image;
            int width, height;
        };
        std::map<std::string, std::vector<Seen>> seen;
        for (std::size_t i = 0; i < kit.items.size(); ++i) {
            const KitItem& item = kit.items[i];
            for (const auto& [bone, image] : item.parts) {
                const std::string ptr = "/items/" + std::to_string(i) + "/parts/" + esc(bone);
                if (rigOk && !bones.count(bone))
                    rep.problems.push_back(
                        {ptr, std::format("Item '{}': '{}' is not a bone of '{}'.", item.id, bone, kit.rig),
                         names.empty() ? "The prefab has no bone."
                                       : did_you_mean(bone, names) + " Bones: " + join(names, ", ") + "."});
                if (!path_ok(ptr, image)) continue;
                if (!exists(image))
                    rep.problems.push_back(
                        {ptr,
                         std::format("Item '{}': the picture '{}' of bone '{}' does not exist.", item.id, image, bone),
                         "Draw or import it, or fix the path."});
                else if (auto norm = fs::normalize_checked(image); norm.ok()) {
                    if (auto img = load(*norm)) {
                        for (const Seen& other : seen[bone])
                            if (other.item->slot != item.slot &&
                                (other.width != img->width || other.height != img->height)) {
                                rep.problems.push_back(
                                    {ptr,
                                     std::format(
                                         "Item '{}': the picture '{}' of bone '{}' is {}x{} px, but '{}' ('{}') "
                                         "is {}x{} px: kit.compose cannot stack them on one bone.",
                                         item.id, image, bone, img->width, img->height, other.item->id, other.image,
                                         other.width, other.height),
                                     "Draw every picture of a bone on a canvas of the same size."});
                                break;
                            }
                        seen[bone].push_back({&item, image, img->width, img->height});
                    }
                }
            }
        }
    }
    return rep;
}

Json kit_issues_json(const std::vector<KitIssue>& v) {
    Json a = Json::array();
    for (const KitIssue& i : v)
        a.push_back(Json::object({{"pointer", i.pointer}, {"message", i.message}, {"hint", i.hint}}));
    return a;
}

void check_kit_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                         std::vector<ValidationIssue>& warnings) {
    std::vector<std::string> files;
    std::error_code ec;
    const stdfs::path root = stdfs::path(projectDir);
    if (!stdfs::is_directory(root, ec)) return;
    for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end; it.increment(ec)) {
        const bool topBuild = it.depth() == 0 && it->path().filename() == "build";
        if (it->is_directory(ec) &&
            (topBuild || it->path().filename() == "node_modules" || starts_with(it->path().filename().string(), "."))) {
            it.disable_recursion_pending();
            continue;
        }
        if (!it->is_regular_file(ec)) continue;
        const std::string rel = stdfs::relative(it->path(), projectDir, ec).generic_string();
        if (ends_with(to_lower(rel), ".kit.json")) files.push_back(rel);
    }
    std::sort(files.begin(), files.end());
    for (const std::string& rel : files) {
        const KitReport rep = check_kit(projectDir, rel);
        for (const KitIssue& i : rep.problems) errors.push_back({rel, i.pointer, i.message, i.hint});
        for (const KitIssue& i : rep.warnings) warnings.push_back({rel, i.pointer, i.message, i.hint});
    }
}

}  // namespace fa::assets_detail
