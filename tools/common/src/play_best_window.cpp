// play.best_window (fa/tooling/play_best_window.h): the most eventful stretch of a recorded play session, as a grid of frames.
#include "fa/tooling/play_best_window.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <filesystem>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <unordered_map>
#include <unordered_set>

#include "assets_internal.h"
#include "assets_shots.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/image_tools.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/platform/app.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/play_session.h"
#include "fa/tooling/play_to_test.h"
#include "headless_run.h"
#include "util.h"

namespace fa {
namespace play_best_window {

std::int64_t score_of(const Second& s) {
    return static_cast<std::int64_t>(s.inputs) * kWeightInputs + static_cast<std::int64_t>(s.spawned) * kWeightSpawned +
           static_cast<std::int64_t>(s.destroyed) * kWeightDestroyed +
           static_cast<std::int64_t>(s.moved) * kWeightMoved +
           static_cast<std::int64_t>(s.stateChanges) * kWeightStateChanges +
           static_cast<std::int64_t>(s.uiChanges) * kWeightUiChanges +
           static_cast<std::int64_t>(s.screenChange) * kWeightScreenChange +
           static_cast<std::int64_t>(s.marks) * kWeightMarks;
}

Window best_window(const std::vector<std::int64_t>& scores, int length) {
    Window best;
    const int n = static_cast<int>(scores.size());
    if (n == 0) return best;
    const int len = std::clamp(length, 1, n);
    std::int64_t sum = 0;
    for (int i = 0; i < len; ++i) sum += scores[static_cast<std::size_t>(i)];
    best = {0, len, sum};
    for (int from = 1; from + len <= n; ++from) {
        sum += scores[static_cast<std::size_t>(from + len - 1)] - scores[static_cast<std::size_t>(from - 1)];
        if (sum > best.activity) best = {from, from + len, sum};  // strictly more: a tie keeps the earliest
    }
    return best;
}

}  // namespace play_best_window

namespace {

namespace stdfs = std::filesystem;
using namespace play_best_window;

[[noreturn]] void bad(const std::string& pointer, const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", pointer + ": " + message, hint);
}

std::string dump_of(const Json& v) { return v.dump(-1, ' ', false, Json::error_handler_t::replace); }

// The headless engine that plays the recording: one fixed step per recorded frame, the frame's input applied before it.
class Replayer {
public:
    Replayer(const std::string& projectDir, const std::string& scene, const std::string& date,
             const std::map<int, Json>& entries, int utcOffsetMinutes)
        : entries_(entries) {
        for (const bool graphics : {true, false}) {
            EngineConfig cfg =
                tooling_detail::headless_engine_config(projectDir, scene, graphics, RenderMode::OnDemand);
            cfg.date = date;
            cfg.dateUtcOffsetMinutes = utcOffsetMinutes;
            engine_ = std::make_unique<Engine>();
            std::string err;
            if (engine_->init(cfg, nullptr, &err)) {
                ready_ = true;
                break;
            }
            if (!graphics)
                throw CommandError("failed", "The project did not start: " + err,
                                   "Run 'factoria run --headless --frames 5' to see the same problem, and fix the "
                                   "scene or script it names.");
        }
        hz_ = engine_->fixed_dt() > 0.0 ? 1.0 / engine_->fixed_dt() : 60.0;
    }
    ~Replayer() {
        if (ready_) engine_->shutdown();
    }
    Replayer(const Replayer&) = delete;
    Replayer& operator=(const Replayer&) = delete;

    Engine& engine() { return *engine_; }
    double hz() const { return hz_; }
    bool has_renderer() { return engine_->renderer() != nullptr; }

