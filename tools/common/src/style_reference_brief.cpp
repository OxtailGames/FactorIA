// style.reference_brief: what a reference of the house style (style.references) looks like, measured, as a contact sheet and a
// few lines of text the artist and the critic read. A video is sampled (the engine's own decoder, .mpg) and its cut rhythm is
// measured over every frame; a picture is one frame with no cuts. The summary is written from the numbers, no model.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <filesystem>
#include <format>
#include <map>

#include "assets_internal.h"
#include "assets_shots.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/core/video.h"
#include "fa/tooling/art_check.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/style_guide.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

namespace stdfs = std::filesystem;
using tooling_detail::arg_bool;
using tooling_detail::arg_int;
using tooling_detail::arg_string;

constexpr const char* kCommand = "style.reference_brief";
constexpr int kDefaultFrames = 12;
constexpr int kMaxFrames = 48;
constexpr int kMaxAnalysed = 3000;  // frames compared for the cuts; a longer video is compared every n-th frame
constexpr int kThumbWidth = 64;     // the frames are compared and measured at this width
constexpr int kCellWidth = 160;     // a cell of the sheet
constexpr int kCellPad = 6;
constexpr float kFont = 12.0f;
constexpr int kBriefVersion =
    2;  // 2: the summary no longer names the authority; a stem over 40 characters is cut (new folder)
constexpr int kMaxPalette = 6;

bool is_video_path(const std::string& rel) {
    const std::string ext = to_lower(fs::extension(rel));
    return ext == ".mpg";
}

double round2(double v) { return std::round(v * 100.0) / 100.0; }

Image thumbnail(const Image& src, int width) {
    if (src.width <= width) return src;
    return resize_area(src, width, std::max(1, int(std::lround(double(src.height) * width / src.width))));
}

// The mean absolute difference of the colour channels of two pictures of the same size, 0..1.
double picture_difference(const Image& a, const Image& b) {
    if (a.width != b.width || a.height != b.height || a.rgba.empty()) return 1.0;
    std::uint64_t sum = 0;
    for (std::size_t i = 0; i < a.rgba.size(); i += 4)
        for (std::size_t c = 0; c < 3; ++c) sum += std::uint64_t(std::abs(int(a.rgba[i + c]) - int(b.rgba[i + c])));
    return double(sum) / (255.0 * 3.0 * double(a.rgba.size() / 4));
}

double median_of(std::vector<double> v) {
    if (v.empty()) return 0;
    std::sort(v.begin(), v.end());
    const std::size_t n = v.size();
    return n % 2 ? v[n / 2] : 0.5 * (v[n / 2 - 1] + v[n / 2]);
}

std::string hex(const ArtColour& c) { return std::format("#{:02x}{:02x}{:02x}", c.r, c.g, c.b); }

// A colour in words: "dark blue", "light grey", "bright orange".
std::string colour_word(const ArtColour& c) {
    const double r = c.r / 255.0, g = c.g / 255.0, b = c.b / 255.0;
    const double hi = std::max({r, g, b}), lo = std::min({r, g, b});
    const double delta = hi - lo;
    const double sat = hi > 0 ? delta / hi : 0;
    if (hi < 0.12) return "black";
    if (sat < 0.12) return hi > 0.88 ? "white" : hi > 0.6 ? "light grey" : hi > 0.3 ? "grey" : "dark grey";
    double hue = 0;
    if (delta > 0) {
        if (hi == r)
            hue = std::fmod((g - b) / delta, 6.0);
        else if (hi == g)
            hue = (b - r) / delta + 2.0;
        else
            hue = (r - g) / delta + 4.0;
        hue *= 60.0;
        if (hue < 0) hue += 360.0;
    }
    const char* name = hue < 15    ? "red"
                       : hue < 45  ? "orange"
                       : hue < 70  ? "yellow"
                       : hue < 160 ? "green"
                       : hue < 195 ? "cyan"
                       : hue < 255 ? "blue"
                       : hue < 290 ? "purple"
                       : hue < 335 ? "pink"
                                   : "red";
    if (hue >= 15 && hue < 45 && hi < 0.6) name = "brown";
    std::string out = name;
    if (hi < 0.4)
        out = "dark " + out;
    else if (hi > 0.85 && sat < 0.5)
        out = "pale " + out;
    else if (sat > 0.8 && hi > 0.7)
        out = "bright " + out;
    return out;
}

