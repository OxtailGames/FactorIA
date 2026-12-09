// GIF <-> sprite sheet. assets.import_gif (and assets.import of a .gif, which is the same importer) turns an animated GIF into one
// PNG sprite sheet and its `sheet` entry with a clip; assets.export_gif plays a sheet's clip out into an animated GIF, the format
// that pixel-art posts, chats and store pages show. The reader and the writer (LZW, palettes, disposal) are fa/core/gif.h.
#include <algorithm>
#include <cmath>
#include <format>
#include <numeric>
#include <unordered_set>

#include "assets_internal.h"
#include "sheet_checks.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/gif.h"
#include "fa/core/image_tools.h"
#include "fa/core/strings.h"
#include "fa/tooling/sheet_tools.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kExport = "assets.export_gif";
constexpr const char* kImport = "assets.import_gif";

// Frames the sheet of an import may hold when the delays are kept exactly (a frame that shows longer is repeated): a deterministic
// count, so the sheet does not depend on anything but the file.
constexpr int kMaxExactFrames = 1024;
// A side of a texture.
constexpr int kMaxSheetSide = 16384;

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

// ---- assets.import_gif ----------------------------------------------------------------------------------------------

}  // namespace

Result<ImportOutput> import_gif(const ImportRequest& request) {
    const std::string file = fs::path_to_utf8(request.source.filename());
    const std::string timing = request.timing.empty() ? "exact" : request.timing;
    if (timing != "exact" && timing != "average")
        return make_error(
            std::format("assets.import_gif /timing: '{}' is not a timing.", timing),
            "Use \"exact\" (a frame that shows longer is repeated) or \"average\" (every frame once, at the "
            "average speed).");
    auto bytes = read_bytes(request.source);
    if (!bytes.ok()) return bytes.error();
    auto decoded = decode_gif(*bytes, request.limits, file);
    if (!decoded.ok()) return decoded.error();
    const GifAnimation& gif = *decoded;
    ImportOutput out;
    out.warnings = gif.warnings;
    const int count = int(gif.frames.size());

    // The delays as browsers show them: 0 and 10 ms mean "as fast as possible", and every browser draws that at 100 ms.
    std::vector<int> delays = gif.delaysMs;
    int slowed = 0;
    for (int& d : delays)
        if (d <= 10) {
            d = 100;
            ++slowed;
        }
    if (slowed > 0)
        out.warnings.push_back(
            std::format("{} of the {} frames have a delay of 10 ms or less; browsers show those at 100 ms, so "
                        "the sheet does the same.",
                        slowed, count));
    const bool constant = std::all_of(delays.begin(), delays.end(), [&](int d) { return d == delays[0]; });
    long long totalMs = 0;
    for (int d : delays) totalMs += d;
    std::vector<int> repeat(std::size_t(count), 1);
    double fps = 1000.0 * count / double(totalMs);
    std::string timingUsed = "exact";
    if (!constant) {
        const int step = std::accumulate(delays.begin(), delays.end(), 0, [](int g, int d) { return std::gcd(g, d); });
        long long total = 0;
        for (int d : delays) total += d / step;
        if (timing == "exact" && total <= kMaxExactFrames) {
            for (int i = 0; i < count; ++i) repeat[std::size_t(i)] = delays[std::size_t(i)] / step;
            fps = 1000.0 / step;
        } else {
            timingUsed = "average";
            const auto [lo, hi] = std::minmax_element(delays.begin(), delays.end());
            out.warnings.push_back(
                timing == "exact"
                    ? std::format(
                          "The frames show for {} to {} ms and playing that exactly takes {} frames (more than {}), so "
                          "the sheet has every frame once and plays them all at the average speed of {} fps.",
                          *lo, *hi, total, kMaxExactFrames, round3(fps))
                    : std::format(
                          "The frames show for {} to {} ms; the sheet has every frame once and plays them all at the "
                          "average speed of {} fps (timing \"exact\" repeats the frames that show longer).",
                          *lo, *hi, round3(fps)));
        }
    }
    int cells = 0;
    for (int r : repeat) cells += r;

    const int columns =
        request.columns > 0 ? std::min(request.columns, cells) : int(std::ceil(std::sqrt(double(cells))));
    const int rows = (cells + columns - 1) / columns;
    const long long sheetW = static_cast<long long>(columns) * gif.width,
                    sheetH = static_cast<long long>(rows) * gif.height;
    if (sheetW > kMaxSheetSide || sheetH > kMaxSheetSide)
        return make_error(
            std::format("{}: the sheet would be {}x{} px ({} frames of {}x{}, {} columns), more than the {} px a "
                        "texture can have.",
                        file, sheetW, sheetH, cells, gif.width, gif.height, columns, kMaxSheetSide),
            "Pass a `columns` that makes the sheet closer to square, or use a GIF with fewer or smaller frames.");
    if (auto fit = check_image_size(request.limits, sheetW, sheetH, file); !fit.ok()) return fit.error();
    Image sheet;
    sheet.width = int(sheetW);
    sheet.height = int(sheetH);
    sheet.rgba.assign(std::size_t(sheetW) * std::size_t(sheetH) * 4, 0);
    int cell = 0;
    for (int i = 0; i < count; ++i)
        for (int r = 0; r < repeat[std::size_t(i)]; ++r, ++cell) {
            const int ox = (cell % columns) * gif.width, oy = (cell / columns) * gif.height;
            const Image& frame = gif.frames[std::size_t(i)];
            for (int y = 0; y < gif.height; ++y)
                std::copy_n(&frame.rgba[std::size_t(y) * std::size_t(gif.width) * 4], std::size_t(gif.width) * 4,
                            &sheet.rgba[(std::size_t(oy + y) * std::size_t(sheet.width) + std::size_t(ox)) * 4]);
        }

    SheetClip clip;
    clip.name =
        request.clipName.empty() ? safe_file_name(fs::path_to_utf8(request.source.stem()), "gif") : request.clipName;
    clip.firstFrame = 0;
    clip.lastFrame = cells - 1;
    clip.fps = round3(fps);
    clip.loop = gif.loopCount != -1;
    if (!clip.loop)
        out.warnings.push_back("The GIF has no loop extension, so it plays once: the clip has loop false.");
    else if (gif.loopCount > 0)
        out.warnings.push_back(
            std::format("The GIF repeats {} times; the clip loops for ever (SpriteAnimator.mode \"once\" plays "
                        "it once).",
                        gif.loopCount));
    out.sheet = sheet_entry(columns, rows, gif.width, gif.height, cells, {clip});
    out.files.push_back({request.dest, encode_png(sheet)});
    Json durations = Json::array();
    for (int d : gif.delaysMs) durations.push_back(d);
    out.details = Json::object({{"canvas", Json::array({gif.width, gif.height})},
                                {"gifFrames", count},
                                {"sheetFrames", cells},
                                {"frameDurationsMs", durations},
                                {"fps", clip.fps},
                                {"timing", timingUsed},
                                {"loopCount", gif.loopCount},
                                {"clip", clip.name}});
    out.nextSteps = sheet_next_steps(request.dest, out.sheet, clip.fps);
    out.nextSteps.push_back(
        std::format("Edit the frames in the sheet (image.* commands, or an image editor), then play it out "
                    "again as a GIF with assets.export_gif {{\"sheet\": \"{}\", \"clip\": \"{}\"}}.",
                    request.dest, clip.name));
    return out;
}