    // Plays recorded frame `f`; false when the game asked to quit during it (nothing after it can be played).
    bool play(int f) {
        if (command_cancelled())
            throw CommandError("cancelled", "play.best_window was cancelled; nothing was written.",
                               "Run it again when you want the window.");
        if (auto it = entries_.find(f); it != entries_.end()) {
            std::vector<std::string> problems;  // a name the engine does not know: the replay goes on without it
            engine_->apply_input_entry(it->second, problems, f);
        }
        engine_->step(1);
        return !engine_->quit_requested();
    }

private:
    std::unique_ptr<Engine> engine_;
    const std::map<int, Json>& entries_;
    double hz_ = 60.0;
    bool ready_ = false;
};

// Everything the first pass measures. `after(frame)` runs after each frame is played.
class Measurer {
public:
    Measurer(Replayer& rep, int seconds) : rep_(rep), secs_(static_cast<std::size_t>(std::max(1, seconds))) {
        entEvery_ = std::max(1, static_cast<int>(std::lround(rep.hz() / 10.0)));
        obsEvery_ = std::max(1, static_cast<int>(std::lround(rep.hz() / 4.0)));
        screen_ = rep.has_renderer();
        if (!screen_) screenWhy_ = "this run had no graphics device, so no picture was taken";
        entities_ = read_entities();
        state_ = read_state();
        ui_ = read_ui();
    }

    void after(int f) {
        const std::size_t sec = std::min(secs_.size() - 1, static_cast<std::size_t>(std::floor(f / rep_.hz())));
        if ((f + 1) % entEvery_ == 0) sample_entities(sec);
        if ((f + 1) % obsEvery_ == 0) {
            sample_state(sec);
            sample_ui(sec);
            if (screen_) sample_screen(sec);
        }
    }
    void finish() { flush_moved(); }
    std::vector<Second>& seconds() { return secs_; }
    bool screen_measured() const { return screen_; }
    const std::string& screen_reason() const { return screenWhy_; }

private:
    Replayer& rep_;
    std::vector<Second> secs_;
    int entEvery_ = 6, obsEvery_ = 15;
    bool screen_ = false;
    std::string screenWhy_;
    std::unordered_map<std::uint64_t, Vec3> entities_;
    std::map<std::string, std::string> state_, ui_;
    std::unordered_set<std::uint64_t> moved_;
    std::size_t movedSec_ = 0;
    Image prev_;