struct Brief {
    std::string path;
    std::vector<std::string> authority;
    std::string note;
    bool isVideo = false;
    double duration = 0;
    std::vector<std::pair<double, Image>> frames;  // (time, thumbnail), the sampled ones
    std::vector<double> cutTimes;
    bool cutsMeasured = false;
    double analysedFrames = 0;
};

void decode_picture(const VideoDecoder& v, Image& out) {
    out.width = v.info().width;
    out.height = v.info().height;
    out.rgba.assign(v.picture(), v.picture() + std::size_t(out.width) * std::size_t(out.height) * 4);
}

// Samples `frames` pictures evenly over the video and looks for cuts over every (up to kMaxAnalysed) frame.
void analyse_video(const std::string& projectDir, const std::string& rel, int frames, const ImportLimits& limits,
                   Brief& brief) {
    auto file = resolve_project_path(projectDir, rel);
    if (!file.ok()) fail("invalid_argument", file.error().message, file.error().hint);
    if (auto big = check_file_size(*file, limits); !big.ok()) fail("too_large", big.error().message, big.error().hint);
    auto bytes = read_bytes(*file);
    if (!bytes.ok()) fail("failed", bytes.error().message, bytes.error().hint);
    auto decoder =
        VideoDecoder::open(std::make_shared<const std::vector<std::uint8_t>>(std::move(*bytes)), rel, limits);
    if (!decoder.ok()) fail("invalid_argument", decoder.error().message, decoder.error().hint);
    VideoDecoder& video = **decoder;
    const VideoInfo info = video.info();
    brief.isVideo = true;
    brief.duration = info.duration;
    const double fps = info.fps > 0 ? info.fps : 25.0;
    const double totalFrames = std::max(1.0, std::floor(info.duration * fps));
    const int stride = int(std::max(1.0, std::ceil(totalFrames / kMaxAnalysed)));
    const double step = double(stride) / fps;
    const int analysed = int(std::min(double(kMaxAnalysed), totalFrames));

    // The sampling times: the middle of each of `frames` equal parts of the video.
    std::vector<double> sampleAt;
    for (int k = 0; k < frames; ++k) sampleAt.push_back(info.duration * (k + 0.5) / frames);
    std::size_t nextSample = 0;

    std::vector<double> diffs;  // diffs[i] is the change from analysed frame i to i + 1
    std::vector<double> times;  // the time of analysed frame i
    // Only the frames that are compared (every `stride`-th: advance() skips the others without copying them) or sampled are
    // copied out of the decoder, and a picture the decoder shows twice in a row is not copied or resized again.
    Image previous, current;
    std::uint64_t shownSerial = 0;
    for (int i = 0; i < analysed; ++i) {
        if (i > 0) {
            video.advance(step);
            if (video.ended() && video.time() < double(i) * step - step) break;
        }
        const double at = video.time();
        const bool sampled = nextSample < sampleAt.size() && at + 0.5 * step >= sampleAt[nextSample];
        const bool same = i > 0 && video.picture_serial() == shownSerial;
        if (!same || sampled) {
            decode_picture(video, current);
            shownSerial = video.picture_serial();
        }
        if (!same) {
            Image small = thumbnail(current, kThumbWidth);
            if (i > 0) diffs.push_back(picture_difference(previous, small));
            previous = std::move(small);
        } else {
            diffs.push_back(0.0);
        }
        times.push_back(at);
        while (nextSample < sampleAt.size() && at + 0.5 * step >= sampleAt[nextSample]) {
            brief.frames.emplace_back(at, thumbnail(current, kCellWidth));
            ++nextSample;
        }
        if (video.ended()) break;
    }
    // Samples the run ended before reaching take the last picture, so the sheet always holds `frames` cells.
    while (brief.frames.size() < sampleAt.size() && !times.empty()) {
        Image last;
        decode_picture(video, last);
        brief.frames.emplace_back(times.back(), thumbnail(last, kCellWidth));
    }
    brief.analysedFrames = double(times.size());
    // A cut: a jump of the mean absolute difference of the colours (0..1, at 64 px wide) that is at least 0.12 and at least
    // four times the median of the 12 jumps around it (never less than 0.01), so a fast but steady video has no cuts.
    brief.cutsMeasured = diffs.size() >= 2;
    for (std::size_t i = 0; i < diffs.size(); ++i) {
        std::vector<double> around;
        for (std::size_t j = i >= 6 ? i - 6 : 0; j < std::min(diffs.size(), i + 7); ++j)
            if (j != i) around.push_back(diffs[j]);
        const double local = std::max(0.01, median_of(around));
        if (diffs[i] >= 0.12 && diffs[i] >= 4.0 * local) brief.cutTimes.push_back(times[i + 1]);
    }
}

