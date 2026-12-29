// The editor's side of the Performance panel (perf_panel.h): what it is told, when it is measured and by what an autotest
// and an agent call its widgets.
#include <algorithm>

#include "editor_internal.h"
#include "fa/core/jobs.h"
#include "perf_panel.h"
#include "shell.h"

namespace fa::editor {

namespace {

constexpr double kStatusEvery = 0.1;  // latency and frame generation are read this often
constexpr int kMemoryEvery = 30;      // frames between two readings of the memory in use

}  // namespace

PerfPanel& Editor::perf_panel() {
    if (!perf_) perf_ = std::make_shared<PerfPanel>();
    return *perf_;
}

PerfHost Editor::perf_host() {
    PerfHost host;
    host.view = &profView_;
    host.playing = play_ == PlayState::Playing;
    host.now = time_;
    host.devices = [] {
        std::vector<PerfDevice> out;
        for (const LinkedDevice& d : live_host().linked()) out.push_back({d.id, d.name});
        return out;
    };
    host.workers = [] { return jobs::worker_count(); };
    host.inlineJobs = jobs::inline_mode();
    host.ask = [this](int device, const std::string& command) -> std::shared_ptr<DeviceCall> {
        if (device >= 0) return live_host().call(device, command, Json::object());
        if (!engine_) return nullptr;
        auto call = std::make_shared<DeviceCall>();
        const CommandResult r = engine_->commands().call(command, Json::object());
        call->started = call->done = true;
        call->ok = r.ok;
        call->result = r.result;
        call->error = r.error;
        return call;
    };
    if (!engine_) return host;
    host.hasEntity = [this](const std::string& id) { return world().find_by_id(id) != kNullEntity; };
    host.selectEntity = [this](const std::string& id) { select_id(id); };
    host.selectedEntity = selected_id();
    return host;
}

// What the passes of the screen effects cost in the renderer's last frame.
void Editor::sample_post_passes() {
    ProfilerView& v = profView_;
    v.post.clear();
    v.postCpuMs = 0;
    v.postGpuMs = -1;
    Renderer* r = engine_ ? engine_->renderer() : nullptr;
    if (!r || !r->initialized()) {
        v.postGpuReason = "no graphics in this run";
        return;
    }
    const PostPassTimes t = post_pass_times(r->stats());
    for (const RenderStats::PassTime& p : t.passes) v.post.push_back({p.name, p.cpuMs, p.gpuMs});
    v.postCpuMs = t.cpuMs;
    v.postGpuMs = t.gpuMs;
    std::string why;
    if (t.gpuMs >= 0.0)
        v.postGpuReason.clear();
    else if (t.passes.empty())
        v.postGpuReason = "the last frame has no post-processing pass";
    else if (!r->gpu_timing_supported(&why))
        v.postGpuReason = why;
    else
        v.postGpuReason = "no GPU time has arrived yet (the timer answers a few frames late)";
}

// Once a turn, after the engine's frame. The engine's profiler runs only while the panel is in sight, asked to record
// out of sight, or a play session records; the panel's frames are the ones the game ran, not the edit view's.
void Editor::profile_tick(std::uint64_t frameBefore) {
    perfSampled_ = false;
    perfPanelMs_ = 0.0;
    if (!engine_) return;
    const bool inSight = shell_ && shell_->shown("profiler");
    const bool keeps = inSight || (perf_ && perf_->recording());
    Profiler::get().set_enabled(run_.active || keeps);
    const std::uint64_t steps = engine_->fixed_step_index();
    const bool ran = engine_->frame_index() > frameBefore && (play_ == PlayState::Playing || steps != perfSteps_);
    perfSteps_ = steps;
    if (!run_.active && !keeps) return;
    perfGpu_.clear();
    bool supported = false;
    engine_->profile_gpu(perfGpu_, &supported, &perfGpuWhy_);
    profView_.gpuSupported = supported;
    profView_.gpuReason = perfGpuWhy_;
    profView_.headsetBudgetMs = engine_->profile_headset_budget_ms();
    run_.profile.set_gpu_status(supported, perfGpuWhy_);
    if (perfStatusAt_ < 0 || time_ - perfStatusAt_ >= kStatusEvery) {
        perfStatusAt_ = time_;
        engine_->profile_latency(&profView_.latencyDriver, &profView_.latencyReason);
        run_.profile.set_latency_status(profView_.latencyDriver, profView_.latencyReason);
        profView_.frameGeneration = engine_->profile_frame_generation();
        run_.profile.set_frame_generation(profView_.frameGeneration);
    }
    for (const double ms : perfGpu_) {
        profView_.add_gpu_ms(ms);
        if (run_.active) run_.profile.add_gpu_ms(ms);
    }
    if (inSight && ran && engine_->frame_index() % 10 == 0) sample_post_passes();
    if (ran && Profiler::get().frames() > 0) {
        profView_.add_frame(Profiler::get().last());
        perfSampled_ = true;
    }
    if ((ran && --profMemoryIn_ <= 0) || (inSight && !profView_.haveMemory)) {
        profMemoryIn_ = kMemoryEvery;
        const ProfMemory m = engine_->profile_memory();
        profView_.memory = m;
        profView_.haveMemory = true;
        if (run_.active) run_.profile.add_memory(m);
    }
}

// What the editor's interface took in the turn that is ending.
void Editor::profile_interface(double ms) {
    if (!(perf_ && (perf_->recording() || (shell_ && shell_->shown("profiler"))))) return;
    profView_.add_editor(ms, perfPanelMs_, perfSampled_);
}

void Editor::declare_perf_panel() {
    const auto start = std::chrono::steady_clock::now();
    perf_panel().declare(shell_->ui(), perf_host());
    perfPanelMs_ = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count();
}

void Editor::update_perf_panel() {
    if (!perf_ || !shell_ || !shell_->shown("profiler")) return;
    if (const double next = perf_->tick(perf_host()); next >= 0) wake_in(next, "perf");
}

void Editor::track_perf() {
    if (!at_recording() || !shell_ || !perf_ || shell_->stage()) return;
    for (const auto& [name, node] : perf_->nodes())
        if (shell_->ui().find(node)) at_track_node(name, node);
}

}  // namespace fa::editor
