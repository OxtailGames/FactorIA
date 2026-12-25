// Autotest section DR: the editor drawing only when needed, in its real window (the other sections draw every turn, so their
// steps advance). Idle, the window gets the polls' frames and no more; a command queued from another thread runs without
// waiting for one; a running game draws again. The 20 ms bound is tested without a window (frame_policy_tests.cpp): here a
// frame of a slow CI machine can be in the way, so the bound is loose, but still below what the half-second poll alone gives.
#include <algorithm>
#include <atomic>
#include <chrono>
#include <memory>
#include <thread>
#include <vector>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/platform/app.h"

namespace fa::editor {

namespace {

using Clock = std::chrono::steady_clock;

struct DrawProbe {
    Clock::time_point since;
    std::uint64_t frames = 0;
    std::atomic<bool> done{false};
    std::vector<double> ms;  // the worker's, read once `done`
    std::thread caller;
    ~DrawProbe() {
        if (caller.joinable()) caller.join();
    }
};

}  // namespace

void Editor::at_section_DR(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto probe = std::make_shared<DrawProbe>();
    // Holds the script for `seconds`; the frames meanwhile are the ones the pacer gave.
    auto hold = [this, probe](double seconds) {
        probe->since = Clock::now();
        probe->frames = atFramesDrawn_;
        atWaitUntil_ = [probe, seconds] { return std::chrono::duration<double>(Clock::now() - probe->since).count() >= seconds; };
    };
    step(1, [this] {
        atOnDemand_ = true;
        if (!app_draws_on_demand()) FA_INFO("autotest", "this window draws on every refresh: nothing to check");
    });
    step(1, [hold] { hold(1.0); });  // what the last section left moving comes to rest
    step(1, [hold] { hold(2.0); });
    step(1, [this, probe] {
        if (!app_draws_on_demand()) return;
        const std::uint64_t drawn = atFramesDrawn_ - probe->frames;
        FA_INFO("autotest", "idle for 2 s: {} frames", drawn);
        at_check(drawn <= 20, "an idle editor draws only for its polls (" + std::to_string(drawn) + " frames in 2 s)");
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
        });
        atWaitUntil_ = [probe] { return probe->done.load(); };
    });
    step(1, [this, probe] {
        std::vector<double> ms = probe->ms;
        std::sort(ms.begin(), ms.end());
        at_check(ms.size() == 9, "every queued command answered");
        if (ms.empty() || !app_draws_on_demand()) return;
        FA_INFO("autotest", "queued command with the editor asleep: median {:.1f} ms, slowest {:.1f} ms", ms[ms.size() / 2],
                ms.back());
        at_check(ms[ms.size() / 2] < 150.0, "a queued command wakes the editor (median " +
                                                std::to_string(ms[ms.size() / 2]) + " ms)");
    });
    step(1, [this, hold] {
        play();
        hold(2.0);
    });
    step(1, [this, probe] {
        const std::uint64_t drawn = atFramesDrawn_ - probe->frames;
        FA_INFO("autotest", "playing for 2 s: {} frames", drawn);
        // A window the system hides gets four a second; the polls alone give two.
        at_check(play_ == PlayState::Playing && drawn >= 6,
                 "a running game draws (" + std::to_string(drawn) + " frames in 2 s)");
        stop();
    });
    step(1, [this, probe] {
        if (probe->caller.joinable()) probe->caller.join();
        atOnDemand_ = false;
    });
}

}  // namespace fa::editor
