// Profiler: CPU time per engine system and per script behaviour class, GPU time and memory, summarised for play.report,
// perf.profile and the editor's Performance panel (docs/PERFORMANCE.md, "Finding what is slow").
//
// It only measures. Off by default: when off every probe is one branch on a flag and nothing is stored. Nothing it records
// reaches the simulation, game.state, replays or saved data (same rule as RenderStats::cpuMs): the numbers are wall-clock
// milliseconds and differ from run to run.
//
// One process-wide instance (Profiler::get()). The frame, system and behaviour probes are main-thread only, like the
// engine loop: the engine brackets each frame with begin_frame/end_frame and each system with ProfSystemScope; the script
// system brackets each behaviour callback with ProfBehaviourScope. Time inside a nested scope is not counted twice: a
// behaviour callback that runs another behaviour's hook is charged only its own time.
//
// Jobs (fa/core/jobs.h) report from any thread through add_job(): each thread is a lane (main, worker 1..), and
// end_frame() publishes one ProfLane per thread of the pool in ProfFrame::lanes.
#pragma once

#include <array>
#include <atomic>
#include <chrono>
#include <cstddef>
#include <cstdint>
#include <mutex>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

#include "fa/core/json.h"

namespace fa {

// The engine systems, in the order of a frame. camelCase names are the keys of the reports.
enum class ProfSystem : int {
    Platform,            // store answers and events, the Back button
    Physics,             // physics.sync + physics.step
    ScriptsFixedUpdate,  // onFixedUpdate of every behaviour
    Animation,           // skeletal animators and their events
    ScriptsEvents,       // collision, trigger and world event handlers (onCollisionEnter, onEvent, world.on)
    Ui,                  // layout, focus, widget events
    ScriptsUpdate,       // timers, onUpdate of every behaviour, promise jobs
    Audio,
    ScriptsLateUpdate,  // onLateUpdate, then onStart/onEnable/onDisable of what changed
    Localization,       // string keys of new or edited entities
    Render,             // particles, sprite animators, recording the draw calls (the CPU side of drawing)
    EndOfFrame,         // deferred destroys, scene change, hot-reload poll
    Count
};
inline constexpr int kProfSystemCount = int(ProfSystem::Count);
const char* prof_system_name(ProfSystem s);  // "scriptsUpdate"...

// The bucket for script time that belongs to no behaviour: timers, world.on handlers, promise jobs, input.onBack.
inline constexpr const char* kProfOtherClass = "(timers, events and promises)";

struct ProfClassSample {
    std::string className;  // "Player"
    std::string path;       // "scripts/player.js" ("" for the bucket above)
    double ms = 0;          // this frame (own time, nested probes excluded)
    int calls = 0;          // callbacks run this frame (onUpdate, onFixedUpdate, collision handlers...)
};

// The jobs of one name that one thread ran in a frame (a parallel_for chunk counts as one job).
struct ProfJobSample {
    std::string name;  // the name given to jobs::submit / parallel_for ("physics.islands")
    double ms = 0;
    int count = 0;
};

// One thread of the job pool in a frame.
struct ProfLane {
    std::string name;  // "main", "worker 1".., "other" (a thread outside the pool that ran jobs)
    double jobMs = 0;  // time spent in jobs
    int jobs = 0;
    std::vector<ProfJobSample> samples;  // sorted by ms, slowest first
};

// A named stretch of the frame that is no system, behaviour or job: the renderer's frame-graph passes ("camera:0/game",
// "view:1/view", "camera:0/bloom-bright"). The name is dynamic; the same name added twice in a frame is one zone with 2 calls.
struct ProfZoneSample {
    std::string name;
    double ms = 0;
    int calls = 0;
};

// A budget the frame went over (the script frame budget, runtime.scriptFrameBudgetMs). `name` says which ("scripts"), `ms` is the
// time the frame spent against it and `limitMs` the budget. Reported once per frame and name by Profiler::add_over_budget.
struct ProfBudgetSample {
    std::string name;
    double ms = 0;
    double limitMs = 0;
};

struct ProfFrame {
    double totalMs = 0;  // begin_frame .. end_frame
    std::array<double, kProfSystemCount> systemMs{};
    std::vector<ProfClassSample> classes;      // sorted by ms, slowest first
    std::vector<ProfZoneSample> zones;         // sorted by ms, slowest first
    std::vector<ProfLane> lanes;               // main first, then every worker of the pool (idle ones too)
    std::vector<ProfBudgetSample> overBudget;  // the budgets this frame went over, sorted by name; usually empty
    // The time from the input sample to the end of the present of this frame, ms (M78, docs/LATENCY.md); -1 when the frame did not
    // present or the latency measurement is off. CPU-visible time: the frame still waits for the display after the present call.
    double latencyMs = -1;
};

// Memory the engine can name. Bytes; what the build cannot measure stays 0.
struct ProfMemory {
    std::uint64_t processBytes = 0;        // resident memory of the process now
    std::uint64_t peakProcessBytes = 0;    // peak resident memory so far
    std::uint64_t jsHeapBytes = 0;         // QuickJS heap
    std::uint64_t textureBytes = 0;        // textures the renderer holds
    std::uint64_t geometryCacheBytes = 0;  // GeometryCache: its GPU buffers and the decoded frames waiting in memory
    std::uint64_t audioDecodedBytes =
        0;  // decoded audio: clips, streaming buffers and music (musicBytes is part of it)
    std::uint64_t musicBytes =
        0;  // music: cached stems and windows of streamed ones, sources evicted but still playing, finished loads
    int entities = 0;
};

class Profiler {
public:
    static Profiler& get();
    static bool on() { return flag_.load(std::memory_order_relaxed); }
    void set_enabled(bool on);  // changing the state forgets what was recorded

