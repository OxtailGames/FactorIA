// Video -> sprite sheet (docs/assets/ASSETS_IMPORT.md, "From a video to a sprite sheet"): the loop choice and the one-colour
// background key of a clip (fa/tooling/sheet_tools.h) and the image.sheet_from_video command that decodes an imported .mpg with the
// engine's own VideoDecoder (no ffmpeg), samples frames, keys the background, picks the loop and bakes a sheet.
#include "fa/tooling/sheet_tools.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <format>
#include <iterator>
#include <memory>
#include <string>
#include <vector>

#include "assets_internal.h"
#include "assets_shots.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/strings.h"
#include "fa/core/video.h"
#include "fa/tooling/project_fs.h"
#include "image_edit.h"
#include "sheet_checks.h"
#include "util.h"

namespace fa {

namespace {

Result<void> same_size(std::span<const Image> frames, const char* who) {
    if (frames.empty()) return make_error(std::string(who) + ": there are no frames.", "Pass at least one picture.");
    for (std::size_t i = 0; i < frames.size(); ++i) {
        if (frames[i].empty() ||
            frames[i].rgba.size() != std::size_t(frames[i].width) * std::size_t(frames[i].height) * 4)
            return make_error(std::format("{}: frame {} is empty or its pixel data does not match its size.", who, i),
                              "Every frame must be a non-empty RGBA picture.");
        if (frames[i].width != frames[0].width || frames[i].height != frames[0].height)
            return make_error(std::format("{}: frame {} is {}x{} but frame 0 is {}x{}.", who, i, frames[i].width,
                                          frames[i].height, frames[0].width, frames[0].height),
                              "Frames are compared pixel by pixel, so they must be one size: crop or pad them to the "
                              "same size first (the frames of a sprite sheet cell all are).");
    }
    return {};
}

}  // namespace

Result<LoopChoice> best_loop(std::span<const Image> frames, int minLength) {
    if (auto ok = same_size(frames, "best_loop"); !ok.ok()) return ok.error();
    if (minLength < 1)
        return make_error(std::format("best_loop: minLength is {}.", minLength),
                          "It is the fewest frames a loop may have, 1 or more.");
    const int n = int(frames.size());
    if (n <= minLength) return LoopChoice{0, n - 1, frame_difference(frames[std::size_t(n - 1)], frames[0])};
    // Every candidate's seam first; the loops within `eps` of the lowest one are the same cycle (a clip that repeats it, or
    // the same cycle seen through noise), and of those the SHORTEST wins: one step, not two.
    std::vector<double> errors;
    double lowest = 0;
    for (int start = 0; start < n; ++start)
        for (int end = start + minLength - 1; end + 1 < n; ++end) {
            const double err = frame_difference(frames[std::size_t(end + 1)], frames[std::size_t(start)]);
            lowest = errors.empty() ? err : std::min(lowest, err);
            errors.push_back(err);
        }
    const double eps = std::max(1e-4, 0.1 * lowest);
    LoopChoice best;
    bool have = false;
    std::size_t k = 0;
    for (int start = 0; start < n; ++start)
        for (int end = start + minLength - 1; end + 1 < n; ++end) {
            const double err = errors[k++];
            if (err > lowest + eps) continue;
            if (!have || end - start < best.end - best.start) {
                best = LoopChoice{start, end, err};
                have = true;
            }
        }
    return best;
}

Result<ClipBackgroundResult> key_clip_background(std::vector<Image>& frames, const ClipBackgroundOptions& options) {
    if (auto ok = same_size(frames, "key_clip_background"); !ok.ok()) return ok.error();
    ClipBackgroundResult result;
    if (options.colour) {
        result.colour = *options.colour;
    } else {
        // The most common 4-bit colour among the border pixels of every frame, refined to the mean of the pixels near it.
        std::vector<std::uint32_t> bins(4096, 0);
        std::uint64_t total = 0;
        const auto visit = [&](const Image& im, auto&& fn) {
            const int w = im.width, h = im.height;
            for (int y = 0; y < h; ++y) {
                const bool edgeRow = y == 0 || y == h - 1;
                for (int x = 0; x < w; x += edgeRow ? 1 : std::max(1, w - 1)) {
                    const std::uint8_t* p = &im.rgba[(std::size_t(y) * std::size_t(w) + std::size_t(x)) * 4];
                    if (p[3] >= 128) fn(p);
                }
            }
        };
        for (const Image& im : frames)
            visit(im, [&](const std::uint8_t* p) {
                ++bins[(std::size_t(p[0] >> 4) << 8) | (std::size_t(p[1] >> 4) << 4) | std::size_t(p[2] >> 4)];
                ++total;
            });
        if (total == 0)
            return make_error(
                "The borders of the frames are transparent: there is no background colour to measure.",
                "The frames already have an alpha channel; pass background \"none\", or give the colour.");
        std::size_t mode = 0;
        for (std::size_t i = 1; i < bins.size(); ++i)
            if (bins[i] > bins[mode]) mode = i;
        std::array<std::uint64_t, 3> sum{};
        std::uint64_t count = 0;
        const int cr = int(mode >> 8) * 16 + 8, cg = int((mode >> 4) & 15) * 16 + 8, cb = int(mode & 15) * 16 + 8;
        const auto close_to = [](const std::uint8_t* p, int r, int g, int b, int d) {
            return std::abs(p[0] - r) <= d && std::abs(p[1] - g) <= d && std::abs(p[2] - b) <= d;
        };
        for (const Image& im : frames)
            visit(im, [&](const std::uint8_t* p) {
                if (!close_to(p, cr, cg, cb, 16)) return;
                sum[0] += p[0];
                sum[1] += p[1];
                sum[2] += p[2];
                ++count;
            });
        if (count == 0) count = 1;  // cannot happen (the mode bin is within 8 of its centre); keeps the division safe
        const int mr = int(sum[0] / count), mg = int(sum[1] / count), mb = int(sum[2] / count);
        std::uint64_t within = 0;
        for (const Image& im : frames)
            visit(im, [&](const std::uint8_t* p) { within += close_to(p, mr, mg, mb, 24) ? 1 : 0; });
        const double share = double(within) / double(total);
        if (share < 0.5)
            return make_error(
                std::format("The borders of the frames are not one flat colour: the most common colour, "
                            "#{:02x}{:02x}{:02x}, covers only {:.0f}% of the border pixels.",
                            mr, mg, mb, share * 100.0),
                "Give `background` as the colour (like \"#00ff00\"), crop the video to the part with a flat "
                "background (`crop`), or use background \"none\" and key it by hand with image.remove_background.");
        result.colour = Rgba8{std::uint8_t(mr), std::uint8_t(mg), std::uint8_t(mb), 255};
        result.borderShare = float(std::round(share * 1000.0) / 1000.0);
    }
    BackgroundKeyOptions key;
    key.colour = result.colour;
    key.tolerance = options.tolerance;
    key.softness = options.softness;
    std::vector<Image> keyed;
    keyed.reserve(frames.size());
    double coverage = 0;
    for (std::size_t i = 0; i < frames.size(); ++i) {
        auto r = remove_background(frames[i], key);
        if (!r.ok()) return make_error(std::format("Frame {}: {}", i, r.error().message), r.error().hint);
        coverage += double(r->coverage);
        keyed.push_back(std::move(r->image));
    }
    frames = std::move(keyed);
    result.coverage = float(coverage / double(frames.size()));
    return result;
}

}  // namespace fa

