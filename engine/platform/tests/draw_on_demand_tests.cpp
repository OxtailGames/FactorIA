// Draw on demand (AppDesc::needs_frame): the pacer's decisions with a fake clock, and what a sleeping loop wakes on.
#include <doctest.h>

#include <atomic>
#include <chrono>
#include <string>
#include <thread>
#include <vector>

#include "fa/platform/app.h"
#include "fa/platform/frame_pacer.h"
#include "fa/platform/loop_waker.h"

using namespace fa;

namespace {

constexpr double kTick = 1.0 / 60.0;

// Runs the loop from `from` for `seconds` on a fake clock, a turn per display frame while it draws and jumps to the end of
// each sleep: how many frames ran.
int frames_in(FramePacer& pacer, double from, double seconds, const FrameRequest& request, bool hidden = false) {
    int frames = 0;
    double now = from;
    while (now < from + seconds) {
        const FramePacer::Step step = pacer.step(now, request, false, hidden);
        if (step.draw) {
            ++frames;
            now += kTick;
        } else if (step.wait < 0.0) {
            break;  // until an event: nothing more happens in this window
        } else {
            now += step.wait > 1e-9 ? step.wait : 1e-9;
        }
    }
    return frames;
}

FrameRequest wake_in(double seconds) {
    FrameRequest r;
    r.wakeIn = seconds;
    return r;
}

}  // namespace

TEST_CASE("draw on demand: nothing wanted sleeps until an event") {
    FramePacer pacer;
    const FramePacer::Step step = pacer.step(10.0, FrameRequest{}, false, false);
    CHECK_FALSE(step.draw);
    CHECK(step.wait < 0.0);
}

TEST_CASE("draw on demand: frames go on for a while after an event, then stop") {
    FramePacerSettings settings;
    settings.lingerFrames = 4;
    settings.lingerSeconds = 0.5;
    FramePacer pacer(settings);
    pacer.event(1.0);
    const int frames = frames_in(pacer, 1.0, 10.0, FrameRequest{});
    CHECK(frames >= 30);  // half a second at 60 Hz
    CHECK(frames <= 31);
    CHECK_FALSE(pacer.step(20.0, FrameRequest{}, false, false).draw);
    // A new event starts them again.
    pacer.event(20.0);
    CHECK(pacer.step(20.0, FrameRequest{}, false, false).draw);
}

TEST_CASE("draw on demand: at least lingerFrames after an event, however slow they are") {
    FramePacerSettings settings;
    settings.lingerFrames = 4;
    settings.lingerSeconds = 0.0;
    FramePacer pacer(settings);
    pacer.event(1.0);
    int frames = 0;
    for (double now = 1.0; now < 100.0; now += 2.0)  // frames that take two seconds each
        if (pacer.step(now, FrameRequest{}, false, false).draw) ++frames;
    CHECK(frames == 4);
}

TEST_CASE("draw on demand: a repeated \"in half a second\" is a heartbeat, not a postponement") {
    FramePacerSettings settings;
    settings.lingerFrames = 0;
    settings.lingerSeconds = 0.0;
    FramePacer pacer(settings);
    FramePacer::Step step = pacer.step(0.0, wake_in(0.5), false, false);
    CHECK_FALSE(step.draw);
    CHECK(step.wait == doctest::Approx(0.5));
    // A turn that happens for another reason (a message the app does not see) keeps the time that was set.
    step = pacer.step(0.2, wake_in(0.5), false, false);
    CHECK_FALSE(step.draw);
    CHECK(step.wait == doctest::Approx(0.3));
    CHECK(pacer.step(0.5, wake_in(0.5), false, false).draw);
    CHECK_FALSE(pacer.step(0.51, wake_in(0.5), false, false).draw);
    const int frames = frames_in(pacer, 0.51, 5.0, wake_in(0.5));
    CHECK(frames >= 9);
    CHECK(frames <= 10);
}