namespace {

// ---- assets.export_gif ----------------------------------------------------------------------------------------------

int int_arg(const Json& a, const char* key, int def, int lo, int hi) {
    if (!a.contains(key) || a[key].is_null()) return def;
    if (!a[key].is_number_integer())
        arg_error(kExport, std::string("/") + key, "must be a whole number.",
                  std::format("Pass an integer from {} to {}.", lo, hi));
    const long long v = a[key].get<long long>();
    if (v < lo || v > hi)
        arg_error(kExport, std::string("/") + key, std::format("{} is out of range.", v),
                  std::format("Pass an integer from {} to {}.", lo, hi));
    return int(v);
}

std::string list_names(const std::vector<std::string>& names) {
    std::string s;
    for (const std::string& n : names) s += (s.empty() ? "" : ", ") + n;
    return s;
}

Json export_gif(const std::string& projectDir, const Json& a) {
    if (!a.is_object())
        fail("invalid_argument", "assets.export_gif expects an object.",
             "Pass {\"sheet\": \"assets/hero.png\", \"clip\": \"walk\"}.");
    check_arg_keys(kExport, a, "", {"sheet", "clip", "out", "palette", "loop", "scale", "align", "fps", "transparent"});
    const std::string rel = tooling_detail::arg_string(a, "sheet", true);
    const std::string clipArg = tooling_detail::arg_string(a, "clip", false);
    const std::string paletteArg = tooling_detail::arg_string(a, "palette", false, "global");
    if (paletteArg != "global" && paletteArg != "perFrame")
        arg_error(
            kExport, "/palette", "'" + paletteArg + "' is not a palette mode.",
            "Use \"global\" (one colour table for the whole GIF: no flicker) or \"perFrame\" (a table per frame: more "
            "colours over a long animation).");
    const std::string align = tooling_detail::arg_string(a, "align", false, "none");
    if (align != "baseline" && align != "none")
        arg_error(
            kExport, "/align", "'" + align + "' is not an alignment.",
            "Use \"none\" (the frames as the sheet has them) or \"baseline\" (every frame lined up on one baseline and "
            "one column, so a jittering character stands still).");
    const int scale = int_arg(a, "scale", 1, 1, 16);
    const bool hasLoop = a.contains("loop") && !a["loop"].is_null();
    const int loopArg = int_arg(a, "loop", 0, -1, 65535);
    const bool transparent = tooling_detail::arg_bool(a, "transparent", true);
    double fpsArg = 0;
    if (a.contains("fps") && !a["fps"].is_null()) {
        if (!a["fps"].is_number())
            arg_error(kExport, "/fps", "must be a number.", "Pass frames per second, 0.1 to 100.");
        fpsArg = a["fps"].get<double>();
        if (!(fpsArg >= 0.1 && fpsArg <= 100))
            arg_error(kExport, "/fps", "is out of range.",
                      "Pass frames per second, 0.1 to 100 (a GIF counts hundredths of a second).");
    }

    // The file it writes, checked before anything else is done: managed folders and links out are refused here.
    const std::string sheetDir = fs::parent(rel);
    const std::string defaultOut = (sheetDir.empty() ? std::string() : sheetDir + "/") + fs::stem(rel) +
                                   (clipArg.empty() ? std::string() : "_" + safe_file_name(clipArg, "clip")) + ".gif";
    const std::string outArg = tooling_detail::arg_string(a, "out", false, defaultOut);
    if (fs::extension(outArg) != ".gif")
        arg_error(kExport, "/out", "'" + outArg + "' does not end in .gif.", "For example \"assets/hero_walk.gif\".");
    // The managed folders, links out and paths outside the project are refused here, before any frame is cut.
    const stdfs::path outFile = project_write_file(projectDir, outArg);
    const std::string outRel = fs::normalize(outArg);

    // ---- the sheet and its grid ----
    const stdfs::path imageFile = project_file(projectDir, rel);
    std::error_code ec;
    if (!stdfs::is_regular_file(imageFile, ec))
        fail("not_found", "'" + rel + "' does not exist.", "Use assets.list to see the images of the project.");
    auto loaded = load_image(imageFile, project_import_limits(projectDir));
    if (!loaded.ok()) fail("invalid_argument", "'" + rel + "': " + loaded.error().message, loaded.error().hint);
    const Image& img = *loaded;
    std::shared_ptr<const assets::Sheet> entry;
    {
        ProjectRootGuard root(projectDir);
        entry = assets::sheet(rel);
    }
    if (!entry)
        fail("no_grid", "'" + rel + "' has no `sheet` entry in assets.json, so its frames are not known.",
             "Record the grid and the clips first: assets.slice_sheet {\"path\": \"" + rel +
                 "\", \"columns\": 4, \"rows\": 2}, or make the sheet with assets.bake_sheet, assets.animate_svg or "
                 "assets.import_gif.");
    const int padding = std::max(0, entry->padding);
    const int columns = std::max(1, entry->columns), rows = std::max(1, entry->rows);
    const int frameW = entry->frameWidth > 0 ? entry->frameWidth : img.width / columns - 2 * padding;
    const int frameH = entry->frameHeight > 0 ? entry->frameHeight : img.height / rows - 2 * padding;
    if (frameW < 1 || frameH < 1)
        fail("invalid_argument",
             std::format("The grid {}x{} with padding {} leaves no room for a frame in the {}x{} image.", columns, rows,
                         padding, img.width, img.height),
             "Fix the `sheet` entry of assets.json (columns, rows, frameWidth, frameHeight, padding).");
    const long long cellW = frameW + 2LL * padding, cellH = frameH + 2LL * padding;
    if (cellW * columns > img.width || cellH * rows > img.height)
        fail("invalid_argument",
             std::format(
                 "The grid does not match the image: {} columns x {} rows of {}x{} cells is {}x{} px, but the image is "
                 "{}x{} px.",
                 columns, rows, cellW, cellH, cellW * columns, cellH * rows, img.width, img.height),
             "Fix the `sheet` entry of assets.json (assets.slice_sheet records it again).");
    const int capacity = columns * rows;
    const int frames = std::min(entry->frames > 0 ? entry->frames : capacity, capacity);

    // ---- which frames ----
    const assets::SheetClip* clip = nullptr;
    if (!clipArg.empty()) {
        clip = entry->find(clipArg);
        if (!clip) {
            const std::vector<std::string> names = entry->clip_names();
            fail("unknown_clip", std::format("'{}' has no clip \"{}\".", rel, clipArg),
                 names.empty() ? "The sheet has no clips recorded; drop `clip` to export all its frames."
                               : "Its clips: " + list_names(names) + "." + did_you_mean(clipArg, names));
        }
    } else if (entry->clips.size() == 1) {
        clip = &entry->clips[0];
    } else if (entry->clips.size() > 1) {
        fail("invalid_argument", "'" + rel + "' has several clips and `clip` does not say which one to export.",
             "Pass \"clip\": one of " + list_names(entry->clip_names()) + ".");
    }
    const int first = clip ? clip->firstFrame : 0, last = clip ? clip->lastFrame : frames - 1;
    if (first < 0 || first > last || last >= frames)
        fail("invalid_argument",
             std::format("{} runs from frame {} to {}, but the sheet has {} frames (0..{}).",
                         clip ? "Clip \"" + clip->name + "\"" : std::string("The sheet"), first, last, frames,
                         frames - 1),
             "Fix the `frames` and the clip ranges in the `sheet` entry of assets.json.");
    const long long count = static_cast<long long>(last) - first + 1;
    if (count > static_cast<long long>(kMaxGifFrames))
        fail("too_large", std::format("{} frames are more than the {} a GIF is written with.", count, kMaxGifFrames),
             "Export one clip, or a shorter one.");
    const bool looping = clip ? clip->loop : true;
    std::vector<std::string> warnings;
    double fps = fpsArg > 0 ? fpsArg : (clip ? double(clip->fps) : 10.0);
    if (!std::isfinite(fps) ||
        fps < 0.1) {  // a clip recorded with fps 0, a negative or a NaN (assets.json written by hand)
        const double used = std::isfinite(fps) && fps > 0 ? 0.1 : 10.0;
        warnings.push_back(
            std::format("The clip's fps in assets.json is {}, which a GIF cannot play at: it is written at {} fps. "
                        "Pass `fps` (0.1 to 100) or fix the clip's `fps` in the `sheet` entry.",
                        fps, used));
        fps = used;
    }
    if (fps > 100) {
        warnings.push_back(std::format(
            "The clip plays at {} fps, but a GIF counts hundredths of a second: it is written at 100 fps.", fps));
        fps = 100;
    }
    if (fps > 50)
        warnings.push_back(
            std::format("{} fps is a delay under 20 ms per frame, which browsers show at 100 ms (10 fps). Pass "
                        "`fps` 50 or less for a GIF that plays at the same speed everywhere.",
                        fps));

    // The size, before any frame is cut out: the sum of the frames must stay within what one picture may hold.
    const long long outW = static_cast<long long>(frameW) * scale, outH = static_cast<long long>(frameH) * scale;
    if (outW > 65535 || outH > 65535 || outW * outH * count > static_cast<long long>(kMaxImagePixels))
        fail("too_large",
             std::format("{} frames of {}x{} px (scale {}) are too big for a GIF.", count, outW, outH, scale),
             "Use a smaller `scale`, one clip, or a smaller sheet.");

    std::vector<Image> pictures;
    for (int f = first; f <= last; ++f)
        pictures.push_back(crop_image(img, int(padding + (f % columns) * cellW), int(padding + (f / columns) * cellH),
                                      frameW, frameH));

    Json alignment;
    if (align == "baseline") {
        SheetFixOptions fix;
        fix.pivot = "feet";
        fix.keepMotion = true;  // a walk that moves across the cell keeps moving; only the jitter goes
        fix.mirrorAuto = false;
        auto fixed = fix_sheet(pictures, fix);
        if (!fixed.ok()) fail("invalid_argument", "align \"baseline\": " + fixed.error().message, fixed.error().hint);
        if (std::max(fixed->report.cellWidth, fixed->report.cellHeight) * static_cast<long long>(scale) > 65535)
            fail("too_large",
                 "Lined up on one baseline the frames need a cell of " + std::to_string(fixed->report.cellWidth) + "x" +
                     std::to_string(fixed->report.cellHeight) + " px: too big for a GIF at this scale.",
                 "Use a smaller `scale`.");
        pictures = std::move(fixed->frames);
        alignment = Json::object({{"cellWidth", fixed->report.cellWidth},
                                  {"cellHeight", fixed->report.cellHeight},
                                  {"anchorX", fixed->report.anchorX},
                                  {"baselineY", fixed->report.baselineY}});
    }

    // The loop of a looping clip must close: the same check assets.preview_sheet makes.
    if (looping && pictures.size() >= 3) {
        std::vector<const Image*> ptrs;
        for (const Image& p : pictures) ptrs.push_back(&p);
        if (auto w = loop_seam_warning(ptrs, clip ? " of clip \"" + clip->name + "\"" : std::string()))
            warnings.push_back(*w);
    }

    // How many colours the frames use, for the warning (counted up to one past what a GIF holds).
    {
        std::unordered_set<std::uint32_t> colours;
        for (const Image& p : pictures) {
            for (std::size_t i = 0; i + 3 < p.rgba.size() && colours.size() <= 256; i += 4)
                if (p.rgba[i + 3] >= 128)
                    colours.insert(std::uint32_t(p.rgba[i]) | (std::uint32_t(p.rgba[i + 1]) << 8) |
                                   (std::uint32_t(p.rgba[i + 2]) << 16));
            if (colours.size() > 256) break;
        }
        if (colours.size() > 255)
            warnings.push_back(
                std::string("The frames use more than 255 colours; a GIF colour table holds 256 (one is kept for "
                            "transparency), so similar colours are merged (no dithering).") +
                (paletteArg == "global" ? " palette \"perFrame\" gives every frame a table of its own."
                                        : " Each frame keeps its own 255."));
    }

    GifAnimation gif;
    gif.width = pictures[0].width * scale;
    gif.height = pictures[0].height * scale;
    // Delays in whole hundredths of a second, rounded on the running total, so the clip lasts as long as it should.
    auto cs_at = [&](long long frame) { return static_cast<long long>(std::llround(double(frame) * 100.0 / fps)); };
    for (std::size_t i = 0; i < pictures.size(); ++i) {
        gif.frames.push_back(scale > 1 ? resize_nearest(pictures[i], gif.width, gif.height) : std::move(pictures[i]));
        gif.delaysMs.push_back(int(10 * (cs_at(static_cast<long long>(i) + 1) - cs_at(static_cast<long long>(i)))));
    }
    GifEncodeOptions options;
    options.palette = paletteArg == "global" ? GifPalette::Global : GifPalette::PerFrame;
    options.loop = hasLoop ? loopArg : (looping ? 0 : -1);
    options.transparent = transparent;
    auto bytes = encode_gif(gif, options);
    if (!bytes.ok()) fail("failed", bytes.error().message, bytes.error().hint);
    std::string err;
    if (!tooling_detail::write_file(
            outFile, std::string_view(reinterpret_cast<const char*>(bytes->data()), bytes->size()), &err))
        fail("failed", err);

    long long totalMs = 0;
    for (int d : gif.delaysMs) totalMs += d;
    Json result = Json::object({{"path", outRel},
                                {"frames", gif.frames.size()},
                                {"width", gif.width},
                                {"height", gif.height},
                                {"bytes", bytes->size()},
                                {"clip", clip ? Json(clip->name) : Json()},
                                {"fps", round3(fps)},
                                {"durationMs", totalMs},
                                {"loop", options.loop},
                                {"palette", paletteArg},
                                {"scale", scale},
                                {"align", align}});
    if (!alignment.is_null()) result["alignment"] = alignment;
    if (!warnings.empty()) result["warnings"] = warnings;
    result["nextSteps"] = Json::array(
        {std::format(
             "The GIF is at {}. Post it, or bring it back as a sheet with assets.import_gif {{\"path\": \"{}\"}}.",
             outRel, outRel),
         std::string("`loop` is the NETSCAPE2.0 repeat count: 0 plays for ever, -1 once.")});
    return result;
}

}  // namespace

