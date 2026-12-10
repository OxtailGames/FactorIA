// video.check and play.check: the commands over the video_check library (video_check.h). video.check reads an .avi directly and any
// other video (.mp4 .mov .webm .mkv .m4v) through ffmpeg, which turns it into a temporary Motion-JPEG + PCM .avi under .factoria/tmp
// (deleted afterwards); play.check checks the screenshots of a play session and, with replay, a recording of its input. Every
// finding that has a picture gets a PNG with its rectangle drawn under .factoria/video-check/<name>/ (or `out`).
//
// All the work is bounded by counts (maxFrames, the pictures of a session, the frames of a replay); the processes it starts have a
// time limit only as a safety net, far above what a normal video takes.
#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstdint>
#include <filesystem>
#include <format>
#include <functional>
#include <map>
#include <mutex>
#include <optional>
#include <random>

#include "assets_internal.h"
#include "fa/core/avi.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/process.h"
#include "fa/core/strings.h"
#include "fa/runtime/play_session.h"
#include "fa/tooling/export_settings.h"
#include "fa/tooling/play_auto.h"
#include "fa/tooling/video_check.h"
#include "util.h"
#include "video_check.h"

namespace fa {

namespace {

namespace vc = video_check;
namespace stdfs = std::filesystem;

constexpr const char* kVideoCheck = "video.check";
constexpr const char* kPlayCheck = "play.check";
constexpr const char* kOutRoot = ".factoria/video-check";
constexpr const char* kTmpDir = ".factoria/tmp";
constexpr std::size_t kMaxIntended = 1000;
constexpr std::size_t kMaxSessionPictures = 500;  // the pictures of a play session that are checked
constexpr std::int64_t kMaxReplayFrames =
    36000;                             // ten minutes at 60 Hz: a longer session is replayed up to here, or up to
                                       // what an .avi holds (replay_plan), whichever is fewer
constexpr int kReplayMaxWidth = 1280;  // the replay is drawn at most this wide (--render-scale), like the ffmpeg copy
constexpr double kAviBudgetBytes = 1.8e9;  // an .avi tops out at 2 GB (engine/core/src/avi.cpp); this leaves a margin
constexpr double kJpegBytesPerPixel =
    0.25;                               // what a frame of a game takes at the recorder's JPEG quality, on the high side
constexpr double kExtractFps = 10;      // pictures a second ffmpeg takes at most
constexpr int kExtractMaxWidth = 1280;  // the checks never look at more than this
constexpr double kSafetyTimeoutSeconds = 1800;  // an ffmpeg or a replay that takes longer is stopped

std::mutex g_ffmpegMutex;
std::optional<std::string> g_ffmpegOverride;  // set by tests

[[noreturn]] void bad(const char* command, const std::string& pointer, const std::string& what,
                      const std::string& hint) {
    throw CommandError("invalid_argument", std::format("{} {}: {}", command, pointer, what), hint);
}

std::string lower(std::string s) {
    for (char& c : s)
        if (c >= 'A' && c <= 'Z') c = char(c - 'A' + 'a');
    return s;
}

std::string tail_of(const std::string& text, std::size_t n = 600) {
    return text.size() > n ? "..." + text.substr(text.size() - n) : text;
}

// ---- arguments ---------------------------------------------------------------------------------------------------------

std::vector<std::string> store_ids() {
    std::vector<std::string> ids;
    for (const vc::StoreTarget& s : vc::store_targets()) ids.emplace_back(s.id);
    return ids;
}

std::string parse_store(const char* command, const Json& a) {
    if (!a.contains("store")) return vc::Options{}.store;
    if (!a["store"].is_string())
        bad(command, "/store", "must be a string, one of: " + join(store_ids(), ", ") + ".",
            "Pass the id of the place the video goes to, e.g. \"youtube\".");
    const std::string id = a["store"].get<std::string>();
    if (!vc::find_store_target(id))
        bad(command, "/store", "unknown store '" + id + "'. " + did_you_mean(id, store_ids()),
            "The stores: " + join(store_ids(), ", ") + ".");
    return id;
}

std::vector<vc::TimeRange> parse_intended(const char* command, const Json& a) {
    std::vector<vc::TimeRange> out;
    if (!a.contains("intended")) return out;
    const Json& list = a["intended"];
    if (!list.is_array())
        bad(command, "/intended", "must be an array of {\"t0\": seconds, \"t1\": seconds}.",
            "Name the stretches that are meant to be black or still, e.g. [{\"t0\":0,\"t1\":1.5}] for a fade in.");
    if (list.size() > kMaxIntended)
        bad(command, "/intended", std::format("has {} entries; at most {} are used.", list.size(), kMaxIntended),
            "Merge neighbouring stretches into one.");
    for (std::size_t i = 0; i < list.size(); ++i) {
        const std::string at = "/intended/" + std::to_string(i);
        const Json& e = list[i];
        if (!e.is_object()) bad(command, at, "must be an object {\"t0\": seconds, \"t1\": seconds}.", "");
        assets_detail::check_arg_keys(command, e, at, {"t0", "t1"});
        if (!e.contains("t0") || !e.contains("t1") || !e["t0"].is_number() || !e["t1"].is_number())
            bad(command, at, "needs the numbers t0 and t1 (seconds from the start of the video).", "");
        const double t0 = e["t0"].get<double>(), t1 = e["t1"].get<double>();
        if (!(std::isfinite(t0) && std::isfinite(t1) && t0 >= 0 && t1 > t0 && t1 <= vc::kMaxKnownTime))
            bad(command, at, std::format("t0 {} and t1 {} must be finite seconds with 0 <= t0 < t1.", t0, t1),
                "Give the stretch as seconds from the start: {\"t0\": 0, \"t1\": 1.5}.");
        out.push_back({t0, t1});
    }
    return out;
}

int parse_max_frames(const char* command, const Json& a) {
    if (!a.contains("maxFrames")) return vc::Options{}.maxFrames;
    const Json& v = a["maxFrames"];
    if (!v.is_number_integer()) bad(command, "/maxFrames", "must be a whole number.", "Use 3000 for a long recording.");
    const double d = v.get<double>();
    if (!(d >= 1 && d <= vc::kMaxFramesLimit))
        bad(command, "/maxFrames", std::format("is {} but must be from 1 to {}.", d, vc::kMaxFramesLimit),
            "The check samples the pictures of a long recording; 3000 is plenty.");
    return int(d);
}

std::string parse_text(const char* command, const Json& a, const char* key, bool required) {
    if (!a.contains(key)) {
        if (required) bad(command, std::string("/") + key, "is required.", "");
        return {};
    }
    if (!a[key].is_string() || a[key].get<std::string>().empty())
        bad(command, std::string("/") + key, "must be a non-empty string.", "");
    return a[key].get<std::string>();
}

// A folder name made of a file's name: letters, digits and ._- and any UTF-8 bytes stay, the rest becomes '_'.
std::string safe_name(std::string name) {
    for (char& c : name) {
        const bool plain = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '.' ||
                           c == '_' || c == '-' || (unsigned char)c >= 0x80;
        if (!plain) c = '_';
    }
    while (!name.empty() && name.front() == '.') name.erase(name.begin());
    // Windows drops the trailing dots of a folder name (a space was made '_' above) and reserves the device names (con, nul,
    // com1...), with or without an extension: a name that ends so, or starts with one, would not be the folder the results name.
    while (!name.empty() && name.back() == '.') name.pop_back();
    if (name.empty()) return "video";
    const std::string stem = lower(name.substr(0, name.find('.')));
    static const char* const kReserved[] = {"con", "prn", "aux", "nul"};
    bool reserved = std::find(std::begin(kReserved), std::end(kReserved), stem) != std::end(kReserved);
    if (stem.size() == 4 && (stem.compare(0, 3, "com") == 0 || stem.compare(0, 3, "lpt") == 0) && stem[3] >= '1' &&
        stem[3] <= '9')
        reserved = true;
    return reserved ? "_" + name : name;
}

// How `path` is written in results: relative to the project folder when it lies inside it, else absolute (UTF-8, forward slashes).
std::string spelling(const std::string& projectDir, const stdfs::path& path) {
    // The project folder can be spelled through a symbolic link (macOS /var -> /private/var) while `path` is resolved: try both.
    std::error_code ec;
    const stdfs::path root = fs::path_from_utf8(projectDir);
    const stdfs::path resolvedRoot = stdfs::weakly_canonical(root, ec);
    for (const stdfs::path& base : {root, resolvedRoot}) {
        if (base.empty()) continue;
        const stdfs::path rel = path.lexically_relative(base);
        if (!rel.empty() && *rel.begin() != "..") return fs::path_to_utf8(rel);
    }
    return fs::path_to_utf8(path);
}

// ---- where the pictures go ---------------------------------------------------------------------------------------------

struct OutFolder {
    stdfs::path dir;
    std::string text;          // as results spell it
    bool engineOwned = false;  // .factoria/video-check/<name>: emptied before the new pictures are written
};

OutFolder resolve_out(const std::string& projectDir, const Json& a, const char* command, const std::string& name) {
    OutFolder out;
    if (a.contains("out")) {
        const std::string given = parse_text(command, a, "out", false);
        out.dir = assets_detail::caller_output_file(projectDir, given, command);  // needs writeProject, before any work
    } else {
        out.dir = assets_detail::project_file(projectDir, std::string(kOutRoot) + "/" + safe_name(name));
        out.engineOwned = true;
    }
    out.text = spelling(projectDir, out.dir);
    return out;
}

// Empties an engine-owned folder (a check of the same name before), then makes sure the folder exists. A failure is a note: the
// pictures that can be written still are.
void prepare_folder(const OutFolder& out, std::vector<std::string>& notes) {
    std::error_code ec;
    if (out.engineOwned) {
        fs::remove_tree(out.dir, ec);
        if (ec) {
            notes.push_back("The pictures of the earlier check in " + out.text + " could not be deleted (" +
                            ec.message() + "); they may be mixed with the new ones.");
            ec.clear();
        }
    }
    stdfs::create_directories(fs::os_path(out.dir), ec);
    if (ec) notes.push_back("The folder " + out.text + " could not be made: " + ec.message() + ".");
}

// ---- the report ---------------------------------------------------------------------------------------------------------

struct Finished {
    Json report;
    std::string firstPicture;   // absolute, UTF-8: the first finding's picture
    int width = 0, height = 0;  // the size of the .avi that was checked (check_avi_file)
};

// The report as JSON, with the picture of each finding written into the folder (`picture`), `counts`, the verdict and the notes.
// `annotate` adds what only the caller knows to a finding (the mark of a play session).
Finished finish_report(const vc::FrameSource& source, const vc::Report& report, const OutFolder& out,
                       std::vector<std::string> notes,
                       const std::function<void(Json&, const vc::Finding&)>& annotate = {}) {
    Finished done;
    prepare_folder(out, notes);
    Json j = report.to_json();
    Json counts = Json::object();
    int failed = 0;
    std::string firstError;
    for (std::size_t i = 0; i < report.findings.size(); ++i) {
        const vc::Finding& f = report.findings[i];
        Json& entry = j["findings"][i];
        counts[f.kind] = counts.value(f.kind, 0) + 1;
        if (annotate) annotate(entry, f);
        if (f.frame < 0) continue;  // a finding of the sound has no picture
        auto written = vc::write_finding_frame(source, f, int(i + 1), out.dir);
        if (!written) {
            ++failed;
            if (firstError.empty()) firstError = written.error().message;
            continue;
        }
        const stdfs::path file = fs::path_from_utf8(*written);
        entry["picture"] = out.text + "/" + fs::path_to_utf8(file.filename());
        if (done.firstPicture.empty()) done.firstPicture = *written;
    }
    if (failed > 0)
        notes.push_back(std::format("{} finding picture(s) could not be written (the first: {}).", failed, firstError));
    for (const std::string& n : report.notes) notes.push_back(n);
    j["notes"] = notes;
    j["counts"] = counts;
    j["findingCount"] = report.findings.size();
    j["verdict"] = report.findings.empty() ? "clean" : "problems";
    j["folder"] = out.text;
    done.report = std::move(j);
    return done;
}

Json with_image(Json result, const std::string& picture) {
    if (!picture.empty()) result["$image"] = Json::object({{"path", picture}, {"mimeType", "image/png"}});
    return result;
}

// ---- ffmpeg ---------------------------------------------------------------------------------------------------------------

Result<std::string> locate_ffmpeg() {
    std::optional<std::string> over;
    {
        std::lock_guard lock(g_ffmpegMutex);
        over = g_ffmpegOverride;
    }
    if (over) {
        if (over->empty()) return make_error("ffmpeg was not found on this computer.");
        return *over;
    }
    auto found = find_ffmpeg();
    if (!found.ok()) return found.error();
    return found->path;
}

[[noreturn]] void ffmpeg_missing(const std::string& file, const std::string& why, const std::string& hint) {
    throw CommandError(
        "ffmpeg_not_found", "'" + file + "' is not an .avi, and reading it needs ffmpeg to turn it into one: " + why,
        "Run `factoria setup ffmpeg` to download one (setup.install {\"component\":\"ffmpeg\"}), then check again. An "
        ".avi "
        "needs no ffmpeg: record one with `factoria run --headless --record-video recording.avi`, or convert this "
        "video "
        "yourself: ffmpeg -i " +
            file + " -c:v mjpeg -q:v 3 -c:a pcm_s16le recording.avi." + (hint.empty() ? "" : " " + hint));
}

// The seconds ffmpeg says the file lasts ("Duration: 00:01:02.50"), or -1.
double probe_seconds(const std::string& ffmpeg, const std::string& file) {
    ProcessOptions po;
    po.argv = {ffmpeg, "-hide_banner", "-i", file};
    po.timeoutSeconds = 60;
    po.cancel = command_cancel_flag();
    auto r = run_process(po);
    if (!r.ok()) return -1;
    const std::string& s = r->stderrText;
    const std::size_t at = s.find("Duration: ");
    if (at == std::string::npos) return -1;
    std::size_t i = at + 10;
    auto number = [&](char stop) {
        double v = 0;
        bool any = false;
        while (i < s.size() && s[i] >= '0' && s[i] <= '9') {
            v = v * 10 + (s[i++] - '0');
            any = true;
        }
        if (!any || i >= s.size() || s[i] != stop) return -1.0;
        ++i;
        return v;
    };
    const double h = number(':'), m = number(':');
    if (h < 0 || m < 0) return -1;
    double sec = 0;
    bool any = false;
    while (i < s.size() && s[i] >= '0' && s[i] <= '9') {
        sec = sec * 10 + (s[i++] - '0');
        any = true;
    }
    if (!any) return -1;
    if (i < s.size() && s[i] == '.') {
        double scale = 0.1;
        for (++i; i < s.size() && s[i] >= '0' && s[i] <= '9'; ++i, scale /= 10) sec += (s[i] - '0') * scale;
    }
    return h * 3600 + m * 60 + sec;
}

// A name for a scratch file under .factoria/tmp that nothing uses yet.
stdfs::path new_temp_avi(const std::string& projectDir, const char* tag) {
    static std::atomic<int> counter{0};
    static const std::uint64_t instance = (std::uint64_t(std::random_device{}()) << 32) ^ std::random_device{}();
    const stdfs::path dir = assets_detail::project_file(projectDir, kTmpDir);
    std::error_code ec;
    stdfs::create_directories(fs::os_path(dir), ec);
    stdfs::path file;
    do {  // the random part of the name keeps two programs that check at once (CLI and editor) from picking the same file
        file = dir / std::format("{}_{:016x}_{}.avi", tag, instance, ++counter);
    } while (stdfs::exists(fs::os_path(file), ec));
    return file;
}

// Deletes its file when it goes out of scope (after the reader that had it open is gone).
struct TempFile {
    stdfs::path path;
    ~TempFile() {
        if (path.empty()) return;
        std::error_code ec;
        stdfs::remove(fs::os_path(path), ec);
        // AviWriter's spool of the frames: it is left behind when the program that wrote it was stopped.
        stdfs::path spool = path;
        spool += ".frames.tmp";
        stdfs::remove(fs::os_path(spool), ec);
    }
};

// Turns `file` into a Motion-JPEG + PCM .avi at `avi`: at most kExtractFps pictures a second and never more than maxFrames of them
// (so the copy is bounded by counts), scaled to at most kExtractMaxWidth wide, the sound as 48 kHz stereo and cut after
// `audioSeconds`. Notes say what was cut.
void extract_with_ffmpeg(const std::string& ffmpeg, const std::string& file, const stdfs::path& avi, int maxFrames,
                         double audioSeconds, std::vector<std::string>& notes) {
    const double seconds = probe_seconds(ffmpeg, file);
    double fps = kExtractFps;
    if (seconds > 0) fps = std::clamp(double(maxFrames) / seconds, 0.01, kExtractFps);
    notes.push_back(std::format("ffmpeg took {:.2f} pictures a second of the video (at most {} pictures, scaled to at "
                                "most {} px wide) and the sound as "
                                "48 kHz stereo: the checks run on that copy.",
                                fps, maxFrames, kExtractMaxWidth));
    if (seconds <= 0)
        notes.push_back(std::format(
            "ffmpeg did not say how long the video is, so only its first {} pictures are checked.", maxFrames));
    if (seconds > audioSeconds)
        notes.push_back(std::format("The video lasts {:.0f} s; only the first {:.0f} s of its sound are checked.",
                                    seconds, audioSeconds));
    ProcessOptions po;
    po.argv = {ffmpeg,
               "-y",
               "-loglevel",
               "error",
               "-i",
               file,
               "-map",
               "0:v:0",
               "-map",
               "0:a:0?",
               "-vf",
               std::format("fps={:.4f},scale='min({},iw)':-2", fps, kExtractMaxWidth),
               "-frames:v",
               std::to_string(maxFrames),
               "-c:v",
               "mjpeg",
               "-pix_fmt",
               "yuvj420p",
               "-q:v",
               "3",
               "-af",
               std::format("atrim=end={:.3f}", audioSeconds),
               "-c:a",
               "pcm_s16le",
               "-ar",
               "48000",
               "-ac",
               "2",
               fs::path_to_utf8(avi)};
    po.captureStdout = false;
    po.timeoutSeconds = kSafetyTimeoutSeconds;
    po.cancel = command_cancel_flag();
    auto run = run_process(po);
    if (!run.ok())
        throw CommandError("failed", "Cannot start ffmpeg (" + ffmpeg + "): " + run.error().message, run.error().hint);
    if (run->cancelled)
        throw CommandError("cancelled", "video.check was stopped while ffmpeg read the video; nothing was written.",
                           "Run it again when you want the result.");
    if (run->timedOut)
        throw CommandError("timeout",
                           std::format("ffmpeg did not finish reading the video within {:.0f} seconds and was stopped.",
                                       kSafetyTimeoutSeconds),
                           "Check a shorter part of the video, or pass a smaller maxFrames.");
    std::error_code ec;
    if (run->exitCode != 0 || !stdfs::exists(fs::os_path(avi), ec))
        throw CommandError(
            "failed",
            std::format("ffmpeg could not read '{}' (exit code {}): {}", file, run->exitCode, tail_of(run->stderrText)),
            "Check that the file is a video with a picture track; play it once to see whether it is damaged.");
}

// ---- video.check ---------------------------------------------------------------------------------------------------------

// Checks the .avi at `avi` (opened and closed here, so a temporary file can be deleted afterwards) and writes the pictures.
Finished check_avi_file(const std::string& projectDir, const stdfs::path& avi, const vc::Options& options,
                        const OutFolder& out, std::vector<std::string> notes) {
    auto reader = AviReader::open(fs::path_to_utf8(avi));
    if (!reader) throw CommandError("failed", reader.error().message, reader.error().hint);
    auto source = vc::source_from_avi(*reader, options.checkAudio ? options.maxAudioSeconds : -1.0);
    if (!source) throw CommandError("failed", source.error().message, source.error().hint);
    auto report = vc::check(*source, options);
    if (!report) throw CommandError("failed", report.error().message, report.error().hint);
    for (const std::string& w : reader->warnings()) report->notes.push_back(w);
    Finished done = finish_report(*source, *report, out, std::move(notes));
    done.width = reader->info().width;
    done.height = reader->info().height;
    return done;
}

bool is_video_extension(const std::string& ext) {
    return ext == ".avi" || ext == ".mp4" || ext == ".mov" || ext == ".webm" || ext == ".mkv" || ext == ".m4v";
}

Json run_video_check(const std::string& projectDir, const Json& argsIn) {
    const Json args = argsIn.is_null() ? Json::object() : argsIn;
    if (!args.is_object())
        bad(kVideoCheck, "", "the arguments must be an object.", "Example: {\"path\":\"trailer.avi\"}");
    assets_detail::check_arg_keys(kVideoCheck, args, "", {"path", "store", "intended", "maxFrames", "out"});
    const std::string given = parse_text(kVideoCheck, args, "path", true);
    vc::Options options;
    options.store = parse_store(kVideoCheck, args);
    options.intended = parse_intended(kVideoCheck, args);
    options.maxFrames = parse_max_frames(kVideoCheck, args);

    stdfs::path file = fs::path_from_utf8(given);
    if (!file.is_absolute()) file = assets_detail::project_file(projectDir, given);
    const std::string ext = lower(fs::path_to_utf8(file.extension()));
    if (!is_video_extension(ext))
        bad(kVideoCheck, "/path",
            "'" + given + "' is not a video this command reads (.avi, .mp4, .mov, .webm, .mkv, .m4v).",
            "Record one with `factoria run --headless --record-video recording.avi` or export your video as .mp4.");
    std::error_code ec;
    if (!stdfs::is_regular_file(fs::os_path(file), ec))
        throw CommandError("not_found", "No video file at '" + given + "'.",
                           "Give the path of the recording, relative to the project or absolute.");
    const OutFolder out = resolve_out(projectDir, args, kVideoCheck, fs::path_to_utf8(file.stem()));

    std::string ffmpeg;
    if (ext != ".avi") {
        auto found = locate_ffmpeg();
        if (!found.ok()) ffmpeg_missing(fs::path_to_utf8(file.filename()), found.error().message, found.error().hint);
        ffmpeg = *found;
        require_capability(Capability::Process, kVideoCheck, "reading a video that is not an .avi starts ffmpeg");
    }

    std::vector<std::string> notes;
    Finished done;
    if (ext == ".avi") {
        done = check_avi_file(projectDir, file, options, out, notes);
    } else {
        TempFile temp{new_temp_avi(projectDir, "video_check")};
        extract_with_ffmpeg(ffmpeg, fs::path_to_utf8(file), temp.path, options.maxFrames, options.maxAudioSeconds,
                            notes);
        done = check_avi_file(projectDir, temp.path, options, out, notes);
    }
    Json result = std::move(done.report);
    result["path"] = given;
    return with_image(std::move(result), done.firstPicture);
}

// ---- play.check ------------------------------------------------------------------------------------------------------------

struct Picture {
    std::string kind;   // "mark", "phase" or "end"
    int n = 0;          // 1-based
    std::string label;  // "mark 2: fell through the floor"
    double time = 0;
    std::string note;
    stdfs::path file;
};

bool plain_file_name(const std::string& name) {
    return !name.empty() && name != "." && name != ".." && name.find_first_of("/\\") == std::string::npos &&
           name.find(':') == std::string::npos;
}

std::vector<std::string> session_names_of(const std::string& projectDir) {
    std::vector<std::string> names;
    std::error_code ec;
    const stdfs::path root = assets_detail::project_file(projectDir, kPlaySessionsDir);
    for (stdfs::directory_iterator it(fs::os_path(root), ec), end; !ec && it != end; it.increment(ec)) {
        std::error_code e2;
        if (it->is_directory(e2) && stdfs::is_regular_file(it->path() / "session.json", e2))
            names.push_back(fs::path_to_utf8(it->path().filename()));
    }
    std::sort(names.begin(), names.end(), std::greater<>());  // names are timestamps: newest first
    return names;
}

// The pictures of the session that exist, by time (a mark, a phase and the end of the run), and what was left out.
std::vector<Picture> session_pictures(const Json& s, const stdfs::path& dir, std::vector<std::string>& notes) {
    std::vector<Picture> pics;
    auto add = [&](const char* kind, int n, const std::string& label, double time, const std::string& note,
                   const std::string& shot) {
        if (shot.empty()) return;
        if (!plain_file_name(shot)) {
            notes.push_back(label + ": the screenshot name '" + shot +
                            "' is not a file of the session's folder; skipped.");
            return;
        }
        const stdfs::path file = dir / fs::path_from_utf8(shot);
        std::error_code ec;
        if (!stdfs::is_regular_file(fs::os_path(file), ec)) {
            notes.push_back(label + ": the screenshot " + shot + " is not in the session's folder; skipped.");
            return;
        }
        pics.push_back({kind, n, label, time, note, file});
    };
    if (s.contains("marks") && s["marks"].is_array()) {
        int n = 0;
        for (const Json& m : s["marks"]) {
            ++n;
            if (!m.is_object()) continue;
            const std::string note = session_text(m, "note");
            add("mark", n, "mark " + std::to_string(n) + (note.empty() ? "" : ": " + note), session_number(m, "time"),
                note, session_text(m, "screenshot"));
        }
    }
    if (s.contains("phases") && s["phases"].is_array()) {
        int n = 0;
        for (const Json& p : s["phases"]) {
            ++n;
            if (!p.is_object()) continue;
            const std::string name = session_text(p, "name");
            add("phase", n, "phase " + std::to_string(n) + (name.empty() ? "" : ": " + name), session_number(p, "time"),
                name, session_text(p, "screenshot"));
        }
    }
    add("end", 1, "the end of the run", session_number(s, "durationSec"), session_text(s, "endedWhy"),
        session_text(s, "endScreenshot"));
    std::stable_sort(pics.begin(), pics.end(), [](const Picture& a, const Picture& b) { return a.time < b.time; });
    if (pics.size() > kMaxSessionPictures) {
        notes.push_back(std::format("The session has {} pictures; the first {} (by time) were checked.", pics.size(),
                                    kMaxSessionPictures));
        pics.resize(kMaxSessionPictures);
    }
    return pics;
}

struct ReplayPlan {
    double scale = 1.0;          // --render-scale
    int width = 0, height = 0;   // the size of the recording
    std::int64_t maxFrames = 0;  // what fits in an .avi at that size, and never more than kMaxReplayFrames
};

// The size the replay is recorded at and the number of frames it can hold. The recorder writes a classic .avi (about 2 GB) and
// loses the whole file when it is full, after simulating every frame, so the design size (display.width/height of factoria.json)
// is scaled to at most kReplayMaxWidth wide and the frames are counted from an estimate of what each takes plus the sound.
ReplayPlan replay_plan(const std::string& projectDir, const Json& session) {
    double w = 1280, h = 720;
    auto loaded = load_json_file(fs::path_to_utf8(fs::path_from_utf8(projectDir) / "factoria.json"));
    if (loaded.ok() && loaded.value().is_object() && loaded.value().contains("display") &&
        loaded.value()["display"].is_object()) {
        const Json& d = loaded.value()["display"];
        if (d.contains("width") && d["width"].is_number()) w = std::clamp(d["width"].get<double>(), 16.0, 16384.0);
        if (d.contains("height") && d["height"].is_number()) h = std::clamp(d["height"].get<double>(), 16.0, 16384.0);
    }
    ReplayPlan plan;
    plan.scale = std::clamp(std::floor(std::min(1.0, kReplayMaxWidth / w) * 1000.0) / 1000.0, 0.25, 1.0);
    plan.width = std::max(1, int(std::lround(w * plan.scale)));
    plan.height = std::max(1, int(std::lround(h * plan.scale)));
    const double hz = std::clamp(session_number(session, "fixedHz", 60), 1.0, 1000.0);
    const double perFrame = double(plan.width) * double(plan.height) * kJpegBytesPerPixel + 192000.0 / hz;
    plan.maxFrames = std::clamp<std::int64_t>(std::int64_t(kAviBudgetBytes / perFrame), 1, kMaxReplayFrames);
    return plan;
}

// The file of the session's recorded input: its session.json `inputFile` when that is a plain file name, else input.json.
std::string input_file_of(const Json& session) {
    std::string file = session_text(session, "inputFile", "input.json");
    if (file.empty() || file.find_first_of("/\\") != std::string::npos) file = "input.json";
    return file;
}

// Replays the session's input headless with --record-video and checks the recording. Never throws for what the child does: the
// answer says what failed, so the pictures' result is not lost. A bad request (no input file) is thrown before this runs.
Json replay_and_check(const std::string& projectDir, const Json& session, const stdfs::path& sessionDir,
                      const std::string& store, const OutFolder& out, std::string& firstPicture) {
    Json answer = Json::object();
    std::vector<std::string> notes;
    // A hand-edited session.json can hold any number (1e300): clamp before the cast, which is undefined past int64.
    const double recorded = session_number(session, "frames");
    const std::int64_t asked = std::int64_t(std::clamp(recorded, 0.0, double(kMaxReplayFrames)));
    const ReplayPlan plan = replay_plan(projectDir, session);
    const std::int64_t frames = std::min(asked, plan.maxFrames);
    notes.push_back(
        std::format("The replay is asked to draw at {}x{} (render scale {:.3f}); an .avi holds about {} frames at that "
                    "size.",
                    plan.width, plan.height, plan.scale, plan.maxFrames));
    if (recorded > double(frames))
        notes.push_back(
            std::format("The session has {:.0f} frames; only the first {} are replayed.", recorded, frames));
    const std::string exe = factoria_executable();
    if (exe.empty()) {
        answer["error"] = Json::object(
            {{"code", "failed"},
             {"message", "The factoria executable could not be located, so the session cannot be replayed from here."},
             {"hint",
              "Run it from a terminal: factoria call play.check '{\"replay\":true}', or set FA_FACTORIA_EXE."}});
        return answer;
    }
    TempFile temp{new_temp_avi(projectDir, "play_check")};
    std::int64_t seed = 1;
    if (session.contains("auto") && session["auto"].is_object() && session["auto"].contains("seed") &&
        session["auto"]["seed"].is_number_integer() && session["auto"]["seed"].get<std::int64_t>() >= 0)
        seed = session["auto"]["seed"].get<std::int64_t>();
    const std::string& dir = projectDir;  // UTF-8 already: never round-tripped through a std::filesystem::path string
    ProcessOptions po;
    po.argv = {exe,
               "run",
               dir,
               "--headless",
               "--frames",
               std::to_string(frames),
               "--input",
               fs::path_to_utf8(sessionDir / fs::path_from_utf8(input_file_of(session))),
               "--seed",
               std::to_string(seed),
               "--allow-script-errors",  // a script error of the game is not a reason to lose the recording
               "--record-video",
               fs::path_to_utf8(temp.path)};
    if (plan.scale < 1.0) {
        po.argv.push_back("--render-scale");
        po.argv.push_back(std::format("{:.3f}", plan.scale));
    }
    const std::string scene = session_text(session, "scene");
    if (!scene.empty()) {
        po.argv.push_back("--scene");
        po.argv.push_back(scene);
    }
    po.workingDir = dir;
    po.captureStdout = false;
    po.timeoutSeconds = kSafetyTimeoutSeconds;
    po.cancel = command_cancel_flag();
    auto run = run_process(po);
    auto fail = [&](const std::string& code, const std::string& message, const std::string& hint) {
        answer["error"] = Json::object({{"code", code}, {"message", message}, {"hint", hint}});
        answer["notes"] = notes;
        return answer;
    };
    if (!run.ok())
        return fail("failed", "Cannot start " + exe + " to replay the session: " + run.error().message,
                    run.error().hint);
    if (run->cancelled)
        return fail("cancelled", "The replay was stopped; its recording was not checked.", "Run it again.");
    if (run->timedOut)
        return fail("timeout",
                    std::format("The replay did not end within {:.0f} seconds and was stopped.", kSafetyTimeoutSeconds),
                    "Replay a shorter session.");
    std::error_code ec;
    const std::string said = tail_of(run->stderrText);
    if (!stdfs::exists(fs::os_path(temp.path), ec))
        return fail(
            "failed",
            std::format("The replay (factoria run --headless, exit code {}) wrote no recording.", run->exitCode),
            said.empty() ? "It printed nothing: run `factoria run --headless --frames 1 --record-video x.avi` in the "
                           "project to see why (a headless replay needs a graphics device to draw the frames)."
                         : "What the replay printed: " + said +
                               " Run `factoria run --headless --frames 1 --record-video x.avi` in the project to try a "
                               "short run.");
    // The run can end with a code and still leave its recording: 1 is a failed check of the game, 2 a video that stopped early.
    if (run->exitCode != 0)
        notes.push_back(std::format("The replay ended with exit code {} but wrote its recording, which was checked{}",
                                    run->exitCode, said.empty() ? "." : ". It printed: " + said));
    vc::Options options;
    options.store = store;
    try {
        Finished done = check_avi_file(projectDir, temp.path, options, out, notes);
        answer = std::move(done.report);
        answer["replayedFrames"] = answer.value("frames", std::int64_t(0));  // the frames the recording really holds
        // The size the AVI really has: the game's lowRes or screen can change it at scale 1, so the planned size is not enough.
        answer["notes"].push_back(std::format("The recording is {}x{}{}.", done.width, done.height,
                                              done.width != plan.width || done.height != plan.height
                                                  ? std::format(", not the {}x{} asked (the game's window.lowRes or "
                                                                "window.screen sets the picture size)",
                                                                plan.width, plan.height)
                                                  : std::string()));
        if (answer["replayedFrames"].get<std::int64_t>() < frames)
            answer["notes"].push_back(std::format("The recording holds {} of the {} frames asked: it stopped early.",
                                                  answer["replayedFrames"].get<std::int64_t>(), frames));
        firstPicture = done.firstPicture;
        return answer;
    } catch (const CommandError& e) {
        return fail(e.code, e.what(), e.hint);
    }
}

Json run_play_check(const std::string& projectDir, const Json& argsIn) {
    const Json args = argsIn.is_null() ? Json::object() : argsIn;
    if (!args.is_object())
        bad(kPlayCheck, "", "the arguments must be an object.", "Example: {\"session\":\"20260131-142500\"}");
    assets_detail::check_arg_keys(kPlayCheck, args, "", {"session", "store", "replay", "out"});
    vc::Options options;
    options.store = parse_store(kPlayCheck, args);
    bool replay = false;
    if (args.contains("replay")) {
        if (!args["replay"].is_boolean())
            bad(kPlayCheck, "/replay", "must be true or false.",
                "true replays the session's input and checks the recording.");
        replay = args["replay"].get<bool>();
    }
    // A folder `out` that is refused (outside the project, or no writeProject) is refused before the session is looked up.
    if (args.contains("out")) (void)resolve_out(projectDir, args, kPlayCheck, std::string());
    const std::vector<std::string> names = session_names_of(projectDir);
    std::string name = args.contains("session") ? parse_text(kPlayCheck, args, "session", false) : std::string();
    if (name.empty()) {
        if (names.empty())
            throw CommandError(
                "not_found", "No play session found under " + std::string(kPlaySessionsDir) + ".",
                "Press Play and then Stop in the editor, or run play.auto to have the game play itself.");
        name = names.front();
    } else if (std::find(names.begin(), names.end(), name) == names.end()) {
        throw CommandError("not_found", "No play session named '" + name + "'. " + did_you_mean(name, names),
                           "Use play.sessions to list them.");
    }
    const stdfs::path sessionDir = assets_detail::project_file(projectDir, std::string(kPlaySessionsDir) + "/" + name);
    auto loaded = load_json_file(fs::path_to_utf8(sessionDir / "session.json"));
    if (!loaded.ok()) throw CommandError("failed", loaded.error().message, loaded.error().hint);
    const Json session = loaded.value();
    if (!session.is_object())
        throw CommandError("failed", "The session.json of '" + name + "' is not an object.",
                           "Play again to record a new session.");
    const OutFolder out = resolve_out(projectDir, args, kPlayCheck, name);

    std::int64_t replayFrames = 0;
    if (replay) {
        require_capability(Capability::Process, kPlayCheck,
                           "replay:true starts the factoria program to replay the input");
        if (session.contains("frames") && !session["frames"].is_number())
            throw CommandError("invalid_argument",
                               std::string(kPlayCheck) + " /replay: the session '" + name +
                                   "' has a \"frames\" that is not a number (" +
                                   fs::path_to_utf8(sessionDir / "session.json") + ", /frames).",
                               "Check its pictures (replay false), or play again to record a new session.");
        replayFrames = std::int64_t(std::clamp(session_number(session, "frames"), 0.0, double(kMaxReplayFrames)));
        std::error_code ec;
        if (replayFrames < 1)
            throw CommandError("invalid_argument",
                               std::string(kPlayCheck) + " /replay: the session '" + name +
                                   "' recorded no frames, so there is nothing to replay.",
                               "Check its pictures (replay false), or play a longer session.");
        if (!stdfs::is_regular_file(fs::os_path(sessionDir / fs::path_from_utf8(input_file_of(session))), ec))
            throw CommandError("not_found",
                               std::string(kPlayCheck) + " /replay: the session '" + name + "' has no " +
                                   input_file_of(session) + " to replay.",
                               "Check its pictures (replay false).");
    }

    std::vector<std::string> notes;
    std::vector<Picture> pics = session_pictures(session, sessionDir, notes);
    if (pics.empty() && !replay)
        throw CommandError(
            "not_found", "The session '" + name + "' has no screenshots (no marks, phases or end picture) to check.",
            "Check it with replay:true to record its input and check the video, or play again with marks (the "
            "editor's Mark button, game.mark) or with play.auto.");

    Json result = Json::object();
    result["session"] = name;
    std::string firstPicture;
    if (!pics.empty()) {
        vc::FrameSource source;
        source.count = pics.size();
        source.fps = 1;
        for (const Picture& p : pics) source.times.push_back(std::max(0.0, p.time));
        source.frame = [pics](std::uint64_t i) -> Result<Image> {
            if (i >= pics.size()) return make_error("There is no picture " + std::to_string(i) + ".");
            return load_image(fs::path_to_utf8(pics[std::size_t(i)].file));
        };
        options.sampleStep = 1;
        options.maxFrames = int(std::clamp<std::size_t>(pics.size(), 1, std::size_t(vc::kMaxFramesLimit)));
        options.textFrames = int(std::min<std::size_t>(pics.size(), std::size_t(vc::kMaxTextFrames)));  // every picture
        options.checkAudio = false;
        // The pictures are single moments, not a recording: a black or still stretch needs a duration they do not have.
        options.blackMinSeconds = options.frozenMinSeconds = vc::kMaxKnownTime;
        auto report = vc::check(source, options);
        if (!report) throw CommandError("failed", report.error().message, report.error().hint);
        std::vector<std::string> pictureNotes = notes;
        pictureNotes.push_back("Only the pictures of the session were checked (text contrast, size and cut-off, the "
                               "store's safe margins); a "
                               "stretch of black or frozen frames needs the recording: use replay:true.");
        Finished done = finish_report(source, *report, out, pictureNotes, [&](Json& finding, const vc::Finding& f) {
            if (f.frameIndex >= pics.size()) return;
            const Picture& p = pics[std::size_t(f.frameIndex)];
            finding["at"] = Json::object({{"kind", p.kind},
                                          {"n", p.n},
                                          {"label", p.label},
                                          {"time", p.time},
                                          {"note", p.note},
                                          {"screenshot", fs::path_to_utf8(p.file)}});
        });
        for (const char* key : {"duration", "frames", "framesAnalysed", "sampleStep"}) done.report.erase(key);
        done.report["pictures"] = pics.size();
        result["screenshots"] = std::move(done.report);
        firstPicture = done.firstPicture;
    } else {
        notes.push_back("The session has no screenshots, so only the replay was checked.");
        result["notes"] = notes;
    }
    if (replay) {
        const OutFolder replayOut{out.dir / "replay", out.text + "/replay", out.engineOwned};
        std::string replayPicture;
        result["replay"] = replay_and_check(projectDir, session, sessionDir, options.store, replayOut, replayPicture);
        if (firstPicture.empty()) firstPicture = replayPicture;
    }
    // The verdict covers whatever was checked.
    std::size_t problems = 0;
    bool complete = true;
    if (result.contains("screenshots")) problems += result["screenshots"].value("findingCount", std::size_t(0));
    if (result.contains("replay")) {
        if (result["replay"].contains("error"))
            complete = false;
        else
            problems += result["replay"].value("findingCount", std::size_t(0));
    }
    result["findingCount"] = problems;
    result["verdict"] = !complete ? "incomplete" : (problems == 0 ? "clean" : "problems");
    result["store"] = options.store;
    return with_image(std::move(result), firstPicture);
}

}  // namespace

void set_video_check_ffmpeg(const std::string* path) {
    std::lock_guard lock(g_ffmpegMutex);
    if (path)
        g_ffmpegOverride = *path;
    else
        g_ffmpegOverride.reset();
}

void register_video_check_commands(CommandRegistry& registry, const std::string& projectDir) {
    {
        CommandInfo c;
        c.name = kVideoCheck;
        c.category = "review";
        c.readOnly = false;
        c.summary =
            "Check a recording without watching it: black and frozen stretches, text that is hard to read or outside a "
            "store's safe margins, a soundtrack too loud, too quiet, clipping or silent.";
        c.description =
            "Reads an .avi (a `factoria run --headless --record-video x.avi` recording, which needs nothing) or an "
            ".mp4, .mov, "
            ".webm, .mkv or .m4v (turned into a temporary .avi by ffmpeg, `factoria setup ffmpeg` installs one) and "
            "returns "
            "findings, each with its time, the picture that shows it (a PNG with the problem's rectangle drawn, under "
            ".factoria/video-check/<name>/ or `out`), the measured value against its limit and the fix. `store` picks "
            "the "
            "margins, the size the video is seen at and the loudness target. Example: "
            "{\"path\":\"trailer.avi\",\"store\":\"steam\",\"intended\":[{\"t0\":0,\"t1\":1}]}. Heuristics, not "
            "verdicts: "
            "docs/DEBUGGING.md, \"Checking a recording\"." FA_COMMAND_DETAILS
            "Findings: black, frozen, low_contrast, text_too_small, text_cut_off, outside_title_safe, "
            "outside_action_safe, "
            "loudness_high, loudness_low, true_peak, clipping, silence. Stores: youtube, steam, app_store, "
            "google_play, tiktok, "
            "vertical, broadcast; only broadcast has the numbers of a published standard (the broadcast safe areas, "
            "action "
            "93 % and titles 90 %, and EBU R128 loudness, -23 LUFS), the others are conventions for the player "
            "overlays and a store's own page is the last "
            "word. The text detector finds text-LIKE areas, so a busy HUD can be taken for text. `intended` lists the "
            "stretches "
            "that are meant to be black or still (fades, holds): nothing is reported inside them. The work is bounded "
            "by "
            "counts: at most maxFrames pictures are analysed (the step grows for a long video), 24 are searched for "
            "text, "
            "and at most 20 findings of one kind are listed (`notes` says how many more there were). The sound is "
            "checked up "
            "to its first 300 seconds. A video that is not an .avi is read by ffmpeg at up to 10 pictures a second "
            "(never "
            "more than maxFrames), scaled to at most 1280 px wide; the copy lives under .factoria/tmp and is deleted "
            "afterwards, and it needs the `process` capability. `out` is a project folder for the pictures (needs "
            "writeProject; it is not emptied); without it the folder of the same name from an earlier check is emptied "
            "first. "
            "Returns {path, store, verdict (clean or problems), findingCount, counts (per kind), findings: [{kind, t0, "
            "t1, "
            "frame, rect, value, limit, message, fix, picture}], integratedLufs, truePeakDb, duration, frames, "
            "framesAnalysed, sampleStep, notes, folder, $image (the first finding's picture)}.";
        c.inputSchema = Json::parse(R"({"type":"object","additionalProperties":false,"required":["path"],"properties":{
            "path":{"type":"string","x-fa-path":"read","description":"The recording: an .avi, .mp4, .mov, .webm, .mkv or .m4v, relative to the project or absolute."},
            "store":{"type":"string","default":"youtube","description":"Where the video goes: youtube, steam, app_store, google_play, tiktok, vertical or broadcast."},
            "intended":{"type":"array","maxItems":1000,"items":{"type":"object","additionalProperties":false,"required":["t0","t1"],"properties":{"t0":{"type":"number","minimum":0},"t1":{"type":"number","minimum":0}}},"description":"Stretches (seconds) that are meant to be black or still: fades, cuts to black, holds. Nothing is reported inside them."},
            "maxFrames":{"type":"integer","minimum":1,"maximum":20000,"default":3000,"description":"At most this many pictures are analysed; a longer video is sampled."},
            "out":{"type":"string","x-fa-path":"write","description":"Project folder for the finding pictures (needs writeProject, never inside .git or .factoria). Default .factoria/video-check/<name of the file>/."}}})");
        registry.add(c, [projectDir](const Json& a) { return run_video_check(projectDir, a); });
    }
    {
        CommandInfo c;
        c.name = kPlayCheck;
        c.category = "play";
        c.readOnly = false;
        c.summary = "Check the screenshots of a play session (and, with replay, a recording of its input) for "
                    "unreadable text and "
                    "text outside a store's safe margins.";
        c.description =
            "Runs the checks of video.check on the pictures a play session took: its marks, its phases (play.auto) and "
            "the end "
            "of the run. Each finding names the mark, phase or end picture that shows it (`at`) and has a PNG with the "
            "rectangle drawn. With `replay: true` it also replays the session's input.json headless (the same frames "
            "and "
            "seed, `factoria run --headless --record-video`) and runs video.check on that recording, so black and "
            "frozen "
            "stretches and the sound are checked too; that needs the `process` capability and a graphics device, and "
            "is drawn at most 1280 px wide and bounded by the session's frames and what an .avi holds. `session` "
            "defaults to the latest (play.sessions lists them). Example: "
            "{\"session\":\"20260131-142500\",\"replay\":true}." FA_COMMAND_DETAILS
            "The pictures are single moments, not a recording, so a black or frozen stretch is only found in the "
            "replay. "
            "A replay that fails (no graphics device, the game quit early) is reported under `replay.error` with its "
            "hint and "
            "makes the verdict \"incomplete\"; the pictures' result is kept. A replay that ends with an error code but "
            "wrote "
            "its recording is checked and the code goes in the notes. A longer session is replayed up to the frames an "
            ".avi "
            "holds (replay.notes says how many). Returns {session, store, verdict (clean, problems or incomplete), "
            "findingCount, screenshots: "
            "{pictures, findings: [{kind, ..., at: {kind, n, label, time, note, screenshot}, picture}], counts, notes, "
            "folder}, replay?: {the report of video.check, or error}, $image}.";
        c.inputSchema = Json::parse(R"({"type":"object","additionalProperties":false,"properties":{
            "session":{"type":"string","description":"Session folder name from play.sessions. Default: the latest."},
            "store":{"type":"string","default":"youtube","description":"Where the game's video goes: youtube, steam, app_store, google_play, tiktok, vertical or broadcast."},
            "replay":{"type":"boolean","default":false,"description":"Also replay the session's input headless, record it and run video.check on the recording."},
            "out":{"type":"string","x-fa-path":"write","description":"Project folder for the finding pictures (needs writeProject, never inside .git or .factoria). Default .factoria/video-check/<session>/."}}})");
        registry.add(c, [projectDir](const Json& a) { return run_play_check(projectDir, a); });
    }
    using namespace capability_sets;
    declare_command_capabilities(registry, {{kVideoCheck, changes_state()}, {kPlayCheck, changes_state()}});
}

}  // namespace fa