    std::unordered_map<std::uint64_t, Vec3> read_entities() {
        std::unordered_map<std::uint64_t, Vec3> cur;
        World& w = rep_.engine().world();
        const std::vector<Entity> list = w.entities();
        cur.reserve(list.size());
        for (const Entity e : list) cur[e.bits()] = w.world_position(e);
        return cur;
    }
    void flush_moved() {
        if (movedSec_ < secs_.size()) secs_[movedSec_].moved = static_cast<int>(moved_.size());
        moved_.clear();
    }
    void sample_entities(std::size_t sec) {
        auto cur = read_entities();
        if (sec != movedSec_) {
            flush_moved();
            movedSec_ = sec;
        }
        Second& s = secs_[sec];
        for (const auto& [bits, pos] : cur) {
            auto it = entities_.find(bits);
            if (it == entities_.end()) {
                ++s.spawned;
                continue;
            }
            const Vec3 d = pos - it->second;
            if (std::sqrt(static_cast<double>(d.x) * d.x + static_cast<double>(d.y) * d.y +
                          static_cast<double>(d.z) * d.z) > kMovedDistance)
                moved_.insert(bits);
        }
        for (const auto& [bits, pos] : entities_)
            if (!cur.count(bits)) ++s.destroyed;
        entities_ = std::move(cur);
    }
    // The keys of game.state the engine keeps for itself change every frame; what a game adds (and the scene) is its state.
    std::map<std::string, std::string> read_state() {
        static const std::set<std::string> noise = {"frame",       "time",          "paused",          "entityCount",
                                                    "entities",    "truncated",     "missingEntities", "complete",
                                                    "physics",     "scriptErrors",  "sceneIssues",     "recentLogs",
                                                    "renderStats", "renderedFrame", "audio",           "input"};
        std::map<std::string, std::string> cur;
        CommandResult r = rep_.engine().commands().call("game.state", Json::object({{"maxEntities", 0}}));
        if (r.ok && r.result.is_object())
            for (auto it = r.result.begin(); it != r.result.end(); ++it)
                if (!noise.count(it.key())) cur[it.key()] = dump_of(it.value());
        return cur;
    }
    std::map<std::string, std::string> read_ui() {
        std::map<std::string, std::string> cur;
        CommandResult r = rep_.engine().commands().call("ui.state", Json::object());
        if (r.ok && r.result.contains("widgets") && r.result["widgets"].is_array())
            for (const Json& w : r.result["widgets"]) {
                if (!w.is_object() || !w.contains("id")) continue;
                const std::string id = w["id"].is_string() ? w["id"].get<std::string>() : dump_of(w["id"]);
                cur[id] = (w.contains("text") ? dump_of(w["text"]) : std::string()) + "|" +
                          (w.contains("value") ? dump_of(w["value"]) : std::string());
            }
        return cur;
    }
    static int differences(const std::map<std::string, std::string>& before,
                           const std::map<std::string, std::string>& now) {
        int n = 0;
        for (const auto& [k, v] : now) {
            auto it = before.find(k);
            if (it == before.end() || it->second != v) ++n;
        }
        for (const auto& [k, v] : before)
            if (!now.count(k)) ++n;
        return n;
    }
    void sample_state(std::size_t sec) {
        auto cur = read_state();
        secs_[sec].stateChanges += differences(state_, cur);
        state_ = std::move(cur);
    }
    void sample_ui(std::size_t sec) {
        auto cur = read_ui();
        secs_[sec].uiChanges += differences(ui_, cur);
        ui_ = std::move(cur);
    }
    void sample_screen(std::size_t sec) {
        Image shot;
        std::string err;
        if (!rep_.engine().capture_scaled(shot, 0.25, &err) || shot.empty()) {
            screen_ = false;
            screenWhy_ = "the picture could not be taken" + (err.empty() ? std::string() : ": " + err);
            return;
        }
        const Image small = resize_image(shot, 64, 36);
        if (!prev_.empty() && prev_.rgba.size() == small.rgba.size()) {
            std::int64_t sum = 0, count = 0;
            for (std::size_t i = 0; i + 3 < small.rgba.size(); i += 4)
                for (std::size_t c = 0; c < 3; ++c, ++count)
                    sum += std::abs(static_cast<int>(small.rgba[i + c]) - static_cast<int>(prev_.rgba[i + c]));
            // The mean difference as a fraction of full scale, in 1/10000, rounded in integers.
            if (count > 0) secs_[sec].screenChange += static_cast<int>((sum * 10000 + count * 127) / (count * 255));
        }
        prev_ = small;
    }
};

std::vector<std::string> session_names(const std::string& projectDir) {
    std::vector<std::string> names;
    std::error_code ec;
    const stdfs::path dir = stdfs::path(projectDir) / kPlaySessionsDir;
    for (stdfs::directory_iterator it(fs::os_path(dir), ec), end; !ec && it != end; it.increment(ec))
        if (it->is_directory(ec) && stdfs::exists(it->path() / "session.json", ec))
            names.push_back(fs::path_to_utf8(it->path().filename()));
    std::sort(names.rbegin(), names.rend());
    return names;
}

Json read_json(const stdfs::path& p, const std::string& pointer, const std::string& what) {
    auto j = load_json_file(fs::path_to_utf8(p));
    if (!j.ok()) bad(pointer, what + " cannot be read: " + j.error().message, j.error().hint);
    return j.value();
}

// An optional whole-number argument inside [lo, hi]; `def` when absent.
int int_arg(const Json& a, const char* key, int def, int lo, int hi, const char* hint) {
    if (!a.contains(key) || a[key].is_null()) return def;
    const Json& v = a[key];
    const std::string at = std::string("/") + key;
    if (!v.is_number_integer()) bad(at, "must be a whole number, got " + dump_of(v) + ".", hint);
    const double d = v.get<double>();  // clamped below: a huge number never narrows
    if (d < lo || d > hi)
        bad(at, "is " + dump_of(v) + "; it must be from " + std::to_string(lo) + " to " + std::to_string(hi) + ".",
            hint);
    return static_cast<int>(d);
}

Json round3(double v) { return std::round(v * 1000.0) / 1000.0; }

Json run_best_window(const Json& a, const std::string& projectDir) {
    tooling_detail::require_project_dir(projectDir, "play.best_window");
    const std::string session = tooling_detail::arg_string(a, "session", true);
    const int windowSeconds = int_arg(a, "seconds", kDefaultSeconds, 1, kMaxWindowSeconds,
                                      "The length of the stretch to show, in seconds of the session (default 5).");
    const int frameCount =
        int_arg(a, "frames", kDefaultFrames, kMinFrames, kMaxFrames, "How many pictures the grid has (default 12).");
    if (session.find_first_of("/\\") != std::string::npos || session == "." || session == "..")
        bad("/session", "'" + session + "' is not a session name.",
            "Pass the folder name play.sessions lists, such as 20260131-142500.");
    const stdfs::path sessionDir = stdfs::path(projectDir) / kPlaySessionsDir / fs::path_from_utf8(session);
    std::error_code ec;
    if (!stdfs::exists(fs::os_path(sessionDir / "session.json"), ec)) {
        const std::vector<std::string> names = session_names(projectDir);
        bad("/session",
            "no session named '" + session + "' in " + std::string(kPlaySessionsDir) + ". " +
                did_you_mean(session, names),
            names.empty() ? "Record one first: play in the editor, or run play.auto; play.sessions lists them."
                          : "play.sessions lists the sessions.");
    }
    const Json sj = read_json(sessionDir / "session.json", "/session", "the session's session.json");
    std::string file = session_text(sj, "inputFile", "input.json");
    if (file.find_first_of("/\\") != std::string::npos || file.empty()) file = "input.json";
    if (!stdfs::exists(fs::os_path(sessionDir / fs::path_from_utf8(file)), ec))
        bad("/session", "session '" + session + "' has no " + file + ".",
            "Only a session that recorded input can be replayed.");
    const Json recorded = read_json(sessionDir / fs::path_from_utf8(file), "/session", "the session's " + file);
    if (!recorded.is_object() || !recorded.contains("frames") || !recorded["frames"].is_object())
        bad("/session", "the recorded input has no \"frames\" object.",
            "It is the input replay format: {\"frames\": {\"12\": {\"mouse\": {...}}}, \"timing\": [...]}.");

    // A process has one graphics device: when this one has it (the editor, a window) the pictures need a child process.
    if (gfx_device_active()) return assets_detail::call_in_child(projectDir, "play.best_window", a);

    std::map<int, Json> entries;
    int lastKey = -1;
    for (auto it = recorded["frames"].begin(); it != recorded["frames"].end(); ++it) {
        char* end = nullptr;
        const long n = std::strtol(it.key().c_str(), &end, 10);
        if (end == it.key().c_str() || *end != '\0' || n < 0 || n > 100000000L) continue;
        entries[static_cast<int>(n)] = it.value();
        lastKey = std::max(lastKey, static_cast<int>(n));
    }
    const double recordedFrames = std::max(session_number(sj, "frames", 0), static_cast<double>(lastKey + 1));
    if (!(recordedFrames >= 1.0))
        bad("/session", "session '" + session + "' recorded no frames.",
            "Record a session with play, or run play.auto.");
    std::string date;
    int utcOffset = 0;
    if (recorded.contains("date") && recorded["date"].is_string()) {
        date = recorded["date"].get<std::string>();
        if (recorded.contains("time") && recorded["time"].is_string())
            date += "T" + recorded["time"].get<std::string>();
        if (recorded.contains("utcOffsetMinutes") && recorded["utcOffsetMinutes"].is_number_integer())
            utcOffset = std::clamp(recorded["utcOffsetMinutes"].get<int>(), -1440, 1440);
    }
    const std::string scene = session_text(sj, "scene");

    assets_detail::ProjectRootGuard root(projectDir);
    // ---- pass 1: what happens in every second
    Replayer first(projectDir, scene, date, entries, utcOffset);
    const double hz = first.hz();
    const double capFrames = std::floor(kMaxSessionSeconds * hz);
    int totalFrames = static_cast<int>(std::min(recordedFrames, capFrames));
    std::vector<std::string> notes;
    std::string incomplete;
    if (recordedFrames > capFrames) {
        incomplete = "the session is longer than " + std::to_string(kMaxSessionSeconds) +
                     " seconds of engine time; only the first " + std::to_string(kMaxSessionSeconds) +
                     " seconds were replayed";
    }
    const int totalSeconds = std::max(1, static_cast<int>(std::ceil(totalFrames / hz - 1e-9)));
    Measurer measurer(first, totalSeconds);
    int played = 0;
    for (int f = 0; f < totalFrames; ++f) {
        const bool alive = first.play(f);
        ++played;
        measurer.after(f);
        if (!alive) {
            incomplete = "the game asked to quit at frame " + std::to_string(f) + " of " + std::to_string(totalFrames) +
                         "; the rest of the session was not replayed";
            break;
        }
    }
    measurer.finish();
    const int seconds = std::max(1, static_cast<int>(std::ceil(played / hz - 1e-9)));
    std::vector<Second> secs(measurer.seconds().begin(), measurer.seconds().begin() + seconds);
    const bool screenMeasured = measurer.screen_measured();
    const std::string screenWhy = measurer.screen_reason();

    // Marks and phases of the session (what the player or the bot noted).
    for (const char* key : {"marks", "phases"})
        if (sj.contains(key) && sj[key].is_array())
            for (const Json& m : sj[key])
                if (m.is_object() && m.contains("time") && m["time"].is_number()) {
                    const double t = m["time"].get<double>();
                    if (t >= 0.0 && t < static_cast<double>(seconds)) ++secs[static_cast<std::size_t>(t)].marks;
                }
    // The inputs, by the second of the frame they began on.
    const play_to_test::RecordedInput rec = play_to_test::read_recorded_input(recorded, {});
    for (const play_to_test::Input& in : rec.inputs) {
        const double t = static_cast<double>(in.frame) / hz;
        if (t >= 0.0 && t < static_cast<double>(seconds)) ++secs[static_cast<std::size_t>(t)].inputs;
    }

    std::vector<std::int64_t> scores;
    for (const Second& s : secs) scores.push_back(score_of(s));
    const Window win = best_window(scores, windowSeconds);
    if (windowSeconds > seconds)
        notes.push_back("`seconds` is " + std::to_string(windowSeconds) + " and the replayed session is " +
                        std::to_string(seconds) + " seconds long: the window is the whole session.");
    if (!screenMeasured)
        notes.push_back("The screen change was not measured (" + screenWhy +
                        "), so it is 0 in every second and the window is chosen from the other parts.");

    // ---- pass 2: the pictures of the window
    const int n = frameCount;
    std::vector<int> targets;
    for (int i = 0; i < n; ++i) {
        const double sec = win.from + static_cast<double>(i) * (win.to - win.from) / n;
        targets.push_back(std::clamp(static_cast<int>(std::floor(sec * hz + 0.5)), 0, std::max(0, played - 1)));
    }
    std::string pictureRel;
    std::string pictureAbs;
    std::vector<Image> cells;
    std::string pictureWhy;
    if (!first.has_renderer()) {
        pictureWhy = "this run had no graphics device, so no picture was taken";
    } else {
        Replayer second(projectDir, scene, date, entries, utcOffset);
        if (!second.has_renderer()) {
            pictureWhy = "this run had no graphics device, so no picture was taken";
        } else {
            std::size_t next = 0;
            const int last = targets.back();
            for (int f = 0; f <= last && next < targets.size(); ++f) {
                if (!second.play(f)) {
                    pictureWhy =
                        "the game asked to quit at frame " + std::to_string(f) + " while the frames were taken";
                    break;
                }
                while (next < targets.size() && targets[next] == f) {
                    Image shot;
                    std::string err;
                    if (!second.engine().capture_scaled(shot, 0.5, &err) || shot.empty()) {
                        pictureWhy = "a picture could not be taken" + (err.empty() ? std::string() : ": " + err);
                        break;
                    }
                    const int cw = 320;
                    const int ch = std::max(1, static_cast<int>(std::lround(320.0 * shot.height / shot.width)));
                    cells.push_back(resize_image(shot, cw, ch));
                    ++next;
                }
                if (!pictureWhy.empty()) break;
            }
        }
    }
    if (!pictureWhy.empty() || cells.size() != targets.size()) {
        if (pictureWhy.empty()) pictureWhy = "not every frame could be taken";
        cells.clear();
        notes.push_back("No picture: " + pictureWhy + ".");
        if (incomplete.empty()) incomplete = "no picture: " + pictureWhy;
    }
    if (!cells.empty()) {
        std::vector<std::string> labels;
        for (const int f : targets)
            labels.push_back("+" + std::to_string(static_cast<long long>(std::llround(f * 1000.0 / hz))));
        const Image sheet = contact_sheet(cells, labels, 0);
        const std::string name = "best-window-" + std::to_string(win.from) + "-" + std::to_string(win.to) + ".png";
        const stdfs::path out = sessionDir / fs::path_from_utf8(name);
        auto saved = save_png(sheet, fs::path_to_utf8(out));
        if (!saved.ok())
            throw CommandError("write_failed", "Cannot write " + name + ": " + saved.error().message,
                               saved.error().hint);
        pictureRel = std::string(kPlaySessionsDir) + "/" + session + "/" + name;
        pictureAbs = fs::path_to_utf8(out);
    }

    // ---- the answer
    auto part = [&](double weight, bool measured, const char* why, auto get, double scale) {
        std::int64_t total = 0, inWindow = 0;
        Json per = Json::array();
        for (int i = 0; i < seconds; ++i) {
            const int v = get(secs[static_cast<std::size_t>(i)]);
            total += v;
            if (i >= win.from && i < win.to) inWindow += v;
            per.push_back(round3(v / scale));
        }
        Json p = Json::object({{"weight", weight},
                               {"measured", measured},
                               {"total", round3(static_cast<double>(total) / scale)},
                               {"inWindow", round3(static_cast<double>(inWindow) / scale)},
                               {"perSecond", per}});
        if (!measured) p["reason"] = why;
        return p;
    };
    Json parts = Json::object();
    parts["inputs"] = part(1, true, "", [](const Second& s) { return s.inputs; }, 1);
    parts["spawned"] = part(1, true, "", [](const Second& s) { return s.spawned; }, 1);
    parts["destroyed"] = part(1, true, "", [](const Second& s) { return s.destroyed; }, 1);
    parts["moved"] = part(0.5, true, "", [](const Second& s) { return s.moved; }, 1);
    parts["stateChanges"] = part(3, true, "", [](const Second& s) { return s.stateChanges; }, 1);
    parts["uiChanges"] = part(3, true, "", [](const Second& s) { return s.uiChanges; }, 1);
    parts["screenChange"] =
        part(20, screenMeasured, screenWhy.c_str(), [](const Second& s) { return s.screenChange; }, 10000);
    parts["marks"] = part(5, true, "", [](const Second& s) { return s.marks; }, 1);

    Json activity = Json::array();
    for (const std::int64_t s : scores) activity.push_back(round3(static_cast<double>(s) / 1000.0));
    Json frames = Json::array();
    for (std::size_t i = 0; i < targets.size(); ++i)
        frames.push_back(Json::object({{"at", round3(targets[i] / hz)}, {"frame", targets[i]}, {"cell", i}}));

    Json result = Json::object();
    result["session"] = session;
    result["scene"] = scene;
    result["from"] = win.from;
    result["to"] = win.to;
    result["seconds"] = win.to - win.from;
    result["replayedSeconds"] = seconds;
    result["activityOfWindow"] = round3(static_cast<double>(win.activity) / 1000.0);
    result["activity"] = activity;
    result["parts"] = parts;
    result["picture"] = pictureRel.empty() ? Json(nullptr) : Json(pictureRel);
    result["frames"] = frames;
    result["complete"] = incomplete.empty();
    if (!incomplete.empty()) result["incomplete"] = incomplete;
    result["notes"] = Json(notes);
    if (!pictureAbs.empty()) result["$image"] = Json::object({{"path", pictureAbs}, {"mimeType", "image/png"}});
    return result;
}

}  // namespace

void register_play_best_window_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo c;
    c.name = "play.best_window";
    c.category = "play";
    c.readOnly = false;
    c.summary = "Find the most eventful stretch of a recorded play session and show it as a grid of frames (for the "
                "art critic and for trailers).";
    c.description =
        "Replays a recorded session (play.sessions lists them) headless, scores every second of engine time (inputs, "
        "entities spawned, destroyed and moved, scene and widget changes, screen change, marks), picks the `seconds` "
        "in a "
        "row with the highest total (the earliest on a tie) and shows `frames` pictures of it as a grid saved in the "
        "session folder. The same session gives the same window. Needs a graphics device for the pictures. "
        "Example: {\"session\":\"20260131-142500\",\"seconds\":6,\"frames\":12}. docs/DEBUGGING.md, \"The best stretch "
        "of a session\"." FA_COMMAND_DETAILS "The score of a second is a weighted sum: inputs x1 (clicks, taps, key "
                                             "and action presses, Back), spawned x1 and "
        "destroyed x1 (entities that appeared or disappeared between two samples, 10 per second), moved x0.5 (distinct "
        "entities that moved more than 0.05 units between samples), stateChanges x3 (the scene and the keys a game "
        "adds "
        "to game.state that changed, 4 samples per second), uiChanges x3 (widgets that appeared, disappeared or "
        "changed "
        "text or value), screenChange x20 (the mean absolute difference of two pictures 0.25 s apart, at 64x36, as a "
        "fraction of full scale: a picture that changed completely is 20) and marks x5 (the session's marks and "
        "phases). "
        "The window is clamped to the session. The session is replayed a second time to take the pictures, evenly "
        "spaced "
        "in the window, each cell labelled with its time in milliseconds of the session, saved as "
        "best-window-<from>-<to>.png. Without a graphics device the window is chosen from the other parts and the "
        "result says so (`notes`, parts.screenChange.measured false, picture null). Not reproduced: the recorded frame "
        "times (each recorded frame is one fixed step), scene props the player changed, typed text and the mouse "
        "wheel. "
        "A session longer than 1800 seconds is cut there. complete is false, with `incomplete` saying why, when the "
        "game "
        "asked to quit before the session's end, the session was cut, or the pictures could not be taken. Returns "
        "{session, scene, from, to (seconds of the session), seconds, replayedSeconds, activity (the score of each "
        "second), activityOfWindow, parts: {inputs, spawned, destroyed, moved, stateChanges, uiChanges, screenChange, "
        "marks: {weight, measured, total, inWindow, perSecond}}, picture (project path or null), frames: [{at "
        "(seconds), frame, cell}], complete, incomplete?, notes, $image}.";
    c.inputSchema = Json::parse(R"({"type":"object","additionalProperties":false,"required":["session"],"properties":{
        "session":{"type":"string","description":"Name of a recorded play session (the folder under .factoria/sessions/ that play.sessions lists)."},
        "seconds":{"type":"integer","minimum":1,"maximum":600,"default":5,"description":"Length of the stretch to find, in seconds of the session. A session shorter than this gives the whole session."},
        "frames":{"type":"integer","minimum":4,"maximum":36,"default":12,"description":"How many pictures the grid has, evenly spaced in the window and each labelled with its time."}}})");
    registry.add(c, [projectDir](const Json& a) { return run_best_window(a, projectDir); });
    // It writes one picture in the session's folder and runs its own engine: it changes nothing of the game that is running.
    registry.declare_capabilities("play.best_window", capability_sets::writes_project());
}

}  // namespace fa
