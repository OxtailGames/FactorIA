// Autotest section DR: the editor drawing only when needed, in its real window (the other sections draw every turn, so their
// steps advance). A still window draws almost nothing; a command queued from another thread wakes it; a running game draws
// again. The 20 ms bound is tested without a window (frame_policy_tests.cpp): here a frame of a slow CI machine can be in
// the way, so the bound is loose. Nothing draws by itself in a still editor, so each wait here ends with its own wake.
#include <algorithm>
#include <atomic>
#include <chrono>
#include <map>
#include <memory>
#include <string>
#include <thread>
#include <vector>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/core/jobs.h"
#include "fa/platform/app.h"

namespace fa::editor {

namespace {

using Clock = std::chrono::steady_clock;

struct DrawProbe {
    std::uint64_t frames = 0;
    std::map<std::string, std::uint64_t> causes;  // FrameRecord's at the start of a wait
    std::atomic<bool> done{false}, held{false};
    std::vector<double> ms;  // the worker's, read once `done`
    std::thread caller, timer;
    ~DrawProbe() {
        if (caller.joinable()) caller.join();
        if (timer.joinable()) timer.join();
    }
};

}  // namespace

void Editor::at_section_DR(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto probe = std::make_shared<DrawProbe>();
    // Holds the script for `seconds`; the frames meanwhile are the ones the pacer gave.
    // With `jobsDone` it also waits for the work on other threads, which draws 10 times a second while it runs (a loaded
    // machine may still be at what an earlier section started).
    auto hold = [this, probe](double seconds, bool jobsDone = false) {
        if (probe->timer.joinable()) probe->timer.join();
        probe->frames = atFramesDrawn_;
        probe->causes = frameRecord_.causes;
        probe->held = false;
        probe->timer = std::thread([p = probe.get(), seconds] {  // the probe joins it before it goes
            std::this_thread::sleep_for(std::chrono::duration<double>(seconds));
            p->held = true;
            app_wake("autotest");
        });
        atWaitUntil_ = [this, probe, jobsDone] {
            if (!probe->held.load()) return false;
            if (!jobsDone) return true;
            const jobs::Info pool = jobs::info();
            return !running_job() && pool.pending == 0 && pool.mainTasksQueued == 0;
        };
    };
    step(1, [this] {
        atOnDemand_ = true;
        if (!app_draws_on_demand()) FA_INFO("autotest", "this window draws on every refresh: nothing to check");
    });
    step(1, [hold] { hold(1.0, true); });  // what the last section left moving comes to rest
    step(1, [hold] { hold(2.0); });
    step(1, [this, probe] {
        if (!app_draws_on_demand()) return;
        const std::uint64_t drawn = atFramesDrawn_ - probe->frames;
        std::string why;
        for (const auto& [key, n] : frameRecord_.causes) {
            const auto before = probe->causes.find(key);
            const std::uint64_t more = n - (before == probe->causes.end() ? 0 : before->second);
            if (more) why += " " + key + "=" + std::to_string(more);
        }
        FA_INFO("autotest", "idle for 2 s: {} frames:{}", drawn, why);
        // The wake that ends the wait, what was still settling, and a panel without a file watcher (the autotest has none).
        at_check(drawn <= 10,
                 "a still editor draws almost nothing (" + std::to_string(drawn) + " frames in 2 s:" + why + ")");
    });
    step(1, [this, probe] {
        probe->caller = std::thread([this, probe] {  // what an MCP client's call does
            for (int i = 0; i < 9; ++i) {
                std::this_thread::sleep_for(std::chrono::milliseconds(230));
                const auto called = Clock::now();
                const CommandResult r = queue_.call("engine.info", Json::object(), nullptr);
                if (r.ok) probe->ms.push_back(std::chrono::duration<double, std::milli>(Clock::now() - called).count());
            }
            probe->done = true;
            app_wake("autotest");
        });
        atWaitUntil_ = [probe] { return probe->done.load(); };
    });
    step(1, [this, probe] {
        std::vector<double> ms = probe->ms;
        std::sort(ms.begin(), ms.end());
        at_check(ms.size() == 9, "every queued command answered");
        if (ms.empty() || !app_draws_on_demand()) return;
        FA_INFO("autotest", "queued command with the editor asleep: median {:.1f} ms, slowest {:.1f} ms",
                ms[ms.size() / 2], ms.back());
        at_check(ms[ms.size() / 2] < 150.0,
                 "a queued command wakes the editor (median " + std::to_string(ms[ms.size() / 2]) + " ms)");
    });
    step(1, [this, hold] {
        play();
        hold(2.0);
    });
    step(1, [this, probe] {
        const std::uint64_t drawn = atFramesDrawn_ - probe->frames;
        FA_INFO("autotest", "playing for 2 s: {} frames", drawn);
        // A window the system hides gets four a second.
        at_check(play_ == PlayState::Playing && drawn >= 6,
                 "a running game draws (" + std::to_string(drawn) + " frames in 2 s)");
        stop();
    });
    step(1, [this, probe] {
        if (probe->caller.joinable()) probe->caller.join();
        if (probe->timer.joinable()) probe->timer.join();
        atOnDemand_ = false;
    });
}

}  // namespace fa::editor