void register_gif_commands(CommandRegistry& registry, const std::string& projectDir) {
    {
        CommandInfo info;
        info.name = kExport;
        info.category = "assets";
        info.readOnly = false;
        info.summary = "Play a clip of a sprite sheet out into an animated GIF (palette, loop, integer scale, baseline "
                       "alignment), with the loop-seam check.";
        info.description =
            "Cuts the frames of `sheet` with the grid of its `sheet` entry in assets.json (assets.slice_sheet, "
            "assets.bake_sheet, assets.animate_svg or assets.import_gif record it), takes the frames of `clip` at the "
            "clip's fps (no `clip`: the only clip of the sheet, or every frame when it has none; several clips need a "
            "name) and writes an animated GIF next to the sheet (`out` names another file; assets.json is not "
            "changed). "
            "`palette` \"global\" (default) is one colour table for the whole animation, \"perFrame\" one per frame; "
            "`scale` enlarges the pixels by a whole number; `align` \"baseline\" lines the frames up on one baseline. "
            "A looping clip gets the loop-seam check of assets.preview_sheet as a warning. Example: "
            "{\"sheet\":\"assets/hero.png\",\"clip\":\"walk\",\"scale\":4,\"align\":\"baseline\"}. Details: "
            "docs/assets/ASSETS_REVIEW.md, \"Playing a clip out as a GIF\"." FA_COMMAND_DETAILS
            " Colours are merged without dithering, a pixel under 50% alpha is transparent (`transparent` false "
            "ignores "
            "alpha), and each frame is stored as the rectangle that changed. `align` \"baseline\" is image.sheet_fix's "
            "\"feet\" pivot, keeping a walk's real motion, so a sprite that jitters in the sheet stands still in the "
            "GIF; "
            "the default \"none\" writes the frames as the sheet has them. A GIF counts hundredths of a second: delays "
            "are rounded on the running total so the clip keeps its length, and the result warns above 50 fps "
            "(browsers "
            "draw a delay under 20 ms at 100 ms). `loop` is the repeat count stored in the file (0 for ever, -1 none). "
            "The GIF replaces a file that is there.";
        info.inputSchema = Json::parse(R"({
          "type":"object","required":["sheet"],"additionalProperties":false,
          "properties":{
            "sheet":{"type":"string","description":"Project-relative sprite sheet image whose `sheet` entry in assets.json says its grid and clips."},
            "clip":{"type":"string","description":"The clip to export. Default: the only clip of the sheet, or all its frames when it has none; a sheet with several clips needs one named (a misspelled name lists the clips with a suggestion)."},
            "out":{"type":"string","x-fa-path":"write","description":"Project-relative .gif to write; an existing file is replaced. Default: <sheet>.gif, or <sheet>_<clip>.gif, next to the sheet."},
            "palette":{"type":"string","enum":["global","perFrame"],"default":"global","description":"global: one colour table for all frames (no flicker, 255 colours in all). perFrame: a table per frame (255 colours each)."},
            "loop":{"type":"integer","minimum":-1,"maximum":65535,"description":"Repeat count stored in the file: 0 plays for ever, N repeats N times, -1 stores none (plays once). Default: 0 for a looping clip, -1 for a clip with loop false."},
            "scale":{"type":"integer","minimum":1,"maximum":16,"default":1,"description":"Whole-number enlargement of every pixel (nearest-neighbour)."},
            "align":{"type":"string","enum":["baseline","none"],"default":"none","description":"baseline: line the frames up on one baseline and column (feet) before writing. none: the frames as the sheet has them."},
            "fps":{"type":"number","minimum":0.1,"maximum":100,"description":"Playback speed in frames per second. Default: the clip's fps, or 10 for a sheet without clips."},
            "transparent":{"type":"boolean","default":true,"description":"A pixel under 50% alpha is transparent in the GIF. false: alpha is ignored and every pixel is opaque."}
          }})");
        mark_paths(info.inputSchema, "read", {"sheet"});
        registry.add(info, [projectDir](const Json& args) { return export_gif(projectDir, args); });
        // Capabilities (capability.h): the GIF is a project file.
        declare_command_capabilities(registry, {{kExport, capability_sets::writes_project()}});
    }
    {
        CommandInfo info;
        info.name = kImport;
        info.category = "assets";
        info.readOnly = false;
        info.summary =
            "Turn an animated GIF into a sprite sheet PNG with its `sheet` entry: one clip, the frame delays kept.";
        info.description = "Reads the GIF at `path` (an absolute path on this machine, or relative to the project) "
                           "with the engine's own "
                           "decoder (disposal methods, local colour tables, transparency, interlacing) and writes the "
                           "frames as ONE PNG sprite "
                           "sheet in a grid (`columns` per row, default ceil(sqrt(frames))) with a `sheet` entry in "
                           "assets.json: one clip named "
                           "`name` (default the file's name), looping unless the GIF has no loop extension. GIF delays "
                           "are per frame, a "
                           "sheet clip has one fps: when the delays are all equal that is the fps; otherwise `timing` "
                           "\"exact\" (default) "
                           "repeats a frame that shows longer (its delay divided by the greatest common step, so the "
                           "sheet plays the same "
                           "at one fps; at most 1024 cells, else the result falls back to \"average\" and warns) and "
                           "\"average\" keeps every frame "
                           "once at the average speed. A delay of 10 ms or less is read as 100 ms, as browsers do. The "
                           "result lists the "
                           "original delays (`details.frameDurationsMs`) and the Sprite and SpriteAnimator settings "
                           "that play the sheet. "
                           "It is the importer of assets.import for a .gif (the same options, plus `license`, "
                           "`author`, `sourceUrl`, `ai`, "
                           "`overwrite`). Bring a sheet back out with assets.export_gif. Example: "
                           "{\"path\":\"C:/art/walk.gif\",\"out\":\"assets/hero_walk.png\",\"name\":\"walk\"}.";
        info.inputSchema = Json::parse(R"({
          "type":"object","required":["path"],"additionalProperties":false,
          "properties":{
            "path":{"type":"string","description":"The GIF to import: an absolute path on this machine, or a path relative to the project folder. Not a URL."},
            "out":{"type":"string","x-fa-path":"write","description":"Where the sheet PNG lands, under assets/ (a path ending in / is a folder). Default: assets/<the GIF's file name>.png."},
            "name":{"type":"string","description":"Name of the clip in the sheet entry. Default: the GIF's file name."},
            "columns":{"type":"integer","minimum":1,"description":"Frames per row of the sheet. Default ceil(sqrt(frames))."},
            "timing":{"type":"string","enum":["exact","average"],"default":"exact","description":"exact: a frame that shows longer is repeated so one fps plays the delays as they were. average: every frame once, at the average speed."},
            "overwrite":{"type":"boolean","default":false,"description":"Replace the PNG when it already exists."},
            "license":{"type":"string","description":"License or terms of the GIF, recorded in assets.json."},
            "author":{"type":"string","description":"Who made it. Recorded in assets.json for the credits."},
            "sourceUrl":{"type":"string","description":"Where the GIF came from (a page URL). Recorded as the provenance source instead of the local path."},
            "ai":{"type":"boolean","description":"Set true when AI made the GIF elsewhere (Steam's AI disclosure reads it). Leave out when unknown."}
          }})");
        mark_paths(info.inputSchema, "read", {"path"});
        mark_paths(info.inputSchema, "write", {"out"});
        registry.add(info, [projectDir](const Json& args) {
            if (!args.is_object())
                fail("invalid_argument", "assets.import_gif expects an object.", "Pass {\"path\": \"walk.gif\"}.");
            // The same importer as assets.import: its `source` is this command's `path`, its `path` the PNG.
            Json forward = Json::object();
            for (const auto& [key, value] : args.items()) {
                if (key == "path")
                    forward["source"] = value;
                else if (key == "out")
                    forward["path"] = value;
                else
                    forward[key] = value;
            }
            return import_asset_file(projectDir, forward);
        });
        // Capabilities (capability.h): the PNG and its assets.json entry are project files.
        declare_command_capabilities(registry, {{kImport, capability_sets::writes_project()}});
    }
}

}  // namespace fa::assets_detail