    // Frame bracket (Engine::Impl::run_frame). end_frame() publishes last().
    void begin_frame();
    void end_frame();
    const ProfFrame& last() const { return last_; }
    std::uint64_t frames() const { return frames_; }  // frames published since the profiler was switched on

    // Probes (call only when on(); the scopes below check).
    void add_system(ProfSystem s, double ms) { cur_.systemMs[std::size_t(s)] += ms; }
    void add_behaviour(const std::string& className, const std::string& path, double ms);
    // Main thread only. Charges `ms` to the zone `name` (a frame-graph pass of the renderer). The zone's time is also part of the
    // system that ran it (Render), so zones are not added to the systems. The exception is a zone added outside any
    // ProfSystemScope (the engine's "Latency" wait before the input is sampled): its time belongs to no system, only to the zone.
    void add_zone(std::string_view name, double ms);
    // Main thread only. The input-to-present time of the frame being measured (ProfFrame::latencyMs); a negative value means none.
    void set_latency_ms(double ms) { cur_.latencyMs = ms >= 0 ? ms : -1; }
    // Main thread only. Marks the frame as over the budget `name` ("scripts"): it spent `ms` against a budget of `limitMs`. The
    // profile summary counts these frames per name (`overBudget` in perf.profile and play.report) and the editor's Performance panel
    // shows the count. A second call with the same name in one frame keeps the larger `ms`.
    void add_over_budget(std::string_view name, double ms, double limitMs);
    // `count` jobs of one name and their total time on a lane (jobs::current_lane()). Any thread; the job system calls
    // it when on(), once per job and once per thread for the chunks of a parallel_for call.
    void add_job(int lane, std::string_view name, double ms, int count = 1);

