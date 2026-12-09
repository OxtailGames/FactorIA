// review.compare: the game captured at matching points next to a reference (a picture, a video or the style reference that rules an
// authority), the differences per dimension (fa/tooling/image_compare.h) and a side-by-side picture stored like a review sheet.
// It only measures and shows: what to do about it is the critic's job (docs/AI_GUIDE.md, "Compare with a reference").
#include <algorithm>
#include <array>
#include <cmath>
#include <format>
#include <memory>
#include <set>

#include "assets_internal.h"
#include "assets_shots.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image_tools.h"
#include "fa/core/strings.h"
#include "fa/core/video.h"
#include "fa/platform/app.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/image_compare.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/review.h"
#include "fa/tooling/style_guide.h"
#include "headless_run.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kCommand = "review.compare";
constexpr int kMaxAt = 8;              // pictures (moments) one call compares
constexpr double kMaxAtSeconds = 600;  // the latest moment, in engine seconds after the scene loads
constexpr int kDefaultSize = 256;
constexpr int kMinSize = 32;
constexpr int kMaxSize = 512;  // the side-by-side picture holds up to 8 pairs: 16 megapixels at most
// The most game time one call simulates, summed over its moments (a deterministic count of engine seconds, never wall time): a
// moment that would go over it is listed under `missing` and not simulated. At 60 steps a second: 54,000 fixed steps.
constexpr double kMaxTotalSeconds = 900;
constexpr int kWalkLimit = 5000;  // files looked at for a "did you mean"
constexpr int kTopLines = 3;      // differences written under each pair
constexpr int kMargin = 8;
constexpr int kLine = 16;

const std::array<const char*, 5> kAuthorities{"look", "palette", "ui", "motion", "camera"};

// The paths of the style references that rule `dimension` (one of kAuthorities), in the order the style lists them.
std::vector<std::string> style_references_for(const StyleGuide& guide, std::string_view dimension) {
    std::vector<std::string> paths;
    for (const StyleReference* r : references_for(guide, dimension)) paths.push_back(r->path);
    return paths;
}

bool is_authority(const std::string& name) {
    return std::any_of(kAuthorities.begin(), kAuthorities.end(), [&](const char* a) { return name == a; });
}

std::string lower_ext(const std::string& rel) { return to_lower(fs::extension(rel)); }
bool is_video_ext(const std::string& rel) { return lower_ext(rel) == ".mpg"; }
bool is_image_ext(const std::string& rel) {
    const std::string e = lower_ext(rel);
    return e == ".png" || e == ".jpg" || e == ".jpeg" || e == ".bmp" || e == ".tga";
}

[[noreturn]] void bad(const std::string& pointer, const std::string& what, const std::string& hint) {
    arg_error(kCommand, pointer, what, hint);
}

// Project files (project-relative, UTF-8) for which `want` is true, for a "did you mean". The work is a count of directory entries.
std::vector<std::string> project_files(const std::string& projectDir, bool (*want)(const std::string&)) {
    std::vector<std::string> out;
    std::error_code ec;
    const stdfs::path root = fs::os_path(stdfs::path(projectDir));
    stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
    int visited = 0;
    for (; !ec && it != end && visited < kWalkLimit; it.increment(ec), ++visited) {
        const std::string name = fs::path_to_utf8(it->path().filename());
        if (it->is_directory(ec) && !name.empty() && name[0] == '.') {
            it.disable_recursion_pending();
            continue;
        }
        if (!it->is_regular_file(ec)) continue;
        std::string rel = fs::path_to_utf8(stdfs::relative(it->path(), root, ec));
        std::replace(rel.begin(), rel.end(), '\\', '/');
        if (want(rel)) out.push_back(std::move(rel));
    }
    std::sort(out.begin(), out.end());
    return out;
}

bool is_scene_file(const std::string& rel) { return rel.find(".scene.json") != std::string::npos; }
bool is_reference_file(const std::string& rel) { return is_image_ext(rel) || is_video_ext(rel); }

struct Reference {
    std::string path;       // project-relative
    std::string authority;  // when it was picked by an authority name
    bool video = false;
    Image still;
    std::unique_ptr<VideoDecoder> decoder;
    VideoInfo info;
};