void analyse_picture(const std::string& projectDir, const std::string& rel, const ImportLimits& limits, Brief& brief) {
    auto file = resolve_project_path(projectDir, rel);
    if (!file.ok()) fail("invalid_argument", file.error().message, file.error().hint);
    if (auto big = check_file_size(*file, limits); !big.ok()) fail("too_large", big.error().message, big.error().hint);
    auto bytes = read_bytes(*file);
    if (!bytes.ok()) fail("failed", bytes.error().message, bytes.error().hint);
    auto img = decode_image(bytes->data(), bytes->size(), limits, rel);
    if (!img.ok()) fail("invalid_argument", "'" + rel + "': " + img.error().message, img.error().hint);
    brief.frames.emplace_back(0.0, thumbnail(*img, kCellWidth));
}

Image build_sheet(const Brief& brief, std::vector<Json>& rects) {
    const int n = int(brief.frames.size());
    const int columns = std::min(n, 4);
    const int rows = (n + columns - 1) / columns;
    int cellW = 1, cellH = 1;
    for (const auto& f : brief.frames) {
        cellW = std::max(cellW, f.second.width);
        cellH = std::max(cellH, f.second.height);
    }
    const int labelH = int(kFont) + 6;
    Image sheet;
    sheet.width = columns * (cellW + kCellPad) + kCellPad;
    sheet.height = rows * (cellH + labelH + kCellPad) + kCellPad;
    sheet.rgba.assign(std::size_t(sheet.width) * std::size_t(sheet.height) * 4, 255);
    fill_rect_rgb(sheet, 0, 0, sheet.width, sheet.height, {34, 34, 40});
    for (int i = 0; i < n; ++i) {
        const int x = kCellPad + (i % columns) * (cellW + kCellPad);
        const int y = kCellPad + (i / columns) * (cellH + labelH + kCellPad);
        const Image& pic = brief.frames[std::size_t(i)].second;
        draw_over(sheet, pic, x, y);
        const std::string label =
            brief.isVideo ? std::format("{:.2f} s", brief.frames[std::size_t(i)].first) : std::string("still picture");
        draw_text(sheet, x, y + cellH + 2, label, kFont, {225, 225, 230});
        rects.push_back(Json::object({{"x", x}, {"y", y}, {"width", pic.width}, {"height", pic.height}}));
    }
    return sheet;
}

std::string authority_words(const std::vector<std::string>& authority) {
    if (authority.empty()) return "every dimension (look, palette, ui, motion, camera)";
    std::string out;
    for (const std::string& a : authority) out += (out.empty() ? "" : ", ") + a;
    return out;
}

std::string pace_words(double perMinute) {
    if (perMinute >= 40) return "very fast cutting";
    if (perMinute >= 15) return "fast cutting";
    if (perMinute >= 5) return "moderate cutting";
    if (perMinute > 0) return "slow cutting";
    return "no cuts";
}

struct Numbers {
    std::vector<ArtColour> palette;
    double valueLow = 0, valueHigh = 0;
    int cutCount = 0;
    double perMinute = 0, medianShot = 0;
};