TEST_CASE("draw on demand: a deadline that comes sooner replaces a later one") {
    FramePacerSettings settings;
    settings.lingerFrames = 0;
    settings.lingerSeconds = 0.0;
    FramePacer pacer(settings);
    CHECK(pacer.step(0.0, wake_in(10.0), false, false).wait == doctest::Approx(10.0));
    CHECK(pacer.step(1.0, wake_in(0.1), false, false).wait == doctest::Approx(0.1));
    CHECK(pacer.step(1.1, FrameRequest{}, false, false).draw);
}

TEST_CASE("draw on demand: a wake and work run a frame at once, also hidden") {
    FramePacer pacer;
    CHECK(pacer.step(5.0, FrameRequest{}, true, false).draw);
    CHECK(pacer.step(5.0002, FrameRequest{}, false, false).draw);  // what the wake opened is measured, then shown
    CHECK(pacer.step(5.0004, FrameRequest{}, false, false).draw);
    CHECK_FALSE(pacer.step(5.001, FrameRequest{}, false, false).draw);
    CHECK(pacer.step(5.002, FrameRequest{}, true, true).draw);
    FrameRequest work;
    work.work = true;
    for (int i = 0; i < 5; ++i) CHECK(pacer.step(5.003 + i * 0.001, work, false, true).draw);
    FrameRequest always;
    always.always = true;
    CHECK(pacer.step(6.0, always, false, true).draw);
    CHECK(pacer.step(6.0001, always, false, true).draw);
}

TEST_CASE("draw on demand: an animation draws every turn, and four times a second while the window is hidden") {
    FramePacer pacer;
    FrameRequest animate;
    animate.animate = true;
    CHECK(frames_in(pacer, 100.0, 2.0, animate) >= 120);
    const int hidden = frames_in(pacer, 200.0, 2.0, animate, true);
    CHECK(hidden >= 8);
    CHECK(hidden <= 9);
    animate.hiddenSeconds = 1.0 / 120.0;  // a running game
    CHECK(frames_in(pacer, 250.0, 2.0, animate, true) >= 120);
    // A hidden window that lingers after an event is held to the same rate.
    pacer.event(300.0);
    CHECK(frames_in(pacer, 300.0, 0.7, FrameRequest{}, true) <= 4);
}

TEST_CASE("draw on demand: wakes from eight threads are folded into one") {
    LoopWaker waker;
    constexpr int kRounds = 200;
    for (int round = 0; round < kRounds; ++round) {
        std::atomic<int> signalled{0};
        std::vector<std::thread> threads;
        for (int i = 0; i < 8; ++i)
            threads.emplace_back([&] {
                for (int k = 0; k < 4; ++k)
                    if (waker.wake()) signalled.fetch_add(1);
            });
        for (std::thread& t : threads) t.join();
        CHECK(signalled.load() == 1);
        CHECK(waker.take());
        CHECK_FALSE(waker.take());
    }
}

TEST_CASE("draw on demand: no wake is lost between a turn and its sleep") {
    LoopWaker waker;
    constexpr int kThreads = 8;
    constexpr int kEach = 200;
    std::atomic<int> posted{0};
    std::vector<std::thread> threads;
    for (int i = 0; i < kThreads; ++i)
        threads.emplace_back([&] {
            for (int k = 0; k < kEach; ++k) {
                posted.fetch_add(1);
                waker.wake();
                if (k % 16 == 0) std::this_thread::yield();
            }
        });
    // The loop's side: take, look at the work, sleep only when none is left. A lost wake would leave it asleep until the
    // limit, which the whole test is far below.
    const auto start = std::chrono::steady_clock::now();
    int seen = 0;
    while (seen < kThreads * kEach && std::chrono::steady_clock::now() - start < std::chrono::seconds(60)) {
        waker.take();
        seen = posted.load();
        if (seen < kThreads * kEach) waker.wait(30.0);
    }
    for (std::thread& t : threads) t.join();
    CHECK(seen == kThreads * kEach);
    CHECK(std::chrono::steady_clock::now() - start < std::chrono::seconds(20));
}