    static double now_ms() {
        return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count();
    }
    double& child_ms() { return childMs_; }  // nesting: the time of an inner probe is subtracted from the outer one

private:
    static inline std::atomic<bool> flag_{false};
    ProfFrame cur_, last_;
    std::mutex jobsMu_;                                   // jobLanes_: workers add while the main thread publishes
    std::vector<ProfLane> jobLanes_;                      // indexed by lane, grown on demand
    std::unordered_map<std::string, std::size_t> index_;  // path + '\n' + className -> slots_ index
    std::vector<ProfClassSample> slots_;
    std::unordered_map<std::string, std::size_t> zoneIndex_;  // zone name -> zoneSlots_ index
    std::vector<ProfZoneSample> zoneSlots_;
    std::vector<ProfBudgetSample> budgetSlots_;
    double t0_ = 0;
    double childMs_ = 0;
    std::uint64_t frames_ = 0;
};

// Adds the time of its lifetime to a system. One branch when the profiler is off.
struct ProfSystemScope {
    explicit ProfSystemScope(ProfSystem s) : sys(s), t0(Profiler::on() ? Profiler::now_ms() : -1.0) {}
    ~ProfSystemScope() {
        if (t0 >= 0.0) Profiler::get().add_system(sys, Profiler::now_ms() - t0);
    }
    ProfSystemScope(const ProfSystemScope&) = delete;
    ProfSystemScope& operator=(const ProfSystemScope&) = delete;
    ProfSystem sys;
    double t0;
};

// Charges the time of its lifetime (one callback) to a behaviour class. One branch when the profiler is off.
struct ProfBehaviourScope {
    ProfBehaviourScope(const std::string& className, const std::string& path)
        : cls(className), file(path), active(Profiler::on()) {
        if (!active) return;
        Profiler& p = Profiler::get();
        savedChild = p.child_ms();
        p.child_ms() = 0;
        t0 = Profiler::now_ms();
    }
    ~ProfBehaviourScope() {
        if (!active) return;
        Profiler& p = Profiler::get();
        const double total = Profiler::now_ms() - t0;
        p.add_behaviour(cls, file, total - p.child_ms());
        p.child_ms() = savedChild + total;
    }
    ProfBehaviourScope(const ProfBehaviourScope&) = delete;
    ProfBehaviourScope& operator=(const ProfBehaviourScope&) = delete;
    const std::string& cls;
    const std::string& file;
    double t0 = 0, savedChild = 0;
    bool active;
};

// ----------------------------------------------------------------------------------------------------------------------
// Summary of many frames: the `profile` section of play.report and perf.profile. No engine, no GPU: tests feed it frames.
// ----------------------------------------------------------------------------------------------------------------------
class ProfileSummary {
public:
    static constexpr std::size_t kMaxWindow = 20000;  // p95 is over the last this many frames; avg and max are exact
    static constexpr std::size_t kMaxClasses = 30;    // behaviour classes listed (the slowest by average)
    static constexpr std::size_t kMaxLaneJobs = 10;   // job names listed per thread (the slowest by average)
    static constexpr std::size_t kMaxZones = 30;      // zones listed (the slowest by average)

    void add_frame(const ProfFrame& f);
    void add_gpu_ms(double ms);  // one resolved GPU frame time (they arrive a few frames late)
    void set_gpu_status(bool supported, const std::string& reason);  // reason: why gpu times are null
    // The latency block (M78): the driver that measured ("none", "pacing", "reflex", "antilag2", "xell") and, when no frame was
    // measured, why. The times come from the frames' latencyMs.
    void set_latency_status(const std::string& driver, const std::string& reason);
    // The frame generation block (M78, docs/FRAME_GENERATION.md): the engine's readout of the run as a JSON object (provider, state, baseFps,
    // presentedFps, renderedFrames, generatedFrames, reason). Copied into the summary as "frameGeneration"; a run that never set it reports state "off".
    void set_frame_generation(const Json& readout);
    void add_memory(const ProfMemory& m);  // first call = start, last = end, max over calls = peak
    int frames() const { return frames_; }
    Json to_json() const;  // see docs/PERFORMANCE.md

private:
    struct Acc {
        std::uint64_t n = 0;
        double sum = 0, max = 0;
        std::vector<float> window;  // ring of the last kMaxWindow values
        std::size_t head = 0;
        void add(double v);
        double p95() const;
    };
    struct ClassAcc {
        std::string className, path;
        double sumMs = 0, maxMs = 0;
        std::uint64_t calls = 0;
    };
    struct JobAcc {
        double sumMs = 0, maxMs = 0;
        std::uint64_t count = 0;
    };
    struct ZoneAcc {
        double sumMs = 0, maxMs = 0;
        std::uint64_t calls = 0;
    };
    struct BudgetAcc {
        double limitMs = 0, maxMs = 0;
        std::uint64_t frames = 0;
    };
    struct LaneAcc {
        std::string name;
        double sumMs = 0, maxMs = 0;
        std::uint64_t jobs = 0;
        std::unordered_map<std::string, JobAcc> byName;
    };
    int frames_ = 0;
    Acc frame_;
    std::array<Acc, kProfSystemCount> systems_;
    std::unordered_map<std::string, ClassAcc> classes_;
    std::unordered_map<std::string, ZoneAcc> zones_;
    std::unordered_map<std::string, BudgetAcc> budgets_;  // by name: frames over, worst time, the latest limit
    std::vector<LaneAcc> lanes_;                          // in the order the lanes first appeared (main, worker 1..)
    Acc gpu_;
    Acc latency_;
    std::string latencyDriver_ = "none";
    std::string latencyReason_ = "the input-to-present time was not measured";
    Json frameGeneration_;  // object, or null when never set
    bool gpuSupported_ = false;
    std::string gpuReason_ = "the GPU time was not measured";
    bool haveMemory_ = false;
    ProfMemory memStart_, memEnd_, memPeak_;
};

}  // namespace fa