Numbers measure_numbers(const Brief& brief) {
    Numbers n;
    // One picture of every sampled frame, stacked, so the palette and the value range cover them all.
    Image stack;
    stack.width = kThumbWidth;
    for (const auto& f : brief.frames) {
        const Image t = thumbnail(f.second, kThumbWidth);
        if (t.width != kThumbWidth) continue;  // a picture narrower than the stack is measured on its own below
        stack.rgba.insert(stack.rgba.end(), t.rgba.begin(), t.rgba.end());
        stack.height += t.height;
    }
    if (stack.height == 0 && !brief.frames.empty()) stack = brief.frames.front().second;
    const ArtMeasure m = measure_art(stack);
    n.valueLow = m.valueLow;
    n.valueHigh = m.valueHigh;
    for (const ArtColour& c : m.colours) {
        bool close = false;
        for (const ArtColour& p : n.palette) {
            const int dr = int(c.r) - int(p.r), dg = int(c.g) - int(p.g), db = int(c.b) - int(p.b);
            close = close || dr * dr + dg * dg + db * db < 48 * 48;
        }
        if (!close) n.palette.push_back(c);
        if (int(n.palette.size()) >= kMaxPalette) break;
    }
    n.cutCount = int(brief.cutTimes.size());
    if (brief.isVideo && brief.duration > 0) {
        n.perMinute = round2(n.cutCount * 60.0 / brief.duration);
        std::vector<double> shots;
        double last = 0;
        for (double t : brief.cutTimes) {
            shots.push_back(t - last);
            last = t;
        }
        shots.push_back(std::max(0.0, brief.duration - last));
        n.medianShot = round2(median_of(shots));
    }
    return n;
}

std::string write_summary(const Brief& brief, const Numbers& n) {
    // What the reference rules and the note are not repeated here: the prompt prints them next to the summary, and a long note
    // would push the cut rhythm out of the characters the prompt keeps. `authority` is in brief.json next to the summary.
    std::string s = "Palette: ";
    if (n.palette.empty()) s += "none measured";
    for (std::size_t i = 0; i < n.palette.size(); ++i)
        s += std::format("{}{} ({})", i ? ", " : "", colour_word(n.palette[i]), hex(n.palette[i]));
    s += std::format(". Value range {:.2f} to {:.2f} ({}).", n.valueLow, n.valueHigh,
                     n.valueHigh - n.valueLow < 0.35   ? "narrow, low contrast"
                     : n.valueHigh - n.valueLow > 0.75 ? "wide, from near black to near white"
                                                       : "medium contrast");
    if (!brief.isVideo) return s + " A still picture: no motion.";
    if (!brief.cutsMeasured) return s + " Motion: the video is too short to measure its cuts.";
    s += std::format(" Motion rhythm: {} cuts in {:.1f} s ({:.1f} per minute, median shot {:.2f} s): {}.", n.cutCount,
                     brief.duration, n.perMinute, n.medianShot, pace_words(n.perMinute));
    return s;
}

// The size and time of the file plus what the brief says about it, so a changed file, count of frames or authority makes a new brief.
std::string stamp_of(const std::string& projectDir, const std::string& rel, int frames, const StyleReference& ref) {
    auto file = resolve_project_path(projectDir, rel);
    std::error_code ec;
    std::uint64_t size = 0;
    long long time = 0;
    if (file.ok()) {
        size = std::uint64_t(stdfs::file_size(*file, ec));
        time = (long long)stdfs::last_write_time(*file, ec).time_since_epoch().count();
    }
    return std::format("v{}:{}:{}:{}:{}:{}", kBriefVersion, size, time, frames, authority_words(ref.authority),
                       ref.note);
}