namespace fa::imgedit {

namespace {

using assets_detail::arg_error;
using assets_detail::check_arg_keys;
using assets_detail::ink_box;
using assets_detail::InkBox;
using tooling_detail::arg_bool;

constexpr int kMaxSampledFrames = 256;  // frames decoded from one video (a deterministic work cap)
constexpr std::uint64_t kMaxWorkPixels =
    1ull << 25;  // pixels held while sampling: frames x cropped picture (128 MB; keying holds a second copy)
constexpr int kMaxSheetSide = 8192;
constexpr std::uint64_t kMaxSheetPixels = 1ull << 25;
constexpr double kDuplicate = 1e-4;  // frame_difference under which a frame is the same picture as the last kept one
constexpr int kCompareSide = 64;     // the loop is chosen on pictures reduced to this many pixels on the longer side

double round_to(double v, double scale) { return std::round(v * scale) / scale; }

double number_arg(const char* cmd, const Json& a, const char* key, double fallback, double lo, double hi,
                  const std::string& what) {
    auto it = a.find(key);
    if (it == a.end() || it->is_null()) return fallback;
    if (!it->is_number() || it->get<double>() < lo || it->get<double>() > hi)
        arg_error(cmd, std::string("/") + key,
                  std::format("`{}` must be a number from {} to {}, got {}.", key, lo, hi, describe_json_value(*it)),
                  what);
    return it->get<double>();
}

int int_arg(const char* cmd, const Json& a, const char* key, int fallback, int lo, int hi, const std::string& what,
            const std::string& pointer = "") {
    auto it = a.find(key);
    if (it == a.end() || it->is_null()) return fallback;
    if (!it->is_number_integer() || it->get<double>() < lo || it->get<double>() > hi)
        arg_error(
            cmd, pointer + "/" + key,
            std::format("`{}` must be a whole number from {} to {}, got {}.", key, lo, hi, describe_json_value(*it)),
            what);
    return int(it->get<double>());
}

Image crop_image(const Image& src, int x, int y, int w, int h) {
    Image out;
    out.width = w;
    out.height = h;
    out.rgba.resize(std::size_t(w) * std::size_t(h) * 4);
    for (int row = 0; row < h; ++row)
        std::copy_n(&src.rgba[(std::size_t(y + row) * std::size_t(src.width) + std::size_t(x)) * 4], std::size_t(w) * 4,
                    &out.rgba[std::size_t(row) * std::size_t(w) * 4]);
    return out;
}

// The picture averaged in square blocks so its longer side is at most kCompareSide: what the loop is chosen on (the cost of
// choosing grows with the pixels). Integer math, deterministic.
Image reduced(const Image& src) {
    const int factor = std::max(1, (std::max(src.width, src.height) + kCompareSide - 1) / kCompareSide);
    if (factor == 1) return src;
    Image out;
    out.width = (src.width + factor - 1) / factor;
    out.height = (src.height + factor - 1) / factor;
    out.rgba.assign(std::size_t(out.width) * std::size_t(out.height) * 4, 0);
    for (int y = 0; y < out.height; ++y)
        for (int x = 0; x < out.width; ++x) {
            std::array<std::uint32_t, 4> sum{};
            std::uint32_t count = 0;
            for (int yy = y * factor; yy < std::min(src.height, (y + 1) * factor); ++yy)
                for (int xx = x * factor; xx < std::min(src.width, (x + 1) * factor); ++xx) {
                    const std::uint8_t* p = &src.rgba[(std::size_t(yy) * std::size_t(src.width) + std::size_t(xx)) * 4];
                    for (std::size_t c = 0; c < 4; ++c) sum[c] += p[c];
                    ++count;
                }
            for (std::size_t c = 0; c < 4; ++c)
                out.rgba[(std::size_t(y) * std::size_t(out.width) + std::size_t(x)) * 4 + c] =
                    std::uint8_t(sum[c] / count);
        }
    return out;
}

std::string hex_of(const Rgba8& c) { return std::format("#{:02x}{:02x}{:02x}", c.r, c.g, c.b); }

Json image_sheet_from_video(const std::string& projectDir, const Json& a) {
    const char* cmd = "image.sheet_from_video";
    check_arg_keys(cmd, a, "",
                   {"path", "fps", "from", "to", "crop", "background", "tolerance", "loop", "minLoopFrames", "columns",
                    "out", "clip", "dryRun"});
    const bool dryRun = arg_bool(a, "dryRun", false);

    // ---- the arguments, all judged before any work -------------------------------------------------------------------
    if (!a.contains("path") || !a["path"].is_string())
        arg_error(cmd, "/path", "`path` is the project-relative .mpg to read.",
                  "Example: {\"path\":\"assets/video/walk.mpg\"}. Import any other video first: assets.import.");
    auto norm = fs::normalize_checked(a["path"].get<std::string>());
    if (!norm.ok() || norm->empty())
        arg_error(cmd, "/path", "'" + a["path"].get<std::string>() + "' is not a project-relative path.",
                  "Example: \"assets/video/walk.mpg\".");
    const std::string ext = to_lower(fs::extension(*norm));
    if (ext != ".mpg" && ext != ".mpeg")
        arg_error(cmd, "/path",
                  "'" + *norm +
                      "' is not an imported video: this command reads the MPEG-1 .mpg that assets.import makes.",
                  "Import it first: assets.import {\"source\":\"<your video>\"} (an .mp4, .mov or .webm is converted "
                  "with ffmpeg, `factoria setup ffmpeg` installs it), then pass the path it prints "
                  "(assets/video/<name>.mpg).");

    const double fpsArg = number_arg(cmd, a, "fps", 0, 0, 60,
                                     "The sampling rate in frames per second, above 0 and up to 60; leave it out for "
                                     "the video's own.");
    if (a.contains("fps") && !a["fps"].is_null() && fpsArg <= 0)
        arg_error(cmd, "/fps", "`fps` must be above 0.", "Leave it out to sample at the video's own rate.");
    const double fromArg = number_arg(cmd, a, "from", 0, 0, 1e6, "Seconds into the video to start sampling at.");
    const bool hasTo = a.contains("to") && !a["to"].is_null();
    const double toArg = number_arg(cmd, a, "to", 0, 0, 1e6, "Seconds into the video to stop sampling at.");
    const bool loopWanted = arg_bool(a, "loop", true);
    const int minLoop =
        int_arg(cmd, a, "minLoopFrames", 4, 1, kMaxSampledFrames, "The fewest frames the loop may have.");
    const int columnsArg =
        int_arg(cmd, a, "columns", 0, 1, 256, "Frames per row of the sheet; leave it out for a near-square grid.");
    const double tolerance =
        number_arg(cmd, a, "tolerance", 0.1, 0.0, 1.0,
                   "How far from the background colour (distance 0..1, as image.remove_background) a pixel still is "
                   "background.");
    bool keyBackground = false;
    std::optional<Rgba8> background;
    if (a.contains("background") && !a["background"].is_null()) {
        const std::string bg = a["background"].is_string() ? a["background"].get<std::string>() : std::string();
        if (bg == "auto") {
            keyBackground = true;
        } else if (bg != "none") {
            Color c;
            if (!a["background"].is_string() || !parse_color(bg, c))
                arg_error(cmd, "/background",
                          "`background` is \"auto\", \"none\" or a colour like \"#00ff00\", got " +
                              describe_json_value(a["background"]) + ".",
                          "\"auto\" measures the colour from the borders of the frames; \"none\" keeps the picture "
                          "opaque.");
            Rgba8 k;
            k.r = std::uint8_t(std::lround(std::clamp(c.r, 0.0f, 1.0f) * 255.0f));
            k.g = std::uint8_t(std::lround(std::clamp(c.g, 0.0f, 1.0f) * 255.0f));
            k.b = std::uint8_t(std::lround(std::clamp(c.b, 0.0f, 1.0f) * 255.0f));
            k.a = 255;
            background = k;
            keyBackground = true;
        }
    }
    std::string clipName;
    if (a.contains("clip") && !a["clip"].is_null()) {
        if (!a["clip"].is_string() || a["clip"].get<std::string>().empty())
            arg_error(cmd, "/clip", "`clip` is the name of the animation clip, a non-empty string.",
                      "Example: \"walk\".");
        clipName = a["clip"].get<std::string>();
    }
    // the sheet PNG: next to the video, <name>_sheet.png unless `out` says
    std::string outRel;
    {
        const std::size_t slash = norm->rfind('/');
        const std::string dir = slash == std::string::npos ? std::string() : norm->substr(0, slash + 1);
        const std::string stem = norm->substr(slash == std::string::npos ? 0 : slash + 1);
        const std::string stemOnly = stem.substr(0, stem.rfind('.'));
        if (clipName.empty()) clipName = stemOnly;
        std::string outArg = dir + stemOnly + "_sheet.png";
        if (a.contains("out") && !a["out"].is_null()) {
            if (!a["out"].is_string())
                arg_error(cmd, "/out",
                          "`out` is a project-relative .png path, got " + describe_json_value(a["out"]) + ".",
                          "Example: \"assets/hero_walk.png\".");
            outArg = a["out"].get<std::string>();
        }
        auto n = fs::normalize_checked(outArg);
        if (!n.ok() || n->empty() || !ends_with(to_lower(*n), ".png"))
            arg_error(cmd, "/out", "'" + outArg + "' is not a project-relative .png path.",
                      "Example: \"assets/hero_walk.png\".");
        outRel = *n;
        if (!dryRun) {
            check_write_target(projectDir, outRel, cmd, "out");
            assets_detail::require_usable_manifest(projectDir);
        }
    }

    // ---- the video -----------------------------------------------------------------------------------------------------
    const ImportLimits limits = assets_detail::project_import_limits_or_default(projectDir);
    auto videoPath = resolve_project_path(projectDir, *norm);
    if (!videoPath.ok()) fail("invalid_argument", videoPath.error().message, videoPath.error().hint);
    std::error_code ec;
    if (!stdfs::is_regular_file(*videoPath, ec))
        fail("not_found", "The video '" + *norm + "' does not exist.",
             "Import it first: assets.import {\"source\":\"<your video>\"}; it lands in assets/video/<name>.mpg.");
    if (auto big = assets_detail::check_file_size(*videoPath, limits); !big.ok())
        fail("too_large", big.error().message, big.error().hint);
    auto bytes = assets_detail::read_bytes(*videoPath);
    if (!bytes.ok()) fail("failed", bytes.error().message, bytes.error().hint);
    auto decoder =
        VideoDecoder::open(std::make_shared<const std::vector<std::uint8_t>>(std::move(*bytes)), *norm, limits);
    if (!decoder.ok()) fail("invalid_argument", decoder.error().message, decoder.error().hint);
    VideoDecoder& video = **decoder;
    const VideoInfo info = video.info();

    const double from = fromArg;
    double to = hasTo ? toArg : info.duration;
    if (info.duration > 0 && to > info.duration) to = info.duration;
    if (from >= to)
        arg_error(
            cmd, hasTo ? "/to" : "/from",
            std::format("The range {:.3f}..{:.3f} s is empty: '{}' lasts {:.3f} s.", from, to, *norm, info.duration),
            "`from` must be below `to`, and both inside the video.");
    const double fps = fpsArg > 0 ? fpsArg : std::min(60.0, info.fps > 0 ? info.fps : 24.0);

    int cx = 0, cy = 0, cw = info.width, ch = info.height;
    if (a.contains("crop") && !a["crop"].is_null()) {
        const Json& c = a["crop"];
        const std::string size = std::format("The video is {}x{} px.", info.width, info.height);
        if (!c.is_object())
            arg_error(cmd, "/crop", "`crop` is {x, y, w, h} in pixels of the video. " + size,
                      "Example: {\"x\":8,\"y\":0,\"w\":48,\"h\":64}.");
        check_arg_keys(cmd, c, "/crop", {"x", "y", "w", "h"});
        cx = int_arg(cmd, c, "x", 0, 0, 1 << 20, size, "/crop");
        cy = int_arg(cmd, c, "y", 0, 0, 1 << 20, size, "/crop");
        cw = int_arg(cmd, c, "w", std::max(1, info.width - cx), 1, 1 << 20, size, "/crop");
        ch = int_arg(cmd, c, "h", std::max(1, info.height - cy), 1, 1 << 20, size, "/crop");
        if (cx + cw > info.width || cy + ch > info.height)
            arg_error(cmd, "/crop",
                      std::format("The crop {{x {}, y {}, w {}, h {}}} reaches x {} and y {}, outside the video. {}",
                                  cx, cy, cw, ch, cx + cw, cy + ch, size),
                      std::format("Keep x + w <= {} and y + h <= {}.", info.width, info.height));
    }

    const double spanSeconds = to - from;
    const int count = std::max(1, int(std::ceil(spanSeconds * fps - 1e-9)));
    if (count > kMaxSampledFrames)
        fail("too_large",
             std::format("{:.2f} s at {:.2f} fps would sample {} frames; the limit is {}.", spanSeconds, fps, count,
                         kMaxSampledFrames),
             std::format("Lower `fps` (at most {:.1f} for this range) or narrow `from` and `to`.",
                         double(kMaxSampledFrames) / spanSeconds));
    const std::uint64_t workPixels = std::uint64_t(count) * std::uint64_t(cw) * std::uint64_t(ch);
    if (workPixels > kMaxWorkPixels)
        fail("too_large",
             std::format("{} frames of {}x{} px are {} million pixels; the limit is {} million.", count, cw, ch,
                         workPixels / 1000000, kMaxWorkPixels / 1000000),
             "Pass a smaller `crop`, lower `fps`, or narrow `from` and `to`.");

    // ---- sample --------------------------------------------------------------------------------------------------------
    Json warnings = Json::array();
    std::vector<Image> frames;
    frames.reserve(std::size_t(count));
    std::vector<double> times;
    int duplicates = 0;
    for (int i = 0; i < count; ++i) {
        const double t = from + double(i) / fps;
        if (!video.seek(t) || !video.picture()) {
            if (frames.empty())
                fail("failed", std::format("'{}' has no picture at {:.3f} s.", *norm, t),
                     "Lower `from`, or check the video: assets.import {\"source\":...} prints its duration.");
            warnings.push_back(std::format("The video has no picture from {:.3f} s: sampling stopped there.", t));
            break;
        }
        Image whole;
        whole.width = info.width;
        whole.height = info.height;
        whole.rgba.assign(video.picture(), video.picture() + std::size_t(info.width) * std::size_t(info.height) * 4);
        Image frame = crop_image(whole, cx, cy, cw, ch);
        if (!frames.empty() && frame_difference(frames.back(), frame) < kDuplicate) {
            ++duplicates;
            continue;
        }
        frames.push_back(std::move(frame));
        times.push_back(t);
    }
    const int kept = int(frames.size());
    const int visited = kept + duplicates;

    // ---- background ----------------------------------------------------------------------------------------------------
    Json backgroundInfo;
    if (keyBackground) {
        ClipBackgroundOptions bo;
        bo.colour = background;
        bo.tolerance = float(tolerance);
        auto keyed = key_clip_background(frames, bo);
        if (!keyed.ok()) arg_error(cmd, "/background", keyed.error().message, keyed.error().hint);
        backgroundInfo = Json::object({{"colour", hex_of(keyed->colour)},
                                       {"measured", !background.has_value()},
                                       {"coverage", round_to(double(keyed->coverage), 1000)}});
        if (!background) backgroundInfo["borderShare"] = double(keyed->borderShare);
        if (keyed->coverage <= 0.0f)
            warnings.push_back("Nothing became transparent: raise `tolerance` or give `background` as a colour.");
        else if (keyed->coverage > 0.95f)
            warnings.push_back("More than 95% of the frames became transparent: `tolerance` may be too high, or the "
                               "subject is close to the background colour.");
    }

    // ---- the loop ------------------------------------------------------------------------------------------------------
    int start = 0, end = kept - 1;
    double seam = 0;
    {
        std::vector<Image> small;
        small.reserve(frames.size());
        for (const Image& f : frames) small.push_back(reduced(f));
        if (loopWanted) {
            auto loop = best_loop(small, std::min(minLoop, kept));
            if (!loop.ok()) fail("invalid_argument", loop.error().message, loop.error().hint);
            start = loop->start;
            end = loop->end;
            seam = loop->seamError;
        } else if (kept > 1) {
            seam = frame_difference(small.back(), small.front());
        }
    }
    const int length = end - start + 1;
    std::vector<Image> clip(std::make_move_iterator(frames.begin() + start),
                            std::make_move_iterator(frames.begin() + end + 1));
    if (loopWanted && kept > 1 && kept <= minLoop)
        warnings.push_back(
            std::format("Only {} frames were kept, not more than `minLoopFrames` ({}), so the whole run is the "
                        "clip and no loop was looked for. Sample a longer range (`from`/`to`) or a higher `fps`.",
                        kept, minLoop));
    else if (loopWanted && kept > 1 && length >= kept)
        warnings.push_back(std::format(
            "No loop shorter than the whole {}-frame run was found: the clip may not repeat. Look at the sheet with "
            "assets.preview_sheet, sample a longer range (`from`/`to`) or lower `minLoopFrames`.",
            kept));
    if (loopWanted && length >= 3) {
        std::vector<const Image*> ptrs;
        for (const Image& f : clip) ptrs.push_back(&f);
        if (auto w = assets_detail::loop_seam_warning(ptrs, "")) warnings.push_back(*w);
    }

    // ---- trim to the common ink box ------------------------------------------------------------------------------------
    InkBox box;
    for (const Image& f : clip) {
        const InkBox b = ink_box(f);
        if (b.empty) continue;
        if (box.empty) {
            box = b;
        } else {
            box.x0 = std::min(box.x0, b.x0);
            box.y0 = std::min(box.y0, b.y0);
            box.x1 = std::max(box.x1, b.x1);
            box.y1 = std::max(box.y1, b.y1);
        }
    }
    if (box.empty)
        fail("invalid_argument", "Nothing is visible in the frames: every pixel is transparent.",
             keyBackground ? "The background key removed everything: lower `tolerance`, or give `background` as the "
                             "colour of the background (not of the subject)."
                           : "Check `crop`, `from` and `to` against the video.");
    for (Image& f : clip) f = crop_image(f, box.x0, box.y0, box.width(), box.height());
    const int fw = box.width(), fh = box.height();

    // ---- the sheet -----------------------------------------------------------------------------------------------------
    const int columns = columnsArg > 0 ? std::min(columnsArg, length) : int(std::ceil(std::sqrt(double(length))));
    const int rows = (length + columns - 1) / columns;
    const std::uint64_t sheetW = std::uint64_t(columns) * std::uint64_t(fw),
                        sheetH = std::uint64_t(rows) * std::uint64_t(fh);
    if (sheetW > std::uint64_t(kMaxSheetSide) || sheetH > std::uint64_t(kMaxSheetSide) ||
        sheetW * sheetH > kMaxSheetPixels)
        fail("too_large",
             std::format("The sheet would be {}x{} px ({} frames of {}x{} in {} columns); the limit is {} px a side "
                         "and {} million pixels.",
                         sheetW, sheetH, length, fw, fh, columns, kMaxSheetSide, kMaxSheetPixels / 1000000),
             "Pass a `crop` around the subject, lower `fps` so the loop has fewer frames, or set `columns` so the "
             "grid is squarer.");
    Image sheetImage;
    sheetImage.width = int(sheetW);
    sheetImage.height = int(sheetH);
    sheetImage.rgba.assign(std::size_t(sheetW) * std::size_t(sheetH) * 4, 0);
    for (int i = 0; i < length; ++i) {
        const int ox = (i % columns) * fw, oy = (i / columns) * fh;
        for (int y = 0; y < fh; ++y)
            std::copy_n(&clip[std::size_t(i)].rgba[std::size_t(y) * std::size_t(fw) * 4], std::size_t(fw) * 4,
                        &sheetImage.rgba[(std::size_t(oy + y) * std::size_t(sheetW) + std::size_t(ox)) * 4]);
    }

    // The clip plays at the speed of the video: dropped duplicates were held frames, so the rate falls with them.
    const double clipFps = std::clamp(round_to(fps * double(kept) / double(visited), 100), 0.01, 1000.0);
    assets_detail::SheetClip sc;
    sc.name = clipName;
    sc.firstFrame = 0;
    sc.lastFrame = length - 1;
    sc.fps = clipFps;
    sc.loop = loopWanted;
    const Json sheet = assets_detail::sheet_entry(columns, rows, fw, fh, length, {sc});

    if (loopWanted && kept > 1 && seam > 0.02)
        warnings.push_back(std::format(
            "The loop's seam is poor (error {:.3f}, 0 is perfect): the picture after frame {} does not look like frame "
            "0, so a jump shows when it repeats. Sample a longer range, lower `minLoopFrames`, or fix it with "
            "image.sheet_fix.",
            seam, length - 1));
    if (std::max(sheetImage.width, sheetImage.height) > 4096)
        warnings.push_back(std::format("The sheet is {}x{} px; many mobile GPUs cannot sample a texture over 4096 px.",
                                       sheetImage.width, sheetImage.height));

    Json result = Json::object({{"dryRun", dryRun}, {"written", false}});
    if (!dryRun) {
        write_png_file(projectDir, outRel, sheetImage);
        {
            assets_detail::ProjectRootGuard root(projectDir);
            auto r = assets::update_entry(outRel, [&](Json& e) {
                e.erase("analysis");  // the numbers of the old picture
                e["sheet"] = sheet;
            });
            if (!r.ok()) fail("failed", r.error().message, r.error().hint);
        }
        result["written"] = true;
        result["out"] = outRel;
        auto png = resolve_project_path(projectDir, outRel);
        if (png.ok()) result["$image"] = assets_detail::image_member(*png, false);
    } else {
        result["$image"] =
            assets_detail::image_member(assets_detail::write_temporary_picture(projectDir, sheetImage, "sheet"), true);
        result["wouldWrite"] = outRel;
    }
    result["source"] = *norm;
    result["video"] = Json::object({{"width", info.width},
                                    {"height", info.height},
                                    {"fps", round_to(info.fps, 100)},
                                    {"duration", round_to(info.duration, 1000)}});
    result["sampled"] = Json::object({{"fps", round_to(fps, 100)},
                                      {"from", round_to(from, 1000)},
                                      {"to", round_to(to, 1000)},
                                      {"frames", visited},
                                      {"duplicatesDropped", duplicates},
                                      {"kept", kept}});
    result["loop"] = Json::object({{"enabled", loopWanted},
                                   {"start", start},
                                   {"end", end},
                                   {"frames", length},
                                   {"startTime", round_to(times[std::size_t(start)], 1000)},
                                   {"endTime", round_to(times[std::size_t(end)], 1000)},
                                   {"seamError", round_to(seam, 10000)}});
    if (!backgroundInfo.is_null()) result["background"] = backgroundInfo;
    result["imageSize"] = Json::array({sheetImage.width, sheetImage.height});
    result["frameSize"] = Json::array({fw, fh});
    result["croppedFrom"] = Json::array({cw, ch});
    result["sheet"] = sheet;
    if (!warnings.empty()) result["warnings"] = warnings;
    Json steps = Json::array();
    if (dryRun)
        steps.push_back("Run it again without dryRun to write '" + outRel + "' and its `sheet` entry in assets.json.");
    steps.push_back("Look at the result: assets.preview_sheet {\"path\":\"" + outRel +
                    "\"} plays the clip and checks the seam and the cells.");
    steps.push_back("To steady the feet on one baseline or change the timing: image.sheet_fix {\"path\":\"" + outRel +
                    "\"}.");
    for (const std::string& s : assets_detail::sheet_next_steps(outRel, sheet, clipFps)) steps.push_back(s);
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

void register_sheet_video_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "image.sheet_from_video";
    info.category = "assets";
    info.readOnly = false;
    info.summary =
        "Turn an imported video into a looping sprite sheet: sample frames, key the background, pick the loop.";
    info.description =
        "Decodes an imported video (the .mpg that assets.import makes; no ffmpeg here) with the engine's own decoder: "
        "samples frames at `fps` between `from` and `to`, crops (`crop`), drops repeated frames, keys one background "
        "colour "
        "out of all of them (`background`: \"auto\" measures it from the borders, or \"#00ff00\"; default \"none\"), "
        "picks "
        "the shortest loop that repeats best (`minLoopFrames`; `loop: false` keeps the whole run), trims to the common "
        "box "
        "and writes a PNG (`out`, default <video>_sheet.png) with a `sheet` entry and one clip (`clip`) in "
        "assets.json. "
        "The clip plays at the video's speed. Example: "
        "{\"path\":\"assets/video/walk.mpg\",\"fps\":12,\"background\":\"auto\",\"clip\":\"walk\"}." FA_COMMAND_DETAILS
        " Result: the video, what was sampled and how many duplicates were dropped, the loop (start, end, times, seam "
        "error, 0 is perfect) with a warning when the seam is poor, the background colour used, the sheet, `$image` "
        "and "
        "nextSteps (assets.preview_sheet to look at it, image.sheet_fix to steady it). An existing `out` is replaced. "
        "Limits: " +
        std::to_string(kMaxSampledFrames) + " sampled frames, " + std::to_string(kMaxWorkPixels / 1000000) +
        " million pixels held while sampling and a sheet up to " + std::to_string(kMaxSheetSide) +
        " px a side; the errors say which argument to lower.";
    info.inputSchema = Json::parse(R"({
      "type":"object","required":["path"],
      "properties":{
        "path":{"type":"string","description":"The imported video: a project-relative .mpg (assets.import converts an mp4, mov or webm to one), e.g. \"assets/video/walk.mpg\"."},
        "fps":{"type":"number","exclusiveMinimum":0,"maximum":60,"description":"Frames sampled per second of video, up to 60. Default: the video's own rate."},
        "from":{"type":"number","minimum":0,"description":"Seconds into the video where sampling starts. Default 0."},
        "to":{"type":"number","minimum":0,"description":"Seconds into the video where sampling stops. Default: the end."},
        "crop":{"type":"object","description":"The part of the video to keep, in video pixels. Default: the whole picture.",
          "properties":{
            "x":{"type":"integer","minimum":0,"description":"Left edge. Default 0."},
            "y":{"type":"integer","minimum":0,"description":"Top edge. Default 0."},
            "w":{"type":"integer","minimum":1,"description":"Width. Default: to the right edge."},
            "h":{"type":"integer","minimum":1,"description":"Height. Default: to the bottom edge."}}},
        "background":{"type":"string","description":"The flat background to make transparent: \"auto\" (measured from the borders of all the frames, one colour for the clip), a colour like \"#00ff00\", or \"none\" (default) to keep the picture opaque."},
        "tolerance":{"type":"number","minimum":0,"maximum":1,"default":0.1,"description":"How far from the background colour a pixel may be and still be background (perceptual distance, as image.remove_background). Raise it for noisy video."},
        "loop":{"type":"boolean","default":true,"description":"Pick the best looping part of the run (true), or keep every frame and play it once (false)."},
        "minLoopFrames":{"type":"integer","minimum":1,"maximum":256,"default":4,"description":"The fewest frames the chosen loop may have."},
        "columns":{"type":"integer","minimum":1,"maximum":256,"description":"Frames per row of the sheet. Default: a near-square grid."},
        "out":{"type":"string","x-fa-path":"write","description":"The project-relative .png to write. Default: <video name>_sheet.png next to the video. An existing file is replaced."},
        "clip":{"type":"string","description":"The name of the clip in the sheet entry. Default: the video's file name without extension."},
        "dryRun":{"type":"boolean","default":false,"description":"Work out the sheet and return it as $image (a temporary file) without writing the PNG or assets.json."}
      }})");
    add_image_command(
        registry, info, [projectDir](const Json& args) { return image_sheet_from_video(projectDir, args); }, false);
}

}  // namespace fa::imgedit
