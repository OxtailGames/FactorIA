// What the Performance panel keeps of the frames the game runs (docs/editor/EDITOR_REVIEW.md, "Panels > Performance"): the
// averages it shows, the last kPerfHistory frames in a ring of fixed size, and the average of a run of them, to look
// at a spike and compare it with another. No drawing: tools/editor/tests/perf_panel_tests.cpp covers it.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/profiler.h"

namespace fa::editor {

inline constexpr std::size_t kPerfHistory = 600;     // frames kept: 10 s at 60 frames a second
inline constexpr std::size_t kPerfTopScripts = 4;    // behaviour classes kept of each frame, the slowest
inline constexpr std::size_t kPerfMaxScripts = 256;  // behaviour classes it knows by name; further ones are not kept
inline constexpr std::uint16_t kPerfNoScript = 0xffff;

struct PerfScript {
    std::uint16_t script = kPerfNoScript;  // into ProfilerView::scripts
    float ms = 0.0f;
};

struct PerfSample {
    std::uint64_t number = 0;  // 1 the first frame since the reset
    float totalMs = 0.0f;      // the game's frame, engine time
    float editorMs = 0.0f;     // the editor's own interface in the same turn of its loop
    std::array<float, kProfSystemCount> systemMs{};
    std::array<PerfScript, kPerfTopScripts> scripts{};
};

// A ring of kPerfHistory frames, made once: adding one asks the heap for nothing, and a copy into another history
// reuses its room.
class PerfHistory {
public:
    PerfHistory() : ring_(kPerfHistory) {}
    PerfSample& push();  // a new, empty sample; the oldest one goes once the ring is full
    std::size_t size() const { return size_; }
    const PerfSample& at(std::size_t i) const { return ring_[(head_ + i) % kPerfHistory]; }  // 0 the oldest
    PerfSample* newest() { return size_ ? &ring_[(head_ + size_ - 1) % kPerfHistory] : nullptr; }
    std::size_t worst() const;  // the index of the slowest frame, the latest of equals; 0 when empty
    void clear() { head_ = size_ = 0; }

private:
    std::vector<PerfSample> ring_;
    std::size_t head_ = 0, size_ = 0;
};

struct PerfScriptName {
    std::string className, path;
};

// The averages of the frames first..last of a history.
struct PerfCut {
    struct Script {
        std::string className, path;
        double ms = 0;  // per frame, over the frames where it was among the slowest
    };
    std::uint64_t first = 0, last = 0;  // frame numbers
    std::size_t frames = 0;             // 0: nothing
    double totalMs = 0, worstMs = 0, editorMs = 0;
    std::array<double, kProfSystemCount> systemMs{};
    std::vector<Script> scripts;  // slowest first
};
PerfCut perf_cut(const PerfHistory& history, const std::vector<PerfScriptName>& names, std::size_t first,
                 std::size_t last);

struct ProfilerView {
    static constexpr double kSmooth = 0.1;  // weight of the newest frame in the shown averages
    struct Row {
        std::string className, path;
        double ms = 0, calls = 0;  // smoothed per frame
    };
    PerfHistory history;
    std::vector<PerfScriptName> scripts;  // the classes the history names
    double smoothFrameMs = 0;
    // The editor's own interface, and of it what declaring the Performance panel took; smoothed, -1 before the first.
    double editorMs = -1, panelMs = -1;
    double lastEditorMs = 0;                          // of the last turn, unsmoothed
    std::array<double, kProfSystemCount> systemMs{};  // smoothed
    std::vector<Row> rows;                            // sorted by ms, slowest first
    // One row per thread of the job pool (fa/core/jobs.h): main first, then worker 1.., then "other" when a thread outside
    // the pool ran jobs. Smoothed like the rows; a lane the frame no longer has fades out.
    struct JobRow {
        std::string name;
        double ms = 0, count = 0;  // smoothed per frame
    };
    struct LaneRow {
        std::string name;
        double jobMs = 0, jobs = 0;  // smoothed per frame
        std::vector<JobRow> top;     // the lane's jobs by name, slowest first
    };
    std::vector<LaneRow> lanes;
    std::uint64_t frames = 0;  // frames added since reset
    bool gpuSupported = false;
    std::string gpuReason = "no GPU time yet";
    double gpuMs = 0;  // smoothed; valid when haveGpu
    bool haveGpu = false;
    // What one frame has with a headset on (Engine::profile_headset_budget_ms): the frame graph's budget line; 0: none.
    double headsetBudgetMs = 0;
    // The input-to-present time of the engine's low-latency measurement (M78): smoothed; valid when haveLatency. The
    // editor draws in its own loop, which has none, so the row says why.
    double latencyMs = 0;
    bool haveLatency = false;
    std::string latencyDriver = "none", latencyReason = "no frame presented yet";
    // The frame generation readout (M78, Engine::profile_frame_generation): provider, state, baseFps, presentedFps,
    // generatedFrames, reason.
    Json frameGeneration;
    ProfMemory memory;
    bool haveMemory = false;
    // The post-processing passes of the last sampled frame (fa::post_pass_times): CPU time to record each, GPU time where
    // the backend measures it (-1: none, `postGpuReason` says why, shown as "unavailable"). The effects folded into the
    // `post` pass are not timed one by one: that pass is their total.
    struct PostRow {
        std::string name;
        double cpuMs = 0, gpuMs = -1;
    };
    std::vector<PostRow> post;
    double postCpuMs = 0, postGpuMs = -1;
    std::string postGpuReason = "no frame sampled yet";
    // The frames the scripts took more than runtime.scriptFrameBudgetMs (ProfFrame::overBudget "scripts"): how many
    // since reset, the worst one and the limit it was measured against.
    std::uint64_t framesOverScriptBudget = 0;
    double worstOverScriptBudgetMs = 0, scriptBudgetMs = 0;

    void reset() { *this = ProfilerView{}; }
    void add_frame(const ProfFrame& f);  // asks the heap for nothing once it has seen the frame's names
    void add_gpu_ms(double ms);
    // What the editor's interface took in the turn that is ending, and of it the panel; `sampled`: that turn added a
    // frame, which keeps the number too.
    void add_editor(double interfaceMs, double panel, bool sampled);

private:
    std::uint16_t script_index(const ProfClassSample& sample);
};

}  // namespace fa::editor