TEST_CASE("draw on demand: a sleep ends on a wake from another thread and at its limit") {
    LoopWaker waker;
    const auto start = std::chrono::steady_clock::now();
    std::thread other([&] {
        std::this_thread::sleep_for(std::chrono::milliseconds(20));
        waker.wake();
    });
    while (!waker.take() && std::chrono::steady_clock::now() - start < std::chrono::seconds(30)) waker.wait(30.0);
    other.join();
    CHECK(std::chrono::steady_clock::now() - start < std::chrono::seconds(20));
    const auto before = std::chrono::steady_clock::now();
    waker.wait(0.05);
    CHECK(std::chrono::steady_clock::now() - before < std::chrono::seconds(20));
}

TEST_CASE("draw on demand: without a window a wake and an event do nothing") {
    CHECK_FALSE(app_draws_on_demand());
    app_note_event();
    app_wake();
    CHECK(app_loop_waker().take());
    CHECK(app_skipped_turns() == 0);
}

TEST_CASE("draw on demand: every frame says why it ran and for whom") {
    FramePacer pacer;
    pacer.event(0.0, "mouse");
    FramePacer::Step step = pacer.step(0.0, {}, false, false);
    CHECK(step.cause == FrameCause::Settle);
    CHECK(std::string(step.owner) == "mouse");

    FramePacer quiet;
    FrameRequest request;
    request.work = true;
    request.workOwner = "command";
    step = quiet.step(0.0, request, false, false);
    CHECK(step.cause == FrameCause::Work);
    CHECK(std::string(step.owner) == "command");

    step = quiet.step(1.0, {}, true, false, "watcher");
    CHECK(step.cause == FrameCause::Wake);
    CHECK(std::string(step.owner) == "watcher");
    step = quiet.step(1.1, {}, false, false);  // the frames it leaves behind are its own
    CHECK(step.cause == FrameCause::Settle);
    CHECK(std::string(step.owner) == "watcher");

    FramePacer moving;
    request = {};
    request.animate = true;
    request.animateOwner = "play";
    step = moving.step(0.0, request, false, false);
    CHECK(step.cause == FrameCause::Animate);
    CHECK(std::string(step.owner) == "play");

    FramePacer timed;
    request = {};
    request.wakeIn = 1.0;
    request.wakeOwner = "toast";
    CHECK_FALSE(timed.step(0.0, request, false, false).draw);
    step = timed.step(1.0, {}, false, false);
    CHECK(step.cause == FrameCause::Deadline);
    CHECK(std::string(step.owner) == "toast");
    CHECK(std::string(frame_cause_name(step.cause)) == "deadline");
}

TEST_CASE("draw on demand: a glance is two frames, and ends the linger when it says so") {
    FramePacer pacer;
    pacer.glance(0.0, "focus");
    CHECK(frames_in(pacer, 0.0, 5.0, {}) == 2);
    pacer.event(10.0, "mouse");
    pacer.glance(10.0, "pointer");  // a glance after input does not cut it short
    CHECK(frames_in(pacer, 10.0, 5.0, {}) > 2);
    pacer.event(20.0, "mouse");
    pacer.glance(20.0, "leave", true);  // the pointer left: what lingered for it ends
    CHECK(frames_in(pacer, 20.0, 5.0, {}) == 2);
}

TEST_CASE("draw on demand: a worker's scope wakes the loop when it ends, under its name") {
    (void)app_loop_waker().take();
    const std::uint64_t before = app_wake_counts()["test worker"];
    std::thread([] {
        const AppWakeOnExit wake("test worker");
        CHECK(app_wake_counts()["test worker"] == 0);
    }).join();
    CHECK(app_wake_counts()["test worker"] == before + 1);
    CHECK(app_loop_waker().take());
}