// The reference: a project picture or video, or the first style reference that rules an authority. Everything that can be wrong
// is reported here, before the game is started.
Reference open_reference(const std::string& projectDir, const std::string& given) {
    Reference ref;
    std::string rel = given;
    if (is_authority(given)) {
        const StyleParse style = load_style_guide(projectDir);
        const std::vector<std::string> list = style_references_for(style.guide, given);
        if (list.empty())
            bad("/reference",
                "no style reference rules \"" + given +
                    "\": none of style.references in assets.json has it in its "
                    "`authority` (a reference with no `authority` rules every dimension).",
                "Add one with style.add_reference {path, authority: [\"" + given +
                    "\"]}, or pass the picture or video's project path as `reference`.");
        rel = list.front();
        ref.authority = given;
    }
    auto norm = fs::normalize_checked(rel);
    if (!norm.ok() || norm->empty())
        bad("/reference", "'" + rel + "' is not a path inside the project.",
            "Use a project-relative path such as \"references/mood.png\", or one of: look, palette, ui, motion, "
            "camera.");
    ref.path = *norm;
    auto file = resolve_project_path(projectDir, ref.path);
    std::error_code ec;
    if (!file.ok() || !stdfs::is_regular_file(fs::os_path(*file), ec)) {
        std::vector<std::string> names = project_files(projectDir, is_reference_file);
        for (const char* a : kAuthorities) names.push_back(a);
        bad("/reference",
            "'" + given + "' is not a picture or video of the project and not an authority. " +
                did_you_mean(given, names),
            "Pass a project-relative .png, .jpg, .bmp, .tga or .mpg file, or an authority name (look, palette, ui, "
            "motion, "
            "camera) to use the style reference that rules it.");
    }
    const ImportLimits limits = project_import_limits_or_default(projectDir);
    if (!is_video_ext(ref.path) && !is_image_ext(ref.path))
        bad("/reference", "'" + ref.path + "' is neither a picture (PNG, JPG, BMP, TGA) nor an .mpg video.",
            "Use a PNG, JPG, BMP or TGA picture (save a .webp or .gif as PNG), or an .mpg video: assets.import "
            "{\"source\": \"clip.mp4\"} converts a video to MPEG-1 with ffmpeg.");
    if (auto big = check_file_size(*file, limits); !big.ok()) fail("too_large", big.error().message, big.error().hint);
    if (is_video_ext(ref.path)) {
        auto bytes = read_bytes(fs::os_path(*file));
        if (!bytes.ok()) fail("failed", bytes.error().message, bytes.error().hint);
        auto decoder =
            VideoDecoder::open(std::make_shared<const std::vector<std::uint8_t>>(std::move(*bytes)), ref.path, limits);
        if (!decoder.ok()) bad("/reference", decoder.error().message, decoder.error().hint);
        ref.video = true;
        ref.decoder = std::move(*decoder);
        ref.info = ref.decoder->info();
    } else {
        auto img = load_image(fs::os_path(*file), limits);
        if (!img.ok()) bad("/reference", "'" + ref.path + "' cannot be read: " + img.error().message, img.error().hint);
        ref.still = std::move(*img);
    }
    return ref;
}

// The reference picture at `at` seconds: a still is the same for every moment. "" or why not.
std::string reference_picture(Reference& ref, double at, Image& out) {
    if (!ref.video) {
        out = ref.still;
        return {};
    }
    if (!ref.decoder->seek(at) || !ref.decoder->picture())
        return std::format("the video has no picture at {:.2f} s", at);
    out.width = ref.info.width;
    out.height = ref.info.height;
    out.rgba.assign(ref.decoder->picture(),
                    ref.decoder->picture() + std::size_t(out.width) * std::size_t(out.height) * 4);
    return {};
}

std::string project_main_scene(const std::string& projectDir) {
    auto project = load_json_file((stdfs::path(projectDir) / "factoria.json").generic_string());
    if (project.ok() && project->is_object() && project->contains("mainScene") && (*project)["mainScene"].is_string())
        return (*project)["mainScene"].get<std::string>();
    return "scenes/main.scene.json";
}