Json brief_one(const std::string& projectDir, const StyleReference& ref, const std::string& rel, int frames,
               bool overwrite, const ImportLimits& limits) {
    const std::string dirRel = reference_brief_dir(rel);
    const stdfs::path dir = stdfs::path(projectDir) / stdfs::path(dirRel);
    const std::string stamp = stamp_of(projectDir, rel, frames, ref);
    const stdfs::path briefFile = dir / "brief.json";
    const stdfs::path sheetFile = dir / "sheet.png";
    std::error_code ec;
    if (!overwrite && stdfs::exists(sheetFile, ec)) {
        if (auto text = tooling_detail::read_file(briefFile)) {
            Json old = Json::parse(*text, nullptr, false);
            if (old.is_object() && old.value("stamp", std::string()) == stamp) {
                Json out = old;
                out["reused"] = true;
                out["dir"] = dirRel;
                out["sheet"] = dirRel + "/sheet.png";
                out["$image"] = image_member(sheetFile, false);
                return out;
            }
        }
    }
    Brief brief;
    brief.path = rel;
    brief.authority = ref.authority;
    brief.note = ref.note;
    if (is_video_path(rel))
        analyse_video(projectDir, rel, frames, limits, brief);
    else
        analyse_picture(projectDir, rel, limits, brief);
    if (brief.frames.empty())
        fail("failed", "'" + rel + "' gave no picture to look at.",
             "Check that the file plays: image.sheet_from_video {\"path\":\"" + rel +
                 "\"} samples a video the same way, "
                 "and assets.import converts a video that is not an .mpg.");
    std::vector<Json> rects;
    const Image sheet = build_sheet(brief, rects);
    const Numbers n = measure_numbers(brief);

    Json frameList = Json::array();
    for (std::size_t i = 0; i < brief.frames.size(); ++i)
        frameList.push_back(Json::object({{"at", round2(brief.frames[i].first)}, {"picture", rects[i]}}));
    Json palette = Json::array();
    for (const ArtColour& c : n.palette) palette.push_back(hex(c));
    Json cuts = Json::object({{"count", n.cutCount}, {"perMinute", n.perMinute}, {"medianShotSeconds", n.medianShot}});
    cuts["measured"] = brief.isVideo && brief.cutsMeasured;
    Json authority = Json::array();
    for (const std::string& a : ref.authority) authority.push_back(a);
    Json doc = Json::object({{"path", rel},
                             {"frames", frameList},
                             {"palette", palette},
                             {"cuts", cuts},
                             {"summary", write_summary(brief, n)},
                             {"authority", authority},
                             {"stamp", stamp}});
    if (brief.isVideo) doc["durationSeconds"] = round2(brief.duration);
    const std::vector<std::uint8_t> png = encode_png(sheet);
    std::string err;
    if (!tooling_detail::write_file(sheetFile, std::string_view(reinterpret_cast<const char*>(png.data()), png.size()),
                                    &err))
        fail("failed", err,
             "The brief is written under .factoria/references/ of the project: check that the folder is writable.");
    if (!tooling_detail::write_file(briefFile, doc.dump(2), &err))
        fail("failed", err,
             "The brief is written under .factoria/references/ of the project: check that the folder is writable.");
    Json out = doc;
    out["reused"] = false;
    out["dir"] = dirRel;
    out["sheet"] = dirRel + "/sheet.png";
    out["$image"] = image_member(sheetFile, false);
    return out;
}

