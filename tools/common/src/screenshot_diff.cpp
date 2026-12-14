// game.screenshot_diff: what changed between two pictures of the game (fa/tooling/image_regions.h).
#include <algorithm>
#include <cmath>
#include <filesystem>

#include "assets_shots.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/screenshot_files.h"
#include "fa/core/strings.h"
#include "fa/tooling/image_regions.h"
#include "util.h"

namespace fa {

using namespace assets_detail;

namespace {

constexpr const char* kCommand = "game.screenshot_diff";
constexpr int kPanelWidth = 640;  // each of the two pictures in the sheet
constexpr int kCropBox = 288;     // the biggest a crop is drawn
constexpr int kMaxCrops = 6;
constexpr Rgb8 kBoxColour{255, 48, 48};

int int_arg(const Json& a, const char* key, int fallback, int lo, int hi) {
    if (!a.contains(key) || a[key].is_null()) return fallback;
    if (!a[key].is_number_integer() || a[key].get<long long>() < lo || a[key].get<long long>() > hi)
        fail("invalid_argument",
             std::string("`") + key + "` must be a whole number from " + std::to_string(lo) + " to " +
                 std::to_string(hi) + " (at /" + key + ").",
             std::string("Leave `") + key + "` out for the default.");
    return static_cast<int>(a[key].get<long long>());
}

// The project-relative form of a path the caller gave: a relative one as it is, an absolute one when it lies in the project
// (game.screenshot returns absolute paths).
stdfs::path input_file(const std::string& projectDir, const Json& a, const char* key) {
    if (!a.contains(key) || !a[key].is_string() || a[key].get<std::string>().empty())
        fail("invalid_argument", std::string("`") + key + "` is missing (at /" + key + ").",
             "Pass the paths of two screenshots, e.g. the `path` that game.screenshot returned before and after the "
             "edit.");
    std::string rel = a[key].get<std::string>();
    // "keep:<name>" is the picture game.screenshot {keep: "<name>"} wrote.
    if (rel.rfind("keep:", 0) == 0) {
        const std::string name = rel.substr(5);
        if (!is_valid_keep_name(name))
            fail("invalid_argument", "/" + std::string(key) + ": '" + rel + "' is not a kept screenshot name.",
                 "Use \"keep:before\" for game.screenshot {\"keep\":\"before\"} (1 to 32 characters of a-z, 0-9, _ and "
                 "-).");
        rel = kept_screenshot_path(name);
    }
    const stdfs::path given = fs::path_from_utf8(rel);
    if (given.is_absolute()) {
        std::error_code ec;
        const stdfs::path root = stdfs::weakly_canonical(fs::path_from_utf8(projectDir), ec);
        const stdfs::path canon = stdfs::weakly_canonical(given, ec);
        const stdfs::path inside = canon.lexically_relative(root);
        if (inside.empty() || *inside.begin() == "..")
            fail("invalid_argument", "/" + std::string(key) + ": '" + rel + "' is outside the project.",
                 "Only pictures inside the project can be compared: screenshots live under .factoria/screenshots/.");
        rel = fs::path_to_utf8(inside);
    }
    const stdfs::path file = project_file(projectDir, rel);
    std::error_code ec;
    if (!stdfs::is_regular_file(file, ec))
        fail("not_found", "/" + std::string(key) + ": '" + rel + "' does not exist.",
             "Take the picture with game.screenshot and pass the `path` it returns (temporary screenshots are deleted "
             "by the "
             "client after it reads them: keep both with `path` when you compare later).");
    return file;
}

Image load_picture(const stdfs::path& file, const char* key) {
    auto loaded = load_image(file);
    if (!loaded.ok())
        fail("invalid_argument", "/" + std::string(key) + ": " + loaded.error().message, loaded.error().hint);
    return std::move(*loaded);
}

void outline(Image& img, int x, int y, int w, int h, int thick) {
    fill_rect_rgb(img, x, y, w, thick, kBoxColour);
    fill_rect_rgb(img, x, y + h - thick, w, thick, kBoxColour);
    fill_rect_rgb(img, x, y, thick, h, kBoxColour);
    fill_rect_rgb(img, x + w - thick, y, thick, h, kBoxColour);
}

Image scaled_to_width(const Image& src, int width) {
    if (src.width <= width) return src;
    const int height = std::max(1, static_cast<int>(std::lround(double(src.height) * width / src.width)));
    return resize_area(src, width, height);
}

// a | b side by side, the boxes drawn and numbered on both, then a row per largest region: its crop before | after.
Image make_sheet(const Image& a, const Image& b, const ImageRegionResult& res) {
    const double scale = a.width > kPanelWidth ? double(kPanelWidth) / a.width : 1.0;
    Image left = scaled_to_width(a, kPanelWidth), right = scaled_to_width(b, kPanelWidth);
    for (std::size_t i = 0; i < res.regions.size(); ++i) {
        const DiffRegion& r = res.regions[i];
        const int x = static_cast<int>(std::floor(r.x * scale)), y = static_cast<int>(std::floor(r.y * scale));
        const int w = std::max(3, static_cast<int>(std::ceil(r.w * scale))),
                  h = std::max(3, static_cast<int>(std::ceil(r.h * scale)));
        for (Image* img : {&left, &right}) {
            outline(*img, std::max(0, x - 1), std::max(0, y - 1), w + 2, h + 2, 2);
            const std::string label = std::to_string(i + 1);
            const int tw = text_width(label, 14);
            fill_rect_rgb(*img, std::max(0, x - 1), std::max(0, y - 17), tw + 4, 16, kBoxColour);
            draw_text(*img, std::max(0, x - 1) + 2, std::max(0, y - 17) + 1, label, 14, {255, 255, 255});
        }
    }
    constexpr int kPad = 8, kHead = 20;
    struct Crop {
        Image before, after;
        std::string label;
    };
    std::vector<Crop> crops;
    int cropsHeight = 0, cropsWidth = 0;
    for (std::size_t i = 0; i < res.regions.size() && int(i) < kMaxCrops; ++i) {
        const DiffRegion& r = res.regions[i];
        const int pad = 8;
        const int x0 = std::max(0, r.x - pad), y0 = std::max(0, r.y - pad);
        const int x1 = std::min(a.width, r.x + r.w + pad), y1 = std::min(a.height, r.y + r.h + pad);
        auto cut = [&](const Image& src) {
            Image c;
            c.width = x1 - x0;
            c.height = y1 - y0;
            c.rgba.resize(std::size_t(c.width) * c.height * 4);
            for (int y = 0; y < c.height; ++y)
                std::copy_n(&src.rgba[(std::size_t(y0 + y) * src.width + x0) * 4], std::size_t(c.width) * 4,
                            &c.rgba[std::size_t(y) * c.width * 4]);
            const double f = std::min(4.0, std::min(double(kCropBox) / c.width, double(kCropBox) / c.height));
            const int tw = std::max(1, static_cast<int>(std::lround(c.width * f))),
                      th = std::max(1, static_cast<int>(std::lround(c.height * f)));
            return (tw == c.width && th == c.height) ? c : resize_area(c, tw, th);
        };
        Crop c{cut(a), cut(b),
               "#" + std::to_string(i + 1) + "  " + std::to_string(r.w) + "x" + std::to_string(r.h) + " at " +
                   std::to_string(r.x) + "," + std::to_string(r.y) + "   before | after"};
        cropsHeight += kHead + std::max(c.before.height, c.after.height) + kPad;
        cropsWidth = std::max(cropsWidth, c.before.width + c.after.width + kPad);
        crops.push_back(std::move(c));
    }
    const int width = std::max(left.width + right.width + kPad, cropsWidth) + 2 * kPad;
    const int topHeight = std::max(left.height, right.height);
    Image sheet;
    sheet.width = width;
    sheet.height = kHead + topHeight + kPad + cropsHeight + kPad;
    sheet.rgba.assign(std::size_t(sheet.width) * sheet.height * 4, 255);
    fill_rect_rgb(sheet, 0, 0, sheet.width, sheet.height, {24, 24, 28});
    draw_text(sheet, kPad, 3, "a (before)", 13, {200, 200, 210});
    draw_text(sheet, kPad + left.width + kPad, 3, "b (after)", 13, {200, 200, 210});
    draw_over(sheet, left, kPad, kHead);
    draw_over(sheet, right, kPad + left.width + kPad, kHead);
    int y = kHead + topHeight + kPad;
    for (const Crop& c : crops) {
        draw_text(sheet, kPad, y + 3, c.label, 13, {200, 200, 210});
        y += kHead;
        draw_over(sheet, c.before, kPad, y);
        draw_over(sheet, c.after, kPad + c.before.width + kPad, y);
        y += std::max(c.before.height, c.after.height) + kPad;
    }
    return sheet;
}

Json region_json(const DiffRegion& r, int number) {
    return Json::object({{"n", number},
                         {"box", Json::array({r.x, r.y, r.w, r.h})},
                         {"area", r.area},
                         {"meanDiff", r.meanDiff},
                         {"maxDiff", r.maxDiff},
                         {"before", Json::array({r.before[0], r.before[1], r.before[2]})},
                         {"after", Json::array({r.after[0], r.after[1], r.after[2]})}});
}

Json run(const Json& a, const std::string& projectDir) {
    check_arg_keys(kCommand, a.is_object() ? a : Json::object(), "",
                   {"a", "b", "threshold", "minArea", "maxRegions", "path", "overwrite"});
    const stdfs::path fileA = input_file(projectDir, a, "a"), fileB = input_file(projectDir, a, "b");
    ImageRegionOptions o;
    o.threshold = int_arg(a, "threshold", o.threshold, 0, 254);
    o.minArea = int_arg(a, "minArea", o.minArea, 1, 1000000);
    o.maxRegions = int_arg(a, "maxRegions", o.maxRegions, 1, 64);
    std::string givenArg = a.contains("path") && a["path"].is_string() ? a["path"].get<std::string>() : std::string();
    if (a.contains("path") && !a["path"].is_string())
        fail("invalid_argument", "`path` must be a string (at /path).", "Leave it out for a temporary picture.");
    // Checked before the pictures are read: a `path` the caller may not write is refused at once.
    stdfs::path givenFile;
    if (!givenArg.empty()) {
        givenFile = caller_output_file(projectDir, givenArg, kCommand);
        if (to_lower(fs::extension(givenArg)) != ".png")
            fail("invalid_argument", "`path` '" + givenArg + "' does not end in .png (at /path).",
                 "The picture is a PNG, so a script or scene cannot be overwritten by mistake. Example: "
                 "\"docs/review/diff.png\". Leave `path` out for a temporary picture.");
        std::error_code ec;
        if (stdfs::exists(givenFile, ec)) {
            if (stdfs::equivalent(givenFile, fileA, ec) || stdfs::equivalent(givenFile, fileB, ec))
                fail("invalid_argument", "`path` '" + givenArg + "' is one of the two pictures being compared.",
                     "Choose another `path`: the picture must not replace its own input.");
            if (!tooling_detail::arg_bool(a, "overwrite", false))
                fail("exists", "'" + givenArg + "' already exists.",
                     "Pass overwrite: true to replace it, or choose another `path`.");
        }
    }

    const Image imgA = load_picture(fileA, "a"), imgB = load_picture(fileB, "b");
    auto found = find_diff_regions(imgA, imgB, o);
    if (!found.ok()) fail("invalid_argument", found.error().message, found.error().hint);
    const ImageRegionResult& res = *found;

    Json out = Json::object({{"identical", res.identical()},
                             {"size", Json::array({res.width, res.height})},
                             {"diffPixels", res.diffPixels},
                             {"percent", res.percent},
                             {"regionCount", res.regionCount},
                             {"noiseRegions", res.noiseRegions},
                             {"droppedRegions", res.droppedRegions},
                             {"threshold", o.threshold},
                             {"minArea", o.minArea}});
    Json regions = Json::array();
    for (std::size_t i = 0; i < res.regions.size(); ++i) regions.push_back(region_json(res.regions[i], int(i) + 1));
    out["regions"] = regions;
    if (res.regionCount > int(res.regions.size()))
        out["truncated"] = "Only the " + std::to_string(res.regions.size()) + " largest of " +
                           std::to_string(res.regionCount) +
                           " regions are listed; raise maxRegions (up to 64) for more.";
    if (res.identical()) {
        out["note"] = "No pixel differs by more than the threshold, so there is no picture.";
    } else if (res.regions.empty()) {
        out["note"] = "Pixels differ but every group is under minArea (" + std::to_string(o.minArea) +
                      " pixels), so no region is reported; lower minArea to see them.";
    } else {
        const Image sheet = make_sheet(imgA, imgB, res);
        if (!givenFile.empty()) {
            const std::vector<std::uint8_t> png = encode_png(sheet);
            std::string err;
            if (!tooling_detail::write_file(
                    givenFile, std::string_view(reinterpret_cast<const char*>(png.data()), png.size()), &err))
                fail("failed", err);
            out["written"] = givenArg;
            out["$image"] = image_member(givenFile, false);
        } else {
            out["$image"] = image_member(write_temporary_picture(projectDir, sheet, "diff"), true);
        }
    }
    return out;
}

}  // namespace

void register_screenshot_diff_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "game";
    info.readOnly = false;
    info.summary =
        "Compare two screenshots of the game and list the regions that changed (boxes, areas, colours), with a "
        "picture of them.";
    info.description =
        "`a` (before) and `b` (after) are two PNGs of the same size inside the project, e.g. the `path` of two "
        "game.screenshot calls (or a golden image and a new picture). Returns `identical`, `diffPixels`, `percent`, "
        "`regions` (largest first: `box` [x,y,w,h], `area`, `meanDiff`, `maxDiff`, mean RGB `before` and `after`) and "
        "`$image`: a and b side by side with the boxes numbered, then a before|after crop of the largest regions. "
        "Needs no GPU. Different sizes are an error: capture both the same way." FA_COMMAND_DETAILS
        "A pixel differs when a colour or alpha channel differs by more than `threshold` (0..254, default 24 of 255); "
        "changes a few pixels apart are one region; groups under `minArea` pixels (default 16) are noise and counted "
        "in "
        "`noiseRegions`; boxes that overlap or lie close are merged; `maxRegions` (1..64, default 12) caps the list "
        "(`regionCount` says how many there were; at most 512 groups are merged, the smallest beyond that are counted "
        "in "
        "`droppedRegions`). `a` and `b` also take \"keep:<name>\", the picture of game.screenshot "
        "{\"keep\":\"<name>\"}, which "
        "a read-only role can take. `path` keeps the picture (a .png inside the project; needs "
        "writeProject; refuses an existing file unless `overwrite`); without it the picture is a temporary file under "
        ".factoria/screenshots/. No picture when the "
        "images are identical. Example: "
        "{\"a\":\".factoria/screenshots/before.png\",\"b\":\".factoria/screenshots/after.png\"}. "
        "Docs: docs/DEBUGGING.md, \"Seeing what changed\".";
    info.inputSchema = Json::parse(R"({"type":"object","additionalProperties":false,"required":["a","b"],"properties":{
        "a":{"type":"string","x-fa-path":"read","description":"The picture before: a PNG in the project (game.screenshot returns its path) or \"keep:<name>\" for game.screenshot {keep}."},
        "b":{"type":"string","x-fa-path":"read","description":"The picture after; the same size as a."},
        "threshold":{"type":"integer","minimum":0,"maximum":254,"description":"A pixel differs when a channel differs by more than this (of 255). Default 24."},
        "minArea":{"type":"integer","minimum":1,"description":"Differing pixels a region needs; fewer is noise. Default 16."},
        "maxRegions":{"type":"integer","minimum":1,"maximum":64,"description":"Regions listed, largest first. Default 12."},
        "path":{"type":"string","x-fa-path":"write","description":"Keep the picture here (a .png inside the project; needs writeProject). Omitted: a temporary picture that the client deletes after reading it."},
        "overwrite":{"type":"boolean","description":"Replace the file at path when it exists (default false: an error)."}}})");
    registry.add(info, [projectDir](const Json& a) { return run(a, projectDir); });
    // Like game.screenshot: the default writes only a temporary picture under .factoria/; a `path` is checked in the handler.
    registry.declare_capabilities(kCommand, capability_sets::changes_state());
}

}  // namespace fa