Json difference_json(const ImageDifference& d) {
    return Json::object({{"dimension", d.dimension},
                         {"measured", d.measured},
                         {"game", d.game},
                         {"reference", d.reference},
                         {"severity", d.severity},
                         {"summary", d.summary},
                         {"fix", d.fix},
                         {"details", d.details}});
}

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

// One list for the whole call: per dimension the mean of the measured pairs, with the words of the pair that differs most.
std::vector<ImageDifference> aggregate(const std::vector<std::vector<ImageDifference>>& pairs,
                                       const std::vector<double>& ats) {
    std::vector<ImageDifference> out;
    for (const char* dim : {"palette", "value", "saturation", "silhouette", "uiScale"}) {
        ImageDifference sum;
        sum.dimension = dim;
        int measured = 0, seen = 0;
        double worst = -1;
        std::size_t worstPair = 0;
        const ImageDifference* worstDiff = nullptr;
        for (std::size_t p = 0; p < pairs.size(); ++p)
            for (const ImageDifference& d : pairs[p]) {
                if (d.dimension != dim) continue;
                ++seen;
                if (!worstDiff || d.severity > worst || (!worstDiff->measured && d.measured)) {
                    worstDiff = &d;
                    worst = d.severity;
                    worstPair = p;
                }
                if (d.measured || d.game > 0) {
                    sum.game += d.game;
                    sum.reference += d.reference;
                    sum.severity += d.severity;
                    ++measured;
                }
                sum.measured = sum.measured || d.measured;
            }
        if (!worstDiff) continue;
        if (measured > 0) {
            sum.game = round3(sum.game / measured);
            sum.reference = round3(sum.reference / measured);
            sum.severity = round3(sum.severity / measured);
        }
        sum.details = worstDiff->details;
        const std::string at = seen > 1 ? std::format("At {:g} s: ", ats[worstPair]) : std::string();
        sum.summary = at + worstDiff->summary;
        sum.fix = worstDiff->fix.empty() ? std::string() : at + worstDiff->fix;
        out.push_back(std::move(sum));
    }
    std::stable_sort(out.begin(), out.end(),
                     [](const ImageDifference& a, const ImageDifference& b) { return a.severity > b.severity; });
    return out;
}

Image fit_into(const Image& src, int side) {
    const double scale = double(side) / double(std::max(src.width, src.height));
    return resize_area(src, std::max(1, int(std::lround(src.width * scale))),
                       std::max(1, int(std::lround(src.height * scale))));
}

struct ReservedSheet {
    std::string projectDir, id;
    bool keep = false;
    ~ReservedSheet() {
        if (!keep && !id.empty()) review_abandon(projectDir, id);
    }
};

struct PairResult {
    double at = 0;
    Image game, reference;
    std::vector<ImageDifference> differences;
};