Json reference_brief(const std::string& projectDir, const Json& a) {
    check_arg_keys(kCommand, a, "", {"path", "frames", "overwrite"});
    std::string wanted;
    if (a.contains("path") && !a["path"].is_null()) {
        if (!a["path"].is_string())
            arg_error(kCommand, "/path",
                      "expected a project-relative path, got " + describe_json_value(a["path"]) + ".",
                      "Use a path listed in style.references, or leave `path` out to brief them all.");
        wanted = fs::normalize(a["path"].get<std::string>());
    }
    long frames = kDefaultFrames;
    if (a.contains("frames") && !a["frames"].is_null()) {
        if (!a["frames"].is_number_integer() || a["frames"].get<long long>() < 1 ||
            a["frames"].get<long long>() > kMaxFrames)
            arg_error(kCommand, "/frames",
                      "expected a whole number from 1 to " + std::to_string(kMaxFrames) + ", got " +
                          describe_json_value(a["frames"]) + ".",
                      "Twelve frames (the default) fit one sheet; a long video may want more.");
        frames = long(a["frames"].get<long long>());
    }
    const bool overwrite = arg_bool(a, "overwrite", false);

    ProjectRootGuard root(projectDir);
    require_usable_manifest(projectDir);
    const StyleParse parsed = load_style_guide(projectDir);
    const std::vector<StyleReference>& refs = parsed.guide.references;
    if (refs.empty())
        arg_error(kCommand, "/path", "The house style has no references to brief.",
                  "Add one first: style.add_reference {\"path\":\"assets/style/mood.png\"} (a picture or an .mpg video "
                  "in the project).");
    std::vector<const StyleReference*> chosen;
    if (!wanted.empty()) {
        std::vector<std::string> names;
        for (const StyleReference& r : refs) {
            names.push_back(r.path);
            if (fs::normalize(r.path) == wanted) chosen.push_back(&r);
        }
        if (chosen.empty())
            arg_error(kCommand, "/path",
                      "'" + wanted + "' is not one of the style references. " + did_you_mean(wanted, names, 8),
                      "Add it with style.add_reference {\"path\":\"" + wanted +
                          "\"} first, or leave `path` out to brief every reference.");
    } else {
        for (const StyleReference& r : refs) chosen.push_back(&r);
    }
    const ImportLimits limits = project_import_limits_or_default(projectDir);
    Json briefs = Json::array(), skipped = Json::array();
    for (const StyleReference* r : chosen) {
        const std::string rel = fs::normalize(r->path);
        if (!fs::exists(rel)) {
            if (!wanted.empty())
                arg_error(kCommand, "/path", "'" + rel + "' does not exist in the project.",
                          "Put the file back, or remove the reference from assets.json style.references.");
            skipped.push_back(Json::object({{"path", rel}, {"reason", "the file does not exist in the project"}}));
            continue;
        }
        try {
            briefs.push_back(brief_one(projectDir, *r, rel, int(frames), overwrite, limits));
        } catch (const CommandError& e) {
            if (!wanted.empty()) throw;
            skipped.push_back(Json::object({{"path", rel}, {"reason", e.what()}, {"hint", e.hint}}));
        }
    }
    Json out = Json::object({{"briefs", briefs}, {"skipped", skipped}, {"complete", skipped.empty()}});
    if (briefs.size() == 1 && briefs[0].contains("$image")) out["$image"] = briefs[0]["$image"];
    out["next"] =
        "The artist and the art critic read these summaries from their prompts (docs.read ASSETS, \"House style\"); "
        "review.compare measures a picture of the game against a reference.";
    return out;
}

}  // namespace

void register_reference_brief_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "style.reference_brief";
    info.category = "assets";
    info.readOnly = false;
    info.summary = "Measure a style reference (a picture or an .mpg video) into a contact sheet and a short brief the "
                   "artist and the critic read: palette, value range and, for a video, its cut rhythm.";
    info.description =
        "For one reference of `style.references` (`path`) or all of them, writes `.factoria/references/<name>-<hash>/` "
        "with `sheet.png` and `brief.json` ({path, frames:[{at, picture}], palette, cuts:{count, perMinute, "
        "medianShotSeconds, measured}, summary}). A video (.mpg; assets.import converts other formats) is sampled at "
        "`frames` moments spread evenly (default 12) onto a sheet with the time under each cell; its palette is "
        "measured over all of them, and its cuts over every frame (at most 3000 frames; a longer video is compared "
        "every n-th frame)." FA_COMMAND_DETAILS
        "A cut is a jump of the mean colour difference between consecutive frames that is at least "
        "0.12 (of 1) and at least four times the median jump of the 12 frames around it. A still picture is one "
        "frame with the same palette and no cuts. The `summary` is plain text written from the numbers (palette in "
        "words and hex, "
        "value range, cut rhythm); the authority and the note are fields of brief.json next to it, and the prompts "
        "print them beside the summary; no model is called. The artist and the art critic roles "
        "list the references with their authority and this summary. A brief that is up to date (same file size and "
        "time, `frames`, authority and note) is reused (`reused: true`) unless `overwrite`. References are read, never "
        "copied into the game. Example: {\"path\":\"assets/style/trailer.mpg\",\"frames\":16}.";
    info.inputSchema = Json::parse(R"({"type":"object","additionalProperties":false,"properties":{
      "path":{"type":"string","description":"A path listed in style.references (style.add_reference adds one). Omit to brief every reference; one that cannot be read is listed under `skipped`."},
      "frames":{"type":"integer","minimum":1,"maximum":48,"default":12,"description":"How many frames of a video are sampled onto the sheet. A picture is one frame."},
      "overwrite":{"type":"boolean","default":false,"description":"Measure again even when the brief is up to date."}}})");
    registry.add(info, [projectDir](const Json& args) { return reference_brief(projectDir, args); });
    declare_command_capabilities(registry, {{"style.reference_brief", capability_sets::writes_project()}});
}

}  // namespace fa::assets_detail
