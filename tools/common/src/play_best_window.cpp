// play.best_window (fa/tooling/play_best_window.h): the most eventful stretch of a recorded play session, as a grid of frames.
#include "fa/tooling/play_best_window.h"

#include <algorithm>
#include <atomic>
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

namespace {
std::atomic<int> g_noGraphics{0};
std::int64_t capped(int count, int cap = kMaxPerSecond) { return std::clamp(count, 0, cap); }
}  // namespace

ScopedNoGraphics::ScopedNoGraphics() { ++g_noGraphics; }
ScopedNoGraphics::~ScopedNoGraphics() { --g_noGraphics; }

std::int64_t score_of(const Second& s) {
    return capped(s.inputs) * kWeightInputs + capped(s.spawned) * kWeightSpawned +
           capped(s.destroyed) * kWeightDestroyed + capped(s.moved) * kWeightMoved +
           capped(s.stateChanges) * kWeightStateChanges + capped(s.uiChanges) * kWeightUiChanges +
           capped(s.screenChange, kMaxScreenChangePerSecond) * kWeightScreenChange + capped(s.marks) * kWeightMarks;
}

int screen_difference(const Image& a, const Image& b) {
    if (a.empty() || b.empty() || a.rgba.size() != b.rgba.size() || a.width != b.width || a.height != b.height)
        return -1;
    std::int64_t sum = 0, count = 0;
    for (std::size_t i = 0; i + 3 < a.rgba.size(); i += 4)
        for (std::size_t c = 0; c < 3; ++c, ++count)
            sum += std::abs(static_cast<int>(a.rgba[i + c]) - static_cast<int>(b.rgba[i + c]));
    // The mean difference as a fraction of full scale, in 1/10000, rounded in integers.
    return count > 0 ? static_cast<int>((sum * 10000 + count * 127) / (count * 255)) : -1;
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

// The headless engine that plays the recording: the fixed steps each frame ran when it was recorded (one when the replay has no timing), its input applied before it.
class Replayer {
public:
    Replayer(const std::string& projectDir, const std::string& scene, const std::string& date,
             const std::map<int, Json>& entries, const std::vector<int>& steps, int utcOffsetMinutes)
        : entries_(entries), steps_(steps) {
        for (const bool graphics : {true, false}) {
            if (graphics && g_noGraphics.load() > 0) continue;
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
        const bool headset = std::any_of(entries.begin(), entries.end(),
                                         [](const auto& e) { return e.second.is_object() && e.second.contains("xr"); });
        engine_->set_replay_headset(headset);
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

    // The fixed steps recorded frame `f` ran (the replay's "timing"; 1 when it has none).
    int steps_of(int f) const {
        return f >= 0 && static_cast<std::size_t>(f) < steps_.size() ? steps_[static_cast<std::size_t>(f)] : 1;
    }
    // What apply_input_entry did not understand: how many problems, and the first few.
    int problem_count() const { return problemCount_; }
    const std::vector<std::string>& problems() const { return problems_; }

    // Plays recorded frame `f` (its recorded fixed steps); false when the game asked to quit during it.
    bool play(int f) {
        if (command_cancelled())
            throw CommandError("cancelled", "play.best_window was cancelled; nothing was written.",
                               "Run it again when you want the window.");
        if (auto it = entries_.find(f); it != entries_.end()) {
            std::vector<std::string> problems;  // a name the engine does not know: the replay goes on without it
            engine_->apply_input_entry(it->second, problems, f);
            problemCount_ += static_cast<int>(problems.size());
            for (std::string& pr : problems)
                if (problems_.size() < 3) problems_.push_back(std::move(pr));
        }
        if (const int n = steps_of(f); n > 0) engine_->step(n);
        return !engine_->quit_requested();
    }

private:
    std::unique_ptr<Engine> engine_;
    const std::map<int, Json>& entries_;
    const std::vector<int>& steps_;
    std::vector<std::string> problems_;
    int problemCount_ = 0;
    double hz_ = 60.0;
    bool ready_ = false;
};

// Everything the first pass measures. `after(frame)` runs after each frame is played. What the scene holds once frame 0 has run is the
// baseline (loading is not activity); a scene change later resets the entity baseline the same way (the old scene's entities are not
// "destroyed" and the new scene's are not "spawned").
class Measurer {
public:
    Measurer(Replayer& rep, int seconds) : rep_(rep), secs_(static_cast<std::size_t>(std::max(1, seconds))) {
        entEvery_ = std::max(1, static_cast<int>(std::lround(rep.hz() / 10.0)));
        obsEvery_ = std::max(1, static_cast<int>(std::lround(rep.hz() / 4.0)));
        screen_ = rep.has_renderer();
        if (!screen_) screenWhy_ = "this run had no graphics device, so no picture was taken";
    }

    // After a frame that ran the fixed steps from `before` to `after` (counted from the start): samples at every
    // entEvery_/obsEvery_ steps of engine time, so a frame that ran no step or two takes the right number of samples.
    void after(std::int64_t before, std::int64_t after) {
        if (!baselined_) {  // the first frame that ran a step has run: what exists now is the starting point
            if (after <= before)
                return;  // a recording may start with a frame that ran no step: nothing has spawned yet
            baselined_ = true;
            entities_ = read_entities();
            scene_ = current_scene();
            state_ = read_state();
            ui_ = read_ui();
            return;
        }
        const std::size_t sec = std::min(secs_.size() - 1, static_cast<std::size_t>(std::floor(before / rep_.hz())));
        if (after / entEvery_ > before / entEvery_) sample_entities(sec);
        if (after / obsEvery_ > before / obsEvery_) {
            sample_state(sec);
            sample_ui(sec);
            if (screen_) sample_screen(sec);
        }
    }
    void finish() { flush_moved(); }
    std::vector<Second>& seconds() { return secs_; }
    bool screen_measured() const { return screen_; }
    const std::string& screen_reason() const { return screenWhy_; }
    // The second at which the screen change stopped being measured (a picture could not be taken), -1 when it did not stop.
    int screen_lost_at() const { return screenLostAt_; }

private:
    Replayer& rep_;
    std::vector<Second> secs_;
    int entEvery_ = 6, obsEvery_ = 15;
    bool screen_ = false;
    std::string screenWhy_;
    int screenLostAt_ = -1;
    bool baselined_ = false;
    std::string scene_;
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
    // The scene game.state reports ("" when it cannot be read).
    std::string current_scene() {
        CommandResult r = rep_.engine().commands().call("game.state", Json::object({{"maxEntities", 0}}));
        return r.ok && r.result.is_object() && r.result.contains("scene") && r.result["scene"].is_string()
                   ? r.result["scene"].get<std::string>()
                   : std::string();
    }
    void sample_entities(std::size_t sec) {
        auto cur = read_entities();
        const std::string scene = current_scene();
        if (scene !=
            scene_) {  // a scene change replaced every entity: it is the state's change, not hundreds of spawns
            scene_ = scene;
            entities_ = std::move(cur);
            return;
        }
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
            // Measured for some seconds and not for the rest would pick the window on a half of the data: the earlier
            // seconds are zeroed too, so the screen change counts for no second and the result says from where it was lost.
            screen_ = false;
            screenLostAt_ = static_cast<int>(sec);
            screenWhy_ = "the picture could not be taken" + (err.empty() ? std::string() : ": " + err);
            for (Second& s : secs_) s.screenChange = 0;
            return;
        }
        const Image small = resize_image(shot, 64, 36);
        if (!prev_.empty()) {
            const int diff = screen_difference(prev_, small);
            if (diff > 0) secs_[sec].screenChange += diff;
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
    const int maxSeconds =
        int_arg(a, "maxSeconds", kMaxSessionSeconds, 1, kMaxReplaySeconds,
                "The most seconds of the session to replay (default 1800); a longer session is cut there.");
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
    if (gfx_device_active())
        return assets_detail::call_in_child(projectDir, "play.best_window", a, command_cancel_flag(),
                                            "a lower `maxSeconds`, or fewer `frames`");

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

    // The recorded "timing" ([[dt, fixedSteps], ...] per frame): the steps each frame ran. Without it, one step per frame.
    std::vector<int> stepsPerFrame;
    if (recorded.contains("timing") && recorded["timing"].is_array())
        for (const Json& t : recorded["timing"]) {
            if (!(t.is_array() && t.size() == 2 && t[1].is_number_integer()))
                break;  // the rest runs one step per frame
            stepsPerFrame.push_back(std::clamp(t[1].get<int>(), 0, 16));
        }

    assets_detail::ProjectRootGuard root(projectDir);
    // ---- pass 1: what happens in every second of engine time (counted in fixed steps)
    auto first = std::make_unique<Replayer>(projectDir, scene, date, entries, stepsPerFrame, utcOffset);
    const double hz = first->hz();
    const std::int64_t capSteps = static_cast<std::int64_t>(std::floor(maxSeconds * hz));
    const std::int64_t reportEvery =
        std::max<std::int64_t>(1, std::llround(10.0 * hz));  // progress: every 10 s of engine time
    std::vector<std::string> notes;
    std::string incomplete;
    // How many frames fit under the cap and how many steps they run.
    int plannedFrames = 0;
    std::int64_t plannedSteps = 0;
    while (plannedFrames < recordedFrames && plannedSteps < capSteps) plannedSteps += first->steps_of(plannedFrames++);
    bool cutInFrame = false;
    if (plannedSteps >
        capSteps) {  // the last frame would run past the cap: it runs only the steps that fit (both passes see it)
        const int last = plannedFrames - 1;
        const int keep = first->steps_of(last) - static_cast<int>(plannedSteps - capSteps);
        if (stepsPerFrame.size() <= static_cast<std::size_t>(last))
            stepsPerFrame.resize(static_cast<std::size_t>(last) + 1, 1);
        stepsPerFrame[static_cast<std::size_t>(last)] = std::max(0, keep);
        plannedSteps = capSteps;
        cutInFrame = true;
    }
    if (plannedFrames < recordedFrames || cutInFrame)
        incomplete = "the session is longer than " + std::to_string(maxSeconds) +
                     " seconds of engine time (`maxSeconds`); only the first " + std::to_string(maxSeconds) +
                     " seconds were replayed";
    const int totalSeconds = std::max(1, static_cast<int>(std::ceil(static_cast<double>(plannedSteps) / hz - 1e-9)));
    Measurer measurer(*first, totalSeconds);
    std::vector<std::int64_t> cum{0};  // cum[f] = fixed steps run before frame f
    int played = 0;
    const std::string passes = first->has_renderer() ? "pass 1 of 2" : "the only pass";
    report_command_progress("play.best_window: replaying the session to measure it (" + passes + ", " +
                            std::to_string(plannedFrames) + " frames)");
    for (int f = 0; f < plannedFrames; ++f) {
        const bool alive = first->play(f);
        ++played;
        cum.push_back(cum.back() + first->steps_of(f));
        if (cum.back() / reportEvery > cum[static_cast<std::size_t>(f)] / reportEvery)
            report_command_progress("play.best_window: " + passes + ", second " +
                                    std::to_string(static_cast<long long>(cum.back() / hz)) + " of " +
                                    std::to_string(totalSeconds));
        measurer.after(cum[static_cast<std::size_t>(f)], cum[static_cast<std::size_t>(f) + 1]);
        if (!alive) {
            incomplete = "the game asked to quit at frame " + std::to_string(f) + " of " +
                         std::to_string(plannedFrames) + "; the rest of the session was not replayed";
            break;
        }
    }
    measurer.finish();
    const int seconds = std::max(1, static_cast<int>(std::ceil(static_cast<double>(cum.back()) / hz - 1e-9)));
    std::vector<Second> secs(measurer.seconds().begin(), measurer.seconds().begin() + seconds);
    const bool screenMeasured = measurer.screen_measured();
    const std::string screenWhy = measurer.screen_reason();
    const bool hadRenderer = first->has_renderer();
    if (first->problem_count() > 0) {
        std::string text;
        for (const std::string& pr : first->problems()) text += (text.empty() ? "" : "; ") + pr;
        notes.push_back("The replay had " + std::to_string(first->problem_count()) +
                        " input problem(s) (first: " + text + "): those entries were applied without what they name.");
    }
    first.reset();  // one engine with a graphics device at a time: the second pass opens its own

    // Marks and phases of the session (what the player or the bot noted).
    for (const char* key : {"marks", "phases"})
        if (sj.contains(key) && sj[key].is_array())
            for (const Json& m : sj[key])
                if (m.is_object() && m.contains("time") && m["time"].is_number()) {
                    const double t = m["time"].get<double>();
                    if (t >= 0.0 && t < static_cast<double>(seconds)) ++secs[static_cast<std::size_t>(t)].marks;
                }
    // The inputs, by the second of engine time of the frame they began on (the project's actions name a press).
    std::vector<std::string> actionNames;
    {
        auto pj = load_json_file(fs::path_to_utf8(stdfs::path(projectDir) / "factoria.json"));
        if (pj.ok() && pj.value().contains("input") && pj.value()["input"].is_object() &&
            pj.value()["input"].contains("actions") && pj.value()["input"]["actions"].is_object())
            for (auto it = pj.value()["input"]["actions"].begin(); it != pj.value()["input"]["actions"].end(); ++it)
                actionNames.push_back(it.key());
    }
    const play_to_test::RecordedInput rec = play_to_test::read_recorded_input(recorded, actionNames);
    for (const play_to_test::Input& in : rec.inputs) {
        if (in.frame >= static_cast<std::uint64_t>(played)) continue;
        const double t = static_cast<double>(cum[static_cast<std::size_t>(in.frame)]) / hz;
        if (t >= 0.0 && t < static_cast<double>(seconds)) ++secs[static_cast<std::size_t>(t)].inputs;
    }

    std::vector<std::int64_t> scores;
    for (const Second& s : secs) scores.push_back(score_of(s));
    const Window win = best_window(scores, windowSeconds);
    if (windowSeconds > seconds)
        notes.push_back("`seconds` is " + std::to_string(windowSeconds) + " and the replayed session is " +
                        std::to_string(seconds) + " seconds long: the window is the whole session.");
    if (!screenMeasured) {
        if (measurer.screen_lost_at() >= 0)
            notes.push_back("The screen change stopped being measured at second " +
                            std::to_string(measurer.screen_lost_at()) + " (" + screenWhy +
                            "): it counts for no second, and the window is chosen from the other parts.");
        else
            notes.push_back("The screen change was not measured (" + screenWhy +
                            "), so it is 0 in every second and the window is chosen from the other parts.");
    }
    if (win.activity == 0)
        notes.push_back("Nothing measurable happened in the replayed session (no input, entity change, scene or widget "
                        "change, screen change or mark): the window is the first " +
                        std::to_string(win.to - win.from) + " second(s) of the session, not a stretch that stood out.");

    // ---- pass 2: the pictures of the window
    const int n = frameCount;
    std::vector<int> targets;
    for (int i = 0; i < n; ++i) {
        const double sec = win.from + static_cast<double>(i) * (win.to - win.from) / n;
        // The first frame that ends at or after that step of engine time.
        const std::int64_t step = static_cast<std::int64_t>(std::floor(sec * hz + 0.5));
        const auto at = std::lower_bound(cum.begin() + 1, cum.end(), step);
        targets.push_back(std::clamp(static_cast<int>(at - (cum.begin() + 1)), 0, std::max(0, played - 1)));
    }
    std::string pictureRel;
    std::string pictureAbs;
    std::vector<Image> cells;
    std::string pictureWhy;
    if (!hadRenderer) {
        pictureWhy = "this run had no graphics device, so no picture was taken";
    } else {
        // The picture is written after the second replay: a folder that cannot be written is found now, not after the minutes it took.
        {
            const stdfs::path probe = sessionDir / ".best-window-probe";
            auto probed = fs::write_text(fs::path_to_utf8(probe), "");
            std::error_code probeEc;
            stdfs::remove(fs::os_path(probe), probeEc);
            if (!probed.ok())
                throw CommandError(
                    "write_failed",
                    "Cannot write in the session folder " + std::string(kPlaySessionsDir) + "/" + session + ": " +
                        probed.error().message + " (checked before the pictures were taken).",
                    "Make the folder writable (is another program holding it open?), then run it again.");
        }
        Replayer second(projectDir, scene, date, entries, stepsPerFrame, utcOffset);
        report_command_progress("play.best_window: replaying the session to take the pictures (pass 2 of 2)");
        if (!second.has_renderer()) {
            pictureWhy = "this run had no graphics device, so no picture was taken";
        } else {
            std::size_t next = 0;
            const int last = targets.back();
            std::int64_t stepsRun = 0;
            for (int f = 0; f <= last && next < targets.size(); ++f) {
                stepsRun += second.steps_of(f);
                if (stepsRun / reportEvery > (stepsRun - second.steps_of(f)) / reportEvery)
                    report_command_progress("play.best_window: pass 2 of 2, second " +
                                            std::to_string(static_cast<long long>(stepsRun / hz)) + " of " +
                                            std::to_string(seconds));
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
            labels.push_back("+" + std::to_string(static_cast<long long>(std::llround(
                                       static_cast<double>(cum[static_cast<std::size_t>(f) + 1]) * 1000.0 / hz))));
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
        frames.push_back(
            Json::object({{"at", round3(static_cast<double>(cum[static_cast<std::size_t>(targets[i]) + 1]) / hz)},
                          {"frame", targets[i]},
                          {"cell", i}}));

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
        "session folder. The same session on the same machine and graphics device gives the same window. Needs a "
        "graphics device for the pictures. "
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
        "Each part counts at most 20 in a second (the screen change at most one full-screen change), so one big "
        "moment does not outweigh everything; the `parts` report the raw counts. What the world holds after the first "
        "frame is the baseline (loading is not activity), and a scene change resets it: the entities of the old scene "
        "are not counted as destroyed nor those of the new one as spawned (the scene change itself counts as a state "
        "change). The window is clamped to the session. The session is replayed a second time to take the pictures, "
        "evenly "
        "spaced "
        "in the window, each cell labelled with its time in milliseconds of the session, saved as "
        "best-window-<from>-<to>.png. Without a graphics device the window is chosen from the other parts and the "
        "result says so (`notes`, parts.screenChange.measured false, picture null). Time is engine time: the fixed "
        "steps each "
        "frame ran when it was recorded (the replay's timing; one per frame without it). Not reproduced: scene props "
        "the player changed, typed text and the mouse "
        "wheel. "
        "`maxSeconds` (default 1800, at most 7200) is the longest stretch replayed, in seconds of engine time, cut at "
        "exactly that many fixed steps. When nothing measurable happened the window is the first seconds and `notes` "
        "says so. The command reports its progress and stops when cancelled. complete is false, with `incomplete` "
        "saying why, when the "
        "game "
        "asked to quit before the session's end, the session was cut, or the pictures could not be taken. Returns "
        "{session, scene, from, to (seconds of the session), seconds, replayedSeconds, activity (the score of each "
        "second), activityOfWindow, parts: {inputs, spawned, destroyed, moved, stateChanges, uiChanges, screenChange, "
        "marks: {weight, measured, total, inWindow, perSecond}}, picture (project path or null), frames: [{at "
        "(seconds), frame, cell}], complete, incomplete?, notes, $image}.";
    c.inputSchema = Json::parse(R"({"type":"object","additionalProperties":false,"required":["session"],"properties":{
        "session":{"type":"string","description":"Name of a recorded play session (the folder under .factoria/sessions/ that play.sessions lists)."},
        "seconds":{"type":"integer","minimum":1,"maximum":600,"default":5,"description":"Length of the stretch to find, in seconds of the session. A session shorter than this gives the whole session."},
        "frames":{"type":"integer","minimum":4,"maximum":36,"default":12,"description":"How many pictures the grid has, evenly spaced in the window and each labelled with its time."},
        "maxSeconds":{"type":"integer","minimum":1,"maximum":7200,"default":1800,"description":"The longest stretch of the session to replay, in seconds of engine time (cut at exactly that many fixed steps); a longer session is replayed up to there and the result is complete:false. This is the replay's time budget."}}})");
    registry.add(c, [projectDir](const Json& a) { return run_best_window(a, projectDir); });
    // It writes one picture in the session's folder and runs its own engine: it changes nothing of the game that is running.
    registry.declare_capabilities("play.best_window", capability_sets::writes_project());
}

}  // namespace fa