Json compare_command(const std::string& projectDir, const Json& a) {
    if (!a.is_object())
        fail("invalid_argument", "review.compare expects an object.", "Pass {\"reference\": \"references/mood.png\"}.");
    check_arg_keys(kCommand, a, "", {"reference", "scene", "at", "size"});
    if (!a.contains("reference") || !a["reference"].is_string() || a["reference"].get<std::string>().empty())
        bad("/reference", "missing: the picture or video to compare the game with.",
            "Pass a project path such as \"references/mood.png\" or \"references/clip.mpg\", or an authority name: "
            "look, palette, "
            "ui, motion or camera (the style reference that rules it).");
    const std::string given = a["reference"].get<std::string>();

    // ---- the scene ----
    std::string scene;
    if (a.contains("scene") && !a["scene"].is_null()) {
        if (!a["scene"].is_string())
            bad("/scene", "expected a project path of a scene.", "Example: \"scenes/level1.scene.json\".");
        scene = a["scene"].get<std::string>();
    }
    const std::string sceneRel = scene.empty() ? project_main_scene(projectDir) : scene;
    {
        auto norm = fs::normalize_checked(sceneRel);
        auto file =
            norm.ok() && !norm->empty() ? resolve_project_path(projectDir, *norm) : Result<stdfs::path>(Error{"", ""});
        std::error_code ec;
        if (!file.ok() || !stdfs::is_regular_file(fs::os_path(*file), ec))
            bad("/scene",
                "the scene '" + sceneRel + "' does not exist in the project. " +
                    did_you_mean(sceneRel, project_files(projectDir, is_scene_file)),
                scene.empty()
                    ? "The project's mainScene (factoria.json) is missing: pass `scene` or fix mainScene."
                    : "Pass a project-relative path such as scenes/level1.scene.json, or leave scene out for the "
                      "project's mainScene.");
    }

    // ---- the moments ----
    std::vector<double> ats{0.0};
    if (a.contains("at") && !a["at"].is_null()) {
        ats.clear();
        const Json& at = a["at"];
        const bool list = at.is_array();
        if (!list && !at.is_number())
            bad("/at", "expected a number of seconds or a list of them.", "Example: [0, 2, 5].");
        if (list && (at.empty() || at.size() > std::size_t(kMaxAt)))
            bad("/at", std::format("expected 1 to {} moments.", kMaxAt),
                "Fewer moments, or call review.compare twice.");
        for (std::size_t i = 0; i < (list ? at.size() : 1); ++i) {
            const Json& v = list ? at[i] : at;
            const std::string pointer = list ? "/at/" + std::to_string(i) : "/at";
            if (!v.is_number() || !(v.get<double>() >= 0) || !(v.get<double>() <= kMaxAtSeconds))
                bad(pointer,
                    std::format("expected engine seconds after the scene loads, from 0 to {:g}.", kMaxAtSeconds),
                    "The game runs fixed steps from the start of the scene; 2.5 is two and a half game seconds.");
            ats.push_back(v.get<double>());
        }
    }
    int size = kDefaultSize;
    if (a.contains("size") && !a["size"].is_null()) {
        if (!a["size"].is_number_integer() || a["size"].get<long long>() < kMinSize ||
            a["size"].get<long long>() > kMaxSize)
            bad("/size", std::format("expected a whole number from {} to {}.", kMinSize, kMaxSize),
                "It is the longer side, in pixels, the pictures are compared and shown at.");
        size = int(a["size"].get<long long>());
    }

    // ---- the reference, checked against the moments before anything starts ----
    ProjectRootGuard root(projectDir);
    Reference ref = open_reference(projectDir, given);
    if (ref.video)
        for (std::size_t i = 0; i < ats.size(); ++i)
            if (!(ats[i] < ref.info.duration))
                bad(a["at"].is_array() ? "/at/" + std::to_string(i) : "/at",
                    std::format("{:g} s is at or past the end of '{}', which lasts {:.2f} s.", ats[i], ref.path,
                                ref.info.duration),
                    "The same `at` picks the frames of the video: use moments before its end.");

    // A process has one graphics device: when this one has it (the editor, a window) the game is captured in a child process.
    if (gfx_device_active()) return call_in_child(projectDir, kCommand, a, command_cancel_flag());

    // ---- the game, at each moment ----
    std::vector<PairResult> pairs(ats.size());
    std::vector<std::vector<std::array<double, 4>>> widgets(ats.size());
    std::vector<bool> haveWidgets(ats.size(), false);
    Json missing = Json::array();
    std::vector<std::string> warnings;
    {
        Engine engine;
        std::string err;
        if (!engine.init(tooling_detail::headless_engine_config(projectDir, sceneRel, true, RenderMode::OnDemand),
                         nullptr, &err)) {
            if (err.find("No renderer") != std::string::npos || err.find("graphics") != std::string::npos)
                no_gpu_error(kCommand, err,
                             "review.compare needs a GPU for the game's picture; compare pictures with "
                             "assets.check_art instead.");
            fail("failed",
                 "Cannot start the engine that films the game: " +
                     (err.empty() ? std::string("it did not start") : err),
                 "Check the scene with project.validate.");
        }
        struct Shutdown {
            Engine& e;
            ~Shutdown() { e.shutdown(); }
        } shutdown{engine};
        const double dt = engine.fixed_dt();
        const double budgetSteps = dt > 0 ? std::round(kMaxTotalSeconds / dt) : 0.0;
        double usedSteps = 0;
        // What the scripts reported while the game ran to a moment, once each, as warnings: a script that fails leaves an empty or
        // half-made frame, which must not be compared as if the game were fine.
        // The same error from a script that keeps failing is named once, at the first moment it was seen (its first error is the key).
        std::set<std::string> scriptErrorsSeen;
        auto note_script_errors = [&](double at) {
            const auto& errors = engine.scripts().errors();
            if (errors.empty()) return;
            if (!scriptErrorsSeen.insert(errors.front().to_string()).second) return;
            const std::string text = std::format(
                "A script failed by {:g} s: {}{} The picture may not show the game as intended.", at,
                errors.front().to_string(),
                errors.size() > 1 ? std::format(" (and {} more errors)", errors.size() - 1) : std::string());
            warnings.push_back(text);
        };
        for (std::size_t i = 0; i < ats.size(); ++i) {
            if (command_cancelled())
                fail("cancelled",
                     std::format("review.compare was cancelled after {} of {} moments; nothing was written.", i,
                                 ats.size()),
                     "Call review.compare again when you want the comparison; fewer moments are faster.");
            pairs[i].at = ats[i];
            engine.scripts().clear_errors();
            std::string loadError;
            if (!engine.load_scene(sceneRel, &loadError)) {
                missing.push_back(Json::object(
                    {{"at", ats[i]},
                     {"side", "game"},
                     {"why", "the scene did not load: " + (loadError.empty() ? std::string("unknown") : loadError)}}));
                continue;
            }
            const double steps = dt > 0 ? std::round(ats[i] / dt) : 0.0;
            if (usedSteps + steps > budgetSteps) {
                missing.push_back(Json::object(
                    {{"at", ats[i]},
                     {"side", "game"},
                     {"why", std::format("not simulated: the moments of one call may add up to {:g} game seconds and "
                                         "the ones before this one used {:g}",
                                         kMaxTotalSeconds, usedSteps * dt)}}));
                continue;
            }
            // The steps run in slices, so a cancelled call stops within a moment.
            for (double left = steps; left > 0; left -= 600) {
                if (command_cancelled())
                    fail("cancelled",
                         std::format("review.compare was cancelled during the moment at {:g} s; nothing was written.",
                                     ats[i]),
                         "Call review.compare again when you want the comparison; fewer moments are faster.");
                engine.step(int(std::min(left, 600.0)));
            }
            usedSteps += steps;
            note_script_errors(ats[i]);
            Image shot;
            std::string capErr;
            const bool captured = engine.capture_scaled(shot, 1.0, &capErr);
            note_script_errors(ats[i]);
            if (!captured) {
                if (capErr.find("No renderer") != std::string::npos)
                    no_gpu_error(kCommand, capErr, "review.compare needs a GPU for the game's picture.");
                missing.push_back(Json::object(
                    {{"at", ats[i]},
                     {"side", "game"},
                     {"why", capErr.empty() ? std::string("the picture could not be captured") : capErr}}));
                continue;
            }
            for (std::size_t p = 0; p + 3 < shot.rgba.size(); p += 4) {  // the GPU leaves premultiplied pixels
                const unsigned alpha = shot.rgba[p + 3];
                if (alpha == 0 || alpha == 255) continue;
                for (std::size_t k = 0; k < 3; ++k)
                    shot.rgba[p + k] = std::uint8_t(std::min(255u, (shot.rgba[p + k] * 255u + alpha / 2) / alpha));
            }
            pairs[i].game = std::move(shot);
            const CommandResult ui = engine.commands().call("ui.state", Json::object());
            if (ui.ok && ui.result.contains("widgets") && ui.result["widgets"].is_array()) {
                haveWidgets[i] = true;
                for (const Json& w : ui.result["widgets"]) {
                    if (w.value("visible", true) == false || !w.contains("rect") || !w["rect"].is_array() ||
                        w["rect"].size() != 4)
                        continue;
                    widgets[i].push_back({w["rect"][0].get<double>(), w["rect"][1].get<double>(),
                                          w["rect"][2].get<double>(), w["rect"][3].get<double>()});
                }
            }
        }
    }

    // ---- the pairs ----
    std::vector<std::size_t> done;
    for (std::size_t i = 0; i < pairs.size(); ++i) {
        PairResult& pr = pairs[i];
        if (pr.game.rgba.empty()) continue;
        if (std::string why = reference_picture(ref, ats[i], pr.reference); !why.empty()) {
            missing.push_back(Json::object({{"at", ats[i]}, {"side", "reference"}, {"why", why}}));
            continue;
        }
        ImageCompareOptions options;
        options.size = size;
        options.hasWidgets = haveWidgets[i];
        options.widgets = widgets[i];
        auto cmp = compare_images(pr.game, pr.reference, options);
        if (!cmp.ok()) {
            missing.push_back(Json::object({{"at", ats[i]}, {"side", "comparison"}, {"why", cmp.error().message}}));
            continue;
        }
        pr.differences = std::move(cmp->differences);
        done.push_back(i);
    }
    if (done.empty()) {
        const std::string why =
            missing.empty() ? std::string("nothing was captured") : missing[0].value("why", std::string());
        fail("failed", "No moment could be compared: " + why,
             "Nothing was written. Check that the scene loads (project.validate) and that the reference decodes.");
    }

    // ---- the picture: game | reference per pair, the top differences written under it ----
    struct Row {
        int y = 0;
        int h = 0;
    };
    const int cellW = size, rowH = kMargin + kLine + size + kMargin / 2 + kTopLines * kLine + kMargin;
    const int width = 2 * cellW + 3 * kMargin;
    const int height = int(done.size()) * rowH + kMargin;
    Image sheet;
    sheet.width = width;
    sheet.height = height;
    sheet.rgba.assign(std::size_t(width) * std::size_t(height) * 4, 255);
    fill_rect_rgb(sheet, 0, 0, width, height, {32, 32, 36});
    std::vector<Row> rows;
    for (std::size_t k = 0; k < done.size(); ++k) {
        const PairResult& pr = pairs[done[k]];
        const int y0 = int(k) * rowH + kMargin;
        rows.push_back({int(k) * rowH, rowH});
        draw_text(sheet, kMargin, y0, std::format("{}  at {:g} s: game | reference", k + 1, pr.at), 13,
                  {235, 235, 235});
        const Image g = fit_into(pr.game, size), r = fit_into(pr.reference, size);
        draw_over(sheet, g, kMargin, y0 + kLine);
        draw_over(sheet, r, 2 * kMargin + cellW, y0 + kLine);
        int shown = 0, ty = y0 + kLine + size + kMargin / 2;
        for (const ImageDifference& d : pr.differences) {
            if (shown >= kTopLines) break;
            if (!d.measured) continue;
            draw_text(
                sheet, kMargin, ty,
                std::format("{} {:.2f}: game {:g} / reference {:g}", d.dimension, d.severity, d.game, d.reference), 12,
                {200, 200, 210});
            ty += kLine;
            ++shown;
        }
    }

    // ---- the store ----
    ReviewOutcome reserved = review_reserve(projectDir);
    if (!reserved.ok) throw CommandError(reserved.code, reserved.message, reserved.hint);
    ReservedSheet guard{projectDir, reserved.value.value("id", std::string())};
    const std::string id = guard.id;
    const std::string dirRel = std::string(kReviewDir) + "/" + id;
    Json items = Json::array();
    Json pairsJson = Json::array();
    std::vector<ReviewThumb> thumbs;
    std::vector<std::vector<ImageDifference>> perPair;
    std::vector<double> perAt;
    for (std::size_t k = 0; k < done.size(); ++k) {
        const PairResult& pr = pairs[done[k]];
        const int n = int(k) + 1;
        const std::string gameRel = std::format("{}/pair-{:02d}-game.png", dirRel, n);
        const std::string refRel = std::format("{}/pair-{:02d}-reference.png", dirRel, n);
        for (const auto& [rel, img] : {std::pair<const std::string&, const Image&>{gameRel, pr.game},
                                       std::pair<const std::string&, const Image&>{refRel, pr.reference}}) {
            const std::vector<std::uint8_t> png = encode_png(img);
            auto written = fs::write_bytes(fs::path_to_utf8(project_file(projectDir, rel)), png.data(), png.size());
            if (!written.ok())
                fail("failed", "Cannot write " + rel + ": " + written.error().message, "Check that the disk has room.");
        }
        Json diffs = Json::array();
        for (const ImageDifference& d : pr.differences) diffs.push_back(difference_json(d));
        pairsJson.push_back(
            Json::object({{"at", pr.at}, {"game", gameRel}, {"reference", refRel}, {"differences", diffs}}));
        thumbs.push_back({n, crop_image(sheet, 0, rows[k].y, width, rows[k].h)});
        const ImageDifference* top = pr.differences.empty() ? nullptr : &pr.differences.front();
        items.push_back(
            Json::object({{"n", n},
                          {"type", "compare"},
                          {"label", std::format("at {:g} s", pr.at)},
                          {"source", ""},
                          {"candidate", false},
                          {"ok", true},
                          {"info", top ? top->summary : std::string()},
                          {"numbers", Json::object({{"at", pr.at}})},
                          {"thumb", std::format("thumbs/{:02d}.png", n)},
                          {"cell", Json::object({{"x", 0}, {"y", rows[k].y}, {"w", width}, {"h", rows[k].h}})},
                          {"picture", Json::object({{"x", 0}, {"y", rows[k].y}, {"w", width}, {"h", rows[k].h}})},
                          {"spec", Json::object({{"at", pr.at}, {"reference", ref.path}})}}));
        perPair.push_back(pr.differences);
        perAt.push_back(pr.at);
    }
    const std::vector<ImageDifference> total = aggregate(perPair, perAt);
    Json totalJson = Json::array();
    for (const ImageDifference& d : total) totalJson.push_back(difference_json(d));
    const bool complete = missing.empty();
    Json referenceJson = Json::object({{"path", ref.path}, {"kind", ref.video ? "video" : "image"}});
    if (!ref.authority.empty()) referenceJson["authority"] = ref.authority;
    if (ref.video) referenceJson["duration"] = round3(ref.info.duration);
    Json manifest = Json::object(
        {{"label", "Game against " + ref.path},
         {"columns", 1},
         {"rows", int(done.size())},
         {"thumbSize", size},
         {"picture", Json::object({{"path", dirRel + "/sheet.png"}, {"width", width}, {"height", height}})},
         {"dropDir", kReviewDropDir},
         {"meta", Json::object({{"kind", "compare"}, {"reference", ref.path}, {"scene", sceneRel}})},
         {"items", items},
         {"picked", nullptr},
         {"warnings", warnings}});
    ReviewOutcome committed = review_commit(projectDir, id, manifest, sheet, thumbs);
    if (!committed.ok) throw CommandError(committed.code, committed.message, committed.hint);
    guard.keep = true;

    Json result = Json::object({{"id", id},
                                {"dir", dirRel},
                                {"picture", committed.value["picture"]},
                                {"reference", referenceJson},
                                {"scene", sceneRel},
                                {"size", size},
                                {"pairs", pairsJson},
                                {"differences", totalJson},
                                {"complete", complete},
                                {"warnings", warnings}});
    if (!complete) result["missing"] = missing;
    result["$image"] = Json::object(
        {{"path", fs::path_to_utf8(project_file(projectDir, dirRel + "/sheet.png"))}, {"mimeType", "image/png"}});
    Json steps = Json::array();
    steps.push_back("Show the picture: the game is on the left and the reference on the right of each pair.");
    if (!total.empty() && total.front().measured && total.front().severity > 0)
        steps.push_back("Fix the biggest difference first (" + total.front().dimension + "): " + total.front().fix);
    if (!warnings.empty())
        steps.push_back("A script failed while the game ran (see `warnings`): fix it first, or the pictures compare a "
                        "game that did not run as intended.");
    if (!complete)
        steps.push_back("Not every moment was compared (see `missing`): the numbers cover only the pairs listed.");
    steps.push_back("review.list and review.info show this sheet later.");
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

void register_review_compare_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "review";
    info.readOnly = false;
    info.summary =
        "Capture the game next to a reference picture or video and list the biggest differences: palette, value, "
        "saturation, silhouette and UI scale.";
    info.description =
        "Measures and shows; it changes nothing in the game. Captures the game headless after each moment of `at` and "
        "compares "
        "each capture with a reference picture, .mpg video frame or style authority: palette, value, saturation, "
        "silhouette and "
        "uiScale, each with both numbers, a severity, a summary and a fix hint, biggest first. The picture is a review "
        "sheet. "
        "Details: docs/assets/ASSETS_REVIEW.md, \"Comparing with a reference: review.compare\"." FA_COMMAND_DETAILS
        "The game is started headless (fixed steps, engine time), loaded at `scene` and captured after each moment of "
        "`at` (engine "
        "seconds after the scene loads); each capture is paired with the reference: a picture is used for every "
        "moment, a video "
        "(.mpg) gives the frame at the same `at`, and an authority name (look, palette, ui, motion, camera) picks the "
        "style "
        "reference (style.references in assets.json) that rules it. Each pair is measured on both pictures: palette "
        "(the dominant "
        "colours matched one by one in OKLab, and the reference colours the game lacks), value (median lightness and "
        "the 5th to "
        "95th percentile range), saturation (median chroma and spread), silhouette (edge density and foreground "
        "coverage) and "
        "uiScale (the game's widgets from ui.state; the reference side is never guessed from pixels, so it is reported "
        "measured:false with the reason). `severity` is 0 to 1 (how each is scaled is in fa/tooling/image_compare.h); "
        "the list "
        "averages the measured pairs. The pictures are stored as a review sheet (.factoria/review/sheet-NNNN/); "
        "review.list, "
        "review.info and review.cleanup see it. `complete` is false when a moment could not be captured or a video "
        "frame was "
        "missing (`missing` says which): never read a missing pair as a match. Result: {id, dir, picture: {path, "
        "width, height}, "
        "reference: {path, kind, authority?, duration?}, scene, size, pairs: [{at, game, reference, differences}], "
        "differences: "
        "[{dimension, measured, game, reference, severity, summary, fix, details}], complete, missing?, warnings, "
        "nextSteps, "
        "$image}. Needs a graphics device (from the editor it runs in a child process). Errors name the argument by "
        "JSON "
        "pointer: an unknown reference (with the closest pictures, videos and authority names), an authority no style "
        "reference "
        "rules, a moment at or past the end of the video, a scene that does not exist. A script that fails while the "
        "game runs "
        "to a moment is named in `warnings` (the picture may be empty or half made). The moments of one call may add "
        "up "
        "to 900 game seconds; one that would go over is not simulated and is listed under `missing`. A cancelled "
        "request stops between steps and writes nothing. Example: review.compare "
        "{\"reference\":\"references/mood.png\",\"at\":[0,3]}";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"additionalProperties", false},
         {"required", Json::array({"reference"})},
         {"properties",
          Json::object(
              {{"reference",
                path_property("read", "The picture (PNG, JPG, BMP, TGA) or .mpg video of the project to compare "
                                      "the game with, or one of look, palette, ui, motion, camera: the first style "
                                      "reference that rules that authority.")},
               {"scene",
                path_property("read", "Project path of the scene to capture. Default: the project's mainScene.")},
               {"at",
                Json::object({{"type", Json::array({"number", "array"})},
                              {"items", Json::object({{"type", "number"}, {"minimum", 0}, {"maximum", kMaxAtSeconds}})},
                              {"minimum", 0},
                              {"maximum", kMaxAtSeconds},
                              {"maxItems", kMaxAt},
                              {"description",
                               "Engine seconds after the scene loads at which the game is captured: a number or a "
                               "list of up to 8. A video reference gives the frame at the same time. Default [0]."}})},
               {"size",
                Json::object({{"type", "integer"},
                              {"minimum", kMinSize},
                              {"maximum", kMaxSize},
                              {"description", "The longer side, in pixels, the pictures are compared and shown at "
                                              "(default 256). Pictures of other sizes are resampled to it."}})}})}});
    registry.add(info, [projectDir](const Json& args) { return compare_command(projectDir, args); });
    declare_command_capabilities(registry, {{kCommand, capability_sets::writes_project()}});
}

}  // namespace fa::assets_detail
